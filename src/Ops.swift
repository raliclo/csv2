// =====================================================================
//  Ops.swift — the operations: select, search, edit, append, transform
//  Ops.swift — 各項操作：選取、搜尋、編輯、追加、轉換
// =====================================================================

import Foundation
import Synchronization

// ---------------------------------------------------------------------
// MARK: - Byte search / 位元組搜尋
// ---------------------------------------------------------------------

/// Comparison happens on the DECODED value, not the raw bytes. Searching for
/// `b,c` in `a,"b,c",d` must hit field 2; matching raw bytes would "find" it
/// across a quote, at a position that maps to no single cell.
/// 比對的是解碼後的值，不是原始位元組。在 `a,"b,c",d` 中搜尋 `b,c` 必須命中
/// 欄位 2；比對原始位元組會「找到」它，但那個位置跨越了引號，無法對應到任何
/// 單一儲存格。
/// How common a byte is in English text and log lines, higher = more common
/// (Phase 17 A). Only the order matters: it picks, among required literals of
/// equal length, the one whose rarest byte is rarest, so the prefilter tests
/// a needle that fewer lines hold. A fixed table, as ugrep's: measuring the
/// input first would cost a pass the prefilter exists to avoid.
/// 一個位元組在英文與 log 行裡有多常見，越大越常見（第 17 階段 A）。只有順序有意義：在等長的必含字面字串中，
/// 挑「最少見的位元組最少見」的那一個，讓預篩找的是較少行含有的 needle。和 ugrep 一樣用固定的表：先量測輸入，
/// 要多付一趟預篩本來就是要省掉的讀取。
func byteFrequency(_ b: UInt8) -> Int {
    switch b {
    case UInt8(ascii: " "): return 250
    case UInt8(ascii: "e"): return 200
    case UInt8(ascii: "t"), UInt8(ascii: "a"), UInt8(ascii: "o"),
         UInt8(ascii: "i"), UInt8(ascii: "n"): return 180
    case UInt8(ascii: "s"), UInt8(ascii: "r"), UInt8(ascii: "h"): return 170
    case UInt8(ascii: "0"), UInt8(ascii: "1"), UInt8(ascii: "2"): return 175
    case UInt8(ascii: "3")...UInt8(ascii: "9"): return 150
    case UInt8(ascii: "l"), UInt8(ascii: "d"), UInt8(ascii: "c"),
         UInt8(ascii: "u"), UInt8(ascii: "m"): return 140
    case UInt8(ascii: "=") , UInt8(ascii: ":"), UInt8(ascii: "-"),
         UInt8(ascii: "/"), UInt8(ascii: "."), UInt8(ascii: ","): return 130
    case UInt8(ascii: "f"), UInt8(ascii: "g"), UInt8(ascii: "p"), UInt8(ascii: "w"),
         UInt8(ascii: "y"), UInt8(ascii: "b"): return 110
    case UInt8(ascii: "v"), UInt8(ascii: "k"), UInt8(ascii: "_"), UInt8(ascii: "T"),
         UInt8(ascii: "\""): return 90
    case UInt8(ascii: "a")...UInt8(ascii: "z"): return 40     // j q x z
    case UInt8(ascii: "A")...UInt8(ascii: "Z"): return 60
    default: return 50                                         // other punctuation
    }
}

/// For each top-level alternative of the `--regex` pattern, literals that
/// every match of that alternative contains, or nil when that cannot be shown
/// (Phase 17 A). A line can match only if, for some alternative, it holds
/// every literal of that alternative. It replaces `literalAlternatives` as
/// the source of the `.lines` prefilter's needles. An over-permissive answer
/// would silently drop matching lines, so the reading is deliberately narrow
/// and anything not understood declines.
///
/// Per top-level alternative it collects the runs of plain characters that
/// every match of that alternative must contain:
/// - A plain character is printable ASCII other than ICU's metacharacters,
///   or `\` followed by ASCII punctuation (`\.` `\/` `\-`), which ICU reads
///   as that character.
/// - `?`, `*`, `{0}`, `{0,n}`, `{0,}` remove the character they bind to
///   (a quantifier binds one atom, here one character) and end the run.
/// - `+`, `{n}`, `{n,}`, `{n,m}` with n >= 1 keep the character once and end
///   the run after it, since the next character need not follow it directly.
/// - `^ $ . \b \B \d \D \w \W \s \S` and a bracket class end a run without
///   declining; a quantifier after one of them binds it, not a literal.
/// It declines on a group `(` of any kind (so inline flags, `(?x)`, lookaround
/// and captures), `\Q`, back-references, `\p \x \u \N`, octal, any other
/// escape, a non-ASCII or control byte, a class whose end cannot be found
/// reliably, a malformed interval, a stray `]` or `}`, and an alternative
/// whose longest run is shorter than two bytes (a one-byte needle is on
/// nearly every line and the skip test would only add cost).
/// An alternative keeps every run of two bytes or more (at most four), best
/// first: the longest, and among equal lengths the one whose rarest byte is
/// rarest (byteFrequency); `item/[0-9]+ status=500` gives ` status=500` then
/// `item/`. All of them, not only the best, because a run on every line
/// (`id=` in `id=[0-9]{6}9 `) would make the prefilter pure cost, while the
/// next one (`9 `) is on a tenth of them.
/// 每個頂層分支各一組字面字串，該分支的每一次命中都含那一組的全部；無法證明時回傳 nil（第 17 階段 A）。一行
/// 只有在「某個分支的字面字串全都含有」時才可能命中。每個分支保留所有兩個位元組以上的段（最多四段），最好的在前：
/// 最長者，等長時取「最少見位元組最少見」者。保留全部而不只最好的一段，是因為每一行都有的段（`id=[0-9]{6}9 ` 裡的
/// `id=`）會讓預篩只剩成本，而下一段（`9 `）只在十分之一的行裡。它取代
/// `literalAlternatives` 成為 `.lines` 預篩的 needle 來源。給得太寬會安靜地丟掉命中的行，所以刻意讀得窄，
/// 看不懂的一律放棄。每個頂層分支取「該分支每次命中都必含」的最長一段普通字元：普通字元是 ICU 中繼字元以外的
/// 可列印 ASCII，或 `\` 加 ASCII 標點（ICU 讀作該字元）；`?`、`*`、`{0}`、`{0,n}` 移除它所綁的字元並切斷；
/// `+`、`{n}`、`{n,}`、`{n,m}`（n ≥ 1）保留該字元一次，並在其後切斷；`^ $ . \b \B \d \D \w \W \s \S` 與字元
/// 類別只切斷、不放棄。群組 `(`（因此含行內旗標、環視、擷取）、`\Q`、反向參照、`\p \x \u \N`、八進位、其他跳脫、
/// 非 ASCII 或控制位元組、找不到可靠結尾的類別、不合法的區間、單獨的 `]` 或 `}`，以及最長一段不到兩個位元組的
/// 分支，一律放棄。等長時取「最少見位元組最少見」者。
func requiredLiterals(_ pattern: String) -> [[[UInt8]]]? {
    let p = [UInt8](pattern.utf8)
    let n = p.count
    var i = 0
    var out: [[[UInt8]]] = []
    var run: [UInt8] = []
    var runs: [[UInt8]] = []     // this alternative's runs of two bytes or more
    var lastWasLiteral = false   // the previous atom is the last byte of `run`

    func rarity(_ s: [UInt8]) -> Int { s.map(byteFrequency).min() ?? Int.max }
    func endRun() {
        if run.count >= 2 && !runs.contains(run) { runs.append(run) }
        run = []
        lastWasLiteral = false
    }
    func endAlternative() -> Bool {
        endRun()
        if runs.isEmpty { return false }
        // Equal length and rarity keep pattern order.
        let ranked = runs.enumerated().sorted { a, b in
            if a.element.count != b.element.count { return a.element.count > b.element.count }
            let ra = rarity(a.element), rb = rarity(b.element)
            return ra != rb ? ra < rb : a.offset < b.offset
        }.map { $0.element }
        out.append(Array(ranked.prefix(4)))
        runs = []
        return true
    }
    func isDigit(_ b: UInt8) -> Bool { b >= 0x30 && b <= 0x39 }
    func isPunct(_ b: UInt8) -> Bool {
        (b >= 0x21 && b <= 0x2f) || (b >= 0x3a && b <= 0x40) || (b >= 0x5b && b <= 0x60) || (b >= 0x7b && b <= 0x7e)
    }
    // A quantifier: `remove` drops the bound literal, otherwise it is kept once.
    func quantify(remove: Bool) {
        if lastWasLiteral {
            if remove { run.removeLast() }
            endRun()
        }
        lastWasLiteral = false
    }

    while i < n {
        let b = p[i]
        if b >= 0x80 || b < 0x20 || b == 0x7f { return nil }
        switch b {
        case UInt8(ascii: "|"):
            guard endAlternative() else { return nil }
            i += 1
        case UInt8(ascii: "("), UInt8(ascii: ")"), UInt8(ascii: "]"), UInt8(ascii: "}"):
            return nil
        case UInt8(ascii: "?"), UInt8(ascii: "*"):
            quantify(remove: true); i += 1
        case UInt8(ascii: "+"):
            quantify(remove: false); i += 1
        case UInt8(ascii: "{"):
            // {n} {n,} {n,m}, decimal only; anything else declines.
            var j = i + 1
            var lo = 0, digits = 0
            while j < n, isDigit(p[j]) { lo = min(lo * 10 + Int(p[j] - 0x30), 1_000_000); digits += 1; j += 1 }
            guard digits > 0, j < n else { return nil }
            if p[j] == UInt8(ascii: ",") {
                j += 1
                while j < n, isDigit(p[j]) { j += 1 }
            }
            guard j < n, p[j] == UInt8(ascii: "}") else { return nil }
            quantify(remove: lo == 0)
            i = j + 1
        case UInt8(ascii: "^"), UInt8(ascii: "$"), UInt8(ascii: "."):
            endRun(); i += 1
        case UInt8(ascii: "["):
            guard let end = classEnd(p, from: i) else { return nil }
            endRun()
            i = end + 1
        case UInt8(ascii: "\\"):
            guard i + 1 < n else { return nil }
            let e = p[i + 1]
            if isPunct(e) {
                run.append(e); lastWasLiteral = true
            } else if "bBdDwWsS".utf8.contains(e) {
                endRun()
            } else {
                return nil
            }
            i += 2
        default:
            run.append(b); lastWasLiteral = true
            i += 1
        }
    }
    guard endAlternative() else { return nil }
    return out
}

/// The index of the `]` closing the bracket class that opens at `start`, or
/// nil when it cannot be found with confidence (Phase 17 A). ICU sets nest
/// (`[[a-z]&&[^aeiou]]`, `[[:alpha:]]`), and a `]` right after `[` or `[^`
/// is a literal member. An escape inside is skipped only when it is `\`
/// plus punctuation or a class letter; `\p{..}`, `\N{..}`, `\Q` and the
/// rest decline, since their bodies could hide a bracket.
/// 從 `start` 開啟的方括號類別，其收尾 `]` 的位置；無法確定時回傳 nil（第 17 階段 A）。ICU 的集合可巢狀，
/// 緊接在 `[` 或 `[^` 之後的 `]` 是字面成員。類別內的跳脫只在「`\` 加標點或類別字母」時略過；`\p{..}`、
/// `\N{..}`、`\Q` 等一律放棄，因為它們的內容可能藏著括號。
private func classEnd(_ p: [UInt8], from start: Int) -> Int? {
    let n = p.count
    var depth = 0
    var i = start
    while i < n {
        let b = p[i]
        if b >= 0x80 || b < 0x20 { return nil }
        if b == UInt8(ascii: "[") {
            depth += 1
            i += 1
            if i < n, p[i] == UInt8(ascii: "^") { i += 1 }
            if i < n, p[i] == UInt8(ascii: "]") {
                // A literal `]` first: ICU allows it in the outer set; inside a
                // nested one, decline rather than guess.
                if depth > 1 { return nil }
                i += 1
            }
            continue
        }
        if b == UInt8(ascii: "]") {
            depth -= 1
            if depth == 0 { return i }
            i += 1
            continue
        }
        if b == UInt8(ascii: "\\") {
            guard i + 1 < n else { return nil }
            let e = p[i + 1]
            let punct = (e >= 0x21 && e <= 0x2f) || (e >= 0x3a && e <= 0x40) || (e >= 0x5b && e <= 0x60) || (e >= 0x7b && e <= 0x7e)
            guard punct || "dDwWsSntr".utf8.contains(e) else { return nil }
            i += 2
            continue
        }
        i += 1
    }
    return nil
}

/// The literals a `--regex` pattern is an alternation of, or nil when any
/// top-level alternative is not a plain literal (Phase 16 C). Plain means
/// none of ICU's metacharacters `\\ ^ $ . | ? * + ( ) [ ] { }`, so the
/// alternative matches exactly its own characters and nothing else, and a
/// cell can match only by containing one of them. An empty alternative
/// matches everywhere and makes the answer nil.
/// `--regex` 樣式所交替的字面字串；任何頂層分支不是純字面字串時回傳 nil（第 16 階段 C）。純字面指不含 ICU 的
/// 中繼字元 `\\ ^ $ . | ? * + ( ) [ ] { }`，於是該分支恰好比對它自己的字元、別無其他，一格只有含其中之一才可能
/// 命中。空的分支到處都能比對，答案就是 nil。
func literalAlternatives(_ pattern: String) -> [[UInt8]]? {
    let meta: Set<UInt8> = Set("\\^$.?*+()[]{}".utf8)
    var out: [[UInt8]] = []
    for alt in [UInt8](pattern.utf8).split(separator: UInt8(ascii: "|"), omittingEmptySubsequences: false) {
        if alt.isEmpty || alt.contains(where: { meta.contains($0) }) { return nil }
        out.append(Array(alt))
    }
    return out.isEmpty ? nil : out
}

func bytesContain(_ haystack: [UInt8], _ needle: [UInt8]) -> Bool {
    if needle.isEmpty { return true }
    if needle.count > haystack.count { return false }
    let first = needle[0]
    let last = haystack.count - needle.count
    var i = 0
    while i <= last {
        if haystack[i] == first {
            var j = 1
            while j < needle.count && haystack[i + j] == needle[j] { j += 1 }
            if j == needle.count { return true }
        }
        i += 1
    }
    return false
}

/// The per-cell test of `-contains`: a fixed substring, or with `--regex` a
/// pattern. Built once per thread -- the parallel workers each make their own,
/// because NSRegularExpression is not shared across threads here. Phase 15.
/// `-contains` 對每一格的判斷：固定子字串，或在 `--regex` 下是一個樣式。每個執行緒各建一份——
/// 平行搜尋的 worker 各自建立，因為這裡不跨執行緒共用 NSRegularExpression。第 15 階段。
final class CellMatcher {
    private let needle: [UInt8]
    private let regex: NSRegularExpression?
    private let normalize: Bool
    /// The literals of a `--regex` that is a pure literal alternation, decided
    /// by byte search instead of ICU (Phase 17 D); nil for any other pattern.
    /// `--regex` 為純字面交替時的那些字面字串，以位元組搜尋判定而不經 ICU（第 17 階段 D）；其他樣式為 nil。
    private let literals: [[UInt8]]?
    /// True when `literals` is in force, for the -debug line the callers print.
    /// `literals` 生效時為 true，供呼叫端印出 -debug 訊息。
    var decidesByBytes: Bool { literals != nil }
    /// Phase 18 A (TX): what the watchdog reads while this matcher is inside
    /// ICU; nil without --regex.
    /// 第 18 階段 A（TX）：這個比對器在 ICU 裡時，看門狗讀的東西；沒有 --regex 時為 nil。
    private let watch: RegexWatch?

    /// Plain values, not Options, so a parallel worker can capture them.
    /// 用單純的值而不是 Options，讓平行 worker 可以捕捉它們。
    init(pattern s: String, regex isRegex: Bool, normalize: Bool) throws {
        self.normalize = normalize
        watch = isRegex ? RegexWatchdog.register() : nil
        if isRegex {
            regex = try CellMatcher.compile(s)
            needle = []
            literals = literalAlternatives(s)
        } else {
            regex = nil
            literals = nil
            needle = normalize ? normalizedBytes([UInt8](s.utf8)) : [UInt8](s.utf8)
        }
    }

    convenience init(_ o: Options) throws {
        try self.init(pattern: o.contains ?? "", regex: o.regex, normalize: o.normalize)
    }

    /// Default options on purpose: without `.anchorsMatchLines`, `^` and `$`
    /// are the CELL's bounds even when a quoted cell holds newlines, so `^x$`
    /// means "the whole cell is x".
    /// 刻意用預設選項：沒有 `.anchorsMatchLines` 時，即使引號儲存格裡有換行，`^` 與 `$` 也是**儲存格**的
    /// 開頭與結尾，所以 `^x$` 的意思是「整格就是 x」。
    static func compile(_ pattern: String) throws -> NSRegularExpression {
        do {
            return try NSRegularExpression(pattern: pattern)
        } catch {
            throw usageError(
                "--regex: \(lineEscape(pattern)) is not a valid regular expression (ICU syntax, as NSRegularExpression reads it)",
                "--regex：\(lineEscape(pattern)) 不是合法的正規表示式（ICU 語法，依 NSRegularExpression 的讀法）")
        }
    }

    /// `at` names the cell for the refusal of a non-UTF-8 value; it is built
    /// only on that path.
    /// `at` 只在拒絕非 UTF-8 值時用來指名那一格；只有在那條路徑上才會組出來。
    func matches(_ value: [UInt8], record r: Record, field i: Int, headerRows: Int) throws -> Bool {
        let at = { cellLabel(r, field: i, headerRows: headerRows) }
        guard let regex else {
            return bytesContain(normalize ? normalizedBytes(value) : value, needle)
        }
        // Phase 17 D. A literal alternative matches exactly its own code
        // points and the matcher only asks WHETHER a cell matches, so ICU's
        // answer is "the decoded text contains one of the literals" -- which
        // order it tries them in, and overlaps, cannot change a yes or no.
        // On valid UTF-8 that is byte containment: a literal's first byte is
        // never a continuation byte, so a byte hit cannot start inside a
        // character. An all-ASCII cell is valid UTF-8 and decodes to itself;
        // any other cell is decoded first, so a non-UTF-8 one is refused
        // with the same message. Since Phase 18 B the decode keeps every
        // byte, a leading U+FEFF included, so a valid cell's text is its bytes.
        // --normalize is refused with --regex, so it cannot reach here.
        // 第 17 階段 D。字面分支恰好比對它自己的碼點，而比對器只問一格「有沒有」命中，所以 ICU 的答案就是
        // 「解碼後的文字含其中一個字面字串」——它嘗試的順序與重疊都改變不了是或否。在合法的 UTF-8 上，這等於
        // 位元組包含：字面字串的第一個位元組絕不是延續位元組，所以位元組命中不會從字元中間開始。全為 ASCII 的格
        // 解碼結果就是它自己；其他格先解碼，所以非 UTF-8 的格以同樣的訊息被拒絕。第 18 階段 B 起解碼保留每一個
        // 位元組（包括開頭的 U+FEFF），所以合法的格，其文字就是它的位元組。--normalize 與 --regex 不能併用，到不了這裡。
        if let literals {
            var ascii = true
            for b in value where b >= 0x80 { ascii = false; break }
            if ascii { return literals.contains { bytesContain(value, $0) } }
        }
        guard let text = decodeUTF8(value) else {
            let where_ = at()
            throw fault(
                "\(where_.en): --regex matches text, and this cell is not UTF-8; decoding it with U+FFFD would decide a hit on bytes that are not in the file. Search it without --regex, or read it with -get",
                "\(where_.zh)：--regex 比對的是文字，而這一格不是 UTF-8；以 U+FFFD 解碼，等於拿檔案裡不存在的位元組決定命中。請不加 --regex 搜尋，或用 -get 讀它")
        }
        if let literals {
            return literals.contains { bytesContain(value, $0) }
        }
        // Phase 18 A (TX). Some patterns never finish inside ICU
        // (`x?^*?a` on `x`), and catastrophic backtracking (`(a+)+b`) may as
        // well not. ICU cannot be interrupted from Swift, so a watchdog thread
        // watches this matcher: a cell that stays inside firstMatch past
        // CSV2_REGEX_TIME_LIMIT_MS ends the run with an error naming it.
        // Running out is an error, never a non-match: that would be a wrong
        // answer that reads like one. The cost here is a few relaxed atomic
        // stores per cell; `.reportProgress`, which would let the block stop
        // ICU, made ICU-bound searches 3.3x slower (1.77 s -> 5.88 s).
        // 第 18 階段 A（TX）。有些樣式在 ICU 裡永遠跑不完（`x` 上的 `x?^*?a`），災難性回溯（`(a+)+b`）也差不多。
        // Swift 無法中斷 ICU，所以由一條看門狗執行緒看著這個比對器：在 firstMatch 裡待超過
        // CSV2_REGEX_TIME_LIMIT_MS 的一格，會以指名它的錯誤結束這次執行。超時是錯誤，絕不是沒命中——那會是一個
        // 讀起來像答案的錯誤答案。這裡的成本是每格幾次 relaxed 原子寫入；能讓 block 停下 ICU 的
        // `.reportProgress` 會讓經過 ICU 的搜尋慢 3.3 倍（1.77 秒 -> 5.88 秒）。
        // utf16.count, not `as NSString`: that bridge does not exist in
        // swift-corelibs-foundation on Linux and Windows.
        // 用 utf16.count 而不是 `as NSString`：Linux 與 Windows 的 swift-corelibs-foundation 沒有那個橋接。
        if let watch {
            watch.number.store(r.headerRow.map { -($0 + 1) } ?? r.number, ordering: .relaxed)
            watch.field.store(i, ordering: .relaxed)
            watch.headerRows.store(headerRows, ordering: .relaxed)
            watch.generation.add(1, ordering: .relaxed)
            watch.busy.store(true, ordering: .relaxed)
        }
        defer { watch?.busy.store(false, ordering: .relaxed) }
        return regex.firstMatch(in: text, options: [],
                                range: NSRange(location: 0, length: text.utf16.count)) != nil
    }
}

/// Phase 18 A (TX). What one CellMatcher publishes for the watchdog: which
/// cell it is on, whether it is inside ICU, and a counter that moves with
/// every cell, so a cell that has not moved for the whole limit is stuck.
/// 第 18 階段 A（TX）。一個 CellMatcher 給看門狗看的東西：正在哪一格、是否在 ICU 裡，以及每一格都會前進的
/// 計數器——整個時限內都沒前進的一格就是卡住了。
final class RegexWatch: Sendable {
    let generation = Atomic<Int>(0)
    let busy = Atomic<Bool>(false)
    /// The record number, or -(header row + 1) for a header row.
    /// 紀錄號；標頭列則是 -(標頭列 + 1)。
    let number = Atomic<Int>(0)
    let field = Atomic<Int>(0)
    let headerRows = Atomic<Int>(0)
}

/// Phase 18 A (TX). One thread for the whole process, started with the first
/// `--regex` matcher (the parallel search makes one per worker). It polls
/// every registered matcher; one that has stayed busy on the same cell for
/// CSV2_REGEX_TIME_LIMIT_MS (default 5000) is reported as main() reports any
/// error, its temp file is removed, and the process exits 1. Exiting is the
/// only way out: the matcher's thread is inside ICU and never comes back.
/// 第 18 階段 A（TX）。整個行程一條執行緒，在第一個 `--regex` 比對器建立時啟動（平行搜尋每個 worker 一個）。
/// 它輪詢每一個登記的比對器；在同一格上忙了 CSV2_REGEX_TIME_LIMIT_MS（預設 5000）的，會像 main() 回報任何錯誤
/// 那樣被回報，刪掉它的暫存檔，並以 1 結束行程。結束行程是唯一的出路：比對器的執行緒在 ICU 裡，永遠不會回來。
enum RegexWatchdog {
    private static let watches = Mutex<[RegexWatch]>([])
    private static let started = Atomic<Bool>(false)

    static func register() -> RegexWatch {
        let w = RegexWatch()
        watches.withLock { $0.append(w) }
        if started.compareExchange(expected: false, desired: true, ordering: .acquiringAndReleasing).exchanged {
            // validateEnvironment() has already refused a bad value.
            // validateEnvironment() 已經拒絕了不合法的值。
            let limitMs = (try? envInt("CSV2_REGEX_TIME_LIMIT_MS", default: 5000, min: 1)) ?? 5000
            let t = Thread { run(limitMs: limitMs) }
            t.stackSize = 1 << 20
            t.start()
        }
        return w
    }

    private static func run(limitMs: Int) -> Never {
        let tickMs = max(1, min(100, limitMs / 4))
        var seen: [ObjectIdentifier: (generation: Int, stuckMs: Int)] = [:]
        while true {
            Thread.sleep(forTimeInterval: Double(tickMs) / 1000)
            for w in watches.withLock({ $0 }) {
                let id = ObjectIdentifier(w)
                let g = w.generation.load(ordering: .relaxed)
                guard w.busy.load(ordering: .relaxed) else { seen[id] = nil; continue }
                if let prev = seen[id], prev.generation == g {
                    let stuck = prev.stuckMs + tickMs
                    if stuck >= limitMs { stop(w, limitMs: limitMs) }
                    seen[id] = (g, stuck)
                } else {
                    seen[id] = (g, 0)
                }
            }
        }
    }

    private static func stop(_ w: RegexWatch, limitMs: Int) -> Never {
        let n = w.number.load(ordering: .relaxed)
        let f = w.field.load(ordering: .relaxed) + 1
        let where_: (en: String, zh: String)
        if n < 0 {
            let hr = -n - 1
            let row = w.headerRows.load(ordering: .relaxed) > 1 ? "0\(hr == 0 ? "a" : "b")" : "0"
            where_ = ("header row \(row), field \(f)", "標頭第 \(row) 列第 \(f) 欄")
        } else {
            where_ = ("record \(n), field \(f)", "第 \(n) 筆第 \(f) 欄")
        }
        reportFatal(fault(
            "\(where_.en): --regex did not finish on this cell within \(limitMs) ms (CSV2_REGEX_TIME_LIMIT_MS); ICU can run forever on some patterns, such as a lazy quantifier on an anchor (x?^*?a) or nested repetition ((a+)+b). Rewrite the pattern",
            "\(where_.zh)：--regex 在這一格上 \(limitMs) 毫秒內沒有結束（CSV2_REGEX_TIME_LIMIT_MS）；ICU 對某些樣式可能永遠跑不完，例如套在錨點上的惰性量詞（x?^*?a）或巢狀重複（(a+)+b）。請改寫樣式"))
        if let p = Platform.doomedTempPointer { unlink(p) }
        exit(1)
    }
}

/// How a refusal names one cell: `record N, field F`, or for a header row
/// `header row 0a, field F` -- the same labels the report prints.
/// 拒絕訊息怎麼指名一格：`第 N 筆第 F 欄`，標頭列則是 `標頭第 0a 列第 F 欄`——與報告印出的標籤相同。
func cellLabel(_ r: Record, field i: Int, headerRows: Int) -> (en: String, zh: String) {
    if let hr = r.headerRow {
        let row = headerRows > 1 ? "0\(hr == 0 ? "a" : "b")" : "0"
        return ("header row \(row), field \(i + 1)", "標頭第 \(row) 列第 \(i + 1) 欄")
    }
    return ("record \(r.number), field \(i + 1)", "第 \(r.number) 筆第 \(i + 1) 欄")
}

/// Normalisation NEVER touches what is stored -- that would change bytes and
/// break the byte-identical round-trip, which is the first and most valuable
/// test. It applies to comparison only, and only when asked for, because
/// `--normalize` separates "what you can find" from "what is actually in the
/// file" and that gap has to be something the user asked for.
/// 正規化絕不動已儲存的內容——那會改動位元組，破壞逐位元相同的 round-trip，
/// 也就是第一個、也最有價值的測試。它只作用於比對，且只在被要求時，因為
/// `--normalize` 會讓「找得到」與「檔案裡實際是什麼」分離，那個差異必須是
/// 使用者明確要求的。
func normalizedBytes(_ v: [UInt8]) -> [UInt8] {
    guard let s = decodeUTF8(v) else { return v }
    return [UInt8](s.precomposedStringWithCanonicalMapping.utf8)
}

// ---------------------------------------------------------------------
// MARK: - Emitters / 輸出器
// ---------------------------------------------------------------------

struct EmitContext: Sendable {
    var format: Format
    var headers: [Record]
    var withHeader: Bool
    var rownum: Bool
    var zh: Bool
    var physical: Bool
    /// Added to a record's parsed line to give the DOCUMENT's line, and 0 for
    /// every input that is not a Markdown table. Both places a line reaches a
    /// caller -- `--json`'s `line` and `--physical`'s `@L` -- add it, because
    /// a number that is right in one of them and wrong in the other is worse
    /// than one that is wrong in both: the two would disagree and neither would
    /// say which was which. LM.
    /// 加到紀錄「解析出來的行號」上，就得到**文件**的行號；對每一個不是 Markdown 表的輸入是 0。
    /// 行號抵達呼叫端的**兩個**出口——`--json` 的 `line` 與 `--physical` 的 `@L`——都要加它，因為
    /// 「一個對、一個錯」比「兩個都錯」更糟：那樣兩者會互相矛盾，而沒有任何一方說得出哪個才對。LM。
    var mdLineOffset: Int = 0
    var a1: Bool
    var jsonASCII: Bool
    var enOnly: Bool
    var preserveRaw: Bool
    /// True when -A/-B/-C is in force. Those flags imply --filter, and a
    /// filtered stream of records normally needs no marking because every
    /// record in it matched. With context it does: the emitted records are a
    /// mixture, and without a mark the only trace that a match happened at all
    /// is the trailing `matched` count -- a bare number with nothing to attach
    /// it to.
    /// -A/-B/-C 生效時為 true。那些旗標隱含 --filter，而經過篩選的紀錄串流通常不需要
    /// 標記，因為裡面每一筆都是命中。有了上下文就需要了：送出的紀錄是混在一起的，
    /// 而少了標記，「曾經有命中」這件事唯一的痕跡就是末行的 matched 計數——一個沒有東西
    /// 可以掛上去的裸數字。
    var contextActive: Bool = false
}

protocol RecordEmitter: AnyObject {
    func begin(_ ctx: EmitContext) throws
    /// `matches` lists the 0-based field indices that matched, for the
    /// locating report. Empty means "this is a context or plain record".
    /// `matches` 是命中的 0-based 欄位索引，供定位報告使用；空的表示這是
    /// 上下文或一般紀錄。
    func emit(_ r: Record, matches: [Int], ctx: EmitContext) throws
    func gap(_ ctx: EmitContext) throws
    func end(_ ctx: EmitContext, records: Int, matched: Int) throws
}

func columnLabel(_ ctx: EmitContext, _ index: Int) -> String {
    guard let h = ctx.headers.first else { return "\(index + 1)" }
    let row = ctx.zh && ctx.headers.count > 1 ? ctx.headers[1] : h
    guard index < row.count else { return "\(index + 1)" }
    return baseName(headerName(row.fields[index]))
}

/// A1 notation is offered but never the default: CSV need not have a header
/// and its column count need not be constant, so making A1 primary would
/// make it a lie on exactly those files.
/// 提供 A1 記法但絕不作為預設：CSV 未必有標頭、欄數未必一致，把 A1 當主要
/// 格式會在那些檔案上變成謊言。
func a1Column(_ index: Int) -> String {
    var n = index
    var s = ""
    repeat {
        s = String(UnicodeScalar(UInt8(65 + n % 26))) + s
        n = n / 26 - 1
    } while n >= 0
    return s
}

func rownumHeaderFields(_ ctx: EmitContext, row: Int) -> Field {
    // A column added to the output must be named in BOTH header rows.
    // Without this the header would have one field fewer than the data --
    // which is the very "field count mismatch" the tool refuses to accept,
    // manufactured by the tool itself.
    // 輸出新增的欄位在兩列標頭都要有名字。少了這一步，標頭的欄數就會比資料
    // 少一——正是這支工具自己要擋的「欄數不符」，而且是它自己製造出來的。
    Field(value: [UInt8]((row == 1 ? "列號" : "rownum").utf8))
}

final class CSVEmitter: RecordEmitter {
    private let sink: ByteSink
    init(sink: ByteSink) { self.sink = sink }

    /// RS. Set for an --in-place rewrite (-hash, -encrypt, -decrypt): each
    /// record's LF is held until the next one, and the last is written only
    /// if the input's last record had one, the rule an edit follows (RK, RL).
    /// RS。給 --in-place 的改寫用（-hash、-encrypt、-decrypt）：每一筆的 LF 先扣著，等下一筆寫出
    /// 時才補；最後一筆的只有在輸入的最後一筆本來有時才寫，與編輯遵守的規則相同（RK、RL）。
    var inputEndedWithoutNewline: (() -> Bool)?
    private var heldLF = false
    private var heldIsEmpty = false

    private func write(_ bytes: [UInt8]) {
        guard inputEndedWithoutNewline != nil else { sink.write(bytes); return }
        if heldLF { sink.write([BYTE_LF]) }
        heldLF = bytes.last == BYTE_LF
        heldIsEmpty = heldLF && bytes.count == 1
        sink.write(heldLF ? Array(bytes.dropLast()) : bytes)
    }

    func begin(_ ctx: EmitContext) throws {
        guard ctx.withHeader else { return }
        for (i, h) in ctx.headers.enumerated() {
            var r = h
            if ctx.rownum { r.fields.insert(rownumHeaderFields(ctx, row: i), at: 0) }
            write(FieldEncoder.encodeRecord(r, format: ctx.format,
                                            preserveRaw: ctx.preserveRaw))
        }
    }

    func emit(_ r: Record, matches: [Int], ctx: EmitContext) throws {
        var rec = r
        if ctx.rownum {
            rec.fields.insert(Field(value: [UInt8]("\(r.number)".utf8)), at: 0)
        }
        // preserveRaw is per FIELD -- a field with no raw bytes falls back to
        // its value -- so adding a rownum column does not stop the other
        // columns being written as they arrived. Turning it off wholesale would
        // make `-r -rownum` quote differently from `-r` on the same file.
        // preserveRaw 是「逐欄位」的——沒有原樣位元組的欄位會退回它的值——因此多一個 rownum
        // 欄，不會讓其他欄位失去「照原樣寫出」。整體關掉它，`-r -rownum` 與 `-r` 對同一個檔案
        // 就會給出不同的引號。
        write(FieldEncoder.encodeRecord(rec, format: ctx.format,
                                        preserveRaw: ctx.preserveRaw))
    }

    /// grep prints `--` between non-adjacent blocks and so does csv2. It is
    /// documented as a separator rather than data, because a downstream
    /// script that treats it as a record gets one bogus row per block.
    /// grep 在不相鄰的區塊之間印 `--`，此處照做。它在說明中被標示為分隔線而
    /// 非資料，否則下游腳本每個區塊會多讀到一筆假的紀錄。
    func gap(_ ctx: EmitContext) throws { write([UInt8]("--\n".utf8)) }

    func end(_ ctx: EmitContext, records: Int, matched: Int) throws {
        if heldLF, let ended = inputEndedWithoutNewline, !ended() || heldIsEmpty {
            sink.write([BYTE_LF])
        }
    }
}

// reportEscape and lineEscape are defined in Support.swift; this is why they
// differ.
// 以下說明定義在 Support.swift 的 reportEscape 與 lineEscape 為何不同。
//
// reportEscape: the locating report is TAB-separated, one line per matching
// cell, and a value is arbitrary CSV content, so a raw TAB or newline in a
// cell breaks the format: more lines than hits, and `cut -f1` returning prose
// where an address belongs, at rc=0. It uses the backslash convention `.csv2`
// already uses, plus `\t` because TAB is the report's own delimiter, so a
// reader who knows the file format can already read the report.
// reportEscape：定位報告以 TAB 分隔、每個命中的儲存格一行，而值是任意的 CSV 內容，因此儲存格
// 裡原樣的 TAB 或換行會破壞格式：行數比命中多，`cut -f1` 在該是位址的地方回傳一段散文，rc=0。
// 它沿用 `.csv2` 既有的反斜線慣例，另加 `\t`——因為 TAB 是報告自己的分隔符——讓看得懂檔案格式
// 的人不必再學一套就能讀報告。
//
// lineEscape: the whole-message escape, deliberately narrower. It escapes
// what would end a line (newline, CR), TAB, and every other C0 control
// character and DEL as `\xNN`, so no entry can be forged by opening a second
// line and no future message has to remember to. It does NOT touch the
// backslash: one choke point cannot tell an author's prose from an
// interpolated value, and escaping prose breaks the messages that teach
// escaping (`\q` would print as `\\q`, and a reader following it writes the
// wrong value at rc=0). The value sites -- `redact`, the logged invocation,
// and a message quoting input back -- escape fully. Control characters ARE
// escaped because csv2's own prose contains none: every one in a message came
// from data, and raw they are live terminal control on stderr
// (`<ESC>[2K` erases the line it is printed on).
// lineEscape：整則訊息的跳脫，刻意比 reportEscape 窄。它跳脫會結束一行的東西（換行、歸位字元）、
// TAB，以及其餘每一個 C0 控制字元與 DEL（寫成 `\xNN`），讓任何一筆都無法靠開出第二行來偽造，
// 日後的訊息也不必記得要做。它**不**動反斜線：單一關卡分不出作者寫的散文與插進去的值，而跳脫
// 散文會弄壞那些「教你怎麼跳脫」的訊息（`\q` 會印成 `\\q`，照著寫的人會在 rc=0 下寫進錯的值）。
// 「值」的那些地方——`redact`、記入 log 的呼叫、把輸入引述回來的訊息——做完整跳脫。控制字元
// **要**跳脫，因為 csv2 自己的散文裡一個都沒有：訊息裡的每一個都來自資料，原樣送上 stderr 就是
// 活的終端機控制序列（`<ESC>[2K` 會擦掉它被印出的那一行）。

/// `-get r:c` prints ONE cell's value and nothing else -- no quoting, no
/// delimiter, no header, no address. The value as it was stored, decoded.
///
/// Not CSV, deliberately. A one-cell CSV row would need quoting whenever the
/// value contained a comma, and the caller would then have to decode it with
/// --json plus a selection plus an external parser. What a caller wants from
/// an address is the value.
///
/// A trailing newline, so `$(csv2 -get ...)` behaves like every other command
/// substitution -- the shell strips it. A value containing newlines comes back
/// containing them; nothing is escaped, because escaping would be a format, and
/// this is deliberately not one. If you need a value whose own newlines matter,
/// --json is the shape that can carry it unambiguously.
///
/// `-get r:c` 只印出「一格」的值，別的什麼都不印——沒有引號、沒有分隔符、沒有標頭、
/// 沒有位址。就是儲存時的值，解碼後。
/// 刻意不是 CSV。只有一格的 CSV 列，在值含逗號時仍需加引號，於是呼叫端還得用 --json 加選取
/// 加外部解析器再解碼一次。呼叫端要的是「值」。
/// 結尾帶一個換行，讓 `$(csv2 -get ...)` 的行為與其他命令替換一致（shell 會去掉它）。
/// 值本身含換行時就照樣帶著換行回來，不做任何跳脫——跳脫就是一種格式，而這裡刻意不是。
/// 若你需要一個「自身換行有意義」的值，--json 才是能明確承載它的形狀。
final class CellEmitter: RecordEmitter {
    private let sink: ByteSink
    private let column: String
    private var wrote = false
    init(sink: ByteSink, column: String) { self.sink = sink; self.column = column }

    func begin(_ ctx: EmitContext) throws {}

    func emit(_ r: Record, matches: [Int], ctx: EmitContext) throws {
        // A NUMBER needs no header, so a file with no header row (a
        // suffix-less file, say) can still be addressed as `1:1`. Only a NAME
        // needs one. Phase 8b.
        // 「數字」不需要標頭，因此沒有標頭列的檔案（例如沒有副檔名的檔案）仍然可以用 `1:1`
        // 定址。只有「名稱」需要標頭。第 8b 階段。
        let c: Int
        if let header = ctx.headers.first {
            c = try resolveColumn(column, header: header)
        } else if let n = Int(column), n >= 1 {
            c = n - 1
        } else {
            throw fault("-get \(column): this file has no header row, so a column can only be addressed by NUMBER here",
                        "-get \(column)：這個檔案沒有標頭列，因此在這裡只能以「編號」定址欄位")
        }
        guard c < r.count else {
            throw fault("record \(r.number) has \(r.count) fields; there is no field \(c + 1)",
                        "第 \(r.number) 筆有 \(r.count) 欄；沒有第 \(c + 1) 欄")
        }
        sink.write(r.fields[c].value)
        sink.write("\n")
        wrote = true
    }

    func gap(_ ctx: EmitContext) throws {}

    /// Out of range is an error, not an empty line. An empty line is what an
    /// EXISTING empty cell looks like, and a caller cannot tell the two apart
    /// -- so the one that means "your address was wrong" has to be the one that
    /// exits non-zero.
    /// 越界是錯誤，不是一個空行。空行正是「一個確實存在的空儲存格」的樣子，呼叫端分不出
    /// 兩者——因此「你的位址是錯的」那一個，必須是以非零結束的那一個。
    func end(_ ctx: EmitContext, records: Int, matched: Int) throws {
        if !wrote {
            throw fault("-get: no such record; the file has \(records) records",
                        "-get：沒有這一筆；本檔案有 \(records) 筆紀錄")
        }
    }
}

final class ReportEmitter: RecordEmitter {
    private let sink: ByteSink
    private let needle: [UInt8]
    init(sink: ByteSink, needle: [UInt8]) { self.sink = sink; self.needle = needle }

    func begin(_ ctx: EmitContext) throws {}

    func emit(_ r: Record, matches: [Int], ctx: EmitContext) throws {
        // One line per matching CELL, because the unit is a cell. Two matching
        // columns in one record are two different locations and print twice;
        // two occurrences inside one cell are one location and print once.
        // 每個命中的儲存格印一行，因為單位是儲存格。同一筆有兩欄命中就印兩行，
        // 那是兩個不同的位置；同一儲存格內出現兩次是同一個位置，只印一次。
        for idx in matches {
            // `0a` / `0b` for the two header rows, as the plan specifies. The
            // header does not take a data record number, so "record N" always
            // means the Nth record of DATA.
            // 兩列標頭分別是 `0a` / `0b`，如計畫所定。標頭不佔用資料的編號，
            // 因此「第 N 筆」永遠指第 N 筆資料。
            let label: String
            if let hr = r.headerRow {
                label = ctx.headers.count > 1 ? "0\(hr == 0 ? "a" : "b")" : "0"
            } else {
                label = "\(r.number)"
            }
            var addr = "\(label):\(idx + 1)"
            if ctx.physical { addr += "@L\(r.line + ctx.mdLineOffset)" }
            // The A1 row is the record number plus the header rows above it,
            // which is the row a spreadsheet puts the record on.
            //
            // Not the PHYSICAL line. The two are equal with one record per
            // line, but a record spanning lines still occupies ONE spreadsheet
            // row, because the quoted newline stays inside the cell -- and that
            // case is the only one where `--a1` offers anything `--physical`
            // does not. Not the record number alone either: A1 has no row 0,
            // and the header rows sit above the data.
            //
            // A1 的列號取「紀錄號 + 其上方的標頭列數」，那才是試算表放這筆紀錄的那一列。
            //
            // 不是「物理行號」。一筆一行時兩者相等，但跨行的紀錄在試算表裡仍然只佔「一列」，因為
            // 引號內的換行留在儲存格內——而那正是 `--a1` 唯一比 `--physical` 多給出東西的情況。
            // 也不是單用紀錄號：A1 記法沒有第 0 列，而標頭列在資料上方。
            if ctx.a1 {
                let a1Row = r.headerRow.map { $0 + 1 } ?? (r.number + ctx.headers.count)
                addr += " [\(a1Column(idx))\(a1Row)]"
            }
            // Both fields are escaped: a header name can contain a TAB just as
            // a value can, and one bad name would shift every column.
            // 兩個欄位都要跳脫：欄名與值一樣可能含 TAB，而一個壞掉的欄名會讓
            // 每一欄都位移。
            let name = reportEscape(columnLabel(ctx, idx))
            let value = reportEscape(echoValue(r.fields[idx].value, limit: 200))
            sink.write("\(addr)\t\(name)\t\(value)\n")
        }
    }

    func gap(_ ctx: EmitContext) throws {}
    func end(_ ctx: EmitContext, records: Int, matched: Int) throws {}
}

final class JSONEmitter: RecordEmitter {
    private let sink: ByteSink
    private let reportMode: Bool
    /// Set from the context on every emit, so `carry` can escape the way the
    /// caller asked without taking the context as a parameter through a
    /// throwing helper.
    /// 每次 emit 都由 context 設定，讓 `carry` 能以呼叫端要求的方式跳脫，而不必把 context
    /// 一路傳進一個會擲出錯誤的輔助函式。
    private var jsonASCIIFlag = false
    init(sink: ByteSink, reportMode: Bool) { self.sink = sink; self.reportMode = reportMode }

    func begin(_ ctx: EmitContext) throws {
        // SB. The header goes into the meta line, header_en and every record's
        // keys, so a header that is not UTF-8 came out as U+FFFD -- and a
        // record keyed by "" -- at rc 0. It is refused the way a value is.
        // SB。標頭會進入 meta 那一行、header_en 以及每一筆紀錄的鍵，所以不是 UTF-8 的標頭原本會以
        // U+FFFD 輸出——紀錄還以 "" 為鍵——rc 0。現在與值一樣拒絕。
        for (row, h) in ctx.headers.enumerated() {
            for (i, f) in h.fields.enumerated() where !JSONOut.canCarry(f.value) {
                throw fault(
                    "header row \(row + 1), field \(i + 1) is not valid UTF-8, and JSON is text: --json would put U+FFFD where those bytes are and key the records by it. The locating report names them in hex",
                    "第 \(row + 1) 列標頭第 \(i + 1) 欄不是合法的 UTF-8，而 JSON 是文字：--json 會在那些位元組的位置放上 U+FFFD，並以它作為紀錄的鍵。定位報告會以十六進位指出它們")
            }
        }
        // A record object keys `fields` by column name, and a JSON object
        // cannot hold two values under one key. Emitting both anyway produces a
        // duplicate key: syntactically permitted by RFC 8259, which leaves the
        // interpretation unspecified, and collapsed by every parser anybody
        // actually uses -- Python's json and JavaScript's JSON.parse both keep
        // the last and discard the first. The reader's parser destroys one
        // value before the reader ever sees it, unrecoverably.
        //
        // Refused, the same way an ambiguous address is refused, and pointing
        // at the shapes that can carry it. The report shape is unaffected: it
        // emits record, field, header_en and value per hit, so two columns with
        // one name are two lines, not one lost key.
        //
        // 一筆紀錄的物件以「欄名」作為 `fields` 的鍵，而一個 JSON 物件無法在同一個鍵下
        // 放兩個值。照樣輸出的結果是重複鍵：RFC 8259 在語法上允許（它把「如何解讀」列為
        // 未定義），而實際上每一個有人在用的解析器都會把它收合——Python 的 json 與
        // JavaScript 的 JSON.parse 都留下最後一個、丟掉第一個。讀者的解析器會在讀者看到之前
        // 就毀掉其中一個值，而且無法取回。
        // 因此拒絕，方式與拒絕一個有歧義的位址相同，並指出承載得了它的那些形狀。報告形狀
        // 不受影響：它每個命中輸出 record、field、header_en 與 value，因此兩個同名欄位是
        // 兩行，而不是一個被丟掉的鍵。
        if !reportMode, let header = ctx.headers.first {
            var seen = Set<String>()
            for f in header.fields {
                let n = baseName(headerName(f))
                if !seen.insert(n).inserted {
                    throw fault(
                        "--json keys each record by column name, and \"\(n)\" names more than one column, so one value would be lost when the line is parsed; read it without --json, or use -contains --json which reports each hit separately",
                        "--json 以欄名作為每一筆的鍵，而「\(n)」指向不只一個欄位，於是該行被解析時會遺失一個值；請不加 --json 讀取，或改用 -contains --json——它會分別回報每一個命中")
                }
            }
        }
        // JSON Lines, not one big array, so it streams -- consistent with
        // `-so` promising not to buffer the whole output.
        // 採 JSON Lines 而非一個大陣列，如此才能串流——與 `-so` 承諾不緩衝整份
        // 輸出一致。
        let fields = ctx.headers.first?.count ?? 0
        // Which columns are protected, and how. The CSV header carries the
        // marker (`license:hash`, `license:hmac:<fp>`, `license:enc:…`) but the
        // JSON keys are the clean names, so without this a JSON consumer cannot
        // tell a masked column from a plain one -- and the whole point of this
        // meta line is that a caller can assert what it is reading instead of
        // accepting a wrong guess.
        // 哪些欄位受保護、以哪一種方式。CSV 標頭帶著標記（`license:hash`、
        // `license:hmac:<fp>`、`license:enc:…`），但 JSON 的鍵是乾淨的欄名，
        // 因此少了這一項，JSON 的消費端分不出被遮蔽的欄位與一般欄位——而這行
        // metadata 的全部意義，就是讓呼叫端能斷言自己讀到的是什麼，而不是接受
        // 一個猜錯的解析。
        var protected: [String] = []
        for f in ctx.headers.first?.fields ?? [] {
            let n = headerName(f)
            if EncMarker.parse(n) != nil {
                protected.append("\(JSONOut.string([UInt8](baseName(n).utf8), asciiOnly: ctx.jsonASCII)):\"enc\"")
            } else if n.hasSuffix(":hash") {
                protected.append("\(JSONOut.string([UInt8](baseName(n).utf8), asciiOnly: ctx.jsonASCII)):\"hash\"")
            } else if n.range(of: ":hmac:", options: .backwards) != nil {
                protected.append("\(JSONOut.string([UInt8](baseName(n).utf8), asciiOnly: ctx.jsonASCII)):\"hmac\"")
            }
        }
        let prot = protected.isEmpty ? "" : ",\"protected\":{" + protected.joined(separator: ",") + "}"
        // The second header row, on the one format that has one.
        //
        // A record object keys `fields` by the FIRST header row, so without
        // this the second row of a `.csv2` has no way out through --json.
        // `--json` carries both names: a consumer that wants one can pick, and
        // one that wants the other cannot invent it. Round 77, JN.
        //
        // It goes on the meta line rather than into every record: the names do
        // not vary by record, and repeating them 450,000 times to carry three
        // strings would be the kind of output this tool refuses elsewhere. An
        // ARRAY, not an object, because the second row is positional -- it can
        // legitimately repeat a name, which is exactly what an object cannot
        // hold, and refusing a file for that would be a new refusal invented to
        // serve a serialisation choice.
        //
        // `.csv` gets no `header_zh`: it has one header row.
        //
        // 第二列標頭，寫在唯一有第二列的那個格式上。
        // 一筆紀錄的物件是以「第一列標頭」為鍵的，因此少了這一項，`.csv2` 的第二列就沒有任何
        // 出口經由 --json 出來。`--json` 帶著兩個名字：只想要其中一個的消費端可以自己挑，而想要
        // 另一個的沒辦法自己發明。第 77 回合，JN。
        // 它放在 meta 行而不是每一筆裡：那些名字不隨紀錄變化，為了三個字串重複 45 萬次，正是
        // 這個工具在別處會拒絕的那種輸出。用「陣列」而不是物件，因為第二列是按位置的——它可以
        // 合法地重複同一個名字，而那恰好是物件裝不下的；為了一個序列化的選擇去發明一條新的拒絕，
        // 不成立。
        // `.csv` 沒有 `header_zh`：它只有一列標頭。
        //
        // The ENGLISH header, positionally, for every format. The keys of
        // `fields` carry the names but not the ORDER: a JSON object's keys
        // have no defined order, so a consumer that decodes a record into a
        // dictionary loses it (and draws columns alphabetically). With
        // `header_zh` positional and this one missing, a consumer could get
        // the Chinese order and not the English. LI.
        //
        // **英文標頭，依位置**，每種格式都有。`fields` 的鍵帶著名字，卻不帶**順序**：JSON 物件的
        // 鍵沒有定義順序，因此把紀錄解成字典的消費者會失去它（於是依字母序畫出欄位）。若
        // `header_zh` 是位置性的而這一項不在，消費者就拿得到中文順序、拿不到英文順序。LI。
        var en = ""
        if let first = ctx.headers.first {
            let names = first.fields.map {
                JSONOut.string($0.value, asciiOnly: ctx.jsonASCII)
            }
            en = ",\"header\":[" + names.joined(separator: ",") + "]"
        }
        var zh = ""
        if ctx.headers.count > 1 {
            let names = ctx.headers[1].fields.map {
                JSONOut.string($0.value, asciiOnly: ctx.jsonASCII)
            }
            zh = ",\"header_zh\":[" + names.joined(separator: ",") + "]"
        }
        sink.write("{\"meta\":{\"format\":\"\(ctx.format.rawValue)\",\"headers\":\(ctx.headers.count),\"fields\":\(fields)\(en)\(zh)\(prot)}}\n")
    }

    /// Refused rather than substituted. JSON is text, so a byte sequence that
    /// is not valid UTF-8 cannot be carried: Swift's decoder puts U+FFFD in
    /// its place and the line stays valid JSON, which is data loss that looks
    /// exactly like success. `-get` hands back the bytes and the locating
    /// report says `<non-UTF-8: 63 61 66 e9>`.
    /// 拒絕，而不是替換。JSON 是文字，因此一段不是合法 UTF-8 的位元組載不進去：Swift 的
    /// 解碼器會放一個 U+FFFD 進去，而那一行仍然是合法的 JSON——那是一種「看起來與成功完全
    /// 相同」的資料遺失。`-get` 交還的是位元組，定位報告會寫 `<non-UTF-8: 63 61 66 e9>`。
    private func carry(_ bytes: [UInt8], record: Int, field: Int) throws -> String {
        guard JSONOut.canCarry(bytes) else {
            throw fault(
                "record \(record), field \(field) is not valid UTF-8, and JSON is text: --json would put U+FFFD where those bytes are and the line would still look right. -get returns the bytes, and the locating report names them in hex",
                "第 \(record) 筆第 \(field) 欄不是合法的 UTF-8，而 JSON 是文字：--json 會在那些位元組的位置放上 U+FFFD，而那一行看起來仍然沒問題。要位元組請用 -get，定位報告則會以十六進位指出它們")
        }
        return JSONOut.string(bytes, asciiOnly: jsonASCIIFlag)
    }

    func emit(_ r: Record, matches: [Int], ctx: EmitContext) throws {
        jsonASCIIFlag = ctx.jsonASCII
        if reportMode {
            for idx in matches {
                var parts = ["\"record\":\(r.number)", "\"field\":\(idx + 1)"]
                // Which header row, when the hit IS in a header row: the same
                // `0a` / `0b` the locating report uses, because `"record":0`
                // alone cannot tell the English title row from the Chinese one.
                // 命中「就在標頭列裡」時，是哪一列：與定位報告相同的 `0a` / `0b`，因為光是
                // `"record":0` 分不出英文標題列與中文標題列。
                if let hr = r.headerRow {
                    let label = (ctx.headers.count > 1) ? (hr == 0 ? "0a" : "0b") : "0"
                    parts.append("\"header_row\":\"\(label)\"")
                }
                if let h = ctx.headers.first, idx < h.count {
                    parts.append("\"header_en\":\(JSONOut.string(h.fields[idx].value, asciiOnly: ctx.jsonASCII))")
                }
                if ctx.headers.count > 1, idx < ctx.headers[1].count {
                    parts.append("\"header_zh\":\(JSONOut.string(ctx.headers[1].fields[idx].value, asciiOnly: ctx.jsonASCII))")
                }
                parts.append("\"value\":\(try carry(r.fields[idx].value, record: r.number, field: idx + 1))")
                parts.append("\"line\":\(r.line + ctx.mdLineOffset)")
                sink.write("{" + parts.joined(separator: ",") + "}\n")
            }
            return
        }
        var parts = ["\"record\":\(r.number)", "\"line\":\(r.line + ctx.mdLineOffset)"]
        // Only when context is on. Without it every emitted record matched, so
        // the key would be constant true on every line -- noise that a consumer
        // has to read and can never learn anything from.
        // 只在有上下文時加。沒有上下文時，送出的每一筆都是命中，這個鍵會在每一行都是
        // 固定的 true——那是消費端必須讀、卻永遠學不到東西的雜訊。
        if ctx.contextActive {
            parts.append("\"match\":\(matches.isEmpty ? "false" : "true")")
        }
        var cells: [String] = []
        for (i, f) in r.fields.enumerated() {
            let key = ctx.headers.first.map { i < $0.count ? baseName(headerName($0.fields[i])) : "\(i + 1)" } ?? "\(i + 1)"
            cells.append("\(JSONOut.string([UInt8](key.utf8), asciiOnly: ctx.jsonASCII)):\(try carry(f.value, record: r.number, field: i + 1))")
        }
        parts.append("\"fields\":{" + cells.joined(separator: ",") + "}")
        sink.write("{" + parts.joined(separator: ",") + "}\n")
    }

    func gap(_ ctx: EmitContext) throws {}

    /// The record count cannot be in the FIRST meta line without reading the
    /// whole input before writing anything, which is the streaming guarantee
    /// the plan makes a hard requirement. So the count comes last, in a
    /// second meta line, rather than the guarantee being quietly dropped.
    /// 紀錄總數無法放進第一行 metadata，除非先讀完整份輸入才開始輸出——而那正是
    /// 計畫列為硬需求的串流保證。因此總數放在最後一行的第二個 metadata 中，
    /// 而不是安靜地放棄那個保證。
    func end(_ ctx: EmitContext, records: Int, matched: Int) throws {
        sink.write("{\"meta\":{\"records\":\(records),\"matched\":\(matched)}}\n")
    }
}

final class MarkdownEmitter: RecordEmitter {
    private let sink: ByteSink
    private var wroteHeader = false
    private let pretty: Bool
    private let prettyMaxBytes: Int
    /// Only used by --pretty. Column widths cannot be known until every row
    /// has been seen, so aligning means holding the table. That is the trade
    /// the flag makes, and it is why it is not the default.
    /// 只有 --pretty 會用到。欄寬要看過每一列才知道，因此對齊就等於必須持有整張
    /// 表。這就是這個旗標所做的取捨，也是它不作為預設的原因。
    private var buffered: [[String]] = []
    private var bufferedBytes = 0
    private var headerCells: [String] = []
    /// `preserve` needs the lines the input table arrived on. Absent when the
    /// input was not Markdown, and absent is exactly when `preserve` renders
    /// as `compact` -- there is no layout to keep, which is what "preserve"
    /// means with nothing to preserve.
    /// `preserve` 需要輸入表送達時的那些原始行。輸入不是 Markdown 時它不存在，而「不存在」正是
    /// `preserve` 以 `compact` 算繪的時候——沒有排版可以保留，那就是「保留」在無物可保留時的意思。
    private var layout: MarkdownLayout?

    init(sink: ByteSink, pretty: Bool = false, layout: MarkdownLayout? = nil) {
        self.sink = sink
        self.pretty = pretty
        self.layout = layout
        if let v = ProcessInfo.processInfo.environment["CSV2_PRETTY_MAX_BYTES"], let n = Int(v), n > 0 {
            self.prettyMaxBytes = n
        } else {
            self.prettyMaxBytes = 16 * 1024 * 1024
        }
    }

    private func prettyLimit() -> Int { prettyMaxBytes }

    private func carry(_ bytes: [UInt8], where_: String, whereZh: String) throws -> String {
        guard MarkdownOut.canCarry(bytes) else {
            throw fault(
                "-md cannot carry non-UTF-8 bytes in \(where_) (Markdown is UTF-8 text; substituting U+FFFD would lose bytes silently). Convert the input to UTF-8 first, e.g. iconv -f <encoding> -t UTF-8",
                "-md 無法在 \(whereZh) 承載非 UTF-8 位元組（Markdown 是 UTF-8 文字；換成 U+FFFD 會靜默遺失位元組）。請先將輸入轉成 UTF-8，例如 iconv -f <編碼> -t UTF-8")
        }
        return MarkdownOut.cell(bytes)
    }

    func begin(_ ctx: EmitContext) throws {
        var names: [String] = []
        // The generated column follows the same rule as every other one: `--zh`
        // gives the Chinese name, `--en` the English, neither joins both -- and
        // a ONE-header `.csv` never joins, since its other cells are plain.
        // 這個「生成的」欄位遵守與其他每一欄相同的規則：`--zh` 給中文、`--en` 給英文，都不給
        // 才合併——而「只有一列標頭」的 `.csv` 永遠不合併，因為它其他的格都是純文字。
        if ctx.rownum {
            names.append(ctx.zh ? "列號"
                       : ctx.enOnly || (ctx.headers.count < 2) ? "rownum"
                       : "rownum<br>列號")
        }
        // A file with no header row has no table shape. Keyed on the header
        // itself, not on `-t`: with `-t` given and no header, the output would
        // be `||` and `||`, a document csv2 refuses to read, at rc=0. Round 78,
        // JX.
        // 一個沒有標頭列的檔案沒有「表」的形狀。這裡判斷的是標頭本身，而不是 `-t`：給了 `-t`
        // 卻沒有標頭時，輸出會是 `||` 與 `||`——一份 csv2 自己拒讀的文件，而且 rc=0。第 78 回合，JX。
        guard let hdr = ctx.headers.first, hdr.count > 0 else {
            throw fault(
                "-md needs a header row to name the columns, and this file has none. A file with no suffix is one column of lines; give it a destination with a .csv or .csv2 suffix first, or pass --headers 1 to read it as CSV",
                "-md 需要一列標頭來為欄位命名，而這個檔案沒有。沒有副檔名的檔案是一欄的行清單；請先給它一個 .csv 或 .csv2 副檔名的目的地，或以 --headers 1 把它當成 CSV 讀")
        }
        for i in 0..<hdr.count {
            // A Markdown table has ONE header row and .csv2 has two. Merging
            // them into one cell with <br> matches how this project's docs
            // already present both languages side by side.
            // Markdown 表格只有一列標頭而 .csv2 有兩列。以 <br> 併入同一個
            // 儲存格，與本專案文件雙語並列的既有習慣一致。
            let en = try carry(ctx.headers[0].fields[i].value,
                               where_: "header row 0a, field \(i + 1)",
                               whereZh: "標頭第 0a 列第 \(i + 1) 欄")
            if ctx.headers.count > 1 && i < ctx.headers[1].count {
                let zh = try carry(ctx.headers[1].fields[i].value,
                                   where_: "header row 0b, field \(i + 1)",
                                   whereZh: "標頭第 0b 列第 \(i + 1) 欄")
                // --zh Chinese only, --en English only, neither merges both.
                // --zh 只取中文、--en 只取英文，都不給則兩者合併。
                names.append(ctx.zh ? zh : (ctx.enOnly ? en : "\(en)<br>\(zh)"))
            } else {
                names.append(en)
            }
        }
        wroteHeader = true
        if pretty {
            headerCells = names
            return
        }
        // The header and the separator come from the source when they are
        // unchanged. The separator especially: --pretty widens `|---|` to
        // `|------|`, so even a run that edits nothing rewrites it, and that
        // line carries no data at all -- it is pure formatting, and rewriting
        // it is pure diff noise.
        // 標頭與分隔列在沒有改變時取自來源。分隔列尤其如此：--pretty 會把 `|---|` 加寬成
        // `|------|`，因此即使一次什麼都沒編輯的執行也會重寫它，而那一行根本不承載任何資料
        // ——它純粹是格式，重寫它純粹是 diff 雜訊。
        if let lay = layout, let orig = lay.header[names] {
            sink.write(orig + "\n")
            sink.write((lay.separator.isEmpty
                        ? "|" + names.map { _ in "---" }.joined(separator: "|") + "|"
                        : lay.separator) + "\n")
            return
        }
        sink.write("|" + names.joined(separator: "|") + "|\n")
        sink.write("|" + names.map { _ in "---" }.joined(separator: "|") + "|\n")
    }

    func emit(_ r: Record, matches: [Int], ctx: EmitContext) throws {
        var cells: [String] = []
        if ctx.rownum { cells.append("\(r.number)") }
        // Each cell goes through Foundation (MarkdownOut.cell), and on Darwin
        // what it leaves autoreleased is freed only when a pool drains; without
        // one here a streaming -md held it for the whole run, about 10 MB more
        // on a 3.3 MB input on macOS x86_64 (SP, T19d).
        // 每個儲存格都會經過 Foundation（MarkdownOut.cell），在 Darwin 上它留下的 autoreleased 物件
        // 要等 pool 排空才會釋放；這裡沒有 pool 時，串流的 -md 會把它們留到整趟執行結束，在 macOS
        // x86_64 上 3.3 MB 的輸入多了約 10 MB（SP，T19d）。
        let rendered: [String] = try Platform.drainingPool {
            try r.fields.enumerated().map { (i, f) in
                try carry(f.value,
                          where_: "record \(r.number), field \(i + 1)",
                          whereZh: "第 \(r.number) 筆第 \(i + 1) 欄")
            }
        }
        cells.append(contentsOf: rendered)
        if pretty {
            for c in cells { bufferedBytes += c.utf8.count }
            // Refuse above the limit rather than try and get killed. --pretty
            // has already given up streaming, so on a large file the failure
            // mode is the OOM killer, not slowness -- and a process that is
            // killed leaves no message at all.
            // 超過上限時拒絕，而不是硬做然後被殺掉。--pretty 已經放棄串流，因此
            // 在大檔案上的失敗模式是被 OOM killer 終結而非變慢——而被殺掉的行程
            // 不會留下任何訊息。
            if bufferedBytes > prettyLimit() {
                throw fault(
                    "-md --pretty has to hold the whole table to align it, and this one is over \(prettyLimit()) bytes; drop --pretty (a Markdown renderer produces the same table from it -- a terminal does not, it will be ragged) or raise CSV2_PRETTY_MAX_BYTES",
                    "-md --pretty 必須持有整張表才能對齊，而這一張超過 \(prettyLimit()) 位元組；請拿掉 --pretty（Markdown 算出來是同一張表——終端機裡則不是，它會參差不齊），或調高 CSV2_PRETTY_MAX_BYTES")
            }
            buffered.append(cells)
            return
        }
        // A row whose values are unchanged goes back as the line it came in
        // on. A row that WAS edited is rendered compact -- its line no longer
        // describes it, and padding it to the old width would be inventing
        // formatting for a value that was never there.
        // 值沒有改變的列，會以它送進來時的那一行寫回去。被編輯過的列則以 compact 算繪——它原本
        // 那一行已經描述不了它了，而把它補齊到舊的寬度，等於替一個從來不存在的值發明格式。
        if var lay = layout, var originals = lay.rows[cells], !originals.isEmpty {
            let orig = originals.removeFirst()
            lay.rows[cells] = originals
            layout = lay
            sink.write(orig + "\n")
            return
        }
        sink.write("|" + cells.joined(separator: "|") + "|\n")
    }

    func gap(_ ctx: EmitContext) throws {}

    func end(_ ctx: EmitContext, records: Int, matched: Int) throws {
        guard pretty else { return }
        let n = max(headerCells.count, buffered.map { $0.count }.max() ?? 0)
        var widths = [Int](repeating: 0, count: n)
        for (i, c) in headerCells.enumerated() { widths[i] = max(widths[i], DisplayWidth.of(c)) }
        for row in buffered {
            for (i, c) in row.enumerated() where i < n {
                widths[i] = max(widths[i], DisplayWidth.of(c))
            }
        }
        // Report the widths under -debug. Display width is the whole point of
        // --pretty, and without this a reader checking the alignment has to
        // reimplement the measurement -- and when the reimplementation is
        // wrong, the tool is what looks wrong. Round 40.
        //
        // 在 -debug 下把欄寬報出來。顯示寬度是 --pretty 的全部意義；少了這一行，想檢查對齊的
        // 讀者只能自己重新實作量測——而當出錯的是那個重新實作時，看起來錯的會是這支工具。第 40 回合。
        Logger.shared.debug("pretty: column display widths \(widths) (columns, not bytes or characters)")

        func line(_ cells: [String]) -> String {
            var out = "|"
            for i in 0..<n {
                let c = i < cells.count ? cells[i] : ""
                out += " " + DisplayWidth.pad(c, to: widths[i]) + " |"
            }
            return out + "\n"
        }
        sink.write(line(headerCells))
        var sep = "|"
        for i in 0..<n { sep += String(repeating: "-", count: widths[i] + 2) + "|" }
        sink.write(sep + "\n")
        for row in buffered { sink.write(line(row)) }
    }
}

// ---------------------------------------------------------------------
// MARK: - Column transforms / 欄位轉換
// ---------------------------------------------------------------------

enum CellTransform {
    case none
    case encrypt(columns: [Int], key: [UInt8], fingerprint: String, salt: [UInt8], names: [String])
    case decrypt(columns: [Int], keys: [[UInt8]], names: [String])
    /// `key` nil means plain SHA-256: deterministic, so equal values still
    /// compare equal, and dictionary-attackable for exactly that reason. With a
    /// key it is HMAC-SHA256: still deterministic, but an attacker without the
    /// key cannot build the dictionary.
    /// `key` 為 nil 時是純 SHA-256：確定性的，因此相等的值仍然相等——也正因為
    /// 確定性，它可被字典攻擊。給了金鑰則是 HMAC-SHA256：同樣是確定性的，但沒有
    /// 金鑰的攻擊者建不出那份字典。
    case hash(columns: [Int], key: [UInt8]?, fingerprint: String?)

    /// The columns this transform touches, whichever it is. Used to refuse a
    /// transform aimed at a column `-delete -col` is removing -- a check that
    /// would otherwise have to repeat the case list and would fall out of date
    /// the first time a fourth transform is added.
    /// 不論是哪一種轉換，它所觸及的欄位。用於拒絕「針對正被 -delete -col 移除之欄位」
    /// 的轉換——否則那個檢查得把 case 列表再抄一次，而在加入第四種轉換的當下就會過時。
    var columns: [Int] {
        switch self {
        case .none: return []
        case .encrypt(let c, _, _, _, _): return c
        case .decrypt(let c, _, _): return c
        case .hash(let c, _, _): return c
        }
    }

    var flagName: String {
        switch self {
        case .none: return ""
        case .encrypt: return "-encrypt"
        case .decrypt: return "-decrypt"
        case .hash: return "-hash"
        }
    }
}

/// Ciphertext must become text, since CSV is a text format. base64's alphabet
/// (A-Za-z0-9+/=) contains no comma, quote or newline, so it needs no further
/// escaping. The cell grows: nonce 12 + tag 16, then 4/3 for base64.
/// 密文必須編碼成文字，因為 CSV 是文字格式。base64 的字元集（A-Za-z0-9+/=）
/// 不含逗號、引號或換行，因此不需額外跳脫。儲存格會變長：nonce 12 + 標籤 16，
/// 再乘上 base64 的 4/3。
func applyTransform(_ t: CellTransform, to record: inout Record, header: Record) throws {
    switch t {
    case .none:
        return

    case .encrypt(let cols, let key, _, _, let names):
        for (n, c) in cols.enumerated() {
            guard c < record.count else { continue }
            // A fresh nonce every time. Reusing one destroys ChaCha20-Poly1305
            // entirely, so this is not optional -- and it is why the same
            // plaintext gives different ciphertext on every run.
            // 每次都用新的 nonce。重用會徹底摧毀 ChaCha20-Poly1305，因此這不是
            // 選項——也正因如此，同樣的明文每次會產生不同的密文。
            let nonce = cryptoRandomBytes(12)
            let aad = [UInt8](names[n].utf8)
            let sealed = ChaChaPoly.seal(plaintext: record.fields[c].value,
                                         key: key, nonce: nonce, aad: aad)
            var blob = nonce
            blob.append(contentsOf: sealed.ciphertext)
            blob.append(contentsOf: sealed.tag)
            record.fields[c].set([UInt8](B64.encode(blob).utf8))
        }

    case .decrypt(let cols, let keys, let names):
        for (n, c) in cols.enumerated() {
            let key = keys[n]
            guard c < record.count else { continue }
            let text = decodeUTF8(record.fields[c].value) ?? ""
            guard let blob = B64.decode(text), blob.count >= 28 else {
                throw fault(
                    "record \(record.number), column \(names[n]): not a valid encrypted cell",
                    "第 \(record.number) 筆，欄位 \(names[n])：不是合法的加密儲存格")
            }
            let nonce = Array(blob[0..<12])
            let tag = Array(blob[(blob.count - 16)...])
            let ct = Array(blob[12..<(blob.count - 16)])
            guard let plain = ChaChaPoly.open(ciphertext: ct, tag: tag, key: key,
                                              nonce: nonce, aad: [UInt8](names[n].utf8)) else {
                // The AEAD tag is what SHA-256 could never give: a tampered
                // cell FAILS instead of quietly decrypting to something wrong.
                //
                // What it cannot give is WHICH thing was wrong: a wrong key, an
                // altered cell, and an altered header (a stored fingerprint
                // rewritten to match a wrong key defeats the O(1) pre-check)
                // fail identically, so all three are named. The record number
                // is where the failure was DETECTED, said plainly, because
                // elsewhere `record N` promises to be where the fault is.
                //
                // AEAD 的認證標籤帶來 SHA-256 給不了的性質：被竄改的儲存格會失敗，而不是
                // 安靜地還原出錯誤的內容。
                //
                // 它給不了的是「錯的是哪一個」：金鑰不對、儲存格被改、標頭被改（把存起來的指紋
                // 改寫成錯金鑰導出的值，就能繞過 O(1) 預檢）三者失敗的樣子一模一樣，因此三個都寫出來。
                // 紀錄編號是「偵測到失敗的位置」，這一點要明講，因為在別處 `record N` 承諾的是出問題的地方。
                throw fault(
                    "authentication failed at record \(record.number), column \(names[n]) -- that is where it was DETECTED, not necessarily where the fault is. Any of three produce this and the tag cannot tell them apart: the key is not the one this column was encrypted with, the cell was altered after encryption, or the column's header was altered. Check the header first if you have a key you believe in",
                    "認證失敗，位置在第 \(record.number) 筆、欄位 \(names[n])——那是「偵測到」的地方，未必是出問題的地方。有三種情況會產生一模一樣的結果，而認證標籤分辨不出來：金鑰不是當初加密這一欄所用的那一把、儲存格在加密後被改動、或該欄的標頭被改動。若你確信手上的金鑰是對的，請先檢查標頭")
            }
            record.fields[c].set(plain)
        }

    case .hash(let cols, let key, _):
        for c in cols where c < record.count {
            // SHA-256 hashes the STORED bytes, not a normalised form. The same
            // "looks identical" string therefore hashes differently in an NFD
            // file and an NFC file -- documented, because otherwise a
            // cross-platform hash comparison shows a false mismatch for a
            // reason nobody can see.
            // SHA-256 雜湊的是已儲存的位元組，不是正規化後的形式。因此同一個
            // 「看起來一樣」的字串在 NFD 與 NFC 檔案上會得到不同的雜湊——這要
            // 寫進說明，否則跨平台比對雜湊會得到假的不相符，而原因完全看不出來。
            // Unkeyed SHA-256 masks a value only as well as its value space is
            // large. `license`, `status`, `category` -- the columns people
            // reach for masking on -- have a handful of possible values, so a
            // dictionary recovers them in seconds. With a key the same
            // determinism survives and the dictionary does not.
            // 無金鑰的 SHA-256，其遮蔽效果只取決於值空間有多大。`license`、
            // `status`、`category`——正是人們會拿來遮蔽的那些欄位——可能的值只有
            // 少數幾個，一份字典幾秒鐘就能還原。給了金鑰，確定性仍在，而字典不再管用。
            let digest = key.map { HMACSHA256.authenticate(record.fields[c].value, key: $0) }
                ?? SHA256.hash(record.fields[c].value)
            record.fields[c].set([UInt8](digest.map { String(format: "%02x", $0) }.joined().utf8))
        }
    }
}

/// Any column the FILE says is protected joins the redaction set, whatever this
/// run is doing.
///
/// Taking the set only from the columns being transformed right now is not
/// enough: `-update 1:secret NEW` on a file whose header reads
/// `secret:hmac:d6c8da42` would write NEW to the log in the clear.
///
/// The header is the file's own statement about which columns hold secrets. It
/// outlives any single invocation, and it is the only thing that can be right
/// about a file the caller did not create.
///
/// 任何「檔案自己說它受保護」的欄位都會進入遮蔽集合，不論這次執行在做什麼。
/// 只依「本次要轉換的欄位」填入這個集合是不夠的：對標頭寫著 `secret:hmac:d6c8da42` 的檔案
/// 執行 `-update 1:secret NEW`，會把 NEW 明文寫進 log。
/// 標頭是檔案自己對「哪些欄位存放秘密」的陳述。它比任何單次呼叫都活得久，而且它是唯一
/// 可能對「一個不是呼叫者建立的檔案」說得準的東西。
/// One predicate for "the file's own header says this column holds a
/// transformed value". Two things depend on it and they must not drift: what
/// the log redacts, and what an edit is refused on. If they differ, a value
/// the log declines to print can be written into a column it destroys.
/// 「檔案自己的標頭說這一欄存放的是轉換過的值」——只有一個謂詞。有兩件事依賴它，而它們
/// 不能各走各的：log 要遮蔽什麼，以及編輯要在什麼上面被拒絕。兩者若不同，一個 log 拒絕
/// 印出來的值，就可能被寫進一個它會摧毀的欄位。
func headerDeclaresProtected(_ name: String) -> Bool {
    EncMarker.parse(name) != nil
        || name.hasSuffix(":hash")
        || name.range(of: ":hmac:", options: .backwards) != nil
}

/// The columns this file declares transformed, as (index, visible name), plus
/// whether any of them is encrypted rather than hashed. The two consequences
/// are different and the messages below have to say the one that applies.
/// 本檔案宣告為已轉換的欄位，以 (索引, 可見欄名) 表示，另附「其中是否有加密而非雜湊的」。
/// 兩者的後果不同，而下面的訊息必須說出適用的那一個。
func protectedColumns(_ header: Record) -> (columns: [(Int, String)], anyEncrypted: Bool) {
    var cols: [(Int, String)] = []
    var enc = false
    for (i, f) in header.fields.enumerated() {
        let n = headerName(f)
        guard headerDeclaresProtected(n) else { continue }
        if EncMarker.parse(n) != nil { enc = true }
        cols.append((i, baseName(n)))
    }
    return (cols, enc)
}

/// Writing a raw value into a cell of a column the file declares transformed.
/// Shared so `-update` and `-delete -cell` cannot say different things about
/// the same situation.
/// 把原始值寫進「檔案宣告為已轉換」的欄位中的一格。共用，好讓 `-update` 與
/// `-delete -cell` 不會對同一個情況說出不同的話。
func rawCellWriteRefusal(targets: [String], anyEncrypted: Bool) -> CSV2Error {
    let why = anyEncrypted
        ? "a raw value written there cannot be decrypted, and it takes the whole column with it: -decrypt stops at that cell, so records this edit never touched can no longer be read either"
        : "a raw value written there would sit in a hashed column looking like a hash, and nothing can detect it -- a hash cannot be checked against the value it replaced"
    let whyZh = anyEncrypted
        ? "寫進去的原始值解不開，而且會連整欄一起帶走：-decrypt 會停在那一格，於是這次編輯從未碰過的紀錄也一起讀不回來"
        : "寫進去的原始值會待在一個雜湊欄位裡、看起來就像一個雜湊，而沒有任何東西能發現它——雜湊無法拿來與它所取代的值比對"
    let fix = anyEncrypted
        ? "Decrypt to a file first, edit that, then encrypt it again."
        : "Hashing is one way, so this file cannot be edited back: change the source the hash was made from and hash it again."
    let fixZh = anyEncrypted
        ? "請先解密成一個檔案、改那一份，再重新加密。"
        : "雜湊是單向的，因此這個檔案改不回去：請修改當初拿來雜湊的來源，再雜湊一次。"
    return fault(
        "\(targets.sorted().joined(separator: ", ")) targets a column this file declares transformed; \(why). \(fix)",
        "\(targets.sorted().joined(separator: "、")) 指向一個「本檔案宣告為已轉換」的欄位；\(whyZh)。\(fixZh)")
}

/// Writing a whole raw ROW into such a file. Separate from the cell case
/// because the caller did not aim at the protected column -- the row simply
/// has a field for it, and there is no value they could have supplied that
/// would be right, since the transform needs the key the header only
/// fingerprints. Defect W.
/// 把一整列原始資料寫進這樣的檔案。與「單格」分開，因為呼叫者並不是瞄準那個受保護欄位——
/// 那一列只是剛好有它的一欄，而且**沒有任何他們給得出的值會是對的**，因為那個轉換需要金鑰，
/// 而標頭裡只有金鑰的指紋。缺陷 W。
func rawRowWriteRefusal(verbs: [String], columns: [String], anyEncrypted: Bool) -> CSV2Error {
    let what = anyEncrypted ? "encrypted" : "hashed"
    let whatZh = anyEncrypted ? "加密" : "雜湊"
    let tail = anyEncrypted
        ? "and the whole column stops being decryptable, not just the new record"
        : "and it would sit there looking like a hash, with nothing able to detect it"
    let tailZh = anyEncrypted
        ? "而且失去解密能力的是整欄，不只是新加的那一筆"
        : "而且它會待在那裡、看起來就像一個雜湊，沒有任何東西能發現"
    return fault(
        "\(verbs.sorted().joined(separator: ", ")) writes a whole record into a file whose column \(columns.joined(separator: ", ")) is \(what); the new record's value for it would be stored raw, \(tail). Build the record in an untransformed copy and transform that.",
        "\(verbs.sorted().joined(separator: "、")) 要把一整筆寫進一個「\(columns.joined(separator: "、")) 欄已\(whatZh)」的檔案；新紀錄在該欄的值會以原始形式存入，\(tailZh)。請在未轉換的複本上建立該筆，再對那一份做轉換。")
}

func redactColumnsDeclaredByHeader(_ header: Record) {
    for f in header.fields where headerDeclaresProtected(headerName(f)) {
        Logger.shared.redactedColumns.insert(baseName(headerName(f)))
    }
}

func markHeaders(_ headers: inout [Record], transform: CellTransform) {
    switch transform {
    case .encrypt(let cols, _, let fp, let salt, let names):
        for c in cols {
            for i in headers.indices where c < headers[i].count {
                let m = EncMarker(base: names[cols.firstIndex(of: c)!], fingerprint: fp, salt: salt)
                let name = i == 0 ? m.encoded
                    : EncMarker(base: baseName(headerName(headers[i].fields[c])),
                                fingerprint: fp, salt: salt).encoded
                headers[i].fields[c].set([UInt8](name.utf8))
            }
        }
    case .decrypt(let cols, _, _):
        for c in cols {
            for i in headers.indices where c < headers[i].count {
                headers[i].fields[c].set([UInt8](baseName(headerName(headers[i].fields[c])).utf8))
            }
        }
    case .hash(let cols, _, let fp):
        for c in cols {
            for i in headers.indices where c < headers[i].count {
                // The file records WHICH kind was used, and for the keyed form
                // the key's fingerprint too. Without that, a reader cannot tell
                // a dictionary-attackable column from a protected one.
                // 檔案記錄用的是哪一種，keyed 形式還記下金鑰指紋。少了它，讀者
                // 分不出「可被字典攻擊的欄位」與「受保護的欄位」。
                let suffix = fp.map { ":hmac:\($0)" } ?? ":hash"
                let n = baseName(headerName(headers[i].fields[c])) + suffix
                headers[i].fields[c].set([UInt8](n.utf8))
            }
        }
    case .none:
        return
    }
}

func buildTransform(_ o: Options, headers: [Record]) throws -> CellTransform {
    guard let header = headers.first else { return .none }
    let given = [o.encryptCols, o.decryptCols, o.hashCols].compactMap { $0 }
    if given.count > 1 {
        throw fault("-encrypt, -decrypt and -hash are mutually exclusive",
                    "-encrypt、-decrypt 與 -hash 互斥")
    }
    if let spec = o.hashCols {
        let cols = try resolveColumnList(spec, header: header)
        // Each guard checks BOTH markers, not only its own. `-hash` on an
        // `:enc:` column is the worst thing this tool could do: it hashes the
        // CIPHERTEXT one way and overwrites the `:enc:` marker, salt and all,
        // at rc=0, and the correct key afterwards gets `no encrypted columns
        // found`. The README promises that re-masking an already-marked column
        // is refused rather than layered, in both directions.
        //
        // 每個守衛都檢查**兩種**標記，不只自己那一種。對 `:enc:` 欄位下 `-hash` 是這個工具做得出來
        // 最糟的一件事：它把「密文」單向雜湊掉，並連同 salt 覆寫 `:enc:` 標記，rc=0，事後拿正確的
        // 金鑰去解只得到 `no encrypted columns found`。README 承諾對已標記的欄位再次遮蔽會被拒絕
        // 而不是疊加，兩個方向都是。
        for c in cols {
            let name = headerName(header.fields[c])
            if EncMarker.parse(name) != nil {
                throw fault(
                    "column \(baseName(name)) is encrypted; -hash would hash the CIPHERTEXT one way and overwrite the :enc: marker together with its salt, and no key would recover the plaintext afterwards. Decrypt it first if you meant to mask it instead",
                    "欄位 \(baseName(name)) 已加密；-hash 會把「密文」單向雜湊掉，並連同 salt 一起覆寫 :enc: 標記，之後沒有任何金鑰救得回明文。若你的本意是改為遮蔽，請先解密")
            }
            if hashMarkerBase(name) != nil {
                throw fault("column \(baseName(name)) is already hashed",
                            "欄位 \(baseName(name)) 已經是雜湊過的")
            }
        }
        Logger.shared.redactedColumns.formUnion(cols.map { baseName(headerName(header.fields[$0])) })
        // A key turns SHA-256 into HMAC-SHA256. Both are deterministic, so
        // either way equal values still compare equal -- the difference is
        // whether someone without the key can build a dictionary of hashes and
        // read the column back.
        // 給了金鑰就從 SHA-256 變成 HMAC-SHA256。兩者都是確定性的，因此不論哪一種，
        // 相等的值仍然相等——差別在於「沒有金鑰的人能不能建出一份雜湊字典把該欄
        // 讀回來」。
        if o.keyfile != nil || o.assumeYes {
            let material = try KeySource.loadKeyMaterial(path: o.keyfile, assumeYes: o.assumeYes,
                                                         forCreating: true)
            let key = KeySource.derive(material: material.bytes, salt: [UInt8]("csv2-hash".utf8))
            let fp = KeySource.fingerprint(key)
            Logger.shared.info("hashing columns \(cols.map { baseName(headerName(header.fields[$0])) }.joined(separator: ",")) with a key from \(material.path) (fingerprint \(fp))")
            return .hash(columns: cols, key: key, fingerprint: fp)
        }
        // Logged like -encrypt and the keyed hash: the unkeyed hash is
        // irreversible AND dictionary-attackable, so the audit trail must name
        // the columns and say no key was used.
        // 與 -encrypt 及有金鑰的雜湊一樣要記下來：無金鑰的雜湊不可逆、又可用字典攻破，
        // 因此稽核軌跡必須列出欄位，並說明沒有用金鑰。
        Logger.shared.info("hashing columns \(cols.map { baseName(headerName(header.fields[$0])) }.joined(separator: ",")) with NO key (unsalted SHA-256)")
        return .hash(columns: cols, key: nil, fingerprint: nil)
    }
    if let spec = o.encryptCols {
        let cols = try resolveColumnList(spec, header: header)
        for c in cols {
            let name = headerName(header.fields[c])
            // Refused rather than layered. A second layer would need a second
            // decrypt to undo, and nothing in the file would say how many.
            // 直接拒絕而非疊加一層。疊加需要再解一次才能還原，而檔案裡沒有任何
            // 東西會說明疊了幾層。
            if EncMarker.parse(name) != nil {
                throw fault("column \(baseName(name)) is already encrypted",
                            "欄位 \(baseName(name)) 已經加密過")
            }
            // The other direction destroys nothing and produces a file that
            // lies about itself: the header becomes `:enc:`, so `-decrypt`
            // hands back hex digests under a clean column name with nothing
            // marking them as digests. A hash is not a plaintext and a file
            // must not claim it is.
            // 反方向不會銷毀任何東西，但會產生一個「對自己說謊」的檔案：標頭變成 `:enc:`，
            // 於是 `-decrypt` 會交還一堆十六進位摘要，掛在乾淨的欄名底下，而沒有任何東西
            // 標記它們是摘要。雜湊不是明文，而一個檔案不該宣稱它是。
            if hashMarkerBase(name) != nil {
                throw fault(
                    "column \(baseName(name)) is hashed; encrypting it would mark the file as holding ciphertext there, and -decrypt would then hand back hex digests under a clean column name with nothing saying they are digests",
                    "欄位 \(baseName(name)) 是雜湊過的；對它加密會讓檔案標記成「那裡放的是密文」，而 -decrypt 之後會交還一堆十六進位摘要、掛在乾淨的欄名底下，沒有任何東西說明它們是摘要")
            }
        }
        let material = try KeySource.loadKeyMaterial(path: o.keyfile, assumeYes: o.assumeYes,
                                                     forCreating: true)
        let salt = cryptoRandomBytes(16)
        let key = KeySource.derive(material: material.bytes, salt: salt)
        let fp = KeySource.fingerprint(key)
        let names = cols.map { baseName(headerName(header.fields[$0])) }
        Logger.shared.redactedColumns.formUnion(names)
        Logger.shared.info("encrypting columns \(names.joined(separator: ",")) with key \(material.path) (fingerprint \(fp))")
        return .encrypt(columns: cols, key: key, fingerprint: fp, salt: salt, names: names)
    }
    if let spec = o.decryptCols {
        let cols = try resolveColumnList(spec, header: header, allMeansMarked: true)
        guard !cols.isEmpty else {
            throw fault("no encrypted columns found", "找不到任何已加密的欄位")
        }
        var markers: [EncMarker] = []
        for c in cols {
            guard let m = EncMarker.parse(headerName(header.fields[c])) else {
                throw fault("column \(baseName(headerName(header.fields[c]))) is not marked as encrypted",
                            "欄位 \(baseName(headerName(header.fields[c]))) 未被標記為已加密")
            }
            markers.append(m)
        }
        let material = try KeySource.loadKeyMaterial(path: o.keyfile, assumeYes: o.assumeYes)
        // One key per column, from that column's own salt. Columns encrypted
        // in separate runs carry different salts; deriving once from the first
        // and applying it to all failed the second column with a diagnosis
        // that blamed the key. Derivation is slow, so each salt is derived once. SA.
        // 每一欄一把金鑰，由那一欄自己的 salt 推導。分次加密的欄位帶著不同的 salt；只由第一欄推導一次再
        // 套用到所有欄，會讓第二欄失敗，而診斷怪到金鑰頭上。推導很慢，所以每個 salt 只推導一次。SA。
        var bySalt: [[UInt8]: [UInt8]] = [:]
        var keys: [[UInt8]] = []
        var fps: [String] = []
        let names = cols.map { baseName(headerName(header.fields[$0])) }
        for (n, m) in markers.enumerated() {
            let key: [UInt8]
            if let k = bySalt[m.salt] { key = k } else {
                key = KeySource.derive(material: material.bytes, salt: m.salt)
                bySalt[m.salt] = key
            }
            let fp = KeySource.fingerprint(key)
            // Without the fingerprint this shows up as a Poly1305 failure,
            // which reads like file corruption and sends the user to look at
            // the file rather than at the key.
            // 沒有指紋時，這件事會表現為 Poly1305 認證失敗——那看起來像檔案損毀，
            // 會讓使用者去查檔案而不是去查金鑰。
            if fp != m.fingerprint {
                throw fault(
                    "column \(names[n]) was encrypted with key fingerprint \(m.fingerprint), and the key you gave derives \(fp) against that column's stored salt; either the key differs, or this header's salt has been altered. A regenerated key -- mssh-keygen -- is the usual cause",
                    "欄位 \(names[n]) 以指紋 \(m.fingerprint) 的金鑰加密，而你給的金鑰對那一欄存下的 salt 推導出 \(fp)；可能是金鑰不同，也可能是這個標頭的 salt 被改動過。最常見的原因是金鑰被 mssh-keygen 重新產生")
            }
            keys.append(key)
            if !fps.contains(fp) { fps.append(fp) }
        }
        // Logged like -encrypt and -hash: decrypting takes data out, and "who
        // opened this column, with which key" is the line somebody comes
        // looking for. The README's log table promises the fingerprint for
        // -decrypt too. Round 40, defect UU.
        // 與 -encrypt、-hash 一樣要記錄：解密是把資料拿出來，而「誰用哪一把金鑰把這一欄打開了」
        // 正是日後有人會來找的那一行。README 的 log 表也為 -decrypt 承諾了指紋。第 40 回合，缺陷 UU。
        Logger.shared.redactedColumns.formUnion(names)
        Logger.shared.info("decrypting columns \(names.joined(separator: ",")) with key \(material.path) (fingerprint \(fps.joined(separator: ",")))")
        return .decrypt(columns: cols, keys: keys, names: names)
    }
    return .none
}

// ---------------------------------------------------------------------
// MARK: - Row literals / 一整列 CSV 文字
// ---------------------------------------------------------------------

/// `-insert` and `-append` take ONE line of CSV-encoded text, parsed by the
/// same parser as the file. Not `-append v1 v2 v3`: that would make the user
/// express "this value contains a comma" through shell quoting rules, and
/// shell quoting is not CSV quoting -- that mismatch is the class of error
/// this tool exists to remove.
/// `-insert` 與 `-append` 的參數是一列 CSV 編碼過的文字，由與檔案相同的解析器
/// 處理。不採 `-append v1 v2 v3`：那等於要求使用者用 shell 的引號規則表達
/// 「值裡面有逗號」，而 shell 與 CSV 的引號規則不同——那正是這支工具要消滅的
/// 那類轉換錯誤。
func parseRowLiteral(_ text: String, format: Format, expected: Int, what: String) throws -> Record {
    var out: Record?
    let parser = RecordParser(format: format) { r in
        if out == nil { out = r }
        return true
    }
    parser.isRowLiteral = true
    do {
        try parser.feed([UInt8](text.utf8))
        try parser.finish()
    } catch let e as CSV2Error {
        if e.message.contains("closing quote is missing") {
            throw fault(
                "\(what): the supplied ROW is missing its closing quote; close the quoted field in the argument",
                "\(what)：交入的 ROW 缺少收尾引號；請補上參數中引號欄位的收尾引號")
        }
        throw e
    }
    guard var r = out else {
        // In `.lines` a line with nothing on it IS a record: one empty field.
        // The parser emits nothing for empty input, but that is a parser
        // detail, not a rule: csv2 reads such a line back (`para one\n\npara
        // two\n` round-trips whole) and `-update 1:1 ''` makes one, so
        // -insert/-append must accept it too, or the blank lines between a
        // prose document's paragraphs cannot be edited. KX (see also KC, KU).
        // 在 `.lines` 裡，一行什麼都沒有**就是**一筆紀錄：一個空欄位。解析器對空輸入不吐出任何
        // 東西，但那是解析器的細節，不是規則：csv2 讀得回這樣的一行（`para one\n\npara two\n` 完整
        // 往返），`-update 1:1 ''` 也做得出一個，因此 -insert／-append 也必須接受它，否則散文文件
        // 裡分隔段落的空行就無法編輯。KX（另見 KC、KU）。
        if format == .lines {
            var blank = Record(fields: [Field(value: [])], offset: 0, line: 0)
            blank.number = 0
            return blank
        }
        throw fault("\(what): empty row", "\(what)：空的一列")
    }
    if parser.recordsEmitted > 1 {
        throw fault("\(what): the value spans more than one record",
                    "\(what)：這個值跨越了不只一筆紀錄")
    }
    try checkFieldCount(r, expected: expected, what: what)
    // A supplied row has no RAW to preserve. It was typed on a command line,
    // not read out of a file, so the bytes it arrived as carry no provenance
    // worth keeping -- and keeping them would stop csv2's own quoting rule
    // from applying to it. The edit path writes with preserveRaw, so
    // `-append 'r2, leading'` would write ` leading` unquoted while
    // `-update 1:2 ' leading'` quotes it; the README states the quoting rule
    // as covering "a value you supply".
    //
    // 一列「被交進來的」紀錄沒有 RAW 可以保留。它是在命令列上打出來的，不是從檔案裡讀出來的，
    // 因此它抵達時的那些位元組沒有值得保留的來歷——而保留它們會讓 csv2 自己的加引號規則對它失效。
    // 編輯路徑是以 preserveRaw 寫出的，於是 `-append 'r2, leading'` 會寫出沒有引號的 ` leading`，
    // 而 `-update 1:2 ' leading'` 會加引號；README 把加引號規則寫成涵蓋「你交進來的值」。
    for i in r.fields.indices { r.fields[i].raw = nil }
    r.number = 0
    return r
}

/// One `-create` title row: one line of CSV text in the output's format,
/// parsed as `-append` parses its ROW. Phase 13.
/// `-create` 的一列標題：一行依輸出格式寫成的 CSV 文字，解析方式與 `-append` 解析它的 ROW 相同。第 13 階段。
func parseCreateRow(_ text: String, format: Format, row: String) throws -> Record {
    var out: Record?
    let parser = RecordParser(format: format) { r in
        if out == nil { out = r }
        return true
    }
    parser.isRowLiteral = true
    do {
        try parser.feed([UInt8](text.utf8))
        try parser.finish()
    } catch let e as CSV2Error {
        // The parser's own wording for an open quote names "record 1" and
        // offers --truncate-partial, both about a FILE; here there is only
        // the argument, and -create refuses that flag. SY.
        // 解析器對「引號沒收尾」的原文會說「第 1 筆」並建議 --truncate-partial，兩者講的都是「檔案」；
        // 這裡只有一個參數，而 -create 會拒絕那個旗標。SY。
        if e.message.contains("closing quote is missing") {
            throw fault("-create header row \(row) is not one valid CSV record: a quoted title is missing its closing quote",
                        "-create 的標頭 \(row) 不是一筆合法的 CSV 紀錄：有一個加了引號的標題缺少收尾的引號")
        }
        throw fault("-create header row \(row) is not one valid CSV record: \(e.message)",
                    "-create 的標頭 \(row) 不是一筆合法的 CSV 紀錄：\(e.messageZh)")
    }
    guard var r = out else {
        throw fault("-create header row \(row) is empty", "-create 的標頭 \(row) 是空的")
    }
    if parser.recordsEmitted > 1 {
        throw fault("-create header row \(row) spans more than one record",
                    "-create 的標頭 \(row) 跨越了不只一筆紀錄")
    }
    // As for a supplied row: no RAW, so csv2's own quoting rule applies.
    // 與交進來的一列相同：沒有 RAW，因此套用 csv2 自己的加引號規則。
    for i in r.fields.indices { r.fields[i].raw = nil }
    r.number = 0
    return r
}

/// Splits `-add-column`'s NAME into one title per header row.
///
/// It is parsed as a CSV record, not split on commas, because a column name
/// may contain a comma and this tool refuses to lose one anywhere else.
/// `'note,備註'` is two titles; `'"a,b",備註'` is a column literally called
/// `a,b` and its Chinese title.
///
/// 把 `-add-column` 的 NAME 切成「每一列標頭一個標題」。
/// 它是以一筆 CSV 紀錄來解析的，不是用逗號切開，因為一個欄位名稱可能含有逗號，而這個工具在其他
/// 任何地方都不會弄丟它。`'note,備註'` 是兩個標題；`'"a,b",備註'` 是一個「名字就叫 a,b」的欄位
/// 加上它的中文標題。
func splitHeaderName(_ s: String) throws -> [String] {
    var records: [[String]] = []
    let parser = RecordParser(format: .csv) { r in
        records.append(r.fields.map { String(decoding: $0.value, as: UTF8.self) })
        return true
    }
    do {
        try parser.feed(Array(s.utf8) + [BYTE_LF])
        if !parser.stopped { try parser.finish() }
    } catch let e as CSV2Error {
        throw fault("-add-column NAME is not one valid CSV record: \(e.message)",
                    "-add-column 的 NAME 不是一筆合法的 CSV 紀錄：\(e.messageZh)")
    }
    guard records.count == 1 else {
        throw fault("-add-column NAME must be one CSV record, not \(records.count)",
                    "-add-column 的 NAME 必須是一筆 CSV 紀錄，不是 \(records.count) 筆")
    }
    return records[0]
}

// =====================================================================
//  Parallel.swift — multi-core search
//  Parallel.swift — 多核搜尋
//
//  THE ACCEPTANCE CONDITION IS THE POINT: parallel and single-threaded
//  output must be BYTE-IDENTICAL. This project's failures are mostly
//  silent, and parallelising is especially good at producing results that
//  are correct most of the time.
//  驗收條件就是重點：平行與單執行緒的輸出必須逐位元相同。本專案的失敗多半是
//  靜默的，而平行化尤其擅長產生「大部分情況正確」的結果。
//
//  CSV cannot be split at an arbitrary byte offset: whether an offset sits
//  inside quotes or outside changes the meaning entirely, and knowing which
//  requires reading from the start of the file. So "multi-core" cannot mean
//  "cut the file into N pieces and parse each".
//  CSV 無法從任意位元組位移切開：一個位移落在引號內或引號外，語意完全不同，
//  而要知道自己在不在引號內，必須從檔案開頭讀過來。所以「多核」不能是
//  「把檔案切成 N 段各自解析」。
//
//  This takes the plan's recommended route, the third of the three: a cheap
//  single-threaded pass to find record boundaries, then fully parallel work
//  after it. It is enabled only where the boundaries are knowable without
//  speculation -- one record per line -- which is exactly the guarantee
//  `.csv2` makes, and which every `.csv` in this repository also happens to
//  satisfy.
//  此處採用計畫三條路線中建議的第三條：先做一次便宜的單執行緒掃描建立紀錄邊界，
//  之後完全平行。只在「邊界不需推測即可得知」時啟用——也就是一筆一行——那正是
//  `.csv2` 的保證，而本 repo 內每一份 `.csv` 恰好也滿足它。
// =====================================================================

import Foundation
import Dispatch

/// Chunks are a FIXED small size with a work queue, never "file size / P".
/// The latter would cut a 100 GiB file into eight 12.5 GiB pieces, and the
/// guest has 2-4 GiB. Memory here is workers x chunk size, which is bounded
/// by neither the file nor the core count getting larger.
/// 區塊是固定的小尺寸配工作佇列，絕不是「檔案大小 ÷ P」。後者會把 100 GiB 切成
/// 8 個 12.5 GiB 的區塊，而 guest 只有 2–4 GiB。此處的記憶體是「工作者數 × 區塊
/// 大小」，不隨檔案變大，也不隨核心數變大。
let PARALLEL_CHUNK_DEFAULT = 4 * 1024 * 1024

/// Overridable for the same reason as the thresholds: the chunk boundary is
/// where a parallel implementation goes wrong, and testing it with a 4 MiB
/// chunk needs a file big enough to have several of them. A test that only
/// ever produces ONE chunk exercises no boundary at all and would pass on an
/// implementation that had no chunking logic.
/// 可覆寫的理由與門檻相同：區塊邊界正是平行實作出錯的地方，而以 4 MiB 的區塊
/// 測試它，需要一個大到能切出好幾塊的檔案。一個永遠只產生「一個區塊」的測試
/// 完全沒有測到邊界，在一個根本沒有切塊邏輯的實作上也會通過。
var PARALLEL_CHUNK_BYTES: Int {
    if let v = ProcessInfo.processInfo.environment["CSV2_PARALLEL_CHUNK_BYTES"],
       let n = Int(v), n > 0 {
        return n
    }
    return PARALLEL_CHUNK_DEFAULT
}

func parallelMinBytes() -> Int {
    // Overridable so the logic can be tested without a 16 MiB fixture, and so
    // the single-threaded path can be forced for the comparison that IS the
    // acceptance condition. Set it above the file size to disable.
    // 可覆寫，讓這條邏輯不需要 16 MiB 的 fixture 就能測試，也讓「與單執行緒比對」
    // 這個驗收條件能強制走單執行緒路徑。設成大於檔案大小即可停用。
    if let v = ProcessInfo.processInfo.environment["CSV2_PARALLEL_MIN_BYTES"], let n = Int(v), n >= 0 {
        return n
    }
    return 16 * 1024 * 1024
}

/// The ceiling on what the in-flight chunks may hold, in bytes.
///
/// Only the OUTPUT fragments are governed by it. The input side is bounded
/// already: a worker reads its chunk 64 KiB at a time and never holds more.
/// The output side is not bounded by anything the file can tell you in
/// advance -- a search that matches every record produces a report as large as
/// the data -- and one batch of it is held so the fragments can be written in
/// chunk order, which is what makes the parallel output byte-identical to the
/// single-threaded output.
///
/// A reproducible large-corpus measurement is maintained by
/// `verifications/measure_parallel_rss.zsh`; it records the corpus, worker,
/// chunk, matching, and `CSV2_PARALLEL_MAX_BYTES` conditions together with RSS.
/// This is the one part of the path that concurrency really does drive, so it
/// is the one part a cap can control.
///
/// 「同時在飛的區塊」可以持有的位元組上限。
///
/// 它只管「輸出」那一側。輸入側本來就有界：一個工作者以 64 KiB 為單位讀自己的區塊，
/// 從不多持有。輸出側則沒有任何「事先從檔案看得出來」的界限——一個命中每一筆的搜尋，
/// 產生的報告會和資料一樣大——而一整批的輸出必須被持有，才能依區塊順序寫出，
/// 那正是平行輸出能與單執行緒逐位元相同的原因。
///
/// 可重現的大型語料量測由 `verifications/measure_parallel_rss.zsh` 維護；它會連同語料、
/// 工作者、區塊、命中條件與 `CSV2_PARALLEL_MAX_BYTES` 一起記錄 RSS。這是這條路徑上唯一
/// 真正由並行度驅動的部分，因此也是唯一一個「設上限」管得到的部分。
func parallelMaxBytes() -> Int {
    if let v = ProcessInfo.processInfo.environment["CSV2_PARALLEL_MAX_BYTES"], let n = Int(v), n > 0 {
        return n
    }
    return 1 << 30
}

func workerCount() -> Int {
    // Fixed to the machine, with no flag: `-n` is taken by the record-number
    // column. Same choice swift_tar makes.
    // 固定取決於機器，不提供旗標：`-n` 已被列號欄位佔用。與 swift_tar 的做法相同。
    max(1, ProcessInfo.processInfo.activeProcessorCount)
}

/// Returns the reason parallelism was declined, or nil when it can run.
///
/// A reason rather than a bare false, because otherwise "did the parallel path
/// run?" cannot be answered from outside the process. The acceptance condition
/// is byte-identical output, and a comparison of two runs proves nothing if
/// both silently took the same path. Reported through -debug so the difference
/// is observable.
///
/// 回傳「拒絕平行化的理由」，能夠平行時回傳 nil。
/// 回傳理由而非單純的 false，否則從行程外無法得知平行路徑到底有沒有跑。驗收條件是
/// 輸出逐位元相同，而若兩次執行其實走了同一條路，比對兩者什麼也證明不了。透過 -debug
/// 回報，讓這個差別可被觀察。
func parallelDeclineReason(_ o: Options, format: Format) -> String? {
    if o.contains == nil { return "not a search; parallelism applies to -contains only" }
    if o.searchScope != nil { return "a scoped search" }
    // This path derives the field count from a header; headerless CSV uses the scan.
    // 這條路徑由標頭決定欄數；無標頭 CSV 使用單執行緒掃描。
    if o.headersOverride == 0 { return "--headers 0 (no header for parallel field-count validation)" }
    // Context BEFORE filter: `-A`/`-B`/`-C` imply `--filter` internally, and a
    // decline reason is read as "this is what you did"; naming a flag the
    // caller never passed sends them to look for it. OJ.
    // 上下文放在 filter **之前**：`-A`／`-B`／`-C` 在內部隱含 `--filter`，而婉拒理由會被讀成
    // 「你做了這件事」；指名呼叫端沒給過的旗標，只會讓人去找一個不存在的東西。OJ。
    if o.after != 0 || o.before != 0 { return "-A/-B/-C" }
    // Only the locating report is parallelised. Its output is one short line
    // per matching CELL, so the fragments held in memory while chunks are in
    // flight stay small. `--filter` emits whole records and could hold a copy
    // of the entire file, which would trade the memory bound for speed -- on a
    // machine that has 2-4 GiB, that is the wrong trade.
    // 只有定位報告走平行。它的輸出是每個命中儲存格一行短文字，因此區塊在處理中時保留在記憶體裡的
    // 片段很小。`--filter` 輸出的是完整紀錄，可能等於整個檔案的副本——那是拿記憶體上界去換速度，
    // 而在一台只有 2–4 GiB 的機器上，那是錯的交換。
    if o.filter { return "--filter" }
    if o.markdown { return "-md" }
    if o.head != nil || o.tail != nil || o.mid != nil { return "-head/-tail/-mid" }
    if o.encryptCols != nil || o.decryptCols != nil || o.hashCols != nil { return "a transform" }
    if !o.edits.isEmpty { return "an edit" }
    if o.truncatePartial { return "--truncate-partial" }
    guard let path = o.input else { return "stdin (the file must be seekable)" }
    if workerCount() <= 1 { return "one core" }
    // RU. Each worker opens its own handle, and on Linux libdispatch traps
    // without a message when it cannot get a descriptor of its own (measured:
    // rc 133 under `ulimit -n 8`, at -O and -Onone alike). Under a low limit
    // the single-threaded path is the one that can finish, so take it.
    // RU。每個 worker 各自開一個 handle，而在 Linux 上 libdispatch 拿不到自己要的描述子時會不留訊息
    // 地中止（實測：`ulimit -n 8` 之下 rc 133，-O 與 -Onone 都一樣）。上限很低時，單執行緒路徑才是
    // 跑得完的那一條，所以走它。
    if let limit = Platform.openFileLimit(), limit < 64 {
        return "the open-file limit is \(limit), under 64"
    }
    guard let st = FileStamp.of(path: path) else { return "the file could not be stamped" }
    if st.size < UInt64(parallelMinBytes()) {
        return "file is \(st.size) bytes, under CSV2_PARALLEL_MIN_BYTES (\(parallelMinBytes()))"
    }
    // One record per line is the precondition. `.csv2` guarantees it; a `.csv`
    // is only trusted when an index that was built by scanning says so.
    // 前提是一筆一行。`.csv2` 保證了這一點；`.csv` 只有在「由掃描建立的索引這麼說」
    // 時才被信任。
    if format == .csv2 { return nil }
    // Only .csv and .csv2 have a record structure this path knows how to split.
    // `.lines` and `.md` must be declined explicitly: otherwise they reach the
    // `.csv` branch below, where an index saying "no embedded newlines" (trivially
    // true of a line-mode file) lets them in, and this path runs on bytes it was
    // not built for -- `.lines` traps (SIGTRAP, exit 133, no output) and `.md`
    // is parsed as raw CSV. `--build-index` accepts both, so both are reachable
    // through documented commands. OF, OG.
    //
    // The `.md` case is the same shape as LL: a second reader that does not know
    // a `.md` must be translated first.
    //
    // 只有 .csv 與 .csv2 具備這條路徑知道怎麼切分的紀錄結構。`.lines` 與 `.md` 必須在此明確
    // 拒絕：否則它們會落進底下 `.csv` 那一支，而說「沒有內嵌換行」的索引（對逐行模式的檔案
    // 自明成立）會放它們進來，這條路徑便在不是為它而建的位元組上執行——`.lines` 會 SIGTRAP
    // （rc=133、沒有輸出），`.md` 會被當成原始 CSV 解析。`--build-index` 接受這兩種檔案，
    // 所以兩者都能經由文件記載的指令觸發。OF、OG。
    //
    // `.md` 這一種與 LL 同型：第二個讀取者不知道 `.md` 必須先被翻譯。
    if format == .lines {
        return "a suffix-less file is read line by line, and this path splits CSV records"
    }
    // Tested on the SUFFIX, not on `format`, because `Format` has no `.md`: a
    // Markdown input is translated into `.csv` or `.csv2` before any reader
    // sees it, so here the format says `csv` while `o.input` still names the
    // `.md`.
    // 判斷的是**副檔名**而非 `format`，因為 `Format` 裡沒有 `.md`：Markdown 輸入在任何讀取器
    // 看到之前就已翻譯成 `.csv` 或 `.csv2`，所以在這裡 format 說的是 `csv`，而 `o.input`
    // 指的仍是那個 `.md`。
    if path.lowercased().hasSuffix(".md") {
        return "a .md is translated to records before it is read, and this path reads bytes"
    }
    // --no-index means "never read or write a sidecar", and that includes
    // letting a sidecar decide which path runs. Its effect would otherwise be
    // invisible except in the record numbers, and the documented escape hatch
    // for a suspect sidecar would still return the sidecar's answer.
    // --no-index 的意思是「絕不讀寫 sidecar」，也包括不讓 sidecar 決定走哪一條路。否則它的
    // 作用除了紀錄號之外看不見，而文件裡那條「懷疑 sidecar 時用的逃生口」拿到的仍是 sidecar
    // 的答案。
    if o.noIndex { return "--no-index, and a .csv needs an index to prove one record per line" }
    // No logging HERE: this is a pure query, asked more than once per run, so
    // anything it prints prints twice. What load itself says about discarding a
    // sidecar is deduplicated inside load, once per sidecar per run, which is
    // the only place that can see both calls. The trust line lives at the
    // single point of use in runParallelSearch.
    // 此處不記錄：這是純查詢，一次執行會被問不只一次，它印的任何東西都會印兩次。而 load
    // 自己對「丟棄某個 sidecar」所說的話，在 load 內部依 sidecar 去重、每次執行只說一次
    // ——那是唯一看得到兩次呼叫的地方。那行「採信」放在 runParallelSearch 裡唯一的使用點。
    if let idx = CSVIndex.load(dataPath: path) {
        if idx.noEmbeddedNewlines { return nil }
        // Distinguished from "no index" because the remedy is not the same.
        // Telling someone to run --build-index here sends them to rebuild an
        // index that will reach the identical conclusion: the file really does
        // have a record spanning lines, and the single-threaded path is not a
        // fallback but the correct answer.
        // 與「沒有索引」分開，因為解法不同。在這裡叫人去跑 --build-index，是讓他重建一份
        // 會得到完全相同結論的索引：這個檔案確實有一筆紀錄跨行，而單執行緒不是退而求其次，
        // 它就是正確答案。
        return ".csv whose index records a record spanning lines; a record number is not a line number here"
    }
    // Three situations, three messages, because the remedy differs: build an
    // index, rebuild the one that is there, or nothing (the file genuinely
    // spans lines -- handled above). Name the sidecar when one exists: "no
    // index" beside a file called `x.csv.index` makes the reader doubt what
    // they can see, and sends them to --build-index again.
    //
    // 三種情況、三則訊息，因為解法不同：建立索引、重建已經存在的那一個、或什麼都不必做
    // （檔案真的跨行——上面已處理）。有 sidecar 時要指名它：在 `x.csv.index` 旁邊說「沒有
    // 索引」，會讓讀者懷疑自己的眼睛，並再跑一次 --build-index。
    let sidecar = CSVIndex.path(for: path)
    if FileManager.default.fileExists(atPath: sidecar) {
        // The reason goes IN the message. This line is only visible under
        // -debug, so "run with -debug to see why" would tell the reader to do
        // what they are already doing.
        // 理由寫「進」訊息裡。這一行只在 -debug 下看得到，因此「用 -debug 看原因」等於叫讀者
        // 去做他已經在做的事。
        let why = CSVIndex.lastDiscardReason?.en ?? "reason not recorded"
        return ".csv whose index \(sidecar) was discarded (\(why)); --build-index replaces it"
    }
    return ".csv with no index proving one record per line; build one with --build-index"
}

func canRunParallelSearch(_ o: Options, format: Format) -> Bool {
    parallelDeclineReason(o, format: format) == nil
}

private struct ChunkSpan: Sendable {
    var start: UInt64
    var end: UInt64
    var firstRecord: Int
    var records: Int
}

/// Results written by parallel workers. The lock protects every stored value;
/// the coordinator takes one snapshot only after `concurrentPerform` returns.
/// `@unchecked Sendable` makes that synchronization boundary explicit to
/// Swift 6 instead of leaving several independently captured mutable arrays.
/// 平行工作者寫入的結果。鎖保護每一個儲存值；協調端只在 `concurrentPerform`
/// 返回後取一次快照。`@unchecked Sendable` 向 Swift 6 明確表達這條同步界線，
/// 不再讓數個可變陣列各自被 closure 捕捉。
private final class ParallelBatchResults: @unchecked Sendable {
    private let lock = NSLock()
    private var fragments: [[UInt8]]
    private var counts: [Int]
    private var firstError: Error?
    private var firstErrorIndex = Int.max

    init(count: Int) {
        fragments = [[UInt8]](repeating: [], count: count)
        counts = [Int](repeating: 0, count: count)
    }

    func store(bytes: [UInt8], hits: Int, at index: Int) {
        lock.lock()
        fragments[index] = bytes
        counts[index] = hits
        lock.unlock()
    }

    /// LE. "First" means first IN THE FILE, not first to arrive.
    ///
    /// Workers run concurrently, so keeping whichever error was stored first
    /// lets thread scheduling choose which of two true statements the user
    /// sees -- and a later chunk that began mid-record can report a field-count
    /// error on an ordinary row (T118). Ordering by chunk index makes it
    /// deterministic and matches the single-threaded path, which reports the
    /// earliest problem in the file. Within a batch, index order is file order;
    /// batches run in sequence and an earlier batch's error throws before the
    /// next begins.
    ///
    /// LE。「第一個」指的是**檔案裡的第一個**，不是最先到達的那一個。
    ///
    /// worker 是並行的，若留住「最先存進來」的錯誤，使用者看到兩句都為真的話裡的哪一句，
    /// 就由執行緒排程決定——而從紀錄中間開始的後段區塊，可能對一列正常資料回報欄數錯誤
    /// （T118）。依區塊索引排序讓結果具決定性，並與單執行緒路徑一致：它回報的是檔案裡最早的
    /// 問題。一批之內，索引順序就是檔案順序；各批依序執行，前一批的錯誤會在下一批開始前拋出。
    func store(error: Error, at index: Int) {
        lock.lock()
        if firstError == nil || index < firstErrorIndex {
            firstError = error
            firstErrorIndex = index
        }
        lock.unlock()
    }

    func snapshot() -> (fragments: [[UInt8]], counts: [Int], error: Error?) {
        lock.lock()
        defer { lock.unlock() }
        return (fragments, counts, firstError)
    }
}

/// Pass one: find the record boundaries. Single-threaded and cheap -- it only
/// looks for newlines, never parses fields.
/// 第一遍：找出紀錄邊界。單執行緒且便宜——它只找換行，完全不解析欄位。
private func planChunks(path: String, from headEnd: UInt64, size: UInt64) throws -> [ChunkSpan] {
    guard let h = FileHandle(forReadingAtPath: path) else {
        throw fault("cannot open input file: \(path)", "無法開啟輸入檔：\(path)")
    }
    defer { try? h.close() }

    // Candidate cut points, then each is pushed forward to the byte after the
    // next newline so that every chunk begins on a record boundary. A boundary
    // reached this way needs no knowledge of what came before it, which is the
    // property that makes the parallel pass safe.
    // 先取候選切點，再各自往後推到下一個換行之後的位元組，使每個區塊都從紀錄
    // 邊界開始。以這種方式取得的邊界不需要知道前文，這正是讓平行那一遍安全的性質。
    var cuts: [UInt64] = [headEnd]
    var probe = headEnd + UInt64(PARALLEL_CHUNK_BYTES)
    while probe < size {
        h.seek(toFileOffset: probe)
        let window = [UInt8](h.readData(ofLength: 1 << 16))
        if window.isEmpty { break }
        if let nl = window.firstIndex(of: BYTE_LF) {
            let boundary = probe + UInt64(nl) + 1
            if boundary < size, boundary > cuts[cuts.count - 1] { cuts.append(boundary) }
            probe = boundary + UInt64(PARALLEL_CHUNK_BYTES)
        } else {
            probe += UInt64(window.count)
        }
    }
    cuts.append(size)

    var spans: [ChunkSpan] = []
    for i in 0..<(cuts.count - 1) {
        spans.append(ChunkSpan(start: cuts[i], end: cuts[i + 1], firstRecord: 0, records: 0))
    }

    // Count the records in each span, so every chunk knows the number of its
    // first record. Get this wrong and the tool reports the right cell at the
    // wrong address -- which looks entirely plausible.
    // 數出每個區間的紀錄數，讓每個區塊知道自己第一筆的編號。這裡算錯，工具會在
    // 錯誤的位址上回報正確的儲存格——而那看起來完全合理。
    var running = 1
    for i in spans.indices {
        guard spans[i].start <= spans[i].end else {
            throw fault("\(path) changed while planning parallel chunks",
                        "\(path) 在規劃平行區塊期間被改動了")
        }
        h.seek(toFileOffset: spans[i].start)
        var remaining = Int(spans[i].end - spans[i].start)
        // The pool is the point, not the read. This loop walks the WHOLE file
        // -- it is how each chunk learns its first record number -- and on
        // Darwin every `Data` returned here otherwise survives until the
        // process exits, so peak RSS grows to about the input size (608 MB
        // resident for a 615 MB file, against 9.5 MB single-threaded). Same
        // defect as ByteSource.next and the worker read loop below; see
        // Platform.drainingPool.
        //
        // 重點是那個 pool，不是那次讀取。這個迴圈會走過「整個檔案」——每個區塊靠它得知自己
        // 第一筆的編號——而在 Darwin 上，少了 pool，這裡回傳的每一個 `Data` 都會活到行程結束，
        // 峰值 RSS 便接近輸入大小（615 MB 的檔案常駐 608 MB，單執行緒只有 9.5 MB）。與
        // `ByteSource.next` 及下方工作者讀取迴圈是同一個缺陷；見 Platform.drainingPool。
        var count = 0
        var lastByte: UInt8?
        while remaining > 0 {
            let n = Platform.drainingPool { () -> Int in
                let want = min(remaining, 1 << 20)
                let d = h.readData(ofLength: want)
                if d.isEmpty { return 0 }
                for b in d where b == BYTE_LF { count += 1 }
                lastByte = d.last
                return d.count
            }
            if n == 0 { break }
            remaining -= n
        }
        if remaining > 0 {
            throw fault("\(path) is shorter than when the search began; it changed while being read",
                        "\(path) 比搜尋開始時短；它在讀取期間被改動了")
        }
        // A last record with no final newline is a record too; counting LFs
        // alone made --json's meta say one fewer than were matched. RX.
        // 沒有結尾換行的最後一筆也是一筆；只數 LF，會讓 --json 的 meta 說得比命中的還少一筆。RX。
        if i == spans.count - 1, let b = lastByte, b != BYTE_LF { count += 1 }
        spans[i].firstRecord = running
        spans[i].records = count
        running += count
    }
    return spans
}

/// Pass two: fully parallel. Chunks run in batches of `workerCount()` and each
/// batch's fragments are written in chunk order before the next batch starts,
/// so the output is identical to the single-threaded order while the memory
/// held stays workers x (chunk + fragment) rather than the whole file.
/// 第二遍：完全平行。區塊以 `workerCount()` 為一批執行，每一批的片段按區塊順序
/// 寫出後才開始下一批，因此輸出順序與單執行緒相同，而持有的記憶體是
/// 「工作者數 ×（區塊 + 片段）」而非整個檔案。
func runParallelSearch(_ o: Options) throws {
    let plan = try openInput(o)
    plan.source.close()
    let path = o.input!
    guard let st = FileStamp.of(path: path) else {
        throw fault("cannot stat \(path)", "無法取得 \(path) 的狀態")
    }

    // The path that TRUSTS the index says so, as every declining path does.
    // Within the size+mtime stamp's limits a trusted index can be stale, so this
    // is the one branch that can be silently wrong, and -debug must show which
    // sidecar was believed.
    // 「採信」索引的路徑也要說出來，就像每一條拒絕的路徑一樣。在 size+mtime 戳記的限制下，
    // 被採信的索引可能已過期，因此這是唯一可能靜默出錯的分支，-debug 必須顯示信的是哪一個
    // sidecar。
    if plan.format != .csv2, let idx = CSVIndex.load(dataPath: path), idx.noEmbeddedNewlines {
        Logger.shared.debug(
            "parallel: trusting index \(CSVIndex.path(for: path)), which declares "
            + "no_embedded_newlines; if the file changed since that was built while keeping "
            + "the same size and mtime, record numbers will be wrong -- "
            + "csv2 --verify-index -i \(path) is the O(n) proof")
    }

    let headers = try readHeaderRows(path: path, format: plan.format, want: plan.headerRows)
    let expectedFields = headers[0].count

    // Where the header ends is where the data begins; the first chunk starts
    // there. Recomputed rather than taken from an index, because this path
    // must work with no index at all.
    // 標頭結束處就是資料開始處，第一個區塊從那裡開始。此處重新計算而非取自索引，
    // 因為這條路徑必須在完全沒有索引時也能運作。
    var headEnd: UInt64 = 0
    do {
        let src = try ByteSource(path: path, chunkSize: 1 << 16)
        defer { src.close() }
        var n = 0
        let p = RecordParser(format: plan.format) { _ in
            n += 1
            return n < plan.headerRows
        }
        while n < plan.headerRows, let c = src.next() { try p.feed(c) }
        // Use the parser's end position even when a header spans many read chunks.
        // 即使標頭跨越多個讀取區塊，也使用解析器的結束位置。
        headEnd = UInt64(p.bytesConsumed)
    }
    // The physical line the data starts on is NOT headerRows + 1: a header
    // cell may hold a quoted newline. The index's one-record-per-line proof
    // covers the data, not the header, so the header's own line feeds are
    // counted here; using headerRows shifts every reported line early while
    // the record numbers stay right. RI.
    // 資料起始的實體行號**不是** headerRows + 1：標頭儲存格可以含引號內的換行。索引那份「每筆
    // 紀錄一行」的證明涵蓋的是資料而非標頭，所以標頭自己的換行在這裡數；若用 headerRows，每個
    // 回報的行號都會提早，而紀錄號仍然正確。RI。
    var headerLFs = 0
    if headEnd > 0, let hh = FileHandle(forReadingAtPath: path) {
        defer { try? hh.close() }
        var left = Int(headEnd)
        while left > 0 {
            let d = Platform.drainingPool { () -> [UInt8] in [UInt8](hh.readData(ofLength: min(left, 1 << 16))) }
            if d.isEmpty { break }
            for b in d where b == BYTE_LF { headerLFs += 1 }
            left -= d.count
        }
    }
    let headerLines = headerLFs

    let spans = try planChunks(path: path, from: headEnd, size: st.size)
    Logger.shared.debug("parallel: \(spans.count) chunks, \(workerCount()) workers, chunk \(PARALLEL_CHUNK_BYTES) bytes")
    if o.regex, try CellMatcher(o).decidesByBytes {
        Logger.shared.debug("parallel: --regex is a literal alternation; cells are decided by byte search, not ICU")
    }

    let outSink = try makeSink(o)
    var aborted = true
    defer { if aborted { outSink.abort() } }

    let needle: [UInt8] = o.contains.map {
        o.normalize ? normalizedBytes([UInt8]($0.utf8)) : [UInt8]($0.utf8)
    } ?? []

    let ctx = EmitContext(
        format: plan.format, headers: headers, withHeader: o.withHeader,
        rownum: o.rownum, zh: o.zh, physical: o.physical,
        mdLineOffset: plan.mdLineOffset, a1: o.a1,
        jsonASCII: o.jsonASCII, enOnly: o.enOnly, preserveRaw: true)

    if o.json {
        let e = JSONEmitter(sink: outSink, reportMode: true)
        try e.begin(ctx)
    }
    if o.includeHeaders {
        let e: RecordEmitter = o.json ? JSONEmitter(sink: outSink, reportMode: true)
                                      : ReportEmitter(sink: outSink, needle: needle)
        let headerMatcher = try CellMatcher(o)
        for (row, h) in headers.enumerated() {
            var hits: [Int] = []
            var hr = h
            hr.headerRow = row
            for (i, f) in h.fields.enumerated() {
                if try headerMatcher.matches(f.value, at: cellLabel(hr, field: i, headerRows: headers.count)) {
                    hits.append(i)
                }
            }
            if !hits.isEmpty {
                var hh = h
                hh.number = 0
                // Which header row, as the single-threaded path sets it: without
                // it a `.csv2` header hit printed `0:` instead of `0a:`/`0b:`,
                // and --a1 named the wrong row. RW.
                // 第幾列標頭，與單執行緒路徑的設定相同：少了它，`.csv2` 的標頭命中印成 `0:` 而不是
                // `0a:`／`0b:`，--a1 也指到錯的那一列。RW。
                hh.headerRow = row
                try e.emit(hh, matches: hits, ctx: ctx)
            }
        }
    }

    // How many chunks may be in flight at once, decided per batch rather than
    // fixed, because what has to be held is the OUTPUT and no one can know its
    // size before running the search. The first batch is estimated from the
    // chunk size -- a report is rarely larger than the data it describes --
    // and every batch after it uses what the previous batch actually held.
    //
    // 一次可以有多少區塊在飛，是「每一批各自決定」而非固定的，因為必須被持有的是「輸出」，
    // 而沒有人能在搜尋跑完之前知道它有多大。第一批以區塊大小估算——報告很少大於它所描述的
    // 資料——之後每一批都用「上一批實際持有了多少」來決定。
    let cap = parallelMaxBytes()
    var perChunk = PARALLEL_CHUNK_BYTES
    var throttled = false
    var totalRecords = 0
    var matched = 0
    var i = 0
    while i < spans.count {
        let batch = max(1, min(workerCount(), cap / max(perChunk, 1)))
        if batch < workerCount() && !throttled {
            throttled = true
            // Said once, with the numbers, so a run slower than the machine
            // could manage is explainable rather than silently using fewer
            // workers.
            // 只說一次，並帶著數字，讓一次「比機器能力慢」的執行可以被解釋，而不是安靜地
            // 少用幾個工作者。
            Logger.shared.debug(
                "parallel: holding \(batch) chunk(s) in flight instead of \(workerCount()); "
                + "the last batch held about \(perChunk) bytes per chunk and "
                + "CSV2_PARALLEL_MAX_BYTES is \(cap)")
        }
        let hi = min(i + batch, spans.count)
        let batchStart = i
        let batchCount = hi - batchStart
        let results = ParallelBatchResults(count: batchCount)
        let planFormat = plan.format
        let headerRows = plan.headerRows
        let jsonOutput = o.json
        let normalize = o.normalize
        let pattern = o.contains ?? ""
        let isRegex = o.regex

        DispatchQueue.concurrentPerform(iterations: batchCount) { k in
            let span = spans[batchStart + k]
            var bytes: [UInt8] = []
            var hitCount = 0
            do {
                // RU. A worker that cannot open the file must fail the run: a bare
                // `return` here dropped the chunk's hits and still exited 0.
                // RU。打不開檔案的 worker 必須讓整次執行失敗：這裡原本直接 `return`，那一段的命中就
                // 不見了，而結束碼仍是 0。
                guard let h = FileHandle(forReadingAtPath: path) else {
                    throw fault("cannot open input file: \(path)", "無法開啟輸入檔：\(path)")
                }
                defer { try? h.close() }
                h.seek(toFileOffset: span.start)

                // One per worker: NSRegularExpression is not shared across
                // threads here. Phase 15.
                // 每個 worker 一份：這裡不跨執行緒共用 NSRegularExpression。第 15 階段。
                let matcher = try CellMatcher(pattern: pattern, regex: isRegex, normalize: normalize)
                let memory = ByteSink(memory: ())
                let emitter: RecordEmitter = jsonOutput
                    ? JSONEmitter(sink: memory, reportMode: true)
                    : ReportEmitter(sink: memory, needle: needle)

                // The record number and line are handed to the parser, so a
                // chunk reports exactly the addresses a full scan would.
                // 紀錄號與行號直接交給解析器，因此一個區塊回報的位址與完整掃描
                // 給出的完全相同。
                var localError: Error?
                let parser = RecordParser(format: planFormat,
                                          firstRecordNumber: span.firstRecord + headerRows,
                                          firstOffset: Int(span.start),
                                          firstLine: span.firstRecord + headerLines) { rec in
                    do {
                        var r = rec
                        r.number = rec.number - headerRows
                        try checkFieldCount(r, expected: expectedFields,
                                            what: "record \(r.number) (line \(r.line))")
                        var hits: [Int] = []
                        for (n, f) in r.fields.enumerated() {
                            if try matcher.matches(f.value, at: cellLabel(r, field: n, headerRows: headerRows)) {
                                hits.append(n)
                            }
                        }
                        if !hits.isEmpty {
                            hitCount += 1
                            try emitter.emit(r, matches: hits, ctx: ctx)
                        }
                        return true
                    } catch {
                        localError = error
                        return false
                    }
                }

                parser.chunked = true
                var remaining = Int(span.end - span.start)
                while remaining > 0 {
                    let more = try Platform.drainingPool { () -> Bool in
                        let d = h.readData(ofLength: min(remaining, 1 << 16))
                        if d.isEmpty { return false }
                        remaining -= d.count
                        try parser.feed([UInt8](d))
                        return !parser.stopped
                    }
                    if !more { break }
                }
                // RU. A chunk that ends early was not searched to its end; say so
                // rather than report the hits of part of it.
                // RU。提早結束的區塊並沒有被搜尋到底；要說出來，而不是只回報其中一部分的命中。
                if remaining > 0 && !parser.stopped {
                    throw fault("\(path) is shorter than when the search began; it changed while being read",
                                "\(path) 比搜尋開始時短；它在讀取期間被改動了")
                }
                if !parser.stopped { try parser.finish() }
                if let e = localError { throw e }
                bytes = memory.takeBytes()
            } catch {
                results.store(error: error, at: k)
                return
            }
            results.store(bytes: bytes, hits: hitCount, at: k)
        }

        let batchResult = results.snapshot()
        if let e = batchResult.error {
            // SD. Falling back to the single-threaded path re-reads from the
            // start, so on stdout every hit already sent would be printed twice
            // at rc 0. A temp file is discarded and the re-read is safe; a
            // stream cannot be taken back, so the run fails instead and says
            // how to get a clean one.
            // SD。退回單執行緒會從頭再讀一次，所以在 stdout 上，每一筆已送出的命中都會在 rc 0 下再印
            // 一次。暫存檔會被丟掉，重讀是安全的；串流收不回來，所以改成讓這次執行失敗，並說明怎麼得到
            // 乾淨的結果。
            if let ce = e as? CSV2Error, ce.message.hasPrefix("a chunk boundary fell inside"),
               outSink.hasDeliveredIrrevocably {
                throw fault(
                    "\(path): the index says this file has no embedded newlines, but a quoted field holds one; results already written to the output cannot be taken back, so the search stops here. Run it again with --no-index, or rebuild the index with --build-index",
                    "\(path)：索引說這個檔案沒有內嵌換行，但有一個引號欄位裡有；已經寫到輸出的結果收不回來，所以搜尋在此停止。請加上 --no-index 重跑，或以 --build-index 重建索引")
            }
            throw e
        }
        let fragments = batchResult.fragments
        let counts = batchResult.counts
        // What this batch actually held, which decides the next one. Measured
        // before the fragments are written and released, because afterwards
        // there is nothing left to measure.
        // 這一批實際持有了多少，決定下一批的大小。在片段被寫出並釋放「之前」量，
        // 因為之後就沒有東西可以量了。
        perChunk = max(1, fragments.reduce(0) { $0 + $1.count } / max(batchCount, 1))

        // Written in chunk order, which is what makes the output identical to
        // the single-threaded run.
        // 按區塊順序寫出，這正是輸出能與單執行緒完全相同的原因。
        for k in 0..<batchCount {
            outSink.write(fragments[k])
            matched += counts[k]
        }
        totalRecords = spans[hi - 1].firstRecord + spans[hi - 1].records - 1
        i = hi
    }

    if o.json {
        let e = JSONEmitter(sink: outSink, reportMode: true)
        try e.end(ctx, records: totalRecords, matched: matched)
    }
    try outSink.close()
    aborted = false
    Logger.shared.debug("parallel: \(totalRecords) records, \(matched) matched")
    // The metrics line belongs to every path, not only the one that ends in
    // runSelect: -debug is documented to include a `metrics:` line, and large
    // files, where peak_rss_bytes matters most, are exactly the ones that take
    // this path. Round 38, EE.
    //
    // read_bytes is the file size rather than a counter: the parallel pass
    // reads every chunk, so the two are always equal, and a counter would
    // suggest they might not be.
    // metrics 那一行屬於「每一條路徑」，不只是在 runSelect 收尾的那一條：-debug 的文件寫明會
    // 有一行 `metrics:`，而最需要 peak_rss_bytes 的大檔案，走的正是這條路徑。第 38 回合，EE。
    // 此處的 read_bytes 直接用檔案大小而非計數器：平行那一遍會讀過每一個區塊，兩者永遠相等；
    // 用計數器反而會暗示它們可能不相等。
    Metrics.report(bytesRead: Int(st.size), fileSize: Int(st.size))
}

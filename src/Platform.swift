// =====================================================================
//  Platform.swift — the one file that knows which OS this is
//  Platform.swift — 唯一一個知道「這是哪個作業系統」的檔案
//
//  Every POSIX call csv2 makes goes through here. The alternative -- an
//  #if canImport(...) beside each call site -- is how a port rots: adding a
//  third platform then means finding every site, and missing one produces a
//  build error on that platform only, months later.
//  csv2 所有的 POSIX 呼叫都經過這裡。另一種寫法——在每個呼叫點旁邊各放一組
//  #if canImport(...)——正是移植腐化的方式：新增第三個平台就得找出每一處，
//  而漏掉一處只會在那個平台上、幾個月後才變成建置錯誤。
//
//  All three branches are built and tested: Darwin on macOS, Glibc on aarch64
//  Linux and x86_64 WSL2, ucrt on Windows (x86_64-unknown-windows-msvc). The
//  Windows skips are environment limits, each named where it is skipped and
//  recorded in todo/known-defects.md.
//  三個分支都有建置與測試：Darwin 在 macOS，Glibc 在 aarch64 Linux 與 x86_64 WSL2，
//  ucrt 在 Windows（x86_64-unknown-windows-msvc）。Windows 上的略過都是環境限制，
//  各自在略過處指名，並記在 todo/known-defects.md。
// =====================================================================

import Foundation
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#elseif canImport(ucrt)
import ucrt
import WinSDK
#endif

enum Platform {

    // -----------------------------------------------------------------
    // MARK: - Autorelease drain / autorelease 排空
    // -----------------------------------------------------------------

    /// Runs `body` inside an autorelease pool where the platform has one, and
    /// plain where it does not. It serves two call sites, the read loop and
    /// `-md`'s per-row cell rendering (SP), and lives here because `autoreleasepool` does not exist on Linux Swift: at
    /// the call site it builds on macOS and fails on Linux with
    /// `cannot find 'autoreleasepool' in scope`.
    ///
    /// The pool is not decoration. `FileHandle.readData` returns Foundation
    /// objects that, on Darwin, are released only when a pool drains; without
    /// one in the loop they accumulate for the whole run and peak RSS grows
    /// with bytes read. Linux Foundation has no pools and manages `Data` by
    /// ARC, so the plain branch is correct, not a stub.
    ///
    /// 在有 autorelease pool 的平台上把 `body` 包進一個 pool，沒有的平台就直接執行。
    /// 它服務兩個呼叫點（讀取迴圈，以及 `-md` 每一列的儲存格算繪，SP），放在這裡是因為 `autoreleasepool` 在 Linux 的
    /// Swift 上不存在：寫在呼叫點旁邊，macOS 能建置，Linux 則以
    /// `cannot find 'autoreleasepool' in scope` 失敗。
    ///
    /// 這個 pool 不是裝飾。`FileHandle.readData` 回傳的 Foundation 物件在 Darwin 上
    /// 要等 pool 排空才會釋放；迴圈裡沒有 pool，它們會累積整趟執行，peak RSS 隨讀入的
    /// 位元組數成長。Linux 的 Foundation 沒有 pool、以 ARC 管理 `Data`，所以直接執行的
    /// 分支是正確的，不是空殼。
    static func drainingPool<T>(_ body: () throws -> T) rethrows -> T {
        #if canImport(Darwin)
        return try autoreleasepool(invoking: body)
        #else
        return try body()
        #endif
    }

    // -----------------------------------------------------------------
    // MARK: - Raw argv / 原始 argv
    // -----------------------------------------------------------------

    /// The bytes of one argument as the kernel delivered them, before Swift
    /// decoded it. `CommandLine.arguments` is `[String]`, and Swift builds
    /// those by decoding argv as UTF-8 **with replacement** -- so an invalid
    /// byte has already become U+FFFD before any csv2 code runs, and the value
    /// stored by `-update` is not the value that was typed.
    ///
    /// This exists to DETECT that, not to carry the bytes through: csv2 refuses
    /// such an argument rather than altering it. Threading raw bytes through
    /// every value path would be the other answer and a much larger change;
    /// refusing is the one this project's own rule already prescribes -- do not
    /// silently repair malformed input, report it and exit non-zero.
    ///
    /// Here rather than at the call site because reaching argv is a per-platform
    /// question, which is this file's whole reason for existing.
    ///
    /// 一個參數在「Swift 解碼之前」、由核心交過來的原始位元組。`CommandLine.arguments`
    /// 是 `[String]`，而 Swift 是以「UTF-8 解碼、無效處以替代字元補上」的方式建出它們的
    /// ——因此在任何 csv2 的程式碼執行之前，無效位元組就已經變成 U+FFFD，而 `-update`
    /// 存進去的值並不是使用者打的那個值。
    /// 它的用途是「偵測」，不是把位元組一路帶過去：csv2 會拒絕這樣的參數，而不是改動它。
    /// 把原始位元組穿過每一條值的路徑是另一個答案，而且是大得多的改動；拒絕才是本專案自己
    /// 的規則早已規定的那一個——不要靜默修復格式錯誤的輸入，指出它並以非零結束。
    /// 放在這裡而不是呼叫點旁邊，因為「怎麼拿到 argv」是一個依平台而異的問題，
    /// 而那正是這個檔案存在的全部理由。
    static func rawArgumentIsValidUTF8(at index: Int) -> Bool {
        guard index >= 0, index < Int(CommandLine.argc),
              let argv = CommandLine.unsafeArgv[index] else { return true }
        var bytes: [UInt8] = []
        var p = argv
        while p.pointee != 0 {
            bytes.append(UInt8(bitPattern: p.pointee))
            p += 1
        }
        return String(bytes: bytes, encoding: .utf8) != nil
    }

    // -----------------------------------------------------------------
    // MARK: - Atomic replace / 原子性取代
    // -----------------------------------------------------------------

    /// POSIX rename(2): atomic within a filesystem, so a reader sees either
    /// the whole old file or the whole new one. Windows `rename` REFUSES to
    /// overwrite an existing target, which is exactly what this needs to do,
    /// so the Windows branch uses MoveFileExW with MOVEFILE_REPLACE_EXISTING.
    /// Using plain rename there would fail on every write to a file that
    /// already exists -- which is every in-place edit.
    /// POSIX rename(2)：在同一檔案系統內是原子的，讀者要嘛看到完整的舊檔、
    /// 要嘛看到完整的新檔。Windows 的 `rename` **拒絕覆蓋既有目標**，而覆蓋正是
    /// 此處必須做的事，因此 Windows 分支改用帶 MOVEFILE_REPLACE_EXISTING 的
    /// MoveFileExW。在那裡直接用 rename，會在每一次「寫入既有檔案」時失敗——
    /// 也就是每一次就地編輯。
    static func replaceFile(_ from: String, _ to: String) -> Bool {
        #if canImport(ucrt)
        return from.withCString(encodedAs: UTF16.self) { f in
            to.withCString(encodedAs: UTF16.self) { t in
                MoveFileExW(f, t, DWORD(MOVEFILE_REPLACE_EXISTING))
            }
        }
        #else
        return rename(from, to) == 0
        #endif
    }

    enum NoReplaceMove { case moved, exists, failed(String) }

    /// Move a finished temp file to a name that must still be FREE. Phase 13:
    /// `-create` never replaces a file, and checking first then renaming would
    /// replace one created between the two steps.
    ///
    /// POSIX: link(2) fails with EEXIST if the name is taken -- the check and
    /// publication are one step. If linking fails, do not fall back to rename:
    /// it would race with another creator and could replace its file.
    /// Windows: MoveFileExW without MOVEFILE_REPLACE_EXISTING refuses an
    /// existing target by itself.
    ///
    /// 把寫好的暫存檔移到一個「必須仍然空著」的名字。第 13 階段：`-create` 絕不取代檔案，而先檢查
    /// 再 rename 會取代一個在兩步之間被建立的檔案。
    /// POSIX：名字已被佔用時 link(2) 以 EEXIST 失敗，檢查與發布是同一步。硬連結失敗時不能退回
    /// rename，否則可能覆寫另一個行程剛建立的檔案。Windows：不帶 MOVEFILE_REPLACE_EXISTING 的 MoveFileExW 本身
    /// 就會拒絕既有目標。
    static func moveNoReplace(_ from: String, _ to: String) -> NoReplaceMove {
        #if canImport(ucrt)
        let ok = from.withCString(encodedAs: UTF16.self) { f in
            to.withCString(encodedAs: UTF16.self) { t in MoveFileExW(f, t, 0) }
        }
        if ok { return .moved }
        let err = GetLastError()
        // ERROR_FILE_EXISTS (80) and ERROR_ALREADY_EXISTS (183).
        if err == 80 || err == 183 { return .exists }
        return .failed("Windows error \(err)")
        #else
        if link(from, to) == 0 {
            _ = unlink(from)
            return .moved
        }
        let err = errno
        if err == EEXIST { return .exists }
        return .failed(String(cString: strerror(err)))
        #endif
    }

    /// The reason the last call failed, in words. Windows MoveFileExW reports
    /// through GetLastError rather than errno, so asking errno there would
    /// print a stale or meaningless message.
    /// 上一次呼叫失敗的原因，以文字表示。Windows 的 MoveFileExW 是透過
    /// GetLastError 回報而非 errno，在那裡去問 errno 會印出一個過期或無意義的訊息。
    static func lastErrorText() -> String {
        #if canImport(ucrt)
        return "Windows error \(GetLastError())"
        #else
        return String(cString: strerror(errno))
        #endif
    }

    // -----------------------------------------------------------------
    // MARK: - Durability / 落地
    // -----------------------------------------------------------------

    // -----------------------------------------------------------------
    // MARK: - Process and terminal / 行程與終端機
    // -----------------------------------------------------------------

    static func processID() -> Int32 {
        #if canImport(ucrt)
        return _getpid()
        #else
        return getpid()
        #endif
    }

    /// Whether a descriptor is a terminal. csv2 uses this for one decision
    /// only, and it is a security-relevant one: a prompt that cannot be shown
    /// must never be treated as a yes.
    /// 某個描述子是不是終端機。csv2 只用它做一個決定，而那個決定與安全有關：
    /// 無法顯示的提示絕不可視為「是」。
    static func isTerminal(_ fd: Int32) -> Bool {
        #if canImport(ucrt)
        return _isatty(fd) != 0
        #else
        return isatty(fd) == 1
        #endif
    }

    static var stdinFD: Int32 {
        #if canImport(ucrt)
        return 0
        #else
        return STDIN_FILENO
        #endif
    }

    static var stderrFD: Int32 {
        #if canImport(ucrt)
        return 2
        #else
        return STDERR_FILENO
        #endif
    }

    // -----------------------------------------------------------------
    // MARK: - File identity for the index / 索引用的檔案識別
    // -----------------------------------------------------------------

    /// Size and modification time, used as an O(1) heuristic for whether an
    /// index still describes its data file.
    ///
    /// The nanosecond field is where the three platforms disagree: Darwin has
    /// st_mtimespec, Linux has st_mtim, and Windows `_stat64` has only
    /// whole-second st_mtime. Reporting 0 nanoseconds there costs only
    /// resolution: the index is a heuristic by design, and the head/tail
    /// hashes carry the real weight.
    /// 大小與修改時間，作為「索引是否仍描述其資料檔」的 O(1) 啟發式判斷。
    ///
    /// 奈秒欄位正是三個平台分歧之處：Darwin 是 st_mtimespec、Linux 是 st_mtim，
    /// 而 Windows 的 `_stat64` 只有整秒的 st_mtime。在那裡回報 0 奈秒只犧牲解析度：
    /// 索引本來就是啟發式的，真正的份量在前後段的雜湊上。
    static func fileIdentity(path: String) -> (size: UInt64, mtimeSec: Int64, mtimeNsec: Int64)? {
        #if canImport(ucrt)
        var st = _stat64()
        let rc = path.withCString(encodedAs: UTF16.self) { _wstat64($0, &st) }
        guard rc == 0 else { return nil }
        return (UInt64(st.st_size), Int64(st.st_mtime), 0)
        #else
        var st = stat()
        guard stat(path, &st) == 0 else { return nil }
        #if canImport(Darwin)
        return (UInt64(st.st_size), Int64(st.st_mtimespec.tv_sec), Int64(st.st_mtimespec.tv_nsec))
        #else
        return (UInt64(st.st_size), Int64(st.st_mtim.tv_sec), Int64(st.st_mtim.tv_nsec))
        #endif
        #endif
    }

    /// Open a file for appending, with the append happening in the KERNEL on
    /// every write rather than once at open.
    ///
    /// `FileHandle(forWritingAtPath:)` followed by `seekToEndOfFile()` is not
    /// the same thing, and the difference is invisible with one process. The
    /// seek fixes an offset at open time; a second process that appends in
    /// between leaves this one writing over what it wrote. The loss is silent:
    /// whole entries vanish, none malformed, every run exits 0.
    ///
    /// `O_APPEND` moves the seek-and-write into a single kernel operation, so
    /// concurrent writers cannot land on the same offset.
    ///
    /// On Windows the CRT's `_O_APPEND` only seeks before each write, which
    /// narrows the window but is not atomic across processes; the Windows
    /// branch therefore opens with FILE_APPEND_DATA instead (see below).
    ///
    /// 以「追加」開啟檔案，而追加發生在**核心**、在每一次寫入時，不是在開檔時發生一次。
    ///
    /// `FileHandle(forWritingAtPath:)` 之後接 `seekToEndOfFile()` 不是同一件事，而這個
    /// 差別在單一行程下看不出來。那個 seek 在開檔當下固定了一個位移；若第二個行程在中間
    /// 追加，這個行程就會蓋掉對方寫的東西。遺失是靜默的：整筆消失、沒有一筆是壞的、每次都
    /// 以 0 結束。
    ///
    /// `O_APPEND` 把 seek 與 write 合成單一次核心操作，並行的寫入者因此不可能落在同一個
    /// 位移上。
    ///
    /// Windows 上 CRT 的 `_O_APPEND` 只是在每次寫入前 seek，窗口變小，但跨行程並非
    /// 不可分割；因此 Windows 分支改以 FILE_APPEND_DATA 開啟（見下）。
    static func openForAppend(path: String) -> FileHandle? {
        #if canImport(ucrt)
        // FILE_APPEND_DATA without FILE_WRITE_DATA is Windows' real atomic
        // append: the OS moves to the end and writes as one operation, so two
        // processes cannot land on the same offset. Reached through
        // CreateFileW because Swift for Windows marks `_open` unavailable, and
        // handed to a CRT descriptor so the rest of this file stays one code
        // path.
        //
        // Seeking before every write (the CRT's _O_APPEND) is not enough: with
        // several processes appending to one log, whole entries are still lost.
        //
        // FILE_APPEND_DATA（且不帶 FILE_WRITE_DATA）是 Windows 上真正的不可分割追加：
        // 由作業系統移到檔尾並寫入，合為一次操作，因此兩個行程不可能落在同一個位移上。
        // 以 CreateFileW 取得，因為 Swift for Windows 把 `_open` 標為不可用；再交給一個
        // CRT 描述子，讓這個檔案其餘部分維持單一條程式路徑。
        //
        // 每次寫入前 seek（CRT 的 _O_APPEND）不夠：多個行程追加到同一個 log 時，
        // 仍會整筆遺失。
        let handle: HANDLE = path.withCString(encodedAs: UTF16.self) { wpath in
            CreateFileW(wpath,
                        DWORD(FILE_APPEND_DATA),
                        DWORD(FILE_SHARE_READ | FILE_SHARE_WRITE),
                        nil,
                        DWORD(OPEN_ALWAYS),
                        DWORD(FILE_ATTRIBUTE_NORMAL),
                        nil)
        }
        guard handle != INVALID_HANDLE_VALUE else { return nil }
        let fd = _open_osfhandle(intptr_t(bitPattern: handle), _O_APPEND | _O_BINARY)
        guard fd >= 0 else { CloseHandle(handle); return nil }
        return FileHandle(fileDescriptor: fd, closeOnDealloc: true)
        #else
        let fd = open(path, O_WRONLY | O_APPEND | O_CREAT, 0o644)
        guard fd >= 0 else { return nil }
        return FileHandle(fileDescriptor: fd, closeOnDealloc: true)
        #endif
    }

    /// Write to a handle from `openForAppend`. The append property is held by
    /// the operating system on every platform, so this is a plain write. Do
    /// not add a seek-to-end here: that narrows the race but does not close
    /// it. The function stays so call sites need not know the platform.
    /// 寫入由 `openForAppend` 取得的 handle。「追加」這個性質在每個平台上都由作業系統
    /// 持有，因此這裡就是一次單純的寫入。不要在這裡加「先 seek 到檔尾」：那只縮小競爭
    /// 窗口，關不上它。這個函式留著，是為了讓呼叫端不必知道自己在哪個平台上。
    static func appendWrite(_ h: FileHandle, _ data: Data) {
        h.write(data)
    }

    /// Windows' C runtime opens fd 1 and fd 2 in TEXT mode, where every `\n`
    /// written becomes `\r\n`. Foundation's `FileHandle.write` never met this
    /// because it writes through the Win32 handle and not the CRT descriptor;
    /// `_write` does meet it, and the symptom is output that differs from the
    /// expected only by an invisible CR (`got 'zzz', want 'zzz'`).
    ///
    /// Set idempotently before a write. It restores the promise the README
    /// makes in one line: output always uses `\n`, on every platform. Calling
    /// `_setmode` again is cheaper and safer than shared mutable bookkeeping.
    ///
    /// Windows 的 C runtime 以「文字模式」開啟 fd 1 與 fd 2，在那裡每一個寫出的 `\n` 都會
    /// 變成 `\r\n`。Foundation 的 `FileHandle.write` 從未遇到這件事，因為它寫的是 Win32
    /// handle 而不是 CRT 描述子；`_write` 則會遇到，症狀是輸出與預期只差一個看不見的 CR
    /// （`got 'zzz', want 'zzz'`）。
    ///
    /// 在寫出前以冪等方式設定。它守住 README 用一句話給出的那個承諾：輸出一律使用 `\n`，
    /// 在每一個平台上。再次呼叫 `_setmode`，比維護一份共享可變狀態更便宜也更安全。
    private static func ensureBinaryMode(_ fd: Int32) {
        #if canImport(ucrt)
        _ = _setmode(fd, _O_BINARY)
        #endif
    }

    /// Writes every byte, or returns the errno that stopped it. 0 means all of
    /// them went.
    ///
    /// EPIPE is the one failure that is not an error: the reader left, and a
    /// filter should die of SIGPIPE like every other one. Everything else IS an
    /// error and is handed back to the caller, who knows which file it was and
    /// can say so. Treating them alike makes a full disk look exactly like
    /// `| head`: exit 141, nothing on stderr, a half-written file on disk, and
    /// 141 is the status the README tells callers to disregard.
    /// 把每一個位元組寫出去，或回傳讓它停下來的 errno。0 表示全部寫完。
    /// EPIPE 是唯一「不算錯誤」的失敗：讀端走了，而一個 filter 應該像其他每一個那樣死於
    /// SIGPIPE。其餘都**是**錯誤，交還給呼叫端——它知道那是哪一個檔案，說得出口。把兩者
    /// 一視同仁，「磁碟寫滿」就會長得跟 `| head` 一模一樣：以 141 結束、stderr 一片空白、
    /// 磁碟上留著寫到一半的檔案，而 141 正是 README 叫呼叫端不必理會的那個狀態。
    ///
    /// When the reader has gone, it stops the way a Unix filter stops.
    ///
    /// `FileHandle.write` cannot be used for this. swift-corelibs-foundation
    /// implements it with `try!`, so `EPIPE` is not an error to handle but a
    /// fatal one: on Linux and Windows it dies of SIGILL, exit 132, with a
    /// Swift backtrace on stderr under `| head`. Darwin's Foundation does not,
    /// so testing on macOS alone hides it.
    ///
    /// A filter whose reader has left has nothing left to do and nothing to
    /// say. On POSIX it dies of SIGPIPE, which is exit 141 and is what the
    /// shell and every other tool in the pipeline expect. Windows has no
    /// SIGPIPE, so 141 is produced directly -- the number is a convention
    /// there rather than a signal, and using the same one keeps a script that
    /// checks for it portable.
    ///
    /// 當讀取端已經離開時，它以「一個 Unix filter 該有的方式」停下來。
    ///
    /// 這裡不能用 `FileHandle.write`。swift-corelibs-foundation 用 `try!` 實作它，於是
    /// `EPIPE` 不是一個「要處理的錯誤」而是一個「致命錯誤」：在 Linux 與 Windows 上會
    /// 死於 SIGILL、結束狀態 132，並在 `| head` 時把 Swift backtrace 印到 stderr。
    /// Darwin 的 Foundation 不會，所以只在 macOS 上測會看不出來。
    ///
    /// 一個讀取端已經離開的 filter，沒有事情要做，也沒有話要說。在 POSIX 上它死於 SIGPIPE，
    /// 也就是結束狀態 141，那是 shell 與管線中其他每一個工具所預期的。Windows 沒有 SIGPIPE，
    /// 因此直接產生 141——在那裡這個數字是一個約定而不是訊號，而沿用同一個數字，可以讓
    /// 「會去檢查它」的腳本保持可攜。
    ///
    /// Takes a DESCRIPTOR, not a FileHandle, because Swift for Windows marks
    /// `FileHandle.fileDescriptor` unavailable outright ("Cannot perform
    /// non-owning handle to fd conversion"). Every sink writes through it --
    /// stdout and stderr (fd 1 and 2 in the C runtime on every platform csv2
    /// builds for), temp files opened by openForWrite, and the append path's
    /// descriptor -- so nothing has to be converted. Only a pipe can meet
    /// EPIPE; for a file the failure is a full disk or the like, returned as
    /// the errno.
    /// 接受的是「描述子」而不是 FileHandle，因為 Swift for Windows 直接把
    /// `FileHandle.fileDescriptor` 標為不可用。每個 sink 都經由它寫出——stdout 與 stderr（在 csv2
    /// 建置的每個平台上、於 C runtime 中是 fd 1 與 2）、openForWrite 開的暫存檔、以及追加路徑的描述子——
    /// 因此沒有任何東西需要轉換。只有管線會遇到 EPIPE；檔案的失敗是磁碟寫滿之類，以 errno 回傳。
    @discardableResult
    static func writeAll(fd: Int32, _ bytes: [UInt8]) -> Int32 {
        if bytes.isEmpty { return 0 }
        ensureBinaryMode(fd)
        var off = 0
        var failure: Int32 = 0
        bytes.withUnsafeBufferPointer { buf in
            guard let base = buf.baseAddress else { return }
            while off < bytes.count {
                let remaining = min(bytes.count - off, 1 << 30)
                #if canImport(ucrt)
                let n = Int(_write(fd, base + off, UInt32(remaining)))
                #else
                let n = write(fd, base + off, remaining)
                #endif
                if n > 0 { off += n; continue }
                #if canImport(ucrt)
                // Windows has no SIGPIPE, and csv2 emulates one deliberately:
                // `| head -1` must end in 141 here as it does everywhere else,
                // which is what T110d pins. So a departed reader has to be
                // told apart from every other write failure, and the CRT's
                // errno is not enough -- the answer is in GetLastError.
                // ERROR_BROKEN_PIPE is the reader closing its end;
                // ERROR_NO_DATA is the same thing on a named pipe.
                // Windows 沒有 SIGPIPE，而 csv2 是刻意模擬它的：`| head -1` 在這裡也必須以
                // 141 結束，一如其他每一個平台，那正是 T110d 釘住的東西。因此「讀端走了」
                // 必須與其他每一種寫入失敗分開，而 CRT 的 errno 不足以分辨——答案在
                // GetLastError 裡。ERROR_BROKEN_PIPE 是讀端關掉了它那一端；具名管線上
                // 的同一件事則是 ERROR_NO_DATA。
                let winErr = GetLastError()
                if errno == EPIPE || winErr == ERROR_BROKEN_PIPE || winErr == ERROR_NO_DATA {
                    readerHasGone()
                }
                failure = errno == 0 ? EIO : errno
                return
                #else
                if n < 0 && errno == EINTR { continue }
                if n < 0 && errno == EPIPE { readerHasGone() }
                failure = n < 0 ? errno : EIO
                return
                #endif
            }
        }
        return failure
    }

    /// Open a file for writing, truncating it. A descriptor, and nothing else.
    ///
    /// No FileHandle: wrapping a CRT descriptor in one and then calling
    /// `synchronize()` kills csv2 on Windows with no message, on every `-o`
    /// and `--in-place` run. FileHandle on Windows carries a HANDLE of its own
    /// and a descriptor it was handed is not the same thing. The temp file is
    /// opened, written, synced and closed through the descriptor on every
    /// platform, which is also one code path instead of two.
    /// 以寫入開啟並截斷一個檔案。回傳一個描述子，沒有別的。
    /// 不用 FileHandle：把一個 CRT 描述子包進 FileHandle、再呼叫 `synchronize()`，會讓
    /// csv2 在 Windows 上無聲死去，每一次 `-o` 與 `--in-place` 都是。Windows 上的
    /// FileHandle 自己帶著一個 HANDLE，而「別人交給它的描述子」不是同一個東西。暫存檔在
    /// 每個平台上都以描述子開啟、寫入、同步與關閉，這也讓兩條程式路徑併成一條。
    /// The soft limit on open descriptors, or nil where there is none to read
    /// (Windows).
    /// 開啟描述子數量的軟上限；沒有可讀的上限（Windows）時為 nil。
    static func openFileLimit() -> Int? {
        #if canImport(ucrt)
        return nil
        #else
        var rl = rlimit()
        // RLIM_INFINITY is not imported on every platform; unlimited clamps to
        // Int.max, which is never "low".
        // RLIM_INFINITY 不是每個平台都匯入；無上限會被夾到 Int.max，永遠不算「低」。
        // The resource argument's type differs as getrusage's does: Int32 on
        // Darwin and musl, an imported enum on glibc.
        // resource 參數的型別與 getrusage 一樣有差異：Darwin 與 musl 上是 Int32，glibc 上是匯入的 enum。
        #if canImport(Darwin) || canImport(Musl)
        let resource: Int32 = RLIMIT_NOFILE
        #else
        let resource: Int32 = Int32(RLIMIT_NOFILE.rawValue)
        #endif
        guard getrlimit(resource, &rl) == 0 else { return nil }
        return Int(clamping: rl.rlim_cur)
        #endif
    }

    static func openForWrite(path: String) -> Int32? {
        #if canImport(ucrt)
        let h: HANDLE = path.withCString(encodedAs: UTF16.self) { wpath in
            CreateFileW(wpath,
                        DWORD(GENERIC_WRITE),
                        DWORD(FILE_SHARE_READ),
                        nil,
                        DWORD(CREATE_NEW),
                        DWORD(FILE_ATTRIBUTE_NORMAL),
                        nil)
        }
        guard h != INVALID_HANDLE_VALUE else { return nil }
        let fd = _open_osfhandle(intptr_t(bitPattern: h), _O_BINARY)
        guard fd >= 0 else { CloseHandle(h); return nil }
        return fd
        #else
        // 0600, not the umask's 0644. The temp file holds the whole contents of
        // the file being edited, and copyMode does not run until just before
        // the rename -- with 0644 a 0600 source would sit world-readable for
        // the whole write, and the README's "an edit does not change who can
        // read it" would hold only for the finished file.
        //
        // Starting private and widening at the end is the right order: the
        // mode that matters during the write is the source's, and 0600 is
        // never wider than that.
        // 用 0600，不是 umask 的 0644。暫存檔裝的是「正在被編輯的那個檔案」的全部內容，而
        // copyMode 要到 rename 之前才執行——若用 0644，一個 0600 的來源在整個寫入期間都會
        // 對所有人可讀，而 README 那句「一次編輯不會改變誰讀得到它」就只對完成後的檔案成立。
        // 先私有、最後再放寬，才是對的順序：寫入期間該生效的是來源的模式，而 0600 永遠不會
        // 比它更寬。
        // O_EXCL (CREATE_NEW on Windows): the name must not exist yet, so a
        // file or symlink planted at the temp name is refused rather than
        // written through. O_NOFOLLOW says the same for a symlink. RY.
        // O_EXCL（Windows 上是 CREATE_NEW）：這個名字必須尚不存在，所以預先放在暫存名上的檔案或
        // symlink 會被拒絕，而不是被穿透寫入。O_NOFOLLOW 對 symlink 說的是同一件事。RY。
        let fd = open(path, O_WRONLY | O_CREAT | O_EXCL | O_NOFOLLOW, 0o600)
        guard fd >= 0 else { return nil }
        return fd
        #endif
    }

    /// Force a file's data to the filesystem before it is renamed into place.
    ///
    /// rename(2) alone gives atomicity for CONCURRENT READERS -- a reader holds
    /// either the old inode or the new one, never a half-written file. It does
    /// NOT give durability across a crash: the rename can reach the disk while
    /// the temp file's data blocks have not, leaving a file that exists, is
    /// named correctly, and is empty or truncated.
    ///
    /// Those are two different guarantees. The plan's "all-new or all-old"
    /// promise for data files depends on the second, so it has to be real.
    /// 在檔案被 rename 就位之前，強制把它的資料寫到檔案系統。
    ///
    /// 單靠 rename(2) 提供的是「並行讀者」的原子性——讀者持有的要嘛是舊 inode、
    /// 要嘛是新的，絕不會是寫到一半的檔案。它「不」提供當機後的持久性：rename 可能
    /// 已經落地，而暫存檔的資料區塊還沒有，留下一個存在、名字正確、但內容是空的或
    /// 被截斷的檔案。
    ///
    /// 那是兩個不同的保證。計畫對資料檔「要嘛全新、要嘛全舊」的承諾仰賴的是第二個，
    /// 所以它必須是真的。
    ///
    /// On Darwin plain fsync() only pushes data to the drive, which may still
    /// hold it in a volatile write cache; F_FULLFSYNC is what actually flushes
    /// that cache. With plain fsync() alone, "durable" would be only half true.
    /// 在 Darwin 上，單純的 fsync() 只把資料推給磁碟，而磁碟可能仍將它留在揮發性的
    /// 寫入快取中；真正沖掉該快取的是 F_FULLFSYNC。只用 fsync()，「已持久」就只對一半。
    ///
    /// Flush a descriptor's data to the medium, not just to the OS cache.
    /// `_commit` is the CRT's fsync; F_FULLFSYNC is the only thing on Darwin
    /// that reaches the platter rather than the drive's own cache.
    ///
    /// Takes a descriptor, not a FileHandle: `FileHandle.fileDescriptor` is
    /// unavailable on Windows, and `synchronize()` on a handle wrapping a CRT
    /// descriptor kills every -o run there silently.
    /// 把一個描述子的資料送到儲存媒體，而不只是送進作業系統的快取。
    /// `_commit` 是 CRT 的 fsync；在 Darwin 上，只有 F_FULLFSYNC 會真正抵達碟片，
    /// 而不是停在磁碟自己的快取裡。
    /// 接受描述子而不是 FileHandle：`FileHandle.fileDescriptor` 在 Windows 上不可用，
    /// 而對包著 CRT 描述子的 handle 呼叫 `synchronize()`，會讓那裡每一次 -o 無聲死去。
    static func syncFD(_ fd: Int32) -> Bool {
        #if canImport(ucrt)
        return _commit(fd) == 0
        #elseif canImport(Darwin)
        if fcntl(fd, F_FULLFSYNC) == 0 { return true }
        // Some filesystems do not implement F_FULLFSYNC and return ENOTSUP.
        // 有些檔案系統未實作 F_FULLFSYNC，會回傳 ENOTSUP。
        return fsync(fd) == 0
        #else
        return fsync(fd) == 0
        #endif
    }

    static func closeFD(_ fd: Int32) {
        #if canImport(ucrt)
        _ = _close(fd)
        #else
        _ = close(fd)
        #endif
    }

    /// Everything csv2 says to stderr goes through here.
    ///
    /// Not `FileHandle.standardError.write`: that answers a failed write with
    /// an exception nobody catches, so `csv2 -get 9:9 -i f.csv 2>&-` -- an
    /// ordinary thing for a script to do -- would exit 134 while printing the
    /// refusal, instead of the documented 1.
    ///
    /// A departed reader still ends the process with SIGPIPE, inside
    /// writeAll: `csv2 -debug 2>&1 | head -1` is a pipeline, not a fault. Any
    /// other failure means stderr cannot be written, and there is nothing
    /// further to say about it -- the caller's exit status is what carries the
    /// news.
    /// csv2 對 stderr 說的每一句話都走這裡。
    /// 不用 `FileHandle.standardError.write`：它對「寫入失敗」的回答是一個沒有人接的例外，
    /// 因此 `csv2 -get 9:9 -i f.csv 2>&-`——腳本裡很平常的寫法——會在印出拒絕訊息時
    /// 以 134 結束，而不是文件記載的 1。
    /// 讀端離開仍然會在 writeAll 裡以 SIGPIPE 結束行程：`csv2 -debug 2>&1 | head -1`
    /// 是一條管線，不是故障。其餘的失敗只表示 stderr 寫不出去，而那件事沒有別的話好說
    /// ——把消息帶出去的是呼叫端拿到的結束狀態。
    static func writeStderr(_ text: String) {
        _ = writeAll(fd: 2, [UInt8](text.utf8))
    }

    /// The same for stdout, and it exists because `print()` is not equivalent
    /// here. On Windows `print()` goes through the CRT's TEXT-mode stdout,
    /// which turns every `\n` into `\r\n` -- `--dry-run`, `--version` and
    /// `--help` would emit CRLF while the data path emits LF on the same
    /// stream, breaking "output always uses LF as the end of line". KT.
    /// stdout 的同一件事，而它之所以存在，是因為 `print()` 在這裡並不等價。Windows 上的
    /// `print()` 走的是 CRT 的**文字模式** stdout，那會把每一個 `\n` 換成 `\r\n`——
    /// `--dry-run`、`--version` 與 `--help` 會輸出 CRLF，而資料路徑在同一條流上輸出 LF，
    /// 違反「輸出永遠以 LF 作為行尾」。KT。
    static func writeStdout(_ text: String) {
        _ = writeAll(fd: 1, [UInt8](text.utf8))
    }

    /// The answer `fileKind(path:)` gives.
    /// `fileKind(path:)` 給出的答案。
    enum FileKind { case regular, directory, fifo, other }

    /// The append descriptor itself, for a caller that wants `writeAll`'s error
    /// handling rather than `FileHandle.write`'s `try!`.
    ///
    /// `FileHandle.fileDescriptor` cannot be used to get here: it is marked
    /// unavailable on Windows, and using it breaks the Windows build.
    /// 追加用的描述子本身，給「想要 writeAll 的錯誤處理、而不是 FileHandle.write 的 try!」
    /// 的呼叫端。
    ///
    /// 不能用 `FileHandle.fileDescriptor` 來取得它：那在 Windows 上被標記為「不可用」，
    /// 用了就會讓 Windows 建置失敗。
    static func openAppendFD(path: String) -> Int32? {
        #if canImport(ucrt)
        let handle: HANDLE = path.withCString(encodedAs: UTF16.self) { wpath in
            CreateFileW(wpath,
                        DWORD(FILE_APPEND_DATA),
                        DWORD(FILE_SHARE_READ | FILE_SHARE_WRITE),
                        nil,
                        DWORD(OPEN_EXISTING),
                        DWORD(FILE_ATTRIBUTE_NORMAL),
                        nil)
        }
        guard handle != INVALID_HANDLE_VALUE else { return nil }
        let fd = _open_osfhandle(intptr_t(bitPattern: handle), _O_APPEND | _O_BINARY)
        guard fd >= 0 else { CloseHandle(handle); return nil }
        return fd
        #else
        let fd = open(path, O_WRONLY | O_APPEND)
        return fd >= 0 ? fd : nil
        #endif
    }

    /// Device and inode: the pair that says two names are ONE file, which a
    /// path comparison cannot. `-i x -o y` where the two are hard links to the
    /// same inode passes every spelling check -- `./`, `../`, absolute,
    /// symlink -- and without this would break the link at rc=0, leaving one
    /// name holding the edit and the other holding what used to be shared.
    /// On Windows this goes through GetFileInformationByHandle rather than the
    /// CRT's stat(), which reports inode 0 for everything; nil there only on a
    /// filesystem that keeps no file index at all.
    /// 裝置號與 inode：這一對才說得出「兩個名字是同一個檔案」，而比對路徑說不出。
    /// `-i x -o y` 在兩者是同一個 inode 的硬連結時，會通過每一種拼法的檢查——`./`、`../`、
    /// 絕對路徑、symlink——少了這個就會以 rc=0 把那個連結斷開，留下一個「有這次編輯」的名字，
    /// 和一個「還是原本共用內容」的名字。Windows 上改走 GetFileInformationByHandle，而不是
    /// CRT 的 stat()——後者對所有檔案都回報 inode 0；只有在「完全不保存 file index」的檔案系統上
    /// 才回傳 nil。
    static func fileNode(path: String) -> (dev: UInt64, ino: UInt64)? {
        #if canImport(ucrt)
        // The CRT's stat() reports inode 0 for everything -- a limit of the
        // CRT, not of Windows. GetFileInformationByHandle gives the real
        // answer: a volume serial number and a 64-bit file index, exactly the
        // pair this function is for. Without it, `-o` onto a hard link of `-i`
        // is accepted at rc=0 and silently breaks the link, and the README
        // states the guarantee with no Windows exception. JU.
        //
        // The return value is checked through the OUTPUT rather than the BOOL.
        // Swift imports Windows BOOL as WindowsBool, and how it may be tested
        // in a condition has changed between toolchains; a zeroed struct after
        // a failed call is unambiguous in every version, and this platform's
        // build cannot be checked from the macOS host.
        //
        // CRT 的 stat() 對每個檔案都回報 inode 0——那是 CRT 的限制，不是 Windows 的。
        // GetFileInformationByHandle 給得出真正的答案：一個磁碟區序號與一個 64 位元的
        // file index，正好就是這個函式要的那一對。少了它，`-o` 指向 `-i` 的一個硬連結會以
        // rc=0 被接受並安靜地斷開那個連結，而 README 陳述那條保證時沒有為 Windows 開例外。JU。
        // 回傳值是透過「輸出」而不是那個 BOOL 來檢查的。Swift 把 Windows 的 BOOL 匯入為
        // WindowsBool，而它在條件式裡能怎麼測試，在不同工具鏈之間變動過；呼叫失敗後保持全零的
        // 結構在每個版本裡都毫無歧義，而這個平台的建置無法在 macOS 主機上檢查。
        let handle: HANDLE = path.withCString(encodedAs: UTF16.self) { wpath in
            CreateFileW(wpath,
                        DWORD(FILE_READ_ATTRIBUTES),
                        DWORD(FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE),
                        nil,
                        DWORD(OPEN_EXISTING),
                        DWORD(FILE_FLAG_BACKUP_SEMANTICS),
                        nil)
        }
        guard handle != INVALID_HANDLE_VALUE else { return nil }
        defer { CloseHandle(handle) }
        var info = BY_HANDLE_FILE_INFORMATION()
        _ = GetFileInformationByHandle(handle, &info)
        let ino = (UInt64(info.nFileIndexHigh) << 32) | UInt64(info.nFileIndexLow)
        // A file index of 0 is what a filesystem that does not keep one
        // reports -- FAT, and some network redirectors. "Cannot tell" is the
        // safe answer there: the caller falls back to comparing paths.
        // file index 為 0，是「不保存 file index 的檔案系統」會回報的——FAT，以及某些網路
        // redirector。在那裡回答「說不出來」是安全的：呼叫端會退回去比對路徑。
        guard ino != 0 else { return nil }
        return (UInt64(info.dwVolumeSerialNumber), ino)
        #else
        var st = stat()
        guard stat(path, &st) == 0 else { return nil }
        // bitPattern, not UInt64(_:). `st_dev` is a SIGNED 32-bit dev_t on
        // Darwin and a device node's is negative: /dev/null reports -1, and
        // `UInt64(-1)` is a Swift trap -- SIGTRAP, exit 133, nothing on either
        // stream -- which would turn `-o /dev/null` from the documented refusal
        // into a silent crash. The identity is only ever compared for equality,
        // so the bit pattern is all it needs.
        // 用 bitPattern，不用 UInt64(_:)。Darwin 上的 `st_dev` 是「有號」的 32 位元 dev_t，
        // 而一個裝置節點的值是負的：/dev/null 回報 -1，而 `UInt64(-1)` 是一個 Swift trap
        // ——SIGTRAP、exit 133、兩條輸出流上都沒有東西——會讓 `-o /dev/null` 從有記載的拒絕
        // 變成無聲的當機。這個身分只會被拿去比對相等，因此位元樣式就是它需要的全部。
        return (UInt64(bitPattern: Int64(st.st_dev)), UInt64(st.st_ino))
        #endif
    }

    /// A blocking read-only open, for the one input that needs to WAIT: a
    /// FIFO with no writer yet. Returns -1 on failure.
    /// 一個會阻塞的唯讀開檔，給那個唯一需要「等」的輸入用：一個還沒有寫入端的 FIFO。
    /// 失敗時回傳 -1。
    static func openBlockingForRead(path: String) -> Int32 {
        #if canImport(ucrt)
        return -1   // no FIFOs in a path name on Windows / Windows 的路徑名裡沒有 FIFO
        #else
        return open(path, O_RDONLY)
        #endif
    }

    /// `nil` if the path could be examined; otherwise the `errno` that stopped
    /// it.
    ///
    /// `fileKind` answers nil for BOTH "there is nothing there" and "not
    /// allowed to look", and a caller reading nil as the first says something
    /// false whenever it was the second: a permission error, an ELOOP, or a
    /// name too long would all be reported as "the directory X does not
    /// exist". The errno tells them apart.
    ///
    /// `nil` 代表那條路徑檢視得了；否則回傳「阻止了它」的那個 errno。
    ///
    /// `fileKind` 對「那裡什麼都沒有」與「不被允許去看」都回答 nil，而把 nil 讀成前者的
    /// 呼叫端，在其實是後者時說的就是假話：權限錯誤、ELOOP、名稱過長都會被回報成
    /// 「the directory X does not exist」。errno 才分得出它們。
    static func statFailure(_ path: String) -> Int32? {
        #if canImport(ucrt)
        var st = _stat64()
        if path.withCString(encodedAs: UTF16.self, { _wstat64($0, &st) }) == 0 { return nil }
        return errno
        #else
        var st = stat()
        if stat(path, &st) == 0 { return nil }
        return errno
        #endif
    }

    /// A path with its spelling normalised, for Windows.
    ///
    /// Lives here rather than beside `resolved()` in main.swift because
    /// main.swift does not import WinSDK; there the Windows branch fails with
    /// `cannot find type 'DWORD' in scope` while macOS builds it without
    /// complaint. A conditional branch is only ever checked by the platform it
    /// is for.
    ///
    /// Symlinks ARE followed, through GetFinalPathNameByHandleW. Do not drop
    /// back to GetFullPathNameW alone on the grounds that `sameFile` checks
    /// identity separately: `resolved()` also decides WHERE TO WRITE, and an
    /// `--in-place` edit through a symlink would replace the link with a
    /// regular file instead of writing to its target.
    ///
    /// GetFinalPathNameByHandleW needs an open handle, so a path that does not
    /// exist yet -- every `-o` destination -- falls back to GetFullPathNameW,
    /// which is right for it: there is no link to follow. QA.
    ///
    /// 一個「拼法已正規化」的路徑，供 Windows 使用。
    ///
    /// 放在這裡而不是放在 main.swift 的 `resolved()` 旁邊，因為 main.swift 沒有 import
    /// WinSDK；放在那裡，Windows 分支會以 `cannot find type 'DWORD' in scope` 失敗，而
    /// macOS 照樣編得過。**一個條件分支，永遠只會被它所服務的那個平台檢查到。**
    ///
    /// symlink **會**被跟隨，經由 GetFinalPathNameByHandleW。不要以「`sameFile` 另外檢查
    /// 身分」為由退回只用 GetFullPathNameW：`resolved()` 也決定「寫到哪裡」，透過 symlink
    /// 的 `--in-place` 編輯會把連結換成一般檔案，而不是寫進它的目標。
    ///
    /// GetFinalPathNameByHandleW 需要一個開著的 handle，所以還不存在的路徑——每一個 `-o`
    /// 目的地——退回 GetFullPathNameW，這對它是正確的：沒有連結需要跟隨。QA。
    static func normalisedPath(_ path: String) -> String {
        #if canImport(ucrt)
        // An existing path is resolved through a handle, which follows links.
        // BACKUP_SEMANTICS so a directory opens; no access rights so a device
        // opens without a read or a write being attempted.
        // 已存在的路徑經由 handle 解析，那會跟隨連結。BACKUP_SEMANTICS 讓目錄也開得起來；
        // 不要求任何存取權，讓裝置也開得起來，而不必真的去讀或寫。
        let h: HANDLE = path.withCString(encodedAs: UTF16.self) { wpath in
            CreateFileW(wpath, 0,
                        DWORD(FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE),
                        nil, DWORD(OPEN_EXISTING), DWORD(FILE_FLAG_BACKUP_SEMANTICS), nil)
        }
        if h != INVALID_HANDLE_VALUE {
            defer { CloseHandle(h) }
            let need = GetFinalPathNameByHandleW(h, nil, 0, DWORD(FILE_NAME_NORMALIZED))
            if need > 0 {
                var fbuf = [UInt16](repeating: 0, count: Int(need))
                let got = fbuf.withUnsafeMutableBufferPointer { out in
                    GetFinalPathNameByHandleW(h, out.baseAddress, need, DWORD(FILE_NAME_NORMALIZED))
                }
                if got > 0, got < need {
                    var out = String(decoding: fbuf[0..<Int(got)], as: UTF16.self)
                    // Strip the extended-length prefix so the result compares
                    // against paths the caller typed. `\\?\UNC\srv\share`
                    // becomes `\\srv\share`, its ordinary spelling.
                    // 去掉延伸長度前綴，讓結果能與呼叫端打出來的路徑比較。
                    // `\\?\UNC\srv\share` 會變回它一般的拼法 `\\srv\share`。
                    if out.hasPrefix("\\\\?\\UNC\\") {
                        out = "\\\\" + out.dropFirst(8)
                    } else if out.hasPrefix("\\\\?\\") {
                        out = String(out.dropFirst(4))
                    }
                    return out
                }
            }
        }
        // Not openable -- a destination that does not exist yet. Normalise the
        // spelling; there is no link to follow.
        // 開不起來——一個還不存在的目的地。把拼法正規化即可；沒有連結需要跟隨。
        let n: DWORD = path.withCString(encodedAs: UTF16.self) { GetFullPathNameW($0, 0, nil, nil) }
        guard n > 0 else { return path }
        var buf = [UInt16](repeating: 0, count: Int(n))
        let written: DWORD = path.withCString(encodedAs: UTF16.self) { wpath in
            buf.withUnsafeMutableBufferPointer { out in
                GetFullPathNameW(wpath, n, out.baseAddress, nil)
            }
        }
        guard written > 0, written < n else { return path }
        // `written` excludes the terminating NUL, so the slice is the whole
        // path. `String(decodingCString:)` would read to the NUL and do the
        // same thing, but it is deprecated and this tree builds with
        // -warnings-as-errors, so it fails the Windows build.
        // `written` 不含結尾的 NUL，因此這個切片就是整個路徑。`String(decodingCString:)` 會讀到
        // NUL 為止、做同一件事，但它已被標為 deprecated，而這棵樹以 -warnings-as-errors 建置，
        // 用了就會讓 Windows 建置失敗。
        return String(decoding: buf[0..<Int(written)], as: UTF16.self)
        #else
        return path
        #endif
    }

    /// What kind of thing a path names, for the one question csv2 asks about
    /// it: can a temp file be renamed onto this?
    ///
    /// Here rather than at the call site because `st_mode` is UInt16 on
    /// Windows and Int32 elsewhere, and S_IFMT and friends differ in type with
    /// it -- written at a call site, the check builds on macOS and Linux and
    /// not on Windows. Windows has no FIFOs in the POSIX sense; `.other`
    /// covers whatever it does have.
    /// 一個路徑指的是什麼東西——只為了 csv2 對它問的那一個問題：暫存檔 rename 得上去嗎？
    /// 放在這裡而不是呼叫端，因為 `st_mode` 在 Windows 上是 UInt16、其他平台是 Int32，
    /// 而 S_IFMT 之類的常數型別也跟著不同——寫在呼叫端，這個檢查在 macOS 與 Linux 上
    /// 編得過，在 Windows 上建不起來。Windows 沒有 POSIX 意義下的 FIFO；`.other` 涵蓋它
    /// 實際會有的東西。
    static func fileKind(path: String) -> FileKind? {
        #if canImport(ucrt)
        // Windows answers through the native API rather than the CRT's stat.
        //
        // `stat("NUL")` traps: `csv2 -o NUL` would exit 132 -- SIGILL -- with
        // an empty stderr, where macOS and Linux give the documented "not a
        // regular file, use -so" refusal. A crash with an empty stderr names
        // neither the cause nor the way out.
        //
        // GetFileAttributesW answers for files and directories; a device has no
        // attributes and reports INVALID_FILE_ATTRIBUTES, so the type is asked
        // for through a handle opened without any access rights, which succeeds
        // on a device that a read or a write would not. QA.
        //
        // Windows 這一支改用原生 API 回答，而不是 CRT 的 stat。
        //
        // `stat("NUL")` 會 **trap**：`csv2 -o NUL` 會以 132（SIGILL）結束、stderr 全空，而 macOS
        // 與 Linux 上得到的是那則有記載的「不是一般檔案，請用 -so」拒絕。stderr 全空的當機既沒說
        // 原因、也沒說出路。
        //
        // GetFileAttributesW 回答得了檔案與目錄；而一個裝置沒有屬性、會回報
        // INVALID_FILE_ATTRIBUTES，因此型別改以「不要求任何存取權」開啟的 handle 去問——那在一個
        // 「讀或寫都不會成功」的裝置上仍然開得起來。QA。
        // GetFileType on a handle, not GetFileAttributesW, because attributes
        // answer "regular file" for `NUL`: asking them first calls a device a
        // regular file, and the refusal becomes the temp-file one ("cannot
        // create temporary file beside \\.\NUL") instead of the documented
        // "not a regular file ... Use -so". The handle is opened with NO access
        // rights, which succeeds on a
        // device that a read or a write would not, and with BACKUP_SEMANTICS so
        // a directory opens too.
        // 用 handle 上的 GetFileType，而不是 GetFileAttributesW——因為屬性會把 `NUL` 回答成
        // 「一般檔案」：先問屬性就會把裝置當成一般檔案，拒絕訊息會變成暫存檔那一則
        // （「cannot create temporary file beside \\.\NUL」），而不是文件記載的
        // 「不是一般檔案……請用 -so」。這個 handle 以「不要求任何存取權」開啟——那在一個讀或寫都
        // 不會成功的裝置上仍然開得起來——並帶上 BACKUP_SEMANTICS，讓目錄也開得起來。
        let h: HANDLE = path.withCString(encodedAs: UTF16.self) { wpath in
            CreateFileW(wpath, 0,
                        DWORD(FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE),
                        nil, DWORD(OPEN_EXISTING), DWORD(FILE_FLAG_BACKUP_SEMANTICS), nil)
        }
        guard h != INVALID_HANDLE_VALUE else { return nil }
        defer { CloseHandle(h) }
        guard GetFileType(h) == DWORD(FILE_TYPE_DISK) else { return .other }
        let attrs: DWORD = path.withCString(encodedAs: UTF16.self) { GetFileAttributesW($0) }
        if attrs != INVALID_FILE_ATTRIBUTES,
           attrs & DWORD(FILE_ATTRIBUTE_DIRECTORY) != 0 { return .directory }
        return .regular
        #else
        var st = stat()
        guard stat(path, &st) == 0 else { return nil }
        // The numbers rather than the names: on Windows `S_IFMT` is ambiguous
        // -- the CRT exposes both it and `_S_IFMT` -- and Swift refuses to
        // choose. The values are the same everywhere csv2 builds (0o170000,
        // 0o100000, 0o040000, 0o010000) and have been since V7 Unix, so
        // writing them costs nothing and removes a per-platform spelling.
        // 用數字而不是名字：在 Windows 上 `S_IFMT` 是有歧義的——CRT 同時提供它與 `_S_IFMT`
        // ——而 Swift 拒絕代為選擇。這些值在 csv2 建置的每一個平台上都相同（0o170000、
        // 0o100000、0o040000、0o010000），而且從 V7 Unix 以來就是這樣，因此直接寫出來
        // 沒有任何代價，還少掉一組「每個平台各自拼寫」的名字。
        let fmt = UInt32(st.st_mode) & 0o170000
        if fmt == 0o100000 { return .regular }
        if fmt == 0o040000 { return .directory }
        if fmt == 0o010000 { return .fifo }
        return .other
        #endif
    }

    /// Can a new file be created in this directory? The question `-o` really
    /// asks, since it writes a temp file there before renaming.
    ///
    /// `_access` on Windows, `access` elsewhere; W_OK is 2 in both. Asked here
    /// so the refusal can name the path the caller typed, rather than failing
    /// later with a path the shell produced -- `-o /dev/stdout` with stdout
    /// redirected to a file resolves to /dev/fd/1, whose DIRECTORY is /dev,
    /// and the later failure would read "cannot create temporary file beside
    /// /dev/fd/1: No such file or directory": a false cause, a path never
    /// typed, and no way out.
    /// 這個目錄裡建得了新檔案嗎？那才是 `-o` 真正要問的問題——它會先在那裡寫一個暫存檔，
    /// 再 rename。
    /// Windows 用 `_access`、其他平台用 `access`，W_OK 兩邊都是 2。在這裡問，是為了讓那條
    /// 拒絕能指名「呼叫端打出來的路徑」，而不是稍後以一個 shell 產生的路徑失敗——
    /// `-o /dev/stdout` 在 stdout 被導向檔案時會解析成 /dev/fd/1，它的「目錄」是 /dev，
    /// 而稍後的失敗訊息會是「cannot create temporary file beside /dev/fd/1: No such file or
    /// directory」：錯的原因、沒打過的路徑、沒有出路。
    static func directoryAcceptsNewFiles(_ dir: String) -> Bool {
        let d = dir.isEmpty ? "." : dir
        guard fileKind(path: d) == .directory else { return false }
        #if canImport(ucrt)
        return d.withCString(encodedAs: UTF16.self) { _waccess($0, 2) } == 0
        #else
        return access(d, W_OK) == 0
        #endif
    }

    /// The system's text for an errno, so a message says what actually
    /// stopped it rather than what usually stops things.
    /// 一個 errno 對應的系統文字，讓訊息說出真正阻止了它的原因，而不是通常的那個。
    static func errorText(_ code: Int32) -> String {
        #if canImport(ucrt)
        // UCRT deprecates strerror because it returns shared storage. Use its
        // bounded form and keep a truthful fallback if even that conversion
        // fails; suppressing the warning would leave the unsafe call here.
        // UCRT 把 strerror 標為棄用，因為它回傳共用儲存區。改用有邊界的
        // 版本；若連轉換都失敗，就誠實回報 errno 數字，而不是壓掉警告。
        var buffer = [CChar](repeating: 0, count: 256)
        guard strerror_s(&buffer, buffer.count, code) == 0 else {
            return "errno \(code)"
        }
        let bytes = buffer.prefix { $0 != 0 }.map { UInt8(bitPattern: $0) }
        return String(decoding: bytes, as: UTF8.self)
        #else
        String(cString: strerror(code))
        #endif
    }

    // -----------------------------------------------------------------
    // MARK: - Removing the temp file when the run is killed / 被殺死時清掉暫存檔
    // -----------------------------------------------------------------

    /// The path a signal handler is allowed to unlink, as a C string.
    ///
    /// Preallocated on purpose. A handler may not allocate, may not take a
    /// lock, and may not call into Swift's runtime -- so the path cannot be
    /// converted from a String at the moment the signal arrives. It is
    /// converted when the temp file is created and freed when it is gone.
    /// 一個訊號處理常式可以 unlink 的路徑，以 C 字串形式。
    /// 刻意預先配置。處理常式不可配置記憶體、不可取鎖、不可呼叫 Swift runtime——因此那個
    /// 路徑不能等訊號到達時才從 String 轉換。它在暫存檔建立時轉換，在暫存檔消失時釋放。
    /// `nonisolated(unsafe)` is deliberate: the CLI mutates this on its single
    /// main thread, while a POSIX signal handler may only perform the plain
    /// pointer load below. A lock or actor hop is not async-signal-safe.
    /// `nonisolated(unsafe)` 是刻意的：CLI 只在單一主執行緒修改它，而 POSIX
    /// 訊號處理常式只能做下方那次單純的指標讀取；取鎖或切換 actor 都不具
    /// async-signal-safety。
    nonisolated(unsafe) private static var doomedTemp: UnsafeMutablePointer<CChar>?

    /// Remember a temp file for the duration of the write, so an interrupted
    /// run does not leave it beside the target.
    ///
    /// The README promises a failed in-place edit "leaves no temp file beside
    /// it". Without this, that holds only on the error paths: a signal
    /// part-way through an edit leaves a hidden temp file that `ls` does not
    /// show and nothing cleans up. SIGKILL cannot be caught and still leaves
    /// one, as the README says.
    /// 在寫入期間記住一個暫存檔，好讓一次被中斷的執行不會把它留在目標旁邊。
    /// README 承諾「失敗的就地編輯不會在旁邊留下暫存檔」。少了這個，那只在錯誤路徑上成立：
    /// 編輯到一半收到訊號，會留下一個 `ls` 看不到、也沒有人會清掉的隱藏暫存檔。SIGKILL
    /// 攔不下來，仍會留下一個，README 也這樣寫。
    static func rememberTemp(_ path: String) {
        forgetTemp()
        #if canImport(ucrt)
        // `_strdup` is UCRT's supported spelling. Its allocation and `free`
        // contract are the same as the deprecated POSIX alias used elsewhere.
        // `_strdup` 是 UCRT 支援的拼法；它的配置與 `free` 合約，與其他平台
        // 使用的那個已棄用 POSIX 別名相同。
        doomedTemp = _strdup(path)
        #else
        doomedTemp = strdup(path)
        #endif
        #if !canImport(ucrt)
        // Every catchable signal whose default action ends the process, not
        // just SIGINT/SIGTERM/SIGHUP: any of the others would leave the temp
        // file, and the README names only SIGKILL as doing so. SIGXFSZ is not
        // exotic -- an `ulimit -f` or a filesystem quota produces it.
        //
        // SIGPIPE is included and does not disturb readerHasGone(): that path
        // restores SIG_DFL before re-raising, so the handler runs at most once
        // and the process still dies of the signal.
        // 每一個「可攔截、且預設動作是結束行程」的訊號，而不只是 SIGINT／SIGTERM／SIGHUP：
        // 其他任何一個都會留下暫存檔，而 README 只說 SIGKILL 會。SIGXFSZ 一點也不罕見：
        // 一個 `ulimit -f` 或檔案系統配額就會產生它。
        // SIGPIPE 也在其中，且不會干擾 readerHasGone()：那條路徑會先還原 SIG_DFL 再重新
        // 引發，因此處理常式最多跑一次，而行程仍然死於那個訊號。
        for sig in [SIGINT, SIGTERM, SIGHUP, SIGQUIT, SIGXFSZ, SIGXCPU,
                    SIGALRM, SIGUSR1, SIGUSR2, SIGPIPE, SIGVTALRM, SIGPROF] {
            // Preserve SIG_IGN (e.g. nohup / backgrounded jobs) rather than
            // turning an ignored signal into a fatal one.
            // 保留 SIG_IGN（例如 nohup／背景執行），避免把原本被忽略的訊號變成致命訊號。
            let prev = signal(sig, SIG_IGN)
            if unsafeBitCast(prev, to: Int.self) != unsafeBitCast(SIG_IGN, to: Int.self) {
                _ = signal(sig, { received in
                    if let p = Platform.doomedTempPointer { unlink(p) }
                    signal(received, SIG_DFL)
                    raise(received)
                })
            }
        }
        #endif
    }

    /// Readable from a signal handler: a plain pointer load, no Swift runtime.
    /// 供訊號處理常式讀取：單純載入一個指標，不經過 Swift runtime。
    static var doomedTempPointer: UnsafeMutablePointer<CChar>? { doomedTemp }

    /// Remove the remembered temp file, if any, without freeing it: for a
    /// thread that is about to end the process (Phase 18 A's --regex
    /// watchdog). UCRT spells unlink `_unlink`.
    /// 刪掉記住的暫存檔（若有），但不釋放它：給即將結束行程的執行緒用（第 18 階段 A 的 --regex 看門狗）。
    /// UCRT 把 unlink 拼成 `_unlink`。
    static func removeDoomedTemp() {
        guard let p = doomedTemp else { return }
        #if canImport(ucrt)
        _ = _unlink(p)
        #else
        _ = unlink(p)
        #endif
    }

    static func forgetTemp() {
        #if !canImport(ucrt)
        // Block signals while swapping doomedTemp to nil before free(p), so a
        // signal arriving mid-cleanup cannot unlink freed memory.
        // 在將 doomedTemp 歸零並 free(p) 之前先遮蔽訊號，避免清理中途抵達的訊號
        // 對已釋放的記憶體呼叫 unlink。
        var all = sigset_t()
        var old = sigset_t()
        sigfillset(&all)
        sigprocmask(SIG_BLOCK, &all, &old)
        let p = doomedTemp
        doomedTemp = nil
        sigprocmask(SIG_SETMASK, &old, nil)
        if let p = p { free(p) }
        #else
        let p = doomedTemp
        doomedTemp = nil
        if let p = p { free(p) }
        #endif
    }

    /// Exit as a filter does when its reader has gone: no message, no output
    /// file, the status the shell expects.
    /// 以「讀取端離開時 filter 該有的方式」結束：不留訊息、不留輸出檔，狀態就是 shell 預期的
    /// 那一個。
    private static func readerHasGone() -> Never {
        #if canImport(ucrt)
        ucrt._exit(141)
        #else
        // Restored to the default and re-raised rather than calling exit(141):
        // the shell distinguishes "killed by signal 13" from "exited with 141"
        // in $?-adjacent places, and a filter should look like every other one.
        // 先還原成預設處置再重新引發，而不是直接 exit(141)：shell 在某些地方會區分「被訊號
        // 13 殺死」與「以 141 結束」，而一個 filter 應該與其他每一個長得一樣。
        signal(SIGPIPE, SIG_DFL)
        raise(SIGPIPE)
        _exit(141)
        #endif
    }

    /// Copy a file's permission bits onto another file.
    ///
    /// The temp-file-and-rename that makes a write atomic for readers also
    /// makes the result a NEW file, with the umask's mode rather than the
    /// original's. Without this a 0600 file comes back world-readable, and a
    /// 0444 one is rewritten at all, because rename needs permission on the
    /// DIRECTORY and never looks at the file.
    ///
    /// Restoring the mode does not restore the read-only intent -- csv2 still
    /// rewrites a 0444 file -- but it stops an edit from quietly widening who
    /// can read it, which is the half that loses data to someone else.
    ///
    /// 把一個檔案的權限位元套到另一個檔案上。
    ///
    /// 讓寫入對讀者而言不可分割的那個「暫存檔 + rename」，同時也讓結果成為一個「新」檔案，
    /// 帶的是 umask 的模式而不是原檔的。少了這個，一個 0600 的檔案會變成全世界可讀，而一個
    /// 0444 的根本會被改寫——因為 rename 需要的是「目錄」的權限，它從來不看那個檔案。
    ///
    /// 還原模式並不能還原「唯讀」這個意圖——csv2 仍然會改寫一個 0444 的檔案——但它能阻止
    /// 一次編輯悄悄放寬「誰讀得到它」，而那一半才是會把資料交給別人的那一半。
    static func copyMode(from source: String, to destination: String) {
        #if !canImport(ucrt)
        var st = stat()
        guard stat(source, &st) == 0 else { return }
        _ = chmod(destination, st.st_mode & 0o0777)
        #endif
    }

    // -----------------------------------------------------------------
    // MARK: - Peak memory / 峰值記憶體
    // -----------------------------------------------------------------

    /// Peak resident set size in BYTES.
    ///
    /// Three different answers. Darwin's ru_maxrss is bytes; Linux's is
    /// kilobytes -- the same struct field with two units. Windows has no
    /// getrusage at all and reports through GetProcessMemoryInfo.
    /// 峰值常駐記憶體，單位為「位元組」。
    /// 三個平台三種答案。Darwin 的 ru_maxrss 是位元組，Linux 的是 KB——同一個
    /// 結構欄位、兩種單位。
    /// Windows 根本沒有 getrusage，改由 GetProcessMemoryInfo 回報。
    static func peakRSSBytes() -> Int {
        #if canImport(ucrt)
        var counters = PROCESS_MEMORY_COUNTERS()
        counters.cb = DWORD(MemoryLayout<PROCESS_MEMORY_COUNTERS>.size)
        // K32GetProcessMemoryInfo, not GetProcessMemoryInfo. The two are the
        // same call; the difference is which DLL exports it. The psapi.h name
        // lives in psapi.dll and is NOT in the set Swift's WinSDK module
        // surfaces, so it does not resolve (`cannot find
        // 'GetProcessMemoryInfo' in scope`). The K32-prefixed form has been
        // exported from kernel32 since Windows 7 and does resolve.
        // 用 K32GetProcessMemoryInfo，不是 GetProcessMemoryInfo。兩者是同一個呼叫，
        // 差別在於由哪個 DLL 匯出。psapi.h 的那個名字住在 psapi.dll，而它**不在** Swift 的
        // WinSDK 模組所呈現的那一組裡，因此解析不到（`cannot find 'GetProcessMemoryInfo'
        // in scope`）。帶 K32 前綴的那個自 Windows 7 起由 kernel32 匯出，解析得到。
        guard K32GetProcessMemoryInfo(GetCurrentProcess(), &counters, counters.cb) else { return 0 }
        return Int(counters.PeakWorkingSetSize)
        #else
        var usage = rusage()
        // The `who` argument's TYPE differs: Darwin declares
        // getrusage(Int32, ...), glibc declares getrusage(__rusage_who_t, ...)
        // while RUSAGE_SELF imports as __rusage_who. Passing it straight
        // through compiles on macOS and fails on Linux.
        // `who` 參數的「型別」不同：Darwin 宣告 getrusage(Int32, ...)，glibc 宣告
        // getrusage(__rusage_who_t, ...)，而 RUSAGE_SELF 被匯入為 __rusage_who。
        // 直接傳過去在 macOS 上編得過、在 Linux 上會失敗。
        // musl declares it as Darwin does. / musl 的宣告與 Darwin 相同。
        #if canImport(Darwin) || canImport(Musl)
        let who: Int32 = RUSAGE_SELF
        #else
        let who: Int32 = Int32(RUSAGE_SELF.rawValue)
        #endif
        guard getrusage(who, &usage) == 0 else { return 0 }
        #if canImport(Darwin)
        return Int(usage.ru_maxrss)
        #else
        return Int(usage.ru_maxrss) * 1024
        #endif
        #endif
    }

    /// Named so a caller can report honestly rather than printing 0 as though
    /// it were a measurement. On Windows the value comes from a different API
    /// and has not been verified, so the metrics line says so.
    /// 特意命名，讓呼叫端能誠實回報，而不是把 0 當成一次量測印出去。Windows 上
    /// 這個值來自另一組 API 且尚未驗證，因此 metrics 那一行會如實說明。
    static var peakRSSIsVerified: Bool {
        #if canImport(Darwin) || canImport(Glibc) || canImport(Musl)
        return true
        #else
        return false
        #endif
    }

    // -----------------------------------------------------------------
    // MARK: - Byte search / 位元組搜尋
    // -----------------------------------------------------------------

    /// The index of the first `byte` in `base[0..<count]`, or nil. libc's
    /// memchr: vectorised on every C library csv2 links (Darwin, glibc, musl,
    /// ucrt), which a Swift loop over a buffer is not. Phase 17 B.
    /// `base[0..<count]` 中第一個 `byte` 的索引，沒有則為 nil。用 libc 的 memchr：在 csv2 連結的每個
    /// C 函式庫上（Darwin、glibc、musl、ucrt）都是向量化的，Swift 的逐位元組迴圈不是。第 17 階段 B。
    @inline(__always)
    static func firstByte(_ byte: UInt8, in base: UnsafePointer<UInt8>, count: Int) -> Int? {
        guard count > 0, let p = memchr(base, Int32(byte), count) else { return nil }
        return UnsafeRawPointer(base).distance(to: UnsafeRawPointer(p))
    }

    /// memcmp(a, b, count) == 0.
    @inline(__always)
    static func bytesEqual(_ a: UnsafePointer<UInt8>, _ b: UnsafePointer<UInt8>, count: Int) -> Bool {
        memcmp(a, b, count) == 0
    }

    static var name: String {
        #if canImport(Darwin)
        return "darwin"
        #elseif canImport(Glibc) || canImport(Musl)
        return "linux"
        #elseif canImport(ucrt)
        return "windows"
        #else
        return "unknown"
        #endif
    }
}

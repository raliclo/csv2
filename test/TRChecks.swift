// Direct checks for TR's internal contracts, using the production sources.
// 直接使用正式原始碼，驗證 TR 的內部合約。
import Foundation
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#elseif canImport(ucrt)
import ucrt
#endif

@main
struct TRChecks {
    static func main() throws {
        let key = [UInt8](repeating: 0, count: 32)
        let nonce = [UInt8](repeating: 0, count: 12)
        if CommandLine.arguments.contains("--overflow") {
            _ = ChaCha20.xor([UInt8](repeating: 0, count: 65), key: key,
                             nonce: nonce, counter: .max)
            exit(99)
        }
        precondition(ChaCha20.xor([UInt8](repeating: 0, count: 64), key: key,
                                 nonce: nonce, counter: .max).count == 64)
        precondition(DisplayWidth.of("a\u{7f}\u{80}\u{9f}b") == 2)
        let dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("csv2-tr-繁體-" + UUID().uuidString)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        let file = dir.appendingPathComponent("追加繁體.csv").path
        precondition(Platform.openAppendFD(path: file) == nil)
        precondition(!FileManager.default.fileExists(atPath: file))
        try Data([0x61, 0x0a, 0x1a]).write(to: URL(fileURLWithPath: file))
        precondition(Platform.fileIdentity(path: file)?.size == 3)
        precondition(Platform.statFailure(file) == nil)
        precondition(Platform.directoryAcceptsNewFiles(dir.path))
        precondition(Platform.openForWrite(path: file) == nil)
        guard let fd = Platform.openAppendFD(path: file) else { exit(1) }
        #if canImport(ucrt)
        // A write to a file must not alter stdout's CRT mode.
        // 寫入檔案不能改動 stdout 的 CRT 模式。
        let stdoutMode = _setmode(1, _O_TEXT)
        #endif
        precondition(Platform.writeAll(fd: fd, [0x0a, 0x1a, 0x0d, 0x0a]) == 0)
        Platform.closeFD(fd)
        #if canImport(ucrt)
        let previousMode = _setmode(1, stdoutMode)
        precondition(previousMode == _O_TEXT)
        #endif
        let written = try Array(Data(contentsOf: URL(fileURLWithPath: file)))
        precondition(written ==
                     [0x61, 0x0a, 0x1a, 0x0a, 0x1a, 0x0d, 0x0a])
        #if !canImport(ucrt)
        let target = dir.appendingPathComponent("mode").path
        try Data().write(to: URL(fileURLWithPath: target))
        precondition(chmod(file, 0o600) == 0)
        guard let stamp = FileStamp.of(path: file) else { exit(1) }
        let index = CSVIndex(stride: 256, noEmbeddedNewlines: true, isCSV2: false,
                             headEnd: 0, records: 1, stamp: stamp,
                             offsets: [0], lines: [1], lastLine: 1)
        precondition(index.save(dataPath: file))
        var indexStat = stat()
        precondition(stat(CSVIndex.path(for: file), &indexStat) == 0 &&
                     indexStat.st_mode & 0o7777 == 0o600)
        precondition(chmod(file, 0o7751) == 0)
        Platform.copyMode(from: file, to: target)
        var st = stat()
        precondition(stat(target, &st) == 0 && st.st_mode & 0o7777 == 0o751)
        let original = signal(SIGHUP, SIG_IGN)
        defer { _ = signal(SIGHUP, original) }
        Platform.rememberTemp(target)
        raise(SIGHUP)
        precondition(FileManager.default.fileExists(atPath: target))
        Platform.forgetTemp()
        precondition(Platform.doomedTempPointer == nil)
        #endif
        print("TR internal checks passed / TR 內部檢查通過")
    }
}

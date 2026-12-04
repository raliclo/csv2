#!/usr/bin/env zsh
# =====================================================================
# module_api.zsh — prove the library surface is usable FROM OUTSIDE
# module_api.zsh — 證明那個 library 表面「從外面」用得了
#
# Marking a type `public` changes nothing inside its own module, so
# `compile_csv2.zsh` succeeding says nothing at all about whether the surface
# works. The only check that means anything is the one a caller performs:
# build the subset as a module, then compile a separate file that imports it
# and uses every type on the list.
#
# 把一個型別標成 `public`，在它自己的 module 內部什麼也不改變，因此
# `compile_csv2.zsh` 成功，對「那個表面能不能用」什麼也沒說。唯一有意義的檢查，是呼叫端
# 會做的那個：把那個子集建成一個 module，再編譯一個「import 它並用到清單上每一個型別」的
# 獨立檔案。
#
# The subset is the one a GUI caller measured as sufficient: Platform, Core,
# Support, Crypto, Markdown, Width -- and NOT Ops, Run, Parallel, Index or
# main. If that list ever stops being closed, this script fails to build and
# says which symbol pulled the rest in.
# 這個子集是一個 GUI 呼叫端實測「足夠」的那一份：Platform、Core、Support、Crypto、Markdown、
# Width——而**不含** Ops、Run、Parallel、Index 或 main。哪天那份清單不再自足，這支腳本會建置
# 失敗，並說出是哪一個符號把其餘的拉了進來。
# =====================================================================
emulate -L zsh
setopt no_unset pipe_fail

ROOT=${0:A:h:h}
LINKER_ARGS=()

# A native Windows Swift toolchain must link with MSVC's link.exe and library
# paths. From MSYS, /zsh/current/link otherwise wins the PATH lookup. The
# batch file does only the native bootstrap, then hands control straight back
# to this script with the resulting environment.
# Windows 原生 Swift toolchain 必須使用 MSVC 的 link.exe 與 library 路徑；從
# MSYS 執行時，否則會由 /zsh/current/link 搶先命中。batch 檔只負責原生環境
# bootstrap，接著帶著該環境立刻把控制權交回本腳本。
case $(uname -s) in
    MSYS*|MINGW*|CYGWIN*)
        if [[ ${CSV2_MSVC_READY:-0} != 1 ]]; then
            (
                cd $ROOT
                MSYS2_ARG_CONV_EXCL='*' cmd.exe /d /c verifications\\module_api_win.bat
            )
            exit $?
        fi
        # zsh for Windows carries a POSIX `link` utility ahead of MSVC's
        # link.exe. Swift ships lld-link and supports selecting it explicitly;
        # vcvars still supplies the Windows SDK and runtime library paths.
        # Windows 版 zsh 會把 POSIX `link` 放在 MSVC link.exe 前面。Swift
        # 自帶 lld-link 並支援明確選用；vcvars 仍提供 Windows SDK 與 runtime
        # library 路徑。
        LINKER_ARGS=(-use-ld=lld)
        ;;
esac

WORK=$(mktemp -d "${TMPDIR:-/tmp}/csv2_module.XXXXXX")
trap 'rm -rf $WORK' EXIT

SUBSET=(Platform Core Support Crypto Markdown Width)
SRCS=()
for f in $SUBSET; do
    [[ -f $ROOT/src/$f.swift ]] || { print -u2 -- "missing src/$f.swift"; exit 1 }
    SRCS+=($ROOT/src/$f.swift)
done

# A DYNAMIC library, not a static one, because of a platform difference: a
# static library passes on macOS and fails on Linux.
#
# A `.a` only contributes the object files something references, and on Linux
# a Swift type's metadata is referenced from `.data.rel.ro` in a way the linker
# does not follow into the archive: the client fails with `undefined reference
# to $s8CSV2Core5FieldVMn` -- Field's metadata -- while the same command
# produces a working binary on macOS, where Mach-O resolves it. Whole-archive
# would also work and is spelled differently by each linker; a shared library
# needs no per-platform flag at all.
#
# 用**動態** library，不是靜態的，理由是一個平台差異：靜態 library 在 macOS 上通過、在 Linux 上失敗。
# 一個 `.a` 只會貢獻「有東西引用到」的目標檔，而在 Linux 上，一個 Swift 型別的 metadata 是從
# `.data.rel.ro` 被引用的，那種引用 linker 不會追進封存檔裡：客戶端會以
# `undefined reference to $s8CSV2Core5FieldVMn`（Field 的 metadata）失敗，而同一道指令在 macOS 上
# 產出可用的執行檔，因為 Mach-O 解析得了它。whole-archive 也行得通，但每一個 linker 的寫法都不同；
# 一個共享 library 則完全不需要任何平台專屬旗標。
# Three platforms, three spellings, and Windows differs in more than the
# extension: its import library is `CSV2Core.lib` and gets no `lib` prefix, so
# an output named `libCSV2Core.dll` produces `libCSV2Core.lib` and `-lCSV2Core`
# then cannot find it. `-rpath` does not exist for lld-link either; a DLL beside
# the executable is found without one.
# 三個平台、三種寫法，而 Windows 差的不只是副檔名：它的 import library 是 `CSV2Core.lib`、
# 沒有 `lib` 前綴，於是一個叫 `libCSV2Core.dll` 的輸出會產生 `libCSV2Core.lib`，而 `-lCSV2Core`
# 就找不到它。lld-link 也沒有 `-rpath`；一個放在執行檔旁邊的 DLL 不需要它就找得到。
RPATH_ARGS=()
case "$(uname -s)" in
    Darwin)               LIBNAME=libCSV2Core.dylib; RPATH_ARGS=(-Xlinker -rpath -Xlinker $WORK) ;;
    MINGW*|MSYS*|CYGWIN*) LIBNAME=CSV2Core.dll ;;
    *)                    LIBNAME=libCSV2Core.so;   RPATH_ARGS=(-Xlinker -rpath -Xlinker $WORK) ;;
esac
print -r -- "building module CSV2Core from: ${SUBSET[*]}"
swiftc -swift-version 6 -warnings-as-errors -O $LINKER_ARGS -emit-module -emit-library \
       -module-name CSV2Core -emit-module-path $WORK/CSV2Core.swiftmodule \
       -o $WORK/$LIBNAME $SRCS || exit 1
[[ -f $WORK/$LIBNAME ]] || { print -u2 -- "no library produced"; exit 1 }

# Internal contracts cannot be reached through the public module surface.
# 內部合約無法透過公開 module 表面測試，因此另以正式原始碼建置測試程式。
swiftc -swift-version 6 -warnings-as-errors -O $LINKER_ARGS \
    -o $WORK/tr-checks.exe $SRCS $ROOT/src/Index.swift \
    $ROOT/test/TRChecks.swift || exit 1
$WORK/tr-checks.exe || exit 1
# Disable core files; the second block at the maximum counter MUST trap.
# 關閉 core dump；最大計數器的第二個區塊必須觸發 trap。
ulimit -c 0
$WORK/tr-checks.exe --overflow > $WORK/tr-overflow.log 2>&1
tr_rc=$?
if (( tr_rc == 0 || tr_rc == 99 )); then
    cat $WORK/tr-overflow.log
    print -u2 -- 'FAIL TR counter overflow did not trap / TR 計數器溢位未觸發 trap'
    exit 1
fi

# The client. Every type on the public list is named here, because a surface
# that compiles but cannot be USED is the thing this is guarding against.
# 客戶端。清單上每一個型別都在這裡被指名，因為「編得過但用不了的表面」正是這支腳本要防的東西。
cat > $WORK/client.swift <<'SWIFT'
import CSV2Core
import Foundation

// Parse two records out of bytes, without a file and without the CLI layer.
// 從位元組解析出兩筆紀錄，不經檔案，也不經 CLI 那一層。
var seen: [Record] = []
let parser = RecordParser(format: .csv) { r in
    seen.append(r)
    return true
}
try parser.feed(Array("a,b\n1,x\n".utf8))
try parser.finish()
guard seen.count == 2 else { fatalError("expected 2 records, got \(seen.count)") }

// Read a field, change it, encode it back.
// 讀一個欄位、改掉它、再編碼回去。
var f = seen[1].fields[1]
guard String(bytes: f.value, encoding: .utf8) == "x" else { fatalError("bad value") }
f.set(Array("y".utf8))
let encoded = FieldEncoder.encode(f, format: .csv, preserveRaw: false)
guard String(bytes: encoded, encoding: .utf8) == "y" else { fatalError("bad encode") }
let row = FieldEncoder.encodeRecord(seen[1], format: .csv, preserveRaw: false)
guard String(bytes: row, encoding: .utf8) == "1,x\n" else { fatalError("bad record") }

// A source over bytes already in hand -- the shape a GUI has.
// 一個「位元組已經在手上」的來源——那正是一個 GUI 手上的形狀。
let src = ByteSource(bytes: Array("k\n".utf8))
guard let chunk = src.next(), chunk.count == 2 else { fatalError("bad source") }
src.close()

// Format is part of the surface because FieldEncoder takes one.
// Format 屬於這個表面，因為 FieldEncoder 要吃一個。
guard Format.csv2.headerRows == 2, Format.lines.headerRows == 0 else {
    fatalError("bad headerRows")
}

// BUILD a record from nothing, which is what a writer does. The first version
// of this client only ever took records APART -- it never constructed one and
// never asked a path what format it is -- so it passed while `Record` had no
// public init and `Format.from(path:)` was internal. Both gaps were found by a
// caller, not by this file, which is the shape a verification is supposed to
// prevent.
// 從零**建**一筆紀錄，那正是寫入端在做的事。這個客戶端的第一版從頭到尾只把紀錄「拆開」——它從未
// 建構過一筆，也從未問過一個路徑是什麼格式——於是在 `Record` 沒有 public init、
// `Format.from(path:)` 還是 internal 的情況下，它照樣通過。兩個缺口都是由一個呼叫端找到的，不是
// 由這個檔案，而那正是「一份驗證」本來就該防止的形狀。
let built = Record(fields: [Field(value: Array("a,b".utf8)), Field(value: Array("2".utf8))])
let builtBytes = FieldEncoder.encodeRecord(built, format: .csv, preserveRaw: false)
guard String(bytes: builtBytes, encoding: .utf8) == "\"a,b\",2\n" else {
    fatalError("bad built record: \(String(bytes: builtBytes, encoding: .utf8) ?? "?")")
}

// Ask a PATH what format it is, rather than copying the rule.
// 問一個**路徑**它是什麼格式，而不是把那條規則抄一份。
guard Format.from(path: "x.csv2") == .csv2,
      Format.from(path: "x.CSV") == .csv,
      Format.from(path: "notes.txt") == nil else {
    fatalError("bad Format.from")
}

print("client OK")
SWIFT

print -r -- "compiling a client that imports it"
swiftc -swift-version 6 -warnings-as-errors -O $LINKER_ARGS -I $WORK -L $WORK -lCSV2Core \
       $RPATH_ARGS \
       -o $WORK/client $WORK/client.swift || exit 1
out=$($WORK/client) || exit 1
out=${out%$'\r'}
[[ $out == "client OK" ]] || { print -u2 -- "client said: $out"; exit 1 }
print -r -- "PASS  the six-file subset builds as a module and a client can use it"
print -r -- "通過  那六個檔案的子集建得成 module，而一個客戶端用得了它"

# ---------------------------------------------------------------------
# The same subset through SPM, which is how a real consumer takes it.
#
# Everything above uses bare `swiftc`, so `-swift-version 6` is explicit there.
# A real consumer takes the module through SPM, and that path must use Swift 6
# language mode too, with nothing suppressed: the signal-handler pointer
# carries only the narrow `nonisolated(unsafe)` its async-signal-safe design
# requires.
#
# 同一個子集，改走 SPM——那才是一個真實消費端取用它的方式。
# 上面每一步用的都是裸 `swiftc`，因此明確給 `-swift-version 6`。真正的消費端會經由 SPM
# 取用 module，那條路徑也必須使用 Swift 6 語言模式，而且不壓掉任何東西：訊號處理常式的指標
# 只帶上其 async-signal-safe 設計所需、範圍狹窄的 `nonisolated(unsafe)`。
# ---------------------------------------------------------------------
if (( ! $+commands[swift] )); then
    print -r -- "SKIP  no swift driver here, so the SPM path is unchecked / 這裡沒有 swift driver，SPM 那條路徑未檢查"
    exit 0
fi

spm_build() {
    local pkg=$WORK/spm_v6
    rm -rf $pkg; mkdir -p $pkg/Sources/CSV2Core
    for f in $SUBSET; do cp $ROOT/src/$f.swift $pkg/Sources/CSV2Core/; done
    # The platform is DECLARED, not left to the toolchain. FileHandle.close()
    # throws only from macOS 10.15, and a package with no `platforms` gets
    # whatever minimum its SwiftPM defaults to: 10.13 under Swift 6.3.3, where
    # this build failed (SO), higher under 6.4, where it passed. A client of
    # CSV2Core needs the same line; plan.md, phase 9.
    # 平台是**宣告**的，不交給工具鏈決定。會丟錯的 FileHandle.close() 從 macOS 10.15 才有，而沒有
    # `platforms` 的 package 拿到的是它的 SwiftPM 預設的最低版本：Swift 6.3.3 下是 10.13，這個建置在
    # 那裡失敗（SO）；6.4 下較高，於是通過。CSV2Core 的用戶端需要同一行；見 plan.md 第 9 階段。
    cat > $pkg/Package.swift <<PKG
// swift-tools-version:6.0
import PackageDescription
let package = Package(
    name: "CSV2Core",
    platforms: [.macOS(.v10_15)],
    products: [.library(name: "CSV2Core", targets: ["CSV2Core"])],
    targets: [.target(name: "CSV2Core", swiftSettings: [.swiftLanguageMode(.v6)])]
)
PKG
    # `> log 2>&1`, not `2>&1 > log`. The second binds stderr to the terminal
    # first and only then moves stdout, so a failing v6 build would print the
    # whole frontend invocation to the screen instead of the log.
    # 是 `> log 2>&1`，不是 `2>&1 > log`。後者會先把 stderr 綁到終端機、之後才移動 stdout，於是
    # 一次失敗的 v6 建置會把整個 frontend 呼叫印到螢幕上，而不是寫進 log。
    ( cd $pkg && swift build -Xswiftc -warnings-as-errors > $WORK/spm_v6.log 2>&1 )
    return $?
}

# Can this environment build ANY package? Ask with an empty one first.
#
# "The SPM build does not work" is two different statements: this package is
# broken, or SwiftPM cannot run here at all. The guest builds from a tar
# payload with no network and a toolchain assembled for cross-compiling, and
# an empty package is the cheapest way to tell those apart. Without it, the
# guest would report a defect in a module that builds fine there through
# swiftc above.
#
# 這個環境建得起**任何**一個 package 嗎？先用一個空的問。
# 「SPM 建置不成功」是兩句不同的話：這個 package 壞了，或者 SwiftPM 在這裡根本跑不起來。guest 是
# 從一個沒有網路的 tar payload 建置的，工具鏈也是為了交叉編譯而組起來的，而一個空 package 是分辨
# 這兩件事最便宜的方式。少了它，guest 會為一個「在它上面用 swiftc 建得好好的」module 回報缺陷。
# Pure-zsh timeout helper (stock macOS has no timeout(1) and busybox timeout
# syntax varies). Runs the command with `exec` so $pid is the command itself,
# polls once a second with no orphaned sleep holding stdout/stderr open, and
# returns 124 on timeout. TT.
# 純 zsh 逾時輔助函式（原廠 macOS 沒有 timeout(1)，busybox timeout 語法也不一致）。
# 以 `exec` 執行讓 $pid 就是指令本身，每秒輪詢一次且不會留下握著管線的孤兒 sleep；
# 逾時回傳 124。TT。
run_with_timeout() {   # run_with_timeout <seconds> <dir> <log> <cmd...>
    local secs=$1 dir=$2 log=$3
    shift 3
    (
        cd "$dir" || exit 1
        exec "$@" > "$log" 2>&1
    ) &
    local pid=$!
    local elapsed=0 timed_out=0
    while kill -0 $pid 2>/dev/null; do
        if (( elapsed >= secs )); then
            timed_out=1
            kill -TERM $pid 2>/dev/null || true
            sleep 2
            kill -KILL $pid 2>/dev/null || true
            break
        fi
        sleep 1
        (( elapsed += 1 ))
    done
    local rc=0
    wait $pid 2>/dev/null || rc=$?
    (( timed_out )) && return 124
    return $rc
}

spm_probe=$WORK/spm_probe
mkdir -p $spm_probe/Sources/Probe
print -r -- 'public let probe = 1' > $spm_probe/Sources/Probe/Probe.swift
cat > $spm_probe/Package.swift <<'PKG'
// swift-tools-version:6.0
import PackageDescription
let package = Package(name: "Probe", targets: [.target(name: "Probe")])
PKG
spm_probe_timeout=${CSV2_SPM_PROBE_TIMEOUT:-60}
[[ $spm_probe_timeout == <-> && $spm_probe_timeout -ge 1 ]] || spm_probe_timeout=60
spm_probe_rc=0
run_with_timeout $spm_probe_timeout $spm_probe $WORK/spm_probe.log swift build -Xswiftc -warnings-as-errors || spm_probe_rc=$?
if (( spm_probe_rc == 124 )); then
    print -r -- "SKIP  SwiftPM empty probe timed out after ${spm_probe_timeout}s, so the SPM path is unchecked / SwiftPM 空套件探測逾時 ${spm_probe_timeout} 秒，SPM 那條路徑未檢查"
    [[ -s $WORK/spm_probe.log ]] && print -r -- "      $(tail -1 $WORK/spm_probe.log)"
    exit 0
elif (( spm_probe_rc != 0 )); then
    print -r -- "SKIP  SwiftPM cannot build even an empty package here, so the SPM path is unchecked / SwiftPM 在這裡連一個空 package 都建不起來，SPM 那條路徑未檢查"
    print -r -- "      $(tail -1 $WORK/spm_probe.log)"
    exit 0
fi

# What counts as a warning here. glibc's loader prints
#   <prog>: <lib>: no version information available (required by <prog>)
# on stderr when a library built without symbol versions meets a binary that
# asks for them -- the guest's buildroot ncurses under an Ubuntu-built Swift.
# SwiftPM relays a child's stderr as `warning: '<package>': ...`, so that line
# arrives looking like a compiler warning. It says nothing about the code
# being compiled, and counting it fails T212 wherever that pairing exists. QV.
# It is excluded by its exact wording and COUNTED OUT LOUD; every other
# warning still fails.
# 這裡什麼算警告。glibc 的載入器在「沒有符號版本的函式庫」遇上「要求符號版本的執行檔」時，會在
# stderr 印出上面那一行——guest 裡 buildroot 建的 ncurses 配上 Ubuntu 建的 Swift。SwiftPM 把子
# 行程的 stderr 轉述成 `warning: '<套件>': ...`，於是那一行看起來像編譯警告。它對被編譯的程式碼
# 什麼都沒說，把它算進去，會讓 T212 在有那種組合的地方失敗。QV。它以確切的字句排除，而且
# **說出排除了幾行**；其他任何警告照舊判失敗。
_loader_noise='no version information available'
# A second line of the same kind, from the toolchain rather than the loader.
# Swift 6.4.0 on Windows prints
#   …\WinSDK.swiftmodule\…:1:1: warning: reference to type 'wchar_t' broken by
#   a context change; 'wchar_t' was expected to be in '_Builtin_stddef', …
# whenever a file that imports WinSDK is compiled with `-index-store-path`,
# which a debug `swift build` always passes. One command shows it, with no
# package and none of this project's code:
#   swiftc -swift-version 6 -parse-as-library -emit-module -index-store-path idx P.swift
# where P.swift is `import WinSDK` and one call; drop the flag and it is silent.
# It is about the SDK's own prebuilt module, not this project's code. RA.
# Excluded by its exact wording and counted out loud, like the line above --
# NOT by passing --disable-index-store, which would stop checking the build a
# client actually gets.
# 同一類的第二行，來自工具鏈而不是載入器。Windows 上的 Swift 6.4.0，只要以 `-index-store-path`
# 編譯一個 import WinSDK 的檔案就會印出上面那則警告，而 debug 的 `swift build` 一律帶那個旗標。
# 上面那一行指令就能重現，不需要套件，也不含本專案的任何程式碼；拿掉那個旗標就沒有聲音。它說的是
# SDK 自己預先建好的 module，不是本專案的程式碼。RA。與上面那一行一樣：以確切的字句排除，
# 並說出排除了幾行——**不是**改傳
# --disable-index-store，那會讓這裡不再檢查「客戶端真的會拿到的那種建置」。
_winsdk_index_noise="broken by a context change; 'wchar_t' was expected to be in '_Builtin_stddef'"
real_warnings() {   # real_warnings <log>  -- prints the warnings that are about the code
    LC_ALL=C grep -i 'warning:' "$1" | LC_ALL=C grep -v -- "$_loader_noise" | LC_ALL=C grep -vF -- "$_winsdk_index_noise"
}
note_loader_noise() {   # note_loader_noise <log> <what>
    local n
    n=$(LC_ALL=C grep -i 'warning:' "$1" | LC_ALL=C grep -c -- "$_loader_noise")
    (( n == 0 )) || print -r -- "NOTE  $2: $n relayed loader line(s) (\"$_loader_noise\") not counted as warnings / $2：有 $n 行被轉述的載入器訊息，不算警告"
    n=$(LC_ALL=C grep -i 'warning:' "$1" | LC_ALL=C grep -cF -- "$_winsdk_index_noise")
    (( n == 0 )) || print -r -- "NOTE  $2: $n toolchain line(s) about WinSDK.swiftmodule under -index-store-path not counted as warnings, see RA / $2：有 $n 行工具鏈對 WinSDK.swiftmodule 的訊息（-index-store-path 引起），不算警告，見 RA"
}

if [[ -n $(real_warnings $WORK/spm_probe.log) ]]; then
    print -u2 -r -- "FAIL  the empty SwiftPM probe emitted a warning / 空的 SwiftPM 探測產生了警告"
    real_warnings $WORK/spm_probe.log >&2
    exit 1
fi
note_loader_noise $WORK/spm_probe.log "the empty probe"

if spm_build; then
    if [[ -n $(real_warnings $WORK/spm_v6.log) ]]; then
        print -u2 -r -- "FAIL  the SwiftPM module build emitted a warning / SwiftPM module 建置產生了警告"
        real_warnings $WORK/spm_v6.log >&2
        exit 1
    fi
    note_loader_noise $WORK/spm_v6.log "the module build"
    print -r -- "PASS  and it builds through SPM in Swift 6 language mode / 而它以 Swift 6 語言模式經 SPM 建得起來"
else
    print -u2 -r -- "FAIL  the SPM build in Swift 6 language mode does not work"
    tail -5 $WORK/spm_v6.log >&2
    exit 1
fi

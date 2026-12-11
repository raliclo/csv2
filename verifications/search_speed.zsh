#!/usr/bin/env zsh
# =====================================================================
#  search_speed.zsh — csv2 -contains and ten --regex shapes against grep,
#  rg and ugrep (and Select-String on Windows) on one plain-text log, as a
#  RECORD, not a test
#  search_speed.zsh — 在同一份純文字 log 上比較 csv2 -contains 與十種 --regex
#  形狀對 grep、rg、ugrep（Windows 上另加 Select-String），這是**紀錄**，不是測試
#
#    zsh verifications/search_speed.zsh [CSV2] [LINES]
#
#  CSV2 defaults to release/csv2 (release/csv2.exe on Windows); LINES to
#  2,000,000 (about 200 MB). Prints a Markdown table to stdout, and appends
#  it to $GITHUB_STEP_SUMMARY when that is set.
#  CSV2 預設 release/csv2（Windows 上是 release/csv2.exe）；LINES 預設 2,000,000
#  （約 200 MB）。把 Markdown 表格印到 stdout；有 $GITHUB_STEP_SUMMARY 時也附加到那裡。
#
#  Why it exists: README's "When to stop using this" quotes csv2 at ~100x
#  slower than grep on a log. That was measured on one machine (M4,
#  2026-12-09). CI runs it on eight platforms each build, so the claim has a
#  record per platform -- and a Windows one, for Select-String, which no node
#  had measured.
#  為什麼有它：README 的「什麼時候不該用它」引用了 csv2 在 log 上比 grep 慢約 100 倍。
#  那是在一台機器上量的（M4，2026-12-09）。CI 每次建置在八個平台上跑它，那句話就有了每個
#  平台的紀錄——還有 Windows 的 Select-String，那是先前沒有任何節點量過的。
#
#  Method / 方法：
#   - best of 3 wall-clock runs per row; output written to a FILE. GNU grep
#     notices stdout is /dev/null and stops at the first match, which once
#     made it look 10x faster than it was.
#     每列取 3 次中最快的一次；輸出寫進**檔案**。GNU grep 發現 stdout 是 /dev/null 時，
#     找到第一筆就停，曾經讓它看起來快了 10 倍。
#   - every row must report the same number of matching lines as grep for
#     the same search, and csv2, rg and ugrep rows the very same lines, or the row
#     says MISMATCH and the script exits 1: a fast wrong answer is not a
#     speed. (Select-String only counts; see ss_row.)
#     每一列回報的命中行數必須與同一個搜尋下的 grep 相同，csv2、rg 與 ugrep 的列還必須是同樣的那幾行，
#     否則該列標 MISMATCH、腳本以 1 結束：快但錯的答案不算速度。（Select-String 只計數，見 ss_row。）
#   - Select-String is timed INSIDE PowerShell (Stopwatch), so the ~0.5 s
#     PowerShell start-up is not charged to it; the csv2 and grep rows do
#     include their own process start, which is milliseconds.
#     Select-String 在 PowerShell **內部**計時（Stopwatch），PowerShell 約 0.5 秒的啟動
#     不算在它頭上；csv2 與 grep 的列包含它們自己的行程啟動，那是毫秒級。
#
#  The CI step runs with continue-on-error: shared runners are noisy, and a
#  slow minute must not block a release. Read the numbers as ratios.
#  CI 步驟以 continue-on-error 執行：共享 runner 雜訊大，慢了一分鐘不該擋下發布。請把數字
#  當成比例來讀。
# =====================================================================

emulate -L zsh
setopt no_unset pipe_fail
zmodload zsh/datetime

#  The same log is published as a release asset, so CI and a person's
#  machine time the SAME bytes rather than two runs of a generator:
#  同一份 log 也發佈成 release asset，讓 CI 與個人機器量的是**同一份位元組**，而不是產生器的
#  兩次執行：
#
#    zsh verifications/search_speed.zsh --make-sample sample_data.tar.zstd
#        writes the archive (sample_data/app.log, SHA256SUMS, README.txt)
#        and exits; this is how the `sample_data` release asset was made.
#        寫出封存後結束；`sample_data` release 的 asset 就是這樣做的。
#    zsh verifications/search_speed.zsh --data sample_data.tar.zstd [CSV2]
#        times against the archive's app.log after checking it against the
#        SHA256SUMS inside. Without --data the log is generated as before.
#        先以封存內的 SHA256SUMS 檢查 app.log，再拿它來量。不給 --data 時照舊現場產生。
#    zsh verifications/search_speed.zsh --data ... --record OUT.csv2 [CSV2]
#        also appends one row per tool to OUT.csv2 (created if missing),
#        with the machine beside the numbers: CPU, cores, memory, OS, and
#        the runner. CI keeps one per platform as an artifact, and
#        publish_matrix.zsh folds a release's eight into
#        verifications/ci_speed_log.csv2, so a later slowdown can be read
#        against the same runner class rather than remembered.
#        另把每個工具一列附加到 OUT.csv2（不存在就建立），數字旁邊記著機器：CPU、核心數、
#        記憶體、作業系統與 runner。CI 每個平台各留一份做 artifact，publish_matrix.zsh 再把一次
#        發布的八份併進 verifications/ci_speed_log.csv2，日後變慢時能對照同一類 runner，而不是
#        靠記憶。
#
#  CSV2_PLATFORM and CSV2_RUNNER, when set (CI sets both from the matrix),
#  name the row's platform and runner label; otherwise $OSTYPE-arch and
#  "local".
#  有設定 CSV2_PLATFORM 與 CSV2_RUNNER 時（CI 由 matrix 設定兩者），用它們當作該列的平台與
#  runner 標籤；否則是 $OSTYPE-架構 與 "local"。

HERE=${0:A:h}
MAKE_SAMPLE=''
DATA=''
RECORD=''
while (( $# )); do
    case $1 in
        --make-sample) MAKE_SAMPLE=${2:?--make-sample needs an output path}; shift 2 ;;
        --data)        DATA=${2:?--data needs a .tar.zstd path}; shift 2 ;;
        --record)      RECORD=${2:?--record needs a .csv2 path}; shift 2 ;;
        --*)           print -u2 -- "search_speed.zsh: unknown option $1"; exit 2 ;;
        *)             break ;;
    esac
done
B=${1:-}
if [[ -z $B ]]; then
    B=$HERE/../release/csv2
    [[ -f $B ]] || B=$HERE/../release/csv2.exe
fi
N=${2:-2000000}
[[ -n $MAKE_SAMPLE || -f $B ]] || { print -u2 -- "search_speed.zsh: no csv2 at $B"; exit 2 }
[[ $N == <1-> ]] || { print -u2 -- "search_speed.zsh: LINES must be a positive integer, got '$N'"; exit 2 }

W=$(mktemp -d "${TMPDIR:-/tmp}/csv2speed.XXXXXX") || exit 2
TRAPEXIT() { (( ZSH_SUBSHELL )) && return 0; rm -rf -- "$W" }

# sha256sum, else openssl: the same choice release.zsh makes, and for its
# reason -- macOS's shasum is a Perl script, which T249 keeps out of this tree.
# 先用 sha256sum，否則 openssl：與 release.zsh 相同的選擇、相同的理由——macOS 的 shasum 是 Perl
# 腳本，T249 不讓它進這棵樹。
sha256_of() {
    if command -v sha256sum >/dev/null; then sha256sum < $1
    else openssl dgst -sha256 -r < $1; fi | awk '{print $1}'
}

# A deterministic log: four levels, eight workers, status=500 on every 97th
# line, and a comma in every message so a comma-splitting reader would show.
# 確定性的 log：四種等級、八個 worker、每第 97 行 status=500，每則訊息都含逗號。
generate() {
    awk -v n="$N" 'BEGIN {
        split("INFO DEBUG WARN ERROR", lv, " ")
        for (i = 0; i < n; i++) {
            s = i % 86400
            printf "2026-12-09T%02d:%02d:%02d.%03d %s worker-%d request id=%d path=/api/v1/item/%d status=%d msg=processed, ok\n",
                int(s / 3600), int(s % 3600 / 60), s % 60, i % 1000, lv[i % 4 + 1], i % 8, i, i, (i % 97 == 0 ? 500 : 200)
        }
    }' > $1
}

if [[ -n $MAKE_SAMPLE ]]; then
    mkdir -p $W/sample_data || exit 2
    generate $W/sample_data/app.log || exit 2
    print -r -- "$(sha256_of $W/sample_data/app.log)  app.log" > $W/sample_data/SHA256SUMS
    cat > $W/sample_data/README.txt <<EOF
csv2 search-speed sample data / csv2 搜尋速度樣本資料

app.log: $N lines, $(wc -c < $W/sample_data/app.log | tr -d ' ') bytes, generated by
verifications/search_speed.zsh (awk, deterministic). Every line holds a comma;
status=500 on every 97th line. Check it with: sha256sum -c SHA256SUMS
app.log：$N 行，由 verifications/search_speed.zsh 以 awk 確定性產生。每行都含逗號；
每第 97 行 status=500。以 sha256sum -c SHA256SUMS 檢查。
EOF
    # Fixed owner, mode and mtime so the archive does not carry this machine.
    # 固定擁有者、權限與 mtime，封存裡不帶這台機器的資訊。
    touch -t 202612090000 $W/sample_data $W/sample_data/* || exit 2
    chmod 644 $W/sample_data/*; chmod 755 $W/sample_data
    tar_flags=(--uid 0 --gid 0 --uname '' --gname '')
    tar --version 2>/dev/null | grep -q 'GNU tar' && tar_flags=(--owner=0 --group=0 --numeric-owner --sort=name)
    out=${MAKE_SAMPLE:A}
    ( cd $W && tar "${tar_flags[@]}" -cf - sample_data/README.txt sample_data/SHA256SUMS sample_data/app.log ) \
        | zstd -q -19 -T0 -o $out -f || exit 2
    print -r -- "$out: $(wc -c < $out | tr -d ' ') bytes, sha256 $(sha256_of $out)"
    print -r -- "app.log sha256 $(sha256_of $W/sample_data/app.log)"
    exit 0
fi

if [[ -n $DATA ]]; then
    [[ -f $DATA ]] || { print -u2 -- "search_speed.zsh: no archive at $DATA"; exit 2 }
    zstd -q -dc -- $DATA | ( cd $W && tar -xf - ) || { print -u2 -- "search_speed.zsh: $DATA did not extract"; exit 2 }
    L=$W/sample_data/app.log
    want=$(awk '$2 == "app.log" {print $1}' $W/sample_data/SHA256SUMS 2>/dev/null)
    got=$(sha256_of $L)
    [[ -n $want && $got == $want ]] || { print -u2 -- "search_speed.zsh: app.log sha256 $got, SHA256SUMS says '$want'"; exit 2 }
    N=$(wc -l < $L | tr -d ' ')
    SOURCE="sample_data release asset (app.log sha256 ${got[1,12]})"
else
    L=$W/app.log
    generate $L || exit 2
    SOURCE="generated here"
fi
size_mb=$(( $(wc -c < $L) / 1048576 ))

# The machine, so a number can later be compared with one from the same kind
# of runner. Shared runners change hardware under one label; this says which
# CPU actually ran it.
# 機器資訊，讓日後的數字能與同一類 runner 的數字比較。共享 runner 在同一個標籤底下會換硬體；
# 這裡記下實際跑它的是哪顆 CPU。
hw_cpu='' hw_cores='' hw_mem='' hw_model='' hw_os=''
case $OSTYPE in
    darwin*)
        hw_cpu=$(sysctl -n machdep.cpu.brand_string 2>/dev/null)
        hw_cores=$(sysctl -n hw.ncpu 2>/dev/null)
        mem=$(sysctl -n hw.memsize 2>/dev/null)
        [[ $mem == <-> ]] && hw_mem=$(printf '%.1f' $(( mem / 1073741824.0 )))
        hw_model=$(sysctl -n hw.model 2>/dev/null)
        hw_os="macOS $(sw_vers -productVersion 2>/dev/null) ($(sw_vers -buildVersion 2>/dev/null)), $(uname -sr)"
        ;;
    *)
        # Linux and MSYS2 both have /proc. aarch64 Linux has no "model name"
        # line there, so lscpu's "Model name" (e.g. Neoverse-N2) comes next.
        # Linux 與 MSYS2 都有 /proc。aarch64 Linux 的 /proc/cpuinfo 沒有 "model name"，
        # 所以接著用 lscpu 的 "Model name"（例如 Neoverse-N2）。
        [[ -r /proc/cpuinfo ]] && hw_cpu=$(awk -F': *' '/^model name/ {print $2; exit}' /proc/cpuinfo)
        if [[ -z $hw_cpu ]] && command -v lscpu >/dev/null; then
            hw_cpu=$(LC_ALL=C lscpu | awk -F': *' '/^Vendor ID/ {v=$2} /^Model name/ {m=$2} END {print (v != "" && m != "" ? v " " m : v m)}')
        fi
        [[ -z $hw_cpu ]] && hw_cpu=${PROCESSOR_IDENTIFIER:-}
        hw_cores=$(getconf _NPROCESSORS_ONLN 2>/dev/null || nproc 2>/dev/null)
        if [[ -r /proc/meminfo ]]; then
            kb=$(awk '/^MemTotal:/ {print $2; exit}' /proc/meminfo)
            [[ $kb == <-> ]] && hw_mem=$(printf '%.1f' $(( kb / 1048576.0 )))
        fi
        hw_model=$(uname -m)
        if [[ -r /etc/os-release ]]; then
            hw_os=$(awk -F= '$1 == "PRETTY_NAME" {gsub(/"/, "", $2); print $2; exit}' /etc/os-release)
        fi
        hw_os="${hw_os:+$hw_os, }$(uname -sr)"
        ;;
esac
# Windows pads the name with spaces ("AMD EPYC 9V45 96-Core Processor    ").
# Windows 會在名稱後補空白（"AMD EPYC 9V45 96-Core Processor    "）。
hw_cpu=$(print -r -- "$hw_cpu" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//; s/[[:space:]][[:space:]]*/ /g')
: ${hw_cpu:=unknown} ${hw_cores:=unknown} ${hw_mem:=unknown}
platform=${CSV2_PLATFORM:-$OSTYPE-$(uname -m)}
runner=${CSV2_RUNNER:-local}
[[ -n ${ImageOS:-} ]] && runner="$runner ($ImageOS ${ImageVersion:-})"

# One entry per row, in parallel arrays, for the Markdown table and --record.
# 每一列一筆，存在平行陣列裡，供 Markdown 表格與 --record 使用。
typeset -a R_TOOL R_VER R_PAT R_SEC R_LINES R_RATIO R_CASE R_CRATIO
fail=0
best=0
best_grep=0
case_grep=0
CUR_CASE=

# add TOOL VERSION PATTERN SECONDS LINES -> appends a row under $CUR_CASE;
# RATIO is against grep -F (as ci_speed_log.csv2 has always recorded it),
# CRATIO against grep on the same case.
# add 工具 版本 樣式 秒數 行數 -> 在 $CUR_CASE 之下附加一列；RATIO 相對 grep -F（ci_speed_log.csv2
# 一直是這樣記的），CRATIO 相對同一組的 grep。
add() {
    local ratio=- cratio=-
    [[ $4 == <->.<-> ]] && (( best_grep > 0 )) && ratio=$(printf '%.2f' $(( $4 / best_grep )))
    [[ $4 == <->.<-> ]] && (( case_grep > 0 )) && cratio=$(printf '%.2f' $(( $4 / case_grep )))
    R_TOOL+=("$1"); R_VER+=("$2"); R_PAT+=("$3"); R_SEC+=("$4"); R_LINES+=("$5"); R_RATIO+=("$ratio")
    R_CASE+=("$CUR_CASE"); R_CRATIO+=("$cratio")
}

# time_it OUTFILE CMD... -> sets $best (seconds, best of 3)
time_it() {
    local out=$1; shift
    local i t0 dt
    best=-1
    for i in 1 2 3; do
        t0=$EPOCHREALTIME
        "$@" > $out 2> $W/err.txt
        local rc=$?
        dt=$(( EPOCHREALTIME - t0 ))
        # grep exits 1 on no match; anything else is a failure
        if (( rc > 1 )); then
            print -u2 -- "search_speed.zsh: '$*' exited $rc: $(head -c 300 $W/err.txt)"
            best=-1; return 1
        fi
        (( best < 0 || dt < best )) && best=$dt
    done
    return 0
}

# row LABEL VERSION PATTERN WANT CMD...
row() {
    local label=$1 ver=$2 pat=$3 want=$4; shift 4
    local out=$W/out.txt got verdict
    if ! time_it $out "$@"; then
        add "$label" "$ver" "$pat" failed -; fail=1; return
    fi
    got=$(wc -l < $out); got=${got//[[:space:]]/}
    verdict=$got
    if [[ $want != - && $got != $want ]]; then verdict="$got MISMATCH (grep: $want)"; fail=1
    elif [[ -n $REF ]] && ! same_text $label $out; then verdict="$got MISMATCH (lines differ from grep's)"; fail=1; fi
    add "$label" "$ver" "$pat" "$(printf '%.3f' $best)" "$verdict"
}

# same_text LABEL OUT -> whether OUT holds the very lines grep printed ($REF),
# not merely as many. A count alone lets a tool that prints the right number
# of wrong lines agree; raliclo/ugrep's bench compares the bytes for the same
# reason. csv2 prints "record:field<TAB>field count<TAB>line", so its third
# field on is the line; rg prints grep's text as is.
# same_text 標籤 輸出 -> 輸出裡是不是 grep 印的（$REF）那**幾行**，而不只是行數相同。只比行數，一個印
# 出正確行數、內容卻錯的工具也會被當成一致；raliclo/ugrep 的基準測試基於同樣理由比對位元組。csv2 印的是
# 「紀錄:欄位<TAB>欄數<TAB>該行」，所以第三欄起是那一行；rg 原樣印出 grep 的文字。
same_text() {
    # CR dropped on both sides: on Windows a native tool may end lines CRLF.
    # 兩邊都去掉 CR：Windows 上原生工具可能以 CRLF 結束每行。
    if [[ $1 == csv2* ]]; then cut -f3- -- $2 | tr -d '\r' | cmp -s - <(tr -d '\r' < $REF)
    else tr -d '\r' < $2 | cmp -s - <(tr -d '\r' < $REF); fi
}

lit='status=500'
grep_ver=$(grep --version 2>&1 | head -1)
csv2_ver=$($B --version 2>&1)
rg_ver=''
command -v rg >/dev/null && rg_ver=$(rg --version 2>&1 | head -1)
# ugrep: CI installs raliclo/ugrep's release (our fork, the same one the
# guest uses as /bin/grep), pinned by sha256 in release.yml. It reads grep's
# flags, so it gets grep's arguments as they are; -h because it would name
# the file only when given several, and says so explicitly.
# ugrep：CI 安裝 raliclo/ugrep 的 release（我們的 fork，guest 拿來當 /bin/grep 的同一個），
# 在 release.yml 以 sha256 釘住。它讀 grep 的旗標，所以原樣拿 grep 的引數；加 -h 是明說不印檔名。
ug_ver=''
command -v ugrep >/dev/null && ug_ver=$(ugrep --version 2>&1 | head -1)
# --version says 7.8.5 for upstream and fork alike; CI names the release tag.
# --version 對上游與 fork 都只說 7.8.5；CI 另外給出 release tag。
[[ -n $ug_ver && -n ${UGREP_TAG:-} ]] && ug_ver="$ug_ver (raliclo/ugrep $UGREP_TAG)"
# Select-String on Windows only: pwsh elsewhere is not what anyone means by it.
# Select-String 只在 Windows 上：其他平台的 pwsh 不是大家說的那個。
ps='' wl=''
if [[ $OSTYPE == (msys|cygwin)* ]]; then
    ps=$(command -v pwsh || command -v powershell.exe || true)
    wl=$(cygpath -w $L)
fi

# ss_row LABEL PATTERN FLAG WANT -- Select-String, timed INSIDE PowerShell
# (best of 3 by Stopwatch, counted with Measure-Object), so neither pwsh's
# start-up nor its per-line console output is charged to it: that output is
# about 35 us a line on a GitHub Windows runner and measures the host, not
# the search (raliclo/ugrep fork-bench, run 48717869255). -CaseSensitive
# because grep is; an inline (?i) still turns case off. Argument conversion
# is off for pwsh: the path is already native, and a pattern must arrive as
# written.
# ss_row 標籤 樣式 旗標 預期 —— Select-String 在 PowerShell **內部**計時（Stopwatch 取 3 次最佳，
# 以 Measure-Object 計數），所以 pwsh 的啟動與它逐行輸出到 console 的時間都不算在它頭上：那段輸出
# 在 GitHub Windows runner 上每行約 35 微秒，量到的是 host 而不是搜尋（raliclo/ugrep fork-bench，
# run 48717869255）。加 -CaseSensitive 是因為 grep 區分大小寫；樣式裡的 (?i) 仍會關掉它。pwsh 的
# 引數轉換關閉：路徑已是原生格式，樣式必須原樣送達。
ss_row() {
    local label=$1 pat=$2 flag=$3 want=$4 res verdict
    local -a parts
    res=$(MSYS2_ARG_CONV_EXCL='*' $ps -NoProfile -NonInteractive -Command "
        \$best = [double]::MaxValue; \$n = 0
        foreach (\$i in 1..3) {
            \$sw = [Diagnostics.Stopwatch]::StartNew()
            \$n = (Select-String -LiteralPath '$wl' -Pattern '$pat' $flag -CaseSensitive | Measure-Object).Count
            \$sw.Stop()
            if (\$sw.Elapsed.TotalSeconds -lt \$best) { \$best = \$sw.Elapsed.TotalSeconds }
        }
        [Console]::Out.Write(('{0:F3} {1} {2}' -f \$best, \$n, \$PSVersionTable.PSVersion))
    " 2> $W/err.txt) || res=''
    parts=(${=res})
    if (( ${#parts} != 3 )) || [[ $parts[1] != <->.<-> || $parts[2] != <-> ]]; then
        add "$label" PowerShell "$pat" "failed: $(head -c 200 $W/err.txt | tr '\n|' '  ')" -; fail=1
        return
    fi
    verdict=$parts[2]
    if [[ $parts[2] != $want ]]; then verdict="$parts[2] MISMATCH (grep: $want)"; fail=1; fi
    add "$label" "PowerShell $parts[3]" "$pat" "$parts[1]" "$verdict"
}

# The plain substring first. grep runs first in every case: its count is what
# every other row of that case must equal.
# 先量一般子字串。每一組都先跑 grep：它的命中數是同一組其他列必須相等的值。
CUR_CASE='literal'
time_it $W/g1.txt grep -F -- $lit $L || exit 1
want_lit=$(wc -l < $W/g1.txt); want_lit=${want_lit//[[:space:]]/}
best_grep=$best
case_grep=$best
add 'grep -F' "$grep_ver" "$lit" "$(printf '%.3f' $best)" "$want_lit"
REF=$W/g1.txt
[[ -n $rg_ver ]] && row 'rg -F' "$rg_ver" "$lit" "$want_lit" rg -F --no-filename -- $lit $L
[[ -n $ug_ver ]] && row 'ugrep -F' "$ug_ver" "$lit" "$want_lit" ugrep -h -F -- $lit $L
row 'csv2 -contains' "$csv2_ver" "$lit" "$want_lit" $B -contains $lit -i $L
[[ -n $ps ]] && ss_row 'Select-String -SimpleMatch' "$lit" -SimpleMatch "$want_lit"

# The --regex cases, laid out as raliclo/ugrep's fork/bench/bench.py lays out
# its CASES: each search is written once per syntax, and every tool must
# print the same number of lines. Four fields a case: label, the pattern as
# ICU reads it (csv2; .NET reads these the same way, so Select-String gets
# it too), then grep's flags and grep's pattern -- rg takes grep's without
# -E. `\b...\b` and `(?i)` are not POSIX ERE, so grep gets -w and -i for
# them. The shapes cover what csv2's literal prefilter (Phase 16 C) takes
# and what it declines -- a class, a quantifier, an anchor, `\b`, `(?i)` --
# so each platform records how far the declined ones are from grep.
# The first is the alternation this script has always timed; its rows keep
# their labels, so ci_speed_log.csv2 stays comparable across releases.
# --regex 的各組，排法照 raliclo/ugrep 的 fork/bench/bench.py 排它的 CASES：同一個搜尋依每種語法各寫
# 一次，每個工具印出的行數必須相同。每組四欄：標籤、ICU 讀法的樣式（csv2；.NET 對這些的讀法相同，
# 所以 Select-String 也用它）、grep 的旗標與 grep 的樣式——rg 用 grep 的那份、去掉 -E。`\b...\b` 與
# `(?i)` 不是 POSIX ERE，所以 grep 對它們用 -w 與 -i。這些形狀涵蓋 csv2 的字面預篩（第 16 階段 C）
# 接受的與放棄的——字元類別、量詞、錨點、`\b`、`(?i)`——讓每個平台都記下放棄的那些離 grep 多遠。
# 第一組是本腳本一直在量的交替；它的列保留原標籤，ci_speed_log.csv2 跨版本仍可比較。
CASES=(
    'alternation'      'status=500|ERROR worker-7 '  '-E'     'status=500|ERROR worker-7 '
    'class'            'status=5[0-9][0-9]'          '-E'     'status=5[0-9][0-9]'
    'class and plus'   'item/[0-9]+ status=500'      '-E'     'item/[0-9]+ status=500'
    'interval'         'id=[0-9]{6}9 '               '-E'     'id=[0-9]{6}9 '
    'anchor'           '^2026-12-09T00:00:0'         '-E'     '^2026-12-09T00:00:0'
    'word'             '\bid=12345\b'                '-w -F'  'id=12345'
    'ignore case'      '(?i)STATUS=500'              '-i -F'  'STATUS=500'
    'dot star'         'worker-3 .*status=500'       '-E'     'worker-3 .*status=500'
    'frequent'         'ERROR worker-[0-9] '         '-E'     'ERROR worker-[0-9] '
    'no match'         'zzqx[0-9]'                   '-E'     'zzqx[0-9]'
)
typeset -a gf
for (( k = 1; k <= ${#CASES}; k += 4 )); do
    CUR_CASE=$CASES[k]; icu=$CASES[k+1]; gf=(${=CASES[k+2]}); gp=$CASES[k+3]
    if ! time_it $W/g.txt grep $gf -- $gp $L; then
        case_grep=0; REF=''; add "grep ${gf[*]}" "$grep_ver" "$gp" failed -; fail=1; continue
    fi
    want=$(wc -l < $W/g.txt); want=${want//[[:space:]]/}
    REF=$W/g.txt
    case_grep=$best
    add "grep ${gf[*]}" "$grep_ver" "$gp" "$(printf '%.3f' $best)" "$want"
    [[ -n $rg_ver ]] && row "rg${${gf:#-E}:+ ${${gf:#-E}[*]}}" "$rg_ver" "$gp" "$want" rg ${gf:#-E} --no-filename -- $gp $L
    [[ -n $ug_ver ]] && row "ugrep ${gf[*]}" "$ug_ver" "$gp" "$want" ugrep -h $gf -- $gp $L
    row 'csv2 -contains --regex' "$csv2_ver" "$icu" "$want" $B -contains $icu --regex -i $L
    [[ -n $ps ]] && ss_row 'Select-String' "$icu" '' "$want"
done
[[ $OSTYPE == (msys|cygwin)* && -z $ps ]] && add Select-String - - 'no pwsh or powershell.exe on PATH' -

{
    print -r -- "### Search speed: csv2 vs grep ($platform)"
    print -r -- ""
    print -r -- "${N} lines, ${size_mb} MB, ${SOURCE}, best of 3 wall-clock runs."
    print -r -- ""
    print -r -- "- runner: $runner"
    print -r -- "- CPU: $hw_cpu, $hw_cores logical cores, $hw_mem GiB memory ($hw_model)"
    print -r -- "- OS: $hw_os"
    print -r -- "- csv2: $csv2_ver; grep: $grep_ver${rg_ver:+; rg: $rg_ver}${ug_ver:+; ugrep: $ug_ver}"
    print -r -- ""
    print -r -- "A record, not a test: shared runners are noisy, so read the ratio column."
    print -r -- ""
    print -r -- "| case | tool | pattern | time | matching lines | vs grep -F | vs grep, same case |"
    print -r -- "|---|---|---|---|---|---|---|"
    for (( i = 1; i <= ${#R_TOOL}; i++ )); do
        t=${R_SEC[i]}
        [[ $t == <->.<-> ]] && t=$(printf '%.2f s' $t)
        r=${R_RATIO[i]}; [[ $r != - ]] && r="${r}x"
        cr=${R_CRATIO[i]}; [[ $cr != - ]] && cr="${cr}x"
        print -r -- "| ${R_CASE[i]} | ${R_TOOL[i]} | \`${R_PAT[i]//|/\\|}\` | $t | ${R_LINES[i]} | $r | $cr |"
    done
    print -r -- ""
} | tee -a ${GITHUB_STEP_SUMMARY:-/dev/null}

# --record: written through csv2 into a copy, moved over the target only
# when every cell is in, as perf_record.zsh does. On MSYS2 the csv2 calls run
# with argument conversion off and native paths: a value such as
# "csv2 0.2.5 (v0.2.5 / 1a2b3c4d)" must reach the file as it is.
# --record：經 csv2 寫進複本，所有儲存格都寫完才移過去取代目標，與 perf_record.zsh 相同。
# 在 MSYS2 上，csv2 的呼叫關閉引數轉換並使用原生路徑："csv2 0.2.5 (v0.2.5 / 1a2b3c4d)" 這樣的
# 值必須原樣寫進檔案。
if [[ -n $RECORD ]]; then
    native() { if [[ $OSTYPE == (msys|cygwin)* ]]; then cygpath -w $1; else print -r -- $1; fi }
    c2() { MSYS2_ARG_CONV_EXCL='*' $B "$@" }
    T=$W/record.csv2
    Tn=$(native $T)
    if [[ -f $RECORD ]]; then
        cp -- $RECORD $T || exit 1
    else
        c2 -create 'platform,commit,ci_run,recorded_utc,runner,model,cpu,logical_cores,memory_gib,os,tool,tool_version,pattern,seconds,matching_lines,vs_grep_F' \
            '平台,commit,CI執行,記錄時間UTC,runner,機型,CPU,邏輯核心數,記憶體GiB,作業系統,工具,工具版本,樣式,秒數,命中行數,相對grep -F' -o $Tn || exit 1
    fi
    commit=${GITHUB_SHA:-$(git -C $HERE rev-parse HEAD 2>/dev/null)}
    run=${GITHUB_RUN_ID:-local}
    now=$(TZ=UTC strftime '%Y-%m-%dT%H:%M:%SZ' $EPOCHSECONDS)
    for (( i = 1; i <= ${#R_TOOL}; i++ )); do
        c2 -append 'x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x' -i $Tn --in-place || exit 1
        n=$(c2 -count -i $Tn) || exit 1
        c=1
        # Quoted: an empty value would otherwise vanish and shift the cells.
        # `--` before each value: a value may start with `-`.
        for v in "$platform" "${commit[1,8]}" "$run" "$now" "$runner" "$hw_model" "$hw_cpu" "$hw_cores" "$hw_mem" "$hw_os" \
                 "${R_TOOL[i]}" "${R_VER[i]}" "${R_PAT[i]}" "${R_SEC[i]}" "${R_LINES[i]}" "${R_RATIO[i]}"; do
            c2 -update $n:$c -- "$v" -i $Tn --in-place || exit 1
            (( c++ ))
        done
    done
    mv -f -- $T $RECORD || exit 1
    chmod 644 $RECORD
fi

exit $fail

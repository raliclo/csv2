#!/usr/bin/env zsh
# =====================================================================
#  search_speed.zsh — csv2 -contains against grep (and Select-String on
#  Windows) on one plain-text log, as a RECORD, not a test
#  search_speed.zsh — 在同一份純文字 log 上比較 csv2 -contains 與 grep
#  （Windows 上另加 Select-String），這是**紀錄**，不是測試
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
#     the same pattern, or the row says MISMATCH and the script exits 1: a
#     fast wrong answer is not a speed.
#     每一列回報的命中行數必須與同一模式下的 grep 相同，否則該列標 MISMATCH、腳本以 1
#     結束：快但錯的答案不算速度。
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
typeset -a R_TOOL R_VER R_PAT R_SEC R_LINES R_RATIO
fail=0
best=0
best_grep=0

# add TOOL VERSION PATTERN SECONDS LINES -> appends a row; RATIO from best_grep
add() {
    local ratio=-
    [[ $4 == <->.<-> ]] && (( best_grep > 0 )) && ratio=$(printf '%.2f' $(( $4 / best_grep )))
    R_TOOL+=("$1"); R_VER+=("$2"); R_PAT+=("$3"); R_SEC+=("$4"); R_LINES+=("$5"); R_RATIO+=("$ratio")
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
    if [[ $want != - && $got != $want ]]; then verdict="$got MISMATCH (grep: $want)"; fail=1; fi
    add "$label" "$ver" "$pat" "$(printf '%.3f' $best)" "$verdict"
}

lit='status=500'
rx='status=500|ERROR worker-7 '
grep_ver=$(grep --version 2>&1 | head -1)

# grep first: its counts are what every other row must equal.
time_it $W/g1.txt grep -F -- $lit $L || exit 1
want_lit=$(wc -l < $W/g1.txt); want_lit=${want_lit//[[:space:]]/}
best_grep=$best
add 'grep -F' "$grep_ver" "$lit" "$(printf '%.3f' $best)" "$want_lit"
time_it $W/g2.txt grep -E -- $rx $L || exit 1
want_rx=$(wc -l < $W/g2.txt); want_rx=${want_rx//[[:space:]]/}
add 'grep -E' "$grep_ver" "$rx" "$(printf '%.3f' $best)" "$want_rx"

if command -v rg >/dev/null; then
    row 'rg -F' "$(rg --version 2>&1 | head -1)" "$lit" "$want_lit" rg -F --no-filename -- $lit $L
fi

csv2_ver=$($B --version 2>&1)
row 'csv2 -contains' "$csv2_ver" "$lit" "$want_lit" $B -contains $lit -i $L
row 'csv2 -contains --regex' "$csv2_ver" "$rx" "$want_rx" $B -contains $rx --regex -i $L

# Select-String, timed inside PowerShell. Windows only: pwsh elsewhere is
# not what anyone means by Select-String.
# Select-String，在 PowerShell 內部計時。只在 Windows 上：其他平台的 pwsh 不是大家說的那個。
if [[ $OSTYPE == (msys|cygwin)* ]]; then
    ps=$(command -v pwsh || command -v powershell.exe || true)
    if [[ -n $ps ]]; then
        wl=$(cygpath -w $L)
        for kind in simple regex; do
            if [[ $kind == simple ]]; then pat=$lit; flag='-SimpleMatch'; want=$want_lit
            else pat=$rx; flag=''; want=$want_rx; fi
            # Prints "<best seconds> <match count> <PowerShell version>". -CaseSensitive: grep is.
            res=$($ps -NoProfile -NonInteractive -Command "
                \$best = [double]::MaxValue; \$n = 0
                foreach (\$i in 1..3) {
                    \$sw = [Diagnostics.Stopwatch]::StartNew()
                    \$n = (Select-String -LiteralPath '$wl' -Pattern '$pat' $flag -CaseSensitive | Measure-Object).Count
                    \$sw.Stop()
                    if (\$sw.Elapsed.TotalSeconds -lt \$best) { \$best = \$sw.Elapsed.TotalSeconds }
                }
                [Console]::Out.Write(('{0:F3} {1} {2}' -f \$best, \$n, \$PSVersionTable.PSVersion))
            " 2> $W/err.txt) || res=''
            label="Select-String${flag:+ $flag}"
            parts=(${=res})
            if (( ${#parts} != 3 )) || [[ $parts[1] != <->.<-> || $parts[2] != <-> ]]; then
                add "$label" PowerShell "$pat" "failed: $(head -c 200 $W/err.txt | tr '\n|' '  ')" -; fail=1
                continue
            fi
            verdict=$parts[2]
            if [[ $parts[2] != $want ]]; then verdict="$parts[2] MISMATCH (grep: $want)"; fail=1; fi
            add "$label" "PowerShell $parts[3]" "$pat" "$parts[1]" "$verdict"
        done
    else
        add Select-String - - 'no pwsh or powershell.exe on PATH' -
    fi
fi

{
    print -r -- "### Search speed: csv2 vs grep ($platform)"
    print -r -- ""
    print -r -- "${N} lines, ${size_mb} MB, ${SOURCE}, best of 3 wall-clock runs."
    print -r -- ""
    print -r -- "- runner: $runner"
    print -r -- "- CPU: $hw_cpu, $hw_cores logical cores, $hw_mem GiB memory ($hw_model)"
    print -r -- "- OS: $hw_os"
    print -r -- "- csv2: $csv2_ver; grep: $grep_ver"
    print -r -- ""
    print -r -- "A record, not a test: shared runners are noisy, so read the ratio column."
    print -r -- ""
    print -r -- "| tool | pattern | time | matching lines | vs grep -F |"
    print -r -- "|---|---|---|---|---|"
    for (( i = 1; i <= ${#R_TOOL}; i++ )); do
        t=${R_SEC[i]}
        [[ $t == <->.<-> ]] && t=$(printf '%.2f s' $t)
        r=${R_RATIO[i]}; [[ $r != - ]] && r="${r}x"
        print -r -- "| ${R_TOOL[i]} | \`${R_PAT[i]//|/\\|}\` | $t | ${R_LINES[i]} | $r |"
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

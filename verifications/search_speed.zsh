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

HERE=${0:A:h}
B=${1:-}
if [[ -z $B ]]; then
    B=$HERE/../release/csv2
    [[ -f $B ]] || B=$HERE/../release/csv2.exe
fi
N=${2:-2000000}
[[ -f $B ]] || { print -u2 -- "search_speed.zsh: no csv2 at $B"; exit 2 }
[[ $N == <1-> ]] || { print -u2 -- "search_speed.zsh: LINES must be a positive integer, got '$N'"; exit 2 }

W=$(mktemp -d "${TMPDIR:-/tmp}/csv2speed.XXXXXX") || exit 2
TRAPEXIT() { (( ZSH_SUBSHELL )) && return 0; rm -rf -- "$W" }
L=$W/app.log

# A deterministic log: four levels, eight workers, status=500 on every 97th
# line, and a comma in every message so a comma-splitting reader would show.
# 確定性的 log：四種等級、八個 worker、每第 97 行 status=500，每則訊息都含逗號。
awk -v n="$N" 'BEGIN {
    split("INFO DEBUG WARN ERROR", lv, " ")
    for (i = 0; i < n; i++) {
        s = i % 86400
        printf "2026-12-09T%02d:%02d:%02d.%03d %s worker-%d request id=%d path=/api/v1/item/%d status=%d msg=processed, ok\n",
            int(s / 3600), int(s % 3600 / 60), s % 60, i % 1000, lv[i % 4 + 1], i % 8, i, i, (i % 97 == 0 ? 500 : 200)
    }
}' > $L || exit 2
size_mb=$(( $(wc -c < $L) / 1048576 ))

typeset -a ROWS
fail=0
best=0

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

# row LABEL PATTERN WANT CMD...
row() {
    local label=$1 pat=$2 want=$3; shift 3
    local out=$W/out.txt got verdict
    if ! time_it $out "$@"; then
        ROWS+=("| $label | \`${pat//|/\\|}\` | failed | - | - |"); fail=1; return
    fi
    got=$(wc -l < $out); got=${got//[[:space:]]/}
    verdict=$got
    if [[ $want != - && $got != $want ]]; then verdict="$got MISMATCH (grep: $want)"; fail=1; fi
    ROWS+=("$(printf '| %s | `%s` | %.2f s | %s | %.2fx |' $label ${pat//|/\\|} $best $verdict $(( best / best_grep )))")
}

lit='status=500'
rx='status=500|ERROR worker-7 '

# grep first: its counts are what every other row must equal.
best_grep=0
time_it $W/g1.txt grep -F -- $lit $L || exit 1
want_lit=$(wc -l < $W/g1.txt); want_lit=${want_lit//[[:space:]]/}
best_grep=$best
ROWS+=("$(printf '| %s | `%s` | %.2f s | %s | 1.00x |' 'grep -F' $lit $best $want_lit)")
time_it $W/g2.txt grep -E -- $rx $L || exit 1
want_rx=$(wc -l < $W/g2.txt); want_rx=${want_rx//[[:space:]]/}
ROWS+=("$(printf '| %s | `%s` | %.2f s | %s | %.2fx |' 'grep -E' ${rx//|/\\|} $best $want_rx $(( best / best_grep )))")

if command -v rg >/dev/null; then
    row 'rg -F' $lit $want_lit rg -F --no-filename -- $lit $L
fi

row 'csv2 -contains' $lit $want_lit $B -contains $lit -i $L
row 'csv2 -contains --regex' $rx $want_rx $B -contains $rx --regex -i $L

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
            # Prints "<best seconds> <match count>". -CaseSensitive: grep is.
            res=$($ps -NoProfile -NonInteractive -Command "
                \$best = [double]::MaxValue; \$n = 0
                foreach (\$i in 1..3) {
                    \$sw = [Diagnostics.Stopwatch]::StartNew()
                    \$n = (Select-String -LiteralPath '$wl' -Pattern '$pat' $flag -CaseSensitive | Measure-Object).Count
                    \$sw.Stop()
                    if (\$sw.Elapsed.TotalSeconds -lt \$best) { \$best = \$sw.Elapsed.TotalSeconds }
                }
                [Console]::Out.Write(('{0:F2} {1}' -f \$best, \$n))
            " 2> $W/err.txt) || res=''
            label="Select-String${flag:+ $flag}"
            if [[ $res != <->.<->' '<-> ]]; then
                ROWS+=("| $label | \`${pat//|/\\|}\` | failed: $(head -c 200 $W/err.txt | tr '\n|' '  ') | - | - |"); fail=1
                continue
            fi
            t=${res% *}; got=${res#* }
            verdict=$got
            if [[ $got != $want ]]; then verdict="$got MISMATCH (grep: $want)"; fail=1; fi
            ROWS+=("$(printf '| %s | `%s` | %.2f s | %s | %.2fx |' $label ${pat//|/\\|} $t $verdict $(( t / best_grep )))")
        done
    else
        ROWS+=("| Select-String | - | no pwsh or powershell.exe on PATH | - | - |")
    fi
fi

{
    print -r -- "### Search speed: csv2 vs grep ($OSTYPE, $(uname -m))"
    print -r -- ""
    print -r -- "${N} lines, ${size_mb} MB, best of 3 wall-clock runs. $($B --version 2>&1). $(grep --version 2>&1 | head -1)."
    print -r -- "A record, not a test: shared runners are noisy, so read the ratio column."
    print -r -- ""
    print -r -- "| tool | pattern | time | matching lines | vs grep -F |"
    print -r -- "|---|---|---|---|---|"
    print -rl -- $ROWS
    print -r -- ""
} | tee -a ${GITHUB_STEP_SUMMARY:-/dev/null}

exit $fail

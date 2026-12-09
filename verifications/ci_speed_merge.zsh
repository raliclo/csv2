#!/usr/bin/env zsh
# =====================================================================
#  ci_speed_merge.zsh — fold CI search-speed records into the kept log
#  ci_speed_merge.zsh — 把 CI 的搜尋速度紀錄併進長期保存的紀錄
#
#    zsh verifications/ci_speed_merge.zsh SRC.csv2...
#
#  Appends every row of each SRC (written by `search_speed.zsh --record`)
#  to verifications/ci_speed_log.csv2, creating it from the first SRC's
#  headers if it is missing. publish_matrix.zsh runs it after a release with
#  the eight records of the tag's CI run.
#  把每個 SRC（由 `search_speed.zsh --record` 寫出）的每一列附加到
#  verifications/ci_speed_log.csv2；不存在就以第一個 SRC 的標頭建立。publish_matrix.zsh 在發布
#  之後，拿 tag 那次 CI 的八份紀錄執行它。
#
#  Why it exists: an artifact expires after 90 days, and a slowdown is
#  usually noticed later than that. The log in the tree keeps one set per
#  release, each row with the CPU and runner that produced it, so a number is
#  compared with the same kind of machine and not across machines.
#  為什麼有它：artifact 90 天後就過期，而變慢通常比那更晚才被注意到。樹裡的紀錄每次發布留一組，
#  每一列都帶著產生它的 CPU 與 runner，數字才能與同一類機器比，而不是跨機器比。
#
#  A SRC whose header differs from the log's is refused: a column added on
#  one side would shift every later cell. A SRC whose ci_run is already in
#  the log is skipped, so running it twice adds nothing.
#  標頭與紀錄不同的 SRC 會被拒絕：一邊多了一欄，之後每一格都會錯位。ci_run 已在紀錄裡的
#  SRC 會略過，執行兩次也不會重複加入。
# =====================================================================

emulate -L zsh
setopt no_unset pipe_fail

HERE=${0:A:h}
LOG=${CSV2_SPEED_LOG:-$HERE/ci_speed_log.csv2}   # override for testing / 測試時可覆寫
B=$(command -v csv2 || true)
[[ -n $B ]] || B=$HERE/../release/csv2
[[ -x $B ]] || { print -u2 -- "ci_speed_merge.zsh: no csv2 on PATH or at release/csv2"; exit 2 }
(( $# )) || { print -u2 -- "usage: zsh verifications/ci_speed_merge.zsh SRC.csv2..."; exit 2 }

W=$(mktemp -d "${TMPDIR:-/tmp}/csv2merge.XXXXXX") || exit 2
TRAPEXIT() { (( ZSH_SUBSHELL )) && return 0; rm -rf -- "$W" }
T=$W/log.csv2

# The two header lines as csv2 prints them, for comparing files whole.
# csv2 印出的兩列標頭，用來整體比較兩個檔案。
headers() { $B -r -t --headers 2 -i $1 2>/dev/null | head -2 }

if [[ -f $LOG ]]; then
    cp -p -- $LOG $T || exit 1
else
    # A header-only copy of the first source.
    # 第一個來源只含標頭的複本。
    $B -create "$(headers $1 | head -1)" "$(headers $1 | sed -n 2p)" -o $T || exit 1
    chmod 644 $T
fi
want=$(headers $T)
ncol=16
added=0
for src in "$@"; do
    [[ -f $src ]] || { print -u2 -- "ci_speed_merge.zsh: no file $src"; exit 1 }
    [[ $(headers $src) == $want ]] || { print -u2 -- "ci_speed_merge.zsh: $src has different headers from the log; nothing written"; exit 1 }
    n=$($B -count -i $src) || exit 1
    (( n > 0 )) || continue
    plat=$($B -get 1:1 -i $src) || exit 1
    run=$($B -get 1:3 -i $src) || exit 1
    # One CI run writes eight sources, one per platform, so a duplicate is
    # the same run AND the same platform. -contains prints "record:field".
    # 一次 CI 寫出八個來源、每個平台一個，所以重複指的是同一次執行**且**同一個平台。
    # -contains 印出的是「紀錄:欄位」。
    dup=0
    for hit in ${(f)"$($B -contains "$run" --search-column ci_run -i $T 2>/dev/null)"}; do
        r=${hit%%:*}
        [[ $($B -get $r:3 -i $T) == $run && $($B -get $r:1 -i $T) == $plat ]] && { dup=1; break }
    done
    if (( dup )); then
        print -r -- "skipped ${src:t}: $plat of ci_run $run is already in the log"
        continue
    fi
    for (( r = 1; r <= n; r++ )); do
        $B -append 'x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x' -i $T --in-place || exit 1
        m=$($B -count -i $T) || exit 1
        for (( c = 1; c <= ncol; c++ )); do
            v=$($B -get $r:$c -i $src) || exit 1
            $B -update $m:$c -- "$v" -i $T --in-place || exit 1
        done
        (( added++ ))
    done
done
mv -f -- $T $LOG || exit 1
print -r -- "added $added rows to ${LOG:t}"

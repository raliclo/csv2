#!/usr/bin/env zsh
# =====================================================================
#  perf_record.zsh — append one machine's timings for one perf tag to
#  verifications/perf_log.csv2
#  perf_record.zsh — 把一台機器、一個 perf tag 的計時附加到
#  verifications/perf_log.csv2
#
#    zsh verifications/perf_record.zsh TAG [CSV2]
#
#  TAG is a perf-* tag (perf-baseline, perf-A, perf-B, perf-C) that must
#  point at HEAD, and CSV2 (default release/csv2) must carry HEAD's commit in
#  its build id -- a row naming a tag must describe that tag's code.
#  TAG 是 perf-* tag（perf-baseline、perf-A、perf-B、perf-C），必須指向 HEAD；
#  CSV2（預設 release/csv2）的 build id 必須帶著 HEAD 的 commit——寫著某個 tag 的一列，
#  必須描述那個 tag 的程式。
#
#  Why: the parser work (plan.md Phase 16) claims speed-ups. A claim needs a
#  before and an after on the same bytes and the same machine; the bytes are
#  the `sample_data` release asset, pinned below, and the before is the
#  perf-baseline rows. Compare rows with the same `cpu`, never across machines.
#  為什麼：解析器的改動（plan.md 第 16 階段）宣稱會變快。宣稱需要同一份位元組、同一台機器上的
#  前後對照；位元組是 `sample_data` release asset（在下方釘住），「之前」是 perf-baseline 那幾列。
#  只比較 `cpu` 相同的列，不要跨機器比。
#
#  Every row's match count must equal the pinned one, or nothing is written:
#  a faster wrong answer is not an improvement.
#  每一列的命中數必須等於釘住的值，否則一列都不寫：更快但錯的答案不是改進。
# =====================================================================

emulate -L zsh
setopt no_unset pipe_fail
zmodload zsh/datetime

HERE=${0:A:h}
ROOT=${HERE:h}
LOG=$HERE/perf_log.csv2
SAMPLE_URL=https://github.com/raliclo/csv2/releases/download/sample_data/sample_data.tar.zstd
SAMPLE_SHA256=8ec4877ebef142d1df22d24a3f908aa08c54b6f4a4a79fbd4a25be3c1c1143af
SAMPLE=${SAMPLE_DATA:-$ROOT/test/sample_data.tar.zstd}

TAG=${1:-}
B=${2:-$ROOT/release/csv2}
[[ -f $B ]] || B=$ROOT/release/csv2.exe
[[ $TAG == perf-* ]] || { print -u2 -- "usage: perf_record.zsh perf-TAG [CSV2]"; exit 2 }
[[ -f $B ]] || { print -u2 -- "perf_record.zsh: no csv2 at $B"; exit 2 }

sha256_of() {
    if command -v sha256sum >/dev/null; then sha256sum < $1
    else openssl dgst -sha256 -r < $1; fi | awk '{print $1}'
}

head_full=$(git -C $ROOT rev-parse HEAD) || exit 2
tag_full=$(git -C $ROOT rev-parse -q --verify "refs/tags/$TAG^{commit}") \
    || { print -u2 -- "perf_record.zsh: no tag $TAG"; exit 2 }
[[ $tag_full == $head_full ]] \
    || { print -u2 -- "perf_record.zsh: $TAG is ${tag_full[1,8]}, HEAD is ${head_full[1,8]}"; exit 2 }
ver=$($B --version 2>&1) || exit 2
[[ $ver == *${head_full[1,8]}* ]] \
    || { print -u2 -- "perf_record.zsh: $B is '$ver', not built from HEAD ${head_full[1,8]}; rebuild first"; exit 2 }

if [[ ! -f $SAMPLE ]]; then
    curl -fsSL --retry 3 -o $SAMPLE $SAMPLE_URL || { print -u2 -- "perf_record.zsh: download failed"; exit 2 }
fi
got=$(sha256_of $SAMPLE)
[[ $got == $SAMPLE_SHA256 ]] \
    || { print -u2 -- "perf_record.zsh: $SAMPLE sha256 $got, pinned $SAMPLE_SHA256"; exit 2 }

W=$(mktemp -d "${TMPDIR:-/tmp}/csv2perf.XXXXXX") || exit 2
TRAPEXIT() { (( ZSH_SUBSHELL )) && return 0; rm -rf -- "$W" }
zstd -q -dc -- $SAMPLE | ( cd $W && tar -xf - ) || exit 2
L=$W/sample_data/app.log

case $OSTYPE in
    darwin*) cpu=$(sysctl -n machdep.cpu.brand_string); model=$(sysctl -n hw.model) ;;
    linux*)  cpu=$(awk -F': ' '/^model name|^Model/ {print $2; exit}' /proc/cpuinfo); model=$(uname -m) ;;
    *)       cpu=${PROCESSOR_IDENTIFIER:-unknown}; model=$(uname -m) ;;
esac
[[ -n $cpu ]] || cpu=unknown
os="$(uname -s) $(uname -r) $(uname -m)"

# operation | args | pinned matching lines (for -count: the count it prints)
typeset -a OPS
OPS=(
    "-count"                                    "-count --no-index"                                              2000000
    "-r"                                        "-r --no-index"                                                  2000000
    "-contains status=500"                      "-contains status=500 --no-index"                                20619
    "-contains (no hit)"                        "-contains zzzznotthere --no-index"                              0
    "--regex status=500"                        "-contains status=500 --regex --no-index"                        20619
    "--regex status=500|ERROR worker-7 "        "-contains status=500|ERROR_worker-7_ --regex --no-index"       268042
    "--regex (no hit)"                          "-contains zzzznotthere --regex --no-index"                      0
)

typeset -a ROWS
for (( i = 1; i <= ${#OPS}; i += 3 )); do
    label=${OPS[i]}; want=${OPS[i+2]}
    args=(${=OPS[i+1]})
    args=(${args//_/ })           # `_` stands for a space inside one argument
    best=-1
    for r in 1 2 3; do
        t0=$EPOCHREALTIME
        $B $args -i $L > $W/out.txt 2> $W/err.txt
        rc=$?
        dt=$(( EPOCHREALTIME - t0 ))
        (( rc == 0 )) || { print -u2 -- "perf_record.zsh: '$label' exited $rc: $(head -c 300 $W/err.txt)"; exit 1 }
        (( best < 0 || dt < best )) && best=$dt
    done
    # -count prints the number; every other row is counted by its output lines.
    if [[ $label == -count ]]; then lines=$(tr -d ' \n' < $W/out.txt)
    else lines=$(wc -l < $W/out.txt | tr -d ' '); fi
    [[ $lines == $want ]] || { print -u2 -- "perf_record.zsh: '$label' gave $lines lines, pinned $want; nothing written"; exit 1 }
    ROWS+=("$label" "$(printf '%.3f' $best)" "$lines")
    printf '%-40s %8.3f s  %s\n' $label $best $lines
done

# Written to a copy and moved over the log only when every cell is in: a
# failure half-way through a row (it happened: a value starting with `-`
# was refused as a flag) must not leave a half-written row behind.
# 先寫進複本，所有儲存格都寫完才移過去取代紀錄：寫到一半失敗（真的發生過：以 `-` 開頭的值被當成旗標拒絕）
# 不得留下寫了一半的列。
T=$W/perf_log.csv2
if [[ -f $LOG ]]; then
    cp -p -- $LOG $T || exit 1
else
    $B -create 'tag,commit,recorded_utc,model,cpu,os,csv2_version,operation,seconds,matching_lines' \
        '標籤,commit,記錄時間UTC,機型,CPU,作業系統,csv2版本,操作,秒數,命中行數' -o $T || exit 1
    chmod 644 $T
fi
now=$(TZ=UTC strftime '%Y-%m-%dT%H:%M:%SZ' $EPOCHSECONDS)
for (( i = 1; i <= ${#ROWS}; i += 3 )); do
    $B -append 'x,x,x,x,x,x,x,x,x,x' -i $T --in-place || exit 1
    n=$($B -count -i $T) || exit 1
    c=1
    # Quoted: an unquoted empty value would vanish and shift every later cell.
    # `--` before the value: an operation such as `-count` is data here.
    for v in "$TAG" "${head_full[1,8]}" "$now" "$model" "$cpu" "$os" "$ver" "${ROWS[i]}" "${ROWS[i+1]}" "${ROWS[i+2]}"; do
        $B -update $n:$c -- "$v" -i $T --in-place || exit 1
        (( c++ ))
    done
done
mv -f -- $T $LOG || exit 1
print -r -- "appended $(( ${#ROWS} / 3 )) rows to ${LOG#$ROOT/} for $TAG on $cpu"

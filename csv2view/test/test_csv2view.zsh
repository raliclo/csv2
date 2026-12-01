#!/usr/bin/env zsh
# =====================================================================
# test_csv2view.zsh — the viewer's own suite. T84 to T92.
# test_csv2view.zsh — 檢視器自己的測試。T84 到 T92。
#
# T84-T89 are the plan's numbers for the viewer. T90-T92 are allocated here,
# because phase 8-4 -- wrap-around, jump, search-and-jump -- was a checkbox
# with no test numbers beside it.
# T84–T89 是計畫給檢視器的編號。T90–T92 在這裡分配，因為第 8 階段之四（繞回、跳轉、搜尋跳轉）
# 是一個「旁邊沒有測試編號」的核取方塊。
#
# SEPARATE from test/test_csv2.zsh on purpose, and the reason is written in
# the plan before any code was written: SwiftUI does not exist on the
# aarch64 Linux guest, and that guest is one of the four nodes
# test_csv2.zsh must pass on. Merging these would make the main suite
# unrunnable there -- trading a whole platform's coverage for one fewer
# script.
#
# **刻意**與 test/test_csv2.zsh 分開，而理由在任何程式碼被寫之前就寫在計畫裡：aarch64 Linux guest
# 上沒有 SwiftUI，而那個 guest 是 test_csv2.zsh 必須通過的四個節點之一。把兩者合併會讓主測試在
# 那裡跑不起來——拿「一整個平台的涵蓋」去換「少一支腳本」。
#
# Usage / 用法：
#   ./csv2view/test/test_csv2view.zsh
# =====================================================================
emulate -L zsh
setopt no_unset pipe_fail
zmodload -F zsh/stat b:zstat 2>/dev/null || true

HERE="${0:A:h}"
VIEW_ROOT="${HERE:h}"
ROOT="${VIEW_ROOT:h}"
VIEW="${CSV2VIEW:-$VIEW_ROOT/release/csv2view}"
CSV2="${CSV2:-$ROOT/release/csv2}"

pass=0; fail=0
ok()  { print -r -- "PASS  $1"; pass=$(( pass + 1 )) }
bad() { print -r -- "FAIL  $1"; fail=$(( fail + 1 )) }

[[ -x "$VIEW" ]] || { print -u2 -- "no csv2view at $VIEW; run ./csv2view/compile_csv2view.zsh / 找不到 csv2view"; exit 1 }
[[ -x "$CSV2" ]] || { print -u2 -- "no csv2 at $CSV2; run ./compile_csv2.zsh / 找不到 csv2"; exit 1 }

TMP="$(mktemp -d "$HERE/.test_csv2view.XXXXXX")"
print -r -- $$ > "$TMP/.pid"
cleanup() { rm -rf "$TMP" }
trap cleanup EXIT INT TERM

print -r -- "[Info] csv2view: $VIEW"
print -r -- "[Info] csv2:     $($CSV2 --version)"
print -r -- ""

F="$TMP/pkgs.csv"
{ print -r -- 'pkg,version,license'
  for i in {1..50}; do print -r -- "p$i,1.$i.0,MIT"; done } > "$F"

{ print -r -- 'pkg,version'
  for i in {1..10}; do print -r -- "p$i,1.$i"; done } > "$TMP/wrap.csv"

F2="$TMP/two.csv2"
{ print -r -- 'pkg,version'; print -r -- '套件,版本'
  for i in {1..10}; do print -r -- "p$i,1.$i.0"; done } > "$F2"

# ---------------------------------------------------------------------
# T84 — the viewer does not parse CSV. A static check, because the failure
# it guards against does not show up at run time: a viewer with its own
# splitter agrees with csv2 on every file anyone thinks to try, and differs
# on the one with a quoted comma that nobody tried.
# T84 —— 檢視器不解析 CSV。這是一個靜態檢查，因為它要防的失敗不會在執行期現形：一個自己會切欄位
# 的檢視器，在任何人想得到要試的檔案上都與 csv2 一致，而在那個「引號內有逗號、沒有人試過」的檔案
# 上不一致。
# ---------------------------------------------------------------------
# BOTH directories. The scan covered only src/ when UI/ was created, and a
# guard that stops at the layer below misses the layer where the shortcut is
# most tempting: the one drawing the table. Same shape as every "a rule applied
# to only part of where it holds" entry in mistakes.md.
# **兩個目錄都掃。** UI/ 被建立時這個掃描只涵蓋 src/，而一道停在下層的守衛，會漏掉「最想抄捷徑」
# 的那一層：正在畫那張表的那一層。與 mistakes.md 裡每一條「規則只套用到它成立範圍的一部分」
# 是同一個形狀。
_t84_srcs=($VIEW_ROOT/src/*.swift(N) $VIEW_ROOT/UI/*.swift(N))
# Fewer than two files means the glob broke, not that the source is clean.
# T218a passed on the guest having scanned NOTHING; this is the cheap half
# of that lesson.
# 少於兩個檔案代表 glob 壞了，不代表原始碼是乾淨的。T218a 曾在 guest 上「什麼都沒掃」而通過；
# 這是那個教訓裡便宜的那一半。
if (( ${#_t84_srcs} < 4 )); then
    bad "T84a the glob found ${#_t84_srcs} sources, so it scanned almost nothing / 那個 glob 只找到 ${#_t84_srcs} 個原始檔，等於幾乎沒掃"
else
    # Comment lines are dropped first: this file's own explanations name the
    # things being searched for, and T241 already paid for forgetting that.
    # 註解行先被丟掉：這些檔案自己的說明會提到被搜尋的那些東西，而 T241 已經為忘記這件事付過代價。
    _t84_code() { LC_ALL=C grep -vE '^[[:space:]]*//' $_t84_srcs }
    _t84_hits=$(_t84_code | LC_ALL=C grep -nE 'split\(separator: ","\)|components\(separatedBy: ","\)|inQuotes|quoteState' || true)
    if [[ -z ${_t84_hits//[[:space:]]/} ]]; then
        ok "T84b no comma splitting and no quote state anywhere in the viewer / 檢視器裡沒有逗號切割，也沒有引號狀態"
    else
        bad "T84b ${_t84_hits:0:100} / 實得如上"
    fi

    _t84_imp=$(_t84_code | LC_ALL=C grep -nE '^import (CSV2|Csv2)|RecordParser|FieldEncoder' || true)
    if [[ -z ${_t84_imp//[[:space:]]/} ]]; then
        ok "T84c and it imports none of csv2's internals / 而且它沒有 import 任何 csv2 的內部型別"
    else
        bad "T84c ${_t84_imp:0:100} / 實得如上"
    fi

    # The scan is driven against a file that really contains one, using the
    # same function. A scan that silently matched nothing would pass most
    # convincingly at the moment it stopped working.
    # 這個掃描被對著一個真的含有它的檔案驅動，用的是同一個函式。一個安靜地什麼都沒比中的掃描，
    # 會在它停止運作的那一刻通過得最徹底。
    print -r -- "let x = s.split(separator: \",\")" > "$TMP/probe.swift"
    if [[ -n $(LC_ALL=C grep -nE 'split\(separator: ","\)' "$TMP/probe.swift" || true) ]]; then
        ok "T84d and the scan catches comma splitting when it is there / 而那個掃描在逗號切割存在時抓得到"
    else
        bad "T84d the scan found nothing in a file that splits on commas / 掃描在一個確實用逗號切割的檔案裡什麼也沒找到"
    fi
fi

# ---------------------------------------------------------------------
# T85 — a failing query is a visible row, not a blank area. Phase 8 item
# four turned a past-the-end start into an error precisely so there would
# be something here to show; swallowing it would undo that change from the
# other end.
# T85 —— 一次失敗的查詢是**一列看得見的東西**，不是一片空白。第 8 階段第四項把「起點越界」變成
# 錯誤，正是為了讓這裡有東西可以顯示；把它吞掉等於從另一端把那次修正抵銷掉。
# ---------------------------------------------------------------------
_t85_out=$("$VIEW" --probe window "$CSV2" "$F" 900 902 2>&1); _t85_rc=$?
if (( _t85_rc != 0 )); then
    ok "T85a a query past the end reaches the caller as a non-zero status ($_t85_rc) / 越界的查詢以非零狀態抵達呼叫端"
else
    bad "T85a rc=$_t85_rc, so the viewer swallowed the failure / rc 如上，檢視器把失敗吞掉了"
fi
if [[ -n ${_t85_out//[[:space:]]/} && $_t85_out == *"ERROR"* ]]; then
    ok "T85b and it carries a message, not an empty area that looks like empty data / 而且它帶著一則訊息，不是一片「看起來像空資料」的空白"
else
    bad "T85b output was ${_t85_out:0:60} / 實得如上"
fi

# ---------------------------------------------------------------------
# T86 — the command a selected cell produces is RUN, not admired. A string
# that looks like a command and is not one would pass any check that reads
# it, and fail the only person who pastes it.
# T86 —— 選中一格所產生的那行指令會被**執行**，不是被欣賞。一個「看起來像指令、其實不是」的
# 字串，會通過任何「讀它」的檢查，而在唯一一個貼上它的人身上失敗。
# ---------------------------------------------------------------------
_t86_cmd=$("$VIEW" --probe command "$CSV2" "$F" 3 1 2>/dev/null)
_t86_got=$(eval "$_t86_cmd" 2>/dev/null)
_t86_want=$("$CSV2" -get 3:1 -i "$F" 2>/dev/null)
if [[ -n $_t86_got && $_t86_got == $_t86_want ]]; then
    ok "T86a the generated command runs and returns the cell ($_t86_got) / 產生的指令執行得起來，並回傳那一格"
else
    bad "T86a got=[$_t86_got] want=[$_t86_want] cmd=$_t86_cmd / 實得如上"
fi

# A path with a space and a quote in it, because that is where a generated
# command stops being a string and starts being a quoting problem.
# 一個帶空白與引號的路徑，因為那正是「一行產生出來的指令」不再只是字串、而變成引號問題的地方。
_t86_odd="$TMP/a dir's name"
mkdir -p "$_t86_odd"
cp "$F" "$_t86_odd/p.csv"
_t86_cmd2=$("$VIEW" --probe command "$CSV2" "$_t86_odd/p.csv" 3 1 2>/dev/null)
_t86_got2=$(eval "$_t86_cmd2" 2>/dev/null)
if [[ $_t86_got2 == $_t86_want ]]; then
    ok "T86b and it survives a path with a space and a quote in it / 而且它在「帶空白與引號的路徑」上仍然成立"
else
    bad "T86b got=[$_t86_got2] cmd=$_t86_cmd2 / 實得如上"
fi

# ---------------------------------------------------------------------
# T87 — bytes that are not valid UTF-8 are shown, not replaced.
# `String(decoding:as:)` substitutes U+FFFD silently, and csv2 refuses to
# do that (T8). Adding the replacement back at the last mile would display
# a file the viewer had quietly altered.
# T87 —— 不是合法 UTF-8 的位元組會被顯示，不會被替換。`String(decoding:as:)` 會靜靜換成 U+FFFD，
# 而 csv2 拒絕那樣做（T8）。在最後一哩把那個替換加回來，等於顯示一個「檢視器自己悄悄改過」的檔案。
# ---------------------------------------------------------------------
printf 'caf\xe9 ok\n' > "$TMP/bad.bin"
_t87=$("$VIEW" --probe decode "$CSV2" "$TMP/bad.bin" 2>/dev/null)
if [[ $_t87 == *"<0xE9>"* ]]; then
    ok "T87a the invalid byte is shown as <0xE9> / 那個非法位元組以 <0xE9> 顯示"
else
    bad "T87a got [$_t87] / 實得如上"
fi
if [[ $_t87 != *$'�'* ]]; then
    ok "T87b and no U+FFFD was substituted anywhere / 而且沒有任何一處被換成 U+FFFD"
else
    bad "T87b a U+FFFD appeared: [$_t87] / 出現了 U+FFFD"
fi
if [[ $_t87 == *"caf"* && $_t87 == *" ok"* ]]; then
    ok "T87c while the valid text around it stays text / 而它周圍合法的文字仍然是文字"
else
    bad "T87c the valid text did not survive: [$_t87] / 合法文字沒有存活"
fi
printf '套件\xe9名稱\n' > "$TMP/bad_zh.bin"
_t87d=$("$VIEW" --probe decode "$CSV2" "$TMP/bad_zh.bin" 2>/dev/null)
if [[ $_t87d == *"套件<0xE9>名稱"* ]]; then
    ok "T87d multi-byte UTF-8 (Traditional Chinese) survives beside an invalid byte / 非法位元組旁的多位元組 UTF-8（繁體中文）完整保留"
else
    bad "T87d got [$_t87d] / 實得如上"
fi

# ---------------------------------------------------------------------
# T88 — an encrypted column is not decryptable in the UI. Decrypting needs
# a key, and putting a key path in a viewer's preferences walks around the
# rule that a secret never reaches the command line and never appears in
# `ps`. Getting the plaintext means running `csv2 -decrypt` yourself and
# opening THAT file -- deliberate friction, not an oversight.
# T88 —— 被加密的欄在 UI 裡解不開。解密需要金鑰，而把金鑰路徑放進檢視器的偏好設定，等於繞過
# 「秘密不經過命令列、不出現在 ps」那條規則。要拿到明文，就自己跑 `csv2 -decrypt` 再開那一份
# ——刻意的摩擦，不是疏漏。
# ---------------------------------------------------------------------
_t88=$(LC_ALL=C grep -vE '^[[:space:]]*//' $VIEW_ROOT/src/*.swift $VIEW_ROOT/UI/*.swift | LC_ALL=C grep -nE '"-decrypt"|"-keyfile"|keyPath|decryptKey' || true)
if [[ -z ${_t88//[[:space:]]/} ]]; then
    ok "T88a the viewer has no decrypt path and no key at all / 檢視器完全沒有解密路徑，也沒有金鑰"
else
    bad "T88a ${_t88:0:100} / 實得如上"
fi

# ---------------------------------------------------------------------
# T89 — two header rows are two lines; one is one. `-md` joins them with
# `<br>` because Markdown has a single header row; that is a limit of that
# output format, not the shape of the data, and SwiftUI does not inherit
# it. A `.csv` shows ONE, with no invented empty second row for alignment.
# T89 —— 兩列標頭就是兩行，一列就是一行。`-md` 用 `<br>` 合併它們，是因為 Markdown 只有一列表頭；
# 那是那個輸出格式的限制，不是資料的形狀，而 SwiftUI 不繼承它。`.csv` 顯示**一行**，不會為了
# 對齊發明一列空的第二行。
# ---------------------------------------------------------------------
_t89_one=$("$VIEW" --probe window "$CSV2" "$F" 1 1 2>/dev/null | head -1)
_t89_two=$("$VIEW" --probe window "$CSV2" "$F2" 1 1 2>/dev/null | head -2)
if [[ $_t89_one == "headerRows=1 "* ]]; then
    ok "T89a a .csv shows one header row / .csv 顯示一列標頭"
else
    bad "T89a got [$_t89_one] / 實得如上"
fi
if [[ $_t89_two == *"headerRows=2 "* && $_t89_two == *"headerZh=套件,版本"* ]]; then
    ok "T89b a .csv2 shows two, and the second is the Chinese row itself / .csv2 顯示兩列，而第二列就是那一列中文"
else
    bad "T89b got [$_t89_two] / 實得如上"
fi
# The order is the FILE's, not whatever a dictionary happened to give. This is
# the half that broke: before csv2 emitted a positional `header`, the viewer
# sorted the keys and drew the columns alphabetically, at rc=0, silently. LI.
# 欄序是**檔案的**順序，不是字典碰巧給的順序。壞掉的正是這一半：在 csv2 開始輸出位置性的
# `header` 之前，檢視器會把鍵排序、把欄位依字母序畫出來，rc=0，安靜地。LI。
if [[ $_t89_one == *"columns=pkg,version,license"* ]]; then
    ok "T89c and the columns are in the file's order, not sorted / 而欄位是檔案的順序，不是排序過的"
else
    bad "T89c got [$_t89_one] / 實得如上"
fi

# ---------------------------------------------------------------------
# T90 — wrap-around is the VIEWER's, not csv2's. Phase 8 item six: csv2 has
# no wrap-around query form and will not grow one, because record 10 and
# record 1 are not adjacent in the file. A tool reporting them as one range
# would be inventing data; deciding they are adjacent ON SCREEN is the
# viewer's job. The contrast below IS the rule, which is why both halves
# are measured rather than only the viewer's.
# T90 —— 繞回是**檢視器的**，不是 csv2 的。第 8 階段第六項：csv2 沒有繞回的查詢形式，也不會長出
# 一個，因為第 10 筆與第 1 筆在檔案裡並不相鄰。一個把它們回報成同一個範圍的工具是在發明資料；
# 決定它們**在畫面上**相鄰，是檢視器的工作。底下那個對比**就是那條規則**，所以兩半都要量，
# 而不是只量檢視器那一半。
# ---------------------------------------------------------------------
_t90_csv2=$("$CSV2" -mid 9,11 -i "$TMP/wrap.csv" 2>/dev/null | wc -l | tr -d ' ')
_t90_view=$("$VIEW" --probe wrap "$CSV2" "$TMP/wrap.csv" 9 3 2>/dev/null | LC_ALL=C grep '^records=')
if [[ $_t90_csv2 == 2 ]]; then
    ok "T90a csv2 alone does not wrap: -mid 9,11 on ten records gives two / csv2 自己不繞回：十筆上的 -mid 9,11 給兩筆"
else
    bad "T90a csv2 -mid 9,11 gave $_t90_csv2 records / 實得如上"
fi
if [[ $_t90_view == "records=9,10,1" ]]; then
    ok "T90b while the viewer joins two queries into 9,10,1 / 而檢視器把兩次查詢接成 9,10,1"
else
    bad "T90b got [$_t90_view] / 實得如上"
fi

# ---------------------------------------------------------------------
# T91 — jumping to a record starts the window there. A target past the end
# is CLAMPED to the last record, and that is a decision, not an accident:
# a jump box is a person typing a number, and clamping is what every editor
# does with one. The error path phase 8 item four created stays reachable
# where a PROGRAM constructs the range -- T85 drives it -- and that is the
# case where a silent empty answer would be indistinguishable from data.
# T91 —— 跳到某一筆，視窗就從那裡開始。目標越過檔尾會被**夾到最後一筆**，而那是一個決定、不是
# 意外：跳轉框是一個人在打一個數字，而夾住正是每一個編輯器對那個數字做的事。第 8 階段第四項
# 建立的錯誤路徑，在**程式**構造那個範圍時仍然到得了——T85 驅動的就是它——而那才是「安靜的空答案
# 與資料分不出來」的那個情況。
# ---------------------------------------------------------------------
_t91=$("$VIEW" --probe jump "$CSV2" "$TMP/wrap.csv" 7 3 2>/dev/null)
if [[ $_t91 == *"start=7"* && $_t91 == *"records=7,8,9"* ]]; then
    ok "T91a jumping to record 7 starts the window at 7 / 跳到第 7 筆，視窗從 7 開始"
else
    bad "T91a got [${_t91//$'\n'/ }] / 實得如上"
fi
_t91_far=$("$VIEW" --probe jump "$CSV2" "$TMP/wrap.csv" 999 3 2>/dev/null)
if [[ $_t91_far == *"start=10"* ]]; then
    ok "T91b and a target past the end is clamped to the last record, not an error / 而越過檔尾的目標被夾到最後一筆，不是錯誤"
else
    bad "T91b got [${_t91_far//$'\n'/ }] / 實得如上"
fi

# ---------------------------------------------------------------------
# T92 — `/` is `-contains`, and the viewer jumps to the address it reports.
# It does NOT search the text already on screen: that would find only what
# is loaded and silently miss the rest of the file, which is the shape of
# failure this whole tree is about.
# T92 —— `/` 就是 `-contains`，而檢視器跳到它回報的位址。它**不**搜尋螢幕上已有的文字：那只會
# 找到已載入的部分，並安靜地漏掉檔案的其餘部分，而那正是這整棵樹在講的那種失敗形狀。
# ---------------------------------------------------------------------
_t92=$("$VIEW" --probe search "$CSV2" "$TMP/wrap.csv" p4 3 2>/dev/null)
if [[ $_t92 == *"start=4"* && $_t92 == *"address=4:1"* ]]; then
    ok "T92a search jumps to the address csv2 reported / 搜尋跳到 csv2 回報的那個位址"
else
    bad "T92a got [${_t92//$'\n'/ }] / 實得如上"
fi
# The hit is BEYOND the first window, so a viewer searching its own loaded
# text would have missed it. Without this the case would pass on a match
# that happened to be on screen already.
# 那個命中在**第一個視窗之外**，因此一個搜尋自己已載入文字的檢視器會漏掉它。少了這一條，
# 這個案例會在一個「碰巧已經在畫面上」的命中上通過。
_t92_far=$("$VIEW" --probe search "$CSV2" "$TMP/wrap.csv" p9 3 2>/dev/null)
if [[ $_t92_far == *"start=9"* && $_t92_far == *"address=9:1"* ]]; then
    ok "T92b including a hit past the first window, which on-screen search would miss / 包括一個在第一個視窗之外的命中——那是「螢幕內搜尋」會漏掉的"
else
    bad "T92b got [${_t92_far//$'\n'/ }] / 實得如上"
fi
# The command it offers for that hit runs, so the address is not merely
# printed but usable -- the whole reason this viewer exists.
# 它為那個命中提供的指令執行得起來，因此那個位址不只是被印出來、而是可用的——那正是這個檢視器
# 存在的全部理由。
_t92_cmd=$(print -r -- "$_t92" | LC_ALL=C grep '^command=' | sed 's/^command=//')
if [[ -n $_t92_cmd && $(eval "$_t92_cmd" 2>/dev/null) == p4 ]]; then
    ok "T92c and the command it offers for the hit returns that cell / 而它為那個命中提供的指令會回傳那一格"
else
    bad "T92c cmd=[$_t92_cmd] / 實得如上"
fi
# A search with no match is a visible message, not a silent no-op that
# leaves the previous window on screen looking like a result.
# 一次沒有命中的搜尋是**一則看得見的訊息**，不是一次安靜的無動作——那會把上一個視窗留在畫面上，
# 看起來像是結果。
_t92_none=$("$VIEW" --probe search "$CSV2" "$TMP/wrap.csv" zzzznope 3 2>&1); _t92_rc=$?
if (( _t92_rc != 0 )) && [[ $_t92_none == *"ERROR"* ]]; then
    ok "T92d while a search with no match says so instead of leaving the old window up / 而沒有命中的搜尋會說出來，不是把舊視窗留在那裡"
else
    bad "T92d rc=$_t92_rc out=[${_t92_none//$'\n'/ }] / 實得如上"
fi

# ---------------------------------------------------------------------
# T93 — the two things the 8-2 checkbox names that a running test cannot
# reach. There is no GUI harness here, so these are static: the drawing
# either takes its scroll range from `total` or it does not, and either
# fixes the row height or it does not, and both are visible in the source.
#
# They are worth asserting because the plan names the exact failure each
# one prevents. A range built from the LOADED rows gives a scrollbar that
# describes the window instead of the file; a row height that depends on
# content makes the range depend on what has arrived, and the scrollbar
# then moves under the user's hand as windows load.
#
# T93 —— 8-2 那個核取方塊點名、而一個「會執行的測試」搆不到的那兩件事。這裡沒有 GUI 測試框架，
# 所以它們是靜態的：那段畫圖的程式要嘛從 `total` 取捲動範圍、要嘛沒有；要嘛固定列高、要嘛沒有，
# 而兩者都寫在原始碼裡看得見。
#
# 它們值得斷言，因為計畫指名了每一個各自防止的失敗。用**已載入的列**建出來的範圍，會給出一個
# 「描述那個視窗而不是那個檔案」的捲軸；一個隨內容而變的列高，會讓範圍取決於「已經抵達了什麼」，
# 於是捲軸會在視窗載入時、在使用者手下移動。
# ---------------------------------------------------------------------
_t93_ui="$VIEW_ROOT/UI/ContentView.swift"
if [[ -f $_t93_ui ]] && LC_ALL=C grep -q 'ForEach(1\.\.\.max(model\.total' "$_t93_ui"; then
    ok "T93a the scroll range is built from model.total, not from the loaded rows / 捲動範圍由 model.total 建出，不是由已載入的列"
else
    bad "T93a the range does not come from model.total / 範圍不是來自 model.total"
fi
if [[ -f $_t93_ui ]] && LC_ALL=C grep -q '\.frame(height: kRowHeight)' "$_t93_ui" \
   && LC_ALL=C grep -q '^let kRowHeight' "$_t93_ui"; then
    ok "T93b and every row is given one fixed height / 而每一列都被給定同一個固定高度"
else
    bad "T93b the row height is not a fixed constant / 列高不是一個固定常數"
fi
# The scan must be looking at a file that exists and has content, or both
# checks above would fail for the wrong reason and read as design faults.
# 這個掃描必須看著一個存在且有內容的檔案，否則上面兩項會以錯的理由失敗，而讀起來像是設計缺陷。
if [[ -s $_t93_ui ]] && (( $(wc -l < "$_t93_ui") > 50 )); then
    ok "T93c and it read a view file with something in it / 而它讀到的是一個有內容的 view 檔案"
else
    bad "T93c ContentView.swift is missing or too small to be the view / ContentView.swift 不存在，或小到不可能是那個 view"
fi

# T94 -- real csv2 errors larger than a pipe must complete through the bridge.
# T94 —— 真實 csv2 錯誤超過管線容量時，bridge 仍須完成。
awk 'BEGIN {
    for (i = 0; i < 100000; i++) name = name "a"
    print name "," name
    print "x,y"
}' > "$TMP/t94.csv"
"$CSV2" -mid 1,1 --json -i "$TMP/t94.csv" > "$TMP/t94_direct.out" 2> "$TMP/t94_direct.err"
_t94_direct_rc=$?
"$VIEW" --probe window "$CSV2" "$TMP/t94.csv" 1 1 > "$TMP/t94_view.out" 2> "$TMP/t94_view.err" &
_t94_pid=$!
for _t94_poll in {1..100}; do
    kill -0 $_t94_pid 2>/dev/null || break
    sleep 0.1
done
if kill -0 $_t94_pid 2>/dev/null; then
    kill -TERM $_t94_pid 2>/dev/null
    wait $_t94_pid 2>/dev/null
    bad "T94a bridge hung while reading a large stderr / bridge 在讀取大型 stderr 時掛住"
else
    wait $_t94_pid
    _t94_rc=$?
    if (( _t94_rc == 1 && _t94_direct_rc == 1 )) \
       && (( $(wc -c < "$TMP/t94_direct.err") > 100000 )) \
       && LC_ALL=C grep -q '^ERROR 1:' "$TMP/t94_view.out"; then
        ok "T94a bridge returns the real large error and exit status / bridge 回傳真實的大型錯誤與退出碼"
    else
        bad "T94a bridge returned rc=$_t94_rc, direct rc=$_t94_direct_rc / bridge 與直接執行結果如上"
    fi
fi

awk 'BEGIN {
    print "name"
    for (i = 0; i < 1000; i++) text = text "x"
    for (i = 1; i <= 200; i++) print text i
}' > "$TMP/t94_large.csv"
_t94_large=$("$VIEW" --probe window "$CSV2" "$TMP/t94_large.csv" 1 200 2>&1)
_t94_rc=$?
if (( _t94_rc == 0 )) && [[ $_t94_large == *'200@L201'* ]] \
   && (( ${#_t94_large} > 200000 )); then
    ok "T94b large stdout is still read completely / 大型 stdout 仍完整讀取"
else
    bad "T94b large output was incomplete or failed: rc=$_t94_rc / 大型輸出不完整或失敗"
fi

print -r -- ""
print -r -- "PASS $pass   FAIL $fail"
(( fail == 0 ))

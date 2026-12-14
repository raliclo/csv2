# csv2 已驗證缺陷 / verified defects

## 這個檔案的規則：**每一個被回報的缺陷都先寫進這裡，然後才修**

**每一回合回報的每一條，一經親手重現，就在那一回合寫進這個檔案——在動手修之前。**
修好之後更新那一條的狀態並附上斷言編號，不要把它刪掉。

理由不是流程潔癖，是這一天付過的代價：第 36 與第 37 回合各有一個**程式**缺陷（索引宣稱了
一個沒有東西推導過的性質；`-si`/`-so` 留住整條串流），當時被直接修掉並只寫進 `plan/plan.md`，
沒有進這個檔案。它們是 Z 與 AA，**補記於 2026-08-19，而那次補記是靠人記得**。

一個只存在於 session 逐字稿裡的已驗證缺陷是最糟的狀態：下一個來看的人會看到一棵乾淨的樹和
一份全過的測試。而「修好了所以不必記」也不成立——**這個檔案存在的價值有一半是那些重現步驟**，
它們是日後判斷「這個修正有沒有退化」的唯一依據。

### 怎麼看一條的狀態 / How to read an entry's state

2026-08-20 起,標題本身帶著狀態與斷言編號(例如「(2026-08-21 修正,T148)」)。更早的條目
把狀態寫在內文裡,因為當時還沒有這個慣例——**不要從「標題沒有寫」推論它還沒修**。

而任何一條的**現況**,權威在測試,不在這裡:一條記著斷言編號的條目,只要那個案例還在跑、
還是綠的,它就仍然是修好的;這個檔案保存的是「當初怎麼重現的」,那是日後判斷退化的唯一依據。
這個檔案不會回答「現在會不會發生」,它回答的是「當初是什麼、怎麼看見的」。

From 2026-08-20 the title carries the state and the assertion numbers. Earlier
entries carry it in the body, because the convention did not exist yet -- do not
read a bare title as "not fixed". For whether something holds TODAY the
authority is the suite, not this file: an entry naming an assertion is fixed for
as long as that case runs and passes. What this file preserves is how it was
reproduced, which is the only way to recognise a regression later.

Every defect reported in a round is written here the moment it is reproduced by
hand, BEFORE it is fixed. When it is fixed, update its status and name the
assertions; do not delete it. Two program defects from rounds 36 and 37 were
fixed straight into plan.md without landing here first -- they are Z and AA,
backfilled on 2026-08-19, which only happened because someone remembered.

日期：2026-08-16。來源：一次 `read_easy` 檢視（全新 agent，只讀 `README.md` 與
`README.zh-TW.md`，禁讀原始碼、測試、設計文件與 `--help`），共 164 次嘗試 / 82 個目標。
**下列每一條都由母專案 session 親手重現過**；agent 提出但無法重現的一條已被撤回，不列於此。

Verified 2026-08-16 by a read_easy pass — a fresh agent allowed to read only the
two READMEs, forbidden the source, tests, design docs and `--help`. 164 attempts
across 82 goals. **Every item below was reproduced by hand before being written
down.** One claim the agent could not reproduce was retracted and is not listed.

**共同特徵：全部在 `rc=0` 下靜默發生。** 沒有一條會報錯，沒有一條會留下線索。
All of them happen silently at `rc=0`.

---

## 狀態：全部已修（2026-08-18）/ Status: all fixed

十二項斷言涵蓋這六條，編號 **T56a–T56l**，macOS 與 aarch64 Linux 兩邊皆通過。
本檔保留為紀錄：**重現步驟仍然有效**，只是現在每一條都會以非零結束或給出正確結果。

Twelve assertions cover the six items, numbered **T56a-T56l**, passing on both
macOS and the aarch64 Linux guest. This file is kept as the record: the
reproductions still run, they now exit non-zero or produce the right answer.

修法一覽 / what changed:

| # | 修法 |
|---|---|
| 1 | 有轉換時**一律**寫出標頭。salt 只存在於標頭標記中且每次執行都不同，不帶標頭的密文任何人都解不開——沒有值得為它保留的第二種讀法，所以是「強制」而非「拒絕」 |
| 2 | 副檔名與 `--headers` 牴觸即拒絕。副檔名「宣告」格式，`--headers` 是給沒有副檔名的輸入用的；兩者都發言且互斥時，csv2 分不出誰對，所以不猜 |
| 3 | 守衛改為檢查「輸入的標頭列數是否等於輸出副檔名所宣告的」。csv2 不會自行轉換：一列變兩列要「發明」一列標題，而發明資料是這支工具絕不做的事 |
| 4 | 解析器現在分辨「不完整」與「只是沒有結尾換行」。未閉合引號在任何格式下都是錯誤；`.csv` 沒有結尾換行則不是。`--truncate-partial` 真的會丟棄不完整的那一筆 |
| 5 | 兩列標頭分別回報為 `0a` / `0b` |
| 6 | `--en` 只取英文標題；`-log` 預設不再收 DEBUG/TRACE；`-head -1` 報錯；`--physical`／`--a1` 在沒有定位報告時被拒；`--a1` 的列號改用**物理行號**（試算表所稱的列就是那個） |

**一個修正時自己踩到的坑**，記在此處因為它正是同一類問題：第一版把解析器的
`.quotedQuote` 狀態也當成「還在引號內」。它其實是「剛看到一個引號，還不知道是收尾
還是 `""` 跳脫」——在 EOF 時代表**欄位已完整**。那個版本會拒絕每一列「以引號值結尾」
的合法資料，由 T46a 抓到。

---

## 共用的測試前置 / shared setup

```zsh
mkdir -p /tmp/csv2-defects && cd /tmp/csv2-defects
cp /Volumes/LinuxCS/sos/linux_kernal_vm_interactive/TARGET_PACKAGES.csv a.csv
cp /Volumes/LinuxCS/sos/csv2/compare/vs-sqlite.csv2 b.csv2
head -c 64 /dev/urandom > k.bin
```

`a.csv` 是 1 列標頭、21 筆資料。`b.csv2` 是 2 列標頭、22 筆資料。

---

## 1. `-encrypt` 搭配選取旗標 → salt 遺失，資料不可還原

**嚴重度：資料永久遺失。**

金鑰指紋與 salt 存在標頭列。`-encrypt` 與 `-head`／`-tail`／`-mid`／`--filter` 併用而未給
`-t` 時，標頭不會被寫出，於是密文永遠無法解密。

```zsh
csv2 -encrypt license -keyfile k.bin -head 1 -i a.csv > damaged.csv
echo "rc=$?"                                   # rc=0
head -1 damaged.csv | grep -c 'license:enc'    # 0  ← marker 不見了
```

哪些形式會掉，實測：

| 指令 | rc | marker |
|---|---|---|
| `-encrypt license -keyfile k.bin -i a.csv` | 0 | **在** |
| `-encrypt license -keyfile k.bin -head 1 -i a.csv` | 0 | **不見** |
| `-encrypt license -keyfile k.bin -head 1 -t -i a.csv` | 0 | **在** |
| `-encrypt license -keyfile k.bin -mid 2,3 -i a.csv` | 0 | **不見** |
| `-encrypt license -keyfile k.bin -tail 2 -i a.csv` | 0 | **不見** |

**為何不可還原**——顯而易見的補救是「重跑一次拿標頭再嫁接上去」，但 salt 每次執行都不同：

```zsh
for i in 1 2 3; do
  csv2 -encrypt license -keyfile k.bin -t -head 1 -i a.csv | head -1 |
    grep -oE 'license:enc:[^,]*'
done
# license:enc:03d80737:YR1/lpsEiMtJ9PmLPWNqlg==
# license:enc:1757622b:RV0oHpIiUwC1FFNhBUNvFQ==
# license:enc:282b8868:MLIi+OM6x72BH1yNCx3sLA==
```

嫁接後 `-decrypt` 會以 `authentication failed` 失敗（rc=1）——這是正確的行為，但為時已晚。

**機制已經存在。** `-encrypt ... -o out.csv` 不給 `-t` 也會寫出標頭，只是「選取 → stdout」
這條路徑沒有走到。修法二選一：`-encrypt`／`-hash` 啟用時一律強制寫標頭，或比照
`-head 3 -o out.csv2` 的做法直接拒絕該組合。

**README 已就此加註**（`d4a8e6f`），標為已知缺陷，未動程式碼。

---

## 2. `--headers` 覆蓋副檔名且不與檔名交叉檢查

**嚴重度：資料遺失，且會使本專案自己推薦的防護失效。**

`--headers 1|2` 記載為「供 `-si` 宣告格式」，但它同樣可與 `-i` 併用，此時覆蓋副檔名。

```zsh
csv2 -r --json -i b.csv2 | head -1
# {"meta":{"format":"csv2","headers":2,"fields":6}}

csv2 -r --json --headers 1 -i b.csv2 | head -1
# {"meta":{"format":"csv2","headers":1,"fields":6}}   ← 自相矛盾
```

**一份只有一列標頭的 `.csv2` 不存在。** 而 README 把這一行 metadata 賣成「呼叫端可以據此
斷言解析結果符合預期，而不是默默接受一個猜錯的解析」——`--headers` 改變的正是被斷言的那個
數字。**斷言通過了，解析卻是錯的**：安全機制在它本來要捕捉的失敗上回報成功。

寫回時會真的少一筆：

```zsh
csv2 -r --json -i b.csv2 | tail -1              # {"meta":{"records":22,...}}
csv2 --headers 1 -delete 1 -i b.csv2 -o bad.csv2
echo "rc=$?"                                     # rc=0
csv2 -r --json -i bad.csv2 | tail -1             # {"meta":{"records":21,...}}
sed -n '2p' bad.csv2 | cut -c1-40
# "storage, text at scale","1.00x (856,7      ← 資料列被升格成第二列標頭
```

中文標題列消失，**而該檔案結構仍然合法、讀取不報錯**。

也會改到錯的儲存格：

```zsh
csv2 --headers 2 -update 1:1 CLOBBERED -i a.csv -o bad2.csv
echo "rc=$?"                                     # rc=0
sed -n '2p;3p' bad2.csv | cut -c1-30
# busybox,fce9d7f35ea3 (submodul               ← 使用者要改的第 1 筆，沒被動
# CLOBBERED,2.42.9000 (submodule               ← glibc 被改掉了
```

**建議修法**：副檔名與 `--headers` 衝突時直接拒絕，比照既有的 `--build-index --no-index`。

**README 已就此加註**（`d792bdb`），寫在「格式由副檔名宣告」規則被陳述的位置。

---

## 3. `.csv` → `.csv2` 轉檔少一筆資料

**嚴重度：資料遺失。**

```zsh
csv2 -r -i a.csv | wc -l                # 21
csv2 -r -t -i a.csv -o conv.csv2
echo "rc=$?"                            # rc=0
csv2 -r -i conv.csv2 | wc -l            # 20   ← 少一筆
sed -n '2p' conv.csv2 | cut -c1-30      # busybox,...  被吃成第二列標頭
```

反向亦然：`.csv2` → `.csv` 會寫出兩列標頭到一列標頭的路徑，讀回時中文標題列變成第 1 筆資料。

**成因**：`-head 3 -o out.csv2` 的守衛只檢查「有沒有給 `-t`」，沒有檢查
「寫出的標頭列數是否符合目的副檔名所宣告的數量」。README 對該守衛的理由寫的正是
「下次讀取時前面的紀錄會被當成標頭吃掉」——而這裡就是那件事。

---

## 4. `--truncate-partial` 完全無作用

**嚴重度：旗標被接受但不做任何事，使用者得不到任何訊號。**

```zsh
printf 'a,b\n1,2\n3' > p.csv
csv2 -r -t                     -i p.csv >o1.txt 2>e1.txt; echo "rc=$?"   # rc=1
csv2 -r -t --truncate-partial  -i p.csv >o2.txt 2>e2.txt; echo "rc=$?"   # rc=1
diff o1.txt o2.txt && diff e1.txt e2.txt && echo "完全相同 / identical"
```

六種殘缺結尾皆 0 效果：缺尾換行、未閉合引號、結尾逗號、真的被截斷的大檔、以及其中兩種
經由 `-si`。

附帶：`p.csv` 的診斷訊息說的是欄數不符，而非引號／截斷問題——若 `--truncate-partial`
要修好，錯誤分類也要一併看。

---

## 5. `--include-headers` 的 `0a` / `0b` 未實作

README 說兩列標頭會分別回報為紀錄 `0a` 與 `0b`。實際兩列都印 `0`：

```zsh
csv2 -contains csv2 --include-headers -i b.csv2 | head -2
# 0:2	csv2	csv2
# 0:2	csv2	csv2      ← 兩行完全相同，無法分辨英文列與中文列
```

**對中文優先的讀者影響更大**：`--include-headers` 用在 `.csv2` 上，最主要的用途正是
「分辨英文標題列與中文標題列」，而那正是它給出兩個相同位址的情況。

---

## 6. 其餘（皆 `rc=0`，較輕但仍是靜默的）

```zsh
# --en 對 -md 是 no-op：與不給旗標逐位元相同
csv2 -head 1 -md -t --en -i b.csv2 | head -1
csv2 -head 1 -md -t      -i b.csv2 | head -1     # 相同

# -log 的預設門檻不是 WARN
csv2 -head 2 -log L.log -i a.csv >/dev/null
grep -oE '\b(TRACE|DEBUG|INFO|WARN|ERROR)\b' L.log | sort -u
# DEBUG INFO TRACE     ← README 說預設是 WARN

# -head -1 靜默回傳空結果
csv2 -head -1 -i a.csv; echo "rc=$?"             # rc=0，零輸出，stderr 空

# --physical / --a1 只對 -contains 生效
csv2 -head 3 --physical --a1 -i a.csv             # 與不給旗標逐位元相同

# --a1 的列號是紀錄號，不是試算表列號
csv2 -contains "storage, text at scale" --a1 --physical -i b.csv2
# 1:1@L3 [A1]   ← 該儲存格在實體第 3 行，試算表會叫它 A3
csv2 -contains 依據 --include-headers --a1 -i b.csv2
# [E0]          ← A1 記法沒有第 0 列
```

`--a1` 這一條特別值得看：**csv2 自己已經知道正確的行號**——`--physical` 在同一行印出
`@L3`。

---

## 分類

| # | 類別 | 需要 |
|---|---|---|
| 1 | 程式 | 強制標頭，或拒絕該組合 |
| 2 | 程式 | 副檔名與 `--headers` 衝突時拒絕 |
| 3 | 程式 | 守衛改為檢查「標頭列數是否符合副檔名」 |
| 4 | 程式 | 實作它，或移除該旗標 |
| 5 | 程式或文件 | 實作 `0a`/`0b`，或改文件說明目前行為 |
| 6 | 程式或文件 | 逐條決定 |

第 1、2 條的 README 警告已提交（`d4a8e6f`、`d792bdb`），並明確標為**已知缺陷與日期**——
把陷阱寫成「預期介面」會讓人學會與它共存，標成缺陷才能維持修它的壓力。

---

# 第二輪：回合制盲測（2026-08-18）/ Second run: round-based blind testing

方法與第一輪相同（全新 agent、只讀兩份 README、禁讀原始碼／測試／設計文件／`--help`），
但改為**回合制**：一回合只測一件事，回報後停下等待，修完才進下一回合。批次處理會讓修正
對著一份讀者早已走過的 README 進行。

**十九個回合：一個程式缺陷、十一個文件缺陷、兩個測試套件自身的缺陷。**
其餘回合沒有發現，就記為沒有發現。

Same method as the first run, but ROUND-BASED: one thing per round, report, wait,
fix, then continue. Nineteen rounds produced one program defect, eleven
documentation defects, and two defects in the test suite itself.

## 狀態：全部已修 / Status: all fixed

| # | 缺陷 | 類別 | 斷言 |
|---|---|---|---|
| A | 索引自身的損毀能靜默給出錯資料 | **程式** | T68a–T68h |
| B | Linux 上 `replaceItemAt` 使索引無法被替換，並在正常路徑印出警告 | **程式** | T62g–T62i |
| C | 錯誤訊息範例是節錄卻呈現得像完整訊息 | 文件 | T58a–T58d |
| D | `-t` 管選取不管編輯，未記載 | 文件 | T59a–T59h |
| E | 「錯誤會指出是哪一筆、哪一欄」為無條件宣稱，實際八分之一 | 文件 | T60a–T60f |
| F | 失敗的 `--in-place` 保住原檔，未記載 | 文件 | T28c–T28d |
| G | 無 `-si`/`-so` 管線實例；stdout 以 64 KiB 為單位緩衝，未記載 | 文件 | T61a–T61d |
| H | sidecar 檔名從未具體寫出 | 文件 | T62a–T62c |
| I | 上下文模式不標示哪一筆是命中 | 文件＋程式 | T63a–T63h |
| J | README 在 CSV 輸出旁建議 `cut`，未標明適用形狀 | 文件 | T65a–T65c |
| K | `--include-headers` 只有一句話、無實例 | 文件 | T66a–T66e |
| L | `--a1` 的標頭列算術與其拒絕條件未記載 | 文件 | T67a–T67f |
| M | 測試套件自己在 12 處用 `cut -d,` 切 CSV | **測試** | T64a–T64d |
| N | T58 grep 一個 guest 內不存在的 README，拿空字串比對 | **測試** | T58z |
| O | 五個檔案裡七個過期的 PASS 數字（74／112／25），其中 README 的那個被當成「驗證工具能用」的方法提供 | 文件 | T69a–T69b |
| P | `-get` 的結尾換行是終止符，與「值自己的結尾換行」無法區分，`$(...)` 會靜默吃掉；且「交出邏輯值而非磁碟位元組」未記載 | 文件 | T71a–T71e |
| Q | **`-get` 靜默忽略 `--json`／`--pretty`／`-t`／`-rownum`** | **程式**（我引入的）| T70s |
| R | 無法從外部確認「平行路徑到底有沒有跑」；且平行化的前提條件（只適用 `-contains`、需一筆一行）未記載 | **程式＋文件** | T72a–T72f |
| S | **log 遮蔽只認「本次執行的轉換」，不認「檔案標頭的宣告」**——對已雜湊／已加密的欄位下 `-update`，新值明文進 log | **程式（安全相關）** | T73a–T73f |
| T | **「`-md` 是單向的」在資料不含逗號時不成立**——分隔列被當成第 1 筆資料讀出，rc=0 | **程式** | T74a–T74f |
| U | **同名欄位以「位置在前者」靜默勝出**——`-update 1:note X` 在有兩個 `note` 的檔案上編輯第一個，rc=0 | **程式** | T75a–T75g |
| V | **`--json` 輸出重複鍵**——同名欄位使一個值在「讀者的解析器」手上被毀掉，csv2 rc=0 | **程式** | T75h–T75k |

---

## A. 一個索引的損毀能靜默地給出錯資料

**症狀**：在索引的偏移量表裡翻轉一個位元組，`-mid 1,1` 會回傳一段「從欄位中間開始」的
碎片，並以一筆紀錄的身分呈現；`-tail` 安靜地少回一筆。兩者都是 rc=0、stderr 全空。同一個
檔案的 `-r` 完全正確——因為它不使用索引。

```sh
csv2 -tail 4 -i f.csv                      # 產生 f.csv.index
printf '\032' | dd of=f.csv.index bs=1 seek=88 conv=notrunc
csv2 -mid 1,1 -i f.csv                     # -> "lib,2,b"，rc=0
csv2 -r      -i f.csv | head -1            # -> "busybox,1,a"，正確
```

**原因**：載入時的每一項驗證描述的都是「資料檔」——大小、mtime、首尾 64 位元組的雜湊、
項目數是否足夠。**沒有任何一項描述索引自身的內容。** 於是偏移量的損毀通過了全部檢查。

**為何要緊**：README 與 plan 都寫著「過期、截斷、損毀、版本不符——一律丟棄改用掃描」，並
稱這種結果「比沒有索引糟得多」。那句話對「資料檔改變」成立，對「索引自身損毀」不成立。

**修法**：檔頭第 80–88 位元組（原本保留未用）改放一個涵蓋整份索引（含偏移量）的 FNV-1a
檢查碼，`INDEX_VERSION` 由 1 升為 2。實測：對一份 96 位元組的索引，逐一翻轉全部 96 個
位元組位置，全部正確退回掃描並給出正確答案。

**這個檢查碼不是簽章**：能改寫偏移量的人也能改寫檢查碼。它擋的是位元翻轉、寫入不完整、
被部分覆寫的檔案。要證明請用 `--verify-index`（O(n)）。

由盲測第 18 回合發現——那一輪唯一的 TOOL BROKEN。它接續第 10 回合：第 10 回合證明「整份
垃圾」的索引會被攔下，第 18 回合改問「一個仍能通過 O(1) 檢查的『合理』損毀」。


## B. Linux 上索引無法被替換，且在正常路徑印出警告

**症狀（僅 Linux）**：改寫一個「已經存在」的索引時，`FileManager.replaceItemAt` 丟出
例外，catch 發出警告，而那個警告出現在**正常路徑的 stderr** 上——破壞了讓 csv2 能待在
管線裡的那唯一一條承諾。索引也就此不再更新，因此第一次寫出之後這項最佳化永久關閉。

**為何撐過先前的跨平台測試**：沒有任何東西產生錯誤的資料。過期的索引會被丟棄改用掃描，
於是最要緊的那條保證守住了，底下的機制卻什麼也沒做。

**原因**：`Core.swift` 在發現該 API 於 Linux 上「回報成功卻沒有動到目的地」之後已換掉它，
`Index.swift` 卻留著舊呼叫——修正到了資料路徑，沒到它旁邊的索引。

**修法**：改用 `Platform.replaceFile`（POSIX `rename(2)`），與資料路徑一致。
`fileExists` 加 `moveItem` 的組合也拿掉：rename 本身就是原子覆寫，先問一次只是多製造一個
race。斷言為 T62g–T62i（第二次寫出會替換第一次，且 stderr 不說話）。

## C–L. 文件缺陷

十一項，全部由「只讀 README」的讀者在回合制盲測中找到。共同形狀是：**行為是對的，
但文件沒說、說錯、或說得剛好具體到可以拿來寫腳本而其實是錯的。**

| # | 缺陷 | 修法 |
|---|---|---|
| C | 錯誤訊息的 console 範例只顯示一行且以句號結尾，看似完整；真正的訊息還有兩句加一行中文，牴觸 README 自己「錯誤恰好兩行」的規則 | 改為完整訊息＋`echo $?`；T58 把 README 引用的兩行對著執行檔實際輸出比對，使它無法再靜默飄移 |
| D | README 說 `-t` 預設關、不帶標頭寫入有副檔名的路徑會被拒，讀者由此合理推論「編輯也會被拒」——實際不會 | 新增「`-t` 管選取，不管編輯」一節；T59 涵蓋 `-delete -col` 與 `-append` 快路徑這兩個「少一列標頭最難察覺」之處 |
| E | 「錯誤訊息……並指出是哪一筆、哪一欄」是無條件宣稱；實測八則錯誤只有一則兩者都指出 | 改為四類位置分類表＋一句警告：不要寫「預期每則訊息都有位址」的腳本。T60 斷言四類，含「紀錄層級錯誤不得捏造欄位號」 |
| F | 失敗的 `--in-place` 會讓原檔逐位元不變，但該保證只寫給 `-o`——而 `--in-place` 才是沒有退路的那個 | 明文寫出；T28d 補上「旁邊不留暫存檔」這個先前無人斷言的一半 |
| G | 從未展示 `-si`/`-so` 與任何動詞併用；「不緩衝整個檔案」從未被驗證 | 補上管線實例。實測：確實串流（8000 筆時第一批 0.01 秒抵達、輸入持續 3 秒），但 stdout 以 **64 KiB** 為單位緩衝而非逐行，不足時要到結束才出現，看起來像卡住。兩半都寫出，因為第二半正是別人會當成 bug 回報的 |
| H | sidecar 檔名只以抽象方式提過，想寫進 `.gitignore` 的人得自己猜 | 寫出 `packages.csv → packages.csv.index`，並說明為何附加在「完整檔名」之後（否則 `foo.csv` 與 `foo.csv2` 會共用 `foo.index`，而兩者標頭列數不同——正是「很快給你錯資料」那種情況）|
| I | `-A/-B/-C` 隱含 `--filter` 後，送出的是命中與上下文的混合而無任何區分；README 旁邊就寫著「和 grep 一樣」，而 grep 會區分 | CSV 側無法標記（標記＝多一欄＝壞掉的紀錄），改以文件說明；`--json` 側新增 `"match":true/false`，且只在有上下文時出現。T63 兩種形狀都斷言 |
| J | 「或用 `-contains` 再 `cut -f3`」寫在一個輸出為 CSV 的 `--filter` 範例上方幾行，而那個 `cut` 沒有 `-d`（切的是 TAB，只適用於報告）| 完整寫出指令、說明少掉的 `-d` 正是重點、並指出旁邊的陷阱。T65 安全的一半與陷阱的一半都斷言 |
| K | `--include-headers` 只有一句話、沒有實例（其他每項定址功能都有）| 補上三行並列實例。另糾正一個讀者的合理誤解：名稱欄跟隨 `--zh`，而非「命中的那一列」。T66 斷言 |
| L | `--a1` 只有一行；標頭列算術（`.csv`→A2、`.csv2`→A3）未記載，且「只能搭定位報告」這條拒絕不在拒絕表裡 | 補上並列實例與拒絕表列。T67 斷言兩種格式的位移、欄位字母、以及兩條拒絕 |

## M–N. 測試套件自身的缺陷

這兩項不是 csv2 的缺陷，是**測試的**缺陷。列在這裡是因為它們同樣屬於「看起來成功」那一類。

**M：測試套件自己在用 `cut -d,` 切 CSV。** 十二處對 csv2 的輸出使用 `cut -d, -fN`——正是
這整個專案存在所要消滅的作法。在本專案自己的 fixture 上實測是錯的：`cut -d, -f6` 對第 1 筆
回傳 515 位元組儲存格中的 104 位元組，一段從值中間開始的散文碎片。加密版之所以「對」，
只因為那一筆的 `purpose` 剛好沒有逗號——**正確得靠運氣**。

一份證明「逗號切割不安全」的測試，自己卻用逗號切割檢查結果，這個矛盾不能留著：fixture 改動
的那一天，這個檢查會以這支工具存在所要防止的那種方式壞掉，而且是靜默地壞掉。

已改用 `cell()` / `header_cell()`（以 `-delete -col` 投影出該欄再取紀錄或標頭），只用到 csv2
自己定義的操作。**T64 斷言那次替換是「必要的」而非整潔**——若哪天 `cut` 與 csv2 在該 fixture
上一致了，代表 fixture 已失去那個引號內的逗號，同一刻另外幾個案例也悄悄變弱。

**N：T58 拿空字串去比對。** T58 以 grep 讀 `$ROOT/README.md` 來對照執行檔輸出，而 guest 的
payload 從不夾帶 README。grep 回傳空字串，比對照樣進行。

**失敗還算走運。** 假如實際輸出也是空的，它就會**通過**——而一個靠「拿空的比空的」而通過的
測試比沒有測試更糟：它佔住了本該放一個真正檢查的位置。payload 現在夾帶兩份 README，
`T58z` 先斷言檔案存在才進行比對。

---

## 已關閉（非缺陷）：沒有「依位址讀取」→ 已加入 `-get r:c`

`record:field` 位址只與**寫入**組合（`-update`、`-delete -cell`）。要讀回一個已知位址的值，
必須繞道 `--json` ＋全檔選取＋外部解析器；本專案的測試套件為此得用兩次 csv2 呼叫加一個
暫存檔來實作 `cell()`。

盲測讀者提議 **`-get r:c`**，與 `-update r:c VAL` 對稱（`-r` 已被讀取動詞佔用），並指出最強的
理由：**位址可能來自外部**——有人從 bug 回報裡打進來、或是上一次執行留下的。`-contains`
完全無法服務那個情境，因為它只能找「你已經知道在裡面」的值。

**已決定並實作（2026-08-18）：`-get r:c`。** 使用者的裁示是「照讀者說的做」。設計理由與
定案的五件事記在 [../plan/plan.md](../plan/plan.md) 的「`-get r:c`」一節；斷言為 T70a–T70m。

本專案測試套件的 `cell()` 輔助函式——原本需要兩次 csv2 呼叫加一個暫存檔——已塌縮成一行
`-get`。那個輔助函式的存在，本身就是這個缺口的證明。

## Q. `-get` 靜默忽略決定輸出形狀的旗標（2026-08-18 引入，同日修正）

**這一條是我自己引入的**，在 `-get` 落地的隔天由自我檢視發現，不是盲測找到的。

`-get` 的輸出器被放在 emitter 選擇鏈的最前面，於是它蓋掉了 `--json`、`--pretty`、`-t`、
`-rownum`——那些旗標被**靜默丟棄**，rc=0。

**為何要緊**：`csv2 -get 1:2 --json` 是很自然會打出來的東西。README 在「值本身的換行有意義」
時，指的正是 `--json`；於是一個照著文件走的讀者，會打出這個指令、得到純粹的值、而且不會有
任何東西告訴他那個旗標沒有生效——**恰好在他之所以加上那個旗標的那個情境裡**。

**修法**：拒絕。`-get` 只有一種輸出形狀，因此每一個決定形狀的旗標都與它牴觸；訊息並指出
替代作法（`-mid r,r`）。斷言為 T70s。

## R. 無法從外部得知「平行路徑有沒有跑」（2026-08-18 發現並修正）

**症狀**：`-debug` 只在平行化「真的發生」時才印出 `parallel: N chunks`；沒發生時什麼都不說。
於是「平行跑了且輸出相同」與「平行根本沒跑」無法區分——**而這兩者恰恰在輸出相同時無法區分**，
也就是在你最需要區分它們的時候。

**它如何被發現**：盲測第 22 回合想證明「平行輸出與單執行緒逐位元相同」，建了能想到最難的
fixture（讓分塊邊界落在一個同時含逗號與換行的引號欄位裡），得到逐位元相同的輸出，然後
**拒絕把那稱為通過**——因為它無法確認平行路徑跑過。

那個拒絕比讀者自己看得到的更正確：**`.csv` 裡的內嵌換行，正是取消該檔案走平行路徑資格的
那個東西。** 它為了施壓分塊邊界而建的 fixture，恰好是平行路徑依設計永遠不會看到的。兩次
執行都是單執行緒的。

**修法**：`canRunParallelSearch` 改為回傳「理由」而非布林；`-debug` 一律印出走的是哪一條路，
包括 `single-threaded: <理由>`。前提條件（只適用 `-contains`、不得有選取／上下文／轉換／
編輯、需 `-i`、多核、達門檻、**一筆一行**）補進兩份 README。斷言為 T72a–T72f，其中 T72f
先以 T72a／T72e 證明「那是兩次不同的執行」，再比對位元組。

## S. log 的遮蔽只認「本次執行」，不認「檔案的宣告」（2026-08-18 發現並修正）

**症狀**：對一個「欄位已被雜湊或加密」的檔案下 `-update`，新值會明文寫進 `-log`。

```sh
csv2 -hash secret -keyfile k.bin -i f.csv -o h.csv -t     # h.csv 的標頭：secret:hmac:d6c8da42
csv2 -update 1:secret 'SUPER SECRET' -i h.csv -o o.csv -log app.log
grep update app.log
# 修正前： update 1:secret: "92f74e54…" -> "SUPER SECRET"      ← 明文
# 修正後： update 1:secret: <redacted> -> <redacted>
```

**它如何被發現**：盲測第 25 回合去查 `-log`，理由是「它是唯一一個會把資料寫進磁碟、卻沒有
任何內容政策記載的功能」，並提問：它是否重新引入了「刻意不提供 `-key`」所要避免的那種暴露。

它發現的是一個**內部不一致**：指令列回顯被主動遮蔽成 `-update 1:4 <value>`，而**兩行之下**
的操作紀錄把同一個字串明文寫出。用它的話說：有東西決定了那個值不該出現，而另一個東西照樣
把它寫了下去。

**查證後發現更糟。** `redactedColumns` 只由 `buildTransform` 依「本次要轉換的欄位」填入。
於是：**放進秘密的那次執行受保護，改動它的那次執行不受保護。** 而後者才是日常操作。

**修法**：新增 `redactColumnsDeclaredByHeader()`，在標頭驗證後、`buildTransform` 之前呼叫。
任何帶有 `:enc:`／`:hash`／`:hmac:` 標記的欄位都進入遮蔽集合。**標頭是檔案自己對「哪些欄位
存放秘密」的陳述**——它比任何單次呼叫都活得久，而且它是唯一可能對「一個不是呼叫者建立的
檔案」說得準的東西。

**刻意保留的部分**：一般欄位的新舊值仍完整記錄。全部遮蔽既安全又毫無價值——一份說不出改了
什麼的稽核軌跡，不是稽核軌跡。T73c 斷言這一點，T73d 則斷言「值確實已寫入檔案」，否則 T73a
可能因為「寫入失敗」而通過。

`-log` 的內容政策先前完全沒有記載，現已補進兩份 README。

## T. 「`-md` 是單向的」在資料不含逗號時不成立（2026-08-18 發現並修正）

**症狀**：把 `-md` 的輸出以 `-so` 加 shell 重導存成 `.csv`，再讀回來——rc=0，而 Markdown
的**分隔列**被當成第 1 筆資料交出來。

```sh
csv2 -r -t -md -i f.csv -so > looks_like.csv
csv2 -r -i looks_like.csv
# |---|---|---|                          ← 分隔列，被當成資料
# |zlib|1.3.2|plain text no commas|
# rc=0
```

**為什麼只在不含逗號時發生**：那份 Markdown 每一行都沒有逗號，於是它是一份合法的「單欄」
CSV——每一行一欄，欄數自然一致，**救了另一個案例的欄數檢查在這裡沒有東西可以察覺**。資料
含逗號時欄數不符，它本來就會大聲失敗。

**於是這條保證在「看起來比較難」的輸入上成立，卻在比較單純的那一種上失效**：任何一張由簡短
純值構成的表格。而它牴觸的是本專案開宗明義的承諾——「其餘一切都必須大聲失敗，而不是靜默
產生一個半正確的檔案」——並且是在一個 csv2 自己產生的檔案上失敗的。

**修法**：解析器在「紀錄恰好一欄、且該欄是一列 Markdown 分隔列」時拒絕，訊息直接指名
Markdown。做法比照既有的 CR-only 偵測（那裡的理由是「診斷成本幾乎為零，少了它代價是一個
下午」）。

**這條拒絕刻意很窄**：真實的單欄 CSV 照常可用（T74d）；「多欄但剛好含有這種值」的檔案完全
不受影響（T74e）——因為在那裡，那個檔案顯然就是 CSV。

## U. 同名欄位以「位置在前者」靜默勝出（2026-08-18 發現並修正）

**症狀**：

```sh
printf 'note,ver,note\nFIRST,1,SECOND\n' > dup.csv
csv2 -update 1:note CHANGED -i dup.csv -o out.csv
csv2 -mid 1,1 -i out.csv
# CHANGED,1,SECOND        ← 改到了第 1 欄，rc=0，什麼都沒說
```

**它如何被發現**：盲測第 27 回合問的是另一件事——`--normalize` 是否也管「欄位名稱」的比對。
答案是不管：名稱以 Swift 的 `String ==` 比較，那是「正規等價」，因此 NFC 的引數找得到 NFD 的
標頭，給不給旗標都一樣；而值是以位元組比較。

那個不對稱本身說得過去（對讀者而言那就是同一個名字），但追查它時浮出一件讀者沒有走到的事：
**如果兩個欄位可以是同一個名字，那一個位址到底指的是哪一個？**

**csv2 回傳第一個。** 而 CSV 並未禁止重複名稱、試算表就會產生。呼叫端要求修改 `note`，拿到的
是兩者之一、由位置決定——**那正是本專案因之而生的那起事故，被那支本該防止它的工具重現了一次。**

**修法**：`resolveColumn` 收集所有匹配；超過一個就拒絕，並指出是哪幾欄，並告知改用欄號。
以欄號定址仍可到達任一欄（T75e）。

**正規等價的比對保留**：NFC 的名稱找得到 NFD 的標頭（T75f），因為那是同一個名字。但這也表示
兩個欄位可以在「位元組並不相同」的情況下相撞（T75g）——因此拒絕這個歧義更要緊，而不是更
不要緊。

## V. `--json` 輸出重複鍵，值在讀者的解析器手上被毀掉（2026-08-18 發現並修正）

```sh
printf 'note,ver,note\nfirst,1,second\n' > dup.csv
csv2 -r --json -i dup.csv
# {"record":1,"line":2,"fields":{"note":"first","ver":"1","note":"second"}}
python3 -c 'import json,sys; print(json.load(sys.stdin)["fields"])'
# {'note': 'second', 'ver': '1'}      ← "first" 消失了，無法取回
```

**這是 U 的同一個根本原因，但透過一扇更糟的門。** U 是「一個位址靜默地挑了一欄」；
V 是「一個值被靜默地**毀掉**」——而且從解析後的物件裡再也無法以任何方式取回。

重複鍵依 RFC 8259 在語法上是合法的（它把「如何解讀」列為未定義），因此 csv2 自己的位元組裡
兩個值都在。**毀掉其中一個的是讀者的解析器**——Python 的 `json` 與 JavaScript 的 `JSON.parse`
都留下最後一個。而 `--json` 存在的全部目的就是「給另一支工具讀」，所以那條路徑是必經的，
不是例外。

因此 README 那句「`fields` 以欄名為鍵，那是不必數欄位就能取出某一欄的方法」，對這種檔案而言
不只是有歧義——**它是假的**：沒有任何工具、任何寫法能取出「第一個 `note`」，因為那個資訊
撐不過這個格式。

**修法**：紀錄形狀的 `--json` 在標頭有重複名稱時拒絕，訊息說出「會發生什麼事」而不只是
「被拒絕」，並指出承載得了它的兩種形狀。**報告形狀不受影響**（T75j）——它每個命中各自成行，
兩個同名欄位就是兩行。欄名不重複的檔案完全不受影響（T75k）。

---

# 第 37 回合驗證的三條 —— 全部已修（2026-08-19）
# Three verified by round 37 -- all fixed (2026-08-19)

**狀態：W、X、Y 三條均已修正，並由 T90a–T90m 與 T91a–T91m 共 26 項斷言涵蓋，macOS 與
aarch64 Linux 兩邊皆通過。本節保留為紀錄：下面的重現步驟仍然有效，只是現在每一條都會以
非零結束、且不動到檔案。**

Status: all three fixed, covered by 26 assertions (T90a-T90m, T91a-T91m),
passing on macOS and in the aarch64 Linux guest. Kept as the record -- the
reproductions below still run, they now exit non-zero and leave the file alone.

修正時發現的兩件事，記在 `plan/plan.md`「每一條寫入捷徑都跳過了慢路徑的驗證」：
**W 的第一版修正是不完整的**——它只涵蓋 `-update` 與 `-delete -cell`，而 `-append` 直接
走過去造成一模一樣的破壞；`-append --in-place` 還需要第二處守衛，因為它不經過 `runEdit`。
以及**修正過程中我自己造出了同一類缺陷的新案例**：讓 `--truncate-partial` 在追加路徑上被
接受，會把不完整的紀錄從解析中丟掉、卻留在檔案裡。

Two things found while fixing, recorded in plan.md: the first fix covered only
two of the four verbs, and honouring `--truncate-partial` on the append path
created a fresh instance of the same defect class.

日期：2026-08-19。來源：README-only 盲測第 36 與第 37 回合。**下列每一條都由本 session
親手重現過**，指令與輸出照抄在下面。

**共同特徵與 2026-08-16 那六條相同：全部在 `rc=0` 下靜默發生。** 而 W 更進一步——它的
稽核紀錄會主動說出一件與事實不符的事。

| # | 回合 | 缺陷 | 類別 | 斷言 |
|---|---|---|---|---|
| Z | 36 | 索引宣稱了一個沒有任何東西推導過的性質；`--verify-index` 為它背書 | **程式** | T79a–T79m |
| AA | 37 | `-si`/`-so` 留住整條串流；而斷言它的 T9 量的是地板 | **程式＋測試** | T9a–T9c |
| W | 37 | `-update` 寫進 `:enc:` 欄 → 整欄永久無法解密，且 log 說 `<redacted>` | **程式（安全相關）** | T90a–T90m |
| X | 37 | `-append --in-place` 不驗證既有檔案，`-append -o` 會驗證 | **程式** | T91a–T91m |
| Y | 37 | EOF 前未閉合的引號：`-append --in-place` 把新紀錄吞進那個欄位 | **程式** | T91c–T91d |

**Z 與 AA 是補記的**（見本檔開頭的規則）。它們當時被直接修掉並只寫進 `plan/plan.md`，
而依這個檔案的規則，它們本來應該在第 36、37 回合當下就落在這裡。

---

## Z. 索引宣稱了一個沒有任何東西推導過的性質（第 36 回合，2026-08-19 修正）

**嚴重度：錯的紀錄號，rc=0，而文件指名用來排除這件事的工具說「index OK」。**
**補記**：當時直接修掉並只寫進 `plan/plan.md`。

索引檔頭帶著 `no_embedded_newlines`，平行搜尋路徑用它斷定「一行就是一筆」。設定它的呼叫點
有三個，其中兩個傳的是常數——一個寫 `spansLines: false`，另一個寫
`rec.line != r.line || false`，而 `r` 是只改了 `number` 的 `rec`，那個比較永遠不可能為真。
**於是 `--build-index` 寫出的每一份索引都宣稱自己有這個性質。**

重現不需要竄改，也不需要特殊檔案——一份引號內含散文的合法 CSV 就夠了：

```sh
python3 -c "
with open('honest.csv','w') as f:
    f.write('id,pkg,note\n')
    for i in range(1,300001):
        v='needle' if i==150000 else 'p%06d'%i
        if i==1000: f.write('%d,%s,\"a note that genuinely\nspans two lines\"\n'%(i,v))
        else:       f.write('%d,%s,\"prose, with a comma %d\"\n'%(i,v,i))
"
csv2 --build-index -i honest.csv       # index built
csv2 --verify-index -i honest.csv      # index OK               rc=0
csv2 -contains needle -i honest.csv    # 150001:2  （宣稱 300001 筆）  rc=0
CSV2_PARALLEL_MIN_BYTES=99999999 csv2 -contains needle -i honest.csv   # 150000:2
python3 -c "import csv;r=csv.reader(open('honest.csv',newline=''));next(r);print(sum(1 for _ in r))"
# 300000                                ← 基準真相
```

**`--verify-index` 漏掉它的原因值得留著**：它檢查格點偏移量與紀錄筆數，而這兩者在這個失敗下
**都完好無損**——在引號欄位裡放一個換行，不會移動任何一筆的起始位元組，也不會改變筆數。變的
只是檔頭裡那個沒有任何東西重新推導過的宣稱，而它恰好就是快路徑真正取用的那一個。

`--no-index` 也不是逃生口：它確實不「寫」sidecar，但平行資格檢查仍然載入了一份，而且從來
沒看過 `o.noIndex`。

**修法**：三個呼叫點由同一個函式回答；`--verify-index` 重新推導那個旗標（只對危險的方向
失敗）；`--no-index` 在該處被遵守；`INDEX_VERSION` 推進到 3，因為磁碟上的 v2 sidecar 帶著
錯誤旗標，而它們的檢查碼、戳記、偏移量全是對的——**只有版本抓得到**。
另外把「索引已記錄跨行」與「沒有索引」兩種拒絕理由分開，因為對前者叫人去 `--build-index`
是無效的建議。詳見 `plan/plan.md`。

---

## AA. `-si`/`-so` 留住整條串流，而斷言它的測試量的是地板（第 37 回合，2026-08-19 修正）

**嚴重度：README 承諾「不整檔緩衝」，而大於記憶體的輸入會讓行程被 OOM 殺掉。**
**補記**：當時直接修掉並只寫進 `plan/plan.md`。

```sh
# 修正前，輸出為零位元組的搜尋
404 MB 進 stdin  →  peak RSS 415 MB   （比值 1.028）
```

兩個獨立的原因，而只有一個在「比大小」時看得見：

1. **輸入端**：`ByteSource.next()` 以 64 KiB 呼叫 `FileHandle.readData`，而讀取迴圈裡沒有
   任何 autoreleasepool。那些 Foundation 物件累積到行程結束，RSS 正比於讀進來的位元組數。
   （**macOS 專屬**——Linux 的 Foundation 沒有 pool、以 ARC 管理 `Data`。）
2. **輸出端**：`emitRecord` 每一筆都**無條件建構**一行 TRACE 訊息，而 `Logger.log` 自己也是
   先組出時間戳與整行、之後才判斷層級。預設門檻是 WARN，因此每筆付兩次字串建構、一個字都
   不會被印出來。

**認出第二項的量測**——同樣的位元組量、二十分之一的紀錄數：

| 輸入 | 紀錄數 | peak RSS |
|---|---|---|
| 79.6 MB | 2,000,002 | 123 MB |
| 90.3 MB | 100,002 | 15.9 MB |

**這一條同時是一個測試缺陷。** T9 全程通過：它的斷言是 `r_big < r_small * 2`，fixture 是
77 KB 與 3.3 MB，而行程與 Foundation 的地板就有 9 MB——一個保留每個位元組的實作在大 fixture
上是 17.7 MB，**仍然小於 9.4 MB 的兩倍，餘裕 6%**。那不是門檻太鬆，是量測被地板淹沒。

**修法**：`Platform.drainingPool`（Darwin 用 pool、其他平台直接執行——寫在 `Platform.swift`，
因為 `autoreleasepool` 在 Linux 的 Swift 上不存在，第一版寫在呼叫點旁邊導致 guest 建置失敗）；
`Logger.log` 的 `message` 改為 `@autoclosure` 且層級判斷排在最前。T9 補上 T9b（兩條大小相差
一倍的串流互相比較，地板抵銷）與 T9c（等位元組、二十分之一紀錄數）。修正後 79／90／181 MB、
10 萬到 400 萬筆，peak RSS 全部是 9.5 MB。

---

## W. `-update` 寫進 `:enc:` 欄位 → 整欄永久無法解密，且 log 說 `<redacted>`

**嚴重度：資料永久遺失，且稽核紀錄具誤導性。** 這是本檔案中最嚴重的一條。

```zsh
head -c 32 /dev/urandom > k.bin
printf 'pkg,ver,secret\nbusybox,1.37.0,s1\nzlib,1.3.2,s2\nzstd,1.5.7,s3\n' > p.csv
csv2 -encrypt secret -keyfile k.bin -i p.csv -o prot.csv -t
# 標頭：pkg,ver,secret:enc:693c4537:d1KibM4UEel69jnnRKOt4g==

csv2 -update 1:secret "newpass" -i prot.csv --in-place -log audit.log
# rc=0
```

檔案現在是：

```
pkg,ver,secret:enc:693c4537:d1KibM4UEel69jnnRKOt4g==
busybox,1.37.0,newpass          ← 明文，躺在一個標記為加密的欄位裡
zlib,1.3.2,g0ineTAQuecnoDuZHm8d/9GvQ6sIm++xk0XWRIps
zstd,1.5.7,Zp8pYnnvKTE35VANU4Fcf69Ebu/fM2A4odrSJC8l
```

```zsh
csv2 -decrypt all -keyfile k.bin -i prot.csv -o back.csv -t
# csv2: record 1, column secret: not a valid encrypted cell
# rc=1
```

**受害的不只是被改的那一筆。** 第 2、3 筆從來沒有被碰過，它們的密文完好無損，但解密在第 1
筆就停住，於是整欄都取不回來。

而這件事在稽核紀錄裡看起來是這樣：

```
INFO  update 1:secret: <redacted> -> <redacted>
```

**遮蔽在此變成了掩蓋。** 遮蔽的規則是「依檔案的宣告」（見上方 2026-08-18 那一條的修法），
而這裡檔案宣告該欄是加密的——所以寫進去的那個**明文**被當成機密遮蔽掉了。日後讀這行 log
的人，會以為那裡發生的是一次正常的加密欄位更新。

`:hmac:` / `:hash` 欄位同樣接受 `-update`，rc=0，明文就留在那裡，而雜湊欄位**連一個會失敗的
驗證都沒有**，因此永遠不會有任何東西發現它。

**修法（已實作）**：四個會寫入原始值的動詞——`-update`、`-delete -cell`、`-insert`、
`-append`——對「檔案宣告為已轉換」的欄位一律拒絕。單格與整列是兩個不同的拒絕，訊息不同；
加密與雜湊的後果不同，訊息與出路也不同（對雜湊欄位說「先解開再改」是做不到的事）。
`-append --in-place` 在 `runAppendFast` 內另有一處守衛，因為它不經過 `runEdit`。
「同一次執行裡轉換並編輯」仍然允許——被加密的就是那個新值。這與 `-decrypt`
「在標記層拒絕、絕不拖到密碼演算法」是同一條原則的另一半。

---

## X. `-append --in-place` 不驗證既有檔案，`-append -o` 會驗證

**嚴重度：產生一個 csv2 自己讀不了的檔案，rc=0。**

```zsh
printf 'pkg,ver,note\nbusybox,1.37.0,core\nzlib,1.3' > b6.csv   # 最後一筆只有 2 欄、無結尾換行
csv2 -append 'zstd,1.5.7,compression' -i b6.csv --in-place
# rc=0

csv2 -r -t -i b6.csv
# csv2: record 2 (line 3) has 2 fields but the header has 3
# rc=1
```

**同一份輸入，換成 `-o` 就被正確拒絕**：

```zsh
csv2 -append 'zstd,1.5.7,compression' -i c6.csv -o c6out.csv
# csv2: record 2 (line 3) has 2 fields but the header has 3
# rc=1
```

同一個動詞、同一份資料、相反的結果，而兩者的差別在 README 裡只是一個 O(1) 的括號註記。
`runAppendFast` 只在格式是 `.csv2` 時呼叫 `checkTornAppend`；`.csv` 缺少結尾換行被視為
「只是不整齊」，而**一筆欄數不足的結尾紀錄根本沒有被檢查**。

**這正是 README「Why this exists」描述的那個事故**——「成功執行、印出改了什麼的清單」——
在這支為了防止它而寫的工具內部重現。

**修法（已實作，且與當初的方向不同）**：原本設想的是「從檔尾讀回一段有界的位元組」。
**那不成立**——讀回一段視窗、解析最後一個換行之後的部分，分不出「半筆」與「一筆含內嵌換行的
完整紀錄」，兩者看起來都是碎片，而答案取決於該紀錄開頭處的引號狀態，那只有從檔案前面解析
才知道。實際做法是：檔案**未以換行結尾時**才完整解析一次。那是唯一「結尾可能只寫了一半」的
狀態，因此正常結尾的檔案仍然是 O(1)，由 T91h 以「那行 O(n) 的 debug 訊息不出現」來斷言。

---

## Y. EOF 前未閉合的引號：`-append --in-place` 把新紀錄吞進那個欄位裡

**嚴重度：追加靜默地沒有發生。**

```zsh
printf 'pkg,ver,note\nbusybox,1.37.0,core\nzlib,1.3.2,"unterminated prose' > e6.csv
csv2 -append 'zstd,1.5.7,compression' -i e6.csv --in-place
# rc=0
```

新的那一筆現在位於那個沒有收尾的引號欄位**內部**——它不是一筆紀錄。讀取時：

```zsh
csv2 -r -t -i e6.csv
# csv2: record 3: the input ends inside a quoted field -- the closing quote is missing.
```

與 X 同一個根本原因（快路徑不驗證），但後果不同：X 產生一個壞檔案，Y 讓一次成功回報的
寫入**實際上沒有發生**。

---

## 附帶：`--truncate-partial` 只做了一半

不是新缺陷，是對既有描述的更正。README 寫的是「丟棄結尾不完整的紀錄」。實測：

| 結尾的樣子 | `--truncate-partial` |
|---|---|
| 未閉合的引號 | **有效**，丟棄該筆，rc=0 |
| 欄數不足的紀錄 | **完全無作用**，訊息與 rc 皆與不給時相同 |

**已定案（2026-08-19）：不擴充這個旗標，改為把文件寫準。** 欄數不足的結尾紀錄「照它所寫的
內容是完整的，只是錯的」——把它歸類為「不完整」，等於讓一個明確的旗標去猜使用者的意圖。
README 現在寫明它丟棄的是「因未閉合引號而在 EOF 處未完成的那一筆」，而欄數不足兩種情況下
都是硬錯誤。另外，`--truncate-partial` 搭配 `-append` 現在會被**拒絕**：追加只會加上位元組，
它移除不了那筆不完整的紀錄，接受它只會讓檔案同時保留半筆、並在其後多出一筆完整的。

（順帶更正一項舊的記載：全域 `CLAUDE.md` 的已知缺陷表說 `--truncate-partial` 完全無作用，
以及 `--include-headers` 的 `0a`／`0b` 未實作。兩者現在都不對——前者對未閉合引號有效，
後者實測輸出 `0a:4` 與 `0b:4`。）

---

# 第 38 回合（2026-08-19）—— 七條，全部親手重現（2026-08-20 逐條複測，全部已解決）
# Round 38 (2026-08-19) -- seven, all reproduced by hand (all resolved, re-measured 2026-08-20)

**這一回合的盲測仍然不是盲的，而原因值得記下來。** 缺陷表已經從兩個 `CLAUDE.md` 移除並提交，
但受測 agent 仍然逐字引用了它——因為**派出它的那個 session 在啟動時就把那些檔案讀進 context
了**，subagent 繼承的是 context，不是磁碟。全域 `CLAUDE.md` 自己就寫著這件事：「已經在執行中的
session 不會看到這一頁」。

**因此：移除缺陷表只對「新開的 session」有效。要跑一次真正的盲測，必須從一個新 session 派出。**
該回合的 agent 自行重測並推翻了那五條全部，所以下列發現仍然有效；但這個限制本身要記住。

Removing the tables only helps sessions started afterwards: a subagent inherits
its parent's context, not the disk. A genuinely blind round has to be launched
from a fresh session.

| # | 缺陷 | 類別 |
|---|---|---|
| BB | `-log` 在 40 字元截斷新舊值，而 README 寫「完整記錄」 | **程式＋文件（稽核相關）**  — **已修 T92a–T92n** |
| CC | 儲存格層級的錯誤位址是「物理行號」卻標著 `record N`，餵不回 `-get`／`-update` | **程式**  — **已修 T93a–T93h** |
| DD | `-debug=trace` 只回報「被輸出的」紀錄；被排除的一行都沒有 | **程式＋文件**  — **已修 T94a–T94h** |
| EE | 平行路徑不印 `metrics:` 行，而 README 說 `-debug` 包含它 | **程式＋文件**  — **已修 T95a–T95f** |
| FF | README 教的 `-contains` → `-update` 組合會靜默雙重跳脫 | **文件（後果是資料損壞）**  — **已修（文件）T96a–T96e** |
| GG | 名為 `.csv2` 但只有一列標頭的檔案，rc=0 讀出時吞掉一筆；`--json` 的 meta 只是覆述副檔名 | **文件＋缺少能力**  — **已定案並修（文件）T97a–T97g** |
| HH | 中文 README 有兩段被截斷的句子；英文 `-encrypt` 區塊有一句重複 | 文件  — **已修** |
| II | `-update` 把命令列上的非 UTF-8 位元組靜默換成 U+FFFD | **程式（違反核心承諾）**  — **已定案並修 T98a–T98k** |
| JJ | log 的值沒有跳脫，含換行的值可以偽造出一整筆 log 紀錄 | **程式（稽核相關）**  — **已修 T92d–T92h** |

**HH 在第 36 回合就被回報過，我當時沒有修。** 那正是「先寫進這個檔案再修」這條規則要防止的
——一個沒有被寫下來的發現，會在下一輪被重新發現，而中間那段時間它一直是錯的。

---

## BB. `-log` 在 40 字元截斷，而 README 說「完整記錄」

**嚴重度：稽核軌跡不完整，而 rc=0、log 有寫、看起來一切正常。**

README 第 428 行：

> | old and new values in an **ordinary** column | in full; that is the point of an audit trail |

實測：

```sh
python3 -c "print('id,note'); print('1,\"%s\"'%('A'*300))" > lt.csv
csv2 -update 1:note "$(python3 -c 'print("Z"*300)')" -i lt.csv --in-place -log lt.log
grep -o 'update 1:note.*' lt.log
# update 1:note: "AAAA…（40 個）…[+260 more chars]" -> "ZZZZ…（40 個）…[+260 more chars]"
```

兩側都在**第 40 個字元**截斷。`TARGET_PACKAGES.csv` 的 `status_notes`——**這個專案存在的理由
就是那一欄被改壞**——典型長度遠超過 40，因此對那一欄而言，log 保留不下任何可用的舊值。

**已定案並修正（2026-08-19）：不截斷。** 使用者裁決「不應截斷」，理由與這個檔案的存在理由
相同——一份會安靜丟掉資料的稽核軌跡不算稽核軌跡。無界，而超過 **1 MiB** 時發一行 `WARN`
指名大小、並說明 log 仍會完整保留它（否則那個警告會被讀成拒絕）。

**修的順序不能反：先修 JJ 的跳脫，再解除這裡的上限。** 理由見 JJ。
由 T92a–T92n 斷言；詳見 `plan/plan.md`「稽核軌跡不得丟資料」。

---

## CC. 儲存格層級的錯誤位址是物理行號，卻標著 `record N`（已修，複測 2026-08-20）

**嚴重度：錯誤訊息裡的位址餵不回這支工具，而「位址可以組合」正是它的賣點。**

README 第 249 行：「`N` counts **records, not lines** throughout」。

```sh
printf 'id,val\n編號,值\n1,ok\n2,bad\\qvalue\n' > esc.csv2   # 壞掉的是「資料第 2 筆」
csv2 -r -t -i esc.csv2
# csv2: record 4, field 2: undefined escape sequence \q          ← 4 是物理行號
```

把那個位址拿回來用：

```sh
csv2 -get 4:2 -i fixed.csv2     # csv2: -get: no such record; the file has 2 records   rc=1
csv2 -get 2:2 -i fixed.csv2     # THEBAD                                               rc=0
```

**偏移量恰好等於標頭列數**，因此那是行號。同一支工具的**紀錄層級**錯誤則是對的
（`record 1 (line 3)`，兩個數字都給）。也就是說錯誤通道裡並存兩套編號，而 README 的範例
（`record 3, field 2: undefined escape sequence \q`）示範的正是壞掉的那一套。

---

## DD. `-debug=trace` 只回報「被輸出的」紀錄（已修，複測 2026-08-20）

**嚴重度：無法回答「為什麼第 N 筆不在我的輸出裡」，而那正是 README 說它要回答的問題。**

README 第 237 行：`-debug=trace  one level lower: every record's selection decision`。

```sh
printf 'pkg,ver\nzlib,1\nzstd,2\nbusybox,3\n' > t.csv
csv2 -contains zlib --filter -i t.csv -debug=trace 2>&1 >/dev/null | grep TRACE
# TRACE select: record 1 line 2 emitted, matched fields [1]
# （第 2、3 筆一行都沒有）
```

**這與本專案自己的原則相矛盾**，而那條原則就寫在 README 的平行路徑那一段：「只回報有趣的
那個情況，會讓沉默變得有歧義」。這裡「讀過但被排除」與「根本沒讀到」（例如 `-mid` 提前停止）
產生**完全相同的證據**：沒有任何一行。

---

## EE. 平行路徑不印 `metrics:` 行（已修，複測 2026-08-20）

**嚴重度：`peak_rss_bytes` 恰好在「你會想量它」的那種執行上取不到。**

README 第 236 行：`-debug  diagnostics to stderr, including a metrics: line`。

```sh
CSV2_PARALLEL_MIN_BYTES=1000 csv2 -contains pkg299999 -i big.csv2 -debug 2>&1 >/dev/null
# DEBUG parallel: 2 chunks, 10 workers, chunk 4194304 bytes
# DEBUG parallel: 300000 records, 1 matched
# （沒有 metrics: 行）

CSV2_PARALLEL_MIN_BYTES=999999999 csv2 -contains … -debug 2>&1 >/dev/null
# DEBUG single-threaded: …
# DEBUG metrics: read_bytes=… file_bytes=… peak_rss_bytes=…      ← 單執行緒有
```

---

## FF. README 教的 `-contains` → `-update` 組合會靜默雙重跳脫（已由文件解決並由 T96 斷言，複測 2026-08-20）

**嚴重度：對「含換行／TAB／CR／反斜線」的值——也就是這支工具存在的理由——資料被靜默改壞，rc=0。**

```sh
printf 'id,val\n編號,值\n1,X\\nY\\\\Z\n' > u.csv2
csv2 -get 1:2 -i u.csv2 | od -c
# X  \n   Y   \   Z                     ← 儲存的原始位元組

csv2 -contains X -i u.csv2 | cut -f3
# X\nY\\Z                               ← 報告為了「一行一筆」而跳脫（T53 的決定，正確）

V=$(csv2 -contains X -i u.csv2 | cut -f3)
csv2 -update 1:2 "$V" -i u3.csv2 --in-place    # rc=0
csv2 -get 1:2 -i u3.csv2 | od -c
# X   \   n   Y   \   \   Z             ← 跳脫被當成字面，值被改壞
```

**能組合的是「位址」，不是報告裡的那個「值」。** 正確的寫法已經存在——`-contains` 找到位址、
`-get r:c` 取回原始值、`-update` 寫回——但 README 沒有說，而它把 `-contains` → `-update`
當作「尋找與編輯如何組合」的核心示範。

---

## GG. 檔名可以對格式說謊，而讀取信任檔名（已定案並由 T97a–T97g 斷言，複測 2026-08-20）

**嚴重度：靜默少一筆，rc=0。**

```sh
printf 'pkg,ver,note\nzlib,1.3.2,first\nzstd,1.5.7,second\n' > missing2nd.csv2   # 2 筆資料
csv2 -r --json -i missing2nd.csv2
# {"meta":{"format":"csv2","headers":2,"fields":3}}
# {"record":1,"line":3,"fields":{"pkg":"zstd",…}}
# {"meta":{"records":1,"matched":0}}                ← 只有 1 筆；zlib 被當成第二列標頭吃掉
```

**副檔名宣告格式是設計，不是缺陷**——README 對此有完整的論證。有問題的是它接著說的那句：

> That first line exists precisely so a caller can assert what it is reading（README:327）

**meta 行做不到那件事。** 它印的 `"headers":2` 是「副檔名說了什麼」的覆述，不是對檔案的觀察，
因此任何 `.csv2` 檔案都會得到 `headers:2`，包括這一份。呼叫端拿它斷言，等於拿檔名斷言檔名。

同源的另一半：`-si --headers 1 -so > out.csv2` 會繞過那條轉檔拒絕，以 rc=0 產生一個名為
`.csv2` 的 CSV。值裡有換行時讀回來會**大聲失敗**（正確）；沒有換行時就退化成上面那種靜默少一筆。
README 對 `-md` 明確警告過這條 shell 重導路線，對 CSV 沒有。

**已定案（2026-08-19）：不加偵測，改把文件寫準。** 「一列標題」與「一列資料」在形狀上並無
分別，因此任何偵測器都是猜測——而「由副檔名宣告、絕不偵測」的存在，正是為了把猜測擋在外面。
不對稱維持不變：**寫出**這樣的檔案被拒絕，**讀取**不被拒絕。

README 現在說明 meta 行裡哪些欄位是「數出來的」（`fields`、`records`）、哪些只是「檔名在說話」
（`format`、`headers`），並給出檢查一份「不是你產生的檔案」的做法：`csv2 -head 1 -t`——
兩列標頭加第一筆，第二列裡是標題還是資料，一眼就看得出來。由 T97a–T97g 斷言。

---

## HH. 中文 README 的兩段壞句，與英文的一句重複（已修，複測 2026-08-20）

`README.zh-TW.md` `-encrypt` 條目：

> `-encrypt` 與選取旗標併用原本會在 rc=0 下 標頭一律寫出，給不給 -t 都一樣，搭配選取時亦然。

這是一段缺陷註記被接進功能說明裡的殘骸，中文讀者從這句話得不到任何資訊。

`README.zh-TW.md` `--in-place` 段落：

> 它本來可以從「`--in-place`……以暫存檔加 rename」由 T28c 斷言。

一個中段被刪掉的句子。英文對應處是乾淨的：「Asserted by T28c.」

英文 `-encrypt` 區塊（README:202–206）自身也有問題：**同一段裡把「不論給不給 `-t`，標頭一律
寫出」講了兩次**。在一段與安全有關的說明裡重複，會讓讀者懷疑自己讀錯，而不是更確定——第 37
回合的讀者就明說他因此改為「防禦性地加上 `-t`」。

---

## II. `-update` 把命令列上的非 UTF-8 位元組靜默換成 U+FFFD（已修，複測 2026-08-20）

**嚴重度：靜默替代，rc=0——而「不做這個替代」是本專案的核心承諾之一。**

```sh
printf 'id,note\n1,ok\n' > nu2.csv
csv2 -update 1:note "$(python3 -c 'import sys; sys.stdout.buffer.write(b"A\xffB")')" \
     -i nu2.csv --in-place
csv2 -get 1:note -i nu2.csv | od -c
# A  ef bf bd  B          ← 存進去的是 U+FFFD，不是 0xFF
```

T8 斷言「非 UTF-8 位元組 round-trip 不被換成 U+FFFD」，而它測的是**讀取**路徑（檔案進、檔案出）。
**寫入路徑上、值來自命令列時，那個保證不成立**：Swift 的 `CommandLine.arguments` 以 UTF-8
解碼 argv 並用替代字元補洞，因此那些位元組在抵達 csv2 自己的程式碼之前就已經沒了。

不是不可修——`CommandLine.unsafeArgv` 拿得到原始位元組——但那是一個決定，不是一行修正：
要嘛保留原始位元組，要嘛在偵測到無效 UTF-8 時拒絕。**目前是第三種：安靜地改掉它。**

由本 session 在調查 BB 的後果時發現，不是盲測 agent 找到的。

---

## JJ. log 的值沒有跳脫：含換行的值可以偽造一整筆紀錄（2026-08-19，調查 BB 時發現）

**嚴重度：稽核紀錄可被它所記錄的資料偽造，rc=0。**

`Logger.redact()` 把值加上引號後直接寫進 log，**沒有經過任何跳脫**。log 是一行一筆的格式，
因此值裡的一個換行就會產生新的一行——而新的那一行的內容完全由值決定：

```sh
printf 'id,note\n1,"harmless"\n' > inj2.csv
csv2 -update 1:note "$(printf 'x"\n2020-01-01T00:00:00+00:00 INFO  nothing happened')" \
     -i inj2.csv --in-place -log inj2.log
cat inj2.log
# …INFO  update 1:note: "harmless" -> "x"
# 2020-01-01T00:00:00+00:00 INFO  nothi…[+11 more chars]"      ← 偽造的紀錄，時間戳由攻擊者選
# …INFO  wrote 1 records, 2 fields, atomic rename OK
```

**40 字元的截斷（BB）沒有擋住這件事，只是把偽造的那一行剪短。** 兩者的關係很重要：
**若只把 BB 的上限移除而不先修 JJ，偽造會從「被剪斷的」變成「完整且可信的」。**

因此修的順序是固定的：**先跳脫，再移除上限。** `reportEscape()` 已經存在，而且正好處理
`\`、TAB、`\n`、`\r` 四個字元——那正是「一筆紀錄一行」所需要的全部。

**已修（2026-08-19）**，與 BB 一起，順序如上。由 T92d–T92h 斷言：含換行的值不會多出一行、
沒有任何一行以那個值試圖偽造的時間戳開頭，而那段文字本身仍然被記錄下來——經過跳脫，
留在它自己那一行裡。

由本 session 在調查 BB 的後果時發現，不是盲測 agent 找到的。

---

# 第一次 Windows 建置（2026-08-19）/ First Windows build (2026-08-19)

`Platform.swift` 的開頭自 2026-08-16 起就寫著：Windows 分支「**已寫出，但從未被編譯或執行過**。
它是移植的起點，不是受支援的平台；在 Windows 上跑出與另外兩者相同的數字之前，本 repo 任何
地方都不該宣稱相反的事。」

2026-08-19 第一次真的去編它，經由 multissh 連到 `MINGW64_NT-10.0-26200`（Swift 6.3.3，
`x86_64-unknown-windows-msvc`）。

| # | 缺陷 | 類別 |
|---|---|---|
| KK | Windows 分支編不過：`GetProcessMemoryInfo` 不在 scope | **程式（平台）**  — **已修** |

## KK. `GetProcessMemoryInfo` 在 Swift 的 WinSDK 裡找不到

```
src\Platform.swift:298:15: error: cannot find 'GetProcessMemoryInfo' in scope
```

**整份原始碼只有這一個錯誤。** 其餘每一行——包含 `PROCESS_MEMORY_COUNTERS` 這個型別本身、
`MoveFileExW`、以及所有 `#if canImport(ucrt)` 分支——都編得過。

原因不是 API 不存在，而是**它不在 Swift 的 WinSDK 模組所匯出的那一組裡**。`GetProcessMemoryInfo`
宣告在 `psapi.h` 並由 `psapi.dll` 匯出；Windows 7 起 kernel32 另外匯出了功能等價的
`K32GetProcessMemoryInfo`，而那一個 Swift 看得見。在該機器上實測：

```swift
import WinSDK
var c = PROCESS_MEMORY_COUNTERS()
c.cb = DWORD(MemoryLayout<PROCESS_MEMORY_COUNTERS>.size)
K32GetProcessMemoryInfo(GetCurrentProcess(), &c, c.cb)   // true
// c.PeakWorkingSetSize == 9129984
```

**這一條之所以值得記在這裡，是因為它證明了那段狀態註記是誠實的。** 那個分支寫了三天，
看起來完全合理，而它一行都沒有編過——只有真的去編，才知道差在哪裡。

## 首次 Windows 執行：17 條失敗，以及它們真正的形狀

修掉 KK 之後 `csv2.exe` 建了起來並跑得動。第一次跑完整套件時有 **17 條失敗**，而它們分成
四群——其中只有一群是 csv2 自己的缺陷。

（此處刻意不寫通過的數量：那個數字每次提交都會變，而 T69 正是為了阻止它被寫進文件而存在。
它剛好在這一段初稿裡抓到了我。）

| # | 症狀 | 真正的原因 | 類別 |
|---|---|---|---|
| LL | `--in-place` 與 `-o` 全部以 `Windows error 5` 失敗 | rename 發生在輸入仍開著的時候 | **程式（平台）**  — **已修** |
| — | T58a/T58b 路徑比對不符 | MSYS2 自動把 POSIX 路徑轉成 Windows 形式 | 測試可攜性 |
| — | T61a/T61c 串流讀到 0 bytes | MSYS 的 FIFO 對原生 Windows 程式不存在 | 測試可攜性 |
| — | T98a–T98g 不拒絕非 UTF-8 參數 | Windows 命令列是 UTF-16，原始位元組看不到 | **平台限制** |

## LL. rename 覆蓋一個「還開著」的檔案，在 Windows 上是 ACCESS_DENIED

```
csv2: cannot rename .../.dc_ip.csv2.csv2tmp.2888 onto .../dc_ip.csv2: Windows error 5
```

`runSelect` 與 `runEdit` 都寫著 `defer { plan.source.close() }`——**而 defer 在函式回傳時才執行**，
那是在 `sink.close()` 完成 rename「之後」。POSIX 允許 rename 覆蓋一個仍被開著的檔案，
**Windows 不允許**。

**這個順序在 macOS 與 Linux 上跑了好幾個月，因為那兩個平台確實不在乎。** 一個平台不在乎的
順序錯誤，在另一個平台上是每一次寫入都失敗。修法是在 rename 之前顯式關閉輸入；defer 保留
作為雙保險（`ByteSource.close` 可安全地被呼叫兩次）。

**單這一條就佔了 17 條失敗中的 10 條。** 修掉後剩下 11 條，而那 11 條沒有一條是 csv2 的缺陷。

## 那三群不是 csv2 的缺陷，但必須被說明

**T58a/T58b**：測試以 `sed "s|$TMP/rm.csv2|vs-sqlite.csv2|"` 正規化訊息裡的路徑。MSYS2 在
呼叫原生 Windows 程式時會自動把 POSIX 路徑轉成 Windows 形式，於是 csv2 印出的是
`C:/Users/...`，而 sed 拿著 POSIX 形式去比對。**修法是讓正規化不依賴路徑形式**——那在每個
平台上都更好。

**T61a/T61c**：測試以 `mkfifo` 建一個具名管線，讓 MSYS 的 shell 餵給原生 Windows 的
`csv2.exe`。**那個 FIFO 對原生程式不存在**，所以什麼都沒送到。這不是串流壞了——串流的性質
由 T9（RSS 上界）在四個平台上斷言。這一條在 Windows 上 SKIP，並說明理由。

**T98a–T98g**：Windows 的命令列是 UTF-16。無效的 UTF-8 位元組在行程啟動之前就已經被
shell／CRT 轉換掉，因此 `CommandLine.unsafeArgv` 裡永遠不會出現它——**csv2 沒有東西可以檢查**。
那個保證在 POSIX 上成立、在 Windows 上無法提供，而**說出這件事比假裝它成立好**。這一條在
Windows 上 SKIP 並說明；README 會標明該保證的適用範圍。

## 結果：四個平台

| 目標 | Triple | 結果 |
|---|---|---|
| macOS | arm64-apple-darwin | 0 失敗、1 略過 |
| Linux guest（QEMU） | aarch64-unknown-linux-gnu | 0 失敗、1 略過 |
| WSL2 | x86_64-unknown-linux-gnu | 0 失敗、1 略過 |
| Windows | x86_64-unknown-windows-msvc | 0 失敗、4 略過 |

Windows 的四個略過各自在略過處指名理由：T47（比對兩個平台，無法從其中之一內部執行）、
T61a／T61c（MSYS 的 FIFO 對原生程式不存在）、T98a–T98g（UTF-16 命令列沒有原始位元組可查）。

**這次驗證的價值不在「多了兩個平台」，而在它證明了兩件本來只能用猜的事**：`Platform.swift`
那段「從未被編譯或執行過」的狀態註記是誠實的（第一次編譯恰好兩個錯誤），以及一個
「在兩個平台上無關緊要的順序」——rename 之前有沒有關掉輸入——在第三個平台上是每一次寫入
都失敗。**那個順序錯誤在 macOS 與 Linux 上存在了好幾個月，而那兩個平台永遠不會說。**

---

# 節點升級暴露的兩條（2026-08-20）/ Two found by the node upgrade (2026-08-20)

`multissh` 的 `helper/upgrade_nodes_csv2.zsh` 會在每個節點上 clone、建置、執行 `install.zsh`，
再以 `command -v csv2` 確認可達。它在 Windows 上回報 `reachable: csv2 0.1.0`——**而那是另一個
執行檔**。

| # | 缺陷 | 類別 |
|---|---|---|
| MM | `install.zsh` 不認得 Windows 的安裝慣例，裝到一個不在 PATH 上的目錄 | **程式（安裝）**  — **已修** |
| NN | 安裝後的驗證以「版本字串」判定身分，而版本字串分不出同版號的兩個建置 | **程式（驗證）**  — **已修** |

## MM. Windows 上 `install.zsh` 裝到了 shell 找不到的地方

`target_dir()` 依序試 `$PREFIX`、`brew --prefix`、Linux 上的 `/usr/local/bin`，最後落到
`$HOME/.local/bin`。**Windows 沒有任何一條適用的分支**，於是它落到
`C:/Users/lowei/.local/bin`——而那不在 PATH 上。

該機器上既有的慣例是：執行檔放 `%LOCALAPPDATA%\csv2\csv2.exe`，由 scoop 的 shim
（`~/scoop/shims/csv2.shim`）指向它，而 `scoop/shims` 在 PATH 上。

```
scoop shim 指向  : C:\Users\lowei\AppData\Local\csv2\csv2.exe
install.zsh 寫到 : C:/Users/lowei/.local/bin/csv2      （與新建置 sha256 相同）
PATH 解析到      : shim → AppData 那一份，8/16 的舊檔
```

**`install.zsh` 本身沒有說謊。** 它印出警告說該目錄不在 PATH 上，並明說「已安裝，但**未以
名稱驗證**」。誤導的是升級腳本自己那行 `command -v csv2 && csv2 --version`——它找到舊的 shim
並回報成功。那一支屬於 multissh，不在此處修，但這裡記下它為什麼會被騙。

## NN. 「同一個版本號」不足以證明「同一個執行檔」

`install.zsh` 已經想到了這個風險，並且有一條專門的檢查：

```
if [[ $FOUND_VERSION != $BUILT_VERSION ]]; then
    die "a fresh shell runs a DIFFERENT csv2: ..."
```

**但它比對的是版本字串。** 兩個都是 `csv2 0.1.0`，於是「跑到的是不是同一個檔案」這個問題，
被一個「答不出這件事」的東西回答了。這與 T69 那些過期數字是同一族的問題，只是方向相反：
那裡的數字會過期，這裡的數字**永遠不會變**——而那正是它分不出東西的原因。

這一條在三個平台上都成立，只是 Windows 的 PATH 順序讓它現形。

---

# 第 39 回合（2026-08-20）—— 半份報告，以及一個關於盲測本身的量測
# Round 39 -- a partial report, and a measurement about blind testing itself

該回合的 agent 在第 4 項任務中途因 API 連線中斷而終止，接續後誠實地回報「完成 1–3、
第 4 項只跑了一個 setup 指令、5 與 6 未開始」，並且**沒有補完任何它沒有實際觀察到的東西**。
一份誠實的半份報告仍然找到四條。

## 最重要的結果不是缺陷，是那個污染量測

我在 prompt 最前面要求它先回答：在跑任何指令之前，它的 context 裡有沒有那張缺陷表。

**它逐字引用了那張表，兩個檔案都引到**——而那張表**已經從磁碟移除並提交**：

```
磁碟現況：global CLAUDE.md    0 筆匹配
          project CLAUDE.md   0 筆匹配
agent 收到：兩份的完整五列表，逐字
```

**因此「回合必須從全新 session 派出」不再是推論，是量出來的。** subagent 收到的是**母 session
啟動時**的 CLAUDE.md 快照，而不是磁碟上的內容。從一個已經在跑的 session 派出的盲測，會被
餵進該 session 啟動當下的所有指令檔——**包括那些之後才被刪掉的東西**。

該 agent 自己指出了這件事最要命的地方：**第 4 項任務（金鑰指紋不符）正是那張表最會污染的
一項**，因為表上有一列就是關於 `-encrypt` 丟失 `:enc` marker。它拒絕在那個狀態下給出結論。

| # | 缺陷 | 類別 |
|---|---|---|
| OO | README 否認 `-contains` 會截斷，而它會 | **文件（且它建議的 `\| cut -f3` 因此交出被截斷的值）**  — **已修** |
| PP | 狀態表把 `install.zsh` 列在「Does not yet」，而下方整段在描述它的行為 | 文件  — **已修** |
| QQ | 「錯誤裡的紀錄號是可以拿來用的位址」——對它所舉的那個**解析錯誤**範例不成立 | 文件（**我今天寫的**）  — **已修** |
| RR | `-insert` 可重複、且索引指向輸入，README 從未提及；批次與逐次靜默分歧 | 文件  — **已修** |
| SS | `--physical` 的輸出樣貌從未展示；沒有「A1 → record:field」的反向查找 | 文件  — **已修** |

## OO. README 說那個 `…` 是排版加的，而它是 csv2 加的

README:290 —— 「the long values are cut short here with `…` for the page, **not by csv2**」

```sh
csv2 -contains "busybox ash cannot parse it" -i TARGET_PACKAGES.csv
# …relying on the #!/usr/bin/env zsh she…[+63 more chars]
```

**是 csv2 截的。** 而它截得很誠實——有 `[+63 more chars]` 標記，不是靜默——所以這是文件缺陷
不是程式缺陷。但那句話存在的唯一目的，就是要讀者不要擔心截斷，而它是假的。

**後果不只是一句話錯**：README 在「For many values at once」推薦
`csv2 -contains busybox -i pkgs.csv | cut -f3`，而那條管線對夠長的值會交出「被截斷、尾巴還
黏著 `[+N more chars]`」的東西——**而長的引號散文正是這支工具存在的理由**。

## PP. 「Does not yet」欄裡列著一個已經能用的東西

狀態表：`| RFC 4180 parsing… | shipping in the rootfs, install.zsh (phase 7) |`

而同一份 README 在下面幾行有一整段描述 `install.zsh` 在三個平台上各裝到哪裡。**兩者只能留
一個。** 那一段是 2026-08-20 加的，加的時候沒有回頭改狀態表——**新增文字沒有讓舊文字失效，
是這一天第二次發生**（第一次是 plan.md 第 7 階段那個「被沒有 Windows build 擋住」）。

## QQ. 那句話是我今天寫的，而它用錯了範例

CC 修好之後我在 README 加上：

> **The record number in an error is an address you can use.** Feed it straight back to `-get`
> or `-update`: a message reading `record 1 (line 3), field 2` means `csv2 -get 1:2`.

而我舉的那個訊息是**解析錯誤**：

```sh
csv2 -r -i bad.csv2      # csv2: record 1 (line 3), field 2: undefined escape sequence \q
csv2 -get 1:2 -i bad.csv2 # 同一個解析錯誤 —— 讀不了的檔案，任何動詞都動不了
```

**位址本身是對的**（它確實指到那一格），錯的是「可以直接餵回去」這個承諾用一個
「檔案根本讀不了」的情況當示範。照字面做的讀者會得出「工具壞了」的結論——而工具沒壞。

## RR. `-insert` 可以重複，而兩種寫法給出不同的檔案

```sh
# 批次：一次跑
csv2 -insert 2 A -insert 4 B -insert 5 C -i f.csv --in-place
# 1,r1 2,A 3,r2 4,r3 5,B 6,r4 7,C 8,r5

# 逐次：三次跑
csv2 -insert 2 A -i f.csv --in-place; csv2 -insert 4 B …; csv2 -insert 5 C …
# 1,r1 2,A 3,r2 4,B 5,C 6,r3 7,r4 8,r5
```

**相同參數、都是 rc=0、檔案不同。**

**程式是對的**：T27 早已定案「所有索引指向輸入，全部收集完一次套用」，批次那個語意就是那個
決定。**錯的是 README 只寫了單數的 `-insert N ROW`**——讀者無從知道它可以重複，也就無從知道
自己選了哪一種語意。該回合的 agent 因此把整個任務 3 當成試誤在做，還額外發現「同一個 N 的
多次插入保持命令列順序」與「`-insert` 與 `-append` 可以同時出現」，兩者同樣沒有記載。

順帶：`-insert 6` 在 5 筆的檔案上（批次）被拒絕，而逐次做到第三步時它是合法的——因為那時
檔案已經有 7 筆。同一組數字，分組方式不同就一個失敗一個成功。

## SS. `--physical` 印出來長什麼樣，從來沒有人寫過

`--a1` 有範例（`1:1 [A2]`），`--physical` 只有一句說明。兩者併用的實際輸出是
`13:6@L14 [F14]`，而那個 `@L` 記號要執行過才知道。

另外：bug 回報給的是 `F14`，而**沒有任何動詞能把 `F14` 變回 `13:6`**。`--a1` 只能為
「你已經靠內容找到的儲存格」加註座標——對「我只有座標」這個情境是循環的。換算規則從
`--a1` 那一段推導得出來，但 README 從未把它寫成規則。

---

# 第 40 回合（2026-08-20）—— 由一個真正的新 session 執行
# Round 40 -- run from a genuinely fresh session

**對照組成立。** 該 session 回報「沒有拿到任何缺陷表」——開新 session 確實關掉了第 39 回合
那個洩漏。但它同時指出**洩漏沒有全關**：`CLAUDE.md` 仍然把介面交給它（`csv2 -r -i`、
`-contains`、`-mid`、`-update … --in-place`、`--json`，以及若干行為宣稱）。那不是過期問題，
是那份檔案本來就該有的內容——它存在的目的就是叫 agent 用 csv2。

**所以：新 session 只修好「過期」那一半，修不好「盲測本來就不夠盲」那一半。**

| # | 缺陷 | 類別 |
|---|---|---|
| TT | `:enc:` 的指紋每次執行都不同，而 README 說指紋「identify which key」 | **文件（安全相關）**  — **已修** |
| UU | `-decrypt` 成功時不記錄金鑰指紋，而 README 的表承諾會記 | **程式（稽核相關）**  — **已修** |

## TT. 同一把金鑰，七個指紋

README:498 —— 「the keyfile **path**, and the key fingerprint | yes — they **identify which
key**, not what it is」

```sh
for i in 1 2 3; do csv2 -encrypt secret -keyfile kA.bin -i s.csv -o e$i.csv -t; head -1 e$i.csv; done
# pkg,secret:enc:d88cdbf1:...
# pkg,secret:enc:e16b394a:...
# pkg,secret:enc:869e54ce:...
```

**三次執行、同一把金鑰、三個指紋。** 它由金鑰**與 salt** 導出，而 salt 每次執行都不同。
對照 `-hash`：

```sh
for i in 1 2 3; do csv2 -hash secret -keyfile kA.bin ... ; done   # 三次都是 secret:hmac:9acc9081
csv2 -hash secret -keyfile kB.bin ...                             # 換金鑰才變：46eabf42
```

**`:hmac:` 是每把金鑰穩定的，`:enc:` 是每次執行都變的**，而 README 用同一句話描述兩者。

**這一條的後果不是理論的。** 該回合的 agent 明白寫下：他在第一次拒絕時把「keyB 的指紋是
81f52c56」記成了一個可以帶到下一個檔案的事實。**那不是關於 keyB 的事實。** 若他把它填進工單、
再拿去比對第二個加密檔，會對同一把金鑰得到不符，並據此判定「金鑰又換了」。

**機制本身是對的**：拒絕時做的是「同一個檔案內」的比較，而那個比較是有效的。錯的是描述——
它讓一個「檔案內有效」的東西看起來像「跨檔案可攜」。

**已定案（2026-08-20）：程式不動，改文件。** 程式碼給了答案：`fingerprint()` 取的是
**推導後金鑰**的 SHA-256 前四位元組，而 `-hash` 以固定 salt（`csv2-hash`）推導、`-encrypt`
每次抽新的 16 bytes salt 並存進標記。**因此那個指紋一直都在正確地識別「推導後的金鑰」**，
而加密的推導後金鑰依設計就是每個檔案一把——那正是解密能以存下的 salt 重新推導的原因。

錯的是那句描述：它用同一句話涵蓋兩種意思不同的指紋。兩份 README 現在分開說明，並明寫
「不要把 `:enc:` 的指紋帶到另一個檔案」。

## UU. 成功的 `-decrypt` 不留下它用了哪一把金鑰

```sh
csv2 -decrypt all -keyfile kA.bin -i e1.csv -o back.csv -t -log d.log    # rc=0
cat d.log
# 2026-08-20T... INFO  csv2 -decrypt all -keyfile kA.bin -i e1.csv -o back.csv -t -log d.log
```

**只有那行 invocation。** 而 `-encrypt` 與 `-hash` 都會記錄指紋：

```
INFO  encrypting columns purpose with key kA.bin (fingerprint a32e19bc)
INFO  hashing columns with a key from kA.bin (fingerprint e7998971)
```

README 的稽核表承諾「the keyfile **path**, and the key fingerprint | yes」，沒有為 `-decrypt`
開例外。而在稽核的意義上，**「誰用哪一把金鑰把這一欄解開了」正是最該留下的那一筆**——
加密是把資料鎖上，解密是把它拿出來。

## 第 40 回合的其餘八條（2026-08-20）

該回合的第 4 類是空的——**「工具沒有壞。三項任務都沒有找到任何程式缺陷。」** 八條全是文件，
而其中一條是 csv2 自己的訊息在誤導。

| # | 缺陷 | 類別 |
|---|---|---|
| VV | `CSV2_PRETTY_MAX_BYTES` 的拒絕訊息說「未對齊的形式呈現結果完全相同」——對 Markdown 為真，對終端機為假，而訊息出現在終端機 | **訊息（誤導）**  — **已修** |
| WW | **沒有任何方法可以量出顯示寬度**——`-debug` 報告每一個數字，就是不報那一個 | **缺少能力**  — **已修** |
| XX | 文件說 `--pretty` 依 UAX #11 對齊；實作其實做了 grapheme clustering 與 emoji presentation，**比文件說的更好** | 文件（低估了正確的程式）  — **已修** |
| YY | `-get` 不在旗標參考區塊裡（散文出現 14 次，區塊 0 次） | 文件  — **已修** |
| ZZ | `-md` 對 `.csv2` 會輸出 `pkg<br>套件`，而 `br>` 在兩份 README 裡出現 0 次；`--zh`／`--en` 這條出路也沒寫 | 文件  — **已修** |
| AB | 沒有記載「不分大小寫搜尋」的做法；可擴展的答案（`--json` 後自行折疊）每一塊都有記載，卻從未被指向這個問題 | 文件  — **已修** |
| AC | `--normalize` 是否也正規化「搜尋字串」未記載（實測：會） | 文件  — **已修** |
| AD | 錯誤金鑰的訊息指向 `mssh-keygen`，而「salt 被改壞、金鑰正確」會得到同一句話 | 訊息  — **已修** |

## WW 是其中最要命的一條，而它要命的方式值得寫下來

該 agent 的原話：

> **這是我找到最要命的缺口：那個缺失的量測，差點讓我對正確的程式碼提出兩份不實的缺陷報告。**

README 指名「顯示寬度」是第四個數字、是 `--pretty` 所依據的東西，然後**不提供任何觀察它的
方法**——`-debug` 報 `read_bytes`、`file_bytes`、`peak_rss_bytes`、`fields`、`records`，
唯獨不報那一個。於是他自己造了量測工具，**造錯了兩次**，才與 csv2 的答案一致。

**一個宣稱了某個性質、卻不給你量它的工具，會把「驗證」變成「造一個你自己的實作再比對」**
——而那個自造的實作出錯時，錯的看起來會是被測的那一方。這與本專案一路在修的東西是同一族：
**能不能區分，比宣稱得對不對更根本。**

## XX：文件低估了正確的程式，而那同樣是缺陷

README 說 `--pretty` 依 **UAX #11** 對齊。實測：天真的「逐 code point 查 UAX #11」在九個
測試值裡錯三個（`⚠️` 得 1、`👨‍👩‍👧` 得 6、`👍🏽` 得 4），而 **csv2 九個全對**——它做的是
grapheme clustering 加 emoji presentation，不只是 UAX #11。

**這一條的方向是反的：程式比文件承諾的更好。** 但它仍然是缺陷——任何想重新實作或驗證它的
人，會照著文件寫出一個較差的東西，然後認為 csv2 錯了。該 agent 差點就是這樣。

## VV：那句話在 Markdown 裡為真，而它印在終端機上

```
csv2: … drop --pretty (the unaligned form renders identically) …
```

```
未對齊： |pkg<br>套件|note<br>說明|
         |zlib|short|
對齊：   | pkg<br>套件 | note<br>說明            |
         | zlib        | short                   |
```

Markdown 算出來是同一張表，**終端機裡不是**。而使用者讀到這則訊息的地方，正是終端機。

---

# 第 41 回合(2026-08-20)—— 兩次執行環境失敗,以及它們照樣抓到的東西
# Round 41 -- two harness failures, and what got caught anyway

前兩次嘗試都沒有跑起來,而**兩次的原因都在我這邊,不在 csv2**:

| 嘗試 | 失敗原因 |
|---|---|
| `claude -p`(無旗標) | 幾乎沒有工具權限——`ls`／`pwd`／`which`／`cat` 通過,連 `csv2 --version` 都被擋 |
| `claude -p --allowedTools Bash Read Write "<prompt>"` | `--allowedTools` 是**變參**,把整個 prompt 當成工具名稱吃掉,於是沒有 prompt 留下 |

正確形式:**prompt 走 stdin、`--allowedTools` 用單一逗號清單**。

**第一次那個受測者的處理值得記住。** 它一個 csv2 指令都沒跑成,而它明說:

> 「第 4 類是空的,**而這個空是毫無證據價值的**。程式從未被執行。不要把這一輪記成
> 『沒有找到工具缺陷』,要記成『工具從未被執行』。」

那正是本專案一路在要求的那種區分——**「沒找到」與「沒找」不是同一件事**,而它自己標明了
是哪一種。

## 而它只靠讀那兩份 README,就抓到三條我今天自己造成的疏漏

| # | 缺陷 | 成因 |
|---|---|---|
| AE | 中文版指紋表格仍說「標識哪一把金鑰」,而同一頁下方說那對 `:enc:` 不成立 | 我的腳本中途 assert 失敗、整份未寫入,重試時只補了一半  — **已修** |
| AF | 中文版狀態表仍把 `install.zsh` 列在「尚未」欄,而下方整段描述它的行為 | 我只改了英文版  — **已修** |
| AG | 中文版的錯誤訊息範例被截斷,少了「合法跳脫序列有哪些」那一半 | 我只改了英文版  — **已修** |

**三條都是同一個模式:我修英文版、把中文版留在後面。** 而 AE 更精確地說是另一種:
**一個 Python 腳本在中途 assert 失敗,整份編輯都沒有寫入,而我重試時只重現了其中一部分**
——我沒有回去確認前面那幾處是否還在。

那個模式與這棵樹上的其他缺陷同形:**一次「部分成功」看起來與「完全成功」沒有分別。**
腳本印出了「zh fixes applied」,而其中一項根本沒有發生。

**做法上的結論**:多步驟的編輯腳本要嘛全做要嘛全不做,而**失敗之後的重試必須從頭再跑一次
完整的腳本**,不能只補「我記得還沒做的那幾項」。

---

## 第三次嘗試被中止,而它的產物仍然是一次量測

第三次 `claude -p` 跑起來了,做完任務 1、深入到任務 2,然後被中止——交出的報告只有
15 bytes:`Execution error`。**但它在 scratchpad 裡留下 31 個檔案**,其中包含兩組可以
直接比對的輸出。那些檔案本身就是量測,不需要它的敘述。

比對的結果是一條真的:

```
fast.txt == slow.txt == ni.txt     一致
i3.out   == n3.out                 一致
i4.out   != n4.out                 *** 不一致 ***
```

**我沒有採信它,我自己從頭重現了一次。** 以下每一個數字都是我這邊跑出來的。

### 那一個位元組

`b4.csv` 與 `big.csv` **只差一個位元組**:offset 11015957,空白(0o40)改成換行(0o12)。
而那個位置落在引號內:

```
…,"Two project⏎fixes were needed. (1) configure hardcoded Apple libtool…
```

引號內的換行是資料,不是紀錄邊界。所以正確答案是 **41140 筆**,而:

| 路徑 | 紀錄總數 | 對不對 |
|---|---|---|
| `--no-index`(循序) | 41140 | ✅ |
| 有索引(平行) | **41141** | ❌ |

從第 23511 筆之後,**每一個印出來的紀錄編號都差一**,rc=0,沒有任何一句抱怨。

### 錯的不是索引建立器

我先懷疑建立器沒看見那個換行。**不是。** 對改過的檔案重新 `--build-index`:

```
wrote index t.csv.index: 41140 records, stride 256, 161 entries
DEBUG single-threaded: .csv whose index records a record spanning lines;
      a record number is not a line number here
```

它看見了,而且正確地讓平行路徑退場。**建立器是對的。**

### 錯的是那個戳記,而它已經被記在 Z

解出 `b4.csv.index` 的檔頭,對照檔案本身:

```
index: version=3 flags=1 (no_embedded_newlines=True) mtimeSec=1787183882 mtimeNsec=391472534
file :          size=22026798                        mtimeSec=1787183882 mtimeNsec=391472534
```

**size 相同、mtime 相同到奈秒,而內容不同。** 戳記無從分辨,於是那個
`no_embedded_newlines=True` 被採信,平行路徑在引號中間切開檔案。

這正是 **Z** 記的那件事(`cp -p`／`rsync -t`／`tar -p` 都保留 mtime)。機制上不是新缺陷。
**新的是它現在可以隨時重現**——在此之前 Z 只是一段推論,沒有人真的造出那個檔案。上面
那一個位元組的做法就是。

### 文件指定的補救有效

```
$ csv2 --verify-index -i b4.csv
index MISMATCH: no_embedded_newlines: index says the file has none, but record 20575 spans lines
csv2: index beside b4.csv does not describe the file
rc=1
```

**指名了紀錄編號,rc=1。** README 說 `--verify-index` 是那個 O(n) 的證明,而它確實是。

## AH. 索引被採信的那一次,log 一個字都不說(2026-08-20 修正)

上面那次靜默給出錯誤答案的執行,**完整的 `-debug` log 是這四行**:

```
INFO  csv2 -contains libcurl -i b4.csv -debug
DEBUG parallel: 6 chunks, 10 workers, chunk 4194304 bytes
DEBUG parallel: 41141 records, 7480 matched
DEBUG metrics: read_bytes=22026798 file_bytes=22026798 peak_rss_bytes=55885824
```

「index」出現 **0 次**。

而每一條**拒絕**平行的路徑都會指名索引並說明理由:

```
DEBUG single-threaded: .csv with no index proving one record per line; build one with --build-index
DEBUG single-threaded: .csv whose index records a record spanning lines; …
DEBUG single-threaded: --no-index, and a .csv needs an index to prove one record per line
```

**這個不對稱正好反了。** `-debug` 能告訴你索引為什麼**沒被用**,卻永遠不告訴你它
**被用了**、用的是哪一個 sidecar。而依 Z,採信索引的那條路徑是**唯一可能靜默給出錯誤
答案**的一條——最需要留下痕跡的那一次,留下的最少。

一個操作者拿到上面那四行,沒有任何辦法看出這次結果依賴了一個他從未檢查過的檔案。

**已修**:平行路徑採信索引時,DEBUG 說出 sidecar 的路徑、它宣告的 `no_embedded_newlines`,
以及那個足以推翻它的 `--verify-index`。由 **T101** 斷言。

那行 log 放在 `runParallelSearch` 裡唯一的使用點,**不是**放在 `parallelDeclineReason`。
第一版放在後者,結果印了兩次——它是純查詢,一次執行會被問不只一次,而讀 log 的人會以為
查了兩個 sidecar。

**T101 的 fixture 換過一次位置,而換的理由值得記下來。** 偏移**不是**從跨行那一筆開始:
區塊內部的解析器正確處理引號,因此第一個區塊連同跨行那一筆全部編號正確。假的
`no_embedded_newlines` 弄壞的是「之後每一個區塊」的 `firstRecord`——那是以「到該位移為止
有幾個換行」推算的。於是編號從**跨行紀錄之後的第一個區塊邊界**才開始出錯(8 KiB 區塊下實測
為第 158 筆)。第一版把 needle 放在第 150 筆,早了一個區塊,**在缺陷完整存在的情況下照樣
通過**——與 T79 當年那個 fixture 是同一個陷阱的不同成因。

**負向對照**:把 `src/Parallel.swift` 的修正 stash 掉重建,T101d/e/f 立刻失敗。而 T101b/c
也失敗——沒有那行 log,測試連自己走在哪一個分支都判斷不了,於是大聲失敗而不是悄悄通過。
那本身就是這條 log 存在的理由。

**而 T101 的第一版在 guest 裡失敗了,原因值得單獨記。** macOS 上 `touch -r` 把 mtime 還原
到奈秒,於是那次同大小改寫溜過了戳記,測試走「被採信」那個分支。aarch64 guest 裡的 busybox
`touch -r` 只保留整秒,同樣的構造在那裡被抓住,測試走了另一個分支——而我在那個分支斷言
`--verify-index` 會**成功**,理由是「被拒絕的索引會被重建」。

**它不會。** 忽略一份過期索引,就只是讓它留在原地;磁碟上那份 sidecar 依然不描述這個檔案,
於是 `--verify-index` 依然(正確地)說不符。這條斷言現在不分支了:**不論 O(1) 戳記有沒有
察覺,O(n) 證明都必須指出不符。**

兩件事因此變得明確:

1. **Z 的可利用性取決於保留 mtime 的那個工具,而不取決於 csv2。** `cp -p` 與 `rsync -t`
   保留的比 busybox `touch -r` 多。缺口在兩個平台上都是真的,只是這個 fixture 只能在工具
   配合的地方把它演示出來。
2. **macOS 從未走到那個分支,所以那個錯誤只可能在 guest 裡浮現。** 這正是「Linux 驗證必須
   開 VM」那條規則今天的具體回報:一條在本機四平台裡有三個都測不到的斷言錯誤。

The asymmetry runs the wrong way: `-debug` explains why an index was *not*
used, and says nothing when one *was*. By Z, the index-trusting path is the
only one that can be silently wrong -- so the run that most needs a trace
leaves the least. An operator holding those four lines has no way to tell the
answer rested on a sidecar they never checked.
---

## AI. 稽核軌跡可以被偽造,而修法早就存在、只是沒有套到這一行(2026-08-20 修正)

`-log` 寫進去的第一行是「這次是怎麼被呼叫的」,而它是**每一次執行都會寫**的一行。
那一行沒有跳脫。於是:

```console
$ csv2 -contains $'needle\n2026-01-01T00:00:00+00:00 INFO  csv2 -delete everything' \
       -i s.csv -log L2.txt
$ cat L2.txt
2026-08-20T08:34:52.967+08:00 INFO  csv2 -contains needle
2026-01-01T00:00:00+00:00 INFO  csv2 -delete everything -i s.csv -log L2.txt
```

**第二行整行都是輸入決定的,包含它自己的時間戳。** 稽核軌跡裡因此有一筆
`-delete everything`,發生在一月一日,而那件事從來沒有發生過。rc=0。

### 這正是 README 說已經修好的那個缺陷

> 「**一筆是一行,而值會被跳脫以維持這一點。** 值裡的換行、TAB、CR 或反斜線寫成
> `\n`、`\t`、`\r`、`\\`。沒有這個,一個含換行的值會開啟新的一行,而那一行的全部內容
> 由那個值決定——一筆偽造的紀錄,帶著它自己選的時間戳,寫在稽核軌跡裡,rc=0。」

一字不差,就是上面發生的事。**修正只套在「值」上,沒有套到「呼叫」那一行。**

而兩者的暴露面不同,且較大的那個沒被修到:`sanitizedCommandLine` 只替換
`-update`／`-insert`／`-append` 的值,其餘引數原樣接上;而值的路徑需要一次編輯,
**這一行只需要 `-contains`**——連對資料的寫入權限都不需要。

### 又是「兩個呼叫點,只修了一個」

與 T79 那條(`no_embedded_newlines` 由三個呼叫點設定、兩個傳常數)、以及 AH 那條
(拒絕的路徑都說話、採信的那條不說)是同一個形狀:**一條規則被建立起來,卻沒有被套到
它適用的每一個地方**,而沒套到的那個地方沒有任何東西會指出來。

### 不在此次修正範圍內的一件事

引數裡的**空白**同樣讓那一行無法被可靠地重新剖析(`-contains "a b"` 與
`-contains a b` 在 log 裡看起來一樣)。那是「歧義」,不是「偽造」——它產生不了一筆
額外的紀錄。這裡要守住的保證是「一筆是一行、而且沒有人能憑輸入寫出一整筆」,
先把那個補上;引號化是另一個決定,需要先想清楚要不要讓那一行變成可以貼回 shell 執行的
東西(那有它自己的風險)。

The audit trail could be forged, and the fix already existed -- it had simply
never been applied to this line. The invocation record, written on EVERY run,
was not escaped, so a newline in any argument opened a second line whose entire
content, including its timestamp, came from the input. That is verbatim the
failure the README describes as fixed; the fix was applied to values only. The
exposure is the larger of the two: values need an edit, this needs only
-contains.
---

## AJ. 同一個偽造,從錯誤訊息那條路照樣成立——而它還打破了第二個保證(2026-08-20 修正)

修好 AI(呼叫那一行)之後,同一個構造換一條路仍然有效:

```console
$ csv2 -update $'1:1\n2026-01-01T00:00:00+00:00 INFO  forged' 'x' -i u2.csv --in-place -log U2.log
$ cat U2.log
2026-08-20T08:40:13.910+08:00 INFO  csv2 -update 1:1\n2026-01-01T00:00:00+00:00 INFO  forged <value> …
2026-08-20T08:40:13.911+08:00 ERROR no column named "1
2026-01-01T00:00:00+00:00 INFO  forged"; the columns are: a, b
```

第一行(AI 已修)是**一行**;第二行不是。錯誤訊息把那個欄名原樣插進去,於是 log 裡多出
第三行,而那一行同樣是一筆完整、帶著自己時間戳的偽造 INFO 紀錄。

**訊息文字進入 log 的路徑有兩條,AI 只修了其中一條。** 又是同一個形狀。

### 而它同時打破了 stderr 那個保證

README 說:

> 「錯誤輸出到 stderr,**恰好兩行**,英文在前、中文在後。」

實際輸出是四行:

```
csv2: no column named "1
2026-01-01T00:00:00+00:00 INFO  forged"; the columns are: a, b
csv2：沒有名為「1
2026-01-01T00:00:00+00:00 INFO  forged」的欄位；本檔案的欄位是：a, b
```

**一個依「兩行」去讀 stderr 的腳本,會把偽造出來的那一行當成錯誤訊息的一部分。**
這條缺陷因此同時使兩份文件宣稱為假,而兩者都是本專案明確承諾過的介面。

### 修在哪一層

修在 `Logger.log` / `logToFileOnly` 建行的那一點,以及 `main.swift` 直接寫 stderr 的
那兩行錯誤。理由是它涵蓋現在與**日後**每一個訊息:任何一則把輸入插進去的訊息都自動
受保護,而不必每加一則訊息就記得跳脫一次——AI 與 AJ 合起來說明的正是「靠記得」行不通。

先確認過沒有任何 log 訊息是刻意帶換行的(唯二兩處 `\n` 是行尾本身),因此在這一層跳脫
不會破壞任何既有輸出。

The same forgery works through the error-message path, which AI did not touch:
text reaches the log by two routes and only one was fixed. It also falsifies a
second documented guarantee -- errors on stderr are promised as exactly two
lines, English then Chinese, and this produces four. Fixed at the line-building
point in Logger and at the two direct stderr writes, because that covers every
message present and future rather than relying on each new one remembering.

### 而修好 AJ 之後,AI 的修法就變成了缺陷

把跳脫放進 `Logger` 的建行處之後,`sanitizedCommandLine`(AI 的修法)與 `redact()` 各自
那一次跳脫就變成第二次:

```
INFO  csv2 -update 1:1\\n2026-01-01T00:00:00+00:00 INFO  forged <value> …
```

`\n` 變成 `\\n`——**那個值再也還原不回去了**。抓到它的是既有的 T92g,而不是我。

**兩個各自都正確的修正,合起來是錯的。** 這與這棵樹上其他缺陷是同一個形狀的反面:那些是
「一條規則沒有被套到所有地方」,這一個是「一條規則被套了兩次」。兩者的共同根源相同——
**規則的施行點沒有被指定成唯一的一個**。

現在它是唯一的一個:`Logger.log` / `logToFileOnly` 建行處,加上 `main.swift` 直接寫 stderr
的兩處。`Ops.swift` 裡那兩次 `reportEscape` 不在此列,它們餵的是「報告」那條 TAB 分隔的
輸出串流,不是 log。由 **T102f** 守住「恰好一次」。

Fixing AJ turned AI's fix into a defect: with escaping centralised at the
line-building point, the earlier per-argument and per-value escapes became a
second pass, and `\n` became `\\n` -- a value that no longer round-trips. Two
fixes, each right alone, wrong together. The existing T92g caught it. The shape
is the mirror image of the others here: not a rule missed in one place, but a
rule applied twice, and the same root cause -- no single designated point of
enforcement. There is one now, and T102f holds it.
---

## AK. 註解寫「一律追加」,而程式做的是「開檔時 seek 一次」(2026-08-20 修正)

八個行程各跑 25 次,同時寫同一個 `-log` 檔:

```console
$ for i in {1..8}; do ( repeat 25 csv2 -contains 1 -i c.csv -log shared.log ) & done; wait
expected 200 lines, got: 98
malformed lines (not starting with a timestamp): 0
```

**一半以上的紀錄消失了,而且沒有一行是壞掉的。** 不是交錯亂碼,是**寫入互相覆蓋**:
每一次執行都 rc=0,每一次都「成功」寫了 log。

成因在 `Logger.openLog`:

```swift
// Append, never truncate: overwriting defeats the only purpose the
// file has, which is being read later.
// 一律追加，絕不覆寫
if let h = FileHandle(forWritingAtPath: path) {
    h.seekToEndOfFile()
```

`seekToEndOfFile()` 是「**開檔的那一刻**跳到尾端」,不是 `O_APPEND`。單一行程下兩者
沒有差別;有第二個行程在中間追加時,這個行程仍然寫在它開檔時記下的那個位移上,直接
蓋掉別人的紀錄。

**註解說的是意圖,程式做的是另一件事,而兩者在單行程下無法區分。** 這與本專案其他缺陷
同形:一個名字或一句註解宣告了某個性質,而沒有任何東西推導過它——T79 的
`no_embedded_newlines` 是同一回事。

### 為什麼這條特別要緊

`-log` 是稽核軌跡。它的**全部價值**在於「日後回頭查時,發生過的事都還在」。一份會在
並行下靜默丟掉一半紀錄的稽核軌跡,比沒有稽核軌跡更糟——因為讀它的人會相信它是完整的。

而並行不是罕見情境:一支在多個檔案上平行跑 csv2、共用同一個 `-log` 的腳本,正是這個
旗標被設計出來要服務的用法。

### 文件現況

README 說 `-log FILE` 會「附加一筆帶時間戳的操作紀錄」,而**單行程下這是真的**。
文件沒有說、也沒有理由讓人懷疑的是:同時有第二個 csv2 在寫時會發生什麼。

The comment says "append, never truncate" and the code seeks to the end once,
at open. Those are the same thing with one process and different things with
two: eight processes appending to one -log file produced 98 of 200 entries,
none malformed, every run exiting 0. An audit trail that silently loses half
its entries under concurrency is worse than none, because whoever reads it
believes it is complete.

**已修**:新增 `Platform.openForAppend`,以 `O_APPEND`(Windows 為 `_O_APPEND`)開檔,
把 seek 與 write 合成單一次核心操作。由 **T104** 斷言:6 個並行寫入者各 20 次,121 行
全數留存;未修正的建置在同一個測試上只留下 69 行。

**Windows 較弱,而文件說明而非假裝。** CRT 的 `_O_APPEND` 是「每次寫入前先 seek」,
窗口極小但不為零。POSIX 上沒有窗口。這一點寫進了兩份 README——一個做不到的保證,
比沒有保證更糟。

### 而那個修法在 Windows 上編不過,是同一天稍後才知道的

`3b90777` 在 macOS 與兩個 Linux 節點上都通過,推上去之後升級 Windows 節點才發現:

```
error: '_open' is unavailable
      |                              `- note: '_open' has been explicitly marked unavailable here
```

Swift for Windows 把 `_open` 標為不可用,那個 `_O_APPEND` 旗標根本拿不到。

**這條的教訓不在於旗標,而在於順序。** 我在本機測完、跑完 guest、提交、推送,然後才
去建 Windows——而 Windows 是三個平台裡**唯一從這裡檢查不到**的那個。前面每一步都
「通過」了,而它們合起來並沒有回答「這段程式編得起來嗎」這個問題。

改法:POSIX 仍用 `O_APPEND`;Windows 改由 `Platform.appendWrite` 在**每一次寫入前**
seek。那與 CRT 對 `_O_APPEND` 的做法相同——把窗口從「handle 的整個生命期」縮到幾個
指令,但沒有關上它。README 兩份都如實寫明這一點。

The fix did not compile on Windows, which was learned only after it had been
committed and pushed: `_open` is marked unavailable in Swift for Windows, so
the flag is unreachable. The lesson is the order, not the flag -- local tests,
guest tests, commit and push all passed, and together they never answered
whether the code builds on the one platform that cannot be checked from here.
---

# 第 41 回合(2026-08-20)—— 用 `claude -p` 跑完的那一次

前三次嘗試分別死於工具權限、`--allowedTools` 的變參吃掉 prompt、以及執行被中止。第四次
以「prompt 走 stdin、`--allowedTools` 單一逗號清單」跑完,交出 26,865 bytes 的報告。

它自己開頭就指出一件我沒想到的事:**「缺陷表已移除」這個說明本身就是汙染。** 那段話告訴
它「csv2 曾有恰好五條已知缺陷、全部已於 2026-08-19 修正、放在 todo/known-defects.md、
而且先前兩個受測 agent 因為這一頁而作廢」——於是它帶著「這是一個狀態良好的工具」的預期
開始測試。汙染的形式從「看到答案」變成「看到答案的形狀」。

## AL. `--a1` 印的是實體行號,而那正是它與 `--physical` 唯一有差別之處(2026-08-20 修正)

```console
$ cat -n nl.csv
     1  a,b
     2  r1,"A
     3  B
     4  C
     5  D
     6  E"
     7  r2,"P
     8  Q
     9  R"
    10  r3,FINDME

$ csv2 -contains FINDME --a1 --physical -i nl.csv
3:2@L10 [B10]	b	FINDME
```

`FINDME` 在第 3 筆資料,而 `.csv` 有一列標頭,所以試算表裡它在**第 4 列**——用 Python 的
`csv` 模組獨立解析確認過:引號內的換行留在儲存格內,整份檔案只有 4 列。

**csv2 說第 10 列。** 那是 `@L10`,一模一樣。rc=0,沒有任何標記。

### 而程式碼裡有一段論證,它對了一半

```swift
// The A1 row is the PHYSICAL line, because that is what a spreadsheet
// calls a row. Using the record number made csv2 print [A1] for a cell
// that any spreadsheet would call A3, and [E0] for a header.
```

「用紀錄號會印出 [A1] 與 [E0]」——**這是對的**。但那不代表正解是實體行號,正解是
**紀錄號加上標頭列數**。一筆一行時兩者相等,於是 README 的每一個範例、repo 裡的每一份
fixture 都同意,而它們全都無法分辨這兩種讀法。

### 它為什麼躲過了所有東西

| 為什麼沒被抓到 | |
|---|---|
| `.csv2` 不可能暴露它 | 該格式禁止裸換行(以反斜線跳脫),紀錄號 + 標頭列數恆等於行號 |
| `TARGET_PACKAGES.csv` 不可能暴露它 | 它沒有引號內換行 |
| T103 守的是**欄名** | `AA`／`AZ`／`BA`／`ZZ`／`AAA` 每一個邊界都對——**列號沒有任何東西守著** |
| README 的規則是散文 | 「`A2` 與 `A3` 才是你實際會點下去的那一格」——一個錯誤的實作滿足了給出的每一個範例 |

**`--a1` 唯一比 `--physical` 多提供一點東西的場合,就是含引號內換行的檔案;而那正好是它
錯的場合。** 在其他所有檔案上,它是 `--physical` 換一種寫法。

受測者的原話值得留著:

> 「我會把差了六列的座標交給同事,rc=0,而且背後還有一次乾淨的驗證。我之所以抓到,只是
> 因為任務要求『驗證那些座標真的落在你指的儲存格上』,而我造了一個對抗性的檔案——那是
> 文件從未建議過要造的。」

> 「這個工具在**另一條程式路徑**上是知道的:
> `DEBUG single-threaded: .csv whose index records a record spanning lines; a record number is
> not a line number here`。**那句話就是這份缺陷報告。**」

`--a1` prints the physical line, and that is the only case where it differs
from `--physical` at all. A record spanning lines still occupies ONE spreadsheet
row, so data record 3 of a one-header `.csv` is row 4; csv2 says row 10. The
code carries an argument for this, and the argument is half right: the record
number alone would indeed print [A1] and [E0], but the answer is record plus
header rows, not the physical line. With one record per line the two are equal,
which is why every example in the README and every fixture in the repo agrees
with both readings. T103 pins the column letters; nothing pinned the row.
---

## AM. 值裡的一個引號,就能改寫稽核紀錄的「內容」(2026-08-20 修正)

整行的偽造已經擋掉了(AI／AJ),但**欄位層級的偽造沒有**:

```console
$ csv2 -update 1:2 'INNOCENT" -> "ALSO INNOCENT' -i q.csv --in-place -log q.log   # rc=0
$ grep update q.log
INFO  update 1:note: "third record" -> "INNOCENT" -> "ALSO INNOCENT"

$ csv2 -get 1:2 -i q.csv
INNOCENT" -> "ALSO INNOCENT
```

一行、一筆、資料本身正確。但用 `"(.*)" -> "(.*)"` 去讀那一行,拿到的是
old = `third record" -> "INNOCENT`、new = `ALSO INNOCENT`;用非貪婪則得到
old = `third record`、new = `INNOCENT`。**兩個都錯**,而真相是 old = `third record`、
new = `INNOCENT" -> "ALSO INNOCENT`。

`"` 不在跳脫集合裡,而它正是值的定界符。

**而 README 從未寫過這一行的文法。** 受測者的話:「文件指定了跳脫集合(`\n \t \r \\`),
卻從來沒說要怎麼剖析一行,因此每一個使用者都得用猜的——而那個猜測會被儲存格內容利用。」

### 為什麼「加進整行的跳脫」行不通

AJ 把跳脫集中在「建構整行」那一點,而那正是它的長處:涵蓋每一則現在與日後的訊息。
但整行跳脫**無法區分「定界用的引號」與「資料裡的引號」**——兩者都在同一個字串裡,跳脫
時已經分不出來了。把 `"` 加進那個集合,只會讓定界符也變成 `\"`,一樣有歧義。

**解法是沿用這個格式自己的慣例**:值裡的 `"` 寫成 `""`,一如 RFC 4180 與 `.csv2` 本身。
它不含反斜線,因此整行跳脫完全不會碰它;剖析方式是任何看得懂 CSV 的人都已經會的那一種。
`reportEscape` 的註解早就寫過這個理由:「沿用既有慣例而非發明新的,讓看得懂檔案格式的人
不必再學一套。」那句話當時只套用在報告上。

## AN. 三個不同的拒絕理由,印出同一句話,而那句話是假的(2026-08-20 修正)

```console
### A: 根本沒有 sidecar
DEBUG single-threaded: .csv with no index proving one record per line; build one with --build-index
### B: sidecar 存在但過期
INFO  index dm.csv.index is stale, ignoring and scanning
DEBUG single-threaded: .csv with no index proving one record per line; build one with --build-index
INFO  index dm.csv.index is stale, ignoring and scanning
### C: sidecar 存在但損毀
DEBUG single-threaded: .csv with no index proving one record per line; build one with --build-index
```

三件事:

1. **B 與 C 的訊息說「沒有索引」,而 sidecar 就躺在資料旁邊。** 它還叫人去
   `--build-index`——而受測者剛剛才做過。它自己的話:「這在幾分鐘之內主動誤導了我。」
2. **C 完全沒有提到那個損毀的 sidecar。** 一個被丟棄的索引,連一個字都沒有。
3. **B 的 INFO 印了兩次。** `CSVIndex.load` 一次執行被呼叫不只一次——與 AH 修正時
   遇到的是同一個形狀,只是這次在 stale 那條路徑上。

### 而我今天自己寫進 README 的那句話,因此是假的

修 AH 時我寫下:

> 「Every path that *declines* an index named it and said why; the one path that
> *trusts* one said nothing at all.」

後半是真的(那是 AH 修好的)。**前半不是。** 我描述的是我希望的對稱,不是我量到的對稱——
而我當時只量了「採信」那一條。

**這是本專案的老毛病又一次:加了一段文字,卻沒有去作廢它所使之為假的東西。**
與 README 狀態表對 `install.zsh` 那次(AF)是同一個模式。

## AO. 平行路徑沒有上界,而 README 說的是另一回事(2026-08-20 文件修正;成因見 AR,同日修正)

README 說:「`-debug` … 每一條路徑都有一行 metrics——平行那一條的 RSS **約為單執行緒的
兩倍**。」

實測(同一個查詢,兩邊都斷言了路徑):

| 檔案大小 | 單執行緒 RSS | 平行 RSS | 平行 ÷ 檔案 |
|---|---|---|---|
| 25,888,899 | 9,207,808 | 60,456,960 | **2.34×** |
| 51,888,899 | 9,207,808 | 102,023,168 | **1.97×** |

**單執行緒對兩種大小都是 9.2 MB——有界,一如文件所述。平行是檔案的兩倍,隨輸入線性成長。**

所以那句話錯的不只是倍數:**它把一個「無界」說成了一個「有界的倍數」。** 25 MB 的檔上
它是 6.6 倍,52 MB 的檔上是 11 倍,而 1 GiB 的檔會是約 2 GiB。

而且它與 `CSV2_PARALLEL_CHUNK_BYTES` 無關——chunk 從 256 KiB 調到 16 MiB,RSS 都在
50–60 MB 之間。所以那不是「工作者各持一塊」的模型,調小 chunk 救不了它。

這與 T9a／T9b／T9c 所守住的那個保證(「RSS 不隨輸入成長」)方向相反。那三條測的是
`-si`／`-so` 串流路徑,而它們是對的;**沒有任何東西測過平行路徑的記憶體**。

## AP. README 的 `<redacted>` 範例,被同一份 README 的拒絕表擋住(2026-08-20 修正)

第 609 行把這段展示成一次可以運作的操作:

```console
$ csv2 -update 1:secret "new value" -i pkgs.csv -o out.csv -log app.log
$ grep update app.log
INFO  update 1:secret: <redacted> -> <redacted>
```

受測者對 `:hash`、`:hmac:`、`:enc:` 欄位各試了 `-update`、`-delete -cell`,以及
`-encrypt`／`-decrypt` 本身,全部 rc=1——被第 852 行那張拒絕表擋住。
`grep -l redacted *.log` 掃過它產生的每一個 log:**一個都沒有**。

**同一份 README 的兩節互相矛盾,而拒絕表贏了。** 那個 `<redacted>` 分支目前無法從
任何記錄在案的路徑抵達。

## AQ. `--verify-index` 的成功訊息,在兩種相反的情況下逐字相同(2026-08-20 文件修正)

```console
$ csv2 --verify-index -i nl2.csv        # 這個檔案每隔一筆就跨行
index OK: 3 records, stride 256, 1 grid points
rc=0
```

README 說 `--verify-index` 證明的三件事之一是「是否有紀錄跨行」。它證明的是**索引對這件事
的宣稱是準確的**,而不是那個宣稱的內容是什麼——而「宣稱為真」與「宣稱為假」印出的是
同一行。

受測者拿它當守衛,然後自己標記為「**我以為成功了,但其實是錯的**」。真正回答那個問題的
是搜尋時的 debug 行(`.csv whose index records a record spanning lines`),它明確且正確。

---

## 第 41 回合的修正,以及其中三件值得單獨記住的事

| | 修法 | 測試 |
|---|---|---|
| AL | `--a1` 的列號改為「紀錄號 + 標頭列數」 | T105 |
| AM | 記入 log 的值裡,`"` 加倍(RFC 4180 慣例) | T106 |
| AN | 三種拒絕分開;丟棄的理由依 sidecar 去重,每次執行說一次 | T107 |
| AO | 文件改寫。**其中的模型是錯的**——真正的成因見 AR,當日修正 | T108 |
| AP | 換成實際會發生的「拒絕」;遮蔽保留為最後防線並註明無可達路徑 | T40／T73 既有 |
| AQ | 寫明它證明的是「宣稱準確」而非「宣稱的內容」 | — |

### 一、修正 AL 之後,整個測試套件一條都沒有變

那不是「沒有副作用」,那是**量測結果**:repo 裡每一份 fixture 都是一筆一行,而在那個世界裡
「紀錄號 + 標頭列數」與「物理行號」恆等。450 條斷言裡,**沒有一條**分辨得出這兩種讀法。
T103 守著欄名的每一個邊界,而列號一個都沒有。

**一個功能可以有一半被完整地測著,另一半完全沒有,而總數看起來很健康。**

### 二、AN 的第一版修法,把「重複」換成了「沉默」

`load` 一次執行被呼叫兩次,於是「ignoring and scanning」印兩次。我先讓純查詢那一次靜音——
而在一個「拒絕平行路徑」的搜尋裡,查詢是**唯一**的一次呼叫,於是理由變成完全不印,而我同時
寫的拒絕訊息卻說「用 -debug 看原因」。

**重複只是雜訊;沉默才是這一帶一再產生的那種缺陷。** 正解是在 `load` 內部依 sidecar 去重
——那是唯一同時看得到兩次呼叫的地方。

### 三、AN 裡有一句假話是我自己在同一天寫下的

修 AH 時我寫進 README:「Every path that *declines* an index named it and said why.」
後半(採信的那條什麼都不說)是我量過的;前半我沒有量,我描述的是我希望的對稱。

**這棵樹上重複出現的那個模式,這次由我親自示範了一遍:加了一段文字,卻沒有去作廢它所使之
為假的東西。** 而抓到它的是一個只讀 README 的受測者。
---

## AR. 平行路徑的記憶體等於檔案大小,而成因是同一個缺陷的第三次出現

**615 MB 的檔案,平行路徑常駐 608 MB;同一個檔案走單執行緒是 9.5 MB。**

```
parallel:         peak_rss_bytes=608305152    2.0 s
single-threaded:  peak_rss_bytes=  9519104   11.5 s
```

### 找到它的那次量測

先前記在 AO 的推論是「工作者各持一塊」,而依那個模型,減少同時在飛的區塊數就能壓下記憶體。
**那個模型是錯的,而拆穿它只花了一次量測**:把批次大小強制降到 1(同時只有一個區塊在飛),

```
batch=1   rss=637206528
batch=2   rss=637796352
batch=5   rss=638992384
batch=10  rss=640581632
```

**百分之零點五。** 任何隨「同時在飛的工作量」而變的東西都不可能是這種行為。工作者因此被
排除,剩下的只有一個「在 pool 之外走過每一個位元組」的迴圈。

### 成因

`planChunks` 為了讓每個區塊知道自己第一筆的編號,會走過**整個檔案**數換行,而它以 1 MiB 的
`Data` 讀取、外面沒有 autorelease pool。在 Darwin 上那些 `Data` 活到行程結束。

**這是同一個缺陷的第三個發生地。** `ByteSource.next` 的註解一字不差地描述過它:

> 「重點是那個 pool,不是那次讀取。沒有它,這裡回傳的每一個 `Data` 在 Darwin 上都會活到
> 行程結束,於是 peak RSS 隨『讀了多少位元組』成長。」

而平行工作者的讀取迴圈在**同一天稍早**才需要過同樣的修正。一段寫得很清楚的註解,擋不住
它自己所描述的那個缺陷在第三個地方重演——因為那段註解在別的檔案裡。

### 修正後

| 檔案 | 修正前 | 修正後 |
|---|---|---|
| 25.9 MB | 38 MB | 12.2 MB |
| 51.9 MB | 66 MB | 14.0 MB |
| 615 MB | 608 MB | **23.1 MB** |

輸出仍與單執行緒逐位元相同(那是平行路徑的驗收條件)。由 **T108** 斷言。

### 而 AO 的數字因此全部作廢

AO 記的是「平行約為檔案的兩倍」。那是在缺陷存在時量的,而且我據此改寫了 README。
**現在那段 README 也錯了,要一起改。** 這正是這棵樹上一再出現的形狀——只是這次被作廢的
是我自己前一輪寫下的東西。

## 而「1 GiB 上限」的處方,對真正的成因無效

使用者要求的是「超過 1 GiB 就減少同時處理的區塊數並排隊」。依 AO 當時的模型那是對的;
依實際成因**它不會有任何作用**——batch=1 與 batch=10 只差百分之零點五。

**如果我照著做而沒有先量,結果會是一個限流器、一份說它有效的文件,以及一個原封不動的
608 MB。** 那正是本專案存在要防的那一類:看起來成功的修正。

真正的成因修好之後,上限仍然被實作了,但它管的是另一件事——見下。

## `CSV2_PARALLEL_MAX_BYTES`:上限管的是輸出,不是讀取

修好 AR 之後,剩下一項**確實**由並行度驅動:一批區塊在飛時,它們的**輸出**必須被持有,
才能依區塊順序寫出——而那個順序正是平行輸出能與單執行緒逐位元相同的原因。

在一個「每一筆都命中」的 615 MB 檔案上(輸出 630 MB):

| 同時在飛 | 峰值 RSS |
|---|---|
| 1 | 52 MB |
| 2 | 63 MB |
| 5 | 102 MB |
| 10 | 160 MB |

這一項壓得下來,因此設了上限。**讀取側不需要上限,它本來就有界**:一個工作者以 64 KiB
為單位讀自己的區塊,從不多持有。

做法是**每一批各自決定**同時在飛幾個區塊,而不是固定:輸出有多大,在搜尋跑完之前沒有人
知道,所以第一批以區塊大小估算(報告很少大於它所描述的資料),之後每一批都用「上一批
實際持有了多少」來決定。預設 1 GiB,`CSV2_PARALLEL_MAX_BYTES` 可覆寫。

**它會說出自己降速了**,帶著數字:

```
DEBUG parallel: holding 2 chunk(s) in flight instead of 10; the last batch held
      about 4194304 bytes per chunk and CSV2_PARALLEL_MAX_BYTES is 8388608
```

安靜地少用幾個工作者,會讓一次「比機器能力慢」的執行無法被解釋——那是 AH 剛修過的
那個形狀。

**它不是「行程總記憶體上限」,文件也不會那樣寫。** 8 MiB 的上限下,實測峰值 RSS 是 58 MB:
上限管的是在飛的輸出,其餘是固定的工作集。一個做不到的保證比沒有保證更糟。

## T108 自己也錯過一次,而錯的方式正是它要測的那一種

第一版 fixture 以「造一個區塊、反覆附加它的 `tail -n +3`」生成,而結果剖析不了——csv2 在
第 1 筆就以欄數錯誤拒絕,那兩次執行以 1 結束、**完全沒有印出 metrics 行**。

於是 `rss_of` 兩邊都回傳空字串,空字串在 zsh 的算術裡是 0,而 0 輕鬆通過了界限:

```
PASS  T108b a 9341460B larger file costs 0B, not the file (bound 2335365B)
```

**一個帶著完整缺陷的建置,通過了一個專門為那個缺陷寫的測試,並且印出了一個看起來很好的
數字。** 現在多了一道「讀數是否為空」的檢查。

第二個錯誤是尺寸選錯:1 MB 對 10 MB 落在「工作集正在爬升」的那一段,而那個爬升比要測的
保留還陡,於是案例在一個**正確的**建置上失敗。改成 10 MB 對 40 MB——兩者都在爬升段之上。
界限取「多出來的輸入的一半」,是在這一組尺寸上、修正前後各量過一次之後定的:
留住輸入是 +39.9 MB,不留住是 +7.1 MB。

The cap governs the OUTPUT held while chunks are in flight, not the read side,
which was bounded already. The real cause of the file-sized memory was a third
occurrence of the missing-autorelease-pool defect, in the loop that walks the
whole file to number the chunks -- and the user's prescription (throttle the
in-flight chunks) would have done nothing about it: batch=1 and batch=10
differed by half a percent. Measuring before implementing is what separated
those.

---

## 這份檔案自己也漂移了,而發現它的方式只是「有什麼要做的嗎」

2026-08-20,在被問到「還有什麼要做的」時,我沒有靠印象回答,而是去讀這個檔案。第 38 回合
那一節的標題寫著:

> 第 38 回合(2026-08-19)—— 七條,全部親手重現,**尚未修**

**七條全部已經解決了。** 逐條複測的結果:

| | 狀態 |
|---|---|
| CC 錯誤位址標著 `record N` 卻是行號 | 已修——現在印 `record 2 (line 3)` |
| DD `-debug=trace` 只報「被輸出的」 | 已修——會報跳過 |
| EE 平行路徑不印 `metrics:` | 已修 |
| FF `-contains` → `-update` 靜默雙重跳脫 | 已由文件解決:README 明寫「第三欄是給人讀的,不是拿來餵回去的」,並給出 `-get` 的正確寫法,由 T96 斷言 |
| GG 檔名對格式說謊 | 已定案(不加偵測、改寫準文件),由 T97a–T97g 斷言 |
| HH 中文 README 兩段壞句 | 已修,英文那處重複也已消除 |
| II 命令列非 UTF-8 靜默替代 | 已修——現在明確拒絕 |

**而那個「尚未修」的標題,存活了一整天。**

這正是本檔案開頭警告過的那件事,只是這次發生在本檔案自己身上:全域 `CLAUDE.md` 的缺陷表
曾經有五條、實測時五條全部不成立;那份表被移除的理由是「一份寫在指令檔裡的缺陷清單,會與
它所描述的程式反向漂移,而且沒有任何東西會回報它」。

**這份檔案的防線是「每一條旁邊都有重現步驟」,而那道防線有效**——七條都能在幾分鐘內複測完。
但它防的是「條目內容錯」,防不了「條目狀態過期」。**沒有任何東西會在一個缺陷被修好時,回頭
去改它上面那個標題。**

做法上的結論:**修好一條缺陷時,同時去看它所屬的那一節的標題。** 一節的標題是對整節的宣稱,
而它比條目更容易被遺忘——因為修東西的人看的是條目。

This file had drifted too, and what found it was the question "anything to be
done". The round-38 heading still said "not yet fixed" for seven findings, all
seven of which were resolved. The per-entry reproductions did their job -- all
seven were re-measured in minutes -- but reproductions guard the CONTENT of an
entry, not its STATUS. Nothing goes back to amend a heading when the thing
underneath it is fixed. When fixing a defect, look at the heading of the
section it lives in: a heading is a claim about the whole section, and it is
easier to forget than the entry, because whoever does the fixing is looking at
the entry.
---

# 四平台矩陣第一次真的同時全綠(2026-08-20),而補齊它時找到兩條

在被問到「還有什麼要做的」之後,我去補一個我知道自己沒做的東西:記憶體那批修改動過
`Platform.swift` 與 `Parallel.swift`,而 Windows 與 WSL 從那之後**只驗過「編得過」,
沒有跑過測試套件**。

## AS. Windows 上 276 條失敗,而成因是一個環境變數

```
經 multissh 執行：  276 條失敗
同一台機器、普通 shell：  0 條失敗
```

**同一棵樹、同一個執行檔、同一個 commit。**

失敗訊息長這樣:

```
csv2: cannot open input file: /c/Users/lowei/proj/csv2/test/.test_csv2.gix09g/cronly.csv
```

這份測試交給 csv2 的是由 `${0:A:h}` 組出的絕對路徑,而在 Windows 上那是 POSIX 形狀的。
**原生 Windows 程式打不開那種路徑。** 讓它一直能運作的,是 MSYS2 在把引數交給原生行程時
改寫成 `C:/...`——這份測試從第一次在那裡執行起就依賴這件事(T58a／T58b 的存在正是因為那個
改寫會出現在 csv2 自己的錯誤訊息裡),但**沒有任何地方說出來,也沒有任何東西確保它是開著的**。

`MSYS2_ARG_CONV_EXCL=*` 會把改寫整個關掉,而它被設在 multissh session 的環境裡。

### 那個差一點

對 276 條失敗的第一個判讀是「記憶體那批修改弄壞了 Windows」。**而建置是通過的**,所以下一步
會是去 bisect csv2——一條完全走錯的路。

排除它的是三次手動量測:相對路徑(可以)、反斜線原生路徑(可以)、以及這份測試使用的 POSIX
路徑(不行)。**第三次指出了成因,而前兩次證明程式本身沒事。**

**修法**:測試自己 `unset MSYS2_ARG_CONV_EXCL`,把這個決定的範圍限制在它自己與它啟動的
行程內,並移除一個沒有人宣告過的、對呼叫者環境的依賴。

## AT. 而套件一跑起來,Windows 就少了 11 筆稽核紀錄

修好 AS 之後,Windows 只剩 **2 條失敗**,而那兩條是 T104a 與 T104c:

```
FAIL T104a 6 concurrent writers lose no entries (got '110', want '121')
```

**121 筆只剩 110 筆,整筆整筆地少,沒有一筆是壞的。** 與 AK 那個 POSIX 缺陷是同一種靜默
遺失,只是小一些。

成因是我自己在同一天寫下的:`_open` 在 Swift for Windows 上不可用,於是我改成「每次寫入前
先 seek」,重現 CRT 對 `_O_APPEND` 的做法,並**如實寫進兩份 README**:「窗口極小但不為零」。

我當時否決 `FILE_APPEND_DATA` 的理由是:「那個保證從這裡也無法比『每次寫入前 seek』驗證得
更徹底。一個說清楚的限制,勝過一個未經驗證的宣稱。」

**那個理由在 T104 開始於 Windows 上執行的那一刻就失效了。** 現在有量測了,而有了量測,
那個更強的做法就變成可以驗證的——於是它從「不該做」變成「該做」。

**修法**:`CreateFileW` 搭配 `FILE_APPEND_DATA`(且不帶 `FILE_WRITE_DATA`),那是 Windows
真正的不可分割追加——由作業系統移到檔尾並寫入,合為一次操作。經 `_open_osfhandle` 交給一個
CRT 描述子,讓其餘程式維持單一條路徑。

**這次先驗才提交**:一個 14 行的探針先在 Windows 節點上編過並跑過,回傳 fd 3。上一次做同一
件事時,我推出去的 commit 在那裡編不過(見 AK 的後記)。

結果:**Windows 零失敗**,而兩份 README 裡「Windows 較弱」那句話改成
「沒有任何平台還有窗口」。

| 平台 | 失敗 | 略過 |
|---|---|---|
| macOS arm64 | 0 | 1 |
| aarch64 Linux guest | 0 | 1 |
| x86_64 WSL2 | 0 | 1 |
| x86_64 Windows MSVC | 0 | 4 |

（此處刻意不寫通過的總數:那個數字每加一個案例就會變，而它一旦寫進文件就沒有東西會回頭
更新它。T69 正是為此存在，而它在 2026-08-20 抓到的就是上面這幾行的舊版本。）

## 這兩條有一個共同點

**AS 讓一個好的程式看起來壞掉了;AT 讓一個壞掉的地方看起來是好的**——因為在我補上這次
執行之前,Windows 上根本沒有東西在跑 T104。

而兩者都只有在「真的去跑那個套件」時才會出現。「建置通過」在兩種情況下都成立,而它一次
也沒有回答過那個真正的問題。

Two findings while filling a gap in the four-platform matrix. AS made a correct
program look badly broken: 276 failures over multissh, zero from an ordinary
shell on the same machine, because MSYS2_ARG_CONV_EXCL=* disables the argument
rewriting the suite has silently depended on since it first ran there. AT was
the reverse -- a real defect that looked fine, because nothing had ever run
T104 on Windows: the seek-then-write append left 110 of 121 entries. Both
appear only when the suite is actually run. "The build succeeds" was true
throughout and never answered the question.
---

# 第 42 回合(2026-08-20)—— 加密、`--filter`、`--pretty`、串流管線

受測者交出 27,401 bytes,第 4 類是空的:「四項任務、約六十次呼叫,沒有找到任何一次
『csv2 成功了而答案是錯的』。」而它自己加了一段限定:

> 「我被預先注入的指令檔告知,最後五條已知缺陷在前天全部驗證為已修。**一個預期找不到東西
> 的測試者,找東西的能力比較差。** 我這個『沒有壞掉的行為』的結論,份量應該打折。」

它在第 1、3 類找到的東西不受這個影響。

## AU. 一個位元組的金鑰檔被靜默接受,而空的會被拒絕(2026-08-20 修正,T109)

```console
$ : > empty.key
$ csv2 -encrypt license -keyfile empty.key -i s.csv -o e0.csv -t
csv2: keyfile is empty or unreadable: empty.key          rc=1   ← 好

$ printf 'a' > tiny.key
$ csv2 -encrypt license -keyfile tiny.key -i s.csv -o e1.csv -t
rc=0                                                             ← 接受,無任何警告
pkg,license:enc:a4d6aee9:jMBdnmEIHsfi91+39h3sJA==

$ for i in 0..255; do try each single byte as the key; done
recovered with byte 97: GPL-2.0                                  ← 98 次
```

**那個不對稱本身就是線索。** 有人已經決定「金鑰檔必須有內容」——只是沒有決定「多少」。
於是 0 bytes 被拒絕,1 byte 通過,而兩者的安全性差別是可以在一秒內窮舉掉的。

### 而 README 對此完全沒有說

`-keyfile PATH` 與「預設是 multissh 的私鑰」就是全部了。**沒有大小、沒有格式、沒有怎麼產生
一把、沒有最小值。** 整份文件裡唯一指向 `mssh-keygen` 的地方,埋在一則「解密失敗」的錯誤
訊息裡。

受測者的話最切中要害:

> 「README 用一整個方框段落警告『不帶金鑰的 `-hash` 擋不住字典攻擊』,並開出 `-keyfile`
> 這帖藥——**然後對它所開的那帖藥的強度隻字不提。** 它拒絕 0 bytes,接受 1 byte。」

> 「唯一完全沒有量測工具的地方就是金鑰強度:沒有旗標、沒有警告、沒有記載的最小值,
> **而這個工具在 1 byte 時的沉默,與它在 32 bytes 時的沉默無法區分。**」

那句話正是本專案的判準:一個看起來成功、而實際上不是的結果。

### 修法的分界線

**建立保護時拒絕,讀取既有檔案時絕不拒絕。** `-encrypt` 與帶金鑰的 `-hash` 是在「產生一個
日後要靠它保護的檔案」,那時可以要求;而 `-decrypt` 面對的是「已經存在的檔案」,若在那裡
套用同一個門檻,就會讓一份用弱金鑰做出來的檔案再也讀不回來——**用一個安全性的理由造成
資料無法取回,那是更糟的交換。**

## AV. `:enc:` 指紋那一段,展示的是沒有任何指令會產生的輸出(2026-08-20 修正)

README 把它寫成一段 console 操作:

```console
$ for i in 1 2 3; do csv2 -encrypt secret -keyfile k.bin -i s.csv -o e$i.csv -t; done
secret:enc:d88cdbf1:…
secret:enc:e16b394a:…
secret:enc:869e54ce:…
```

**那個迴圈一個位元組都不印。** 顯示的三行是「檔案的標頭」,不是程式的輸出;要看到它們得
自己去 `head -1` 每個檔案。

而它牴觸同一份 README 三節之前的兩句話:「正常路徑上不輸出任何東西」與「本工具必須能放進
管線」。

**這與 AP 是同一個形狀,而 AP 才在昨天修過。** README 在 `-log` 那一節甚至為這件事道過歉
(「本節的舊版本把『被遮蔽』的形式當成一次普通操作展示……於是讀者會去試一個不可能成功的
指令」)。同樣的錯誤此刻還在文件的另一處,而且是兩個(加密迴圈與雜湊迴圈)。

## AW. 「結束狀態沒有第三種情況」,而 141 就是第三種(2026-08-20 修正,T110d/e)

README 的「Exit status」一節寫著:**「成功為 0,任何錯誤為非零,沒有第三種情況。」**

```console
$ gen 4.8M | csv2 -si --headers 1 -contains "pkg-" --filter -so | head -1
pipestatus: 120 141 0
stderr bytes: 0
```

**csv2 以 141 結束(128 + SIGPIPE),不印任何東西,不留下任何東西。** 那是正確的 Unix 行為
——而且是俐落的:`| head -1` 是 0.04 秒,`| wc -c` 是 9.7 秒,它死在第一個被阻塞的寫入上,
不會先把 400 MB 讀完。

**行為是對的,那句描述結束狀態的話不是。** 一個把「非零」當成「csv2 失敗了」的呼叫端,
會把一個完全正常的 `| head -1` 誤報成錯誤。而 README 有一節就叫「In a pipeline」,另一節
叫「Exit status」,兩節都沒有提到「下游先離開」——那是管線工具最常見的非成功結局。

## AX. `-md` 對儲存格內容的跳脫沒有記載(2026-08-20 修正,T110a–c)

`|` 變成 `\|`、內嵌換行變成 `<br>`。兩者都沒有寫(有寫的那個 `<br>` 是另一回事:兩列標頭
的接合)。

這不只是缺一句話:**受測者的寬度檢查器因為以 `|` 切欄而得到錯誤答案,差一點就把一個正確
的程式報成缺陷。** 它自己記下了這一段。

## AY. `CSV2_PRETTY_MAX_BYTES` 的「16 MiB」是什麼的 16 MiB(2026-08-20 修正)

表格寫的是「`-md --pretty` 超過此值即拒絕」。超過的是**輸入檔**,還是**要對齊的那批資料**?
是後者:

```console
$ csv2 -mid 150000,150004 -t -md --pretty -i big.csv      # 23 MB 的檔案
rc=0    peak_rss_bytes=9469952
$ csv2 -r -t -md --pretty -i big.csv
csv2: -md --pretty has to hold the whole table to align it, and this one is over 16777216 bytes …
rc=1
```

**拒絕訊息本身是清楚的;讀者最先查閱的那張表不是。** 而真正有用的那個事實——「任意大的
檔案,取一個切片來 `--pretty` 永遠沒問題」——文件裡哪裡都沒有。

## AZ. 標頭被竄改,訊息卻指著某一筆紀錄(2026-08-20 修正)

受測者繞過指紋預檢:把檔頭裡的指紋改成它那把錯金鑰會導出的值。

```console
$ csv2 -decrypt all -keyfile wrongkey.bin -i forged.csv -o cracked4.csv -t
csv2: record 1, column license: authentication failed; the cell was modified after it was encrypted
rc=1
```

**被改的是標頭列 0a,不是第 1 筆的任何儲存格。** AEAD 確實分不出是哪一個被動過——但這則
訊息指著一個錯的地方,而 README 自己那張「錯誤位置」的表承諾:訊息裡的 `record N` 就是
出問題的那一筆。

Round 42's category 4 was empty, and the subject discounted its own verdict:
being told the last five known defects were all verified fixed primes a tester
to expect nothing, and a tester expecting nothing is worse at finding things.
What it did find sits in categories 1 and 3, where that priming does not help.

### AZ 的修法:不去斷言一件它分辨不出來的事

新訊息:

```
csv2: authentication failed at record 1, column license -- that is where it was
DETECTED, not necessarily where the fault is. Any of three produce this and the
tag cannot tell them apart: the key is not the one this column was encrypted
with, the cell was altered after encryption, or the column's header was altered.
Check the header first if you have a key you believe in
```

**受測者觸發它的路徑,原因其實是第一種(金鑰不對),而舊訊息斷言的是第二種。** 它把檔頭的
指紋改寫成自己那把錯金鑰會導出的值,於是 O(1) 預檢通過,剩下 AEAD 標籤去失敗——而標籤能說
的只有「對不上」,說不出是哪一個對不上。

舊訊息挑了三種可能之中的一種寫進去,而且挑錯了。

### 而 T110 的 fixture 被同一個 zsh 陷阱弄壞了第二次

`local` 用在函式之外,zsh 會拒絕。那個拒絕走 stderr,而重導只送 stdout 進檔案,於是 fixture
是壞的、腳本照常往下跑:T110d 第一次失敗時是 rc=1 與 187 bytes 的 stderr,而那與 SIGPIPE
毫無關係。

**同一天稍早,T108 的 fixture 就是被同一個錯誤弄壞的**(見那一節)。第一次我修好它並寫下了
成因;第二次我照樣又犯了。兩處現在都有註解說明為什麼那裡不能用 `local`——而「寫下來」顯然
不足以擋住第二次,把理由放在出事的那一行旁邊或許可以。
---

## BA. 下游離開時,csv2 在 Linux 與 Windows 上崩潰(macOS 不會)(2026-08-20 修正,T110d/e)

第 42 回合的受測者量到「141、不印任何東西、0.04 秒」並稱讚那是正確的 Unix 行為。**它在
macOS 上跑。** 我把那件事寫進兩份 README,並補上 T110d／T110e 去守住它——然後那兩條在
WSL 與 Windows 上失敗了:

```
FAIL T110d ... (got '132', want '141')
FAIL T110e ... (got '2305', want '0')
```

`132 = 128 + 4`,SIGILL。那不是 SIGPIPE,那是崩潰。stderr 上的 2 KB 是這個:

```
Foundation/FileHandle.swift:709: Fatal error: 'try!' expression unexpectedly raised an error:
Error Domain=NSCocoaErrorDomain Code=512 "(null)"
UserInfo={NSUnderlyingError=Error Domain=NSPOSIXErrorDomain Code=32 "Broken pipe"}

*** Signal 4: Backtracing from 0x7fb7a36f8d71... done ***
*** Program crashed: Illegal instruction at 0x00007fb7a36f8d71 ***
```

**swift-corelibs-foundation 的 `FileHandle.write` 內部用 `try!`。** 於是 `EPIPE` 不是被
處理,而是成為 fatal error;程式以 SIGILL 崩潰,並印出一段 backtrace。Darwin 的 Foundation
不是這個實作,所以 macOS 上看不到。

### 這條為什麼要緊

README 有一節叫「In a pipeline」。`| head`、`| less` 提早離開,是管線工具最常見的非成功
結局——而在三個平台中的兩個上,那個結局是**崩潰加上一段對使用者毫無意義的 Swift backtrace**。

而它也讓我昨天寫的那句話變成假的:「它不印任何東西、不留下任何東西」。在 Linux 上它印
2 KB。

### 又是「只在一個平台上量過」

**這與 AT 是同一個形狀,而 AT 是同一天早上的事。** 那次是:Windows 從來沒有跑過 T104,
於是一個真實的缺陷看起來是好的。這次是:那個行為只在 macOS 上被量過,於是我把一個
「只有一個平台為真」的宣稱寫進了文件。

差別在於這一次**測試先寫好了**,所以它在我把節點跑一遍時立刻現形——而寫那個測試的理由,
正是「每一條新寫進文件的宣稱都要有測試撐著」。那條規則今天賺回了它的成本。

csv2 crashes when its reader leaves, on Linux and Windows but not macOS:
swift-corelibs-foundation's FileHandle.write uses `try!`, so EPIPE becomes a
fatal error and the process dies of SIGILL with a backtrace on stderr instead
of dying of SIGPIPE in silence. Same shape as AT earlier the same day -- a
behaviour measured on one platform only -- except this time the test existed
first, so it surfaced the moment the other platforms ran it.

### BA 的修法走了三步,而中間兩步各弄壞一個平台

| 步 | 做法 | 結果 |
|---|---|---|
| 1 | `Platform.writeAll(FileHandle, …)`,取 `.fileDescriptor` | Windows **編不過**:Swift 把 `fileDescriptor` 標為不可用(「Cannot perform non-owning handle to fd conversion」) |
| 2 | 改成 `writeAll(fd:)`,只有 stdout／stderr 走它 | Windows **43 條失敗** |
| 3 | 加上 `_setmode(1, _O_BINARY)`、`_setmode(2, _O_BINARY)` | 四個平台皆零失敗 |

第 2 步的失敗方式值得留下:

```
FAIL T28b --in-place edits via temp file and rename (got 'zzz', want 'zzz')
FAIL T43c ... (got 'ap3,v,s,src,purpose,note,MIT', want 'ap3,v,s,src,purpose,note,MIT')
```

**兩個值印出來一模一樣,而它們不相等。** Windows 的 CRT 以「文字模式」開啟 fd 1 與 fd 2,
於是每一個 `\n` 都變成 `\r\n`。Foundation 寫的是 Win32 handle 而不是 CRT 描述子,所以這個
翻譯在此之前從來沒有出現過。

唯一說出真正問題的是 **T4**——因為它明確去「數 CR 位元組」,而不是去「比對字串」:

```
FAIL T4 mixed CRLF/LF (got 3 lines, 3 CR)
```

**一個為了量測而寫的案例,在 43 個為了比對而寫的案例都只能說「兩個看起來一樣的東西不一樣」
時,說出了原因。**

### 今天第三次:改動弄壞了那個從這裡檢查不到的平台

AK(`_open` 不可用)、AT(`FILE_APPEND_DATA` 之前的 seek-then-write)、以及這一次。

AT 之後我養成了「先送探針上去編一次」的習慣,而**這一次那個習慣沒有擋住**:我探的是
「那個 API 存不存在」,不是「它對位元組做了什麼」。`_write` 存在、編得過、在本機正確——
而它在 Windows 上對每一個換行做的事,探針沒有問。

Fixing BA took three steps and the middle two each broke a platform. Step 2
moved stdout onto `_write` and hit Windows' text-mode CRT: 43 cases failed with
values that print identically and are not equal. The only case that named the
cause was T4, which counts CR bytes instead of comparing strings -- a case
written to measure rather than to compare. Third time today a change that
builds and passes here broke the one platform that cannot be checked from here,
and the probe habit learned from the second one did not help, because the probe
asked whether the API existed and not what it did to the bytes.
---

# 第 43 回合(2026-08-20)—— 編輯動詞、格式跨越、拒絕作為介面、邊界

**這一輪的第 4 類有四條,而且每一條都是「rc=0 而結果是錯的」。** 受測者的話:

> 「這是這個工具自己的招牌失敗,在 README 說已經修好的那條快路徑上重新出現:一次被回報為
> 成功的寫入,產生了一個剛好少掉那一筆寫入的檔案。」

## BB. `-append --in-place` 跳過「最後一筆是否完整」的檢查(2026-08-20 修正,T111a–f)

README 講了兩次,而且是當成**已修的缺陷**在講:

> 「`-append` 到一個最後一筆不完整的檔案 | …**`-o` 與 `--in-place` 一視同仁地檢查——
> 那條快路徑原本會跳過它,產生一個 csv2 隨後拒絕讀取的檔案**」

實測:

```console
$ printf 'id,name,note\nr1,n1,"ok"\nr2,n2,"unclosed\n' > p1.csv

$ csv2 -append 'r3,n3,x' -i p1.csv -o out.csv
csv2: record 3: the input ends inside a quoted field -- the closing quote is missing …
                                                              ← -o：拒絕 ✓

$ csv2 -append 'r3,n3,x' -i p1.csv --in-place
rc=0                                                          ← --in-place：照寫不誤 ✗

$ csv2 -r -i p1.csv
csv2: record 3: the input ends inside a quoted field …        ← 自己讀不回來
```

**而剛寫進去的那一筆,救不回來。** 因為那個引號從未關閉,`r3,n3,x` 現在位在第 2 筆的引號欄位
「裡面」,而文件指定的修復手段會把它丟掉:

```console
$ csv2 -r --truncate-partial -i p1.csv
r1,n1,"ok"
rc=0                          ← r3 不見了。那一筆是幾秒前以 rc=0 寫進去的。
```

短的最後一筆(欄數不足)同樣如此:`-o` 拒絕、`--in-place` rc=0。

**既有的守衛檢查的是「檔案結尾有沒有換行」,而不是「最後一筆完不完整」。** 一個檔案可以
以換行結尾,同時停在一個沒有關閉的引號裡——而那正是這裡的情況。

## CD. `-append` 與 `--truncate-partial` 併用沒有被拒絕(2026-08-20 修正,T91n/o)

文件在兩個地方說它被拒絕:旗標條目(「**與 `-append` 併用時被拒絕**,後者只會增加位元組」)
與拒絕表。

```console
$ csv2 -append 'a,b,c' --truncate-partial -i k.csv -o k7.csv
rc=0        {"meta":{"records":3,…}}        ← 追加確實發生了
```

`-o` 與 `--in-place` 兩種目的地都沒有拒絕。與 BB 合起來,得到的正是 README 預測「所以才要
拒絕」的那個檔案:「那個檔案會同時保留它,並在其後多出一筆完整的紀錄」。

## CE. 同一次執行裡,`-update` 到一筆正被 `-delete` 刪掉的紀錄,會被靜默丟棄(2026-08-20 修正,T111g–k)

```console
$ csv2 -delete 1,1 -update 1:2 'GHOST' -i g.csv --in-place
rc=0
$ csv2 -r -i g.csv
r2,n2,b                       ← GHOST 不在任何地方，也沒有任何訊息
```

**而同一個危險在「欄」這個軸上是被守住的**,訊息一字不差地說明了理由:

```console
$ csv2 -update 1:3 X -delete -col 3 -i f.csv -o dc3.csv
csv2: -update 1:3 targets a column that -delete -col is removing;
      the edit would have no effect and would still be reported as done
rc=1
```

**「那個編輯不會有任何效果,而且仍然會被回報為完成。」** 那句話描述的正是它在紀錄軸上
實際做的事。一條規則被想清楚、寫下來、實作在一個軸上,而另一個軸沒有。

## CF. 教你怎麼跳脫的那則訊息,自己被跳脫了——而這是我今天造成的(2026-08-20 修正,T111l/m)

```
README 說:   undefined escape sequence \q; .csv2 defines only \n, \r and \\
實際印出:   undefined escape sequence \\q; .csv2 defines only \\n, \\r and \\\\
```

照著訊息寫的人:

```console
$ printf 'k,v\nK,V\na,"line one\\nline two"\n' > lit.csv2     # 依訊息寫兩個反斜線
$ csv2 -get 1:2 -i lit.csv2 | od -c
l i n e   o n e   \   n   l i n e   t w o                     ← rc=0，而值是錯的
```

**成因是 AJ 的修法。** 今天早些時候我把跳脫集中到「建構 log 行」那一點,理由是「那是唯一
涵蓋得到日後每一則訊息的地方」——那個理由現在仍然成立,但那個做法**分不出「作者寫的散文」
與「程式插進去的輸入」**。而它們需要的處理正好相反:輸入必須被跳脫,散文必須原樣印出。

於是每一個 csv2 想教你的反斜線,在輸出的路上都被加倍了。

**這是同一天之內,同一段程式的第三次修正**:AI(呼叫那一行沒跳脫)、AJ(訊息沒跳脫)、
現在是 CF(訊息被過度跳脫)。前兩次是「規則沒套到所有地方」,第三次是「規則套到了不該套的
地方」——而三次的根源相同:**沒有分清楚「哪些位元組是資料」。**

Round 43's category 4 has four entries and every one is rc=0 with a wrong
result. The worst reintroduces this tool's headline failure on the fast path
the README says was fixed: `-append --in-place` onto a file whose last record
is open skips the check, writes at rc=0, and the file it produces cannot be
read back -- with the appended record swallowed by the unclosed quote and then
discarded by the documented repair. CF is mine, from this morning: centralising
the escaping fixed two defects and created a third, because a single choke
point cannot tell an author's prose from an interpolated value, and those two
need opposite treatment.

### CD:一個真的測試,斷言了一個真的拒絕,而它從未走到常見的那個情況

T91i／T91j 從存在以來一直通過,它們斷言的是「`--truncate-partial` 與 `-append` 併用會被
拒絕」。而那個拒絕當時只寫在「驗證失敗」的 catch 裡——**它成立的條件,正好就是 T91i／T91j
fixture 的條件:最後一筆不完整。**

健康的檔案上,同樣的組合以 rc=0 被接受,而兩份 README 在兩個地方都說它被拒絕。

**測試是真的、斷言是真的、通過也是真的。它從未走到的那個情況,才是常見的那個。**
現在 T91n／T91o 用一個健康的檔案。

### CF 的修法:讓那個關卡只做它分辨得出來的事

`lineEscape` 只跳脫「會結束一行的東西」——換行與 CR。它守住的性質是「一筆一行、無法靠開出
第二行來偽造」,而那個性質不需要知道哪些位元組是資料。

完整的跳脫回到「值」進入訊息的那一點:`redact`(值)與 `sanitizedCommandLine`(引數)。
那裡知道自己拿到的是資料。

於是三件事同時成立:散文原樣印出、值仍然無歧義、AI 與 AJ 關掉的偽造仍然關著。而**不會被
跳脫兩次**,因為關卡不再碰反斜線。

### 這四條合起來的形狀

| | 規則存在嗎 | 套到哪裡 | 沒套到哪裡 |
|---|---|---|---|
| BB | 是,README 說了兩次 | `-o` | `--in-place`(快路徑唯一服務的目的地) |
| CD | 是,文件說了兩處 | 驗證失敗時 | 檔案健康時 |
| CE | 是,訊息一字不差 | 欄 | 紀錄 |
| CF | 是,而且是我今天才建立的 | 值(正確) | 散文(不該套) |

**四條裡有三條是「一條想清楚的規則,只被套到它適用範圍的一部分」,而第四條是「被套到了不
適用的地方」。** 沒有一條是「沒有人想到這件事」。

Three of the four are a rule that was thought through and applied to part of
where it holds; the fourth is the same rule applied where it does not. None of
them is an oversight about what the right behaviour is -- that was written down
in every case, sometimes twice, sometimes in the message text itself.
---

# 第 44 回合(2026-08-20)—— 並行、就地修正、可讀的交付物、可重現性

## 先記一條「沒有通過驗證」的回報

受測者把 README 這句列為「文件寫錯」:

> 「它也無法在『資料檔改變、而大小、mtime、前後段位元組都沒變』時提供幫助;那個 O(1) 檢查
> 一直就是一個啟發式。」

它說自己造了三次那樣的檔案,包含一次奈秒精確的 `os.utime` 還原,而**索引每次都被判為過期**,
因此結論是「那句話低估了自己的安全性」。

**我重現不出來。** 60,000 筆、約 2 MB 的檔案,改中段一個位元組,`os.utime(ns=…)` 還原:

```console
size same: True  mtime_ns same: True
DEBUG parallel: trusting index z.csv.index, which declares no_embedded_newlines …
```

索引**被採信**。README 那句話成立。

最可能的成因是它的檔案太小:戳記包含前後各 64 bytes 的雜湊,而在一個幾百位元組的檔案上,
「中段」就落在那個範圍裡。

**這一條記在這裡,是因為它值得記。** 受測者三次嘗試都失敗,並且明說「這讓我一直以為是自己的
測試壞了,而不是那句話錯了」——那個誠實的敘述本身就是線索:一個一再失敗的重現,通常是重現
的問題。而它把結論寫成「文件低估了安全性」,方向與這棵樹上多數缺陷相反,更值得停下來量。

## CG. 「run with -debug to see why」——而讀者正在用 -debug(2026-08-20 修正,T112e/f)

```console
$ csv2 -contains y150 -i s.csv -debug
INFO  index s.csv.index is stale, ignoring and scanning
DEBUG single-threaded: .csv whose index s.csv.index was discarded as not describing this file
      -- run with -debug to see why, and --build-index to replace it
```

**理由就印在它正上方那一行。** 而那則訊息叫人去做他正在做的事。

**這是我今天寫的**(AN 的修法)。當時的推理是:理由在 INFO,而 INFO 只在 `-debug` 時才顯示,
所以「去開 -debug」對「沒開 -debug 的人」是對的建議。**那個推理漏掉了「已經開了的人」——
而那正是唯一看得到這則訊息的人。** 沒開 -debug 的人兩行都看不到。

修法是把理由帶進訊息本身,而不是叫人去別的地方找。

## CH. `--verify-index` 對「過期的索引」說的是「沒有索引」(2026-08-20 修正,T112a–d)

```console
$ csv2 --verify-index -i s.csv          # sidecar 存在，只是過期
csv2: no usable index beside s.csv
csv2：s.csv 旁沒有可用的索引
```

**sidecar 就在那裡。** 而這個工具在別的地方對「不存在」與「存在但不能用」是分得很清楚的
——AN 那一條就是為了這個分別而修的,同一天。這裡把兩種狀態合成了一句話。

## CI. `-md` 不輸出 meta 行,而文件指定的補救方法只在 meta 行裡(2026-08-20 修正,T112g–j)

第 43 回合之後,README 寫下了「`-mid` 起點超過結尾會在 rc=0 下輸出空的」以及分辨方法:
「請讀 `--json` 結尾那行 meta 的 `records`」。

而受測者指出那個補救**接不上你真正要交出去的東西**:

```console
$ csv2 -mid 500,505 -t -md -i s.csv      # 檔案只有 299 筆
|a|b|
|---|---|
                                          ← 一張看起來完整的空表格，rc=0
```

`-md` 不輸出 meta 行。**偵測的管道與呈現的管道不相通。**

## CJ. README 的 `--json` 範例說 21 筆——而那是對的(2026-08-20 澄清,T113)

```console
$ csv2 -r --json -i TARGET_PACKAGES.csv | tail -1
{"meta":{"records":22,"matched":0}}
```

README:`{"meta":{"records":21,"matched":3}}`。`matched:3` 仍然正確,筆數不是。

一個「指名了某個 fixture」的範例裡的數字,而那個 fixture 會變。這與 T69 守的是同一類東西
(文件裡會漂移的數字),只是 T69 守的是 PASS 數量。

## CK. 兩個人同時編輯同一個檔案:最後寫的全贏(2026-08-20 記入文件,行為不變)

受測者的量測:5 次試驗,5 次都是——兩個行程 rc=0、兩筆稽核紀錄都宣稱成功、一個編輯消失。

而稽核軌跡因此會說出一件不成立的事:

```
update 200000:name: "name200000" -> "BOB"
wrote 200000 records, 4 fields, atomic rename OK
```

**每一句對那個行程都是真的,而整份軌跡對那個檔案是假的。** BOB 不在檔案裡。

這是 temp file + rename 的內在後果,不是實作錯誤——rename 是不可分割的,因此讀者永遠看到
一個完整的檔案(受測者用 80 次重疊讀取驗證了這一點,0 次撕裂),但兩個寫入者之間沒有任何
互斥。

**兩份 README 對「資料檔的並行」一個字都沒有。** 對 `-log` 有(那是 AK 修的),對資料檔沒有。
而讀者拿到的「讀取端永遠看到完整檔案」這個保證,目前只以實作註記的形式存在
(「寫暫存檔再 rename」),沒有被寫成一個承諾。

Round 44. One reported finding did not survive verification, and it is
recorded because the direction is unusual: the subject concluded the README
UNDERSTATES the O(1) stamp's safety, having failed three times to build a
same-size same-mtime change that the stamp missed. It reproduces here on a
2 MB file. Their file was most likely small enough that its middle fell inside
the head/tail hashes. A reproduction that keeps failing is usually the
reproduction.

### CJ 也沒有通過驗證,而它揭出的是另一件事

README 的範例對它所描述的那份 fixture 是**正確的**:

```
test/fixtures/TARGET_PACKAGES.csv   21 筆   ← README 說 21
母專案的工作複本                     22 筆   ← 受測者手上是這一份
```

**兩份同名,而 README 兩份都沒指名。** 於是那些數字描述的是一個讀者辨認不出來的檔案,而
「哪一份漂移了」也沒有任何東西在看。

修法不是改那個數字,而是:把路徑寫全,並由 **T113** 每次執行都拿範例裡的 meta 行去對照那份
fixture 實際的產出——連同「兩份 README 的數字必須一致」。

**這一輪有兩條回報沒有通過驗證(O(1) 戳記、範例筆數),而兩條都在被查證時變成了別的東西:**
第一條什麼都不是(重現方法有問題),第二條是一個真實但不同的缺陷(同名的兩份檔案)。

### CI 的修法:警告走 stderr,因為那是每一種輸出形狀都載得動的地方

`-md` 不可能有 meta 行——那會破壞表格。而「起點超過結尾」與「終點被截斷」是不同的兩件事:
後者是刻意的、由 T14c 釘住,前者則是「呼叫端要的東西沒有任何一部分可能被回傳」。

因此只有前者發出 WARN,而且走 stderr:每一種輸出形狀都載得動它,不污染任何管線,而 WARN 是
預設門檻所以不必特地要求。結束狀態仍然是 0——那次執行做了它被告知的事。

### CK 沒有改行為,而那是刻意的

加鎖會把「一個純粹的資料工具」變成「一個需要處理鎖檔、陳舊鎖、以及鎖在網路檔案系統上不可靠」
的工具。而真正該說出來的是兩件事,一件是危險、一件是保證,兩件文件都沒寫:

- **危險**:兩個寫入者,最後完成的全贏,靜默,3/3。
- **保證**:讀取端永遠看到完整的檔案,因為 rename 是不可分割的。受測者用 80 次重疊讀取
  量到 0 次撕裂。

**那個保證原本只以實作註記的形式存在**(「寫暫存檔再 rename」)。沒有人能拿一個「沒有被告知
是承諾」的機制去建構東西。兩者現在都寫進了兩份 README。

Two of round 44's reports did not survive verification, and both turned into
something else under it: the O(1) stamp claim was nothing (the reproduction was
at fault), and the stale example number was a real but different defect -- two
files with the same name, and the README naming neither.
---

# 第 45 回合(2026-08-20)—— 外來的檔案、數字、自我診斷、交給新手

受測者最後一段值得先抄下來:

> 「四次我斷定某件事錯了,而錯的是我。……這個工具在被仔細檢視時,表現得比我的眼睛更可靠
> ——而那正是任務 1 那三個『靜默誤讀』要緊的原因:它們是再怎麼小心都抓不到的那一種,
> 因為 csv2 回報的是成功。」

## CL. 一個負數的環境旗標,讓 csv2 靜默崩潰(2026-08-20 修正,T114)

```console
$ CSV2_PARALLEL_MIN_BYTES=-1 csv2 -contains 1 -i tiny.csv
rc=133   stdout 0 bytes   stderr 0 bytes
```

**133 = 128 + 5,SIGTRAP。** 沒有訊息、沒有輸出、沒有任何東西可以讓呼叫端回報。

那正是這個工具存在所要防止的那一類:一次失敗,而它看起來不像任何東西。README 說
「成功為 0,任何錯誤為非零」以及「每一種拒絕都恰好兩行 stderr」——**兩句在這裡都不成立**。

## CM. 而同一族的旗標,三種行為各不相同(2026-08-20 修正,T114)

| 值 | 結果 |
|---|---|
| `CSV2_PARALLEL_MIN_BYTES=-1` | **SIGTRAP,靜默崩潰** |
| `CSV2_MAX_BUFFER_RECORDS=-1` | 不崩潰,但訊息說「超過可緩衝的紀錄上限(-1)」 |
| `CSV2_PARALLEL_MIN_BYTES=16MiB` | **靜默退回預設**,而 `-debug` 用那個變數的名字回報預設值 |

第三種最難察覺:一個以為自己把門檻設成 16 MiB 的人,拿到的是 `under CSV2_PARALLEL_MIN_BYTES
(16777216)`——那個數字剛好也是 16 MiB,於是那一行看起來像是確認,實際上是巧合。若他寫的是
`8MiB`,那一行會顯示 16777216,而他仍然會以為那是他設的值。

**「不要靜默修復格式錯誤的輸入」是這個專案寫在 CLAUDE.md 裡的規則,而環境變數是輸入。**

## CN. 我今天加的那則 WARN,讓四處文件變成假的(2026-08-20 修正)

第 44 回合我為 `-mid` 起點超過結尾加了一則 WARN(CI)。**而我沒有回頭去看它讓什麼變成假的:**

| 文件 | 現在為假 |
|---|---|
| `-mid` 的旗標說明 | 「起點超過結尾時會在 rc=0 下輸出空的——與『存在且為空的視窗』**無法區分**」 |
| 「正常路徑上不輸出任何東西」 | 現在會輸出一行 |
| 「錯誤輸出到 stderr,**恰好兩行**」 | 那則 WARN 是一行,而且只有英文 |
| `csv2view` 一節 | 仍把「`-mid` 起點超過結尾時給出錯誤而非空輸出」列為「尚未做到」 |

**這是同一個模式的第四次,而這次的間隔是幾小時。** AF(README 狀態表)、AN(我寫的
「每一條拒絕都會指名索引」)、AO(平行 RSS 的模型)、現在是 CN。

每一次的形狀都一樣:**加了一段文字,而沒有去作廢它所使之為假的東西。**

## CO. CR 行尾的偵測器,差一個位元組就不觸發(2026-08-20 修正,T115a–d)

csv2 有一個 CR-only 檔案的偵測器,訊息品質很好(`convert it first with: tr '\r' '\n' < file > file.lf`)。

而受測者構造出一個它抓不到的檔案:**以 CR 分隔、但最後有一個 LF**。結果是 0 筆紀錄、rc=0、
`-contains` 找不到任何東西,而 `--verify-index` 說 `index OK`。

**偵測器存在、訊息也寫好了,只是那個檔案剛好差一個位元組就不觸發。**

## CP. UTF-16 的檔案被靜默誤讀(2026-08-20 修正,T115e–g)

csv2 讀進一個 UTF-16 檔案、誤解它,然後把它的 BOM 寫進自己的輸出——**於是 csv2 產生了不是
合法 UTF-8 的位元組**。

那與這個工具對 round-trip 的立場相抵觸,而與文件怎麼說無關。

## 還有一條沒有通過驗證:O(1) 戳記,第二次被回報

受測者說那個戳記「比文件說的更強,因為它也用了 ctime」。

**我用 `os.utime` 還原 mtime(不動 ctime)量過,索引仍然被採信。** 若 ctime 有被檢查,它就
會被拒絕。這一條與第 44 回合那一條是同一個回報,而兩次都沒有通過驗證。

**同一個宣稱連續兩輪被提出、兩輪都推翻不了 README,值得記在這裡**——下一輪若再出現,可以
直接指到這一段,而不必再量一次。

Round 45. A negative environment knob makes csv2 die of SIGTRAP with nothing on
either stream -- a failure that looks like nothing at all, in a tool whose
entire premise is that failures must be loud. The same family of knobs then
behaves three different ways for bad values, one of which silently substitutes
the default and reports it under the variable's own name.

And the WARN added yesterday for CI falsified four places in the documentation,
none of which I went back to look at. Fourth instance of that pattern, this
time hours apart rather than days.

### CP 的回報有一半沒有通過驗證,而剩下的那一半才是真的

受測者說 csv2「把 UTF-16 的 BOM 寫進自己的輸出,於是產生了不是合法 UTF-8 的位元組」。

**輸出是合法 UTF-8。** NUL 也是合法的 UTF-8 碼位,而那正是 UTF-16 在位元組層看起來的樣子。

**但剩下的那一半是真的,而且更重要**:一個 UTF-16 檔案被靜默地當成 UTF-8 讀,rc=0,產出的
紀錄毫無意義。那與「位元組原樣往返」的承諾並不衝突——它就是那個承諾的結果——而問題在於
**沒有任何東西告訴拿著檔案的人,他讀到的不是他以為的東西**。

修法沿用這個工具已經有的那個形狀:CR 偵測器。`FF FE` 與 `FE FF` 不可能出現在 UTF-8 檔案的
開頭,因此看到它不是在猜;拒絕而不是轉換,理由與 CR 那條相同——**猜測編碼,正是一個工具
最後靜默產生出「看似合理而錯誤」的東西的方式。**

### CN:同一個模式的第四次,而這次間隔是幾小時

| | 加了什麼 | 沒有回頭作廢什麼 |
|---|---|---|
| AF | README 描述 `install.zsh` 的行為 | 狀態表裡的「尚未」欄 |
| AN | 「每一條拒絕索引的路徑都會指名它」 | 我沒有量過的那一半 |
| AO | 平行 RSS 的數字 | 那個模型本身(當天被 AR 推翻) |
| CN | `-mid` 的 WARN | 四處:`-mid` 說明、「正常路徑不輸出」、「錯誤恰好兩行」、`csv2view` 的待辦清單 |

**四次的形狀完全相同:加了一段文字,而沒有去看它讓什麼變成假的。**

而這一次多學到一件事:那則 WARN 是**一行、只有英文**,而那與這個工具裡每一則診斷一致——
「兩行雙語」屬於「結束一次執行」的那則訊息。**我原本以為那是不一致,查了程式才知道那是慣例。**
文件現在把那個分界寫出來了,而它原本從來沒有被寫下來過。
---

# 第 46 回合(2026-08-20)—— 把拒絕表逐條打一遍、刻意製造 rc=0 的錯誤答案

**這一輪找到目前為止最嚴重的一條,而它是這個工具自己造出來的那種失敗。**

## CQ. `-append --in-place` 弄壞它自己的索引,於是 `-contains` 在 rc=0 下給出錯的位址(2026-08-20 修正,T116a–d)

```console
$ csv2 --build-index -i a.csv                       # 1100 筆
$ csv2 -append "$(printf '1101,"two\nlines",x')" -i a.csv --in-place
rc=0
$ csv2 --verify-index -i a.csv
index MISMATCH: no_embedded_newlines: index says the file has none, but record 1101 spans lines
```

那筆被追加的紀錄是**合法的 CSV**——引號欄位裡的換行,正是這個工具存在所要處理的東西。而
就地追加的快路徑更新了索引的**筆數、偏移量與新鮮度戳記**,唯獨沒有動 `no_embedded_newlines`。

於是 O(1) 檢查通過了——**戳記是最新的,因為這條路徑剛剛才更新過它**——`-contains` 走上平行
路徑,而「被追加那一筆之後的第一個區塊邊界」以後的每一筆,編號都大了一。

受測者量到的後果:

```
$ csv2 -contains …                     1102:2
$ csv2 -get 1102:2 -i …                no such record; the file has 1101 records
```

**照著 README 自己那套「先找再改」的寫法做,值被寫進了錯的那一列**,rc=0,而稽核軌跡裡那
一筆對「位元組」是真的、對「意圖」是假的。

### 這是 T79 那個缺陷從另一扇門回來

T79 修的是「三個呼叫點設定 `no_embedded_newlines`,其中兩個傳常數」。這一次是第四個地方
——一條**編輯**索引而不是重建它的路徑,而那是唯一一條有這件事可以做錯的路徑。
`-append` 搭配 `-o`、以及 `-update`,都是對的,因為它們重建索引。

**一份索引宣稱了一個沒有任何東西重新推導過的檔案性質。** 一字不差,就是 T79 的那句話。

## CR. 同一格上的兩次 `-update`,第一次被靜默丟棄(2026-08-20 修正,T116e–g)

```console
$ csv2 -update 1:2 'FIRST' -update 1:2 'SECOND' -i u.csv --in-place
rc=0
$ csv2 -get 1:2 -i u.csv
SECOND
```

而這個工具對「`-update` 撞上同一次執行的 `-delete`」的拒絕,理由是:

> **「該編輯不會有任何效果,卻仍會被回報為已完成。」**

那句話**逐字描述了它在這裡做的事**。

值得對照的是「同一個 N 上的兩次 `-insert`」——那是**記錄在案的**行為,兩筆都會寫入,依書寫
順序。兩者的差別是真的:兩次插入產生兩筆紀錄,兩次更新只有一次會留下。

## CS. 一個沒有歸屬動詞的修飾符會被接受並忽略(2026-08-20 修正,T116h–j)

```console
$ csv2 -cell -r -i f.csv
rc=0
$ csv2 -insert 1 'z,z,z' -cell -i i.csv --in-place
rc=0                                    ← 那個「-insert 不可與 -cell 併用」的拒絕沒有觸發
```

`-cell` 與 `-col` 是修飾符,必須依附在一個動詞上。單獨出現時它們什麼也不做,而且不出聲。

而「`-insert -cell` 被拒絕」這件事因此是**位置性**的,不是語意性的:把 `-cell` 寫在兩個位置
參數之後就繞過去了。

**README 記過 multissh 被「被吞掉的選項」咬過一次,而這是同一個形狀。**

## 一條沒有重現:引數錯誤回報了一個不存在的位置

受測者說一個壞掉的 `-append` 引數會被回報成 `header row 0a (line 1), field 3`。

我這裡得到的是:

```
csv2: -append has 2 fields but the header has 3; csv2 will not pad or truncate to fit
```

**沒有位置,而且是對的。** 可能是它的構造不同,也可能是同一天稍早的某個修正順手改掉了。
記在這裡,因為若它再出現,這一段可以省下一次重新量測。

Round 46 found the worst defect so far, and the tool produced it itself: the
in-place append fast path updates an index's record count, offsets and
freshness stamp while leaving its `no_embedded_newlines` claim untouched. Append
a legitimate multi-line record and the index now asserts a property of the file
that nothing re-derived -- T79's sentence, word for word, arriving through a
fourth call site that EDITS an index rather than rebuilding one. The O(1) check
then passes because this path just refreshed the stamp, -contains takes the
parallel path, and following the README's own find-then-edit recipe writes into
the wrong row at rc=0.

### 而 T116 的 fixture 被同一個 zsh 陷阱弄壞了第三次

`local` 用在大括號群組(不是函式)裡,zsh 會拒絕;那個拒絕走 stderr,而群組的 stdout 仍然
寫進檔案,於是 fixture 是壞的、腳本照常往下跑。

**T108、T110,現在是 T116。** 前兩次我都修好了、也都在旁邊寫下了成因,而第三次照樣發生。

「寫下來」擋不住它。三處現在都在出事的那一行旁邊有註解,而那是目前唯一試過還沒失敗的做法
——雖然這句話在第二次之後我也說過。

### CQ 的修法:數換行

每一筆被追加的紀錄都恰好以一個換行結尾。因此 payload 裡的換行數若多於被追加的筆數,就代表
至少有一筆在引號欄位裡帶著換行——而那時 `no_embedded_newlines` 必須變成 false。

不用去解析那一列。**這條路徑之所以是快路徑,正是因為它不解析**;而讓它為了維持一個宣稱而
開始解析,會把它變成它原本要避開的那個東西。

## CT. 雙語編輯又只落地了一半,而這次是我在修 CP 的時候

第 46 回合的受測者指出:**UTF-16 與 CR 的拒絕只寫在中文 README 裡,英文版完全沒有。**
一個只讀英文的人不知道它們存在。

成因與 **AE** 一模一樣:一支同時改兩份檔案的 Python 腳本,在中文那半的 anchor 上 assert
失敗,而**寫入發生在腳本結尾**——於是兩份都沒寫。我重試時只補了中文那一半,因為那是我記得
還沒做的部分。

**AE 之後我寫下的結論是:「失敗之後的重試必須從頭再跑一次完整的腳本。」而我沒有照做。**

同一段時間裡還有第二處:我修掉了英文 `csv2view` 清單裡「`-mid` 起點越界要報錯」那一項
(它已經以 WARN 出貨),卻沒有動中文那一份。中文因此同時說「三件事」又只列了兩件。

### 這一條的修法不是「下次小心」

`T117` 現在比對兩份 README 引用的測試編號集合。一節在某一種語言裡寫著「由 T115 斷言」而在
另一種語言裡根本不存在,會立刻浮出來,**而且不必有人記得去檢查**。

那個不變式本來就會抓到這一次:英文缺 T115,中文有。

它另外還檢查第三件事——README 引用的每一個案例編號,在測試檔裡真的存在。那是反方向的漂移:
文字活得比測試久。

**兩次「雙語只落地一半」都是盲測受測者找到的,而這棵樹上沒有任何東西在看。現在有了。**

Bilingual edits keep landing on one side only, and both times it was a
blind-test subject who noticed. The cause is identical to AE: one script
editing both files, an assertion failing on the second file's anchor, writes
deferred to the end so NEITHER lands, and a retry that only covers the half I
remembered. AE's own conclusion was "a retry must re-run the whole script", and
I did not follow it. T117 now compares the case numbers cited by the two
READMEs, which would have caught this one, and does not depend on anyone
remembering.
---

# 第 47 回合(2026-08-20)—— 把每一個範例跑一遍、索引的每一種不一致、事前成本、可依賴性

受測者的結論值得抄下來:

> 「這個工具狀況良好。**它有一個洞,它知道那個洞,而它選擇了記錄它而不是守住它。**」

## CU. 每一個診斷範例都少了它真正會印出來的前綴

README 印的是:

```
DEBUG parallel: 9 chunks, 10 workers, chunk 512 bytes
```

實際印出來的是:

```
csv2: 2026-08-20T19:32:39.922+08:00 DEBUG parallel: 9 chunks, …
```

**照著印出來的形狀寫的腳本,一行都比對不到。** 兩份 README 加起來約十個這種範例。

而同一段的第一個例子在逐字執行時給出的是**相反的答案**:它展示 `parallel: 9 chunks`,而一個
44 bytes 的檔案得到的是 `single-threaded: file is 44 bytes, under CSV2_PARALLEL_MIN_BYTES`。
那個範例需要的環境變數沒有寫出來。

## CV. 「`records` 是讀了多少筆資料紀錄」在走索引時不成立

受測者量到:`-tail 1` 在讀了 12,288 bytes、只解析一筆之後,回報 `records:600000`。

**它是「抵達的紀錄編號」,不是「讀過的筆數」。** 對一個拿它來估算成本的人,那個差別是全部。

## CW. 「下一個讀完整個檔案的操作會寫回一份好的索引」與旗標說明互相矛盾

`-contains` 與 `-r` 各自讀完了 38 MB,而**兩者都沒有寫索引**。只有 `-tail` 與寫入類的操作會
——那正是 `--build-index` 那個旗標條目自己說的。

**同一份文件的兩節說了不同的事。**

## CX. `-contains` 的旗艦範例,少了它自己下一段所承諾的那個記號

範例展示被截短的值,而**沒有 `…[+N more chars]`**;緊接在它下方的句子寫著「csv2 會標記那個
截斷——絕不靜默」。

## 而第 4 類只有一條,它是一個論證,不是一個新缺陷

受測者把「被信任的過期索引 → 錯誤紀錄編號、rc=0」歸進第 4 類,而且說明了為什麼要這樣歸:

> 「這個工具的宗旨是『**其他任何情況都必須大聲失敗,而不是靜默產生一個半對的檔案**』。
> 一個 rc=0 的錯誤 `record:field` 位址,就是一個靜默的半對答案,而它出自那條 README 自己
> 指認為『唯一可能靜默出錯』的路徑。文件的回應是一段文字。**沒有旗標能說「未經證明的索引
> 就不要信」、沒有自動降級、也沒有 WARN——而 WARN 機制存在,還用在更小的事情上**
> (`-mid` 起點越界就有一個)。」

**它的前提有一半是錯的,而那一半正是重點。**

```console
$ csv2 -contains 'note 39999' -i z.csv          # 被信任的過期索引
40000:2                                          ← 錯
$ csv2 --no-index -contains 'note 39999' -i z.csv
39999:2                                          ← 對
```

**那個旗標存在,而且做的正是它要的事。** 缺的是:README 從來沒有把 `--no-index` 與這個風險
連起來。它被寫成一個機制(「絕不讀寫 sidecar」),而不是一個「你正在問的問題的答案」。

它的第二半則是對的:**在那個唯一可能靜默出錯的分支上,能提醒你的只有一行 DEBUG**,而一個
「起點越界的 `-mid`」拿到的是預設可見的 WARN。這個不對稱是真的。

Round 47's category 4 is one entry and it is an argument rather than a new
defect: the trusted-stale-index gap is documented and unguarded, while the WARN
machinery exists and is spent on smaller things. Half its premise is wrong --
`--no-index` is exactly the flag it says does not exist, and it returns the
right answer -- and that half is the point: the README presents `--no-index` as
a mechanism, never as the answer to the question a reader is actually asking.
---

# 第 48 回合(2026-08-20)—— 讓工具與自己矛盾、無人看管的 cron、可證偽的效能宣稱、監控包裝

## CY. 平行路徑把「區塊結束了」說成「輸入結束了」,而紀錄號也是錯的(2026-08-20 修正,T118)

```console
$ printf 'pkg,note\ntext,text\nzlib,"has a\nraw newline"\nzstd,ok\n' > r.csv2

$ csv2 -r -i r.csv2
csv2: record 1 (line 3), field 2: a raw newline inside a cell; .csv2 keeps one
      record per line, so newlines must be written as \n          ← 正確

$ CSV2_PARALLEL_CHUNK_BYTES=8 csv2 -contains ok -i r.csv2
csv2: record 3: the input ends inside a quoted field -- the closing quote is
      missing. The record is incomplete; pass --truncate-partial to discard it.
```

**三件事同時錯了:**

| | |
|---|---|
| 診斷 | 沒有任何引號未關閉;那是一個 `.csv2` 裡不合法的裸換行 |
| 位置 | 問題在第 1 筆,訊息說第 3 筆 |
| 補救 | `--truncate-partial` 在這裡什麼也不做,而若它真的作用了,它會丟掉一筆**完整**的紀錄 |

而同一個檔案在 chunk ≥ 16 時得到的是正確訊息。**同一支解析器對同一個檔案的內容,說了兩種
互相矛盾的話,取決於一個環境變數。**

### 成因:結束的是「區塊」,不是「輸入」

平行工作者只看得到自己那一塊。當一個區塊邊界落在引號欄位中間,那個工作者讀到自己的結尾時
仍在引號裡,於是報出「輸入在引號欄位中結束」——**而輸入根本沒有結束,是它的視野結束了。**

`CSV2_PARALLEL_CHUNK_BYTES=8` 顯然是荒謬的設定,但那個機制不是:預設 4 MiB 之下,任何一個
大於 4 MiB 的引號儲存格都會產生同一件事。真正的觸發條件是「一個宣稱一筆一行、而實際上不是
的檔案」——而那正是平行路徑所依賴的前提。

**兩者都以 1 結束,所以這是一次大聲的失敗配上一個錯的故事**——是壞掉的種類裡最不糟的一種。
但受測者說得對:**「解析器對一個檔案的內容與自己矛盾」正是這個工具的核心能力所在。**

## 而第 4 類的另一條,是第 47 回合那個論證的再次提出

「被信任的過期索引 → rc=0 的錯誤紀錄編號」。受測者這次明白寫出它為何仍歸在這一類:

> 「被記錄在案並不等於沒有壞。在一個 19.5 MB 的檔案上、沒有任何環境變數、沒有任何不尋常的
> 旗標,`csv2 -contains` 與 `csv2 -get` 對同一個儲存格給出互相矛盾的事實,兩者都是 rc=0,
> 而那個位址會餵給 `-update` 去覆寫錯的那一筆。」

這與第 47 回合是同一個論證,而它上一次促成的是文件修正(把 `--no-index` 寫成那個問題的答案)。
**連續兩輪、兩個獨立的受測者提出同一件事,本身就是一項資料**:那一段文件說服不了讀者,
而那通常代表要改的不是文字。

Round 48. The parallel path tells a different story about the same file
depending on a chunk-size environment variable: a worker whose chunk boundary
lands inside a quoted field reports that the INPUT ended inside a quoted field,
with the wrong record number and a remedy that would discard a complete record.
What ended was the worker's view, not the file. Both paths exit 1, so it is a
loud failure with a wrong story -- the least bad kind of broken -- but a parser
contradicting itself about what a file contains is this tool's core competence.

### CY 的修法不是換一句更好的話

一個在引號中間結束的區塊,只代表一件事:**這個檔案不是一筆一行**,而那正是格式或索引交給
平行路徑的前提。

於是這次執行做這個工具在其他每一處對「前提被推翻」所做的事——**丟掉它、改用掃描**。兩條
路徑因此說法一致,因為說話的是同一段程式。

那則舊訊息仍然存在,而且仍然正確——對一個**真的**在引號欄位內結束的檔案(T118d 守著它)。
它原本唯一的錯,是被說給一個「還有下文」的讀者聽。

## CZ. `-append` 不再是 O(1),而說它是 O(1) 的是我在第 43 回合之後沒改的文件

```
1,877,798 bytes   0.07 s
8,177,798 bytes   0.24 s
34,577,800 bytes  0.92 s
```

**完全線性。** 受測者在一個 591 MB 的檔案上量到「寫 6 個位元組花 11.4 秒」。

成因是我自己的修正:第 43 回合修 **BB** 時,我讓就地追加**每一次都驗證整個檔案**——因為
「最後一筆不完整的檔案」不能安全地被追加,而沒有便宜的方法可以知道。那個交換是對的:

> 另一個選項是「一次被回報為成功的寫入,產生一個這個工具自己拒絕讀取的檔案」。

**但我沒有回頭去改那三處說它是 O(1) 的文件。** 旗標說明、狀態表、以及與 PostgreSQL 的比較
那一節,全都還寫著 O(1)。

**這是同一個模式的第五次**(AF、AN、AO、CN,現在是 CZ):**做了一件正確的事,而沒有去作廢
它所使之為假的東西。** 而這一次被作廢的不是一句描述,是一個**效能承諾**——那是有人會據以
決定「要不要在 cron 裡對一個 591 MB 的檔案每分鐘跑一次」的東西。

三處現在都寫出實測數字,以及那個交換本身。

## DA. 整個工具裡唯一一則三種形狀都不符合的訊息

```
csv2: warning: cannot write log file nolog.log; continuing / 警告：無法寫入 log 檔，操作照常繼續
```

README 記載了三種形狀:錯誤是**恰好兩行**、英文在前中文在後;WARN 是**一行、只有英文**;
而每一行診斷都以 `csv2: <ISO-8601 時間戳> 層級 ` 開頭。

**這一則三種都不是**:一行同時帶著兩種語言、以 ` / ` 相連、沒有時間戳、沒有層級記號,而且
用小寫的 `warning:`。

受測者是在寫「給監控系統用的包裝腳本」時撞到的,而它指出了要害:**這一則訊息伴隨的是一次
rc=0 的執行,因此剖析錯它,就等於完全錯過它。**

它不能直接走 `Logger.warn`——那會同時寫進 log 檔,而剛剛失敗的正是那個 log 檔。因此現在
以相同的形狀組出來,只送到 stderr。

`-append` stopped being O(1) when I fixed BB in round 43 -- the in-place path
now validates the whole file before appending, because a file whose last record
is incomplete cannot be safely appended to and there is no cheap way to know.
The trade was right. Not going back to the three places that promise O(1) was
not. Fifth instance of that pattern, and the first where what was falsified is
a performance promise rather than a description -- the kind of thing someone
decides a cron schedule on.
---

# 第 49 回合(2026-08-20)—— 可量測的句子、三條路做同一件事、每一個數字的邊界、兩份 README 的決策差異

## DB. `-insert 0` 靜默丟掉那一列,而稽核軌跡替它背書(2026-08-20 修正,T119)

```console
$ csv2 -insert 0 'z,z,z' -i g.csv --in-place -log L.log
rc=0                       stderr 0 bytes      檔案逐位元未變

$ grep wrote L.log
2026-08-20T20:43:42.230+08:00 INFO  wrote 2 records, 3 fields, atomic rename OK
```

**「寫了 2 筆、3 欄、atomic rename OK」——而那一列從未進去。** `-insert -1` 也一樣。

而每一個同輩動詞都拒絕 0:

```
-delete 0,0     csv2: -delete takes N or a,b
-head 0         csv2: -head 0: a count must be at least 1
-mid 0,2        csv2: -mid: a must be >= 1; records are numbered from 1
-update 0:1     csv2: -update: expected r:c, got "0:1"
```

**上界有檢查**(`-insert 11` 在 10 筆的檔案上會被拒絕),**下界沒有**。而文件說的是
「合法範圍是 `1..N`」——那句話是我第 43 回合寫的,它描述的是應然,而程式只做了一半。

在批次裡它更糟:**丟掉自己那一列、套用其餘的**,於是產生一個部分完成的結果,rc=0。

受測者的話:

> 「這是一次靜默的、看起來成功的、半對的寫入,而且有一筆稽核紀錄替它作證——正是 README
> 前兩頁說 csv2 是為了終結它而存在的那種失敗。」

## DC. 中文訊息裡夾著沒翻譯的英文,而它們有一半是我今天寫的(2026-08-20 修正,T120)

```
csv2：record 1 (line 2) 有 2 欄…
csv2：…無法使用：stale: the data file changed。
csv2：…its own checksum does not match (damaged)。
```

後兩則裡那些英文,是我在 CG／CH 修正時加的 `lastDiscardReason` 字串——**我只寫了英文,然後
把它插進兩種語言的訊息裡。**

「錯誤恰好兩行、英文在前中文在後」這個契約**依行數成立,依語言不成立**。

## 而第 1 類裡有一條也是我的

英文版的 `csv2view` 一節現在說「csv2 必須先具備的三件事」,而它只列了兩件——因為我在第 47
回合移走了第三件,卻沒改那個數字;中文版我當時改成了「兩件」。

**同一次編輯,兩份檔案,一份改了數字一份沒改。** 與 CT 是同一天的同一個模式,只是方向相反。

Round 49. `-insert 0` discards its row at rc=0 with an audit entry saying the
write happened -- the exact failure this tool's first two pages say it exists to
end -- while every sibling verb refuses zero. The upper bound of the documented
`1..N` is enforced and the lower is not.

### DB 的修法要連「批次」一起管

`-insert 0` 單獨出現時只是丟掉那一列;但在批次裡,它會丟掉自己那一列、**套用其餘的**,
於是產生一個「部分完成」的檔案,rc=0。

因此拒絕發生在**引數解析時**,而不是在套用編輯時——整批一起被擋在任何寫入之前。
T119e/T119f 釘住的正是這一點:含有 `-insert 0` 的批次,其他編輯也不會被套用。

### DC 的成因值得說清楚:一個只寫了一次的字串,被用了兩次

`lastDiscardReason` 是我在 CG／CH 修正時加的,而我只寫了英文。呼叫端把它插進一則雙語兩行
訊息的**兩**半裡,於是中文那一行讀起來是:

```
csv2：索引 … 存在但無法使用：stale: the data file changed。
```

**「恰好兩行、英文在前中文在後」依行數成立、依語言不成立。**

現在它是一對 `(en, zh)`。而 T120b 斷言的是「英文那句**不在**中文行裡」——只斷言「中文在」
的話,一行同時含有兩者也會通過。
---

# 第 50 回合(2026-08-20)—— 把每一個旗標放到它不該在的位置

## DD. 一個旗標被寫進了你的資料

```console
$ csv2 -update 1:1 -t -i f.csv --in-place
rc=0
$ csv2 -get 1:1 -i f.csv
-t
```

`-append --json` 會追加一筆內容是 `--json` 的紀錄。

**這是這個工具的招牌失敗——以 0 結束、輸出看似合理的垃圾——而它是從自己的引數解析器進來的。**

而 README 引用過 multissh 被「未知選項被當成主機名吞掉」咬過的事,作為「未知旗標一律視為
錯誤」的理由。**那條原則本來就在,只是停在「未知」旗標上。**

修法要精確:**只擋已知旗標**,不是「所有以減號開頭的東西」——`-update 1:2 -5` 存的是一個
負數,必須繼續能用。而「值本身就是旗標名」的情況需要一條真的存在的出路,因此加上 `--`:
`-update 1:1 -- -t`。

那份 `KNOWN_FLAGS` 清單由 **T121h** 對照解析器自己的 `case` 檢查——一份放在 switch 旁邊的
名稱清單,正是那種會漂移的東西。

## DE. 一個旗標給兩次,後者靜默取代前者——而其中一個有安全後果

```console
$ csv2 -hash note -hash b -keyfile k.bin -i f.csv -o h.csv -t
rc=0
$ head -1 h.csv
a,b:hmac:76a06e81,note          ← note 是明文
```

**那個檔案存在的全部目的,就是讓 `note` 被遮蔽。**

README 明說編輯動詞「可重複、會累加」,而其餘旗標那條相反的規則從來沒有被寫出來——這讓
「後者取代前者」不只是意外,而是會主動誤導人。

現在 `-i`、`-o`、`-contains`、`-head`、`-tail`、`-mid`、`-get`、`-hash`、`-encrypt`、
`-decrypt`、`-keyfile`、`-log`、`--headers` 給兩次都會被拒絕,訊息裡指名可重複的是哪四個。

## DF. 兩組不可能同時成立的旗標,只有一組被檢查

```console
$ csv2 -update 1:1 'Z' -i ip.csv --in-place -o out.csv
rc=0     ip.csv 逐位元未變     out.csv 被寫出     log 記下了那次編輯
```

`-o` 與 `-so` 是文件裡明訂互斥的;`-o` 與 `--in-place` 的互斥程度完全一樣,而沒有被檢查。
一個要求「就地編輯」的呼叫端,拿到的是 rc=0、一筆稽核紀錄,以及一個沒有被動過的檔案。

同一族的另一個:`--build-index --no-index` 會被當成矛盾拒絕,而 `--verify-index --no-index`
不會——**它讀了 `--no-index` 明令不讀的那個 sidecar,並回報 `index OK`。**

## DG. 稽核軌跡的總結行,描述的是輸入

```console
$ csv2 -delete 1,2 -delete -col 7 -i x.csv --in-place -log W.log
$ grep wrote W.log
wrote 22 records, 7 fields, atomic rename OK
$ csv2 -r --json -i x.csv | tail -1
{"meta":{"records":20,…}}          ← 而且是 6 欄
```

**兩個數字都在描述讀進來的東西**,而那一行是這份軌跡裡「總結結果」的唯一一行——它自己
宣稱的工作,正是記錄改了什麼。

## 而 T122d 第一版通過的理由是錯的

它斷言 `--verify-index --no-index` 會被拒絕,而它在**未修正的建置上也通過**——因為那個
fixture 沒有索引,於是 `--verify-index` 是因為「找不到索引」而失敗的,與 `--no-index`
毫無關係。

現在它先 `--build-index`,並且多了一條 T122d0 斷言「索引存在時,單獨的 `--verify-index`
會成功」——把那個前提本身也釘住。

Round 50 put every flag where it did not belong. The worst: a known flag in a
data position was written into the file at rc=0 -- this tool's founding failure
arriving through its own argument parser, in a document that cites multissh
being bitten by a swallowed option as the reason unknown flags are always an
error. The principle was there and stopped at UNKNOWN flags.
---

# 第 51 回合(2026-08-20)—— 拒絕會不會留下痕跡、拿不到金鑰時能拿到什麼、壞檔案能救回多少

**這一輪找到的是目前為止破壞性最大的一條,而它只需要一個格式完全正確的指令。**

## DH. 對已加密的欄位下 `-hash`,永久銷毀資料,rc=0,不印任何東西(2026-08-20 修正,T124a–e)

```console
$ csv2 -encrypt status -keyfile k.bin -i p.csv -o e.csv -t
$ head -1 e.csv
pkg,status:enc:2da3ce42:J37wDKapSLbFPwOg4wb8tQ==

$ csv2 -hash status -keyfile k.bin -i e.csv --in-place
rc=0                                        ← 什麼都沒印
$ head -1 e.csv
pkg,status:hmac:3bb1e58f                    ← :enc: 與它的 salt 一起沒了

$ csv2 -decrypt all -keyfile k.bin -i e.csv -o back.csv -t
csv2: no encrypted columns found
```

**密文被單向雜湊掉,`:enc:` 標記連同 salt 被覆寫,而正確的金鑰救不回來。**

README 說:「**對一個已經標記過的欄位再次遮蔽會被拒絕,而不是疊加。**」——那句話是假的。
`-encrypt` 對已加密欄位確實有守衛(「column X is already encrypted」),而 `-hash` 沒有。

受測者的話:

> 「這是這個工具明言的頭號大罪,由一個格式完全正確的指令執行完成。」

## DI. 而反方向會產生一個「對自己說謊」的檔案(2026-08-20 修正,T124f–i)

```console
$ csv2 -encrypt status -keyfile k.bin -i h.csv --in-place    # h.csv 的 status 是 :hmac:
rc=0
$ head -1 h.csv
pkg,status:enc:bc4a7672:UusICvta3FyJ8JqIdw+bSA==
```

`-decrypt` 之後會交還一堆十六進位摘要,**掛在一個乾淨的欄名底下,沒有任何東西標記它們是
摘要**。資料沒有被銷毀,但那個檔案現在宣稱了一件不成立的事。

## DJ. `--truncate-partial` 丟掉的不是「一筆」,而是引號打開之後的全部(2026-08-20 修正,T125)

```console
$ cat t.csv                    # 10 筆，引號在第 1 筆就打開
a,b
1,"opens here
2,ok2
...
10,ok10

$ csv2 -r --truncate-partial -i t.csv | wc -l
0                              ← 一筆都不剩
rc=0                           stderr 空無一物
```

文件把它描述成丟棄「**一筆**不完整的紀錄」。從解析器的角度那確實是一筆——但那一筆裝著
其餘九筆的文字。

**而 WARN 機制存在,還為一個小得多的意外而觸發**(起點越界的 `-mid`)。這裡沒有。

## DK. 「輸入在引號欄位內結束」的紀錄編號,差了標頭列數(2026-08-20 修正,T126)

受測者量到:在一個 4 筆的 `.csv2` 上,它指名第 6 筆。那則訊息用的是
`recordsEmitted + 1`,而 `recordsEmitted` 把標頭列也數了進去。

README 說:「錯誤裡的紀錄編號是一個真的位址……它數的是資料紀錄。」

Round 51 found the most destructive defect so far, and it needs one
well-formed command: `-hash` on an already-encrypted column hashes the
ciphertext one way, overwrites the `:enc:` marker together with its salt, exits
0 and prints nothing. The correct key does not help afterwards. The README says
re-masking an already-marked column is refused rather than layered; the guard
exists for `-encrypt` and not for `-hash`.

### DH／DI:兩個守衛各自只看自己那一種標記

```swift
for c in cols where hashMarkerBase(...) != nil { ... }   // -hash 只找雜湊標記
for c in cols where EncMarker.parse(...) != nil { ... }  // -encrypt 只找加密標記
```

**兩者都不看對方的。** 而 README 承諾的是那條通則:「對一個已經標記過的欄位再次遮蔽會被
拒絕,而不是疊加。」——一條**通則**,被實作成兩個各自只認得自己的特例。

拒絕訊息必須說出理由,因為理由就是重點:**這是唯一一個「少了它就救不回來」的拒絕。**

### DK 的成因:修正就在上面幾行,而這個呼叫點沒有用它

`faultAt` 自第 38 回合的 CC 起就已經扣掉標頭列數了。而「輸入在引號欄位內結束」那一則,
一直沿用原始的 `recordsEmitted + 1`。

**同一個檔案裡,同一個偏移,修好了一處、漏掉一處。** 那與 T79(三個呼叫點、兩個傳常數)、
CQ(第四個呼叫點)是同一個形狀,而這次只隔了十幾行。

### DJ 為什麼用「位元組」而不是「筆數」

從解析器內部看,被丟掉的文字**就是一筆**紀錄——未終止的那一筆。去數「讀者本來會在裡面看到
幾筆」,等於去解析一段剛剛被宣告為解析不了的文字。

位元組是這裡唯一誠實的量度,而訊息把那個推論也說出來:「若引號很早就打開,那就是它之後的
全部。」

## DL. 一個會隨機失敗的測試,而失敗的理由與它所斷言的事無關

T100c 斷言「解密的 log 不帶還原出來的明文」,做法是:

```zsh
printf 'pkg,secret\na,s1\nb,s2\n' > "$TMP/t100.csv"
...
if grep -q 's1' "$TMP/t100.log"; then bad ...
```

而 log 的第一行是**呼叫方式**,裡面含著完整路徑:

```
INFO  csv2 -decrypt all -keyfile /…/.test_csv2.Xs1abc/t100.key -i …
```

`mktemp -d .test_csv2.XXXXXX` 產生六個英數字元。**幾百次執行裡就會有一次含 `s1`**,於是
那個案例為了一個與明文毫無關係的理由失敗。

它在 2026-08-20 觸發了一次:那一次執行有一條失敗,而緊接著的三次都是零失敗。

**一份會亂叫的測試比沒有測試更糟**——它會侵蝕對整套測試的信任,而信任正是那 569 條斷言
唯一的用途。明文現在是 `PLAINTEXT-CANARY-ONE`,一個不可能出現在別處的記號。

掃過整份測試檔找同類:其餘「短字串」比對的都是**指令輸出**(報告位址、解密後的檔案內容、
錯誤訊息),不是含有隨機路徑的檔案。只有這一個。

## 而那次 commit 的訊息說了「零失敗」

我在同一條指令裡跑測試並提交,訊息是事先寫好的。那次執行實際顯示 568 / 1。

**訊息裡的數字沒有被那次執行證實,而它讀起來像是被證實了。** 這與 T69 守的是同一類東西
(文件裡會漂移的數字),只是 T69 看不到 commit 訊息。

沒有機械化的辦法可以擋這一條——commit 訊息不在任何測試的視野裡。能做的只有:**先看完
測試結果,再寫那個數字。**

A test that fails at random, for a reason unrelated to what it asserts. T100c
greps the decrypt log for the plaintext `s1`, and the log's first line is the
invocation, which carries the full path -- including a temp directory named by
six random alphanumerics. One run in a few hundred contains `s1`. It fired
once on 2026-08-20: that run was 568/1 and the next three were 569/0. A suite
that cries wolf stops being read, and being read is the only thing 569
assertions are for.

And the commit message for that run claimed zero failures. The suite and
the commit went out in one command, with the number written in advance. Nothing
mechanical can catch that -- a commit message is outside every test's view --
so the only remedy is to read the result before writing the number.

### 而 T69a 抓到的正是這一段

我在寫「那次執行是 568 / 1」時,又把一個會過期的數字寫進了文件——**而 T69 存在的理由就是
那個**。它在 WSL 與 Windows 上失敗,在 macOS 上沒有,因為我在 macOS 上跑測試的時間點早於
我加上那段文字。

**還有一件事因此浮出來:guest 的 payload 不含 `todo/`**,所以 T69 在 guest 裡根本看不到
`known-defects.md`——它在那裡是一個較弱的檢查。三個平台通過、一個平台失敗,而失敗的那兩個
才是看得到全部檔案的。

T69a caught this very section: writing "568 / 1" put another number that will
go stale into a document, which is precisely what T69 exists to stop. It failed
on WSL and Windows and not on macOS, because the macOS run happened before the
text was added -- and it surfaced something else: the guest payload does not
include `todo/`, so T69 cannot see this file there at all. Three platforms
green and one red, and the red ones were the ones that could see everything.
---

# 第 52 回合(2026-08-20)—— 刻意破壞再試著救回、保真宣稱的極端輸入、動詞兩兩併用

受測者的總結值得原樣抄下:

> 「資料路徑是真的優秀——26 個惡意值在 `--json`、`-get`、`.csv2` 跳脫與一次 308 區塊的平行
> 搜尋之後,原樣存活;加解密逐位元往返。**壞掉的是那套「告訴你發生了什麼」的機制。**
> 這個工具的整個論點是『靜默的半對輸出是敵人』。**而那份沉默,現在住在它的遙測裡。**」

## DM. 跳脫器漏掉 CR-LF 這一對,而它是我這次 session 寫的(2026-08-20 修正,T127)

```console
$ csv2 -contains "$(printf 'needle\r\n2026-01-01T00:00:00+00:00 INFO  csv2 -delete everything')" \
       -i f.csv -log L.log
$ cat L.log
2026-08-20T22:55:51.127+08:00 INFO  csv2 -contains needle^M
2026-01-01T00:00:00+00:00 INFO  csv2 -delete everything -i f.csv -log L.log
```

**單獨的 `\n` 被正確跳脫(1 行);`\r\n` 直接漏過去(2 行)**,而第二行整行由輸入決定,
連它的時間戳都是。

AI／AJ 關掉的那個偽造,從 CRLF 回來了——**而且只需要一次 `-contains` 讀取,完全不需要對
資料有寫入權限。**

### 成因,以及它的諷刺

```swift
for ch in s {
    switch ch {
    case "\\n": ...
    case "\\r": ...
```

**Swift 的 `Character` 是 grapheme cluster,而 CRLF 是「一個」。** 於是它兩個 case 都不匹配。

而 README 自己就警告過這件事——在 `--pretty` 那一節:「那個寬度是 grapheme cluster 加上
emoji presentation,**不是**逐 code point 查 UAX #11」。**同一個語言性質,同一份文件裡寫過,
而我在寫跳脫器時撞了上去。**

### 一個缺陷,三個保證

| 管道 | 被打破的保證 |
|---|---|
| `-log` | 「一筆是一行」——而多出來的那一行是偽造的 |
| 定位報告 | 「一個命中一行」——一個命中變成兩行,於是 `cut -f1` 拿到碎片 |
| stderr | 「錯誤恰好兩行,英文在前中文在後」 |

第二項最貼近本專案的招牌失敗:**它發生在這個工具自己推薦的腳本介面上。**

`reportEscape` 與 `lineEscape` 是同一個形狀,所以兩者都有這個洞。

Round 52. The diagnostic escaper misses a CR-LF pair, because Swift's
`Character` is a grapheme cluster and CRLF is one of them -- so it matches
neither the `\n` case nor the `\r` case. A bare LF escapes correctly; `\r\n`
walks straight through. One defect, three broken guarantees, and a live
audit-trail forgery reachable from a pure read with no write access. The README
warns about exactly this language property, for `--pretty`, a few hundred lines
away from where I wrote the escaper.

## DN. `--build-index` 站在一個編輯動詞旁邊,索引做了,編輯沒做(2026-08-20 修正,T128a/b)

```console
$ csv2 -update 1:2 'CHANGED' --build-index -i b1.csv --in-place
index built: 2 records, stride 256, 1 grid points
rc=0
$ csv2 -get 1:2 -i b1.csv
x                                  ← 那個編輯從未發生
```

`--build-index` **取代**了動詞,而不是加在它旁邊。搭配 `--in-place` 時完全靜默:什麼都沒印,
rc=0,而使用者以為自己改了一格。

`--build-index --no-index` 會被當成矛盾拒絕。`--build-index` 與一個編輯動詞併用,同樣不可能
兩件都做——而它沒有被拒絕。

## DO. `-get` 搭配 `-encrypt`,吐出一段永遠解不開的密文(2026-08-20 修正,T128c)

```console
$ csv2 -get 1:2 -encrypt b -keyfile k.bin -i g.csv
Vjse+Fx4A+B7W/i3CwVWnA7XeZI8SY5g5rDxWQQ=
rc=0
```

**沒有 salt、沒有指紋、沒有標記。** 那段密文所依賴的 salt 只存在於「檔案標頭」裡,而 `-get`
不寫檔案標頭——它印一格。於是輸出的是一段沒有任何東西能還原的位元組。

`-get` 對 `--json`、`--pretty`、`-t`、`-rownum` 都有「被忽略的旗標會被拒絕」的守衛,訊息還
寫得很好。`-encrypt` 不在那張清單上。

## DP. `--in-place` 在 symlink 上,改的是別的東西(2026-08-20 修正,T129)

```console
$ ln -sf g.csv link.csv
$ csv2 -update 1:2 'Z' -i link.csv --in-place
rc=0
$ test -L link.csv && echo symlink || echo "not a symlink"
not a symlink                      ← 連結被換成了一般檔案
$ csv2 -get 1:2 -i g.csv
x                                  ← 而它本來指向的那個檔案，沒有被動過
```

**使用者要求就地編輯,而得到的是:連結不見了、目標沒變、rc=0。**

同一族:一個 mode 444 的唯讀檔會被成功寫入(因為 rename 看的是目錄權限,不是檔案權限),
**而且模式在過程中變成 644**。硬連結同樣會被斷開。

這三件都是「暫存檔 + rename」的內在後果,而文件把 temp+rename 寫成一個**保證**
(「讀取端永遠看不到寫到一半的檔案」),從來沒有寫它的代價。

## DQ. `--include-headers` 沒有 `-contains` 時被靜默忽略(2026-08-20 修正,T128d)

它的三個同輩(`--a1`、`--physical`、`--filter`)在同樣情況下都會拒絕。

Round 52's remaining four are all "accepted, did something other than what was
asked, rc=0": --build-index replaces an edit verb instead of joining it; -get
with -encrypt emits ciphertext whose salt lives only in a file header that -get
does not write; --in-place on a symlink replaces the link and leaves the target
untouched, and on a read-only file succeeds while changing the mode; and
--include-headers without -contains is ignored where all three of its siblings
refuse.

### DP 的修法分成兩半,而其中一半刻意沒有做

**symlink**:`--in-place` 的輸出路徑改為解析過 symlink 的路徑。只解析「輸出」——輸入保留
呼叫端打出來的那個路徑,好讓訊息指名的是他問的那個檔案,而不是一個他從未見過的。

**模式**:rename 之前把原檔的權限位元套到暫存檔上。一個 0600 的檔案原本會被改寫成 0644
——一個「工作就只是改一格」的操作,悄悄改變了誰讀得到它。

**唯讀(0444)仍然會被改寫,而那是刻意的。** rename 需要的是「目錄」的權限,它從來不看那個
檔案;要尊重檔案的唯讀位元,得在寫入前自己檢查,而那會讓 csv2 對「一個唯讀檔案在一個可寫
目錄裡」這件事有意見——那是它不該有的意見。**還原模式擋住的是「悄悄放寬誰讀得到」,
那才是會把資料交給別人的那一半。** 硬連結同樣仍會被斷開,理由相同。

這三件都是 temp+rename 的內在後果,而文件把 temp+rename 寫成一個保證,從來沒有寫它的代價。
現在寫了。

---

## DR. 一個測試,量不到它要保護的那件事——而它保護的地方正好沒有 `stat`(2026-08-20 修正,T129d/T129e)

T129d 在 macOS 上通過,在 aarch64 guest 上失敗,而程式兩邊做的事一模一樣。失敗的是量測手段:

```
guest # stat -c '%a' /tmp/m.csv
/bin/sh: stat: not found
guest # zsh -c "zmodload -F zsh/stat b:zstat"
（空,模組不在）
```

這份 busybox 沒有把 `stat` applet 編進去,guest 的 zsh 也沒有 `zsh/stat` 模組。於是
`file_mode` 兩條分支都給不出東西,比較的是 `""` 對 `"600"`。

**而在此之前它更糟。** 原本寫成:

```zsh
stat -f '%Lp' "$f" 2>/dev/null || stat -c '%a' "$f"
```

BSD 與 GNU 的 `stat` 都收 `-f`,而它們用它表達相反的意思:在 macOS 是模式格式,在
Linux 是「檔案系統狀態」。GNU 那個會先把一整段檔案系統資訊印到 **stdout**,然後才以 1
結束——於是 `A || B` 兩半都跑了,`$()` 把兩份都收下,比較的是一大段文字。`2>/dev/null`
蓋掉的,正好是唯一會說出真相的那一句。

修法有兩層:只問每一個 `stat` 它聽得懂的那一句、並要求答案「長得像一個模式」;都拿不到
時,退回每一個 Unix 都有的那份清單(`ls -ld` 的九個權限字元)。

**第二層本身帶著同一個病:那條後備只在「沒有 stat」的地方會被用到,也就是只在沒有東西
能檢查它的地方。** 因此另外加了 T129e——在每一個兩者兼具的平台上,把後備讀到的模式與
`stat` 讀到的對起來。一個解錯的 rwx 解碼器,不該一路潛伏到唯一依賴它的那個地方才發作。

順帶記下:過程中我用了 guest 上一份 14:33 的舊二進位去 probe,看到 644,並一度認定
「`copyMode` 在 Linux 上無效」。那是錯的——同一輪用 Swift 直接測 `stat`/`chmod`,兩者
在 guest 上都正常。**用一份不知道從哪來的二進位去證明一件事,證出來的是那份二進位。**

T129a–d 在 Windows 上改為 SKIP 並寫明理由:MSYS2 的 `ln -s` 在未設 winsymlinks 時是複製,
沒有連結可保留;它回報的模式位元是覆在 ACL 之上、形似 POSIX 的虛構。`copyMode` 在那裡
本來就被編譯掉。

---

## DS. Windows 的驗證有四次是對著另一個目錄做的(2026-08-20 修正於 multissh 端)

不是 csv2 的缺陷,是**把 csv2 送上 Windows 的那條路**的缺陷;記在這裡,因為它讓
「Windows 已驗證」這句話連續四回合為假。

`helper/upgrade_nodes_csv2.zsh` 每次都回報:

```
windows:
  是 checkout，將 pull
  commit: 7607bb9
  build: ok
  install: ok
  verified: C:/Users/lowei/AppData/Local/csv2/csv2.exe IS the build just made
```

而節點始終落後四個 commit。**每一行都是真的,只是講的不是同一個目錄。**

那個 session 設了 `MSYS2_ARG_CONV_EXCL=*`,它把「MSYS2 在參數交給原生程式前改寫路徑」
整個關掉。於是:

```
cd /c/Users/lowei/proj/csv2       shell 內建，看到的是真本
git -C /c/Users/lowei/proj/csv2   原生程式，看到的是 C:\c\Users\lowei\proj\csv2
```

而第二個路徑底下**真的有一棵樹**——更早某次同樣未轉換的 `git clone` 在那裡建立的,
之後每一次 pull 都把它更新到最新。狀態判斷問的是 `git -C`,得到「是 checkout」;
pull 推進的是幻影;`cd $dir` 之後建置的是真本、而它是舊的;最後那道身分檢查拿這份舊
建置去比 shell 會執行的那個檔案,**相符**——因為兩者都是舊的。

這是本專案自己的測試在 2026-08-19 已經撞過一次的同一個變數:`MSYS2_ARG_CONV_EXCL=*`
讓 276 個 Windows 測試以「cannot open input file」失敗,`test_csv2.zsh` 因此在
Windows 上會先 unset 它。**同一個變數、同一個原因、同一台機器,而修正只落在其中一邊。**
那是本專案最常犯的那一類:一條想清楚了、卻只套用到它成立之處的一部分。

修法:遠端區塊開頭 unset 該變數、狀態判斷與 pull 都改走 `cd`、pull 印出
`before -> after`,好讓「什麼也沒做」不能再假裝成一次升級。

順帶:那段遠端指令在一個雙引號字串裡,**註解裡的反引號一樣會開啟命令替換**——
`git -C <posix path>` 於是被當成重導向來解析,`parse error near '>'`。

---

## DT. 我修 DP 的那一行,把 O(1) 的 append 快路徑關掉了——而測試還在說它活著(2026-08-21 修正,T43g/T43h)

DP 的修法是讓 `--in-place` 的輸出路徑改為解析過 symlink 的路徑。而快路徑的守衛是:

```swift
guard o.output == o.input else { return false }   // canUseAppendFastPath
```

**兩個字串。** `resolvingSymlinksInPath()` 不只解 symlink,它還會把路徑正規化:相對路徑
變成絕對路徑,macOS 上 `/private/tmp/...` 變成 `/tmp/...`。於是只要輸入不是「已經是正規
形式的絕對路徑」,`o.output` 就不再等於 `o.input`,快路徑靜默退回全檔重寫。

重現(20 MB、40 萬筆):

```
$ csv2 -append '9,nine,pad' -i ap.csv --in-place -log ap.log
0.48s user   ← 與整檔重寫同一個量級
$ tail -1 ap.log
INFO  wrote 400002 records, 3 fields, atomic rename OK   ← 全檔重寫那條路的訊息
$ grep -c 'append fast path' ap.log
0
```

而 T43d 依然通過,因為它傳的是 `$TMP/big_o.csv`——一個剛好已是正規形式的絕對路徑。
**那個測試釘住的是「快路徑會說自己走了快路徑」,不是「使用者實際會打的路徑會走到它」。**
相對路徑是這支工具最常見的用法,而它從 9132e66 起就一直落在慢路徑上。

這是本輪第三次同一個形狀:一條規則只套用到它成立之處的一部分。DP 想的是「路徑同一性
不能用字串比」,而 `canUseAppendFastPath` 正是另一處用字串比路徑同一性的地方,距離
那一行三個檔案。

修法:快路徑的守衛不該比較路徑。決定它的是「這是不是一次就地追加」,那由 `o.inPlace`
直接回答——而 `-o` 指向輸入本來就已被 main.swift 的同檔拒絕擋掉。測試補上「相對路徑」
與「經 symlink」兩種寫法,因為那正是原本那條測試沒有覆蓋的部分。

補記一筆,因為它自己就是同一個病:第一版的 T43h 只檢查「連結還在、目標長大了」,而**它在
快路徑已死的情況下照樣通過**——重寫那條路也會保留連結(那正是 DP 修的),所以那兩個條件
分不出兩條路。加上 `grep 'append fast path'` 之後,負向控制才讓它跟著 T43g 一起紅。
一個分不出兩者的測試,並沒有釘住它名字所宣稱的東西。

---

## DU. `-o` 指向一個 symlink:連結被換掉,目標沒被寫到,rc=0（2026-08-26 修正,T130a–f）

DP 已經替 `--in-place` 決定了:連結存活、被編輯的是它指向的那個檔案。`-o` 是同一件事的
另一半,而它沒有被一起改。

```
$ printf 'a,b\n1,x\n2,y\n3,z\n' > src.csv
$ printf 'a,b\n9,old\n' > dst.csv ; chmod 600 dst.csv
$ ln -sf dst.csv dlink.csv
$ csv2 -head 2 -t -i src.csv -o dlink.csv ; echo rc=$?
rc=0
$ [[ -L dlink.csv ]] && echo link || echo replaced
replaced
$ cat dst.csv
a,b
9,old            ← 目標一個字都沒變
```

shell 的 `>` 會跟著連結走,寫進目標。csv2 用的是 temp+rename,而 rename 必然取代那個
「名字」——除非先解析。使用者以為自己寫進了資料目錄裡的那個檔案,實際上是把指路牌拆了、
在原地放了一份複本;而下一次讀那個目標的人,拿到的是舊資料。

第二半更安靜:

```
$ printf 'a,b\n1,x\n2,y\n3,z\n' > s2.csv ; ln -sf s2.csv s2link.csv
$ csv2 -head 2 -t -i s2.csv -o s2link.csv ; echo rc=$?
rc=0
$ cat s2.csv        ← 完全沒變，而 s2link.csv 現在是一個獨立的檔案
```

`-i` 與 `-o` 指的是同一個檔案,而**同檔拒絕比的是字串**,所以它沒有觸發。那條拒絕存在的
理由是「這應該用 `--in-place`」,而繞過它只需要換一種寫法。

**順帶,那條拒絕的說詞對它自己的程式不成立。** 它說「開啟輸出會在輸入讀完前把它截斷」,
但 `-o` 走的是 temp+rename(T43e 正是為此存在的),什麼也不會被截斷:

```
$ printf 'a,b\n1,x\n2,y\n3,z\n' > f.csv
$ csv2 -head 1 -t -i f.csv -o ./f.csv ; echo rc=$?
rc=0
$ cat f.csv
a,b
1,x              ← 正確的結果，沒有資料遺失
```

拒絕仍然是對的——那個操作應該走 `--in-place`,因為只有那條路會保留連結與模式——但理由
要改成真的那一個。

修法:`-o` 的輸出路徑也解析 symlink(與 `--in-place` 同一條規則),同檔比較改用解析後的
路徑,拒絕的訊息改成成立的理由。

---

## DV. 磁碟寫滿:一條路徑當掉並留下暫存檔(rc=134),另一條被 SIGPIPE 殺死(rc=141)(2026-08-21 修正,T131a–d)

第 53 回合盲測發現,以現行建置在一個 8 MiB 的 RAM disk 上重現。

**`-o` / `--in-place`:未捕捉的例外,沒有任何診斷,而且留下暫存檔。**

```
$ df -k . | tail -1        # 只剩約 300 KiB，輸入 540 KB
$ csv2 -update 1:2 'ZZZ' -i d.csv -o out.csv 2>err.txt ; echo rc=$?
rc=134
$ wc -l < err.txt
0                          ← csv2 一個字也沒說
$ ls -la | grep tmp
-rw-r--r--  364544  .out.csv.csv2tmp.90763    ← 而且留在那裡
```

134 是 SIGABRT:`ByteSink.flush()` 的檔案分支走的是 `handle.write(Data(buf))`,而
Foundation 的那個 API 在寫入失敗時會擲出一個沒有人接的例外。原檔逐位元未變——資料保證守住了
——但失敗的形狀是「當掉」,不是「拒絕」。而 README 說錯誤是 stderr 上恰好兩行、每一次拒絕
都以 1 結束。

**`-so`:被 SIGPIPE 殺死,而 README 告訴呼叫者那個狀態是無害的。**

```
$ csv2 -r -t -i d.csv -so > o2.csv ; echo rc=$?
rc=141                     ← 訊號 13
$ ls -l o2.csv
233472                     ← 寫到一半的輸出，stderr 上什麼也沒有
```

`Platform.writeAll` 對**任何**寫入失敗都呼叫 `readerHasGone()`,而它會還原 SIGPIPE 的預設
處置並重新引發。ENOSPC 不是 EPIPE。141 恰好是 README 明講「不是 csv2 的錯誤、可以當成
正常結束」的那一個,於是一個把輸出寫壞的磁碟寫滿事件,長得跟 `| head` 一模一樣。

**兩者是同一句話只想到一半。** `writeAll` 的註解說的是管線斷掉,`flush()` 檔案分支的註解
說的是「它不可能遇到管線斷掉」——兩邊都對,而兩邊都沒有想到「寫入還會因為別的理由失敗」。

## DW. 被訊號中斷時,暫存檔留在目標檔旁邊(README 說不會)(2026-08-21 修正,T131e)

```
$ csv2 -update 1:2 ZZZ -i work.csv --in-place &   # 32 MB 檔
$ kill -INT %1
$ ls -la
-rw-r--r--  4392234  .work.csv.csv2tmp.90673      ← 留下
-rw-r--r--  32400007 work.csv                     ← 原檔完好
```

README:「a failed in-place edit leaves the original **byte-for-byte unchanged**, and
leaves no temp file beside it」。前半成立,後半在「被訊號殺死」時不成立——T28c 測的是一次
**失敗的編輯**(錯誤路徑會呼叫 `abort()`),而不是一個被殺死的行程。SIGINT、SIGTERM、SIGHUP
都會留下,ENOSPC 那條(DV)也會留下。

暫存檔是隱藏檔(`.名字.csv2tmp.PID`),那讓遺留物在 `ls` 下看不見——隱藏本身有它的理由
(避免別的工具用 `*.csv` 掃到一個寫到一半的檔案),但它使這個缺陷更難被發現。

DV／DW 的修法與它們可驗證的邊界:每個 sink 都改走 `Platform.writeAll`,而它現在只在
`errno == EPIPE` 時死於 SIGPIPE,其餘 errno 一律回傳給呼叫端,由 sink 印出慣常的兩行、
刪掉暫存檔、以 1 結束。暫存檔的路徑在建立時就轉成 C 字串並記住,好讓 SIGINT／SIGTERM／
SIGHUP 的處理常式能在不配置任何記憶體的情況下 `unlink` 它。

**ENOSPC 本身沒有進測試,而那是刻意的**——重現它需要建立一個檔案系統,那不是這份測試該做的事。
T131 用的是一個可攜的等價失敗(寫入一個已被 shell 關掉的描述子),而磁碟寫滿的重現步驟留在
上面。SIGKILL 仍然會留下暫存檔,永遠都會;README 現在把這件事、連同那個檔名一起寫出來了。

---

## DX. 工具印出來的位址,它自己不收——而且怪錯了東西(2026-08-21 修正,T132)

第 53 回合。README 承諾:「addresses are `record:field` — the same notation
`-contains` prints, so finding and editing compose」。三處不成立:

**1. `.csv` 的標頭命中是單純的 `0`,而 README 說「絕不會是單純的 `0`」。**

```
$ csv2 -contains name --include-headers -i a.csv
0:1	name	name
```

那句話是在 `.csv2`(兩列標頭)的脈絡裡寫的,卻寫成了通則。一個用 `^0[ab]:` 過濾的腳本,
會漏掉 `.csv` 的每一個標頭命中。

**2. 同一個性質,三個動詞三種說法,其中兩種怪罪的是形狀。**

```
$ csv2 -get 0:1 -i a.csv
csv2: -get addresses data records from 1; 0:1 names a header cell …   ← 講理由
$ csv2 -update 0:1 X -i a.csv --in-place
csv2: -update: expected r:c, got "0:1"                                ← 講形狀
$ csv2 -delete -cell 0:1 -i a.csv --in-place
csv2: -delete -cell: expected r:c, got "0:1"                          ← 講形狀
```

格式本來就是 `r:c`——那是定位報告印出來的。用「格式不對」回答一個格式正確的位址,會把
讀者送去檢查自己的引號。

**3. `--physical` 與 `--a1` 印出的位址,餵回去會指向一個不存在的欄位。**

```
$ csv2 -contains foo --physical -i a.csv
1:1@L2	name	foo
$ csv2 -get '1:1@L2' -i a.csv
csv2: no column named "1@L2"; the columns are: name, value
```

`1:1@L2` 在第一個冒號切開,於是 `1@L2` 成了「欄名」。訊息把讀者送去找一個從來就不是問題
所在的欄位。

修法:標頭位址的解釋移進 `parseCellAddress`,三個動詞因此說同一句;而「欄位解析不到」時
先試著拿掉結尾的 `@L<數字>` 或 ` [<字母><數字>]`,**只有在拿掉之後真的解析得到**才改口說
那是裝飾——因為一個欄位真的可以叫做 `id [primary]`,把別人的欄名說成裝飾是同一個錯誤的反面。

**沒有做的事:讓那兩種帶裝飾的位址「可以被接受」。** 那需要在編輯時驗證 `@L2` 是否仍然
成立——而那其實是有價值的(檔案在你搜尋之後變了,就該拒絕)——但它要的是「由紀錄號求出實體
行號」這條路徑,不是這一輪該加的東西。記在 todo。

---

## DY. 同一個值,兩種位元組:寫出端在三個地方不一致(2026-08-21 修正,T133)

第 53 回合:「M4. The writer is not byte-stable: `-update`ing a whitespace-only cell
with its own value rewrites `"   "` as `   `; `-rownum` quotes differently from `-r`.
Same value, different bytes, spurious git diff — in a tool whose closing argument is
"git can diff it".」

```
$ printf 'a,b\n"   ",x\n' > ws.csv
$ csv2 -update 1:1 '   ' -i ws.csv --in-place      # 用它原本就有的值
$ od -c ws.csv
0000000    a   ,   b  \n               ,   x  \n     ← 引號沒了
$ csv2 -r -i ws2.csv        →  "   ",x
$ csv2 -r -rownum -i ws2.csv →  1,   ,x             ← 只差一個旗標
```

兩件事,兩個原因:

**引號規則**。任何修改都會丟掉 `Field.raw`(那是對的——原樣位元組已不再描述這個值),之後
由 `FieldEncoder` 依「含逗號／引號／CR／LF 才加引號」重新序列化。前後空白不在那份清單裡,
於是 `"   "` 被寫成 `   `。RFC 4180 確實不要求為此加引號,**但那些空白是資料,而且是那種
會安靜消失的資料**——試算表與好幾種解析器會把未加引號欄位前後的空白去掉。規則已加入
「開頭或結尾是空白或 tab」。

**`-rownum`**。`preserveRaw: ctx.preserveRaw && !ctx.rownum`——加了一個欄位就把「照原樣
寫出」整個關掉。而 `preserveRaw` 是逐欄位的,沒有原樣位元組的欄位本來就會退回它的值,所以
那個 `&& !ctx.rownum` 沒有任何理由,只是保守。拿掉之後兩者一致。

**仍然不成立的部分,已寫進 README**:一次編輯之後,沒被動到的欄位逐位元相同,被動到的那些
帶的是 csv2 的引號規則,不是上一個寫入者當初的選擇。一個「每一欄都加引號」的檔案,在被編輯
過的格子上不會維持那個樣子。那不是缺陷,是重新序列化的必然;但它先前沒有被寫下來。

---

## DZ. 三種情況、一句話,以及一個系統早就給了我們的理由(2026-08-21 修正,T134/T135)

第 53 回合的三條訊息缺陷,都是同一個形狀——**一句話涵蓋好幾種情況,而沒有指名其中任何一種**:

| 情況 | 它說的 | 實際 |
|---|---|---|
| sidecar 屬於別的檔案 | `stale: the data file changed` | 資料檔一個位元組也沒變 |
| `-keyfile` 指到一個目錄 | `keyfile is empty or unreadable` | 它是目錄,兩者皆非 |
| sidecar 存在但讀不到 | `reason not recorded` | 理由離一次 `strerror()` 只有一步 |

第一條保留「stale／過期」這個詞(它對「不相符」仍然成立),改掉的是那個它說不出口的斷言:
戳記比對的是大小、mtime 與內容雜湊,它確立「兩者不相符」,說不出是哪一邊動了。訊息現在把
兩種可能都給出來。

第三條之所以「沒有記錄到理由」,是因為那條路徑是 `load` 裡最後一個「安靜的丟棄」:讀不到就
`return nil`。現在會分辨「不存在」(仍然安靜,那是常態不是事件)與「存在但讀不到」(記下
errno 的文字)。

## EA. 測試自己會安靜地弄丟案例(2026-08-21 修正)

寫 T135 時,我把兩個案例寫成呼叫 `assert_fails_with`——**這個檔案從來沒有過這個 helper**。
zsh 在六百行輸出裡印了一行 `command not found`,那兩個案例既沒有 PASS 也沒有 FAIL,而整份
測試以 **0 FAIL** 結束。總數甚至還變大了,因為它們取代掉的舊案例也一起不見了。

**一份會安靜弄丟案例的測試,就是它自己存在要抓的那種失敗,只是對準了自己。**

修法是一個 `command_not_found_handler`,它把這種呼叫變成一次 FAIL。而它第一版同樣只做了
一半:**zsh 是在子 shell 裡執行這個處理常式的**,因此在裡面 `fail=$((fail + 1))` 會遺失
——FAIL 那一行印得出來,計數卻不動。名字現在寫進一個檔案,結算時加回去,並以「故意呼叫一個
不存在的名字」實測過:那一次的失敗數比同一份測試正常執行時多了一個。

---

## EB. 一份 README 寫得對、卻沒有把兩件事接起來(2026-08-21 處理)

第 53 回合最重的一項發現(它的 B4),不是程式錯了,而是**兩段正確的文字之間沒有路**。

`-contains` → `-get` → `-update` 那份「組合配方」(T96)距離索引那一節約七百行,而它從未提到
索引,也從未提到 `--no-index`。一份過期到 O(1) 戳記看不出來的 sidecar(大小、mtime、首尾
位元組都相同)會讓搜尋回報偏掉的紀錄號,於是那三行全部以 0 結束、編輯落在隔壁那一筆上——
正是 README 開頭那個故事的形狀。

`-debug` 那一節把這件事講得很清楚,連 `40000:2` 對 `39999:2` 的例子都有。**但一個擔心正確性
的人不會去讀 `-debug` 那一節。** 該回合的原話:「`--no-index` is presented in the *-debug*
section, which is the last place someone worried about correctness will look.」

處理方式是在配方底下加上那條路:兩行指令(`--verify-index` 與 `--no-index`)、一句話說明
何時需要它們,並指向索引那一節。兩份 README 都加了。

**沒有做的事:在「信任索引」時發出 WARN。** 想過,而它是錯的——那條路徑上每一次使用索引都會
印,而索引本來就是常態;README 定義 WARN 是「一次執行成功了,但做的事幾乎確定不是呼叫端要的」,
而「用了一份戳記說相符的索引」不符合那個定義。csv2 若不做 O(n) 比對就無從知道它錯了,而那正是
`--verify-index` 存在的理由。真正的缺口是「那個答案沒有被放在人們會找的地方」,已經補上。

---

## EC. 第 53 回合測的是 PATH 上那份舊的二進位(2026-08-21,流程)

盲測用的是 `csv2`,也就是 shell 找到的那一個:`/opt/homebrew/bin/csv2`,時間戳 22:33,
早於當天稍晚的 DP/DT/DU 三個修正。因此該回合的 B5 與 M1(「`--in-place` 會毀掉 symlink」)
**回報的是一個已經修好的缺陷**,而報告本身無從知道。

這與 DS 是同一個形狀:**一次驗證,對著一個不是你以為的那個檔案做的。** DS 是升級腳本
建了真本、卻 pull 了幻影;這一次是我派出一輪盲測,而沒有先讓 PATH 上那一份等於剛建好的
那一份。

**流程修正:每一回合派出之前,先執行 `install.zsh`,並以「比對檔案身分」確認**——不是比對
`csv2 --version`,兩個建置都會說 `csv2 0.1.0`(那正是 multissh 的 helper 已經記取的教訓)。

---

## ED. guest 上沒有 `comm`,於是三個案例在那裡從來沒有真的執行過(2026-08-21 修正)

EA 那個 `command_not_found_handler` 在它存在後的**第一次 guest 執行**就抓到了這個:

```
FAIL  T117a cited in English only: FAIL  the suite called "comm", which does not exist …
FAIL  T117b cited in Chinese only: …
FAIL  T121h KNOWN_FLAGS is missing: …
```

這個 rootfs 的 busybox 沒有 `comm` applet。`comm -23 A B` 因此什麼也不產出,而三個案例
比較的都是空字串——**在 guest 上一律 PASS,而它們一次也沒有真的比對過任何東西。**
兩份 README 的案例編號一致性、以及 `KNOWN_FLAGS` 對解析器 case 的覆蓋,在 aarch64 上
從來沒有被檢查過。

改用 `grep -Fxv -f`(每一個 busybox 建置都有)做集合差集。

**這是 EA 那個守衛的第一份回報,而它報的是一個存在已久的洞。** 一個「安靜地什麼都不做」
的外部指令,與一個「不存在的 helper」是同一種失敗;而在此之前,兩者都不會被說出來。

順帶:T135c(讀不到的 sidecar)在 guest 上會 SKIP,因為那裡以 root 執行,而 root 讀得到
mode 000 的檔案。T69b 的預期 SKIP 數已用「與 T135c 相同的探測方式」納入這一項。

---

## EE. Windows 上每一次 `-o` 與 `--in-place` 都無聲死去(2026-08-21 當日修正)

DV 的修法把暫存檔改成「以描述子寫入」,而為了保留 `flushToDisk` 與 `close`,我讓
`openForWrite` 同時回傳一個包住那個 CRT 描述子的 `FileHandle`。macOS 與 Linux 都通過,
Windows 一跑就是 98 個失敗。

隔離出來的樣子很乾淨:

```
1. 編輯輸出到 stdout   → 正常
2. -r -t -i f -o out   → rc=127，stderr 一個字也沒有，檔案沒產生
3. --build-index       → 正常（它不走這條 sink）
```

`-debug` 顯示它走完了參數解析與「不平行」的判斷,然後死在寫入。**在 Windows 上,一個
`FileHandle` 自己帶著一個 HANDLE,而「別人交給它的描述子」不是同一個東西**;對這樣一個
handle 呼叫 `synchronize()` 會讓行程當場消失——沒有訊息、沒有可讀的結束狀態。

修法是把方向反過來:暫存檔在每個平台上都只用描述子——開啟、寫入、`syncFD`、`closeFD`
——完全不建立 `FileHandle`。原本的 `flushToDisk(FileHandle)` 因此移除,它的歷史(2026-08-19
第一次 Windows 編譯時發現 `FileHandle.fileDescriptor` 在 Windows 上不可用)併進了 `syncFD`
的註解——**那段歷史正是它當初收 FileHandle 的理由,不能跟著函式一起消失。**

值得記下的是它「被抓到的方式」:三個平台的測試,只有第三個會說話。macOS 與 Linux 都不介意,
一如 2026-08-19 那次。

---

## EF. stderr 被關掉時,csv2 以 rc=134 當掉——包括「印一則錯誤訊息」這件事本身(2026-08-21 修正,T138)

DV 把每一個 sink 都改成走 `Platform.writeAll`,但**直接寫 stderr 的那幾處不是 sink**:
最上層的錯誤印出、Logger 的回顯、以及 `-debug`。它們仍然呼叫
`FileHandle.standardError.write`,而那在寫入失敗時會擲出一個沒有人接的例外。

```
$ csv2 -get 9:9 -i f.csv 2>&-        # 一則錯誤，而 stderr 已關閉
rc=134
$ csv2 -r -t -i f.csv -debug 2>&- >/dev/null
rc=134
```

管線那一側是對的(`2>&1 | head` 給 141,那是讀端離開),壞掉的是「描述子根本不能寫」的
情況:`2>&-` 在腳本裡是很平常的寫法,而它把「一次本該以 1 結束的拒絕」變成一次當掉。

**它比 DV 更難看:那是「回報一個錯誤」這個動作自己失敗成當機。** 一個以 `2>&-` 執行 csv2
的呼叫端,拿到的結束狀態不是 1 而是 134,而 134 在文件裡不存在。

修法與 DV 相同:那幾處改走 `writeAll(fd: 2, …)`——EPIPE 仍然死於 SIGPIPE(那是對的),
其餘 errno 就當它寫不出去,繼續以「原本要用的那個結束狀態」結束。

---

## EG. `-hash ''` 與 `-encrypt ''`:rc=0、什麼也沒做、沒有任何東西說話(2026-08-21 修正,T140a/b)

第 54 回合最嚴重的一項。

```
$ printf 'name,license\napp,MIT\n' > a.csv
$ csv2 -hash '' -i a.csv -o out.csv ; echo rc=$?
rc=0
$ cmp out.csv a.csv && echo identical
identical                      ← 輸出與輸入逐位元相同
$ head -1 out.csv
name,license                   ← 標頭沒有任何 :hash 標記
```

`,` 與 `,,` 也一樣。**一個「錯的」欄名會被指名拒絕,一個「空的」欄名則被當成「保護零個欄位」
而接受。** 一支腳本的 `$COLS` 變數若碰巧算成空字串,寫出來的就是一個未受保護的檔案,而
README 提供的每一種檢查都會回報成功。

這直接違反本工具寫在最前面的那條要求——「anything else must fail loudly rather than
silently emit a half-correct file」——以及「csv2 does not partially succeed」。

## EH. 欄名是數字時,被靜默地當成欄號(2026-08-21 修正,T140e)

```
$ printf '2,1\nX,Y\n' > n.csv          # 兩欄，名字分別是 "2" 與 "1"
$ csv2 -hash 2 -i n.csv -o nh.csv ; echo rc=$?
rc=0
$ head -1 nh.csv
2,1:hash                                ← 被標記的是「位置 2」，也就是名為 1 的那一欄
```

README 說 COLS 是「欄名、1-based 欄號,或兩者混用」,卻沒有說哪一個優先。答案是「位置永遠
優先」,而且不說話。使用者要求保護名為 `2` 的那一欄,拿到的是另一欄被保護、rc=0、stderr
空白。

**這與 2026-08-18 已經定案的那條規則是同一件事的另一半:** 同名欄位會被拒絕,理由是
「替你挑一個等於猜測」。一個既是合法欄號、又精確命中某個欄名的 token,也是同一種猜測。

---

## EI. 每一個視窗都在結尾之後的那個檔案,正是 WARN 沒有涵蓋的(2026-08-21 修正,T141a/b)

```
$ printf 'a,b,c\n' > hdr.csv        # 有標頭，沒有紀錄
$ csv2 -mid 1,3 -t -i hdr.csv ; echo rc=$?
a,b,c
rc=0                                  ← stderr 一個字也沒有
$ printf 'a,b,c\n1,x,p\n' > one.csv
$ csv2 -mid 5,7 -t -i one.csv
csv2: … WARN  -mid 5 starts after the last record (1) …   ← 這裡才有
```

條件裡有一個 `seen > 0`。而 README 指定用來分辨這件事的第二個管道——`--json` 結尾的
`"records":0`——在「視窗在結尾之後」與「檔案本來就空」兩種情況下說的是同一句話。
**最該發出這個警告的情況,正是它沒有涵蓋的那個。**

## EJ. README 承諾了一條「程式裡不存在」的拒絕(2026-08-21 修正,T141d/e)

拒絕表寫著:「`-o /dev/stdout` → …Use `-so`」。實際上:

```
$ csv2 -r -t -i one.csv -o /dev/stdout
csv2: cannot create temporary file beside /dev/fd/1: No such file or directory
```

既沒說原因、也沒說出路,而且指的是一個呼叫端從來沒有打過的路徑(`/dev/fd/1` 是 shell
展開的結果)。原始碼裡搜不到任何與 `/dev/stdout` 有關的處理——**那條拒絕從來沒有被實作,
只是被寫進了文件。**

現在會在「目的地存在且不是一般檔案」時拒絕(目錄、FIFO、裝置),並在解析 symlink **之前**
做,好讓訊息指名呼叫端打出來的那個路徑。

---

## EK. `--yes` 決定的是演算法,而它被寫成「跳過詢問」(2026-08-21 以文件處理,T142)

```
$ csv2 -hash license -t -i h.csv -o h1.csv       → license:hash
$ csv2 -hash license --yes -t -i h.csv -o h2.csv → license:hmac:9c65c01a
```

`--yes` 在旗標表裡是「接受預設金鑰、不再詢問」。對 `-hash` 而言,那句話的前半(選定一把
金鑰)決定的是「輸出是不是字典可攻破的」,而 README 的警告框花了整整一段講那件事,卻從未
把兩者接起來。

**沒有改行為,而那是刻意的。** 那條規則本身是一致的:有金鑰就 HMAC,沒有就 SHA-256;而
`--yes` 的意思確實是「用預設金鑰」。檔案也記錄了發生的是哪一種——`:hash` 對 `:hmac:<指紋>`
——所以它不是靜默的。缺的是文件,以及**那個沒有人寫下來的後果**:兩個以不同方式雜湊的檔案
永遠不會相等,跨檔案比對會安靜地一個都對不上。兩份 README 現在都寫了,並由 T142 釘住,
連同「同一種選擇之內仍然是確定性的」那一半。

---

## EL. 一份「沒有重現到」的報告,不是一份「不會發生」的證明(2026-08-21,T143)

第 54 回合以八次嘗試想騙過 O(1) 戳記,八次都被攔下,於是結論是:README 對那個戳記的描述
(大小、mtime、首尾位元組)**有誤**,實際的檢查比它宣稱的更強。

**不是。** 同一天手動重現(28 MB、90 萬筆、等長替換、mtime 還原到奈秒):

```
$ csv2 -contains 'v899999' -i b2.csv | cut -f1
900001:2                     ← 錯的
$ csv2 -contains 'v899999' --no-index -i b2.csv | cut -f1
900000:2                     ← 對的
$ csv2 --verify-index -i b2.csv
index MISMATCH: no_embedded_newlines: index says the file has none, but record 450001 spans lines
```

那正是 README 描述的那個風險。**若當時照著那份報告去改文件,結果會是在這個工具最要緊的
正確性宣稱上,加進一句假的安全保證。**

為什麼他們沒重現到,無法完全還原;可以確定的是這件事要三個條件同時成立:替換必須「逐位元組
等長」(否則大小變了)、mtime 必須還原到**奈秒**(戳記存的是 `mtimeNsec`)、而且錯誤的**紀錄
編號**來自「分塊搜尋」,因此檔案必須大到讓平行路徑也啟動。少任何一個,那個風險都不會出現。

**這條極限現在自己有一個測試(T143)。** 理由不是「怕它被修好」,而是:它哪一天不再可重現,
就是那段描述該改的那一天,而在那之前,任何「改成宣稱安全」的編輯都必須先讓這個測試變紅。
寫這個測試時我自己也踩了同一個坑:第一版只降了索引門檻,平行路徑沒有啟動,於是它「證明」
了危險已經消失。

---

## EM. 第 54 回合的訊息與文件那一批(2026-08-21 修正,T144 與兩份 README)

**訊息**

- 欄名清單不加引號:第一欄叫 `a,b` 的檔案會印出 `the columns are: a,b, c`——讀起來是三欄,
  人與腳本都解析不了。現在每個名字都加引號。
- `-get 1:` 回答「expected r:c」:形狀是對的,缺的是欄位。而它有一個真正的答案——名字為空的
  欄位用「欄號」定址。修這一條時撞到 Swift 的 `split` 預設會丟掉空片段,於是 `"1:"` 只切出
  一段,新加的檢查永遠不會命中;要 `omittingEmptySubsequences: false`。
- `--a1 add to the address`:一個旗標配複數動詞,因為兩個旗標共用同一句字串。小事,但它會
  告訴讀者這句話是拼出來的。

**文件**(每一條都已有測試撐著,或本身就是一條拒絕)

- COLS 的三條拒絕:空清單、既是欄號又是欄名的 token、名字裡的逗號沒有跳脫(改用欄號,
  或用只收一個名字的 `-delete -col`)。
- UTF-16 的守衛**只看 BOM**:沒有 BOM 的 UTF-16 檔案會在 rc=0 下解析成沒有意義的紀錄,
  而 csv2 沒有「不會誤傷合法資料」的偵測依據。README 先前把這件事誠實地寫在別處,卻沒有
  寫在讀者會看到的地方。
- 零位元組的檔案會被拒絕。
- `-mid` 的 WARN 是「每次執行一行」,不是「每種輸出形狀一行」;而在空檔案上,`--json` 的
  `records:0` 分不出「視窗落空」與「檔案本來就空」,能分辨的是那行 WARN。

**沒有改的一件,理由寫下來:`-delete -col` 收一個名字,`-hash` 收一份清單。** 看起來不一致,
而改掉它會讓 `-delete -col a,b` 從「刪掉名為 a,b 的那一欄」變成「刪掉 a 與 b 兩欄」——對
擁有這種欄名的人是一次靜默的破壞性變更。現在的行為還讓它成為「唯一抵達得了含逗號欄名的
編輯動詞」。兩份 README 都寫明了。

---

## EN. 一個平台差異被寫進了 `main.swift`,而那個檔案的開頭就說了不要(2026-08-21 當日修正)

EJ 的修法在 `main.swift` 裡直接查 `st.st_mode & S_IFMT`。macOS 與 Linux 編得過;
**Windows 根本建不起來**:

```
error: cannot convert value of type 'UInt16' to expected argument type 'Int32'
```

`st_mode` 在 Windows 上是 `UInt16`、在其他平台是 `Int32`,而 `S_IFMT`、`S_IFDIR` 的型別
也跟著不同。

`src/Platform.swift` 開頭寫著「平台差異住在這裡」,而我把一個平台差異放進了呼叫端。它現在是
`Platform.fileKind(path:)`,回答的就只有 csv2 要問的那一個問題:「暫存檔 rename 得上去嗎?」
Windows 沒有 POSIX 意義下的 FIFO,那一支以 `#if` 排除。

**又是四平台矩陣裡「只有第三個會說話」的那一類**,而這一次它連編都不編——那已經是最溫和的
一種失敗了。

---

## EO. 一則拒絕給的建議,照著做會弄丟一筆紀錄(2026-08-21 修正,T145a/b)

第 55 回合照著訊息去做,然後靠比對紀錄數才發現不對:

```
$ csv2 -r --headers 1 -i vs-sqlite.csv2
csv2: … The suffix declares the format; --headers is for input with no suffix to declare it.
Rename the file or drop --headers.
$ cp vs-sqlite.csv2 renamed.csv          ← 照第一條建議
$ csv2 -r --json -i vs-sqlite.csv2 | tail -1 → {"meta":{"records":22,…}}
$ csv2 -r --json -i renamed.csv    | tail -1 → {"meta":{"records":23,…}}
$ csv2 -get 1:1 -i renamed.csv               → 比較項目     ← 中文標題列，現在是資料
```

兩條建議被並列成等價的,而它們不是:**拿掉 `--headers` 是照檔案原本的樣子讀它;改檔名是
讓副檔名去遷就 `--headers`**,於是 `.csv2` 的第二列標頭變成第 1 筆資料——rc=0、輸出看起來
完全合理、而紀錄數比實際多一筆。

README 在別處把這個風險寫得很清楚(「把只有一列標頭的 `.csv` 改名成 `.csv2`……沒有任何檢查
抓得到」),**而那則訊息本身在推薦它,一句提醒也沒有**。

## EP. `-insert` 越界時,訊息沒有說出那個正解(2026-08-21 修正,T145c/d)

`-insert 99` 在 2 筆的檔案上被正確地拒絕,而 README 在別處說「要加在最後請用 `-append`」。
拿著這則拒絕的人沒有理由會去翻到那一句。只對 `-insert` 加這個提示:`-update` 與 `-delete`
越界沒有對應的正解,硬給一個等於是叫人去做別的事(T145d 釘住這一半)。

## EQ. `-o /dev/stdout` 的失敗訊息,指的是一個呼叫端從未打過的路徑(2026-08-21 修正,T145e/f)

stdout 被導向**一般檔案**時,`/dev/stdout` 解析成 `/dev/fd/1`,而那**是**一般檔案,於是
EJ 那條「不是一般檔案就拒絕」的檢查放行,接著在 sink 裡失敗:

```
csv2: cannot create temporary file beside /dev/fd/1: No such file or directory
```

錯的原因(不是「不存在」,是「/dev 裡建不了新檔案」)、一個呼叫端從未打過的路徑、以及沒有
出路。現在在解析之前先問「目的地的目錄容不容得下一個新檔案」,並把「目錄不存在」與「目錄
不可寫」分成兩句——「請用 `-so`」是 `/dev` 的答案,拿來回答一個打錯的路徑則毫無意義。

補記 EQ 的測試:第一版的 T145e 把 stdout 導到 `/dev/null`,而那是字元裝置——EJ 那道「不是
一般檔案」的檢查本來就會發動,於是**那個寫法對「還帶著這個缺陷的建置」照樣通過**。第 55 回合
撞到的是「導向一般檔案」。改掉之後,把目錄檢查單獨拿掉重建,T145e 與 T145f 一起變紅。
這是本週第三次同一件事:一個分不出兩者的測試,並沒有釘住它名字所宣稱的東西。

---

## ER. 第 55 回合的文件範圍那一批(2026-08-21 處理)

第 55 回合自陳「工具本身沒有壞的」——它找到的每一項都是**文件宣稱的範圍比程式做到的更寬**。
那是比較難察覺的一類:程式的行為始終如一,只是那段文字承諾了更多。

- **「csv2 不會部分成功」對 `-so` 不成立。** 一次會失敗的 `-update` 在 19.5 MB 的檔案上寫出
  198,349 筆有效紀錄才以 1 結束;同一個指令在 12 KB 的檔案上一筆也沒寫(還在緩衝區裡)。
  一條串流收不回來,而「位址在結尾之後」要到讀完才知道。旁邊那一句已經正確地把「失敗不留下
  任何東西」限定在 `-o`;這一句沒有限定,而它是錯的。**沒有改行為**:要修就得緩衝整份輸出,
  而 `-so` 的存在正是為了不那樣做。
- **「讀取端永遠不會看到寫到一半的檔案」屬於「寫入者」。** 對 csv2 的寫入者 180/180 成立;
  對一個普通的 `cat >` 實測 30 次:12 次安靜截斷、18 次大聲報錯、0 次完整。而本文件自己會把
  讀者送去用 `iconv`、`tr`、shell 重導向。
- **沒有任何辦法問「這次讀取是完整的嗎」。** 一個在紀錄邊界被切斷的檔案,是一個比較短的檔案,
  不是格式錯誤的檔案;`records` 回報的是「讀到哪裡」,那正是會錯的那個數字。這是真的,已寫入
  文件——而寫下它,比留給下一個人自己撞上要好。
- **`rm` 掉一個正在被編輯的檔案,它會回來**(rename 重新建立目的地)。機制早就寫了,這個後果沒有。
- **`--physical` 與 `--a1` 那個範例 `13:6@L14 [F14]`**,兩個數字相同只因為那個檔案沒有跨行
  紀錄;實測 `2:2@L4 [B3]`。兩個都對,誤導的是那個範例。
- **`-update 0:1` 的訊息點名了 `-get`**,在一則 -update 的失敗裡讀起來像是訊息本身出錯。

**以及第三次:那個 O(1) 戳記。** 第 54 與第 55 回合都推論「它比文件宣稱的更強」,而兩次都是
因為「用手佈置那個情況」需要三件事同時成立(等長替換、mtime 含奈秒、檔案大到讓分塊搜尋啟動)。
README 現在把那三件寫出來了——**寫出「為什麼難」,是為了不讓第三個讀者得出「所以它是安全的」**。

---

## ES. 我把一段 `ls` 輸出貼進了 README,而釘住那個範例的測試照樣通過(2026-08-21 修正,T147)

第 56 回合在 `--headers` 那個 ```console 範例裡找到一段目錄列表——同一個範例裡出現兩次,
一次在英文訊息前、一次在中文訊息前。那不是 csv2 會印出的東西。

它是這樣進去的:當天稍早我更新 EO 那則訊息在 README 裡的引用時,做法是「在 shell 裡捕獲
指令輸出、再整段替換進去」。那次捕獲把一段裸的 `ls` 一起帶了進來,而**釘住那則引用訊息的
T58 照樣通過**,因為它比對的是「那一行訊息在不在」,而不是「那個區塊裡還有什麼」。

**教訓有兩層。** 第一層:文件的編輯要「讀過結果」才算完成,不能只信任替換成功。第二層是
這一類已經是第四次了(第 56 回合的原話),因此值得一個機械檢查而不是一句提醒——T147 掃描
每個 ```console 區塊,連續三行以上的「裸檔名」即為失敗。範圍刻意窄:被貼進來的 `ls` 就長那樣,
而這些範例裡沒有別的東西長那樣(CSV 有逗號、報告有 tab、訊息有空白)。

---

## ET. 稽核軌跡最薄的地方,正是損失最大的地方(2026-08-21 修正,T148)

第 56 回合。`-log` 那張表寫著「**一般**欄位的新舊值:完整記錄、絕不截斷;那正是稽核軌跡的
意義」,而:

```
$ csv2 -delete -cell 1:2 -i g.csv --in-place -log L.log
$ grep blank L.log
blank 1:notes                       ← 沒有舊值
$ csv2 -delete 1 -i i.csv --in-place -log L3.log
delete record 1                     ← 沒有那筆紀錄的內容
$ csv2 -hash notes -i j.csv -o jh.csv -log L4.log
（只有那一行「執行了什麼指令」——沒有欄名，也沒有「沒有用金鑰」）
```

`-delete -cell` 銷毀的正是「一般欄位的一個值」,而它只記下了「這件事發生過」。**兩者之中
破壞性較大的那一個,記錄得最少。** 一筆被刪除的紀錄是這個工具銷毀得最大的東西,而軌跡只說了
某個編號不見了。而 `-hash`——那個既不可逆、又(無金鑰時)可用字典攻破的操作——的軌跡是三者裡
最弱的。

三處都補上了,並且守住既有的兩條規則:受保護的欄位在被刪除的紀錄裡仍然是 `<redacted>`
(T148d),而一筆含換行的紀錄在 log 裡仍然是「一則」(T148e,與 T127 為引數釘住的是同一個性質)。
`-delete -col` 刻意只記欄名不記各筆的值:那些值就是整個欄位,一筆一則會讓 log 比檔案還大。

---

## EU. `-hash all` 在沒有加密欄位的檔案上:rc=0、什麼也沒做(2026-08-21 修正,T150)

第 56 回合報的是一件小事:「一個名為 `all` 的欄位,無法以名字被 `-decrypt` 定址」。查下去
翻出更大的那一半:

```
$ printf 'a,b\n1,x\n' > plain.csv           # 沒有任何加密欄位
$ csv2 -hash all -i plain.csv -o o.csv ; echo rc=$?
rc=0
$ head -1 o.csv
a,b                                          ← 什麼也沒標記
```

**那正是 EG 那個靜默無操作,換了一條路走回來。** README 只把 `all` 這個關鍵字給了
`-decrypt`(「COLS 可以是 `all`,代表每一個被標記的欄位」),而實作把它給了每一個動詞:
`resolveColumnList` 一看到 `all` 就回傳「所有帶標記的欄位」,對 `-hash` 而言那通常是空的,
於是保護了零個欄位、rc=0。

順帶把小的那一半也修好了:現在 `all` 對 `-hash`／`-encrypt` 就只是一個欄名,所以一個真的
叫做 `all` 的欄位可以被定址。

## EV. 這一輪其餘的文件缺口(第 56 回合)

- **`-o` 會靜默覆寫已存在的目的地**,而 README 把 `-o` 說成「比 `--in-place` 安全的那一個」
  (「用 `-o` 時輸出錯了你手上還有輸入」)。那句話對「輸入」成立,對「目的地原本的內容」不成立
  ——第 56 回合就是這樣弄丟了一個檔案。沒有旗標可以防它,而 shell 的 `>` 也是這樣;要寫的是
  這件事本身。
- **`--`(結束旗標解析)沒有出現在 README**,而 csv2 自己的錯誤訊息會叫人用它。
- **`-so` 是編輯的乾跑**:預覽完全一致、不動檔案、越界會在提交前就被抓到。從未被寫成「安全
  程序」,而那正是讀者在 `--in-place` 那一節找的東西。
- **一個檔案的標頭決定哪些動詞可用**:名為 `x:hash` 的欄位會讓 `-append`／`-insert` 被拒絕。
  行為是對的(那條拒絕有它的理由),但「由檔案內容決定」這件事沒有被寫成一個性質。
- **只有 `-contains` 會用到 sidecar**,而 README 讀起來像是「搜尋與編輯共用同一個錯誤的計數」。
  真正的機制是:印出來的位址是錯的,而你把它餵給 `-get` 時,`-get` 不用索引——於是兩者對不上。
- **`-append --in-place` 不會正規化 BOM**(快路徑只加位元組、不重寫),而 BOM 的規則寫成了通則。

---

## EW. `--` 的文件是我寫錯的,而下一個回合用一個指令就證明了(2026-08-21 修正)

第 56 回合發現 `--` 沒有出現在 README。我把它加了進去,寫成「旗標到此為止:其後一律視為
資料」——那是從錯誤訊息的措辭(「請先結束旗標解析」)推得的,而我沒有測。

第 57 回合測了:

```
$ csv2 -update 1:2 -- --in-place -i f.csv -o out.csv   → rc=0，值寫成了 --in-place
$ csv2 -update 1:2 -- --in-place -i f.csv              → csv2: an edit needs an explicit destination
```

第二行證明了 `-i` **仍然被當成旗標解析**。`--` 讓「下一個引數」成為資料,如此而已——而那
正是這個文法需要的,因為 `-i`、`-o` 本來就會接在值的後面。

**一句從措辭推得、沒有測過的文件,活了不到一小時。** 訊息本身的「結束旗標解析」也一併改成
「用 -- 把它標成資料」,因為那個說法正是這句錯誤文件的來源。

## EX. 只攔了三個訊號,而會結束執行的不只三個(2026-08-21 修正,T131f)

DW 為 SIGINT／SIGTERM／SIGHUP 註冊了清理處理常式。第 57 回合改用 SIGXFSZ、SIGPIPE、
SIGALRM、SIGUSR1 各殺一次,**每一次都留下一個 13 MB 的隱藏暫存檔**——而 README 當時寫的是
「SIGKILL 是那個會留下暫存檔的」。

`SIGXFSZ` 一點也不罕見:一個 `ulimit -f` 或檔案系統配額就會產生它。

現在涵蓋每一個「可攔截、且預設動作是結束行程」的訊號。SIGPIPE 也在其中,而它不會干擾
`readerHasGone()`——那條路徑會先還原 SIG_DFL 再重新引發。

**這與 T79、CQ、DH 是同一個形狀:一條規則,只套用到它成立之處的一部分。** 這次那「一部分」
是「當初想得到的那三個訊號」。

---

## EY. 第 57 回合的文件那一批(2026-08-21 處理,T152/T153)

那一輪寫了「一個工程師真的會寫的腳本」,然後試著用「輸入檔的內容」去弄壞它自己的腳本。
它找到的都是文件層面的,而其中兩件值得寫下來:

**配方掛著 `# round-trips`,而它不 round-trip。** 錯的不是 csv2:

```
$ csv2 -get 1:2 -i nl.csv | od -c        →  x \n \n     （值是 x\n，加上 -get 自己的換行）
$ val=$(csv2 -get 1:2 -i nl.csv); printf '%s' "$val" | od -c  →  x
```

`$( )` 會吃掉結尾的**每一個**換行。一個以換行結尾的值,回來時少一個位元組,並就這樣被寫回去,
rc=0。csv2 交出去的是對的位元組,收回來的是另一組——而中間那一段不是它。兩份 README 現在
帶著這句但書,以及 `printf x` 那個保得住結尾的寫法(T152a/b)。

**沒有任何地方說明「多個位址怎麼一次做完」。** 那一輪照配方寫了「每個位址跑一次 csv2」的迴圈,
第四次失敗時前三次已經寫進去了,rc=1,而從檔案上看不出哪些發生過。可重複的 `-update` 在一次
執行裡是不可分割的——那件事先前只以「`-insert` 的編號怎麼算」的形式被記載過,從來沒有被寫成
「我有 N 個位址時該怎麼辦」的答案(T153)。

其餘:`-contains` 以紀錄號遞增輸出(配方的 `head -1` 依賴它,而沒有人說過,T152d);log 的
第三行 `wrote N records…` 不在那張表裡;一次寫入會順手修好 sidecar,因此**在錯的紀錄上寫完
之後,`--verify-index` 會說 `index OK`**——要在編輯「之前」驗證;而 `--json` 的 `records`
只有在「拿去比對你要求的起點」時才回答得了 `-mid` 那個問題。

---

## EZ. 四個旗標不在 KNOWN_FLAGS 裡,而那份清單的用途就是攔住它們(2026-08-21 修正,T154)

自查時發現,不是任何回合報的——因為**盲測回合被禁止使用 `--help`**,而這正是從那裡看得見的
東西。

```
$ csv2 -update 1:2 --version -i f.csv -o o.csv ; echo rc=$?
rc=0
$ csv2 -get 1:2 -i o.csv
--version                      ← 被當成資料寫進去了
$ csv2 -update 1:2 -r -i f.csv -o o2.csv
csv2: -update -r: -r is a flag, and this position takes DATA …   ← 同一個位置的 -r 會被拒絕
```

缺的是 `version`、`V`、`A`、`B`、`C` 五個名字(`-A`／`-B`／`-C` 是上下文旗標)。

**而 T121h 本來就是為了防止這件事而存在的**——它拿 KNOWN_FLAGS 去對解析器的 case——它沒有
看見:它的樣式在別名處只允許小寫,因此 `case "version", "V":` 這一行**完全不匹配、整行被
跳過**。一個「只在別名全為小寫時才看得見」的檢查,漏掉的正好是唯一有大寫別名的那一行。

順帶,`--help` 少了 `--build-index`:一個真實存在、兩份 README 都寫了的旗標,不在使用者
最先讀到的那段文字裡。現在 T154 兩個方向都釘:解析器認得的每一個旗標都要出現在 `--help`,
而 `--help` 裡的每一個旗標都要是解析器認得的。

**寫這個修正時我自己又造了一個同類的洞**:加進 KNOWN_FLAGS 的那段註解裡有一個帶引號的旗標
名稱,而抽取器讀的是「括號之間每一個帶引號的 token」——於是憑空多出一個不存在的旗標,花了
兩次執行才看出來。那段註解現在寫明「這裡不放加引號的旗標名稱」,理由就在它自己身上。

---

## FA. 編輯路徑上的 `--json` 與 `-md`:被接受、被忽略、rc=0(2026-08-21 修正,T155a)

第 58 回合。同一個軸上的三個旗標,三種行為:

```
$ csv2 -update 1:2 Z --json -i f.csv -o o.csv ; echo rc=$?
rc=0                                   ← 輸出是 CSV，--json 被丟掉了
$ csv2 -update 1:2 Z -md -t -i f.csv -o o2.csv ; echo rc=$?
rc=0                                   ← 同上
$ csv2 -update 1:2 Z --a1 -i f.csv -o o3.csv
csv2: --a1 adds to the address in the locating report …      ← 這個會拒絕
```

而 `-md` 少了 `-t` 時,在編輯路徑上又會因為「完全不同的理由」被拒絕——所以那個旗標**有被
解析、它的前置條件也有被檢查**,只是它要求的那件事最後被丟掉了。

選擇拒絕而不是照做:把一張 Markdown 表格寫進 `.csv` 路徑,會產生一個這支工具隨後拒絕讀取的
檔案,而那正是格式規則存在要防止的失敗。

## FB. 我昨天加的那則 log 紀錄,自己不可解析(2026-08-21 修正,T155d/e)

ET 讓 `-delete` 記下被刪紀錄的內容。第 58 回合隔天指出:

```
$ printf '"a,b",c\n1,2\n' > cm.csv
$ csv2 -delete 1 -i cm.csv --in-place -log L.log
delete record 1: a,b="1", c="2"        ← 讀起來像三個欄位
```

**這棵樹為之存在的那個檔案格式,允許欄名裡有逗號**——README 甚至講了怎麼定址那種欄位——
而我為它寫的稽核紀錄用逗號當分隔符、名字不加引號。現在兩邊都加引號並跳脫。

同一則報告裡的另一半:那行「執行了什麼指令」的紀錄完全不加引號,於是 `-i "my file.csv"`
會記成 `-i my file.csv`——一則指名了「沒有人執行過的指令」的稽核紀錄。

---

## FC. 第 58 回合的機器介面那一批(2026-08-21 處理,T156 與兩份 README)

那一輪把「程式會去解析的每一種輸出」當成契約去攻擊。工具擋住了大部分(欄名裡的引號、換行、
tab、ESC、空欄名,全都產生合法且可還原的 JSON;重複欄名以 rc=1 拒絕),而它找到的是**契約
沒有被寫下來的部分**:

- **`.csv2` 的 JSON 物件多帶一個鍵 `header_zh`**,兩份 README 一次也沒提過(`grep -c` 為 0)。
  唯一的範例是 `.csv` 的五個鍵。「一個做 schema 驗證的消費端,會在遇到第一個 `.csv2` 時壞掉」。
  順帶:`--en`／`--zh` 會改變「定位報告」中間那一欄,在 `--json` 裡什麼也不改——兩件都沒寫。
- **串流被切斷時,那行 meta 不存在**(讀取端提早離開、或 `-so` 編輯在吐出紀錄之後才失敗),
  而沒有帶內建標記可以分辨。README 說「最後一行帶總數」,而那句話在被切斷時不成立。
- **預覽截斷的算術不一致**:截的是「值的 200 個原始字元」,而輸出是在跳脫「之後」;`N` 數的是
  原始字元。於是一個由控制字元組成的值,寫出來的那一行可以長達 800 個字元——**而那正是截斷
  當初要防止的事**。README 原本給的理由(「否則一個 400 bytes 的儲存格會把格式帶走」)撐不住;
  現在寫的是「它限制的是值,不是那一行」,並寫明 `N` 的單位與 `\xNN` 的大小寫。

---

## FD. 一筆跨行的紀錄,讓整個檔案失去 seek(2026-08-21 修正,索引 v4,T157)

第 59 回合量到:15 MB 的 `.csv` 上 `-tail 40` 讀了整個檔案(640 ms),而同樣形狀的 `.csv2`
只讀 6400 bytes(3.7 ms);`-mid` 也一樣(306 ms 對 3.5 ms)。它把這回報成「兩種格式行為不同,
而文件從未說格式有影響」。

**格式不是原因。** 手動確認:

```
$ csv2 -tail 40 -i big.csv  -debug   # 45 萬筆，沒有任何跨行紀錄
DEBUG index hit: record 449961 …  read_bytes=7072      ← .csv 走得到 seek
$ csv2 -tail 40 -i big.csv2 -debug
DEBUG index hit: record 449961 …  read_bytes=7072      ← .csv2 一樣
$ csv2 -tail 40 -i nl.csv   -debug   # 同一個檔案，只有「一筆」改成含引號換行
                                  read_bytes=15300010  ← 整個檔案
```

真正的條件是 `no_embedded_newlines`。`.csv2` 用反斜線跳脫、不可能跨行,所以它永遠滿足;
`.csv` 只要**有一筆**跨行就不滿足——**45 萬分之一的紀錄,代價是整個檔案。**

為什麼原本要那個條件:一個格點只有位元組偏移量,從它恢復解析說不出「落在第幾實體行」,
而 `--physical` 會把行號放進輸出,且有無索引的輸出必須逐位元相同。

修法是把行號存進索引(v4:每個格點 16 bytes——偏移量 + 行號;檔頭多一個 `lastLine`,
讓追加不必掃描就能延續)。那道門因此拿掉了,而它所保護的性質由 T157c/d/e 釘住:
`-tail --physical`、跨過那筆跨行紀錄的 `-mid`、以及一次追加之後,有無索引都逐位元相同。

實測(8 KB 的測試檔):`-tail 40` 從「讀完 8010」變成「讀 2880」;15 MB 的檔案上是
「讀完 15,300,010」變成「讀 7072」。

**這一項本來就在計畫裡**——`csv2view` 那一節寫著它在等的兩件事之一就是「在索引裡存行號,
讓含引號換行的檔案仍然能 seek」。第 59 回合量出了它的代價,而使用者要求把 `.csv` 做得跟
`.csv2` 一樣。現在一樣了。

---

## FE. `--json` 對非 UTF-8 是靜默有損的,而另外兩個形狀都誠實(2026-08-21 修正,T158)

第 59 回合:「`--json` 對非法 UTF-8 與開頭的 U+FEFF 是有損的,而 `-r` 與 `-get` 不是。
沒有任何旗標、WARN、標記或結束狀態,能分辨一行忠實的 `--json` 與一行有損的。」

```
$ printf 'a,b\n1,caf\xe9\n' > bad.csv
$ csv2 -get 1:2 -i bad.csv | od -c
0000000    c   a   f 351  \n              ← 原始位元組
$ csv2 -contains caf -i bad.csv
1:2	b	<non-UTF-8: 63 61 66 e9>       ← 報告誠實地說了
$ csv2 -r -t --json -i bad.csv
{"record":1,…,"b":"caf<U+FFFD>"}          ← rc=0，合法的 JSON，而值變了
```

**而 `--json` 正是這份 README 在「值本身才是重點」時推薦的那個形狀。** 一行合法的 JSON、
一個被替換掉的位元組、rc=0——那是「看起來與成功完全相同」的資料遺失。

修法是拒絕而不是替換:指出是哪一筆哪一欄,並指向 `-get`(交還位元組)與定位報告(以十六進位
指名)。**在一個地方拒絕之所以是對的,正因為另外兩個形狀誠實地回答了同一個問題**——T158b/c/d
把那三件一起釘住,免得日後有人「順手」把另外兩個也改成拒絕。

---

## FF2. 第 59 回合其餘的(2026-08-21 處理,T159 與兩份 README)

**是我昨天寫下、而沒有測試撐著的兩句話:**

- README 承諾 `-delete -col` 會有一則稽核紀錄。**沒有。** 一次移除了整個欄位的執行,留下的
  軌跡沒有指名任何欄位(已修,見 FB 之後的那次提交)。
- 「一次寫入會順手修好 sidecar」寫成了無條件。**在 `CSV2_INDEX_MIN_BYTES` 以下不會**:
  那次寫入不建索引,於是過期的 sidecar 留在原地、`--verify-index` 仍然以 1 結束。
  **證據在小檔案上活著,在大檔案上不會。**

**位址會靜默出錯的方式不只一種。** README 說「有一種」,而第二種更單純:有人在你的兩個指令
之間改了那個檔案。`--verify-index` 與 `--no-index` 對它一點作用也沒有——那兩個守的是 sidecar,
而這裡連 sidecar 都沒有參與。已寫進兩份 README,連同「要嘛把寫入者排成序列,要嘛帶著值走」。

**沒有人寫下來的三件讀取行為**(T159):任何位置的空白行都是硬錯誤(包含「以兩個換行結尾」
的檔案所帶的那一個,而訊息當時談的是欄數);**未加引號欄位裡的裸 CR 在這裡是資料,在
Python 的 `csv` 裡是換行**——同一個檔案,一邊兩筆、一邊三列;NUL 與其他控制位元組原樣接受。

**其餘**:`--headers` 在「路徑不以 .csv／.csv2 結尾」時是必要的,而那個檢查區分大小寫
(`.CSV` 也要);`CSV2_INDEX_MIN_BYTES` 那一列說「不讀也不寫」,而 `--build-index` 是明確的
要求,任何大小都會寫。

---

## FG. `--build-index` 與讀取動詞併用:讀取被靜默丟棄(2026-08-21 修正,T160)

第 60 回合:

```
$ csv2 --build-index -contains v3 -i f.csv ; echo rc=$?
index built: 500 records, stride 256, 2 grid points
rc=0                                   ← 沒有搜尋，而「什麼也沒找到」也是 rc=0
$ csv2 --build-index -get 1:2 -i f.csv
index built: 500 records, stride 256, 2 grid points   ← 於是 val=$(csv2 -get …) 會把這句話寫進儲存格
$ csv2 --build-index -update 1:2 Z -i f.csv --in-place
csv2: --build-index and an edit verb cannot both run …   ← 編輯會被拒絕
```

**那條拒絕是我 2026-08-20 加的(DN),而它只涵蓋了編輯動詞。** 讀取動詞被丟棄的方式完全相同,
而 `-get` 那一條更糟:那句 `index built: …` 會經由 README 自己的 `val=$(csv2 -get …)` 配方
寫進一個資料儲存格,rc=0。

同一條規則,只套用到它成立之處的一半——本專案最常見的缺陷形狀,而這一次是我犯的。

`-r` 不列入拒絕:它同時也是預設值,拒絕它等於拒絕 `csv2 --build-index -i f.csv` 這個最平常
的用法,而那種情況下沒有任何東西被丟棄。

## FH. 「只有 `-contains` 會讀 sidecar」——我寫下、而沒有量過(2026-08-21 修正,T143f/g)

第 56 回合說「只有 `-contains` 使用 sidecar」,我照抄進了兩份 README。第 60 回合量了:

```
$ csv2 -mid 100,110 -i f.csv -debug
DEBUG index hit: record 100 via grid point 1 at byte 4        ← -mid 也讀
$ csv2 -tail 5 -i f.csv -debug
DEBUG index hit: record 496 via grid point 257 at byte 2092   ← -tail 也讀
$ csv2 -get 100:2 -i f.csv -debug
（沒有任何一行提到索引）                                      ← 只有 -get 不讀
```

而那一段正是「告訴讀者何時需要 `--verify-index`」的地方——**他拿到的是錯的那一組**。

兩份 README 已更正,並在原地寫下它為什麼會錯:一句關於行為、取自報告而沒有執行過的話,
是一個猜測。T143f/g 現在把「哪些動詞會讀」逐一量出來。

**寫那個測試時,同一種錯誤又發生了一次**:第一版只探測 `index hit` 這一句,而平行搜尋說的是
`trusting index`——於是它得出「`-contains` 不讀 sidecar」的結論。第二版改對了字串,卻仍然失敗,
因為在這個檔案的 `exec > >(tee …)` 之下,`cmd 2>&1 >/dev/null | grep` 沒有把 stderr 交給那個
grep;改成先捕獲再比對才對。**一個探測,量到的可能是自己的管線。**

---

## FI. `--in-place` 在寫入期間,把一個 0600 檔案的內容變成所有人可讀(2026-08-21 修正,T161)

第 61 回合。暫存檔以 umask 的 0644 建立,而來源的模式要到 rename「之前」才套上去:

```
$ chmod 600 big.csv                 # 15 MB
$ csv2 -update 1:2 Q -i big.csv --in-place &
$ ls -l .big.csv.csv2tmp.*
-rw-r--r--    ← 整個寫入期間，內容對所有人可讀
$ ls -l big.csv
-rw-------    ← 結束之後才是對的
```

README 那句「一次編輯不會改變誰讀得到它」對「完成後的檔案」成立,對「寫入期間」不成立——
而在大檔案上那是一個以秒計的時間窗,檔名還是可預測的(`.<名字>.csv2tmp.<pid>`)。

修法是把暫存檔改成一開始就以 0600 建立:**先私有、最後再放寬,才是對的順序**——寫入期間該
生效的是來源的模式,而 0600 永遠不會比它更寬。

順帶記下同一段文字的另一個缺口:**擴充屬性(xattr)會遺失**,因為暫存檔是一個新檔案,沒有
任何東西把它們複製過去。原本寫著「仍然不會被保留的有兩件」,實際上是三件。

## FJ. 那條拒絕又漏了一半(2026-08-21 修正,T160c/e/f)

FG 才剛把「`--build-index` 與讀取動詞併用」補進拒絕清單,第 61 回合就找出它仍然漏掉的:
`-r`(明確打出來時)、`--json`、`-md`,以及**兩個管理用旗標同時給出**(其中一個會被另一個
丟棄,而完全不涉及動詞)。

`-r` 那一條是我刻意排除的,理由是「它同時也是預設值」。那個理由對「預設」成立,對「一個
真的打了 `-r`、卻沒有拿到輸出的呼叫端」不成立——**同一個字,兩種身分,而我只想到一種。**

---

## FK. 兩個位元組的檔案:一個 UTF-16 BOM 被當成欄名(2026-08-21 修正,T162a)

第 62 回合為每一條「關於輸入」的規則,造出「剛好違反」與「剛好只差一個位元組就滿足」的兩個
檔案。兩條在邊界上破掉,這是其中之一:

```
$ printf '\xff\xfe' > B2.csv      # 兩個位元組：剛好就是一個 UTF-16LE BOM
$ csv2 -r -t -i B2.csv | od -c
0000000  377 376  \n              ← rc=0，成為一個「欄名就是那兩個位元組」的單欄 CSV
$ printf '\xff\xfea' > B3.csv     # 多一個位元組
csv2: this file begins with a UTF-16LE byte-order mark …   ← 這裡才拒絕
```

成因:`if bomPending.count < BOM.count { return }`——`BOM` 是 UTF-8 的那三個位元組,而
UTF-16 的判斷只需要兩個。於是「整個檔案就是兩個位元組」時,那個判斷永遠等不到執行。

**而那正是編輯器把一份空文件存成 UTF-16 時寫出來的檔案。** 對照之下,一個零位元組的檔案
——語意上同樣是空的——會因為「沒有宣告自己的形狀」而被拒絕:**兩條規則在相鄰的大小上互相矛盾。**

## FL. 「任何位置的空白行都會被拒絕」在單欄檔案上不成立(2026-08-21 以文件處理,T162e/f)

```
$ printf 'a\n\n' > one.csv
$ csv2 -r -t --json -i one.csv
{"record":1,"line":2,"fields":{"a":""}}      ← rc=0
```

那條規則是我 2026-08-21 寫的,寫成了全稱。**在單欄檔案裡,一個空白行與「一筆只有一個空欄位
的紀錄」是同一組位元組**,沒有東西可以拒絕——而那個錯誤訊息本身的措辭是從欄數生成的,因此
讀者從文字裡推導不出這個例外。

沒有改行為:拒絕它,等於讓一個單欄檔案沒辦法在自己的一行上放一個空值。改的是文件,並指出
`""` 是「讓檔案自己說清楚」的寫法(讀起來完全一樣)。

順帶補上一條從來沒有寫下來的格式規則:**`.csv2` 必須以換行結尾,`.csv` 不必**——前者「一筆
一行」,停在行中間就是撕裂的最後一筆。

---

## FM. 輸出形狀取決於另一個旗標的「數值」(2026-08-21 修正,T163)

第 62 回合跑了約六十組「拒絕表沒有列出」的旗標配對。這一組會靜默地改變輸出的**形狀**:

```
$ csv2 -contains HIT -A 0 -i ctx.csv | head -1
6:2	b	HIT          ← 定位報告（TAB 分隔）
$ csv2 -contains HIT -A 1 -i ctx.csv | head -1
6,HIT               ← CSV 紀錄
```

README 寫的是「`-A`／`-B`／`-C` **蘊含 `--filter`**」,沒有條件;而實作寫的是
`after > 0 || before > 0`。於是一支寫 `-A "$N"` 的腳本,會依一個變數拿到兩種不相容的格式,
rc=0,什麼也不說——**那正是 README 開頭那句「挑錯的那一個是最容易犯的錯:`-contains` 印的是
報告,不是 CSV」,只是經由一次旗標互動抵達。**

修法:蘊含關係跟著「旗標有沒有被給」走,不跟著它的值走。筆數仍然跟著值走(T163e/f 釘住這一半,
免得修正把 `-A 0` 變成 `-A 1`)。

順帶記下同一組的另一件,那件沒有改:`-A`／`-B`／`-C` 重複給時後者勝出,而 `-C` 會同時設定兩邊,
因此 `-C 1 -A 3` 與 `-A 3 -C 1` 不同。grep 也是這樣,而 README 已寫明。

---

## FN. 「只有 `--json` 對此不出聲」——可量測地錯,而那句是我寫的(2026-08-21 修正,T164)

第 62 回合把這份文件當成「作者的對手」來讀,而它先說了一句公道話:這份文件比多數的誠實,
它按日期認錯、點名打敗過它的盲測回合、把自己給錯的建議與更正並排印出來——**而那正是讓剩下
那些「為自己說話」的句子更難被看見的原因,不是更容易。**

然後它量了這一句:

```
$ csv2 -r -t -md -i lat.csv | od -t x1
… 63 61 66 ef bf bd …        ← U+FFFD，rc=0，什麼也不說
```

`-md` 會替換,而我那句話說的是「只有 `--json` 不出聲」。三個宣稱是對的,第四個不是。

**沒有改 `-md` 的行為**:它是一種算繪、不是一次來回,`--pretty` 甚至會照「替換之後的寬度」
去補欄寬——T136 早就為 `<br>` 說過同一句話。改的是那個句子,並且把「哪些形狀交還位元組、哪些
拒絕、哪些替換」三者一起釘進 T164,免得下次又只描述其中一半。

## FO. 狀態表是十一勝一敗,而那一敗不是能力缺口(2026-08-21 處理)

同一回合:那張「可用／尚未做」的表,唯一的「尚未做」是一個**部署**決定。而實測「這個工具不做」
的有:欄位投影、不分大小寫比對、計數、格式轉換、安全的並行寫入,以及「以程式分辨不同的拒絕」。
每一項在本文後面都有描述——**而讀者最先掃到的那張表,呈現的是一個只剩一件事沒做的工具。**

兩份 README 現在都多一張「不提供／改用什麼」的表,緊接在那張表後面。

---

## FP. `-append --in-place`「從不把檔案讀到結尾」——它會,而且已經會了一段時間(2026-08-21 修正,T165)

第 63 回合。README 用**同一個理由**在三個地方解釋同一件事:

```
README.md:398   fast path never reads the file to the end. An existing …
README.md:1574  --in-place` builds none — its fast path never reads to the end — …
README.md:1733  --in-place` does not replace one either, because its fast path never reads
README.zh-TW.md:327   `-append --in-place` 也不會建,因為它的快路徑根本不會把檔案讀到結尾
README.zh-TW.md:1414  `-append --in-place` 同樣不會替換它,因為它的快路徑根本不會讀到檔尾
```

而 `src/Run.swift` 裡那條路徑上,**每一次追加都無條件呼叫 `validateBeforeAppend()`**,它從第一個
位元組解析到最後一個。那個呼叫是為了修「一筆停在未關閉引號裡的紀錄」而加的——當時連同它上方
那段長註解一起加,註解自己就寫著「代價是一次快路徑當初就是為了避免它的掃描」。**加的時候改了
`-append` 條目的計時表(`:302`,0.07/0.24/0.92 s)與 `:1809`,沒有改那三處**。

實測(本機,中位數 5 次,inode 追加前後相同):

```console
2.0 MB → 50 ms   8.0 MB → 188 ms   35.0 MB → 802 ms
```

線性,與 README 自己 `:302` 的表一致。「O(1) 的是**寫出的位元組**,不是時間」才是真的。

**形狀:一個理由被修掉之後,只有引用它的其中一部分被更新。** 與 DN→FG→FJ 同一族,但這次
被留下的不是一條規則的另一半,而是**同一句話的另外三份副本**。

**而它的後果不只是那三句話。** 那個理由同時被用來正當化一項**行為**:「`-append --in-place`
不會建索引」。README 自己的規則是「下一個**寫入檔案**、或**本來就必須讀到檔尾**的操作,會寫回
一份好的索引」。追加兩項都符合,卻是唯一的例外,而例外的理由已經不成立——那次掃描本來就在跑,
順手記格點幾乎免費。`src/Index.swift` 的 `noteAppend()` 與 `src/Run.swift` 追加尾端的註解,
都還寫著「沒有索引時不在此建立:為了一個 O(1) 的操作去做一次 O(n) 全掃描,會把快路徑的意義
完全抵銷」——那次 O(n) 全掃描已經在那裡了。

修法是讓那次「本來就在跑」的驗證掃描順便建索引,而不是把三句話改成描述一個沒必要的例外。

---

## GA. 追加寫進索引的那個行號,少了「上一筆佔掉的行數」(2026-08-21 修正,T166)

驗證 FP 時自己撞到的,**不是第 63 回合回報的**。

`-append --in-place` 是唯一一條「延續」索引而不是重建索引的路徑,而它這樣算新紀錄的起始行:

```swift
var line = Int(idx.lastLine) + prefix.count   // Run.swift:1631
```

`lastLine` 的定義寫在 `src/Index.swift:40`:**「最後一筆紀錄『開始』的那一行」**。因此這個算式
給的是「上一筆開始的行」,而不是「下一筆開始的行」——中間少了上一筆自己佔掉的行數(至少一行,
引號內含換行時更多)。

重現(header + 第 1 筆跨兩行 + 到第 256 筆,追加第 257 筆恰好落在格點上):

```console
$ export CSV2_INDEX_MIN_BYTES=0
$ csv2 --build-index -i b.csv
index built: 256 records, stride 256, 1 grid points
$ csv2 -append 'r257,n257' -i b.csv --in-place
$ csv2 -mid 257,257 --json -i b.csv | sed -n 2p
{"record":257,"line":258,"fields":{"id":"r257","note":"n257"}}
$ csv2 -mid 257,257 --json --no-index -i b.csv | sed -n 2p
{"record":257,"line":259,"fields":{"id":"r257","note":"n257"}}
```

**rc=0,兩者相差一行,而索引的那一個是錯的。** 直接讀 sidecar 的位元組也看得到:

```console
$ python3 -c "import struct;b=open('b.csv.index','rb').read();d=open('b.csv','rb').read();
off,ln=struct.unpack_from('<QQ',b,96+16);print('stored',ln,'true',d[:off].count(10)+1)"
stored 258 true 259
```

修法不是去補「上一筆佔幾行」——索引裡沒有那個數字,而 v4 也不該為此擴欄。修法是:那條路徑
**現在會把檔案讀到結尾**(見 FP),於是換行數是現成的,新紀錄的起始行 = 檔案裡的換行總數 + 1 +
(補上的那個換行,0 或 1)。這是精確值,而且不依賴索引先前存了什麼。

---

## GB. `--verify-index` 不驗它自己存的行號,所以 GA 通過了驗證(2026-08-21 修正,T166d;它一啟用就抓到 GD 與 GE)

同上一條。GA 那份索引裡有一個確定是錯的行號,而:

```console
$ csv2 --verify-index -i b.csv
index OK: 257 records, stride 256, 2 grid points
$ echo $?
0
```

README 說 `--verify-index` 是「O(n) 的完整比對,涵蓋索引的**全部三項宣稱**:格點偏移量、紀錄
筆數,以及是否有紀錄跨行」。自 v4 起索引存的是**四項**——每個格點還帶一個行號——而驗證沒有跟上。

**形狀:一個格式加了一個欄位,而「證明這份索引是對的」那個函式沒有把新欄位加進證明。** 這與
T79 是同一個門:一份索引宣稱了一件「沒有任何東西重新推導過」的事。差別只在那次是筆數,這次是
行號,而行號更難察覺——它只在 `--json`、`--physical` 與 `@L` 位址上露臉。

---

## FQ. 「holds 9 MB」——那 9 MB 是這個行程的地板,不是 `--pretty` 配置的(2026-08-21 修正,T167)

第 63 回合。`CSV2_PRETTY_MAX_BYTES` 的說明(`:1613`)要教的是「上限量的是**被對齊的材料**,不是
輸入檔」,而它舉的例子把一個數字釘在那個概念上:

> `-mid 150000,150004 -t -md --pretty` on a 23 MB file **holds 9 MB** and succeeds

實測:

```console
$ csv2 -mid 150000,150004 -t -i big.csv | wc -c
     237                                   ← 材料是 237 bytes
$ /usr/bin/time -l csv2 -mid 150000,150004 -t -md --pretty -i big.csv   → 7.45 MB peak RSS
$ /usr/bin/time -l csv2 -tail 1 -i big.csv                             → 7.34 MB peak RSS
```

**那個數字是 `csv2 -tail 1` 也要付的固定開銷**,與 `--pretty`、與「被對齊的材料」都無關。照字面
讀它的人會得到「5 筆佔 9 MB」,於是推出「16 MiB 上限只夠 pretty 兩個這種切片」——與同一句話裡的
「always fine」直接矛盾。

**規則本身是對的**(二分法確認:材料 15.0 MB 通過、18.8 MB 拒絕)。錯的是被拿來教它的那個例子。

---

## FR. 「訊息會指出請求、上限與變數名稱」——`-tail` 是,`-B` 不是,而 `-C` 指的是沒被打過的旗標(2026-08-21 修正,T168)

第 63 回合(前兩項),第三項是驗證時自己撞到的。

```console
$ CSV2_MAX_BUFFER_RECORDS=5 csv2 -tail 6 -i s.csv
csv2: -tail 6 exceeds the buffered-record limit (5); raise CSV2_MAX_BUFFER_RECORDS if you really mean it
$ CSV2_MAX_BUFFER_RECORDS=5 csv2 -contains MIT -B 6 -i s.csv
csv2: -B 6 exceeds the buffered-record limit (5)          ← 沒有變數名稱
$ CSV2_MAX_BUFFER_RECORDS=5 csv2 -contains MIT -C 6 -i s.csv
csv2: -B 6 exceeds the buffered-record limit (5)          ← 使用者打的是 -C
```

安全性質(拒絕而不截斷)在三者上都成立,rc=1。壞掉的是「撞牆的人被告知該轉哪個旋鈕」——第二則
沒說,第三則還指了一個他沒碰過的旗標,於是他會去找自己的指令列裡並不存在的 `-B`。

**形狀:一句涵蓋兩個旗標的宣稱,只被其中一個滿足。** 與 FJ 同族。

---

## FS. 「兩種都很便宜」——實測其中一種比它保護的那次搜尋還貴(2026-08-21 以文件處理)

第 63 回合。README `:530` 對「sidecar 可能過期」給了兩條出路,並稱兩者都 cheap:

```sh
csv2 --verify-index -i f.csv2               # O(n)
csv2 -contains "old" --no-index -i f.csv2
```

實測(17.7 MB / 450,000 筆,中位數 5 次):

```
--verify-index            451 ms
-contains(用索引)         204 ms      → 路線一合計 655 ms
-contains --no-index      528 ms      → 路線二
```

**對「只搜一次」的人,先證明再搜比完全不用索引還慢 1.24 倍。** 兩次以上才划算,損益平衡大約在
1.3 次——而那個數字文件裡沒有。

---

## FT. `-log` 用了一個它自己那一節沒有記載的跳脫,而它給的解碼步驟會解錯(2026-08-21 修正,T169)

第 63 回合。`-log` 那一節(`:862`)把跳脫集合寫成一份**四個的封閉清單**,並在 `:888` 指示讀者
怎麼消化它:

> A newline, tab, CR or backslash is written as `\n`, `\t`, `\r` or `\\`.
> Unescape the line first (`\n`, `\t`, `\r`, `\\`), then read the quoted fields.

實測——值裡有 ESC 與 BEL:

```console
$ csv2 -update 1:2 "$(printf 'e\033[31mR\007b')" -i l.csv --in-place -log lg.txt
$ sed -n 2p lg.txt
2026-08-21T11:52:57.926+08:00 INFO  update 1:b: "old" -> "e\x1B[31mR\x07b"
```

程式是對的:其他控制字元一律寫成 `\xNN`、大寫十六進位——那正是**定位報告**那一節(`:480`)已經
記載的同一套約定。錯的是 `-log` 那一節說自己只有四個,並把一份不完整的解碼步驟講成足夠的。

照那份步驟寫出來的稽核腳本,會把一個 17 字元的值重建成 21 個字面字元,然後回報一個不存在的
不一致——**在這份文件自己稱為「權威、絕不截斷」的那個輸出上**。

---

## FU. argv 在 NUL 處截斷,而同一個邊界上的另一半已經有一條拒絕(2026-08-21 以文件處理,T171)

第 63 回合的第 1 題:只用文件推薦的做法,做出一串「結尾是資料悄悄變短」的指令。

```console
$ printf 'pkg,note\nzlib,before\x00after\nzstd,plain\n' > nul.csv
$ addr=1:2
$ val=$(csv2 -get "$addr" -i nul.csv; printf x); val=${val%x}; val=${val%$'\n'}
$ csv2 -update "$addr" "$val" -i nul.csv --in-place ; echo $?
0
$ csv2 -get 1:2 -i nul.csv | od -t x1 | head -1
0000000 62 65 66 6f 72 65 0a                      ← before,六個位元組不見了
```

**csv2 看不到這件事**:截斷發生在 `execve`,csv2 收到的就是 `before`,而它忠實地寫下了 `before`。
zsh 那一端反而是好的(`set -x` 顯示變數裡的 NUL 完好)。

但這棵樹**已經在這個邊界上蓋了一條拒絕**:拒絕表對「不是合法 UTF-8 的值」寫著「Swift 用替代字元
解 `argv`,位元組已經沒了……把值放進檔案,位元組在那裡活得下來」。也就是說文件**早就認定 argv
是一條有損通道**,而它對同一條通道上「截掉整個尾巴」的那一半,沒有一句話。

兩句各自為真、合起來誤導人的話:

- `:715`「**NUL 與其他控制位元組原樣接受**……它們會 round-trip」——對**檔案**那條路完全成立
  (實測 `-r -t` 位元組相同、`--json` 給 ` `、報告給 `\x00`)。
- `:501–517` 那個「先取值、再寫回」的配方,**把唯一一個 shell 陷阱指名、修好、還自陳上一版
  漏了第三行**。那種「已經徹底審過」的語氣,讀者會當成這個邊界已經關上了。

**唯一記下真相的是稽核軌跡**——`update 1:note: "before\x00after" -> "before"`——而那要你有加 `-log`
(配方沒有),而且要看懂它得先知道 FT 那個沒被記載的 `\xNN`。

程式端沒有可修的東西。文件端有三處:那個配方、那句 round-trip、以及拒絕表裡那條已經在講 argv 的
說明。

---

## FV. 四個沒有標價的保證(2026-08-21 以文件處理,材料上限由 T167 釘住)

第 63 回合的第 4 題。實測(17.7 MB / 450,000 筆):

| 保證 | 文件寫的價錢 | 實測 |
|---|---|---|
| `--build-index`,也就是那個 5.6 ms 視窗的來源 | **沒有** | **505 ms**,是它換來的那次視窗的 24 倍;要約 130 次視窗才回本 |
| `--verify-index` 的 O(n) 證明 | 「O(n) because it has to be」,沒有數字,而且被稱為 cheap | **451 ms**(見 FS) |
| `-o` / `--in-place` 的原子改名 | 名稱、權限(0600)、原子性都寫了 | **峰值磁碟是檔案的 2 倍**——完全沒寫。`:1808` 量化了「寫出的位元組」(改 1 GiB 檔的一格要寫 1 GiB),卻沒說你還要有 1 GiB **可用空間**,而這是文件自己說「唯一沒有退路」的那個保證 |
| `--pretty` 的記憶體 | 只有一個 16 MiB 的材料上限 | 材料 15.0 MB → **峰值 RSS 81 MB,約 5.4 倍**。同一則警告 `CSV2_PARALLEL_MAX_BYTES` 有(「這不是行程記憶體的上限」),`--pretty` 沒有,而這裡的倍數更大 |

---

## FW. `-debug` 的 `metrics:` 印了兩個從未被定義的數字(2026-08-21 以文件處理)

第 63 回合。`-debug` 被賣成量測工具(`:414`「Measure with it rather than guessing」),而它印的是:

```
DEBUG metrics: read_bytes=65536 file_bytes=19688912 peak_rss_bytes=9175040
```

文件只提過 `peak_rss_bytes`。受測者為了確認 `read_bytes` 不是自相矛盾——小檔案上 `-mid 2,3`
同時印出「stopping after record 3」與 `read_bytes=263`(整個檔案)——必須自己造一個 20 MB 的
fixture 才能確定那是「一個 64 KiB 緩衝區」而不是缺陷。那個 64 KiB 的數字出現在文件的另一處
(`:1163`,講 `-so` 的緩衝),兩者從未被連起來。

---

## FX. 拒絕表少了 `-insert`,WARN 清單少了 `--truncate-partial`(2026-08-21 修正,T170)

第 63 回合。兩處都是「程式做了對的事,而清單沒有把它算進去」:

```console
$ csv2 -insert 2 'a,b' -i four.csv -o out.csv
csv2: -insert 2 has 2 fields but the header has 4     ← 對的,但拒絕表只列了 -append
$ csv2 -r -t --truncate-partial -i partial.csv -o clean.csv
WARN --truncate-partial discarded 27 bytes: …         ← 對的,但 :1334 的 WARN 清單只列了兩項
```

一份宣稱自己完整的清單漏掉一項,比沒有清單糟:讀者會用「不在清單上」推論「不會發生」。

---

## FY. `--no-index` 在 `.csv` 上還會放棄平行路徑,而那寫在另一張表裡(2026-08-21 修正,T171)

第 63 回合。`--no-index` 在 `:534` 與 `:1694` 被推薦為「比較慢,但構造上就是對的」。實測慢多少:

```
-contains(用索引,平行)   204 ms
-contains --no-index      528 ms      → 2.6 倍
$ csv2 -contains pkg150000 --no-index -i big.csv -debug
DEBUG single-threaded: --no-index, and a .csv needs an index to prove one record per line
```

原因**程式自己說得很清楚**,而文件把它放在 `:1628` 的平行化要求表裡,離推薦它的那兩處很遠。
推導得出來,但沒有在該說的地方說。

---

## FZ. `-update 1:2 -- --in-place`——第三個「看起來可以貼進終端機」的片段(2026-08-21 修正,T172)

第 63 回合。`:359` 用這串解釋 `--`:

```console
$ csv2 -update 1:2 -- --in-place -i d1.csv -o d1out.csv     ← 這樣才會動
$ csv2 -update 1:2 -- --in-place                            ← 逐字照抄:
csv2: an edit needs an explicit destination …
```

它是片段而不是指令,這沒問題;有問題的是這份 README **已經為了同一件事道歉過兩次**(`-log` 那組、
加密標記那組),而這是第三個。一份自陳「我曾經印出看起來能跑但不能跑的區塊」的文件,再印一個,
會把那份自陳變成裝飾。

---

## GC. 那個檢查碼不是 FNV-1a,而註解說它是(2026-08-21 以文件處理,T166d 把常數釘住)

為了替 GB 寫一個「檢查碼合法、但行號是錯的」索引,我照 `src/Index.swift:160` 的註解在 Python 裡
重寫了那個檢查碼。算出來的值與檔案裡的不符,而**只有最高的三個位元組不同**——那不是「讀錯了
某個欄位」會有的形狀。

原因是這一個字面值:

```swift
h = h &* 0x1000_0000_01b3      // 底線的分組錯了一個 nibble
```

FNV-1a 的 64 位元質數是 `0x100000001b3`(2^40 + 0x1b3)。上面那個是 `0x1000000001b3`
(2^44 + 0x1b3)。實測兩者:

```
以 0x100000001b3   算 → 0x7a5800e06861298f   不符
以 0x1000000001b3  算 → 0xe72f92e06861298f   符合檔案
```

**沒有安全性後果**:乘數仍是奇數,模 2^64 仍是雙射,抓位元翻轉與寫入不完整的能力不變。有後果的
是那個名字——照著註解重新實作的人(我)會算出另一個數字,然後推論那份索引壞了。

**與 FT 是同一個形狀,只是低了一層**:一份「按照文件寫成的讀取器,重現不出工具實際寫下的東西」。
FT 那次是稽核軌跡的跳脫,這次是 sidecar 的檢查碼。

改常數會讓每一份已經在磁碟上的 sidecar 被回報成「已損毀」——對一批毫無損毀的檔案說損毀。因此
改的是名字,不是常數;而測試套件現在用 Python 獨立算一次,把常數釘在「那一行以外的地方」。

---

## GD. `-insert` 建出的索引描述的是另一個檔案,而 `-mid` 照著它回答(2026-08-21 修正,T173)

**這一條是 GB 抓到的。** 在 `--verify-index` 學會比對它自己存的行號之後,既有的 T41b 與 T46b
立刻變紅——而那兩個案例從來沒有動過。順著紅字往回追,發現的不是行號,是這個。

被插入的一列走的是 `emit()`,而不是 `emitData()`。`emit()` 只推進位元組偏移量:它不增加
`outRecords`、不通知 builder、也不推進行號。於是同一次執行寫出了 N+1 筆紀錄,卻建出一份說
「N 筆」的索引,而插入點之後的每一個格點,指的位元組都已經是另一筆紀錄的開頭。

```console
$ export CSV2_INDEX_MIN_BYTES=100        # 300 筆的 ins.csv,在第 5 筆插入一列
$ csv2 -insert 5 'X,Y' -i ins.csv -o ins2.csv
$ csv2 --verify-index -i ins2.csv
index MISMATCH: record 1: index says line 1, actual 2
index MISMATCH: record 257: index says byte 2356, actual 2346
index MISMATCH: record 257: index says line 257, actual 258
index MISMATCH: record count: index says 300, actual 301
```

而讀取端照著它回答:

```console
$ csv2 -mid 257,258 -t -i ins2.csv          $ csv2 -mid 257,258 -t --no-index -i ins2.csv
id,note                                     id,note
r257,n257     ← 這是第 258 筆              r256,n256
r258,n258     ← 這是第 259 筆              r257,n257
```

**rc=0,兩個都沒有出聲,而用了索引的那一個是錯的。** 這正是本設計自己寫下的那句話所指的情況:
「一個會很快給你錯資料的索引,比沒有索引糟得多。」

同一個計數器還餵給稽核軌跡的最後一行。以修正前的二進位檔實測:

```console
$ csv2 -insert 5 'X,Y' -i ins.csv -o ins5.csv -log /dev/stdout | grep wrote
… INFO  wrote 300 records, 2 fields, atomic rename OK      ← 檔案裡有 301 筆
```

**那份「說得出這次寫入做了什麼」的紀錄,少算的正好是它剛剛插入的那一筆。**

修法是 `emitData(ins)`:被插入的一列是輸出的一筆紀錄,就該被當成一筆計。

**形狀:兩個寫出位元組的函式,只有其中一個負責記帳。** 這與 GA 是同一族(唯一一條「延續」索引
的路徑,是唯一一條能把索引記錯的路徑),而它存活得更久,因為 `-insert` 的**資料**一直都是對的
——錯的只有旁邊那份 sidecar,而在 GB 之前,沒有任何東西會去讀它並提出異議。

---

## GE. 一次寫入建出的索引,說第 1 筆在第 1 行(2026-08-21 修正,T174)

同樣由 GB 抓到,是 T41b 紅字裡的第一行。

標頭列是透過 `emit()` 寫出去的,而行號是在 `emitData()` 裡數的。於是標頭推進了偏移量、沒有
推進行號:一份 `.csv2`(兩列標頭)寫出後,索引說第 1 筆在第 1 行,而它在第 3 行。

```console
$ csv2 --verify-index -i ix.csv2
index MISMATCH: record 1: index says line 1, actual 3
```

差距**恰好等於標頭列數**,因此 `.csv` 上是差 1、`.csv2` 上是差 2——每一份由寫入建出的索引都有,
自 v4 加進行號那天起就有,而在 GB 之前沒有任何東西看過它。

修法是把行號的計數移進 `emit()`——也就是那個「每一個離開的位元組都經過」的函式——並讓
`emitData()` 呼叫它,而不是各寫一份。**兩份記帳會分岔,一份不會。**

---

## GF. `--in-place` 接受選取動詞,把檔案截斷成那個選取,rc=0、無聲、且稽核軌跡不記(2026-08-21 修正,T175)

第 64 回合。這是本輪最重的一條,而且它同時是三種沉默。

```console
$ wc -c g.csv
      16 g.csv                      # a,b / 1,x / 2,y / 3,z
$ csv2 -head 1 -t -i g.csv --in-place -log lg.txt
$ echo $?
0
$ wc -c g.csv
       8 g.csv
$ cat g.csv
a,b
1,x
$ cat lg.txt
2026-08-21T12:53:18.907+08:00 INFO  csv2 -head 1 -t -i g.csv --in-place -log lg.txt
```

**三筆紀錄變成一筆,stdout 沒有輸出,stderr 沒有輸出,rc=0,而 log 裡只有那一行「呼叫」——
沒有 `wrote N records`。** 同樣可重現的還有 `-tail 2 -t --in-place`、`-mid 5,9 -t --in-place`。

而 README 對那一行 `wrote N records, M fields, atomic rename OK` 是這樣說的:

> the line that says the write completed, **and the one to look for when asking whether an edit landed**

**於是這個工具最具破壞性的操作,同時是它最少被稽核的操作。** 一個照著 README 的指示去問
「這次執行到底寫了沒有」的稽核者,對一次剛剛丟掉檔案 5/6 內容的執行,會得到「什麼也沒寫」。

**擋在使用者與這件事之間的,是 `-t`——一個關於「標頭」的旗標,不是關於安全的旗標。** 沒有
`-t` 會被那條「寫資料列到宣告了標頭的格式需要 -t」的拒絕擋下;`-i x -o x` 會被擋下並被指向
`--in-place`。因此 `--in-place` 是唯一的入口,而守門的那一個旗標,守的是另一件事。

兩份 README 都沒有寫這件事(受測者對 `--in-place` 逐處 grep 過,每一處都在「編輯」的脈絡裡)。
拒絕表裡有「`-head` 搭配 `-o` 而沒有 `-t`」,沒有「`-head` 搭配 `--in-place` 而**有** `-t`」。

修法是拒絕:`--in-place` 在文件裡的定義是「就地**編輯** -i」,而選取不是編輯。要把一個檔案裁成
一個選取,請寫到新檔案。理由不是純潔性,是這條路徑上「打錯一個旗標」與「按計畫執行」在輸出上
完全無法分辨——而這正是這個專案存在所要消除的那一類失敗。

---

## GG. 錯誤訊息把原始控制位元組送到 stderr,包括會擦掉那一行的 ESC(2026-08-21 修正,T176)

第 64 回合,而它是從「試圖偽造第三行失敗」那個方向找到的:行數的承諾守住了,**跳脫的規則沒有**。

```console
$ csv2 -delete -col "$(printf 'na\033[2Kme')" -i f.csv -o o.csv 2>&1 | head -1 | od -c
0000020    n   a   m   e   d       "   n   a 033   [   2   K   m   e   "
$ csv2 -delete -col "$(printf 'na\tme')" -i f.csv -o o.csv 2>&1 | head -1 | od -c
0000020    n   a   m   e   d       "   n   a  \t   m   e   "   ;       t
```

**stderr 上出現了實際的 ESC 與 TAB 位元組,而它們來自輸入。** README 為「定位報告要跳脫」給的
理由是:「ESC 也能抹掉它正被印出的那一行——也就是承載那個位址的那一行。」同一個危害,同一套
理由,不同的路徑,而那兩條路徑在文件裡只隔一行。

原因是 `lineEscape()` 只處理換行與歸位字元。那是**刻意**的:2026-08-20 試過「全部都跳脫」,結果
弄壞了那些「教你怎麼跳脫」的訊息(`undefined escape sequence \q` 變成 `\\q`),因為一個關卡分不出
「作者的散文」與「插進去的值」。那個決定對**反斜線**是對的。它對**控制字元**不對:csv2 自己的
散文裡沒有 ESC、沒有 BEL、沒有 TAB——那些一律來自資料。

因此修法是把 `lineEscape()` 擴到「C0 控制字元與 DEL」,而**繼續**放過反斜線;那則教學訊息因此
仍然是對的,而終端機注入從每一則訊息上被關掉——包括還沒有人寫的那些。

---

## GH. `ERROR` 那一行分不出「字面的反斜線 n」與「一個換行」,而同一次執行的 `INFO` 那一行分得出(2026-08-21 修正,T176c)

同上一條,而這一半是精確度而不是終端機安全。兩次執行、兩個不同的欄名:

```
INFO  … -delete -col na\nme  …          ← 真正的 LF,被正確跳脫
ERROR no column named "na\nme"; …
INFO  … -delete -col na\\nme …          ← 字面的反斜線 n,被正確加倍
ERROR no column named "na\nme"; …       ← 與上一則逐位元組相同
```

**兩則 INFO 分得出來,兩則 ERROR 一模一樣。** 而 README 給的解碼步驟是「先解開 `\n`、`\t`、`\r`、
`\\` 與 `\xNN`,再讀那些帶引號的欄位」——把它套到任何一則 ERROR 上,都會得到一個帶著「真換行」的
名字。**於是那個從來沒有換行的名字,被讀出了一個換行,而讀的那一端 rc=0,什麼也看不出來。**

修法不是把反斜線也丟給那個關卡(見 GG:那會弄壞教學訊息),而是在**插值的地方**把值完整跳脫——
`no column named "…"` 正是 README 拿來當範例的那一則,它現在走 `reportEscape`。「值」與「散文」
需要相反的處理,而分得出兩者的只有插值的那一點。

---

## GI. `--in-place` 的診斷印的是解析過 symlink 的路徑,`-o` 印的是你打的那一個(2026-08-21 以文件處理)

第 64 回合。macOS 上 `/private/tmp/x` 會變成 `/tmp/x`;相對路徑會被絕對化。

這是 DP 那個修正的**刻意**後果——`--in-place` 的意思是「編輯這個檔案」,而 symlink 不是那個檔案,
因此輸出路徑會被解析。但它從未被寫下來,而它有影響:README 自己說「以程式分辨不同的拒絕」只能靠
比對英文字句,那麼一個想從訊息裡認出「自己那個路徑」的腳本,在 macOS 的 `--in-place` 上會認不出來。

以文件處理:訊息裡的路徑是「csv2 實際會寫的那一個」,而在 `--in-place` 上那是解析過 symlink 的路徑。

---

## GJ. WARN 的判準讀起來是一條原則,實際上是一張封閉清單(2026-08-21 以文件處理)

第 64 回合。README 說:

> 一個 `WARN`,是「執行成功了,但做的事幾乎可以確定不是呼叫端想要的」

接著列了四種具體情況。而 GF——把 22 筆裡的 21 筆銷毀——完全符合那條原則,卻沒有 WARN;
而「什麼也沒選到、什麼也沒破壞」(`-mid` 越過檔尾)反而有。

**讀者無法從那段文字判斷自己拿到的是哪一種承諾。** GF 修掉之後那個具體矛盾消失了,但那段文字
仍然把一張清單寫成一條原則。改法是照實說:那是一張清單,而清單的內容就在下一句裡。

---

## GK. 一個選取加上 `-hash`／`-encrypt`／`-decrypt` 再加 `--in-place`,照樣把檔案截斷——那道守衛是我昨天寫的(2026-08-21 修正,T177)

第 65 回合。GF 修好的那個缺陷,**加一個旗標就回來了**:

```console
$ csv2 -head 1 -t -i T.csv --in-place
csv2: -head selects records; --in-place writes an EDIT back to its input, …
rc=1,22 筆完好                                    ← GF 的守衛,正確

$ csv2 -head 1 -hash license -i T.csv --in-place -log L.log
rc=0
22 筆 → 1 筆
$ cat L.log
… INFO  csv2 -head 1 -hash license -i T.csv --in-place -log L.log
… INFO  hashing columns license with NO key (unsalted SHA-256)
```

**rc=0、兩條輸出流上什麼也沒有、log 裡沒有結果行。** 五種形式全部可重現:`-head`+`-hash`、
`-tail`+`-hash`、`-mid`+`-encrypt`、`-contains --filter`+`-hash`、`-head`+`-decrypt`。

**`-decrypt` 那一個最糟**:六筆 ChaCha20-Poly1305 密文變成兩筆明文,而帶著鹽的檔頭被重寫。
README 對那個鹽的說法是「沒有它,密文再也沒有任何人解得開」。四筆密文與它們的鹽一起消失,rc=0。

**原因是我寫的那道守衛用錯了謂詞。** 它問的是「有沒有編輯動詞?」

```swift
if o.edits.isEmpty && o.encryptCols == nil && o.decryptCols == nil && o.hashCols == nil {
```

而規則是「有沒有**選取**?」。`-hash` 讓第一個條件為假,於是守衛整個跳過。而拒絕表裡我自己寫的
那一列說的是另一件事:「a SELECTION with `--in-place`」——**表寫的是規則,程式做的是另一個謂詞**,
兩者恰好在要命的地方分岔。

而這條路徑之所以連 `editing and selection cannot be combined` 那道舊守衛也躲過,是因為那道守衛
的清單是 `-insert`/`-append`/`-delete`/`-update`。**`-hash` 掉在兩道守衛中間。**

**形狀:一條規則被實作成「另一個剛好在當時等價的條件」。** 這與 DN→FG→FJ 同族,而這次的
「當時」只有一天——GF 是 2026-08-21 修的,GK 是同一天被找到的。修法是照規則本身寫:
`selecting || (沒有編輯也沒有轉換)`。而「有轉換、沒有選取」必須繼續可用——
`-r -hash col --in-place` 重寫每一筆、不丟掉任何一筆,那正是就地保護存在的用途。

---

## GL. 每一次保護寫入的稽核軌跡,都少了那一行「結果」(2026-08-21 修正,T177d)

同一回合。README 對 `wrote N records, M fields, atomic rename OK` 的說法是:

> **the one to look for when asking whether an edit landed**

實測(修正前):

| 執行 | 有那一行嗎 |
|---|---|
| `-update … --in-place -log` | 有 |
| `-delete 2 --in-place -log` | 有 |
| `-hash license -o … -log` | **沒有** |
| `-encrypt license -keyfile … -o … -log` | **沒有** |
| `-head 1 -hash license --in-place -log`(毀掉 21 筆) | **沒有** |

**原因與 GK 同源**:`-hash`/`-encrypt`/`-decrypt` 沒有「編輯」,因此 `main()` 把它們送去
`runSelect` 而不是 `runEdit`——而那一行寫在 `runEdit` 裡。於是「結果無法還原」的那一類編輯,
恰恰是那行「結果」缺席的那一類。

一個照著 README 的指示去問「這次執行到底寫了沒有」的稽核者,對一次剛剛把一整欄變成雜湊、
或剛剛毀掉 21 筆的執行,得到的答案是「什麼也沒寫」。

---

## GM. 「加上 `--yes` 會讓輸出更強」——實測用一次 `csv2` 呼叫就把六個值全部還原(2026-08-21 以文件處理,T178)

第 65 回合。README 的 `-hash` 一節花了很多篇幅警告「不加金鑰的雜湊可以用字典還原」,接著說:

> **Pass `-keyfile` and it becomes HMAC-SHA256.** … the digests now depend on a secret and
> **the word list is useless without it**.
> So adding `--yes` to make a script non-interactive **strengthens the output**.

而 `--yes` 的意思是「不詢問、直接用預設金鑰」,那把預設金鑰是**這台機器上的一個檔案**:

```console
… INFO  using the default multissh key at /Users/…/.multissh/generated/mldsa44-ed25519.key.raw (--yes)
… INFO  hashing columns license with a key from … (fingerprint 9c65c01a)
```

攻擊者不需要讀那個檔案,也不需要看到明文——他只要能執行 `csv2`:

```console
$ printf 'w,license\n1,Zlib\n2,MIT\n…\n' > wordlist.csv
$ csv2 -hash license --yes -i wordlist.csv -o wl.csv -t     # rc=0，一次呼叫
$ head -1 wl.csv ; head -1 受害檔.csv
w,license:hmac:9c65c01a
pkg,ver,license:hmac:9c65c01a                                ← 同一個指紋
```

以摘要對接後:**六個值全部還原**。不加金鑰的那種還原了五個;「被強化過」的這種還原了六個。

那句話把「有金鑰」與「有秘密」混為一談。一把「這台機器上任何行程都能用一個有文件記載的單字
旗標取得」的金鑰,對「本地讀取者」不是秘密——而本地讀取者正是整個 `-hash` 一節所設想的威脅
(「任何拿到這個雜湊過的檔案的人」)。

**兩個加重情節,而且都出自 README 自己**:檔案裡的標記 `license:hmac:9c65c01a` **公告了**
這次用的是預設金鑰;而 README **把那個指紋印在文件裡**,所以攻擊者連猜都不必猜。受測者第一次
就重現出 `9c65c01a`。

`-keyfile` 搭配一把真正隨機的 32 位元組金鑰是穩的——同樣的攻擊在金鑰不對時什麼也還原不出來。
缺陷限於 `--yes`,而 README 恰恰是在「非互動、沒有人在看」的場合推薦它。

程式端不改:`--yes` 的用途就是「不要問我」,而它記錄了自己用了哪一把。改的是那句話。

---

## GN. 訊息裡的路徑有四種呈現,而我昨天寫的那兩句話把它們都說反了(2026-08-21 以文件處理)

第 65 回合。GI 那一條我以文件處理,而**我寫下的那段話沒有量過**:

> `-o` echoes what you typed … A diagnostic names the path csv2 will actually write, which
> under `--in-place` is the resolved one

實測:

| 訊息 | 打的 | 印出來的 |
|---|---|---|
| `-o md1.csv` 的拒絕 | `md1.csv` | `/private/tmp/…/md1.csv` — 絕對化 |
| `--in-place` 選取守衛 | `s.csv` | `s.csv` — 照打的 |
| `cannot open input file` | `./nope.csv` | `./nope.csv` — 照打的 |

**兩句都說反了。** 而真正的規則其實簡單,且與程式一致:**輸入路徑照打的印,輸出路徑印解析過的**
——因為 `--in-place` 只解析「輸出」(那是 DP 那個修正的內容),而選取守衛引用的是 `-i` 的參數,
所以它照打的印。

**形狀:一句「為了補上文件缺口」而寫、卻沒有量過的話。** 這與 FH（「只有 `-contains` 會讀
sidecar」）、FN（「只有 `--json` 對此不出聲」）是同一族,而這是第三次。

---

## GO. `-rownum`:一個「顯示」旗標寫出了一個真的欄位,而 `--en`／`--zh` 清不掉它(2026-08-21 修正,T179)

第 65 回合,三件相關的事。

**(a) `-md` 的標頭。** `-rownum` 的那一格被寫死成 `rownum<br>列號`:

```console
$ csv2 -r -t -rownum -md --en -i pkgs.csv2      → |rownum<br>列號|pkg|ver|note|
$ csv2 -r -t -rownum -md --zh -i pkgs.csv2      → |rownum<br>列號|套件|版本|備註|
$ csv2 -r -t -rownum -md -i pkgs.csv            → |rownum<br>列號|pkg|ver|note|
```

README 對 `--en`／`--zh` 的說法是「gives one clean row instead」,而它們唯獨清不掉 csv2 自己
發明的那一格;而一份**只有一列標頭**的 `.csv`,在一張「以『資料有兩列標頭』來解釋合併」的表格裡,
得到一個 `<br>` 格與其他純文字格並排。已修:那一格現在跟著其他每一欄的規則走。

**(b) `-rownum` + `--json` 被安靜地忽略。** 沒有 rownum 鍵、`fields` 不變、rc=0——而
`--a1`、`--physical` 在同樣的情況下被拒絕,`-get` 更是**指名 `-rownum`** 並以「它會被忽略」
為由拒絕。已修:`--json` 也拒絕它。

**(c) `-rownum` + `-o` 把生成的欄位寫進檔案,而其後每一個位址都永久位移一格。**

```console
$ csv2 -head 2 -t -rownum -i pkgs.csv -o rn.csv
$ head -1 rn.csv                → rownum,pkg,ver,note
$ csv2 -get 1:1 -i pkgs.csv     → zlib
$ csv2 -get 1:1 -i rn.csv       → 1
```

而 README 對位址穩定性的說法是:「an address you found earlier … **has to keep meaning the
same cell no matter which display flags a later run uses**」。跨過 `-o` 之後那句話不成立。

(c) 未改行為:把列號輸出成一欄是正當的匯出需求,而沒有別的做法可以達成。改的是文件——那個
代價現在寫在旗標條目裡,而不是只寫「讀取者會看到 rownum 在第 1 欄」。

---

## GP. 讀標記的兩個建議用 `cut -d,` 切 CSV——正是這個工具存在所要防止的那件事(2026-08-21 修正,T180)

第 65 回合。README 印了兩次:

```sh
head -1 masked.csv | cut -d, -f7            # -hash 那一節
head -1 e$i.csv | rev | cut -d, -f1 | rev   # -encrypt 那一節
```

在最後一欄的欄名含有帶引號的逗號時(README 自己說那是真實且可達的:「`-delete -col a,b`
指的是一個叫做 `a,b` 的欄位,而那也是含逗號的欄名唯一抵達得到的方式」):

```console
$ head -1 cmh.csv
pkg,"secret, real:hash"
$ head -1 cmh.csv | rev | cut -d, -f1 | rev
 real:hash"                                   ← 半個值，rc=0
```

而同一份 README 在另一處說:「**Do not reach for `cut` against `--filter` or `-mid` output:
that is CSV… That failure is why csv2 exists; getting it from csv2's own output would be a
poor joke.**」**標頭那一行也是 CSV。**

正確的工具存在、而且有記載,只是從來沒有被當成「怎麼讀標記」的答案:

```console
$ csv2 -r -t --json -i cmh.csv | head -1
{"meta":{…,"protected":{"secret, real":"hash"}}}
```

兩個配方都已改成這一個。這條同時違反了本機全域 `CLAUDE.md` 的第一條規則,而那條規則的理由,
正是這棵樹付過的代價。

---

## GQ. `-hash`／`-encrypt`／`-decrypt` 在文件裡沒有被歸類,而三道守衛對它們的答案各不相同(2026-08-21 修正)

第 65 回合把 GK 與 GL 的共同根因指了出來,而它是文件問題:**保護動詞是「編輯」還是「選取」,
文件從來沒說。** 它們不在拒絕表列出的編輯動詞清單裡(`-insert`/`-append`/`-delete`/`-update`),
不在選取清單裡(`-head`/`-tail`/`-mid`/`-contains`/`-r`),自己住在 `PROTECTION` 一節。

於是三道守衛給了三種答案:對 `--in-place` 它們算編輯(GK),對「編輯+選取」那道守衛它們不算編輯,
對「編輯需要明確目的地」那條規則它們也不算——因此:

```console
$ csv2 -hash license -i s.csv          # 沒有 -o、沒有 -so、沒有 --in-place
pkg,ver,license:hash
zlib,1.3.2,dc65a73a…                   ← 直接寫到 stdout，rc=0
```

那是第五種輸出模式,而那張拒絕表的四動詞清單沒有涵蓋它。同樣沒有記載的還有:`-hash` **一律**
寫出標頭(文件只為 `-encrypt` 寫了這件事),以及 `-hash` 會標記 `.csv2` 的**兩列**標頭。

已修:兩份 README 現在明說保護動詞是「會重寫每一筆的編輯」、它們一律寫標頭、沒有目的地時寫到
stdout,而且它們不能與選取合用於 `--in-place`。

---

## GR. 中文 README 還留著英文版剛剛以「危險」為由刪掉的那條 WARN「原則」(2026-08-21 修正)

第 65 回合。GJ 的修正只做了一半:英文版把 WARN 從「一條原則」改成「一張封閉清單」並寫明理由,
而 `README.zh-TW.md` 在兩處仍然寫著

> **一次成功、但幾乎確定不是呼叫端本意的執行**,會有一行 WARN

**只讀中文的人拿到的,正是英文版說「會毀掉資料」的那個讀法。** 而在 GK 尚未修好時,他拿到的是
一個「確實會成功並毀掉 21 筆、而且完全不印 WARN」的工具。

**形狀:一份雙語文件,只修了一半。** 這是本專案的雙語規則存在的理由,也是它第一次被違反。

---

## GS. 「三條拒絕跟著它」——實際上有四條(2026-08-21 修正)

第 65 回合。COLS 那一段說有三條拒絕跟著欄位清單,而實測有四條:一個「名字同時匹配到兩欄」的
token 也會被拒絕,而那條拒絕寫在文件的另一個地方。數字已改,並把第四條指到它所在的位置。

---

## GT. 一份 `.csv2` 戴著 `.csv` 的名字——反方向文件寫得很長,這個方向一句也沒有(2026-08-21 修正)

第 65 回合。README 用一整段加一個工作範例加 T97 描述「`.csv` 改名成 `.csv2`」會怎麼樣,而
「`.csv2` 改名成 `.csv`」一句也沒有——同一次改名的另一個方向,產生同一類的靜默損壞:那一列
中文欄名成為第 1 筆資料,搜尋得到、也定址得到,rc=0。

而 README 推薦的自我檢查在這個方向上幫不上忙:`--json` 的第一行會說 `{"format":"csv","headers":1}`
——那句話對「名字」為真,對「內容」什麼也沒說。已補上一段,連同「怎麼確認」的實際做法。

---

## GU. `--normalize` 沒有 `-contains` 時被安靜地接受(2026-08-21 修正,T181)

第 65 回合。它的兩個鄰居 `--filter` 與 `--include-headers` 都會因「需要 -contains」而被拒絕,
而 `--normalize` 不會:rc=0,什麼也不做。`--normalize` 決定的是一次搜尋怎麼比較,沒有別的東西
會讀它。已修:同樣拒絕,並在訊息裡順帶說明「儲存的內容永遠不會被正規化」。

---

## GV. 「絕不要把 `--headers` 與編輯動詞合用」——沒有強制、沒有後果,而且與兩行之上的一條要求矛盾(2026-08-21 修正)

第 65 回合。`--headers` 條目結尾寫著 `never combine it with an edit verb`。實測三種形式:

```console
$ csv2 -update 1:2 X --headers 1 -i UP.CSV -o OUT.CSV     rc=0，正確
$ csv2 -update 1:2 X --headers 1 -i UP.CSV --in-place     rc=0，正確
$ cat s.csv | csv2 -update 1:2 X --headers 1 -si -so      rc=0，正確
```

**而第三種是被要求的**:同一個條目的第一句就說 `--headers` 對 `-si` 是**必要**的。於是那句話
禁止的,正是文件自己規定必須做的事。

「不一致」的那個情況(`--headers` 與副檔名不符)本來就已經是一條拒絕。那句話沒有守著任何東西,
只是讓讀者相信有一個他找不到的危險。已刪除,並改成那句真正成立的話。

---

## GW. CR 行尾的守衛:規則說的是「行尾」,測的是「數量」,而兩邊都裂開了(2026-08-21 修正,T180)

第 66 回合,而它是本輪最重的一條——**因為其中一半是「rc=0、沒有任何輸出、資料被讀成別的東西」**。

守衛的自陳理由是「本檔案使用 CR 行尾(OS X 之前的 Mac 慣例)」;實際的判斷是
`crAsDataCount > lfCount`。

**(a) 在理由不成立的地方觸發。**

```console
$ python3 -c "open('cr3.csv','wb').write(b'a,b\n1,x\r\r\ry\n')"
$ csv2 -r -i cr3.csv
csv2: this file uses CR line endings … convert it first with: tr '\r' '\n' < file > converted.csv
$ echo $?
1
```

**那個檔案沒有使用 CR 行尾。** 它有兩行、都以 LF 結尾,它有一筆紀錄,欄位 `b` 的值是
`x\r\r\ry`——而那正是 README 自己承諾過的資料。訊息陳述了一件關於這個檔案的假話。

邊界(LF 固定為 2):`CR=1 rc=0`、`CR=2 rc=0`、`CR=3 rc=1`。而 **照著訊息給的建議做會毀掉資料**:

```console
$ tr '\r' '\n' < cr3.csv > converted.csv
$ csv2 -r --json -i converted.csv
csv2: record 2 (line 3) is a blank line, …
```

**(b) 在理由成立的地方沉默,rc=0,而答案是錯的。**

```console
$ python3 -c "open('t3.csv','wb').write(b'col\r\"L\nL\nL\nL\"\rzz\r')"
$ csv2 -r --json -i t3.csv
{"meta":{"format":"csv","headers":1,"fields":1}}
{"record":1,"line":2,"fields":{"col\r\"L":"L"}}
{"record":2,"line":3,"fields":{"col\r\"L":"L"}}
{"record":3,"line":4,"fields":{"col\r\"L":"L\"\rzz\r"}}
{"meta":{"records":3,"matched":0}}
$ echo $?      → 0，stderr 0 bytes
```

那個檔案**確實**以 CR 結尾:一欄、欄名 `col`、第 1 筆是一個內含 `L\nL\nL\nL` 的引號欄位、
第 2 筆是 `zz`。csv2 把它讀成**三筆**,欄名成了 `col\r"L`,引號欄位沿著它自己的換行被撕開,
開引號成了標頭的一部分、閉引號成了值的一部分。CR=3、LF=3,於是 `CR > LF` 為假,守衛從未執行。

**而 README 把這個失敗描述成「已經修好」**:「原本它問的是『有沒有完全沒有 LF』,而一個結尾的
LF 就足以讓它閉嘴」。那次修正把問題從「完全沒有 LF」改成「CR 比 LF 多」。**新的問題有同一個洞,
只是從一個 LF 漲到三個。**

**修法不是再調一次數量,而是換一個精確的判斷:標頭列裡有沒有裸 CR。** 一個以 CR 結尾的檔案
沒有 LF 去結束它的第一行,因此它的全部內容都落在第一筆紀錄裡——證據永遠在標頭列。這條規則:

- 抓得到上面三種形狀(多欄、單欄、CR 與 LF 一樣多);
- 不會誤傷「紀錄裡的資料 CR」,那條承諾與它的位元組往返都完好;
- 而一個確實屬於「欄名」的 CR 仍然到得了——加一對引號,而引號內的 CR 從來就不算數。

**形狀:一條規則被實作成一個「大致相關」的統計量。** 與 GK 同族,但這一次那個統計量從一開始
就不等價,只是在當時的測試資料上剛好一致。

---

## GX. `-i` 指向一個 FIFO,得到的是「這個檔案是空的」(2026-08-21 修正,T181)

第 66 回合。

```console
$ mkfifo fifo.csv
$ { sleep 0.2; printf 'a,b\n1,x\n2,y\n' > fifo.csv } &
$ csv2 -r -i fifo.csv
csv2: fifo.csv: expected 1 header row(s), found 0
```

**那條串流有三行。** 而 README 把那句訊息記載為「零位元組檔案」的診斷——被貼進一張工單時,
它告訴第二個讀者「你的輸入是空的」。同樣的位元組走 `-si` 讀得完全正確。

兩個原因,兩個都修了:

1. **新鮮度戳記在解析之前讀走了頭尾各 64 個位元組**,而在管線上那些位元組不會回來。
   `FileStamp.of` 現在對「非一般檔案」回傳 nil——那正是這棵樹在其他每一處用來表達
   「這個輸入沒有索引」的寫法。
2. **`runSelect` 把輸入開了兩次**:`planIndex(o, plan: try openInput(o), …)` 開一次只為了
   讀那份 plan 的格式,然後丟掉,接著再開一次真正來讀。在一般檔案上那是免費的;在 FIFO 上
   第一次把管線抽乾,第二次在等一個早已離開的寫入端。現在只開一次。

修好之後,`-r`、`-contains`、`-mid`、`-tail`、`-get`、`-head` 在 FIFO 上都給出正確答案。

---

## GY. 硬連結不是一種拼法,而 `-i x -o y` 只比對拼法(2026-08-21 修正,T182)

第 66 回合。README 說那條拒絕涵蓋「不論那兩者怎麼拼寫」。實測 `./x`、`././x`、絕對路徑、
symlink 全部抓得到,而硬連結抓不到:

```console
$ ln same.csv hard.csv          # 兩者 inode 都是 175352245
$ csv2 -update 1:2 Z -i same.csv -o hard.csv ; echo $?
0
```

同一個 inode、同一個檔案,沒有拒絕——而那次執行悄悄地把連結斷開了:`hard.csv` 成了一個新的
inode,`same.csv` 留著舊內容。沒有資料遺失,因此這是本輪四條之中最輕的一條;但那句
「不論怎麼拼寫」是假的。已修:`sameFile` 現在在路徑比對之外,也比對 (dev, ino)。

Windows 上回傳 nil 而不比對:那裡的 CRT 對所有檔案都回報 inode 0,比對的答案會是
「每個檔案都是彼此」。

---

## GZ. 十六個 NUL 是一把合格的金鑰,而十五個隨機位元組不是(2026-08-21 修正,T183)

第 66 回合。那個 16 位元組下限的自陳理由是:

> A key this short is searched exhaustively in less time than this run took.

```console
$ head -c 15 /dev/urandom > k15.bin
$ csv2 -hash secret -keyfile k15.bin …     → 拒絕
$ python3 -c "open('kzero.bin','wb').write(b'\x00'*16)"
$ csv2 -hash secret -keyfile kzero.bin …   → rc=0，secret:hmac:b610bfce
```

**十六個 NUL 一次就被猜中。** 而被拒絕的那把 15 位元組隨機金鑰,大約強上 10^36 倍。規則說的是
「金鑰不可以被搜尋得到」,條件測的是 `size >= 16`。

而「16 個 NUL」不是一個假想的檔案:那正是一個**被截斷、或從未被寫入**的金鑰檔的樣子。

已修:建立保護時,拒絕「整個檔案只有一種位元組」的金鑰檔。這不是熵的估算——csv2 不做那種
判斷,一個「把呼叫端真正的金鑰擋下來」的判斷比「接受了一把差金鑰」更糟——而「只有一種位元組」
不是判斷。讀取一個「已經用弱金鑰做出來」的檔案仍然不被拒絕,與長度那條規則一致。

---

## HA. 那條 `--in-place` 拒絕的理由,對它擋下的一部分指令為假(2026-08-21 修正)

第 66 回合。那句話是我在第 64 回合寫的:

> writing a selection there would discard every record the selection does not name

而 `-mid ,`(README 說它「兩端皆開,等於每一筆」)與短檔案上的 `-head 99`(README 說它會截斷)
**指名了所有紀錄**。訊息對它們是假的。

已改成一句對它擋下的每一次執行都成立的話:選取不是編輯,而「這一次究竟會不會丟掉東西」在讀完
檔案之前無從得知——那正是它被「拒絕」而不是被「衡量」的理由。

**形狀:一條拒絕用一個「具體後果」當理由,而那個後果只在多數情況下成立。** 與 GW 同族:
一條規則,配上一個大致相關的說法。

---

## HB. `-append` 搭配 `--truncate-partial` 的訊息,斷言了一件關於檔案的事,而它沒有讀過那個檔案(2026-08-21 修正)

第 66 回合。

```console
$ printf 'a,b\n1,x\n' > ap.csv        # 完整、以 LF 結尾、沒有未關閉的引號
$ csv2 -append '9,z' --truncate-partial -i ap.csv --in-place
csv2: --truncate-partial is refused with -append: appending can only add bytes and
      cannot discard the incomplete record, …
```

**沒有「那筆不完整的紀錄」。** 這條拒絕只看旗標、在讀檔之前就觸發,於是它對完整的檔案也會
觸發,而讀者會照著訊息去找一個不存在的損壞。已改成「不論檔案內容為何」的說法:兩個旗標作為
一個要求就是不相容的。

---

## HC. 五個 `pkgs.csv`(2026-08-21 記錄,未改)

第 66 回合。README 裡的 `pkgs.csv` 在不同段落是不同的檔案:2 欄、4 欄、`pkg,ver`、`a,b`、
以及叫做 `packages.csv` 的 `pkg_name,version,source,license`。**讀者無法建出一個檔案去跑
所有範例**;受測者建了六個。

這一條沒有改,因為改法有兩種,而兩種都比現況糟:給每個區塊一個獨立的檔名(讀者要記六個名字),
或統一成一個 fixture(每個範例都得重寫,而它們各自在示範不同的東西)。記錄在此,是因為
「同一個名字在不同段落是不同的檔案」這件事,值得下一個讀者知道——尤其是在一份「叫人逐字執行
範例」的文件裡。

D6 的另一半已修:`-contains busybox` 那個區塊少印了一個命中(見 README 的更正)。

---

## HD. `-o /dev/null` 以 SIGTRAP 當機,exit 133,兩條輸出流上一個位元組也沒有(2026-08-21 修正,T184)

第 67 回合。**這一條是我前一天(GY,硬連結)的修正帶進來的**,而它把一條「有記載、正確、
兩行」的拒絕變成一次無聲的當機。

```console
$ csv2 -r -t -i t1.csv -o /dev/stdout > o.out 2> o.err
$ echo $?
133                                    # 128 + SIGTRAP
$ wc -c o.out o.err
       0 o.out
       0 o.err
```

`/dev/null`、`/dev/zero`、以及「cwd 裡指向它們的一個 symlink」都一樣,三次執行皆可重現。
而**旁邊的鄰居都是好的**:`-o` 指向目錄、`-o` 指向 FIFO,都得到那條正確的兩行拒絕。

原因在 `Platform.fileNode`:

```swift
return (UInt64(st.st_dev), UInt64(st.st_ino))
```

Darwin 的 `st_dev` 是**有號**的 32 位元 `dev_t`,而一個裝置節點的值是**負的**(`/dev/null`
是 -1)。`UInt64(-1)` 是一個 Swift trap。那條拒絕就寫在當機的下一行,永遠到不了。

**這同時打破了那句全域宣稱**:「每一種拒絕都以 1 結束……每一次都是恰好兩行 stderr」。
這裡是 exit 133、零行。而 README 拿來當這條拒絕範例的,正是 `-o /dev/stdout`。

修法是 `UInt64(bitPattern: Int64(st.st_dev))`——那個身分只會被拿去比對相等,位元樣式就是
它需要的全部。

**形狀:一個修正,在一條沒有測試覆蓋的路徑上,把「拒絕」換成了「當機」。** 前一天那個修正
有它自己的測試(T182),而 T182 測的是硬連結;沒有任何案例把 `-o` 指向一個裝置。現在有了。

---

## HE. `--truncate-partial` 說它丟掉了幾個位元組,而那個數字是編出來的(2026-08-21 修正,T185)

第 67 回合。

```console
$ printf 'a,b\n1,x\n2,"unclosed and this trails on' > part.csv
$ wc -c part.csv
      38 part.csv
$ csv2 -r -t --truncate-partial -i part.csv -o clean.csv
WARN  --truncate-partial discarded 55 bytes: an unterminated record beginning at byte 8
$ wc -c clean.csv
       8 clean.csv
```

**檔案 38 個位元組,走掉 30 個,它說 55**——比整個檔案還多。掃過一輪之後,規律是
`回報值 = 2·B + 1`(B 是開引號之後的位元組數),而真值是 `B + 前綴`:短尾巴時**少報**
(3 個位元組走掉、它說 1),長尾巴時多報將近兩倍。

原因:

```swift
let dropped = rawBuf.count + valBuf.count
```

`rawBuf` 裝的是「抵達時的位元組」(含開引號),`valBuf` 裝的是「解碼後的值」——**同一段文字
被數了兩次。**

**而同一句話的另一半永遠是對的**:「beginning at byte 8」每一次都正確。一個精確、可驗證的
子句,緊挨著一個編造的子句——那正是讓編造的那一半顯得可信的原因。

**工具裡沒有任何東西能檢查它**:這個數字沒有 `--json` 欄位、沒有 `-log` 條目、也沒有
`-debug` 行。那則 WARN 是它唯一的報告,而兩份 README 都承諾了它。修法是
`offset - recOffset`——從「這一筆開始的地方」到「輸入用完的地方」。六種大小實測全對。

---

## HF. 那張「封閉的四項 WARN 清單」漏了第五項,而它是最不該漏的那一項(2026-08-21 修正)

第 67 回合。README 在第 64 回合被改成:

> **It is a list, not a policy** — these four and no others

而:

```console
$ csv2 -r -i o1.csv -log adir 2>&1 >/dev/null
csv2: … WARN  cannot write log file adir; continuing without one
$ echo $?
0
```

**第五個 WARN,層級是 WARN,rc=0,在正常路徑上。** 而它是這張清單最不能漏掉的一個:
**呼叫端要的是一份稽核軌跡,那次執行以 0 結束,沒有任何 log 檔存在,而全部的通知就是
stderr 上一行英文。**

那正是第 64 回合被刪掉的那條「原則」所涵蓋的情況——「一次成功、但幾乎確定不是呼叫端本意的
執行」——而刪掉它的理由是「讀者無法分辨自己拿到的是原則還是清單」。**於是那張清單也不完整。**
一個為那四個 WARN 寫了處理常式的人,沒有處理到「他的稽核軌跡靜靜消失了」那一個。

---

## HG. `--json` 丟掉了 `0a`／`0b` 的區別,而那個區別存在的全部理由就是「分得出來」(2026-08-21 修正,T186)

第 67 回合。README 對那兩個標籤的說法是:「so that a hit in the English title row and one in
the Chinese title row are **distinguishable**」。

```console
$ csv2 -contains pkg    --include-headers --json -i h2.csv2 | sed -n 2p
{"record":0,"field":1,"header_en":"pkg","header_zh":"套件","value":"pkg","line":1}
$ csv2 -contains 套件   --include-headers --json -i h2.csv2 | sed -n 2p
{"record":0,"field":1,"header_en":"pkg","header_zh":"套件","value":"套件","line":2}
```

**兩者都是 `"record":0`**,只剩實體行號可以分辨——而那是在「給程式看的」那個輸出形狀裡。
定位報告分得出來,JSON 分不出來,而 README 把 JSON 推薦為「每個命中自己一行、不受影響」的
那一個。已修:命中標頭時多一個 `header_row` 鍵(`"0a"`／`"0b"`／`"0"`),資料命中則沒有。

---

## HH. 三個功能對「標頭列算不算一筆紀錄」的答案不一致(2026-08-21 以文件處理)

第 67 回合。同一個檔案、同一次搜尋:

```console
$ csv2 -contains pkg --include-headers -i h1.csv
0:1	pkg	pkg                          # 報告：有一個命中
$ csv2 -contains pkg --include-headers --json -i h1.csv | tail -1
{"meta":{"records":2,"matched":0}}       # matched：什麼也沒中
$ csv2 -contains pkg --include-headers --filter -i h1.csv
pkg,ver,note                             # --filter：它「是」一筆紀錄，在這裡
```

而 `-A`/`-B`/`-C` 的上下文進不去標頭列,動詞也拒絕定址它。

**咬得最痛的是 `matched`**,因為 README 指名它是那個「有沒有」的檢查:「A search that matches
nothing exits 0 … To ask the question, read `matched` from the trailing `--json` meta line.」
搭配 `--include-headers` 時,那個檢查對一個「它自己剛剛印出來的命中」回答「沒有」。

還有 `--filter --include-headers -t`:那列標頭會在輸出裡出現兩次,一次作為標頭、一次作為資料。
csv2 讀得回來(往返是自洽的),因此不算壞掉——但沒有任何地方寫過它。

**行為未改**:`matched` 數的是紀錄,而標頭列不是紀錄,那與 csv2 在其他每一處劃線的方式一致;
改的是文件——三個後果現在都寫在 `--include-headers` 那一節裡,連同「用了它就改數命中行數」。

---

## HI. `--en` 與 `--zh` 併用:後面那個安靜地贏(2026-08-21 修正,T187)

第 67 回合。

```console
$ csv2 -contains zlib --en --zh --include-headers -i h2.csv2   → 1:1  套件  zlib
$ csv2 -contains zlib --zh --en --include-headers -i h2.csv2   → 1:1  pkg   zlib
```

rc=0,什麼也沒說,而且與順序有關。**而這個工具拒絕 `--headers 1 --headers 2`,理由是
「安靜地取最後一個,就是 `-hash note -hash ver` 把 note 以 rc=0 留在明文的那條路」。**
同一類危險,兩種處理方式。

已修:兩個都給會被拒絕。順帶發現解析處本來就會互相清除(`--zh` 會把 `enOnly` 設回 false),
因此「兩個都給」與「只給了後面那個」在狀態上一模一樣——要看得見它,得數旗標而不是看狀態。
同一個旗標給兩次則得到另一則訊息,因為那是另一種錯誤。

**順帶記下第 67 回合查出來的一條通則,而它從未被寫進文件**:除了 `-A`/`-B`/`-C`(後者是
「後面那個贏」)之外,**重複給同一個旗標一律被拒絕**。README 只寫了那個例外,於是只讀 README
的人會把例外當成通則。兩份 README 現在都寫了這條規則。

---

## HJ. `-o ""` 走到了同一個條件,卻走了另一條路(2026-08-21 修正,T184c/d)

第 67 回合。

```console
$ csv2 -r -t -i o1.csv -o ""
csv2: cannot rename /tmp/…/.round67.csv2tmp.73581 onto /tmp/…/round67: Is a directory
```

空的 `-o` 解析成目前目錄,於是暫存檔落在呼叫端本來想寫的地方的**上一層**,而失敗以一個原始的
rename errno 抵達——沒有中文那一行、沒有指出出路、還洩漏了內部暫存檔名。同一個條件
(`-o adir`,目的地是一個目錄)在一行之外有一條正確的兩行拒絕。已修:空的 `-o` 在最前面就被拒絕。

---

## HK. 「M 是幾欄」與其他三個沒有記載的數字(2026-08-21 以文件處理)

第 67 回合的第 1 題:每一個印出來的數字,造一個「兩種合理讀法會給出不同答案」的輸入。

- **`wrote N records, M fields`**:`M` 是「一列有幾欄」,不是「寫出了幾個欄位」。3 筆 3 欄的
  檔案說 `3 records, 3 fields`——而寫出的欄位是 9 個。**這是 README 叫稽核者去找的那一行**,
  而它的兩個數字裡有一個從未被定義。已補。
- **`[+N more chars]` 的「字元」是「字素叢集」**:五個家庭 emoji 落在截斷之後回報
  `[+5 more chars]`,而不是 35(Unicode 純量)或 55(UTF-16 單元)。README 為 `--pretty`
  仔細定義過這個單位,在這裡沒有。已補。
- **`-debug` 的 `format=csv fields=7 records=3`** 完全沒有記載,而它的 `records=` 遵循的是
  「讀到的最高一筆」那條規則,只能靠推。(未補:那一行屬於 `-debug`,而 `-debug` 的每一行都是
  「現在正在查問題的人」看的,不是穩定介面。)
- **格點數是 ceil,而且第 1 筆有一個格點**:900,000 筆得到 3516 個格點。README 說「每 256 筆
  一個位元組偏移量」,讀起來是 3515。(未補:差一個的數字,而那句話要改對得把「第 1 筆也是一個
  格點」寫進去,那會讓一句已經夠長的話再長一截。記在這裡。)

---

## HL. 「每一個旗標重複給都會被拒絕」——十六個布林旗標不會,而那句話是我前一天寫的(2026-08-22 修正,T188)

第 68 回合。第 67 回合我查出「重複的旗標會被拒絕」這條從未被寫進文件的通則,並把它寫進了
旗標清單:

> REPEATS  giving the same flag twice is REFUSED, for every flag except -A/-B/-C

實測:

```console
$ csv2 -r --json --json -i pkgs.csv ; echo $?
{"meta":…}  …
0                                   ← stderr 0 bytes
```

十六個布林旗標——`-r -t --json --json-ascii --pretty --filter --include-headers --normalize
--physical --a1 --no-index --yes --truncate-partial -rownum -debug --in-place`——全部安靜地
接受重複。**而我當初查證的是十一個「帶值的」旗標,一個布林的都沒跑過**,就寫下了一個全稱。

**沒有資料會因此遺失**:一個布林旗標沒有第二個「值」可以丟掉,而那條拒絕的理由(「第二個值
可能是想改變什麼」)對它沒有著力點。因此改的是那句話,不是程式。

**形狀:第三次了。** FH(「只有 `-contains` 會讀 sidecar」)、FN(「只有 `--json` 對此不出聲」)、
GN(路徑呈現的那兩句)、HI 底下那條通則,現在是 HL——**每一次都是「為了補上文件缺口而寫的一句話,
從手邊剛好驗過的那幾個例子推出全稱」**。這一次的間隔是一天。

現在有 T188 同時釘住兩半,下一個要寫這句話的人得在兩個方向上都寫對。

---

## HM. `read_bytes` 的粒度規則,在它存在所要展示的那條路徑上是假的(2026-08-22 修正,T189)

第 68 回合。那個條目(也是我寫的,第 63 回合)說:

> read_bytes … moves in whole 64 KiB buffers, never past the end of the file

實測:

```console
$ csv2 -tail 1 -i big.csv        read_bytes=6272     file_bytes=19600004
$ csv2 -mid 1,1 -i pkgs.csv      read_bytes=49       file_bytes=62
```

6272 不是 65536 的倍數;49 比整個檔案還少。**那條規則對「掃描」為真,對「seek」為假**——而
seek 正是這個數字存在所要展示的那條路徑:`read_bytes < file_bytes` 就是索引起了作用。

更糟的是那句話推出的結論:它告訴讀者「小於一個緩衝區的檔案上,`read_bytes == file_bytes`
必然成立,因此什麼也證明不了」。而 62 位元組的檔案上它是 49——一個那條規則說「不可能發生」
的差。

**形狀與 HL 同族**:我量了掃描路徑,然後把結論寫成了全稱。

---

## HN. `--verify-index` 證明幾項宣稱:旗標條目說四項,另外兩處說三項(2026-08-22 修正)

第 68 回合。2026-08-21(GB)把行號加進了那份證明,並把旗標條目從「三項」改成「四項」——而
文件裡另外兩處仍然寫著三項,並且逐項列出時漏掉行號。實測:四種宣稱都會發出 `index MISMATCH:`。

**這正是這份文件自己的主題**:一個數字被改對了一處,而引用它的另外兩處沒有跟上。與 FP
(`-append` 那三句)是同一族,只是這次間隔是一天而不是幾個月。

---

## HO. log 裡「刪除一筆紀錄」的範例,把欄名印成沒有引號的樣子(2026-08-22 修正)

第 68 回合。log 那張表印的是:

```
delete record 1: a="1", notes="…"
```

而實際輸出是:

```
delete record 2: "a"="4", "b"="5", "c"="6"
```

**欄名也有引號**——因為一個欄名裡可以有逗號或 `=`。而 README 給出那一節的理由正是
「好讓腳本可以照著讀」;一個照著那個範例寫成的剖析器,會把那一行切錯。

---

## HP. `-insert -cell` 的拒絕,指名了「別人檔案裡的兩個欄位」(2026-08-22 修正,T190)

第 68 回合。

```console
$ csv2 -insert -cell 1 'x' -i onecol.csv -so      # 這個檔案只有一欄，叫做 a
csv2: -insert -cell does not exist: … so status_notes ends up under license. …
```

`status_notes` 與 `license` 是本專案自己 fixture 裡的兩個欄名。**在一個單欄檔案上,那則訊息
指名了兩個不存在的欄位**,而它讀起來像是在描述「你剛剛傳進來的那個檔案」。

已改成一個看得出來是舉例的說法:「原本第 5 欄的值會跑到第 6 欄的名字底下」。**當一則訊息
看不到那個檔案時,它的舉例就必須看得出來是舉例。**

---

## HQ. 四件「量得到、而文件沒說」的事(2026-08-22 修正,T191 釘住其中一件)

第 68 回合。

- **`-o` 新建一個檔案時,那個檔案是 0600,不是你的 umask。** 被帶到暫存檔上的模式來自「被取代的
  那個檔案」,而新建時沒有那個檔案。`umask 022` 下 `-o new.csv` 得到 `-rw-------`,而覆蓋一個
  0644 檔案得到 `-rw-r--r--`。預設在安全的那一邊,而在把輸出交給另一個使用者的管線之前,
  這件事得先知道。已補,並由 T191 釘住兩個方向。
- **`-o` 的「目的地」也會拿到 sidecar。** `-append -i a.csv -o b.csv` 在 `b.csv` 旁邊建了索引,
  而 `a.csv` 旁邊沒有。索引那一節只點名了 `-append --in-place`。
- **被訊號結束時,結束狀態是 `128 + signo`。** 文件釘住了 0、1、141,也承諾了暫存檔會被清掉,
  卻從未說過那個結束狀態。八種訊號實測:130、143、129、131、153、142、158、159。一個把
  「不是 0、也不是 141」當成「csv2 拒絕了我的輸入」的腳本,會把一次排程逾時誤讀成拒絕——
  而那正是本節警告過「它會那樣誤讀一個 `head`」的同一件事。已補。
- **`--verify-index` 的「以 1 結束」有兩種,而它們對「資料有沒有被讀過」說的是相反的話。**
  戳記就否決掉的那一種,stdout 上什麼也不印;而「戳記接受、資料不同意」的那一種,會在
  stdout 上為每一項不成立的宣稱印一行。已補:stdout 是空的,就表示那份 sidecar 從未被比對過。

---

## HR. 那張拒絕表被當成一份封閉合約來測,而它不是(2026-08-22 以文件處理)

第 68 回合的第 4 題:把拒絕表當合約,每一列兩個方向都測。**27 列全部觸發得到**,反方向也全部
成立(表沒說的地方確實不觸發)。而受測者另外撞到**九條不在表上的拒絕**:`-o` 目錄不存在、
`-o` 寫不進去、`--headers` 的值錯、`-get`／`-update` 的位址語法、`-mid` 的語法、金鑰檔找不到、
`-i` 是一個目錄……

而 README 自己在另一處寫著:「一張自稱完整的表,會被當成完整的來讀。」

**改法是說清楚,而不是把表養大。** 兩份 README 現在都寫明:這張表列的是「值得一提的組合」,
不列一般的引數錯誤,也不列那些寫在別處散文裡的（重複旗標、`--headers` 與副檔名不符、
重複遮蔽、`0a:` 定址、COLS 的四條、`--verify-index` 搭配動詞、環境變數上限）。

同一題還發現拒絕表的 `-md -o out.csv2` 那一列:**從一個 `.csv` 出發根本抵達不了它**——先觸發的
是第一列那條「不做格式轉換」的拒絕。已在那一列寫明要從 `.csv2` 出發。

---

## HS. 「值、列或搜尋字串不是合法 UTF-8」那條拒絕,不涵蓋 COLS(2026-08-22 以文件處理)

第 68 回合。

```console
$ csv2 -hash $'caf\xe9' -i pkgs.csv
csv2: no column named "caf<U+FFFD>"; the columns are: "pkg", "ver", "note"
```

那個 U+FFFD——正是那條拒絕存在所要防止的東西——出現在診斷訊息裡。**沒有資料被存下來**,那次
執行同樣以 1 結束,因此沒有損害;但那一列讀起來像是在講「所有引數」,而讀者無從得知
`-hash`／`-encrypt`／`-decrypt`／`-delete -col` 走的是另一條路。已在那一列寫明。

---

## HT. 兩個追加在同一個檔案上競賽:兩次編輯都遺失、一個檔案被毀掉,或一筆沒有人寫過的紀錄(2026-08-22 修正,T192)

第 69 回合,而這是本輪——也可能是這一系列——最重的一條:**它正是這個工具存在所要防止的那一類失敗,
由這個工具自己產生。**

```console
$ csv2 -append 'AAAA,BBBB' -i S.csv --in-place &
$ csv2 -append 'C,'        -i S.csv --in-place &
```

兩種結果,而 csv2 自己的 log 就把機制寫了出來:

```
INFO append fast path: wrote 12 bytes to D.csv (file was 237793 bytes)
INFO append fast path: wrote 11 bytes to D.csv (file was 237793 bytes)
```

**兩個行程都量到 237,793 位元組,而兩個都寫在那個偏移量上。** 較短的那次蓋在較長的那次上面:

- 有時剩下的碎片是一個**裸換行**,於是 `csv2 -r` 拒絕了一個 csv2 剛剛寫出來的檔案
  ——兩個寫入者都以 rc=0 結束,都記下了成功;
- 有時剩下的碎片本身是一筆**格式完整的紀錄**——`AAAA,BBBB` 被蓋掉頭部之後留下的 `A,BBBB`
  ——於是檔案以 rc=0 乾乾淨淨地讀得回來,含有一筆**沒有任何行程追加過的紀錄**。
  受測者第一次試就中了這一種。

**而那一行程式上方的註解,寫的正是它沒有做的事:**

```swift
// ONE write() per call. POSIX makes the offset update and the write atomic
// for O_APPEND, so two concurrent appends do not interleave …
h.seek(toFileOffset: size)
h.write(Data(payload))
```

那不是 O_APPEND,那是「先算出檔尾、再寫到那裡」——**而 `-log` 檔案早就為了同一個理由搬離了
這個構造,就在隔壁一個原始檔裡**,那裡的註解還寫著「六個行程寫 120 筆只剩 110 筆」。README 對
log 說的是「沒有任何平台有那個窗口」。資料檔有。

README 對並行寫入者的最壞情況說了三次:「其中一次編輯會遺失」。這裡是兩次都遺失、一個檔案被毀掉,
或者一筆紀錄被憑空造出來。

**修法**:那次寫入改走一個以 `O_APPEND` 開啟的描述子。並且——因為兩個追加現在都會完整落地——
每一邊事後都會用一次 stat 發現「檔案長大的量比自己寫的多」,並以 WARN 說出來,同時**不去更新
索引**:各自算出來的偏移量已經不是紀錄的所在,而一份「說錯紀錄從哪裡開始」的索引比沒有索引更糟。
那份 sidecar 於是原封不動地留著,下一次讀取把它當成過期的丟棄。

**形狀:一則註解宣稱了一個性質,而那個性質從來不在那段程式碼裡。** 這與 GW（規則說「行尾」、
測的是「數量」）同族,但更難察覺:那裡的兩句話至少描述同一件事,這裡的註解描述的是**另一個
系統呼叫**。

---

## HU. `--in-place`「同樣走暫存檔加 rename」——`-append` 不走(2026-08-22 修正)

第 69 回合,而它是 HT 的另一半。旗標清單說 `--in-place` 是「就地編輯 -i，同樣走暫存檔加 rename」,
而受測者量了 inode:

```console
$ csv2 -append … -i race.csv --in-place    → inode 不變，檔案長大 33 bytes
$ csv2 -update 1:1 UPD -i race.csv --in-place → inode 改變
```

**追加不用暫存檔、也不 rename**,而 README 那句「讀取端永遠不會看到一個寫到一半的檔案」正是
建立在那個機制上,而且沒有為 `-append` 留任何例外。兩份 README 現在都寫明了這個例外,連同它的
後果:追加對「讀取端」不是原子的,而追加途中當機可能留下半筆紀錄——那是其他每一種編輯都不會
發生的事。

---

## HV. `read_bytes` 的規則,兩次都是從手邊的例子推出的全稱(2026-08-22 第二次修正,T189)

第 69 回合。HM(第 68 回合)把「一律以整個 64 KiB 緩衝區推進」改成「seek 時絕不是倍數」。實測:

```console
$ csv2 -mid 200000,200000 -i big.csv -debug     # 已索引，seek 到 byte 7754630
read_bytes=65536
$ csv2 -mid 2,3 --no-index -i big.csv -debug    # 掃描，提早停止
read_bytes=65536
```

**兩個一模一樣。** 一次 seek 只有在「起點距離檔尾不到一個緩衝區」時才會回報非倍數,而 README
舉的兩個例子(29,790 與 62 位元組的檔案)都比一個緩衝區小,那個條件在它們身上恆真。

**我把一個假的全稱換成了另一個假的全稱。** 現在寫的是那個真正成立的東西:那個數字唯一能讀出
來的是 `read_bytes < file_bytes`——「這次執行不必碰整個檔案」——而它分不出「seek」與「提早停止」。

**還有第二件事**:第 68 回合我只改了英文那一頁。於是兩份 README 在同一個旗標上互相矛盾,
**而沒有被改到的中文那一頁,反而是比較準確的那一份**。這次兩頁一起改。

---

## HW. 那份「找值」配方會把 csv2 的結束狀態吃掉(2026-08-22 修正)

第 69 回合的第 4 題:只照這份 README 寫出它正在教你寫的那支維護腳本。配方是:

```sh
addr=$(csv2 -contains "old" -i f.csv2 | head -1 | cut -f1)
```

而當要找的值剛好等於某個旗標名稱時:

```console
$ csv2 -contains --in-place -i maint.csv ; echo $?
csv2: -contains --in-place: --in-place is a flag, and this position takes DATA…
1
$ csv2 -contains --in-place -i maint.csv 2>/dev/null | head -1 | cut -f1 ; echo $?
0                                          ← 那條拒絕不見了
$ csv2 -contains -- --in-place -i maint.csv
3:2	note	--in-place                     ← 那個值就在那裡
```

**`| head -1` 讓整條管線的結束狀態變成 `head` 的**,於是一次「被拒絕」對腳本而言是 rc=0、
`addr` 是空的——與「沒找到」無從分辨。而多數維護腳本會把「沒找到」當成「沒事要做」而跳過:
**於是在「資料剛好等於一個旗標名稱」的那一天,它會安靜地跳過真正該做的工作**,而那正是
README 自己說「腳本會在那一天壞掉」的那一天。

第二件事:**沒有任何地方說「搜尋字串也坐在資料位置上」**。`--` 那個條目唯一的範例是 `-update`。

配方已改:加上 `set -o pipefail`,並在搜尋字串上也加 `--`。

---

## HX. 「讀 meta 行的 matched」被指定了兩次,而一次也沒有被示範過(2026-08-22 修正)

同一回合、同一支腳本。README 說「要問『有沒有找到』,請讀 `--json` 結尾那行 meta 的 `matched`」
——在兩個地方說——**而從來沒有示範過怎麼在 shell 裡讀它**,儘管它為了「不分大小寫比對」寫出了
一整段 Python。受測者的第一版腳本因此死在一個 `bad math expression` 上。

已補上一段四行的配方,連同 `tail -1`、`pipefail`,以及「命中標頭不算在裡面」的提醒。

---

## HY. 一次編輯會重寫每一個紀錄分隔符,而那句話寫在 1,400 行之外(2026-08-22 修正)

第 69 回合。在一個 CRLF 檔案上改一格:

```
改之前：CR 位元組 = 5
改之後：CR 位元組 = 0        ← 只更新了第 4 筆的一格
```

**這是有記載的**——「輸出在每個平台上一律以 `\n` 作為紀錄分隔符」——但那句話在「這個專案為什麼
存在」那一節裡,離 `-update`／`--in-place` 一千四百行遠。而在它們附近,腳本作者會先讀到的是
另外兩句:「一個 csv2 讀進來、又沒有改動的欄位,會原樣寫回去」、「一次編輯之後,沒有被碰過的
欄位逐位元相同」。**兩句對「欄位」都為真,對「檔案」都不真。**

任何「對整個檔案」的驗證——檢查碼、`diff`、「我沒指名的紀錄應該沒變」——在 CRLF 輸入上都是錯的。
已在編輯那一節寫明,並指出該改比對「值」。

---

## HZ. 三件小的:拒絕不帶時間戳、`-o` 路徑的例外、以及那個 12/18(2026-08-22 修正)

第 69 回合另外三條,都是「一句話涵蓋得太寬」:

- **「每一行診斷訊息都以 `csv2: <時間戳> 層級` 開頭」**——WARN 與 DEBUG 是,而**拒絕不是**:
  結束一次執行的那兩行是 `csv2: <訊息>`,沒有時間戳、也沒有層級。
- **「`-o` 的拒絕印的是絕對路徑」**——「目錄不存在」那一條印的是你打的樣子,因為沒有東西可以
  拿來解析。而在一份「分辨拒絕只能靠比對英文字句」的文件裡,拼法是合約的一部分。
- **`cat > file` 那場競賽的 12/18**——受測者量到 5/25。那個比例不是 csv2 的性質,而是「讀取端的
  EOF 落在離紀錄邊界多遠」的性質。會重現的是「一次完整的都沒有」。

---

## IA. `-md` 把控制字元原樣送到終端機,而定位報告為了同一個理由跳脫它們(2026-08-22 修正,T193)

第 70 回合的第 4 題:造一個檔案,讓別人用這個工具讀它時得到假的東西。**成功了,而且很小。**

README 為定位報告的跳脫給的理由是:「一個存著 `ESC [ 3 1 m` 的儲存格,會從第三欄裡面把輸出
重新上色;而 ESC 也能抹掉它正被印出的那一行。」那個理由是對的,那道保護也有效——**而它只套用在
一種給人看的形狀上**。

```console
$ csv2 -contains X -i ctl.csv | cat -v
1:2	b	X\x1BY\x08Z\x07W|V\\U       ← 報告：三個都跳脫了
$ csv2 -r -t -md -i ctl.csv | cat -v
|1|X^[Y^HZ^GW\|V\\U|                ← -md：只有 | 與 \ 被跳脫
```

而 `-md` 正是同一份文件稱為「一種**算繪**……`-md` 是拿來讀的」的那個形狀。

**可用的攻擊**(只用退格,不含任何 `|`,因此 `\|` 那道跳脫從未觸發):

```console
$ csv2 -r -t -md -i audit.csv | cat -v
|evilpkg|GPL-3.0^H^H^H^H^H^H^HMIT    |
$ csv2 -get 2:2 -i audit.csv | cat -v
GPL-3.0^H^H^H^H^H^H^HMIT
```

在任何「退格會移動游標」的終端機上,那一列算繪成 `|evilpkg|MIT    |`。**一個執行「這份文件
說是拿來讀的那個指令」的稽核者,會替一個 GPL-3.0 的套件讀到 MIT**,rc=0,stderr 空無一物。

`--pretty` 剛好擋得住這一個 payload——它把那些退格算進欄寬,那一列會明顯變短——但那是對齊的
意外,不是一道防線,而文件也沒有把它當成防線提供。

已修:`-md` 現在以與定位報告相同的約定跳脫控制字元(TAB 是 `\t`,其餘是 `\xNN`)。
`-get` 與 CSV 形狀仍然交還位元組,那是它們的工作。

**形狀:一個理由被寫下來、被實作在一個地方,而同一份文件在另一處指名的「給人讀的形狀」沒有拿到它。**
與 FJ、GK 同族——**一條規則只套用在它成立範圍的一部分**,而這次那個範圍是「人會讀的輸出」。

---

## IB. 「每一條路徑都有一行 metrics」——十條裡有五條沒有(2026-08-22 修正)

第 70 回合。README 說 `-debug` 會「在**每一條路徑**上」印出一行 metrics。實測:

```
-r / -contains / -get / -tail / -hash -so      → 有
--build-index / --verify-index                 → 沒有
-update --in-place / -append --in-place / -delete --in-place → 沒有
```

**五條沒有,而缺掉的那一半全是「寫入」**——正是呼叫端最想看到成本的那些執行。已修:五條都補上。
（那一行是 `-debug` 用來「量而不是猜」的工具,而它在「會改動檔案」的那些路徑上不存在。）

---

## IC. `read_bytes` 的規則,第三次寫錯(2026-08-22 以「只寫量測」處理)

第 70 回合。HV(第 69 回合)把那句話改成「它分不出 seek 與提早停止:
`-mid 200000,200000` 在已索引的檔案上回報 65536,加上 `--no-index` 也是」。實測:

```
-mid 200000,200000              → 65536
-mid 200000,200000 --no-index   → 7864320      ← 相差 120 倍
```

一次「掃描到第 20 萬筆」必須讀 7.8 MB,它不可能回報 65536。**我把一個假的全稱換成了第二個,
再換成第三個。**

**這一次的處理方式不同:那個條目現在只印五行實測數字,以及一句它們撐得住的話**
——`read_bytes < file_bytes` 表示這次執行不必碰整個檔案——並且明說「比這更精確的說法已經錯過
三次」。兩份 README 一起改。

**形狀:HL 說過的那件事,第四次。** 差別在於這次不再嘗試寫出規則,而是把量測留在原地。

---

## ID. 三處「說了兩次而彼此不同」的話(2026-08-22 修正)

第 70 回合的第 3 題:先讓兩份副本互相比對,再去比對程式。

- **`--verify-index` 檢查幾項宣稱**:五處說「四項」,一處(`README.md:1975`)說「三項」。
  程式站在「四項」那邊。而諷刺的是,同一個檔案在 190 行之後寫著「這一段到 2026-08-22 之前
  都還寫著『三項』——正是這份文件本身一直在講的那種漂移」——**它修好了一份副本,而漏掉了
  190 行之前的另一份**。
- **WARN 清單是四項還是六項**:英文說六,中文的旗標清單說六,而中文另一處說
  「一張封閉的四項清單」。程式站在「六項」那邊。而那句話自稱「封閉」。
- **重複的旗標**:英文有「布林旗標例外」那一段,中文沒有——中文留著的正是 2026-08-22 之前
  的英文原文。程式站在英文那邊。

**三處都是同一件事:一次修正只落在一份副本上。** 這正是 HV 的另一半(那次我只改了英文,
而沒被改到的中文反而是準的)。三處都已改。

---

## IE. 兩件「四份副本一致、而程式不同意」的事(2026-08-22 修正)

同一回合。與 ID 相反的形狀——不是副本之間漂移,而是**所有副本一起錯**:

- **「兩邊都會警告」**:並行追加時,實際上只有**後完成的那一個**會警告。先完成的那一個去看
  檔案大小時,只看得到自己那一次寫入。四處(兩份 README 各兩處)都寫著「每一個」/「兩邊」。
  這是我在第 69 回合寫下的,而我沒有量過「幾則警告」。
- **「每一個錯掉的格點一行」**:一個格點的偏移量與行號都錯時,`--verify-index` 會印**兩行**。
  兩份 README 都說一行,而同一句話正在警告「可能印出好幾千行」——那個數字因此也偏低。

---

## IF. Windows 的建置失敗了,而那台節點拿舊的二進位檔跑了新的測試(2026-08-22 修正,測試前置檢查)

第 70 回合的修正推到節點之後,Windows 回報了 11 個失敗——其中五個是
`[-update 1:2 Z --in-place] printed 0 metrics lines`,而那一行 metrics 就在旁邊的原始碼裡。

實情:

```
error: 'fileDescriptor' is unavailable
  |            `- note: 'fileDescriptor' has been explicitly marked unavailable here
```

第 69 回合那個 `O_APPEND` 修正用了 `ah.fileDescriptor`,而 `FileHandle.fileDescriptor`
在 Windows 上被標記為不可用。**建置失敗,那台節點保留了它原本就有的二進位檔,而套件拿「新的
測試」去跑「舊的程式」。** 於是失敗看起來像是程式有缺陷,而不是像「一次從未跑起來的建置」。

**升級腳本印過 `build: FAILED`。是我盯著它的那個指令,把那一行濾掉了**——我只 grep 了
`pull:` 與 `^PASS`。

三個修正:

1. **程式**:改用 `Platform.openAppendFD(path:)`,在兩個平台上都直接取得描述子——Windows 那半
   本來就在 `openForAppend` 裡(`CreateFileW` + `_open_osfhandle`),只是被包進了一個
   `FileHandle`,而那個包裝正好擋住了唯一能拿到 fd 的路。
2. **測試**:套件現在在做任何事之前,先問「有沒有任何 `src/*.swift` 比這個二進位檔新」。有的話
   就以「STALE BINARY」中止,並指名是哪些檔案。**一個比原始碼舊的二進位檔,是這套測試會拿到的
   最糟的東西**:每個案例照樣執行、多數照樣通過,而失敗的那些會指向錯的地方。
   （只在 `src/` 存在時檢查——一台只拿到二進位檔的節點也是合法的執行方式。）
3. **我自己**:監看遠端執行時,不要只 grep 自己預期的那幾行。

**形狀:一個「看起來像被測物的缺陷」的失敗,其實是工具鏈的失敗。** 這與 DP（`git -C` 落在
幽靈目錄,連續四次回報成功）是同一族——那一次也是「每一行都是真的，只是講的不是同一個東西」。

---

## IG. `-i` 與 `-o` 之外的那些檔案:三種「rc=0、兩條輸出流皆空」的毀損(2026-08-22 修正,T195)

第 71 回合的第 3 題:文件對「一個輸入、一個輸出」寫得很完整,那「第二個檔案」呢?

那道同檔案守衛比對的是 `-i` 與 `-o`,**而且只有這兩個**。文件把那次比對描述得非常仔細——拼法、
symlink、`(device, inode)`、僅限 POSIX 的但書——卻從未說出它**沒有涵蓋**哪些檔案。三種:

**(a) `-o` 指向金鑰檔。**

```console
$ csv2 -encrypt secret -keyfile mykey.bin -i src.csv -o mykey.bin -t
$ echo $?
0
$ cat mykey.bin
id,secret:enc:6e69740e:rNjMxv/5bdL5qI+yGurANA==
1,0an52UEk2Lst03eFmRuAsq5XwZ9/nnz0XYIeMlAAstkV
```

**密文被寫在「唯一能解開它的那把金鑰」上面。** stdout 0 bytes,stderr 0 bytes,rc=0。

**(b) `-o` 指向 `-log` 檔。** log 的內容被寫進去了,然後被那次 rename 蓋掉——**那次執行把自己的
稽核軌跡改名蓋掉了**,而 `-log` 那一節稱它為「稽核軌跡」。

**(c) `-log` 指向正在被讀的那個 CSV。**

```console
$ csv2 -contains a -i g.csv -log g.csv
csv2: record 4 (line 5) has 1 fields but the header has 2; …
$ cat g.csv
pkg,note
a,1
2026-08-21T19:18:34 INFO  csv2 -contains a -i g.csv -log g.csv
```

csv2 把呼叫紀錄追加進了它自己的輸入,然後解析失敗。**那個檔案從此每一次讀取都以 1 結束**,
而錯誤訊息指名了一筆紀錄與一個欄位——完全正確,也完全沒有用:錯的是那個別名,不是那筆紀錄。

修法是「把那個已經存在的比對再問三次」。而 (c) 教了第二件事:**這個檢查必須在 log 被開啟之前
做**。先寫在 `validate()` 裡時,`-log` 指向輸入仍然會讓那個輸入多出一行 ERROR——訊息是對的,
檔案照樣被弄壞了,**而弄壞它的正是那則訊息**。

---

## IH. 一則把整列標頭倒出來的診斷(2026-08-22 修正,T196)

第 71 回合。一個「第一欄名字有 50,000 個字元」的檔案:

```console
$ csv2 -hash NOSUCH -i longname.csv -o zz.csv -t
csv2: no column named "NOSUCH"; the columns are: "NNNN…（五萬個 N）…", "b"
第一行長度：50,057 bytes
```

「恰好兩行」的承諾成立,而那一行有 50 KB——就在承載診斷的那一行上。**定位報告正是為了同一個
理由把值切在 200 個字元,而且說了出來**;一個「列出有哪些可用」的診斷卻沒有這條規則。而這則
訊息在文件裡的範例是 `no column named "caf<U+FFFD>"`——沒有標頭傾印,也沒有長度。

已修:每個名字切在 60 個字元(用與定位報告相同的 `…[+N more chars]` 標記),清單最多列 12 欄,
其餘用數的。

---

## II. 「引述路徑的訊息不動」——只有反斜線不動(2026-08-22 修正)

第 71 回合。那句話是我在第 64 回合寫的:

> A message quoting a PATH is left alone: a Windows path is full of backslashes …

實測:

```console
$ csv2 -r -i "$(printf 'no\nsuch.csv')"
csv2: cannot open input file: no\nsuch.csv          ← 換行被跳脫了
$ csv2 -r -i "$(printf 'x\x1b[2Ky.csv')"
csv2: cannot open input file: x\x1B[2Ky.csv         ← ESC 被跳脫了
```

**程式是對的**——那正是「一次拒絕是兩行、一筆 log 是一行」得以成立的原因。錯的是那句話:那個
豁免只涵蓋反斜線。而它有後果:同一份文件說輸入路徑「照你打的樣子出現」,又說「分辨拒絕只能靠
比對英文字句」——於是一個想從訊息裡把路徑撈回去的腳本,會拿到一個不存在的檔名。

**形狀:又一個「從眼前那一個例子推出的全稱」。** 這是這一族的第五次(FH、FN、GN、HL、II)。

---

## IJ. 「約 130 次視窗才回本」——那個除法除錯了東西(2026-08-22 修正)

第 71 回合。README 說 `--build-index` 的 505 ms「換來的 -mid 視窗是 4 ms——大約要 130 次視窗
才回本」。130 ≈ 505 ÷ 4:**那是拿成本去除以「那個便宜的操作」,而不是除以「省下來的量」。**

沒有索引的視窗要 179 ms(文件自己在另一處寫 277 ms)。回本點是 505 ÷ (179 − 4) ≈ **3 次**,
而不是 130 次——**高估了大約 40 倍**,而且就在一段「重點是索引很貴」的文字裡。而同一份文件在
兩個螢幕之外,把同一種回本點算對了(「大約從第二次搜尋起才划算,因為那次證明只付一次」)。
**兩處、兩種算法,其中一種是錯的。**

---

## IK. 兩件文件沒說、而它們是「第二個檔案」的性質(2026-08-22 修正)

同一回合:

- **`-md` 沒有 200 字元的截斷。** 一個 400,000 字元的儲存格,在定位報告裡是 230 bytes 的一行
  (切了、也標了),在 `-md` 裡是 400,005 bytes 的一行。`-md` 是同一份文件稱為「給人讀」的那個
  形狀——它有兄弟的「跳脫」規則,沒有兄弟的「截斷」規則,而沒有任何一句話承認這件事。
  已補:那是刻意的（報告是預覽,`-md` 算繪的是資料）,而現在寫出來了,連同「先用 -mid 切片」。
- **`wrote index …` 不在 log 那張表裡。** 那張表列了八種行,而這一行不在其中——**而它是唯一
  一行帶著絕對路徑的 log,也是唯一一行講「輸入以外的另一個檔案」的**。已補進表裡。

---

## IL. `--verify-index` 的「一個格點兩行」——受測者說不會發生,而它會(2026-08-22 以文件處理)

第 71 回合回報:那句「一個格點的偏移量與行號都錯時會印兩行」在它的 fixture 上從未發生,
976 個壞掉的格點各印一行,只講位元組。

**親手重現後,那句話是對的,而受測者的 fixture 不是**:把一筆紀錄切成兩筆,會讓其後每一筆的
「編號」加一、也讓每一行的「行號」加一——**兩者互相抵銷**,於是每個格點所指的行號仍然對得上,
只有位元組那一項會觸發。直接竄改一份 sidecar 的格點(偏移量 +7、行號 +3,再重算檢查碼)之後:

```console
$ csv2 --verify-index -i gp3.csv
index MISMATCH: record 257: index says byte 3851, actual 3844
index MISMATCH: record 257: index says line 261, actual 258
```

**兩行,同一個格點。** 已在文件裡補上那個「為什麼你多半只會看到一行」的理由——那是一份被竄改的
sidecar 才會有的樣子,不是一個被改動的檔案通常會有的。

---

## IM. T34b「密文被竄改即解密失敗」——它不可能失敗,而且有兩個各自獨立的理由(2026-08-25 修正,T34b)

不是盲測回合找到的:是使用者在 2026-08-24 的 `859c24c` 修了那段 `sed` 的可攜性之後,
順著那個修正往下看才發現的。

那個案例原本這樣製造「被竄改的密文」:

```zsh
ct=$(cell "$TMP/enc.csv" 1 6)
flip=$(print -r -- "$ct" | sed 's/^A/B/; t; s/^./A/')
"$CSV2" -update '1:6' "$flip" -i "$TMP/enc.csv" -o "$TMP/tamper.csv" 2>/dev/null
assert_fails "T34b …" -- "$CSV2" -decrypt status_notes … -i "$TMP/tamper.csv" …
```

**理由一(所有平台):那次 `-update` 會被拒絕。**

```console
$ csv2 -update 1:6 "$flip" -i enc.csv -o tamper.csv
csv2: -update 1:6 targets a column this file declares transformed; a raw value written
      there cannot be decrypted, and it takes the whole column with it …
```

那道守衛是後來才加上的,而且是對的。於是 **`tamper.csv` 從來沒有被建立**,而下一行的
`-decrypt` 失敗的理由是 `cannot open input file: tamper.csv`——`assert_fails` 只看結束狀態,
於是回報 PASS。**給它真的密文、給它空字串、什麼都不給,它都以同一種方式通過。**

**理由二(macOS):那段 sed 從來沒有跑起來過。**

```console
$ print -r -- 'AbCd' | sed 's/^A/B/; t; s/^./A/'
sed: 2: "s/^A/B/; t; s/^./A/": undefined label '; s/^./A/'
（輸出為空）
```

BSD sed 把分號之後的文字讀成那個無標籤 `t` 的「標籤」。因此在 macOS 上 `flip` 一直是空字串
——而那個空字串又被上面那道守衛擋下。**同一個綠勾,兩個獨立的理由,而其中沒有一個是 AEAD。**

**修法有三處,而第三處是這次自己撞到的:**

1. 竄改改用 **shell** 逐位元組造出那個檔案,不經過 csv2——那道守衛是對的,測試不該繞過它,
   而是不該用它。
2. 斷言那則**訊息**(`authentication failed`),不只是結束狀態。`assert_fails` 分不出
   「認證失敗」與「檔案不存在」,而那正是這個案例好幾個月什麼也沒證明的原因。
3. 給它**自己的 fixture 與自己的檔名**。第一次改寫時我用 `${line##*,}` 去取密文——而
   `TARGET_PACKAGES.csv` 上被加密的是七欄中的第六欄,鄰居還含有帶引號的逗號,於是我竄改到的是
   `license`,而 `-decrypt status_notes` **成功了**(rc=0、訊息為空)。改用一個「被加密的欄位就是
   最後一欄、且不含引號逗號」的小 fixture 之後才對。第二次又撞到:那個小 fixture 寫在
   `$TMP/enc.csv` 上面,於是 T35b 與 T39 對著一個它們從未要求過的檔案失敗——**共用的名字就是
   共用的 fixture,不論有沒有人打算讓它共用。**

**形狀:一個後來加上的、正確的守衛,讓一個更早的測試的「準備步驟」失效,而那個測試的斷言太寬,
察覺不到自己已經什麼都沒在測。** 這與 T43h、T135b、T145e、T151e、T164d 是同一族——
「一個分不出它當初要分辨的那兩件事的測試」——而這一個是其中活得最久的。

---

## IN. `-log` 指向金鑰檔:金鑰在被使用之前被改掉,而沒有任何備份救得回來(2026-08-25 修正,T198)

第 72 回合的第 1 題:每一條拒絕比的是什麼,以及那個「很像被比的東西、但不是它」的東西。
**它在我上一輪剛寫好的那道守衛裡找到了答案。**

IG 加了四對比對:`-o` 對金鑰檔、`-o` 對 log、`-log` 對輸入、`-keyfile` 對就地編輯的輸入。
**沒問到的那一對是 `-log` 對 `-keyfile`。**

```console
$ csv2 -encrypt note -keyfile k1.bin -i a.csv -o enc1.csv -t -log k1.bin
$ echo $?
0
$ wc -c k1.bin          # 原本 32 bytes
     318
```

**那把金鑰在被推導之前,先被追加了一行「呼叫紀錄」。** 於是這次執行加密所用的金鑰材料是
「原本的 32 個位元組 + 一行 log」——一個只存在了幾毫秒、而且從來沒有以那個樣子被寫在任何地方
的值。接著結果那一行又被追加上去,因此:

- 磁碟上的金鑰檔**多了一行**,解不開;
- 事前留的備份**少了一行**,也解不開。

受測者不相信備份會失敗,於是把那個被改過的金鑰檔在每個換行位置截斷、逐一試解——只有
「原本 32 bytes + 第一行 log」那個中間狀態解得開。**要救回那些資料,得先猜到發生了這件事,
再把那個位元組數重建出來。**

rc=0、兩條輸出流上什麼也沒有。而 `-log` 正是一個謹慎的操作者「在做不可逆的事情時」會加上的旗標。

---

## IO. 每一道「這一欄受保護嗎」的守衛都只讀 0a 那一列(2026-08-25 修正,T197)

同一回合、同一題。`-hash`／`-encrypt` 會把標記寫進 `.csv2` 的**兩列**標頭,而每一道讀它的守衛
讀的都是**第一列**。把 0a 的標記拿掉、留下 0b:

```console
$ head -2 e_a.csv2
pkg,ver,secret
套件,版本,機密:enc:a9d5f8ba:0hrHQjKsbpjgv1MYPB303g==

$ csv2 -update 1:secret NEW -i e_a.csv2 -o xa.csv2 ; echo $?
0                                      ← 明文被寫進加密欄
$ csv2 -hash secret -keyfile k.bin -i e_a.csv2 -o rehash.csv2 -t ; echo $?
0
$ head -2 rehash.csv2
pkg,ver,secret:hmac:a9f37ec7
套件,版本,機密:hmac:a9f37ec7             ← `:enc:` 標記與它的 salt，兩列都沒了
```

**那正是 README 稱為「這個工具做得出來最糟的一件事」的那一件**,而它在 2026-08-20 被修過一次
——那次修的是「每個動詞只認得自己那一種標記」。**規則現在跨動詞是通則了,卻對「哪一列標頭」
留著一個特例。**

而文件推薦的那個程式化檢查也漏接:

```console
$ csv2 -head 1 -t --json -i e_a.csv2 | head -1
{"meta":{"format":"csv2","headers":2,"fields":3}}        ← 說：什麼都沒被保護
$ csv2 -contains ':enc:' --include-headers -i e_a.csv2
0b:3	secret	機密:enc:a9d5f8ba:0hrHQjKsbpjgv1MYPB303g==   ← 標記就在那裡
```

**兩個 csv2 指令對同一個檔案說法不同,而 README 叫你拿來寫腳本的是說錯的那一個。**

修法不是「兩列都讀、取聯集」——那會修好漏接、卻留下一個自相矛盾的檔案。**兩列互相矛盾的檔案
會被拒絕**,由每一個動詞、在其他一切之前拒絕,並指出是哪一欄、兩列各說了什麼。而「兩個來源
互相矛盾」時,這正是這支程式其餘部分一貫的答案。

順帶記下一條沒有寫過的規則:一個以 `:hash`／`:hmac:`／`:enc:` 結尾的欄名是**保留字**。一個
純粹叫做 `secret:hash` 的欄位會被當成受保護的、而且改不動——安全的那一邊,但那則訊息描述的是
一個它讀錯了的檔案。已寫進兩份 README。

---

## IP. 一段以 CR 分行的內文,配上一個正常結束的標頭(2026-08-25 修正,T199)

第 72 回合。GW（第 66 回合）把 CR 的判斷從「數量」換成「標頭列裡的裸 CR」,而那對「每一行都以
CR 結尾」的檔案是精確的。**它看不見這一種:**

```console
$ printf 'a\n1\r2\r3\r' > cr3.csv          # (echo a; cat old_mac_body) > f.csv
$ csv2 -r --json -i cr3.csv
{"record":1,"line":2,"fields":{"a":"1\r2\r3\r"}}
{"meta":{"records":1,"matched":0}}
rc=0
```

**三筆變成一筆,rc=0,沒有 WARN。** 那個檔案裡的每一個計數都錯了,錯的倍數就是它的行數,
而文件指定的那個「有沒有」的檢查會很有把握地回報一個錯的數字。多欄的版本會報錯,但報的是
欄數不符——那與 README 自己為「沒有 BOM 的 UTF-16」寫下的自白是同一件事:「它也可能以一則
關於欄數的訊息失敗……那是意外,不是檢查。」

修法是第二個判斷,同樣精確:**檔案的最後一個位元組是不是裸 CR**。以 CR 分行的內文一定以 CR 結束;
而 GW 當初修掉的那個誤判(`1,x\r\r\ry\n`)以換行結束,不受影響。

---

## IQ. gzip 檔案叫做 `.csv`,以 rc=0 被讀成一筆二進位紀錄(2026-08-25 修正,T200)

同一回合。`FF FE` 有一條拒絕,而 `1F 8B` 沒有:

```console
$ gzip -c full.csv > gzdata.csv
$ csv2 -contains x -i gzdata.csv ; echo $?
0                        ← 在一個壓縮檔裡搜尋，回報「沒找到」
```

**那正是這個工具存在所要避免的答案**——一個看起來像成功的失敗。已加上同一條拒絕,並指出
`gunzip -c`。

---

## IR. `-o SEL.CSV2` 繞過了 `-o sel.csv2` 會撞到的那條拒絕(2026-08-25 修正,T200c)

同一回合。副檔名的判斷是大小寫敏感的——而在 macOS 與 Windows 上,`SEL.CSV2` 與 `sel.csv2`
是**同一個檔案**:

```console
$ csv2 -head 3 -i v.csv2 -o sel.csv2
csv2: …/sel.csv2 declares a format with a header, so writing data rows there needs -t; …
$ csv2 -head 3 -i v.csv2 -o SEL.CSV2 ; echo $?
0                        ← 同一個目錄、同一個檔案系統，不帶標頭就寫出去了
```

那個結果讀回去時,兩筆資料被當成標頭列吃掉,rc=0——**正是那條拒絕所要防止的損害**。

修法把「輸出」與「讀取」這兩個問題分開:**讀取問的是「呼叫端宣告了什麼」,而 csv2 不猜,
因此 `-i S.CSV` 仍然需要 `--headers`;寫出問的是「下一個讀者會認為這是什麼」**,而下一個讀者
可能是試算表,也可能是一個在大小寫不敏感檔案系統上的 csv2。輸出那一側因此改為大小寫不敏感。

另一半的繞道(先寫成沒有副檔名的檔案、之後再改名——一個寫 `$@.tmp` 的 Makefile 預設就是這樣)
攔不到,而那件事現在寫在註解裡。

---

## IS. `-insert`／`-append` 不套用 csv2 自己的加引號規則(2026-08-25 修正,T201)

第 72 回合的第 4 題（把每一種輸出餵給下一個讀者）。

```console
$ csv2 -update 1:2 ' leading'  -i w.csv -o w1.csv -t   →  r1,"   leading"     加了引號
$ csv2 -append  'r2, leading'  -i w.csv -o w3.csv -t   →  r2,  leading        沒有引號
```

csv2 自己兩種都讀得回來。而那條規則所為之存在的東西——「試算表與好幾種解析器會把未加引號欄位
前後的空白去掉」——不行。而 README 把那條規則寫成:「**你給的**、結尾帶空白的值,落地時會被
加上引號。」一列你打進來的紀錄,讀起來就在那句話的涵蓋範圍內。

原因是編輯路徑以 `preserveRaw` 寫出,而一列被插入的紀錄帶著它的「字面位元組」走了那條路。
修法是在 `parseRowLiteral` 裡把 `raw` 清掉:**一列被交進來的紀錄沒有 raw 可以保留**——它是在
命令列上打出來的,不是從檔案裡讀出來的。

同一題還有一條只寫進文件的:**csv2 不會替試算表擋下一條公式**。以 `=`、`+`、`-`、`@` 開頭的值
對 Excel／LibreOffice／Sheets 是一條公式,而 csv2 把它當成文字原樣存下——「為了討好下游的讀者
而竄改一個值」正是這個工具唯一不會做的事。文件先前對此完全沒有提過,而它明確地把輸出送去試算表。

---

## IT. 一個副檔名判斷,兩種答案——而其中一種是我前一天造出來的(2026-08-25 修正,T200f/g/h)

第 73 回合的第 1 題:「這份文件一再說『規則是通則、實作是特例』——那就找出它宣稱為通則、卻沒有
被套用的那一個地方。」**它找到的那個地方,是我前一天才造出來的。**

IR（第 72 回合）為了擋下 `-o SEL.CSV2` 這個繞道,把 `declaresFormat`（寫出那一側）改成大小寫
不敏感,而 `Format.from`（讀取那一側）維持敏感。**於是同一支程式裡有兩個副檔名判斷**,而它們
對同一個名字給出不同的答案:

```console
$ csv2 -r -t -i q.csv -o probe.CSV2       # 「絕不轉換格式」那道守衛（讀取側）
rc=0                                       → 這個副檔名什麼都沒宣告
$ csv2 -head 1 -i q.csv -o probe2.CSV2    # -t 那道守衛（寫出側）
csv2: probe2.CSV2 declares a format with a header …
rc=1                                       → 這個副檔名宣告了 .csv2
```

**那則訊息是一句假話。** 而後果不只是話說得不對:

```console
$ csv2 -r -t -i 單列標頭.csv -o conv.csv2
csv2: the input has 1 header row(s) and …/conv.csv2 declares 2 by its suffix …   rc=1
$ csv2 -r -t -i 單列標頭.csv -o conv.CSV2
rc=0                                       ← 同一個 inode（大小寫不敏感的檔案系統）
$ csv2 -r --json -i conv.csv2 | tail -1
{"meta":{"records":2,"matched":0}}         ← 檔案裡有三筆
```

**一筆紀錄被當成標頭列 0b 吃掉,rc=0,兩條輸出流上什麼也沒有**——而那正是那條「絕不轉換格式」的
拒絕（T56d）存在所要防止的損害。反方向也一樣:一份 `.csv2` 寫進 `.CSV`,那列中文標題成為第 1 筆
資料。

修法是回到「一條規則」:**兩側共用同一個大小寫不敏感的判斷**。舊規則是「這個檢查區分大小寫,
因此名為 `.CSV` 的檔案也需要 `--headers`」——而「由宣告決定、絕不偵測」這件事並不要求那樣:
以大小寫不敏感的方式比對 `.CSV`,讀的仍然是呼叫端給的那個名字,不是從內容去猜。而在「`S.CSV`
與 `s.csv` 是同一個檔案」的那兩個平台上,把它們當成兩種格式,不是任何人能夠據以行動的規則。

**形狀:一個為了修掉「特例」而做的修正,自己造出了一個新的特例——而且只花了一天。** 這正是
第 73 回合第 1 題所要找的東西,而它在最新的那一層找到了。

---

## IU. 一次追加寫的行尾,取決於檔案最後兩個位元組——而那兩個位元組不一定是終止符(2026-08-25 修正,T202)

同一回合。追加快路徑這樣決定要寫 LF 還是 CRLF:

```swift
h.seek(toFileOffset: size - 2)
endsWithCRLF = (最後兩個位元組 == CR LF)
```

**只有在「檔案最後一筆有終止符」時,那兩個位元組才回答得了這個問題。** 一個 CRLF 檔案的尾巴
若沒有終止符——匯出程式被切斷、寫入撕裂、任何停在紀錄中間的情況——那兩個位元組就是某個「值」的
最後兩個位元組:

```console
$ printf 'a,b\r\n1,x\r\n2,y' > c2.csv        # CRLF，最後一筆沒有終止符
$ csv2 -append '3,z' -i c2.csv --in-place
$ od -c c2.csv
a , b \r \n 1 , x \r \n 2 , y \n 3 , z \n     ← 補上的是裸 LF，追加的也是
```

於是一個「其他每一筆都以 CRLF 結尾」的檔案，尾端多了兩筆 LF 結尾的紀錄。而那段程式自己的註解
寫著:「配合檔案『已經是的樣子』,是唯一能讓它保持自身一致的答案。」——那個意圖是對的,而那個
探測達不到它。

修法:那次追加**本來就會把整個檔案讀過一遍**（為了驗證最後一筆是完整的),而那次掃描知道
「這個檔案最後一個終止符是什麼」。尾巴沒有終止符時就用它。補上的那個終止符同樣跟著檔案走——
對一個 CRLF 檔案補一個裸 LF,會讓「被追加那一筆的前一筆」與檔案裡其他每一筆都不同。

**形狀:一個「用最後兩個位元組去問一個關於整個檔案的問題」的探測。** 與 GW（用數量去問行尾）
同族,而這次那個近似值只在「檔案結束得整齊」時等於真值。

## IV. install.zsh 挑 rc 檔的依據,是「執行它的那個 shell」而不是「這個帳號的 shell」(2026-08-25 修正,T203a)

WSL 節點在 2026-08-25 重裝後回來,csv2 建好了、裝到 `~/.local/bin` 了,而 `upgrade_nodes_csv2.zsh`
回報 `reachable: NO -- the shell cannot find csv2 at all`。install.zsh 對這件事印的建議是:

```console
$ ./install.zsh
WARNING: /home/lowei/.local/bin is not on your PATH
  add to ~/.zshrc:  export PATH="/home/lowei/.local/bin:$PATH"
```

那句話寫死了 `~/.zshrc`。而那個節點的實況是:

```console
$ getent passwd lowei | awk -F: '{print $NF}'
/bin/bash
$ ls -a ~ | grep -E '^\.(bashrc|profile|bash_profile|zshrc)$'
.zshrc                       ← 家目錄裡唯一存在的 rc 檔
```

**登入 shell 是 bash,而唯一存在的 rc 檔是 `.zshrc`。** 照著那句建議做,會把完全正確的一行
寫進一個沒有任何東西會讀的檔案,然後看著 `command not found` 繼續發生。

`~/.zshrc` 是從哪裡來的?從 install.zsh 自己的 `#!/usr/bin/env zsh`——寫那句話的人（我）用
「這支腳本執行時所在的 shell」代替了「這個人打開終端機會拿到的 shell」。那兩者在開發機上
一直相等,因為開發機的登入 shell 就是 zsh。

修法:問這個帳號(`getent passwd`,退回 `$SHELL`),再由它決定檔案。並且真的去寫,不只是建議。

**形狀:一個從手邊的例子推廣出來的普遍宣稱。** 與 FH、FN、GN、HL、II 同族——這一次那個
「手邊的例子」是執行環境本身。

## IW. 對 zsh 而言 `.zshrc` 是錯的檔案,而錯的方式正好蓋住當初壞掉的那件事(2026-08-25 修正,T203b/c)

接續 IV。把檔案改成由帳號決定之後,zsh 那一支我寫的是 `~/.zshrc`——那是「大家都知道」的答案,
也是 install.zsh 原本那句建議說的。

但 **zsh 只有在 shell 是互動的時候才讀 `.zshrc`**。而在 WSL 上需要 csv2 的是什麼?是
`record_release.zsh`,它經 multissh 執行,拿到的是一個**非互動、非登入**的 shell。那種 shell
讀的是 `.zshenv`,而且只有 `.zshenv`。

也就是說:寫進 `.zshrc` 會修好「有人坐在終端機前打 csv2」,而讓「當初唯一真的失敗的那支腳本」
繼續失敗——同時這支安裝程式會回報成功。

那個節點自己早就知道這件事,它的 `.zshrc` 第一段就寫著:

```
# The Swift toolchain PATH is in ~/.zshenv, because `zsh -lc` (used by the
# build harness) does not read this file.
```

修法:zsh 寫 `~/.zshenv`。bash 沒有對應物(`BASH_ENV` 預設沒設),所以 bash 只能做到
`.bashrc` 加一個會 source 它的登入檔——而那個差別現在會被說出來,見 IY。

**形狀:一個修法選了「慣例上正確」而不是「對這個用途正確」的位置,而它失敗的方式,恰好是
原本那個症狀不會顯現的那一面。**

## IX. `--uninstall` 只收回安裝寫過的兩個檔案中的一個(2026-08-25 修正,T203f)

bash 的安裝會寫兩個檔案:`~/.bashrc`(互動)與一個登入檔(讓登入的 bash 去 source 前者)。
`--uninstall` 迭代的卻是 `rc_files()`——那是「今天要寫哪一個」的清單,只有一個元素。

```console
$ HOME=$T SHELL=/bin/bash ./install.zsh --prefix $T/bin      # 寫了 .bashrc 與 .profile
$ HOME=$T SHELL=/bin/bash ./install.zsh --prefix $T/bin --uninstall
removed the csv2 block from /tmp/.../.bashrc
removed /tmp/.../bin/csv2
$ grep -c '>>> csv2' $T/.profile
1                                    ← 還在，而且上面標著是 csv2 放的
```

留下的那個區塊不只是垃圾:它標著 `# >>> csv2 install.zsh >>>`,宣稱自己屬於一個已經被移除的
安裝,而下一個讀到它的人沒有辦法知道該不該動它。

修法:移除時問比較寬的那個問題——`rc_candidates()`,列出「這支腳本曾經可能寫過」的每一個
檔案。並且在拿掉那個「讓登入 shell 去讀 .bashrc」的區塊時說出代價:`~/.bashrc` 裡其他東西
會跟著在下次登入時安靜失效。

**形狀:一條規則只套用到它成立範圍的一部分。** 與 GK、IG/IN、IO、IT 同族;這一次是「寫」與
「收回」用了兩份不同寬度的清單。

## IY. 「全新的 shell 找得到它」這件事,從來沒有被真的問過(2026-08-25 修正,T203g)

install.zsh 的驗證用的是:

```zsh
RESOLVED=$(zsh -lc 'command -v csv2')
```

**`zsh -c` 不會重設 PATH。** 它繼承呼叫者匯出的 PATH。所以這一行問的是「csv2 在我已經有的
那個 PATH 上嗎」,而不是「一個全新的 shell 找得到它嗎」。當初在此親眼看到:

```console
$ T=$(mktemp -d)
$ HOME=$T SHELL=/bin/bash ./install.zsh --prefix $T/bin
verified: a fresh bash runs /opt/homebrew/bin/csv2, and it is the file just installed
                            ^^^^^^^^^^^^^^^^^^^^^^^^ 不是剛裝的那一個所在的目錄
```

它「驗證」通過了,而它解析到的是開發機上原本就有的那一支;雜湊比對之所以相符,只是因為那一支
恰好也是同一次建置。換一台機器,這就是 NN(scoop shim 那次)會再發生一遍的條件。

同一段還有第二個問題:記錄「是哪一種 shell 回答的」那個變數寫在函式裡,而呼叫端是
`x=$(f)`——**subshell**,於是那個記錄隨它一起消失。一個量對了、卻報告不出來的檢查。

修法:用 `env -i` 加一份白名單變數啟動 shell,並依序問三次——`-c`(經 ssh 的腳本)、`-lc`
(登入 shell)、`-lic`(互動終端機),回報第一個成功的那一種。結果以全域變數回傳。

這件事一被問對,開發機自己就給出了一個當天沒人知道的答案:

```console
$ env -i HOME=$HOME zsh -c 'command -v csv2'      # 什麼都沒有
$ env -i HOME=$HOME zsh -lc 'command -v csv2'
/opt/homebrew/bin/csv2
```

`/opt/homebrew/bin` 是 `/etc/zprofile` 的 path_helper 放進去的,而那是**登入**才會讀的檔案。
因此 `ssh mac 'csv2 --version'` 在這台機器上會失敗——這件事在此之前沒有被寫下來過。

**形狀:一個量到了「與它宣稱的東西相鄰」的檢查。** 與 NN 同族(比對永遠不會變的版本號),
而這一次相鄰的那個東西是「呼叫者的環境」。

## IZ. 「那個目錄在不在 PATH 上」不是「shell 叫不叫得出 csv2」(2026-08-25 修正,T203h)

修好 IV–IY 之後,install.zsh 決定「要不要寫 rc 檔」的依據仍然是:

```zsh
case ":$PATH:" in *":$DEST_DIR:"*) on_path=1 ;; esac
```

這個問法在兩個方向上都答錯:

```console
$ multissh -F win.conf winnode 'case ":$PATH:" in *":$(cygpath -u "$LOCALAPPDATA")/csv2:"*)
      echo yes;; *) echo no;; esac'
no                                   ← 目錄不在 PATH 上
$ multissh -F win.conf winnode 'command -v csv2'
/c/Users/lowei/scoop/shims/csv2      ← 而 csv2 叫得出來，經由 shim
```

於是新的 install.zsh 會在那台機器上判定「不在 PATH 上」,建立 `~/.bashrc`、並往它既有的
`~/.profile` 附加一段——**去修一個沒有壞的東西**,而且留下一個標著 csv2 的區塊。反方向同樣
會錯:一個目錄可以在 PATH 上,而更前面某個目錄提供的是另一個建置(那正是 NN)。

修法:不要問字串,問結果。先問「一個從零開始的 shell 執行到的是不是我剛放的那個檔案」;不是的話,
再問「這個環境呢」;兩者都不是,才寫 rc。Windows 節點因此走第二支,什麼都不寫,並且說出
「以空環境啟動的 shell 找不到它」。

**形狀:一個以「近似值」代替「所問之事」的判斷。** 與 IU(用最後兩個位元組問整個檔案)、
GW(用數量問行尾)同族。

## JA. 判斷「這是不是我剛裝的那個檔案」時比對了內容,而不是身分(2026-08-25 修正,T203i)

IZ 的第二支——「這個環境叫得出 csv2 嗎」——我寫成:

```zsh
[[ "$(sum_of "$(resolved_target $_inherited)")" == "$(sum_of "$DEST")" ]]
```

當場就答錯了:

```console
$ T=$(mktemp -d)
$ HOME=$T SHELL=/bin/zsh ./install.zsh --prefix $T/bin
已裝到 /tmp/.../bin/csv2，而目前這個 shell 以 `csv2` 執行到的就是它。
$ ls -a $T
.  ..  bin                          ← 沒有寫 .zshenv，而那個 prefix 仍然叫不出來
```

shell 執行到的其實是 `/opt/homebrew/bin/csv2`。它與剛裝的那份**位元組相同**,因為兩者是同一次
建置——於是雜湊比對說「是同一個」,而它們是不同路徑上的不同檔案。

位元組相等是「shell 會不會執行到這支程式」的正確問法(那正是 NN 要的),卻是「這是不是我剛放的
那個複本」的錯誤問法。同一個比較,在相鄰的兩個問題上,一個對一個錯。

修法:身分用 `-ef`(同一個 device 與 inode),內容用雜湊,兩者不互相代替。

**形狀:一個在相鄰問題之間被沿用的正確工具。** 這一次沿用的方向,恰好是它不成立的那一邊。

## JB. 一份「戳記接受、偏移量已錯」的索引,會讓 `-mid` 拒絕一個完全正常的檔案,並指控資料(2026-08-25 修正,T204)

第 74 回合盲測回報,經親手重現。README 的契約寫得很清楚,而且不只一處:

> The index is always an optimisation and never a precondition.
> Stale, truncated, corrupt or a version behind — all discarded in favour of a
> scan, **none an error**.

當 O(1) 戳記**拒絕**那份 sidecar 時,這條契約成立,實測確認過。問題出在戳記**接受**它、
而偏移量已經不對的時候:

```console
$ { printf 'id,value\n'; i=1; while (( i <= 2000 )); do printf '%d,value%06d\n' $i $i; ((i++)); done } > sm.csv
$ csv2 --build-index -i sm.csv
index built: 2000 records, stride 256, 8 grid points

$ python3 - <<'PY'                # 大小不變、mtime 還原到奈秒、頭尾 64 位元組不動
import os
st=os.stat('sm.csv'); d=open('sm.csv','rb').read()
d=d.replace(b'\n500,value000500\n', b'\n500,value0005001\n')     # 長一個位元組
d=d.replace(b'\n1800,value001800\n', b'\n180,value001800\n')     # 短一個位元組
open('sm.csv','r+b').write(d); os.utime('sm.csv', ns=(st.st_atime_ns, st.st_mtime_ns))
PY

$ grep -c '^$' sm.csv
0                                  ← 檔案裡沒有任何空白行

$ csv2 -mid 1500,1500 -i sm.csv
csv2: record 1281 (line 1282) is a blank line, and a blank line is not a record
with 2 empty fields; remove it. A file that ends with two newlines has one
$ echo $?
1

$ csv2 -mid 1500,1500 --no-index -i sm.csv
1500,value001500                   ← 同一個檔案、同一個指令，正確且 exit 0
```

`-tail 1` 同樣:

```console
$ csv2 -tail 1 -i sm.csv
csv2: record 1793 (line 1794) is a blank line ...          exit 1
$ csv2 -tail 1 --no-index -i sm.csv
2000,value002000                                            exit 0
```

`-debug` 說出了發生什麼事:

```
DEBUG index hit: record 1500 via grid point 1281 at byte 20662
```

那個位元組不是紀錄的開頭,是前一筆的終止符。解析器從一個 `\n` 開始讀,得到一個空白行,
然後照規矩拒絕它。

**兩件事各自都是缺陷:**

1. **索引成了必要條件。** 一個索引造成的 mis-seek,把一個「有索引時比較快、沒索引時也會對」
   的操作,變成了一個失敗的操作。契約說這不該發生。
2. **那則訊息指控的是資料,而它裡面每一個事實都來自那份壞掉的索引。** 「record 1281」與
   「line 1282」都是從錯誤的格點推導出來的;檔案裡沒有空白行,也沒有第 1281 筆的問題。
   一個照著這則訊息去做的人,會在檔案裡找一個不存在的空白行——而問題在 sidecar 裡。

`--verify-index` 抓得到,而且說得準確:

```console
$ csv2 --verify-index -i sm.csv
index MISMATCH: record 513: index says byte 8093, actual 8094
index MISMATCH: record 769: index says byte 12189, actual 12190
```

前提條件（大小相同、mtime 到奈秒相同、頭尾各 64 位元組相同）正是 README 已經記載、且由 T143
釘住的那個已知缺口。因此這**不是**一個新的缺口,是那個已知缺口的一個「不只是安靜答錯」的
新後果:README 一貫預測的是「安靜地給出錯一位的紀錄編號、exit 0」,而那個確實也重現得到;
它從未說過同一種過期還有一個「大聲拒絕一個正常檔案」的形態。

**形狀:一條「絕不成為必要條件」的規則,只在它被檢查出來的那條路徑上成立。** 與 IX、IG/IN
同族——契約在「戳記拒絕」時被遵守,而在「戳記接受但內容已錯」時沒有。

## JC. 一則拒絕開出的處方,照抄下來會得到另一個錯誤(2026-08-25 修正,T205a)

第 74 回合順帶回報。把一個「長得像旗標」的值存進儲存格時:

```console
$ csv2 -update 1:2 -append -i t.csv --in-place
csv2: -update -append: -append is a flag, and this position takes DATA. csv2 will
not treat a flag as data. If the value really is -append, mark it as data with --:
-update -- -append
                    ^^^^^^^^^^^^^^^^^^ 照這樣打
$ csv2 -update -- -append -i t.csv --in-place
csv2: -update: expected r:c, got "-append"          ← 得到另一個錯誤
```

正確的形式是 `csv2 -update 1:2 -- -append`。那個位址在訊息被組出來之前就已經被消耗掉了,
而訊息用 `\(flag) -- \(v)` 去重建一個指令——對只吃一個引數的動詞(`-encrypt COL`)這是對的,
對 `-update r:c VALUE` 就少了中間那一個。

修法:不要印一個它組不出來的完整指令。改成指出「把 `--` 放在那個值的正前面」,並只示範
`-- -append` 那一段——那對每一個動詞都成立。

**形狀:一個從「手邊的動詞」推廣出來的處方。** 與 FH、FN、IV 同族;這一次推廣的是引數的個數。

## JD. `-append` 撞到撕裂的尾巴時,建議一個 `-append` 自己會拒絕的旗標(2026-08-25 修正,T205b)

同一回合。

```console
$ printf 'a,b\n1,"oops\n' > q.csv
$ csv2 -append '2,y' -i q.csv --in-place
csv2: record 1: the input ends inside a quoted field -- the closing quote is
missing. The record is incomplete; pass --truncate-partial to discard it.
                                          ^^^^^^^^^^^^^^^^^^ 照這樣做
$ csv2 -append '2,y' --truncate-partial -i q.csv --in-place
csv2: --truncate-partial is refused with -append, whatever the file contains: ...
      If the file does have a torn tail, write a clean copy first
      (csv2 -r -t --truncate-partial -i FILE -o CLEAN) and append to that
```

第二則拒絕是對的,而且給了可用的做法,因此沒有資料處於風險中——但第一則把人送進一堵牆。
那則訊息來自解析器,而解析器不知道自己是被哪一個動詞叫起來的;`--truncate-partial` 對
`-r` 是對的建議,對 `-append` 不是。

修法:`-append` 的那次前置掃描把這個錯誤接住,換成它自己那一版的處方(先寫乾淨副本,再對它
追加)。解析器那一則不動——它對其他每一個動詞都是對的。

**形狀:一則對「呼叫它的人是誰」一無所知的訊息,而處方恰好取決於那件事。**

## JE. `install.zsh --prefix` 沒有寫在任何地方,而它是「試用一次」唯一安全的做法(2026-08-26 修正,README)

第 75 回合。任務要求把 csv2 裝進一個用完即丟的 HOME 與 prefix,並證明「一個空環境的 shell」
執行得到它。那個回合做到了,但它明白指出:

> `--prefix` appears nowhere in either file — the only match for the string is
> `$(brew --prefix)`, a shell command inside a sentence.

README 寫了 `--uninstall` 與 `--no-rc`,沒有寫 `--prefix` 與 `--dry-run`。於是那個省略讀起來
像「沒有這個選項」。而在一台有 Homebrew 的機器上,唯一有記載的行為就是「裝進
`$(brew --prefix)/bin`」——該回合查過,那裡已經有一個 621,000 bytes 的 csv2,與當時的建置大小
不同。**只讀 README 的人照做,會覆蓋掉使用者實際在用的那一份。** 那個回合刻意沒有走那條路,
而它用的 `--prefix` 是任務給的,不是文件給的。

修法:把四個選項列成一張表,並說明「不給 `--prefix` 時目的地是它替你選的,而那會覆蓋既有的
那一份」。

**形狀:一份「列了一部分選項」的文件。** 列出兩個而漏掉兩個,比一個都不列更糟——因為它讀起來
像是完整的。

## JF. 「一次 delete 之後,紀錄編號變成什麼」從未被寫出來(2026-08-26 修正,T206a/b)

同一回合。任務直接問「之後的紀錄編號是什麼」,而 README 只在一個 `-insert` 例子的輸出裡
「隱含地」回答過。同一個回合也把「不同的編輯動詞能不能在一次執行裡混用」當成一場賭注:

> The README says `-insert`, `-delete`, `-update` and `-delete -cell` "can
> **each** be given more than once in a run" — that grants repetition of each
> verb, not mixture of different verbs. It works, but I ran it as a bet.

兩件事都成立,實測確認:

```console
$ csv2 -insert 3 'NEW,9' -delete 2 -i t.csv --in-place    # 混用，一次原子編輯
$ csv2 -r -t -rownum -i t.csv
rownum,pkg,ver
1,r1,1
2,NEW,9      ← 兩個索引都是對「送達時的檔案」計數
3,r3,3
4,r4,4       ← 刪除之後連續編號，沒有缺口
5,r5,5
```

修法:兩句話都寫進批次編輯那一節,並由 T206a/b 釘住。

**形狀:一份文件在一個例子的輸出裡回答了問題,而讀者是在別處問的。**

## JG. 「它不會重新編號任何東西」——講的是位址,而讀者是在問編輯(2026-08-26 修正,README)

同一回合,而這一條是上一條的一半原因。`-rownum` 那個條目開頭是:

> prepend a record-number column. **It does NOT renumber anything**: see
> "Two numberings" below.

它的意思是「`-rownum` 那一欄不會改變位址」——讀取時 `1:1` 仍然指第一筆的第一欄。但它坐落在
一個叫「兩套編號」的章節旁邊一個螢幕的距離,而那正是一個人想知道「刪除會不會重新編號」時
會走到的地方。第 75 回合原話:

> it reads as the opposite of the truth.

修法:把那句話改成「它不會改變任何**位址**」,並加一句括號明說「這句話對編輯做了什麼隻字未提」。

**形狀:一句在它自己的段落裡正確的話,放在讀者帶著另一個問題抵達的位置上。**

## JH. 「不讀檔就計數」的建議,指向的是會讀完整個檔案的那條路(2026-08-26 修正,T206c/d/e)

同一回合。「不提供的功能」那張表對 `-count` 的答覆是「`--json` 結尾那行 meta 的 `records`」,
而取得它最直覺的方式是 `csv2 -r --json`——那會讀過每一個位元組。該回合自己從兩個不同章節推導出
便宜的寫法,並量了出來:

```console
$ csv2 -r      --json -i big.csv -debug     read_bytes=2777795   records:200000
$ csv2 -tail 1 --json -i big.csv -debug     read_bytes=960       records:200000
```

**但那個便宜是有前提的,而該回合沒有量到那一半。** 親手補測:

```console
$ rm -f big.csv.index
$ csv2 -tail 1 --json -i big.csv -debug
read_bytes=2777795 file_bytes=2777795        ← 沒有 sidecar 時，它會讀完整個檔案
$ ls big.csv.index
no                                            ← 而且在 16 MiB 門檻以下不會留下一份
```

因此「用 `-tail 1` 計數比較便宜」若寫成無條件成立,會變成下一個回合的 DOC WRONG。

修法:把便宜的寫法連同 `sed` 取值一起寫出來,並把「sidecar 就是這個技巧的全部,而它不是自動的」
寫在同一段。T206c 釘住便宜的那一半,T206d/e 釘住貴的那一半。

**形狀:一個從「量到的那個案例」推廣出去的效能宣稱。** 與 FH、FN、IV 同族;這一次少掉的前提是
「有沒有索引」。

## 非缺陷:第 75 回合回報 install.zsh 每次都印出一份 16 行的目錄列表(2026-08-26 查證,不成立)

那個回合把這一項放進 TOOL BROKEN,描述得很具體:

> `install.zsh` prints an unadorned 16-line directory listing of the repo root
> before its banner, on every invocation — install, re-install, and
> `--uninstall` alike. It looks like an unquoted glob or a stray `ls`.

**不是 install.zsh。** 那是這台機器的 zsh 有一個 `chpwd` hook,每次 `cd` 都會執行 `ls`;
那個回合的指令是 `… ./install.zsh …`,於是列表來自它自己那個
`cd`。逐字證明:

```console
$ /Volumes/LinuxCS/sos/csv2/install.zsh --dry-run | head -4     # 完全沒有 cd
csv2 install / 安裝
  from    : /Volumes/LinuxCS/sos/csv2/release/csv2 (csv2 0.1.0)
  to      : /opt/homebrew/bin/csv2
  (dry run — nothing will be written / 預演，不會寫入任何東西)

$ cd /Volumes/LinuxCS/sos/csv2 && ./install.zsh --dry-run | head -4    # 有 cd
（同樣四行，沒有列表——列表是 cd 印的，不在管線裡）
```

記在這裡是因為**下一個回合很可能會再報一次**,而那時應該花三十秒否證、而不是三十分鐘去找一個
不存在的 glob。

**形狀:一個被讀成程式輸出的環境產物。** 與這棵樹上其他幾次同族——每周用量上限、
`/Volumes/LinuxCS` 中途卸載、重裝後的 WSL 缺一把預設金鑰。TOOL BROKEN 是最該先懷疑的那一類,
而這一次它是空的。

## JI. `--normalize` 會拿走一個命中,而 README 只描述它多加一個(2026-08-26 修正,T207a/b/c)

第 76 回合,經親手重現。README 只說:

> **`--normalize` applies to the search string too**, not only to the cells — so
> a needle typed in NFC finds a cell stored in NFD.

那是真的,而且是「變寬」。但那個折疊同樣作用在儲存格上:

```console
$ od -A n -c acc.csv | head -2
   i  d  ,  w  o  r  d \n  1  ,  c  a  f  e \n  2
   ,  c  a  f  é ** \n  3  ,  c  a  f  e  ́ ** \n      ← 第 3 筆是 NFD

$ csv2 -contains cafe -i acc.csv
1:2	word	cafe
3:2	word	café          ← 找得到，因為 NFD 的位元組確實以 c-a-f-e 開頭

$ csv2 -contains cafe --normalize -i acc.csv
1:2	word	cafe          ← 那個命中不見了
```

兩個答案對它們各自被問的問題而言都是對的,而第二個幾乎總是人們想要的那一個。問題在於文件:
**它把 `--normalize` 描述成只會讓網變寬**,而一支「為了保險而加上它」的腳本,會安靜地找到更少。
第 76 回合的原話:「This is the one gap I would actually expect to cost someone data.」

反方向的「變寬」仍然成立,因此這個旗標也不是單純比較窄:

```console
$ csv2 -contains café -i acc.csv               # NFC 的搜尋字串
2:2	word	café
$ csv2 -contains café --normalize -i acc.csv
2:2	word	café
3:2	word	café                                 ← 多了 NFD 那一格
```

修法:把「它也可能拿走一個命中」連同上面兩段實測寫進同一節,並明說「請決定你要的是哪一種比較,
不要把這個旗標當保險加上去」。T207a/b/c。

**形狀:一句只描述了單一方向的說明。** 那個機制是對稱的（兩邊都折疊）,而文字只講了其中一邊。

## JJ. `.csv2` 儲存格裡的原始 tab 沒有被寫出來過(2026-08-26 修正,T207d/e)

同一回合。README 把 `.csv2` 的跳脫列為 `\n`、`\r`、`\\`,並說儲存格不得含原始換行——對「鍵盤上
緊鄰它們的那個字元」隻字未提。該回合的任務要求把「反斜線、tab、換行、雙引號」四個字元放進同一格,
於是它只能靠實驗確立:

```console
$ csv2 -update 1:2 $'A\\B\tC' -i t.csv2 --in-place
$ od -A n -c t.csv2 | tail -1
   \  \  B \t  C \n                    ← 反斜線被跳脫成 \\，tab 原樣留著
$ csv2 -get 1:2 -i t.csv2 | cmp - <(printf 'A\\B\tC'; printf '\n') && echo same
same
```

tab 合法、原樣儲存、逐位元取回。會混淆的是:`-contains` 的定位報告**確實**會把 tab 跳脫成 `\t`
——那是「一個命中要留在一行裡」的報告格式,不是檔案格式,而文件沒有把這兩件事分開講。

修法:在那一段加上「tab 不需要跳脫,會以原始位元組儲存」,並說明為什麼只有那三個要跳脫,以及
定位報告為何不同。T207d/e。

**形狀:一份「列舉了三項」的清單,讀者需要的是第四項。** 與 JE（install.zsh 列了兩個選項、漏了
兩個）同族——列出一部分比一個都不列更糟,因為它讀起來像完整的。

## JK. 「管線沒有任何特別之處」——而其實有四件事不一樣(2026-08-26 修正,T207f/g)

同一回合。「在管線裡」那一節的開場白是:

> `-si` and `-so` compose with every verb; **there is nothing special about a
> pipeline except that stdin has no suffix**

該回合量出至少四件事不一樣,其中兩件用「同樣的位元組」就能顯示:

```console
$ csv2 -contains xyz -i big.csv -debug          # 檔案，且旁邊有索引
DEBUG parallel: 8 chunks, 10 workers
$ cat big.csv | csv2 -si --headers 1 -contains xyz -debug
DEBUG single-threaded: stdin                     ← 同樣的位元組，另一條路徑
$ cat big.csv | csv2 -si --headers 1 --build-index
csv2: --build-index needs -i FILE                exit 1
```

不一樣的四件事:沒有平行搜尋(分塊要 seek)、索引不讀也不寫、`--build-index` 被拒絕、輸出以
64 KiB 區塊緩衝而非逐行。最後一項文件本來就在下一段講了,而那正好使開場白更容易被信——它被
它自己的下一段打臉,而讀者帶進管線的是開場那一句。

修法:刪掉那個宣稱,改成一張列出四項差異的表。T207f/g。

**形狀:一句「總括的否定」,寫在一段其實有四個例外的說明前面。**

## JL. `-log` 的「軌跡沒有記下什麼」表格自稱完整,而它漏了最嚴重的那一項(2026-08-26 修正,README)

同一回合。那張表列了五項,而該回合找到第六項,並指出它比那五項更嚴重:

```console
$ printf 'k,note\r\n1,alpha\r\n2,beta\r\n' > crlf.csv
$ csv2 -update 1:2 ALPHA -i crlf.csv --in-place -log t.log
$ grep update t.log
INFO  update 1:note: "alpha" -> "ALPHA"          ← 一格
$ diff <(...) crlf.csv | wc -l
（每一行都變了——因為一次編輯會把每個紀錄分隔符重寫成 LF）
```

那五項讓軌跡「少了脈絡」;這一項讓軌跡**低報那次變更**。一個拿著軌跡去和 diff 對帳的人對不起來,
而軌跡不會給他任何提示。這個行為在四節之外有記載（「對 CRLF 輸入做校驗和或 diff 都是錯的」）,
但那張「自稱是清單」的表格沒有它。

第二項遺漏,同樣不在表上:**沒有「是誰」**。軌跡裡沒有任何東西說出是哪個帳號執行的。

修法:兩項都加進那張表,並在 CRLF 那一列指回下方那段附註。

**形狀:一張自我宣稱完整的清單。** 一份「不完整但沒有自稱完整」的清單只是缺了東西;一份自稱是
「第二個讀者還原不出來的全部」的清單漏了一項,會讓人以為自己已經知道全部的風險。

## JM. 一句從註解沿用、從未被量過的話,被抄進了一個「主旨正是『動手前先量』」的 commit(2026-08-26 修正,T129e 在 guest 上執行)

2026-08-26 把 `stat(1)` 換成 `zstat` 時,我在四個平台裡量了三個——macOS、WSL、Windows 的 MSYS
zsh——然後對第四個寫下:

> Empty on a platform without the module: the aarch64 guest's zsh does not carry
> zsh/stat, which is why file_mode has an ls fallback at all.

那句話不是量出來的,是從這個檔案裡一則既有註解沿用的:

```
#   - The aarch64 guest has NO stat at all: this busybox was built without the
#     applet, and zsh/stat is not in its module set either.
```

那則註解寫於 busybox 沒有 `stat` applet 的年代,前半句當時為真;後半句沒有任何東西釘住它。
我把它抄進了兩則新註解、一則 SKIP 訊息、一封給母 session 的訊息,以及一個 commit message
——**而那個 commit 的主旨正是「動手之前先在每個平台上量」**。

母 session 在準備依此去改 buildroot 的 zsh 模組集之前先對 guest 實測,結果相反:

```
/usr/lib/zsh/5.9.999.3-test/zsh/stat.so     14272 bytes
zmodload zsh/stat                           rc=0
zstat -H h -- /etc/hostname                 size=12 mode=644 inode=106
```

我們自己的 harness 獨立證實了同一件事:在 `8a13b47` 上的 guest 執行中,**T129e 不在 SKIP 清單裡**
（7 個 SKIP 是 T143、T145e、T146e、T135c、T166e、T203e/f、T47）——它在 guest 上執行且通過。

修法:四處註解與一則 SKIP 訊息全部更正,並在每一處寫下「這句話原本是哪裡來的、為什麼從未被量」。
`zstat_mode` 的「回傳空的」保留,因為呼叫端不該被迫假設——但它現在明說那不是對任何一個現有平台的
描述。

**形狀:一句在註解裡的宣稱,比它所描述的系統活得更久。** 與 2026-08-19 那張「五條全部已不成立」的
缺陷表同族,也與這棵樹一再記下的那句話同族——一份寫在指令檔裡的清單,會與它所描述的程式反向漂移,
而沒有任何東西會回報它。差別在於這一次漂移的載體是一則程式碼註解,而它被一次「以嚴謹為題」的
修改抄了出去。

**副作用（保留）：** 為了繞過那個不存在的限制而寫的 T129f 是有價值的,理由與那個限制無關:
T129e 比的是兩個「讀取器」,因此它只說「它們一致」,不說「其中任何一個是對的」——兩個錯得一樣的
讀取器一樣會通過。T129f 比的是 `chmod` 設進去的那個值,不牽涉第二個讀取器,而且用 754 而不是 600,
會運動到 600 用不到的 r-x 與 r--。

## JN. `--json 一律帶著兩個名字`——四條 JSON 路徑裡有三條沒有(2026-08-26 修正,T208a–d)

README 寫著:

> **On a `.csv2` each object carries a sixth key, `header_zh`** … `--json` always
> carries both names, because a consumer that wanted one of them can pick, and one
> that wanted the other cannot invent it.

對定位報告為真:

```console
$ csv2 -contains zlib --json -i bi.csv2
{"record":1,"field":1,"header_en":"pkg","header_zh":"套件","value":"zlib","line":3}
```

對每一種「選取」都是假的——`-r`、`-head`、`-tail`、`-mid`:

```console
$ csv2 -r --json -i bi.csv2
{"meta":{"format":"csv2","headers":2,"fields":2}}
{"record":1,"line":3,"fields":{"pkg":"zlib","ver":"1.3.2"}}
{"meta":{"records":1,"matched":0}}

$ csv2 -r --json --zh -i bi.csv2      # --zh 什麼也沒改變，rc=0，安靜
（同上）
```

**後果比措辭嚴重:在一個 `.csv2` 上，沒有任何辦法經由 `--json` 取得第二列標頭。** 想要中文欄名的
消費端只能自己去剖析原始標頭列——而那正是這個工具存在所要阻止的事。

「each object」一詞可以被善意地限縮到它上面那個 `-contains` 例子；但緊接著那句
「`--json` always carries both names」把那條退路關掉了。

## JO. `.csv2` 的讀取比同樣資料的 `.csv` 貴 1.8 倍,而文件沒有提過（2026-08-31 修正）

同一回合,經親手重現。同樣 45 萬筆、逐位元相同的輸出:

```console
$ openssl dgst -sha256 <(csv2 -r -i big.csv) <(csv2 -r -i big.csv2)   # 兩行相同
$ # best of 5
-r      .csv  : 422 ms      -r      .csv2 : 767 ms      （1.82×，+345 ms）
--json  .csv  : 1335 ms     --json  .csv2 : 1719 ms     （+384 ms）
```

（2026-08-31 實際跑的是 `shasum -a 256`；那早於 2026-09-06 寫下的「不用 Perl」規則。
指令換成 `openssl dgst -sha256` 是為了讓這段重現在這棵樹裡還跑得起來——`shasum` 在 macOS 上是
一支 Perl 腳本。兩者對同一份輸入給出相同的摘要，被重現的那件事沒有改變。）

差值大致是平的,因此那是「每個值都要付的工」而不是輸出量。兩個 fixture 裡**一個反斜線都沒有**,
所以付的是「掃描」的錢,不是「解跳脫」的錢。

README 在十幾處引用實測毫秒數,因此**它的沉默讀起來像是在說「沒有差別」**。而這個差別會反轉格式
的選擇:在這份資料上,`.csv2` 用一次搜尋贏 208 ms,卻在每一次讀取輸掉 345 ms。

修正方式是解析欄位時同步記錄是否看見反斜線；沒有反斜線時不再呼叫
`CSV2Escape.unescape`，只有需要跳脫處理時才進入完整解碼路徑。這保留了 `\\n`、`\\r`、`\\\\`
與非法跳脫序列的錯誤檢查，也避免每個欄位都支付一次額外函式呼叫。

### 修正後驗證量測（2026-08-31）

`verifications/measure.zsh` 在 macOS arm64、`csv2 0.1.0`、200,000 筆資料、停用平行化與索引，
對相同資料列各執行五次並取最佳值：`.csv` 為 0.556 秒，`.csv2` 為 0.563 秒，
因此 `.csv2/.csv = 1.01x`。完整輸出見 [`verifications/measure_output.txt`](../verifications/measure_output.txt)。
三次獨立量測的比例為 0.99x、1.00x、1.00x；目前最新一次的 1.01x 屬量測波動範圍，
已不再觀察到原本 1.68x 的固定差距。完整回歸測試 0 失敗，SKIP 清單未變。

（此處原本寫著一個具體的 PASS 數量，而 **T69a 就是為了防這件事而存在**：它掃描這些文件、
找出任何引用 PASS 數量的地方，因為那種數字每加一個測試就過期一次。2026-08-31 寫下時它是對的，
2026-09-01 讀到時檔案裡是另一個數字——而讓它變成另一個數字的，正是 T69a 自己的失敗。
數字不是被更新，是被移除；plan.md 開頭那一段記的是同一件事。）

## JP. 欄名含冒號時與 `r:c` 定址語法衝突（2026-08-30 修正,T208e）

```console
$ printf 'pkg,a:b\nx,y\n' > colon.csv
$ csv2 -r -i colon.csv
csv2: colon.csv：標頭 0 的第 2 欄名稱為「a:b」；欄名不可包含「:」
```

現在讀入標頭時直接拒絕使用者欄名中的冒號，避免 `r:c` 在第一個或最後一個冒號分割的歧義。
`:hash`、`:hmac:` 與 `:enc:` 只保留給 csv2 的保護標記；其基礎使用者欄名本身仍不可含冒號。

## JQ. 沒有任何東西能把搜尋限定在一欄,而「不提供」那張表沒有說(2026-08-30 修正,T223a–g)

第 77 回合用「這批資料有哪些授權、各幾筆」當作「沒有動詞的問題」。它照 README 的建議走
`--json` 加一次自己的處理,是對的;而它也試了看起來最自然的 csv2-only 寫法,結果是**安靜地錯**:

```console
$ printf 'pkg,license,source\nlibA,MIT,upstream\ntransMITter,BSD,relicensed from MIT in 2019\n' > lic.csv
$ csv2 -contains MIT -i lic.csv
1:2	license	MIT
2:1	pkg	transMITter                        ← 不是授權
2:3	source	relicensed from MIT in 2019      ← 也不是
$ csv2 -contains MIT --json -i lic.csv | tail -1
{"meta":{"records":2,"matched":2}}                 ← 答案應該是 1
```

`-contains` 是「跨每一欄的子字串搜尋」,而**沒有任何旗標能把它限定在一欄**。那張自稱是
「讀者應該最先看到的清單」的「不提供」表格沒有列出這一項。

修正後，`--search-cell R:C`、`--search-row R` 與 `--search-column C` 可分別限定搜尋至一格、一筆或一欄；
未指定時仍搜尋所有欄位。三者互斥、都必須搭配 `-contains`，並由 T223a–g 覆蓋欄名、JSON、衝突與越界情況。

## JR. `-append --in-place` 與一般就地編輯的訊號保證已分開說明（2026-08-30 修正）

一節說:

> A failed in-place edit leaves the original byte-for-byte unchanged, and leaves
> no temp file — including when the run is killed by SIGINT, SIGTERM or SIGHUP …
> and the same for every other catchable signal

而 `--in-place` 那個旗標的條目說:append「保留 inode」,且「a crash mid-append can leave a
partial record」。**一次 append 沒有暫存檔,而且已經寫出了位元組**,因此兩節不可能都照字面成立。

第 77 回合試著用實驗定案而做不到——`-append` 收得下的最大紀錄(受 `ARG_MAX` 限制)是原子寫入的,
它兩次都只看到「整筆已經落地」。**那正是文件應該把它說清楚的理由。**

兩份 README 現在明確寫出：一般 `--in-place` 使用暫存檔與 rename；`-append --in-place` 不使用
暫存檔、不會 rename，而是直接追加，訊號若在寫入開始後抵達，可能留下部分紀錄。因此「失敗時
原檔完整保留」只適用於一般就地編輯，不適用於追加快路徑。

## JS. 平行搜尋的峰值 RSS 舊數字使用了不一致的條件（2026-08-30 修正）

標題那句是「在一個 615 MB 的檔案上平行搜尋,峰值 RSS 23 MB」;而 `CSV2_PARALLEL_MAX_BYTES`
那一列寫的是「在 8 MiB 的設定下,峰值 RSS 仍有 58 MB」。**兩句放在一起讀,會變成「把上限調低反而
讓 RSS 高了 35 MB」。**

第 77 回合在 2.1 GB、預設設定下量到 **57.0 MB**——接近那個「8 MiB 設定」的數字,離 23 MB 很遠。
不論真正的解釋是什麼,那兩個數字都必須說出它們各自屬於哪一組條件。

現在由 [`verifications/measure_parallel_rss.zsh`](../verifications/measure_parallel_rss.zsh)
固定相同資料列的 `.csv`／`.csv2` 語料與搜尋條件重新量測：2026-08-30，macOS arm64，
10,000,000 筆、約 1.22 GiB、10 個工作者、4 MiB 區塊、每筆都命中。`.csv` 在預設／8 MiB
上限下為 35.8／36.3 MiB/s、峰值 RSS 9.28／9.30 MiB；`.csv2` 為 31.5／38.5 MiB/s、
峰值 RSS 51.84／51.69 MiB。完整輸出見 `verifications/measure_parallel_rss_output.txt`。

## 非缺陷:`--json-ascii` 看起來沒有作用,而那是 zsh 的 `echo` 把它解碼回去了(2026-08-26 查證,不成立)

在為 JN 加上 meta 行的 `header_zh` 之後,我檢查它有沒有 honour `--json-ascii`,得到:

```console
$ echo "meta, ascii : $(csv2 -r --json --json-ascii -i bi.csv2 | head -1)"
meta, ascii : {"meta":{...,"header_zh":["套件","版本"]}}        ← 看起來沒跳脫
```

我接著查了紀錄的值、定位報告的 `header_zh`、`protected` 的欄名,全都「沒跳脫」。而 `--json-ascii`
在 emoji 上「有」作用（`😀`）,於是我一度以為它只對 > 0xFFFF 的字元生效——那是一個
看起來很合理、而且完全錯誤的假設。

**是 `echo`。zsh 的 `echo` 預設會解讀反斜線逸出序列,包含 `\u`。** 那支工具輸出的是
`套件`,而 `echo` 把它印成了 `套件`。改用 `printf '%s\n'`:

```console
$ printf 'meta, ascii : %s\n' "$(csv2 -r --json --json-ascii -i bi.csv2 | head -1)"
meta, ascii : {"meta":{...,"header_zh":["套件","版本"]}}
```

紀錄的值、定位報告、`protected` 的欄名一律相同,全部正確。

記在這裡,因為這一個比其他幾個環境產物更毒:它讓**正確跳脫的輸出看起來沒有跳脫**,而
「`--json-ascii` 壞了」是一個非常容易寫下去的結論。檢查任何含逸出序列的輸出時,在 zsh 裡用
`printf '%s'`,不要用 `echo`。

**形狀:一個會改寫它所顯示之物的觀測工具。** 這是今天第四個被讀成程式缺陷的環境產物——前三個是
第 75 回合把自己 shell 的 `chpwd` 目錄列表當成 install.zsh 的輸出、我用一個不存在的 `/etc/hosts`
去探測 Windows 的 zstat、以及那則「guest 沒有 zsh/stat」的過期註解。

## JT. Windows 上八個案例因為「MSYS2 沒有 symlink」而跳過,而那台機器有 symlink(2026-08-26 修正,執行期探測)

測試在 Windows 上以固定的 `IS_WINDOWS` 守衛跳過三組案例,理由寫在跳過訊息裡:

```
SKIP  T43h  an append through a symlink … (no symlinks under MSYS2)
SKIP  T129a-d --in-place on a symlink … (no symlinks and no POSIX modes under MSYS2)
SKIP  T130a-c -o through a symlink … (no symlinks under MSYS2)
```

那個前提對這台機器不成立,實測:

```console
$ multissh winnode 'echo MSYS=$MSYS'
MSYS=winsymlinks:nativestrict                    ← 早就設好了
$ multissh winnode 'ln -sf real.csv link.csv; ls -l link.csv'
lrwxrwxrwx 1 lowei lowei 8 Aug 26 14:52 link.csv -> real.csv    ← 真的 symlink
$ # Developer Mode: AllowDevelopmentWithoutDevLicense = 1
```

而 csv2（原生 Windows 執行檔）在它上面的行為,正是那些案例所斷言的:

```console
$ csv2 -update 1:2 Z -i tl.csv --in-place ; echo rc=$?
rc=0
$ [ -L tl.csv ] && echo "still a symlink"
still a symlink                                  ← T129b 斷言的
$ cat t.csv
a,b
1,Z                                              ← T129c 斷言的：編輯落在目標上
```

**修法不是把守衛刪掉。** T129d/e/f 那一半靠的是 POSIX 權限位元,那在該機器上確實不成立
（`chmod` 咬不住,見 T191a）。要做的是把「沒有 symlink」與「沒有 POSIX 模式」拆成兩個
**執行期探測**——這份測試在別處已經這樣做（`_t69_probe`、T143 的 `touch -r`、T204 的戳記探測）
——而不是用一個平台名字去代表兩件不同的事。

**形狀:一個以「平台名字」代替「實際能力」的守衛。** 與 JM 同族:一句在它所描述的系統之後
仍然活著的話。差別是這一次載體是一個 `if`,而它比註解更難察覺,因為它不只描述那個限制,
它還**製造**了那個限制的外觀——那八個案例從未在那裡跑過,所以沒有東西會反駁它。

## JU. Windows 上「同一個檔案」的身分比對不成立,而 README 沒有為它開例外(2026-08-26 修正,GetFileInformationByHandle)

README 說:

> a hard link is not a spelling, so the file's (device, inode) is compared as well

在 macOS 上成立（第 76 回合實測過）。在 Windows 上不成立:

```console
$ printf 'a,b\n1,x\n2,y\n' > h1.csv; ln h1.csv h2.csv
$ ls -i h1.csv h2.csv
7036874418455757 h1.csv
7036874418455757 h2.csv                          ← shell 看得到，而且兩者相同
$ csv2 -head 1 -t -i h1.csv -o h2.csv ; echo rc=$?
rc=0                                             ← 沒有拒絕。macOS 上這裡是 rc=1
```

「兩種寫法指到同一個路徑」那條仍然會擋（rc=1,走的是路徑比對）;**失效的是身分比對那一條**。

**後果比 POSIX 上輕,但不是沒有:**

```console
$ ls -i h1.csv h2.csv        # 之後
7036874418455757 h1.csv
4222124651446649 h2.csv      ← 硬連結被安靜地斷開了
$ cat h1.csv                 # 內容仍在
a,b
1,x
2,y
```

rename 把新檔案放到 `h2` 這個名字上,於是連結斷開、而 `h1` 完好。**沒有資料遺失**,但
「那兩個名字是同一個檔案」這件事在使用者不知情下消失了,而 README 描述的那條保證沒有生效。

T182a 跳過時說的是「Windows 對每個檔案都回報 inode 0」——那是關於 **csv2 自己的
`Platform.fileIdentity`** 的宣稱,不是關於作業系統的:上面的 `ls -i` 顯示 shell 拿得到真正的
file index。Windows 上取得它的方式是 `GetFileInformationByHandle`（`nFileIndexHigh`／`Low`）。
**因此這可能是可修的,而不是平台限制**——但在動手之前要先量 csv2 現在那條路徑實際回傳什麼,
不要重複 JM 的錯誤。

若查證後確定修不了,那 README 必須為 Windows 開一個例外,而不是讓那句保證讀起來四個平台通用。

## JV. never-convert 那道守衛不認識 `.lines`,於是 csv2 自己寫出了它自己讀不了的檔案(2026-08-27 修正,T211a-e)

第 78 回合,一次找到十個,而這一條是其中四個的根源。那道守衛比較的是
`Format.from(path:)` 的結果,而 `.lines` 不是從副檔名來的——於是無副檔名的一端被預設當成
「1 列標頭」。

**零標頭寫進 `.csv`,rc=0,而讀回來少一筆:**

```console
$ printf 'one\ntwo\n' > l
$ csv2 -r -t -i l -o out.csv ; echo rc=$?
rc=0
$ cat out.csv
one
two
$ csv2 -r -i out.csv
two                    ← `one` 被當成標頭吃掉了。靜默，rc=0
```

**一列標頭寫進無副檔名,rc=0,而紀錄數變多:**

```console
$ printf 'k,v\n1,x\n' > h.csv
$ csv2 -r -t -i h.csv -o plain ; echo rc=$?
rc=0
$ csv2 -r --json -i plain | tail -1
{"meta":{"records":2,"matched":0}}      ← 原本是 1 筆；標頭變成了資料
```

**而它拒絕 `.csv2` 時說的數字是錯的:**

```console
$ csv2 -r -t -i l -o y.csv2
csv2: the input has 1 header row(s) and y.csv2 declares 2 ...
                    ^^^^^^^^^^^^^^^ 那個檔案的 headers 是 0，`--json` 自己也這樣說
```

README 描述「手動改名一個檔案」會造成的損害,並說 csv2 自己不會製造出那種東西。**它會。**
這正是它存在所要拒絕的那一類:一次 rc=0 的寫入,產物是這個工具自己讀不了、或讀出不同內容的檔案。

## JW. `-md` 把 CR 算繪成 `<br>`,而 `<br>` 讀回來是 LF——一個位元組被靜默改掉(2026-08-27 修正,T211f-h)

```console
$ printf 'k\n"a\rb"\n' > cr.csv
$ csv2 -r -t --json -i cr.csv | sed -n 2p
{"record":1,"line":2,"fields":{"k":"a\rb"}}          ← 存的是 CR
$ csv2 -r -t -md -i cr.csv
|k|
|---|
|a<br>b|                                              ← 算繪成 <br>
$ csv2 -r -t -md -i cr.csv | ... 讀回來 | od -c
   k  \n   a   \   n   b  \n                          ← 回來的是 LF
```

**README 自己寫下的規則說這不該發生**,而且說了兩次:`-md` 的控制字元「以定位報告的方式跳脫
——TAB 是 `\t`,其餘 0x20 以下與 DEL 是 `\xNN`」(CR 是 0x0D,應該是 `\x0D`),以及「除了對齊之外
沒有別的會遺失」。TAB 與 DEL 遵守那條規則,CR 不遵守。

## JX. 五個守衛沒有涵蓋它們自己描述的情況(2026-08-27 修正,T211i-o)

同一回合。每一條都是「那個守衛存在、而且訊息是對的,只是沒有在這個形狀上觸發」:

```console
$ csv2 -r -t -md -i l            # l 是一個 lines 檔（0 列標頭）
||
||                               ← 一列空標頭與一列不是分隔列的分隔列，rc=0
|one|
                                 而 `-md needs -t: a Markdown table has no shape
                                 without a header row` 這句話正好描述了這個檔案

$ csv2 -r --md-table 2 -i h.csv --headers 1
1,x                              ← rc=0，被安靜地忽略。README 說了兩次「用在不是 .md 的輸入上會被拒絕」

$ csv2 -r -t -i h.csv -o x.md    # CSV 位元組寫進 .md
rc=0                             ← 產物是 csv2 讀不了的 .md。反方向（-md -o x.csv2）有守衛且正確

$ csv2 -delete -col 1 -i l --in-place
rc=0，內容不變                    ← 對一欄的 .csv 是 `would remove all 1 columns`，對 lines 什麼都沒說

$ csv2 -insert 1 zero -i l --in-place
csv2: -insert 1 has 1 fields but the header has 0
                                 ← 位置 2..N 可用，只有 1 不行；而那則訊息指名了一個不存在的標頭
```

**形狀:一條規則只套用到它成立範圍的一部分。** 與 GK、IG/IN、IO、IT、JT 同族——而這一次
是同一天、同一批新程式碼上一次出現五個。共同成因是「這些守衛都以『有標頭』或『副檔名是
.csv/.csv2』為前提寫成」,而 `.lines` 兩者都不是。

## JY. 「沒有副檔名」其實是「任何不是 .csv/.csv2 的副檔名」(2026-08-27 修正,文件)

README 說的是「a file with no suffix is one column」。實作的規則是
`Format.from(path:)` 回傳 nil——也就是**任何**不是 `.csv`／`.csv2` 的副檔名:

```console
$ printf 'k,v\n1,x\n' > data.txt      # 一個真正的 CSV
$ csv2 -r -i data.txt
k,v
1,x                                    ← 被當成一欄讀，rc=0
```

`.txt`、`.list`、`.log` 當成行清單正是這個功能的用途,因此**行為維持**;錯的是那句只講了
「沒有副檔名」的文件,而它同時掩蓋了這個危險:一個叫 `data.txt` 的真 CSV 會被靜默地讀成一欄。
`--headers 1` 仍然是覆蓋手段,而那必須寫在同一段裡。

## JZ. 修 JW 時撞到的:單列標頭的表寫出 `.csv2` 的跳脫,卻被當成 `.csv` 解析(2026-08-27 修正,T211h)

不是第 78 回合找到的,是我在修 JW 時,拿一個「單列標頭、值裡有換行」的 fixture 去驗往返才撞到的。
第 8a 階段的翻譯層一律以 `.csv2` 編碼寫出中介位元組,而讀取層用的是「還原出來的標頭列數所隱含的
格式」——單列標頭是 `.csv`。於是 `.csv2` 的跳脫沒有被解開:

```console
$ printf 'k\n"e\nf"\n' > x.csv          # 一列標頭，值裡有真正的換行
$ csv2 -r -t -md -i x.csv | csv2 讀回來 | od -c
   e   \   n   f                          ← 字面的反斜線加 n，不是換行
```

第 78 回合沒有抓到它,因為它的 `.md` fixture 要嘛是兩列標頭（走 `.csv2`,正確）,要嘛是單列標頭
但值裡沒有特殊字元。**兩個各自正確的選擇,在它們相接的地方不一致**——而那個接縫上沒有測試。

修法:翻譯時的編碼格式,由「還原出來的標頭列數」決定,與讀取層用的是同一個。T211h 釘住它,而它刻意
比對的是 `-get` 從 `.md` 與從原檔取出的**位元組**,不是字串。

## KA. 「新增一欄」既不存在,也不在「不提供」的清單上(2026-08-27 修正,T215a-m)

`-delete -col N` 有記載,而它沒有對應的新增。那不是缺陷——缺陷是**那張表沒有說**。

「不提供」那張表有八列（欄位投影、不分大小寫比對、不讀檔計數、`.csv`／`.csv2` 互轉、
編輯 Markdown 表、安全的並行寫入、以程式分辨拒絕、把搜尋限定在一欄），而「新增一欄」不在其中。
於是一個讀者找不到那個動詞,也找不到「為什麼沒有」或「改用什麼」。

**發現的方式值得記下來。** 使用者問「對新增欄位這件事,有沒有一個正式的回覆？」——而我在前一句話裡
才剛說過「那是 README 對『不提供的功能』一貫的答覆」。我把那張表的**形式**當成了一條具體的**條目**：
表格是真的,那一列是我憑印象編的。**那正是這棵樹一整天在講的形狀,而這次犯的是我。**

與 JQ（「沒有東西能把搜尋限定在一欄」當時也不在表上）、JL（`-log` 那張自稱完整的表漏了第六項）同族：
**一張自稱是「讀者應該最先看到的清單」的表格,漏了一項,會讓人以為自己已經知道全部。**

修法:加上那一列,說出現況與改用什麼。功能做好之後再把它改成「有了」——而那個順序是對的,
不是暫時的權宜。

**兩者都做了,在同一天。** 那一列先被補上(說「沒有任何東西做得到」與替代做法),當天稍晚
`-add-column N NAME [VALUE]` 實作完成,那一列於是從「不提供」的表裡移走,兩份 README 都改。
留下這一條記錄的不是那個功能,是那個發現方式:**我把一張表的「形式」當成了一條具體的「條目」**,
而在同一句話裡把它當成事實引用了出去。功能補上之後,那個錯誤仍然值得留著。

實作階段又有兩件事是測試抓到、審閱沒抓到的,見 plan/plan.md 第 10 階段:寫標頭那一行住在
`-delete -col` 的區塊裡(於是「只加不刪」會寫出 csv2 自己讀不了的檔案,T215b 釘住);以及
T154c／T154e——那個動詞能用,卻不在 `--help` 也不在任何一份 README 裡,是一個沒有人會找到的動詞。

## KB. 同一次執行裡的第二個 `-add-column`,對的是第一個插入「之後」的檔案(2026-08-27 修正,T215n–p)

`--help` 與 README 都寫著同一條批次規則:**All indexes refer to the INPUT and are
applied in one pass.**（所有索引都指向輸入,並在一遍之內套用。）多個 `-add-column`
不遵守它,而且是靜默的。

重現(csv2 0.1.0 (9ddfbd4)):

```console
$ printf 'pkg,ver\n套件,版本\nzlib,1.3\n' > t.csv2
$ csv2 -add-column 2 'a,甲' 'x' -add-column 3 'b,乙' 'y' -i t.csv2 --in-place
$ cat t.csv2
pkg,a,b,ver
套件,甲,乙,版本
zlib,x,y,1.3
```

送達時的檔案是 `pkg`(1)、`ver`(2)。第二個動詞寫的是 `3`,而依批次規則,送達檔案的第 3 個位置
是 `ver` **之後**,因此正確結果應為 `pkg,a,ver,b`。實得 `pkg,a,b,ver`——那個 `3` 被算在
「第一次插入之後」的檔案上,於是它指的是 `ver` **之前**。rc=0,沒有任何訊息。

**這與同一天剛剛拒絕掉的 `-delete -col` + `-add-column` 是同一個形狀,而我只擋了跨動詞的那一半。**
那道拒絕的理由寫的是「兩者都對送達時的檔案編號,因此同一個欄號會依誰先套用而指向兩個不同的欄」;
同一句話原封不動地適用於兩個 `-add-column` 之間,而我沒有想到要往那裡看。**一條規則只被套用到
它成立範圍的一部分**——這棵樹在 2026-08 已經替這個形狀命名過好幾次,這次是同一天、同一個函式、
相隔幾行。

修法不是再加一道拒絕。批次規則已經有答案了,`-insert` 也早就照它運作:每一個索引都對輸入計數。
插入時把「已經插在它前面的那幾個」加回去即可,而越界檢查要對**原本的**寬度做,不是對插到一半的
中間狀態。釘住的測試是 T215n(順序)與 T215o(越界檢查不受前面的插入影響)。

## KC. `-add-column` 在 `.lines` 上寫出一個 csv2 自己會誤讀的檔案(2026-08-27 修正,T215q)

沒有副檔名的檔案是 `.lines`:**一欄**,零列標頭,位元組原樣——逗號在那裡是**資料**,不是分隔符。
對它新增一欄,產生的檔案在寫出去的那一刻有兩欄的意圖,讀回來卻是一欄的事實。

重現(csv2 0.1.0 (57152a0)):

```console
$ printf 'alpha\nbeta\n' > plain
$ csv2 -add-column 1 'x' 'v' -i plain --in-place
$ cat plain
v,alpha
v,beta
$ csv2 -r --json -i plain
{"meta":{"format":"lines","headers":0,"fields":0}}
{"record":1,"line":1,"fields":{"1":"v,alpha"}}      <- 一個欄位,不是兩個
{"record":2,"line":2,"fields":{"1":"v,beta"}}
```

rc=0,沒有任何訊息。**這是 JV 的同一個形狀**——「never-convert 那道守衛不認識 `.lines`,
於是 csv2 自己寫出了它自己讀不了的檔案」——而 JV 是同一天稍早才修好的。那次修的是那道守衛;
這次是一個**新加的動詞**走過了同一個缺口,因為 `.lines` 是第 8 階段才有的形狀,而第 10 階段
在列舉「這個動詞會遇到哪些格式」時只想到 `.csv` 與 `.csv2`。

**一個新格式不會自動被後來的每一個動詞想起來。** 這是這棵樹第二次為 `.lines` 付這筆帳。

**修完之後回頭查了其他四個動詞,而結果讓這條教訓更準確。** `-append`、`-insert`、`-update`
在 `.lines` 上都是對的——那個格式是位元組原樣,因此一列含逗號的字面值寫進去、讀回來都是「一個
含逗號的欄位」,往返一致。而 `-delete -col` 不但是對的,它還有一句**專門為 `.lines` 寫的拒絕**:

```console
$ csv2 -delete -col 1 -i plain --in-place
csv2: -delete -col on plain: a file with no .csv/.csv2 suffix is one column of
lines, and removing its only column would leave nothing.
```

所以不是「沒有人想到 `.lines`」。**刪的那一邊想到了,加的那一邊沒有**——同一個維度、相反方向,
而那句拒絕就寫在原始碼裡,寫 `-add-column` 的時候沒有去讀它。一個新動詞該讀的,是它那個維度上
**既有的反向動詞**;那裡通常已經有人替它想過一遍了。

修法:拒絕。`.lines` 的定義就是一欄,而加一欄會產生一個「副檔名不再描述它」的檔案——那正是
`.csv`／`.csv2` 互轉被拒絕的同一條理由(副檔名宣告格式)。要兩欄,就寫成一個有副檔名的檔案。
釘住的測試是 T215q。

## KD. `--help` 用五個字描述 `--json`,而它自己輸出的兩行 meta 一個字都沒提(2026-08-28 修正,T216a–c)

`--help` 那一行是:

```
  --json             JSON Lines; --json-ascii escapes non-ASCII
```

而它實際輸出的是:

```console
$ csv2 -r --json -i t.csv2
{"meta":{"format":"csv2","headers":2,"fields":2,"header_zh":["套件","版本"]}}
{"record":1,"line":3,"fields":{"pkg":"zlib","ver":"1.3"}}
{"record":2,"line":4,"fields":{"pkg":"lz4","ver":"1.9"}}
{"meta":{"records":2,"matched":0}}
```

**第一行與最後一行都是 meta,而 `--help` 說的是「JSON Lines」。** 一個照著這五個字去寫的
解析器,會把每一行都當成紀錄,然後拿到兩個沒有 `record` 鍵的物件——而它拿到的位置是第一行,
也就是它還沒開始信任自己的輸入之前。

**這不是「文件寫得少」,是文件漏掉了它自己在別處推薦的東西。** README 的「不提供」表裡,
「不讀檔計數(`-count`)」那一列的答案就是**「`records` on the trailing `--json` meta line」**
——README 把那個鍵當成一個正式的替代做法在推薦,而 `--help` 連它存在都沒說。一個只讀 `--help`
的人,拿不到那個答案,也不知道要去找。

README 本身是完整的:第 1660 行起有一整節講這個形狀,包括「為什麼第二列標題必須走 meta 行」
(欄名可以合法重複,而物件裝不下)。**缺的只有 `--help`。** 那使它比「兩邊都沒寫」更難被發現:
任何一次對照 README 的檢查都會通過。

另外一項同樣沒說:**搜尋與讀取的紀錄形狀不同**。`-r --json` 每筆是
`{"record":N,"line":N,"fields":{...}}`;`-contains X --json` 每筆是
`{"record":N,"field":N,"header_en":...,"header_zh":...,"value":...,"line":N}`。
兩種形狀,一個旗標,`--help` 裡沒有任何一句話讓人預期到這件事。

修法:把那一行擴成一段,說出兩行 meta、`records` 是計數的答案、以及兩種紀錄形狀。
釘住它的測試不是「`--help` 裡有沒有 meta 這個字」——那種測試會在文字重寫時失效而不是在行為改變時
失效。T216 改為斷言 **`--help` 提到的每一個 JSON 鍵名,都真的出現在實際輸出裡**,反過來也一樣。

### 那個測試自己也被驗證過,而第一次驗證是失敗的

一個「斷言兩份清單相符」的測試,在兩份清單都是空的時候也會通過。這不是假設——**T216b 第一次
跑就是這樣通過的**:抽取說明段落用了 `head -n -1`,那是 GNU 擴充,macOS 的 head 不收負數,
整條管線給出空字串,而「空集合裡的每一個鍵都被吐出來過」為真。改用 awk 之後才是真的在比。

因此三個案例都用「故意弄壞再看它會不會叫」驗證過。**第一次弄壞沒有被抓到**:把
`{"meta":{"records","matched"}}` 從說明裡拿掉之後,三個案例仍然全過——因為 `records` 在那段
說明裡出現**兩次**,另一處是「`records` 也是不讀完整個檔案來計數的答案」,而它還在。

那次失敗的驗證比成功的那兩次更有用:**要證明一個測試會叫,得挑一個只出現一次的東西去弄壞它。**
改用 `header_en`(全篇只有一處)之後:

```
A：--help 少了 header_en
FAIL  T216a emitted but not in --help: header_en
PASS  T216b

B：--help 多承諾一個從不出現的 skipped
PASS  T216a
FAIL  T216b named in --help but never emitted: skipped
```

兩個方向各自只抓到自己該抓的那一個,沒有互相牽連。

## KE. `-md` 重現不出輸入表的排版,於是一格的編輯重寫了每一列(2026-08-29 修正,T217a-i)

由 Windows 節點回報,對象是經 scoop shim 安裝的 `csv2 0.1.0 (30425be)`——真實使用,不是實驗室
案例。**不是資料遺失,是 diff 雜訊**,而它讓這個功能失去了它主要的用途:編輯一張活在版控文件裡
的表。

在此完整重現。四列的表,改一格(`-update 1:3`):

| 算繪模式 | 變動的 diff 行數 |
|---|---|
| 預設 `-md` | 6 |
| `--pretty` | 6 |
| 一個保留排版的寫出器會給 | 2 |

「沒有第三種模式」是那份報告最有力的一句話:兩種模式都重寫整表,而使用者沒有第三個選項可選。

**`--pretty` 連分隔列也會加寬**(`|---|` → `|------|`),因此它不是比較小的改動;它在第一次接觸
就是整表重寫,即使什麼都沒編輯。而「統一用 `--pretty` 就好」也不成立:只要任何一個值的寬度改變,
它就把每一列重排一次。

修法是 `--md-style preserve|compact|pretty`,**預設 preserve**:值沒有改變的列,以它送進來時的
那一行寫回去。實作只帶著「原始行」走,從不對值做推理——因為值本來就逐位元往返(在被跳脫的 `|`、
backtick 段落與 `**bold**` 上都量過),那才是原本會有危險的那一半。

### 修的過程裡撞到兩件事,兩件都值得留著

**Swift 6 拒絕了可變的全域,而它拒對了。** 第一版把 layout 放在一個全域變數裡,編譯器直接以
`var 'MARKDOWN_LAYOUT' is not concurrency-safe` 擋下。正確的位置是 `InputPlan`——那個 layout
屬於**某一個輸入**,而 `openInput` 正是那個輸入的事實被組起來的地方。編譯器逼出來的設計比原本
那個好。

**放寬「編輯不能輸出 `-md`」那道拒絕,試過並在同一個小時內撤回。** 那道拒絕只是工作的一半:
編輯路徑是透過 `FieldEncoder` 直接寫位元組的,因此守衛一拿掉,那次執行就接受了 `-md`、
**回報成功**、然後把 CSV 寫進一個叫 `.md` 的檔案:

```console
$ csv2 -update 1:3 'FIRST' -md -t -i doc.md -o out.md    # rc=0
$ cat out.md
pkg,ver,note                                              <- CSV,在一個 .md 裡
```

**一道被錯誤答案取代的拒絕,比那道拒絕更糟。** 而它之所以被發現,只是因為有人去看了輸出,
不是去看結束狀態。撤回之後由 T217h 釘住,好讓那次撤回不會在日後被無聲地取消。

要把它做成真的,得給編輯路徑一個 MarkdownEmitter,並決定「一個 `.md` 目的地的索引」是什麼
意思——那是第 11 階段的 2a,後面跟著 `--md-table N --in-place`。**這也是為什麼 `--md-style
preserve` 目前幫不上「編輯」那個情境**:文件記載的兩趟做法,第二趟讀的是一個 `.csv`,沒有任何
排版可以保留。這個缺陷修好的是「往返」那一半;另一半在計畫裡,不在這裡假裝已經完成。

## KF. 一個測試量到的是 `diff` 這支程式,不是 csv2(2026-08-29 修正,T217i)

修 KE 時寫的 T217i,用 `diff | grep -c '^[<>]'` 去數「compact 重寫了幾行」。它在 macOS 給 6、
在 WSL 與 Windows 通過,**在 aarch64 guest 回報 0**:

```
FAIL  T217i compact gave 0 diff lines, the READMEs say 6
```

**0 不是「沒有差異」,是「沒有符合 `^[<>]` 的行」。** `<`／`>` 前綴是 diff 的**傳統**輸出格式,
而 guest 的 diff 不印它們。csv2 在四個平台上的行為完全相同;不同的是那支被我拿來當量尺的程式。

**四個節點裡三個通過,正是那個診斷的證據。** 若這是 csv2 的行為差異,它不會只在 guest 出現而
在另外兩個 Linux 環境(WSL)與 Windows 上都正常。一個只在某個平台失敗的測試,第一個該懷疑的是
「這個測試在那裡量的是不是同一樣東西」。

與 T203e/f 同族——那個案例**在 macOS 上通過是因為 macOS 沒有 `getent`**,於是它運動到的是一條
退路而不是它指名的那個東西。同一個形狀:**測試碰到的是環境,不是被測物。**

修法是不依賴任何外部工具的輸出格式,逐行比對:

```zsh
_t217_a=("${(@f)$(cat "$TMP/t217orig.md")}")
_t217_b=("${(@f)$(cat "$TMP/t217c.md")}")
```

斷言從「6 行 diff」改成「四行裡有三行不同」。**三行才是事實,六是 diff 對它的呈現方式**
(每一行各有舊與新)。分隔列 `|---|---|---|` 剛好就是 compact 會吐出來的那一行,所以它沒有變。
兩份 README 引用的仍是「六行 diff」那個數字,而現在撐著它的測試量的是三行——那個關係寫在測試
的註解裡,好讓下一個讀者不必自己推。

**這一條也許屬於母專案的 `mistakes.md`**(它與 mistakes_prevention skill 的「關口 3:寫過濾器」
同族),但那份紀錄是母專案的,由它自己決定一次發生該歸在哪一條。此處只記 csv2 這一側。

## KG. `--backup` 正好漏掉它最需要保護的追加快路徑(2026-08-30 修正,T224)

第 11 階段留下 `--backup` 的理由，指名的就是 `-append --in-place`：它是唯一直接改原檔、沒有
temp+rename 可以退回的編輯。但 dispatch 只讓 `--dry-run` 離開快路徑，`--backup` 仍走
`runAppendFast`，而那個函式完全沒有建立備份。

重現於 `csv2 0.1.0 (05edec9)`：

```console
$ csv2 -append "$row" -i copy.csv --in-place --backup
$ echo $?
0
$ test -e copy.csv.bak; echo $?
1
```

資料確實被追加，stderr 為空，`.bak` 不存在。這不是「功能少做一點」：那個旗標的整個用途，
就是讓這條沒有原子替換可依靠的路徑能復原。修法必須在所有驗證與 payload 編碼成功之後、第一次
寫入之前複製原檔；T224 釘住快路徑仍被使用、備份逐位元等於追加前內容、追加後內容也正確。

## KH. `-add-column` 對 NAME 的三種無效輸入都以成功姿態收下(2026-08-30 修正,T225a-c)

計畫寫的是：英文標題必填，NAME 以**一筆 CSV 紀錄**承載標頭列。`splitHeaderName` 卻用 `try?`
吞掉解析錯誤，並在失敗時把整個字串當成一個名稱；呼叫端也不檢查解析出的標題是否比檔案的標頭列
更多，或英文標題是否為空。

在一列標頭的 `.csv` 上實測：

```console
$ csv2 -add-column 2 'new,ignored' -i f.csv --in-place
# rc=0；new 被加入，ignored 無聲消失
$ csv2 -add-column 2 '' -i f.csv --in-place
# rc=0；產生一個名稱為空、無法以名稱定址的欄
$ csv2 -add-column 2 '"unterminated' -i f.csv --in-place
# rc=0；無效的 CSV NAME 被改當成字面標題
```

修法：解析函式改為 throwing、要求恰好一筆紀錄、拒絕空英文標題，並拒絕超過輸入標頭列數的名稱；
`.csv2` 的單一英文名稱仍依既定決策警告並把中文列留空。T225a–c 釘住三種拒絕，T215g/h/i/k
守住原有合法形狀。

## KI. `-add-column` 的選填 VALUE 把所有 `-` 開頭值都當成旗標(2026-08-30 修正,T225d/e)

本工具既有規則只拒絕**已知旗標名稱**，負數是合法資料；`needData` 與 T172 也提供 `--` 讓值本身
等於旗標名稱。但 `-add-column` 為了分辨「省略 VALUE」與「下一個旗標」，直接用
`hasPrefix("-")`：

```console
$ csv2 -add-column 2 delta -5 -i f.csv --in-place
csv2: unknown flag -5; run csv2 --help
# rc=1
```

同一個 `-5` 可由 `-update` 正常儲存。修法是只把 KNOWN_FLAGS 中的 token 視為「下一個旗標」，
並讓放在 VALUE 正前方的 `--` 走既有 literal 規則。T225d/e 釘住兩種值。

## KJ. 兩個值來源一起給時，`--value-file` 靜默吃掉 `--value-stdin`(2026-08-30 修正,T226)

驗證只檢查「有沒有任一來源」，沒有檢查兩者互斥。執行端以 `if let valueFile ... else stdin` 選擇，
因此兩個同時出現時檔案無聲勝出、stdin 完全不讀、rc=0。這與 `-i`／`-si` 已經拒絕的理由相同：
兩個來源不能靠程式暗自挑一個。修法是驗證階段拒絕，T226 釘住。

## KK. `--dry-run` 的 log 宣稱完成了一次不存在的原子替換(2026-08-30 修正,T227a/b)

stdout 的預覽正確、輸入也未變，但 `runEdit` 無條件留下成功摘要：

```console
$ csv2 -update 1:2 review-value --dry-run -log d.log -i f.csv
update 1:version: "old" -> "review-value"
$ tail -1 d.log
... INFO  wrote 21 records, 7 fields, atomic rename OK
```

試跑沒有寫出任何紀錄，也沒有 rename。這一行在三個關鍵詞上都不真。修法是試跑記錄
`dry run: N change(s), wrote nothing`，且不得留下一般寫入摘要；T227 釘住兩者。

## KM. `--dry-run` 只預覽 `-update`，其餘編輯全部成功而沉默(2026-08-30 修正,T227c-i)

README 承諾「印出每個變更儲存格」。實作的 `dryRunChanges` 只在 `.update` 分支加入內容；其他
動詞照樣跑完整個編輯流程、因 `emit` 被關掉而不寫檔，最後以 rc=0 與空 stdout 結束：

```console
$ csv2 -delete -cell 1:2 --dry-run -i f.csv       # rc=0, stdout 0 bytes
$ csv2 -delete 1 --dry-run -i f.csv               # rc=0, stdout 0 bytes
$ csv2 -add-column 2 new value --dry-run -i f.csv # rc=0, stdout 0 bytes
$ csv2 -insert 1 "$row" --dry-run -i f.csv        # rc=0, stdout 0 bytes
$ csv2 -append "$row" --dry-run -i f.csv          # rc=0, stdout 0 bytes
```

一個名為「先看會做什麼」的旗標，對大多數動詞回答空字串，比拒絕更糟。完整逐格預覽還牽涉
整欄、整列與轉換的輸出文法；在那套文法定案並實作前，修法先大聲拒絕非 `-update`／
`-update-where` 的動詞與保護轉換，絕不再回傳一個看似「沒有變更」的成功。T227c–g 釘住；
沒有任何編輯動詞的 `--dry-run` 也會拒絕，不會沾在一次普通讀取上被忽略。T227c–i 釘住；擴充成
完整預覽仍留在第 11 階段，不把這次拒絕寫成已完成。

## KL. Markdown preserve 用「值」當單值 dictionary key，重複列無法原樣往返(2026-08-30 修正,T228)

T217a 的 fixture 每列值都不同。兩筆值相同、排版不同時，後一筆覆蓋前一筆的原始行：

```markdown
| name | status |
|---|---|
| same | open |
|same|open|
```

`csv2 -r -t -md` 的輸出把兩筆都寫成 `|same|open|`，所以「沒被編輯的表逐位元往返」不成立。
此外 key 以 NUL 串接儲存格，註解說 NUL 不可能在 UTF-8 Markdown 中；UTF-8 與 Swift String
都容許 NUL，而且 T159e 已明確把 NUL 定為資料。不同欄位陣列因此可以撞成同一個 key，最壞會把
另一列的原文寫回，而不只是排版漂移。

修法以 `[String]` 本身作為 Hashable key，並為每組相同值保留一個依出現順序消耗的原始行佇列；
不再自行發明分隔字元。單靠佇列仍不足以處理編輯：刪掉兩筆相同列中的第一筆，會把第一筆排版
錯套給真正存活的第二筆；把第一筆 update 成與第二筆相同也一樣。因此編輯路徑另以輸入列身分
套用批次 insert／delete／append，只有「同一筆且值沒變」才拿回它自己的原始行。這也補上原本
`-o` 編輯完全繞過 preserve、把整表 compact 的缺口。T228a 釘住重複列逐位元往返，T228b 釘住
含 NUL 的不同欄位不碰撞，T228c–e 釘住另存新檔與就地刪除都保留正確的那一次。

## KN. symlink 輸入的 `.bak` 是另一個指向被修改目標的 symlink(2026-08-30 修正,T229)

`makeInPlaceBackup` 對使用者輸入路徑直接呼叫 `FileManager.copyItem`。輸入是 symlink 時，複製的是
連結而非它當下指向的內容；接著 `--in-place` 正確地修改目標，但 `.bak` 也指著同一個目標，
所以「備份」跟著一起變了。Windows 實測：

```console
$ csv2 -update 1:2 changed -i link.csv --in-place --backup
$ test -L link.csv.bak; echo $?
0
```

這與 `-o`／`--in-place` 早已定案的 symlink 規則是同一件事：寫入要落到目標，備份則要保存寫入前
的**內容**。修法是先解析來源 symlink，再把目標複製成旁邊的一個普通備份檔；T229 驗證 `.bak`
不是 symlink、逐位元等於原內容，而且原 symlink 仍保留並指向已編輯的目標。

## KO. 限定列搜尋在 `-head` 提早停止後謊報檔案長度(2026-08-31 修正,T223h)

遠端加入限定搜尋後，`--search-row 9 -head 1` 只讀第一筆便停止，接著把「只讀到 1 筆」當成
「檔案只有 1 筆」：對一份確實有 10 筆的檔案回報 `the file has only 1 records`。資料沒有寫壞，
但拒絕理由是可被下一條指令直接推翻的錯誤事實。

修法是在讀檔前交叉檢查 cell／row scope 與 `-head`／`-mid` 的選取範圍；scope 落在選取外就
直接指出兩者衝突，不為了驗證一句錯誤訊息而破壞 `-head`／`-mid` 提早停止的效能承諾。T223h
以一份確實含該紀錄的 fixture 釘住這條拒絕。

## KP. 帶 `#` 註解的 CSV 被拒絕,而拒絕訊息說的是欄數(2026-09-01 修正,T230a-c)

很多工具產生的 CSV 在開頭帶一行 `# ...`。csv2 讀不了它們——**那是對的**,而問題在別處。

重現(csv2 0.1.0 (394f8db)):

```console
$ printf '# this is a comment\nk,v\na,b\n' > c.csv
$ csv2 -r -i c.csv
csv2: record 1 (line 2) has 2 fields but the header has 1; csv2 will not pad or
truncate to fit                                                          rc=1

$ printf 'k,v\n# mid comment\na,b\n' > m.csv
$ csv2 -r -i m.csv
csv2: record 1 (line 2) has 1 fields but the header has 2                rc=1

$ printf '# c\nk,v\n甲,乙\na,b\n' > c.csv2
$ csv2 -r -i c.csv2
csv2: c.csv2: header row 0a has 1 fields, row 0b has 2                   rc=1
```

沒有副檔名的檔案(`lines`)照常讀得出來,因為那裡每一行就是一欄,`#` 是資料。

**行為本身是正確的,而且不該改。** RFC 4180 沒有註解語法;`#` 在 CSV 裡是資料,而一個叫 `#id`
的欄位是完全合法的。要 csv2 跳過它們,就是要它去猜哪一行是資料、哪一行不是——那正是這個工具
存在所要拒絕的事。

**缺的有三樣,而第三樣最要緊:**

1. **兩份 README 一個字都沒提。** 「不提供」那張表上沒有這一列。與 KA 同型:一個讀者會遇到的
   情境,既找不到說明、找不到理由,也找不到替代做法。
2. **沒有任何測試釘住它。** 這個行為只存在於「它剛好那樣運作」,沒有東西保證它明天還一樣。
3. **拒絕訊息說的是欄數,而使用者的問題是註解。** 看到「record 1 (line 2) has 2 fields but the
   header has 1」的人,不會想到那是因為第 1 行是他自己寫的註解。訊息是對的,但它描述的是症狀
   的最後一站,不是入口。

修法:README 加上那一列(含替代做法),加測試釘住三種形狀,並在**已經要拒絕**的路徑上多說一句
——當涉及的那一行以 `#` 開頭時,指出「csv2 沒有註解語法,在 CSV 裡那是資料」。多說一句不改變
任何成功或失敗的判定,只是把使用者從症狀帶到原因。

**兩處都要改,而第二處才是常見的那個。** 檔案中段的註解會變成一筆「1 欄的資料列」,由
`checkFieldCount` 攔下;而**開頭**的註解會變成**標頭**,於是不符會被回報在一堆本身完全正確的
資料列上——訊息描述的是離原因兩步之遙的症狀。後者排在欄數比較之前檢查。

`#id` 是合法欄名這件事由 T230b 釘住:那是「把『認出』變成『跳過』就會弄壞真實檔案」的那一項,
也是這則訊息自己做出的宣稱。T230c 釘住訊息提供的出路真的可行——一個行不通的建議比沒有建議更糟。

## KQ. 「測試套件跑超過 600 秒」被歸因於 CPU 競爭,而那是錯的(2026-09-01 更正)

2026-08-29 的 commit `8fdeede` 在訊息裡寫下:

> 這次改動之後,整份測試跑超過 600 秒被我終止。**那不是這次改動造成的**——那段邏輯單獨跑是
> 瞬間完成的……最可能的原因是與當時還在跑的 guest VM 競爭 CPU。

**那個歸因是錯的。** 2026-09-01 同一件事再次發生,而當時**沒有任何 VM 在跑**。查下去:

```console
$ ps aux | grep swift
35.7%CPU (swift-frontend)
28.6%CPU (swift-frontend)
 6.5%CPU (swift-frontend)
$ tail -1 test/test_csv2.log
--- T212: the library surface / T212：library 表面 ---
```

**T212 會建置一個獨立 module、一個外部客戶端,以及一份 SwiftPM 套件**——三次 swiftc 編譯。
它本來就要花好幾分鐘,而 600 秒的逾時就落在那裡。兩次都是同一個原因,與 CPU 競爭無關,
也與當時那次改動無關。

**這一條記的不是那個延遲,是那個歸因。** 一個「聽起來合理、而且沒有被驗證」的原因,寫進 commit
message 之後就成了紀錄的一部分;下一個讀到它的人會相信它,並在同樣的症狀出現時去找一個不存在的
VM。當時要做的只有一件事——`ps` 一次——而我沒有做,因為那個解釋已經夠順了。

順帶記下這次查的過程,因為它一開始也走錯了:第一眼看到的是一個 `ugrep -G` 佔 0% CPU,
看起來完全像是「某個 grep 在等 stdin」。它其實是**另一個專案**的 benchmark 留下的行程
(它在找 `BENCH_DONE|LZ4BENCH_FAILED`)。**在同一台機器上,`ps` 看到的東西不一定屬於你正在查的
那件事。** 是 `tail test_csv2.log` 指出了真正的位置。

## KR. 在測試執行「期間」修改測試檔,結果就不可信了——而它是靜默的(2026-09-01)

zsh 是**邊讀邊執行**一個腳本的,不是先整份讀進記憶體。因此在一份跑了十幾分鐘的測試執行到一半時
去修改它,後半段執行的是新的內容,而前半段執行的是舊的。**沒有任何東西會說出這件事。**

實際發生:2026-09-01 啟動一次重跑(為了確認 T131f 的失敗是不是偶發),然後在它跑的期間把 T232
加進同一個檔案。那次執行回報的通過數,**比它啟動時這個檔案裡的案例數多了兩個**——而多出來的正是 T232 的那兩個
案例。它跑到後段時,讀到的是已經被改過的檔案。

(這裡原本貼了那一行完整的統計。**T69a 抓到了它**,而那是我同一天稍早才替別人修好的同一件事
——`known-defects.md` 引用一個 PASS 數量,而那種數字每加一個測試就過期一次。**在一條講「不要
寫下會過期的數字」的紀錄旁邊寫下一個會過期的數字**,大概是這件事最好的示範。差值「兩個」不會
過期,而它本來就是這裡唯一要緊的東西。)

**危險的不是那 2 個,是那個結論。** 那次重跑的目的是回答「T131f 是不是偶發失敗」,而它回報了
0 FAIL。如果就這樣採信,結論會是「偶發,不用管」——但那次執行的內容根本不是啟動時的那份測試,
它對 T131f 說的話沒有證據力。**一個為了回答某個問題而跑的測試,若它的輸入在中途變了,它回答的
就不是那個問題。**

規則:**測試在跑的時候,不要碰它跑的那些檔案。** 要改就等它結束,或先複製一份去改。這與
「兩個 session 寫同一批檔案」是同一個並行缺口,只是另一半是我自己。

### 那道守衛的限界:它只看測試檔自己

2026-09-01 加上的守衛(size+mtime,見上)只為 `test/test_csv2.zsh` 蓋章。而這份測試**還會讀**
別的檔案:T58 與 T117 讀兩份 README 的錯誤訊息與案例引用,T232 執行 README 裡的每一道範例,
T154e 檢查旗標是否出現在兩份 README 裡。

**在同一天,守衛加上去之後,我又在一次執行的中途改了兩份 README。** 守衛什麼也沒說——它看的
檔案沒有變。而那一輪對「T58／T117／T232 有沒有通過」所說的話,與 KR 本身描述的情形一樣不可信。

沒有把守衛擴大到那些檔案,是因為它們的清單會隨測試增加而變,而一份寫死在守衛裡的清單會與它要
保護的東西反向漂移——那正是這棵樹已經為「缺陷清單放在指令檔裡」付過的帳。**這裡記下限界,
做法仍然是那一條規則:測試在跑的時候,不要碰它讀的任何東西。**

### 同一條規則的第三面:不要同時跑兩次

測試以 `exec > >(tee "$LOG")` 寫進一個**固定路徑**的 log。兩次並行執行會有兩個 `tee` 同時寫它,
而較短的那一次寫完後,較長那一次的尾巴仍然留在檔案裡。

2026-09-02 就是這樣:log 檔裡出現**兩個摘要行**,中間夾著一小段亂碼(`��的檔案`),看起來像是
「同一份 log 記錄了兩次執行」。我據此推論「兩次執行的 PASS 數相同,而移除了兩個案例」——一個
不成立的推論,花了十分鐘才追到它的來源不是測試而是我的執行方式。

**測試結果本身不受影響**(每次用自己的 `mktemp -d`),受影響的只有那個共用的 log 檔。判定成敗時
讀 `run_checked.zsh` 的 stdout 而不是 log 檔,就不會踩到;但只要並行跑過,那個 log 就不能拿來
比對歷史。

## KS. T131f 把「沒測到」回報成「測到了壞事」(2026-09-01,兩次失敗才看出來)

2026-09-01 兩次完整執行各有一個失敗,訊號不同:

```
FAIL  T131f a temp file survived: ALRM(no-temp-to-lose) / 這些訊號之後暫存檔還在
FAIL  T131f a temp file survived: PIPE(no-temp-to-lose) / 這些訊號之後暫存檔還在
```

那句話說的是「暫存檔還在」,而 `no-temp-to-lose` 這個標記的意思**正好相反**。讀那段迴圈:

```zsh
sleep 1
[[ -z $(print -r -- "$TMP"/.t131_out.csv.csv2tmp.*(N)) ]] && \
    { _t131_leaks="$_t131_leaks $_t131_sig(no-temp-to-lose)"; kill -TERM $_t131_pid; continue }
```

它在說:等了一秒,**暫存檔還沒被建立出來**,因此這一輪沒有東西可以拿來測「訊號會不會讓它殘留」。
那是一個「沒測到」,而它被放進 `_t131_leaks`——也就是「洩漏清單」——於是最後由那句
「a temp file survived」印出來。

**兩種完全相反的情況共用同一句話:一個是「暫存檔殘留了」(真的缺陷),一個是「暫存檔還沒出現」
(什麼都沒測到)。** 看到那個 FAIL 的人會去查一個不存在的殘留;我自己就差一步。

真正發生的事是時序:那一秒不夠。這兩次失敗都出現在同一天,而那天 T212 正在用三個
`swift-frontend` 編譯 SwiftPM——機器忙的時候,csv2 的啟動加上讀到「足以建立暫存檔」的地方,
會超過一秒。

**這一條記的是那句話,不是那個時序。** 一個把「我沒測到」說成「我測到了壞事」的測試,比一個
安靜跳過的測試更糟:它會派人去修一個不存在的東西,而真正沒被覆蓋的那個訊號,仍然沒有被覆蓋。
這與 mistakes.md 第 1 條同族——測試回報的東西,不是它實際遇到的東西。

修法有兩半:把「沒測到」與「洩漏」分成兩個清單,各自用自己的話回報;以及把固定的 `sleep 1` 換成
「輪詢到出現為止,最多 N 秒」,好讓忙碌的機器不會把它變成一次假的失敗。

## KT. stdout 上的「訊息」在 Windows 是 CRLF,而同一支程式的資料是 LF(2026-09-01,T232 抓到)

第 11 階段的決定連同一條貫穿約束一起給出:**輸出永遠以 LF 作為行尾。** `--dry-run` 是那一階段
加的功能,而它違反了同一階段的約束。

在 Windows 節點上實測(`csv2 0.1.0 (3eca4da)`):

```console
$ csv2 -update 1:version '1.3.2' --dry-run -i pkgs.csv2 --in-place | od -c
...   "   1   .   3   .   2   "  \r  \n        <- CRLF
$ csv2 -r -i pkgs.csv2 | od -c
...   B   S   D  \n                            <- LF
```

**同一支程式、同一個 stdout、兩種行尾。** 不只 `--dry-run`:

| 路徑 | Windows 上的行尾 | 用什麼寫 |
|---|---|---|
| 資料(`-r`、`-get`、`-md`…) | `\n` | `ByteSink` → `writeAll` |
| `--dry-run` | `\r\n` | Swift 的 `print()` |
| `--version` | `\r\n` | `print()` |
| `--help` | `\r\n` | `print()` |
| 錯誤訊息(stderr) | `\n` | `Platform.writeStderr` → `writeAll` |

原因是 `print()` 走 CRT 的**文字模式** stdout,而那在 Windows 上會把 `\n` 換成 `\r\n`。
資料路徑與 stderr 都用 `writeAll` 直接寫位元組,不經過那層轉換。

**為什麼到現在才被發現。** 這棵樹的跨平台測試比對的是**資料**路徑的位元組(T47 逐一 sha256)、
以及 stderr 上的訊息文字;沒有任何一個測試比對過 **stdout 上的訊息**的位元組。T232 是第一個
——它把 README 範例的預期輸出拿去和實際輸出比,而 `--dry-run` 那一道正好在裡面。

**它在四個平台的第一次執行就抓到了。** macOS、guest、WSL 三個通過,Windows 兩份 README 各一道
不符,而印出來的 want 與 got **看起來完全相同**——差異是不可見的那一個位元組。

修法:那三條路徑改用與資料相同的位元組寫出,不要用 `print()`。

## KU. 無後綴檔案裡的 Markdown 分隔列被拒,而同一張表的其他列是資料(2026-09-01,使用者回報)

使用者回報:「csv2 改不了 .md。它認出 Markdown 分隔列就拒絕,連無後綴的複本也拒。」
兩半的性質不同,**前一半是設計,後一半是缺陷。**

### `.md` 逐行編輯被拒 —— 不是缺陷

```console
$ csv2 -r -i doc.md
csv2: doc.md line 1 is not a table row: without --md-table, csv2 reads a .md
that IS a table, not a document with a table in it. Pass --md-table N ...
```

`.md` 的模型是**一張表**,不是一份逐行的文件。那道拒絕指名了 `--md-table N`。這是邊界,不是缺口。

### 無後綴複本也被拒 —— 是缺陷

```console
$ printf '|---|---|\n' > sep          # 沒有副檔名 = .lines
$ csv2 -r -i sep
csv2: record 1 (line 1) is a Markdown separator row in a file with one column,
so this is -md output rather than CSV                                    rc=1
```

`.lines` 的承諾是:**一欄、零列標頭、位元組原樣。** 在那個格式裡沒有結構可言,一行就是一行。
而這道守衛為「某一種長相的行」破了例。

**同一份檔案裡的不一致,用同一張表就能看出來:**

| 無後綴檔案裡的那一行 | csv2 |
|---|---|
| `# comment` | 資料 |
| `{"json":1}` | 資料 |
| `<?xml?>` | 資料 |
| `\| a \| b \|`（Markdown 的**表格列**） | 資料 |
| `\|---\|---\|`（Markdown 的**分隔列**） | **拒絕** |

**同一張 Markdown 表,只有分隔列被拒,它上下的每一列都是資料。**

原因在 `Core.swift` 的 `endRecord()`:

```swift
if r.count == 1 && looksLikeMarkdownSeparator(r.fields[0].value) {
```

**沒有檢查格式。** 而 `.lines` 的定義就是一欄,因此 `r.count == 1` 在那裡**永遠成立**——那道
本來針對「一個宣告自己是 CSV、卻只有一欄又長得像 md 的檔案」的守衛,在 `.lines` 上變成無條件的。

**那道守衛在 `.csv`／`.csv2` 上是對的,應該留著:** 一個副檔名宣告了 CSV 結構的檔案,裡面出現
分隔列,確實可疑。但 `.lines` 沒有宣告任何結構,那裡沒有歧義可言。

**它在 `.lines` 上保護的是一個不存在的危險。** 那則訊息說「這是 -md 的輸出而不是 CSV」——可是
用 `.lines` 去讀一份 `-md` 的輸出,得到的正是「每一行一個欄位」,那就是 `.lines` 的正確語意,
沒有任何東西被誤讀。

**代價是真實的,而且是使用者撞到的那一個:任何含 Markdown 表的純文字檔,都不能用 csv2 逐行處理。**
這與 KP 的處置正好相反——那裡的結論是「`#` 在 `.lines` 裡是資料」,而這裡對 `|---|` 做了相反的事。

兩份 README 對這個行為一個字都沒有(各 0 處提及)。

修法:那道守衛加上格式條件,只在 `.csv`／`.csv2` 觸發。

## KV. `--prefix DIR` 裝進 `DIR` 而不是 `DIR/bin`,而同一個函式裡就有正確的用法(2026-09-02)

Unix 的慣例是 `--prefix /usr/local` 表示裝到 `/usr/local/bin`。install.zsh 把它當成「目標目錄」:

```console
$ ./install.zsh --prefix /usr/local --dry-run
  to      : /usr/local/csv2
  DRY  cp -f .../release/csv2 /usr/local/csv2
```

`/usr/local/csv2` **不在任何 PATH 上**。而接下來那一步讓它更糟:

```
  DRY  ask a fresh shell whether it runs /usr/local/csv2, and add a PATH line if not
```

一個照慣例寫下 `--prefix /usr/local` 的人,會得到一個放錯地方的執行檔,**外加一行被寫進他 rc 檔
的 PATH**——一個誤解因此被固化成設定。

**同一個函式裡就有正確的用法,相隔六行:**

```zsh
target_dir() {
    if [[ -n $PREFIX ]]; then
        print -r -- $PREFIX      # ← 旗標:直接當目錄
        return
    fi
    if p=$(brew --prefix 2>/dev/null) && [[ -d $p/bin ]]; then
        print -r -- $p/bin       # ← brew 的 prefix:加上 /bin
```

`brew --prefix` 回傳 `/opt/homebrew`,而這段程式碼**正確地**替它補上 `/bin`。也就是說,這個檔案
知道那個慣例、依它處理外來的值,卻在自己的旗標上採用了相反的意思。

修法:`--prefix DIR` 改為裝到 `DIR/bin`(與同檔案裡對 brew 的處理一致),另外新增 `--dir DIR`
表示「就用這個目錄」——也就是舊的行為,換一個名副其實的名字。兩者同時給是拒絕。

### 修它的時候弄壞了六個既有案例,而證據是我自己截掉的

改完 `--prefix` 的語意之後,T203a/c/d/e/g/i 六個案例失敗:它們用 `--prefix <暫存目錄>` 安裝,
而測試檢查的是 `<暫存目錄>/csv2`——現在那裡是 `<暫存目錄>/bin/csv2` 了。修法是把那五處呼叫改成
`--dir`,因為它們要的本來就是「就這個目錄」。

**動手之前我查過既有用法,而我把證據截掉了:**

```sh
grep -rn -- '--prefix' . --include='*.zsh' --include='*.md' | head -5
```

`test/test_csv2.zsh` 裡有 **14 處** `--prefix`,而 `| head -5` 讓輸出停在 README 與 install.zsh
——那五行看起來像是全部。於是我在「已經查過、沒有其他呼叫端」的認知下改了語意。

這是 mistakes.md 第 2 條的第三次:**證據就在輸出裡,而我沒有讀它。** 前兩次是「查了沒看」,
這一次是「查了,然後親手把它截斷」——`head` 的存在理由是讓輸出好讀,而它同時讓「還有多少沒顯示」
變得看不見。`grep -c` 先數一次,只要一個指令,而它回答的正是「有沒有被截斷」這個問題。

發現的經過值得記:它是在回答「怎麼讓非登入 shell 也找得到 csv2」時撞到的。答案是裝到
`/usr/local/bin`(那在乾淨的非登入 PATH 裡,而 `/opt/homebrew/bin` 不在),而我第一次寫的正是
`--prefix /usr/local`——照慣例。dry-run 印出 `/usr/local/csv2` 才看見。**如果那次沒有先 dry-run,
它會裝到一個不在 PATH 的地方,然後「成功」地在 rc 檔裡加一行去遷就它。**

## KW. 2026-08-25 修過的那個「位元組相等」問法,同一個檔案裡還有第二處(2026-09-02,T203 抓到)

install.zsh 第 535 行附近有一段寫得很清楚的註解:

> Same FILE, not same bytes. A hash comparison here matched
> /opt/homebrew/bin/csv2 against an install into a temp prefix -- a different
> file at a different path with identical contents, because both were the same
> build -- and concluded that this shell already ran the new install, so no rc
> file was written and the temp prefix stayed unreachable. **Byte equality is
> the right question for "will the shell run this program" and the wrong one
> for "is this the copy I just placed".**

那次的修法是改用 `-ef`(同一個 inode)。**而同一個檔案裡還有一處問同樣的錯問題,相隔約二十行:**

```zsh
resolves_to_dest() {
    in_user_shell 'command -v csv2' || return 1
    RESOLVED=$PROBE_OUT; REACH=$PROBE_KIND
    TARGET=$(resolved_target $RESOLVED)
    [[ "$(sum_of "$TARGET")" == "$(sum_of "$DEST")" ]]     # ← 位元組相等
}
```

### 為什麼到今天才被觸發

觸發條件是「乾淨的預設 PATH 上,有一份與剛裝的那個**位元組相同**的 csv2」。

在 2026-09-02 之前,這台機器的 csv2 裝在 `/opt/homebrew/bin`——而那**不在**乾淨的非登入 PATH 裡
(它是 `path_helper` 從 `/etc/zprofile` 加的,只在登入 shell 執行)。探測用 `env -i`,所以它看不到
那一份,條件從未成立。

今天為了讓「經 ssh 的腳本」也找得到 csv2,它被改裝到 `/usr/local/bin`——**那在乾淨的預設 PATH
裡**。於是任何一次「裝到別處」的安裝(T203 全部都是,它們裝進暫存目錄),都會在探測時找到
`/usr/local/bin/csv2`,位元組相同,被當成「就是剛裝的那個」,回報:

```
verified: a fresh zsh runs /usr/local/bin/csv2, and it is the file just installed
  reachable from: every shell, scripts over ssh included
```

**兩句話都是假的**:那不是剛裝的那個檔案,而「every shell 都找得到」講的是別人。rc 檔因此沒有被
寫,那個暫存目錄仍然叫不出來——與 2026-08-25 記下的症狀一字不差。

### 這是既有缺陷,不是今天的改動造成的

今天改的是 `--prefix` 的語意(KV)與安裝位置。兩者都沒有碰到這個比較。**改變的是環境,而環境的
改變讓一個一直都在的缺陷變得可觸發。** T203a/c/d/e/g/i 六個案例正確地報告了它——尤其 T203i,
它的名字就是「an identical copy on PATH was taken for the installed file」,那個案例存在的理由
正是這件事。

**這棵樹熟悉的形狀:一條規則只被套用到它成立範圍的一部分。** KB 是同一個(那次是「批次規則只擋了
跨動詞的一半」),而這一次連「該怎麼問」都已經被寫在同一個檔案的註解裡了。

修法:`resolves_to_dest` 改用 `-ef`,與二十行下方那段一致。

## KX. 逐行格式裡插不進一個空行,而同一個檔案讀得進空行、也改得出空行(2026-09-02,使用者回報)

使用者在編輯散文 `.md` 時撞到:一份散文文件充滿空行(段落分隔),而 `-insert` 放不進去。

```console
$ printf 'para one\n\npara two\n' > doc      # 沒有副檔名 = lines
$ csv2 -insert 2 '' -i doc --in-place
csv2: -insert 2: empty row                                               rc=1
$ csv2 -append '' -i doc --in-place
csv2: -append: empty row                                                 rc=1
```

**而同一個檔案、同一個格式,另外兩件事是允許的:**

```console
$ csv2 -r -i doc | od -c
0000000   p a r a   o n e \n \n p a r a   t w o \n     <- 空行讀得進來
$ csv2 -update 1:1 '' -i doc --in-place                     <- 改成空的：rc=0
```

**讀得進來、改得成空的,卻插不進去。** 那是 csv2 內部的矛盾,而不是一條規則。

原因在 `src/Ops.swift` 的 `parseRowLiteral`:那道拒絕**不是刻意寫下的規則**,而是 parser 對空
輸入不產生任何紀錄的自然結果——

```swift
try parser.feed([UInt8](text.utf8))
try parser.finish()
guard var r = out else { throw fault("\(what): empty row", ...) }
```

`out` 是 nil,於是 throw。那個訊息把「解析器沒有吐出東西」講成了「空的一列」,而在 `.lines` 裡,
**一行什麼都沒有就是一筆紀錄——一個空欄位**。

**這是同一個形狀的第三次。** KC 是 `-add-column` 對 `.lines`;KU 是 Markdown 分隔列對 `.lines`;
這是第三個:**CSV 的規則被套用到一個從未自稱是 CSV 的檔案上。** 前兩次的結論都寫在同一句話裡
——「在一個從未宣稱任何結構的檔案裡,那就是資料」——而這一次連 csv2 自己都已經同意了兩次
(讀取與 `-update`),只有 `-insert`／`-append` 還沒有。

對 `.csv`／`.csv2` 那道拒絕要留著:那裡的空字串不是「空列」,而是「一筆有一個空欄位的紀錄」,
與檔案宣告的欄數對不上——T159a/b 釘的正是這件事。

修法:`parseRowLiteral` 在 `format == .lines` 時,把空字串解析成「單一空欄位的紀錄」,而不是拋出。

**釘住它的測試：T237a–d。** T237a／b 證明無後綴檔的 `-insert`／`-append` 放得進一個真正的
空行，T237c 對一份以 `--headers 0` 讀的散文 `.md` 做同一件事，T237d 證明 `.csv` 與 `.csv2`
仍然拒絕。

T237d 自己先失敗了四次，而程式四次都是對的：它把 fixture 複製到一個叫 `t237w` 的暫存檔，
**弄丟了副檔名**——而副檔名正是這裡被測的整個機制。詳見 [`mistakes.md`](../mistakes.md) 第 1 條
第七次發生。

Pinned by T237a-d. T237d itself failed four times while the program was right every
time: its scratch copy was named `t237w`, dropping the suffix -- and the suffix is the
entire mechanism under test.

---

## KY. `cmd.exe /c` 被 MSYS 改寫，批次檔沒有執行，而 rc=0（2026-09-03，Windows 節點回報）

從 mac 端請 Windows 節點建置時，第一次「建置」的 log 只有 Windows 的橫幅、退出碼是 0，而
**二進位檔一個位元組都沒有變**。

這比這棵樹先前記過的「建置失敗、節點保留先前的二進位檔」更難察覺：那一種至少留下一則錯誤
訊息，而這一種**連錯誤都沒有**。之後的每一個測試都在回報一個從未被造出來的程式，而它們全部
通過——因為它們測的是上一次的建置。

成因：MSYS 會改寫看起來像路徑的引數，`/c` 被當成一個路徑處理掉了。

正確的叫法（兩處都必要）：

```
cmd.exe //c "<批次檔的絕對路徑>"
```

### 更正（同日稍晚）：這棵樹的 dispatcher 早就擋掉了，而我叫節點繞過它

`compile_csv2.zsh` 的 Windows 分支寫的是：

```zsh
MSYS2_ARG_CONV_EXCL='*' cmd.exe /d /c '.\compile_csv2_win.bat' "$@"
exit $?
```

`MSYS2_ARG_CONV_EXCL='*'` 防的正是 `/c` 被改寫；`.\` 前綴是 2026-08-19 付過代價寫上去的
（cmd 不搜尋工作目錄）；`exit $?` 把退出碼傳回來。**兩個陷阱都已經被擋掉。**

**而這次無效建置的成因，是 macOS session（我）在請求裡叫節點跑 `compile_csv2_win.bat`，
繞過了那個 dispatcher。** 因此 KY 的一半不是「這棵樹缺一道守衛」，是**一個錯的指示**。

修法因此是文件而不是程式：`AGENTS.md` 現在寫明 Windows 上的建置指令是 `./compile_csv2.zsh`，
並說明為什麼不要自己叫批次檔。

Correction, later the same day: the dispatcher's Windows branch already carries both guards.
The no-op build happened because the macOS session asked the node to run the batch file
directly, stepping around it. Half of KY is a wrong instruction, not a missing guard, and the
fix is documentation: AGENTS.md now says to build with ./compile_csv2.zsh.

### 已結案（2026-09-03，節點確認）

節點回報了兩件事，兩件都確認了上面的更正：

1. **它當時打的是 `cmd.exe /c compile_csv2_win.bat`** —— 照 macOS session 第一封信直接叫批次檔，
   繞過了 dispatcher。
2. **`STALE BINARY` 沒有印出來，因為它根本沒有跑測試。** 它是在建置前後比對指紋
   （`cca40f42ed23` 兩次相同）當場攔下的。

而它接著**刻意重現**了那道守衛：把 `CSV2` 指向 8/26 的舊二進位檔，守衛確實會咬，並列出 11 個
較新的原始檔。

**所以那道守衛是好的，KY 從頭到尾都不是一個程式缺陷。** 它是一個錯的指示，加上一個沒有被走到的
檢查。這一條保留在這裡的價值只剩兩件：`cmd.exe //c` 那個 MSYS 事實，以及「叫人繞過已經知道怎麼做
的東西」這個形狀本身。

Closed 2026-09-03. The node confirmed it ran `cmd.exe /c compile_csv2_win.bat` -- the macOS
session's instruction, stepping around the dispatcher -- and that STALE BINARY never printed
because no tests were run: it caught the no-op build by comparing the binary's fingerprint
before and after. It then reproduced the guard deliberately, pointing CSV2 at an August 26
binary, and the guard fired and listed 11 newer sources. The guard is sound; KY was never a
program defect.

`//c` 讓 MSYS 不去改寫它；**絕對路徑**是因為 cmd 從 MSYS 啟動時工作目錄與呼叫端不同，相對
路徑會找不到那個批次檔——而找不到時它一樣安靜。

**防範不是「記得寫對」，是讓沒發生的建置說不出「我做完了」——而那道守衛已經存在。**
這套測試在開頭（`test_csv2.zsh`，`STALE BINARY` 那一段）就會比對：任何一個 `src/*.swift`
比 `$CSV2` 新，就 `exit 1`。它是 2026-08-22 由**同一台 Windows 節點**逼出來的，那次是建置
失敗、節點保留舊二進位檔、拿新測試去跑它。

因此這一條還缺一個答案：**這次那道守衛有沒有觸發？** 症狀（原始碼被拉新、二進位檔沒動）
正是它設計要攔的形狀。已向該節點問過，尚未回覆。

- 若**有**觸發，那它做對了，這一條要記的只是「`cmd.exe /c` 的正確叫法」，不需要新守衛。
- 若**沒有**觸發，那才是真正的缺陷所在，要找的是它為什麼沒攔到（`$CSV2` 指向別處？
  `.exe` 讓 `-nt` 的比較對象不存在？），而不是再加一道同樣的檢查。

**在那個答案回來之前，不要為這一條加新守衛。** 加一道與既有守衛重複的檢查，會讓下一個
讀者以為那是必要的，而真正的缺口仍在原地。

MSYS rewrites `/c` into a path, so the batch file never runs; exit status is 0, the log
carries only the banner, and the binary is byte-identical. Every test afterwards reports on
a program that was never made, and they all pass, because they are testing the previous
build. Correct form: `cmd.exe //c "<absolute path>"` -- `//c` escapes the rewrite, and the
absolute path is needed because cmd started from MSYS has a different working directory.
The guard against this already exists -- the suite's STALE BINARY check refuses to run when
any src/*.swift is newer than $CSV2, added on 2026-08-22 after this same node kept an old
binary through a failed build. Whether it fired this time is still unanswered, and no new
guard should be added until it is: a duplicate check would teach the next reader it was
needed while the real gap stayed where it was.

---

## KZ. `zsh -f` 讓三個案例變紅，而它們沒有一個說得出原因（2026-09-03，Windows 節點回報）

用 `zsh -f` 跑這套測試會產生三個假失敗：`T129g`、`the suite could not stamp itself`、
`the suite called "zstat"`，而略過數也跟著變（回報的差異是 19→16→15）。

`-f` 不讀啟動檔，封裝版 zsh 的 `module_path` 因此沒有被建立，`zsh/stat` 與 `zsh/parameter`
都載不進來。

**而這套測試自己讓它變成三個謎。** 第 49 行是：

```zsh
zmodload -F zsh/stat b:zstat 2>/dev/null
```

失敗被丟掉、結果沒有被檢查，於是每一個「後來用得到 zstat」的地方各自以自己的方式失敗，
沒有一個說得出「這個 zsh 載不進 zsh/stat」。三個紅字指向三個不同的方向，而真正的原因只有
一個，且不在它們任何一個裡面。

這與 mistakes.md 第 1 條是同一族：**測試碰到的是環境，不是被測物。** 差別在於這一次環境是
真的壞了——那麼正確的行為不是繼續跑完再給出三個誤導的結果，而是當場拒絕。

修法：啟動時檢查 `zmodload` 的結果，載不進來就以非零結束並指名 `-f`。見 T238a／T238b。

`zsh -f` reads no start-up files, so the packaged zsh never builds its `module_path` and
`zsh/stat` cannot load. Line 49 discarded the failure and never checked the result, so three
cases went red in three different directions and none of them named the cause. Same family
as mistakes.md entry 1 -- the test met the environment, not the thing under test -- except
that here the environment really is broken, and the right response is to refuse at start-up
rather than produce three misleading results.

---

## LA. 建置訊息把架構寫死成 `aarch64`，而它在 WSL2 上印出的是一句假話（2026-09-03，Windows／WSL2 節點回報）

`compile_csv2_linux.zsh` 第 76 行無條件印出：

```
Building csv2 for aarch64 Linux (-O)
```

在 WSL2（x86_64）上實測，產物是 **ELF 64-bit x86-64**。功能無礙——這支腳本沒有做任何架構專屬
的事，沒有 target triple、沒有架構旗標，就是原生建置——但那是一句**會被相信的假話**。

**在四節點矩陣裡這特別危險**，因為讀 log 的人會據此把這一段結果歸給 aarch64 那一個節點。這棵樹
已經為「歸錯因」付過一次代價：KQ 是我把一次 600 秒的執行寫成「與 guest VM 搶 CPU」，而它在沒有
任何 VM 執行時再度發生；那句錯的歸因留在 `8fdeede` 的 commit message 裡，改不掉了。

**真相就在兩行之後。** 同一支腳本結尾會跑 `file release/csv2`，那一行印的是正確的架構。也就是說
log 裡同時有一句假的標題和一句真的細節——而**被引用的是標題**。一個「細節正確、標題錯誤」的 log
比全錯的更危險，因為它看起來像是被驗證過的。

第 3、5、23 行的註解與輸出說明也同樣把它寫成 aarch64-only，而這支腳本**同時是 WSL2 用的**。

修法：印出 `uname -sm` 實際量到的東西，不要寫死。見 T239。

A build banner hardcodes `aarch64`, so on WSL2 it prints a false statement while producing an
x86-64 ELF. Nothing breaks, but in a four-node matrix a reader attributes the result to the
wrong node. The truth is two lines below, from `file`: a log whose detail is right and whose
headline is wrong is more dangerous than one that is wrong throughout, because it looks
verified. Print what `uname -sm` measures.

---

## LB. Windows 上「父路徑是一個檔案」被說成「目錄不存在」（2026-09-03，Windows 節點回報；2026-09-06 結案：**不是 csv2 的缺陷**，是 T145g 遞給它的路徑，修正在測試）

| 情況 | Linux／macOS | Windows |
|---|---|---|
| 父路徑是**一個檔案** | `a new file cannot be created in ..., and -o needs one there for the temp file it renames into place. Use -so to write to a stream` | `the directory ... does not exist` |
| 父路徑**真的不存在** | `the directory ... does not exist` | 相同 |

一個存在的檔案被說成不存在。這是這個工具最不該犯的那一類錯——它整份設計的前提是「拒絕時要說出
**它是什麼**」，而這裡它說了一件與事實相反的話。T145g 會在 Windows 上失敗，而那正是它被加進來
要抓的東西。

**關鍵觀察：Windows 在兩種情況下給的是同一句話。** `main.swift` 的分支是

```swift
if Platform.fileKind(path: dirName) == nil { …「目錄不存在」… }
throw …「在這裡建不了新檔案」…
```

所以 Windows 走到第一支，代表 `fileKind` 回傳了 nil，而 `fileKind` 回傳 nil 只有一個來源：
`stat(path, &st) != 0`。也就是說**在 Windows 上，對一個確實存在的一般檔案呼叫 `stat` 失敗了**，
或者它拿到的根本不是那個路徑。

兩個候選機制，一次量測就分得開：

1. **`deletingLastPathComponent` 不認得反斜線。** 那是 NSString 的路徑 API，以 `/` 為分隔符。
   若 csv2.exe 拿到的是 `C:\...\t145_notadir\out.csv`，切不出父路徑，`dirName` 會是**整條路徑**
   ——包含檔名——那條路徑確實不存在，於是「目錄不存在」在它自己的邏輯裡是對的，只是它指的是錯的
   東西。**反證**：若真是如此，Windows 上任何用反斜線路徑的 `-o` 都會被拒絕，而測試裡其他 `-o`
   案例是通過的。所以要嘛 MSYS 送進去的是正斜線，要嘛這個猜測是錯的。
2. **`stat` 在那個路徑上真的失敗了**，理由未知（CRT 的 `_stat` 對某些形式的路徑會失敗）。

**判別方法**：看那句訊息裡 `the directory` 後面印出來的**完整路徑**。如果它結尾是 `out.csv`，
那是機制 1；如果它結尾是 `t145_notadir`，那是機制 2。這個工具剛好會把它認定的那個目錄印出來，
因此訊息本身就是證據。

### 答案（2026-09-04，節點回覆）：**機制 2**

那句訊息裡的路徑**結尾是目錄名 `t145_notadir`**，不是 `out.csv`。所以
`deletingLastPathComponent` 切得完全正確，**是 Windows 的 `stat` 自己在一個確實存在的一般檔案上
失敗了**。機制 1（NSString 不認得反斜線）排除。

**而這件事已經自己變成一個診斷。** `e5f8a14` 之後，非 ENOENT 的 stat 失敗會印出 errno 的文字
（`cannot be examined: <原因>`）——所以下一次在 Windows 上跑那個情境，訊息會**直接說出** `stat`
為什麼失敗，不必再猜。

**仍缺的只有那一個 errno**，而取得它需要一次在 Windows 上的執行。2026-09-05 起這裡沒有到那個節點
的管道（使用者指示停止與該 session 通訊），因此這一條停在「機制已定位、原因待測」。

**在那個 errno 回來之前仍然不要動 `fileKind`**——理由沒有變：知道「stat 失敗了」不等於知道
「為什麼」，而那兩者要改的地方不同。

**在那個答案回來之前不要動 `fileKind`。** 兩個機制要改的地方完全不同：機制 1 要改的是路徑切割
（而且影響 Windows 上每一條反斜線路徑，不只這一個案例），機制 2 要改的是「把 stat 的失敗原因帶
出來、不要把每一種失敗都塌縮成 nil」。猜錯的那一半會留下一個看起來修好了的缺陷。

**不論是哪一個，有一件事現在就成立且要改：`fileKind` 把每一種 `stat` 失敗都塌縮成 `nil`，而
呼叫端把 `nil` 讀成「不存在」。** 權限不足、路徑過長、ENOTDIR 都會變成「目錄不存在」，那在每個
平台上都是一句可能為假的話。errno 就在手邊，而它被丟掉了。

On Windows both rows produce "the directory ... does not exist", so `fileKind` returned nil,
so `stat` failed on a regular file that exists. Two candidate mechanisms -- NSString path
splitting not understanding backslashes, or `stat` itself failing -- and the full path in the
message tells them apart: ending in `out.csv` means the split failed, ending in the directory
name means stat did. Requested from the node; not yet received. Do not touch `fileKind` until
then, because the two need opposite fixes. Independently true either way: `fileKind` collapses
every stat failure into nil and the caller reads nil as "does not exist", so a permission
error or ENOTDIR is reported as a missing directory on every platform. The errno is right
there and is thrown away.


### 結案（2026-09-06，從 Mac 經 multissh 直接量到）：**不是 csv2 的缺陷**

機制 2 也不對。真正的原因是**環境的路徑轉換**，而它只在一種組合下缺席：

| 情況 | MSYS 有沒有轉換 | csv2 收到 | 訊息 |
|---|---|---|---|
| 絕對路徑、父是**真目錄** | 有 | `C:/Users/…` | 正常運作 |
| 絕對路徑、父是**一般檔案** | **沒有** | `/c/Users/…` **原樣** | 「the directory … does not exist」 |
| **相對**路徑、父是一般檔案 | 不需要 | `test/…/afile` | 「a new file cannot be created in …」＝與 Linux／macOS 相同 |

**MSYS2 的轉換是「解析得了才轉」。** `/c/…/afile/out.csv` 因為 `afile` 是檔案、不是目錄，那條路徑
解析不了，於是 MSYS 把它**原樣**交給原生程式。而 `/c/Users/…` 這個字串在 Windows 的命名空間裡
**真的不存在**——`stat` 回 ENOENT 是正確的，csv2 說「不存在」也是誠實的。

證據是同一次執行裡的對比：`-i` 與 `-o` 同時給、而目標父路徑是真目錄時，`-debug` 記下的呼叫行是
`-i C:/Users/… -o C:/Users/…`——**兩個都被轉換了**。父路徑換成一般檔案，`-o` 那一個就以 `/c/…`
原樣抵達。

**因此 T145g 在 Windows 上失敗，不是因為 csv2 在那裡行為不同，而是因為那個案例遞給它的路徑
從未以 Windows 認得的形式抵達。** 用相對路徑時，三個平台的訊息完全一致。

修正屬於測試：T145g 改用相對路徑，於是它在每個平台上測的是同一件事。

**先前兩次判斷都錯了，值得記下錯法**：第一次我猜是 `deletingLastPathComponent` 不認得反斜線
（機制 1），節點的一句話排除了它；第二次我斷定是「Windows 的 stat 在一個存在的一般檔案上失敗」
（機制 2），而那是**從節點轉述的訊息推的，不是我自己量的**。真正量得到答案，是在能夠直接在那台
機器上跑指令之後——而那條路一直都在（`~/.multissh/generated/config2Win`，那個檔案自己就寫著
「macOS → Windows」與「對外撥接的是本機」）。**我先前說「沒有管道」，是因為我讀了一份說反了的
流程文件，而沒有去找設定檔。**

Closed 2026-09-06, measured directly from the Mac over multissh. Not a csv2 defect and not
mechanism 2 either. MSYS2 converts a POSIX path only when it resolves: `/c/.../afile/out.csv`
does not, because `afile` is a file, so the string reaches the native binary verbatim -- and
`/c/Users/...` genuinely does not exist in the Windows namespace, so ENOENT is correct and the
message is truthful. Proven by the same run's `-debug` line showing BOTH `-i` and `-o` as
`C:/...` when the target's parent is a real directory, while the file-parent case arrives as
`/c/...`. With a RELATIVE path all three platforms give the same message. The fix belongs in
T145g. Both earlier diagnoses were wrong, and the second was inferred from a relayed message
rather than measured -- the route to measure it existed the whole time in
~/.multissh/generated/config2Win, whose own header says "macOS -> Windows ... this machine is
the one dialling out". I had read a flow document that said the opposite and never looked for
the config.

---

## LC. Windows 的預期略過數永遠多 1，而那個「不要寫死數字」的註解就寫在那一行上面（2026-09-03，Windows 節點回報）

節點量到：Windows **實際 15、預期 16**；更早壞掉的那一次是 **實際 18、預期 19**。
**差距永遠正好是 1，而預期值本身會浮動**——那是「有一筆過期項目被算進預期、但它不會走到 skip」
的特徵。

過期的那一筆是 **T135c**。它以前用 `chmod 000` 製造讀不到的 sidecar，在 Windows 上會跳過；
現在它在那個位置放一個**目錄**，對任何人都會讓 open 失敗，因此**只在「連目錄都建不出來」時**
才跳過——那在 Windows 上建得出來。案例改了，而 Windows 那一支的固定數字 `(( want_skip += 6 ))`
仍然把它算著。

**這一行上面的註解早就診斷出這個病：**

> 把數字寫在這裡，是多一個會忘記的地方：它一直說著 9，而其中三個的理由早就不在了。

那段話是在把 9 改成 6 時寫的。**它說出了病因，然後留下了病。** 這是這棵樹最常見的形狀
——「一條規則只套用到它成立範圍的一部分」——的又一次：那次修正把 symlink 那三個改成由案例
自己記錄，卻讓剩下的六個繼續當一個數字。

### 而我在同一天讓它更糟

T240 在 Windows 上會跳過（symlink 迴圈需要特權），**而我加它時沒有加計數**。下一輪 Windows
的實際會變成 16、預期仍是 15+1=16——**兩個錯誤互相抵銷，那個檢查會通過，而兩個錯都還在。**
一個「漏掉計數的新跳過」與「一筆過期項目」相消之後，比一個看得見的數量不符更糟。

修法：**把那個數字拿掉**，六個各自在跳過的那一點記錄自己，與這個檔案裡其他每一個條件式跳過
相同。現在不再有任何地方能在「案例沒有同意」的情況下預測一個 Windows 的跳過。

The expected skip count on Windows was always exactly one more than the actual, with the
expected value itself moving -- the signature of one stale entry. It was T135c: that case
now puts a DIRECTORY where the unreadable sidecar goes, which fails the open for everyone,
so it no longer skips on Windows while the hardcoded `want_skip += 6` still predicted it.
The comment directly above that line had already diagnosed the disease -- "a number written
here is a second place to forget" -- and then kept it. Worse, T240 was added the same day
with a Windows skip and NO count, which would have cancelled the stale entry and let the
check pass carrying two errors. The number is now gone; each case records its own skip.

---

## LD. 在 WSL2 的 `/mnt/c` 上跑，18 個失敗全都在講那個檔案系統（2026-09-03，WSL2 節點回報，**已記錄，未加守衛**）

同一台機器、同一個建置，兩個位置：

| 位置 | 結果 |
|---|---|
| 原生 ext4 | **1159 / 0 / 1**——唯一的 SKIP 是 T47，與 macOS 相同 |
| `/mnt/c`（9p／DrvFs） | **1138 / 18 / 3** |

那 18 個全部來自 9p 沒有 POSIX 權限、沒有 rename 原子性、沒有 FIFO，以及串流時序不同。
**沒有一個和 csv2 有關。**

這與 KZ 是同一族：**一個壞掉的環境，產生一大批各說各話的失敗，而沒有一個說得出真正的原因。**
KZ 的處置是「在啟動時拒絕，並指名 `-f`」，而這一條的對應處置會是「偵測到 `$TMP` 位於一個沒有
POSIX 語意的檔案系統時拒絕，並要求用原生路徑」。

**但這次刻意不加那道守衛，理由是我驗證不了它。** 一道在四個節點上都會執行、而我只能在其中一個
上測試的啟動期拒絕，如果誤判就會讓四個節點同時停擺。這棵樹已經有一整條記錄在講「測試碰到的不是
被測物」（`mistakes.md` 第 1 條，7 次），而一道未經驗證的環境探測正是製造第 8 次的方式。

因此這一條的處置是**文件**：`AGENTS.md` 說明 WSL2 上要從原生檔案系統執行這套測試，不要從
`/mnt/c`，並說明為什麼那 18 個失敗不是缺陷。若日後有辦法在多個節點上驅動那個探測，再談守衛。

Same machine, same build: native ext4 gives 1159/0/1 with T47 the only skip, exactly like
macOS; /mnt/c gives 1138/18/3, and all 18 come from 9p having no POSIX permissions, no atomic
rename, no FIFOs and different streaming timing. None of them is about csv2. Same family as
KZ -- a broken environment producing a crowd of failures none of which names the cause -- and
the matching response would be a start-up refusal. Deliberately NOT added: a refusal that runs
on all four nodes while being testable on only one is how a false positive stops all four at
once, and an unverified environment probe is exactly how entry 1 of mistakes.md gets its
eighth occurrence. Documented in AGENTS.md instead.

---

## LE. 同一個壞掉的檔案，平行路徑會說出兩個不同的原因（2026-09-03，T118b 在一次完整執行中失敗）

T118 的標題是「同一個檔案，同一個說法」。**而同一個檔案會說兩個故事，約 1.25% 的時候。**

重現（macOS，1200 次，並在背景跑 6 個忙迴圈製造負載——沒有負載時 30/30 都正確）：

```zsh
printf 'pkg,note\ntext,text\nzlib,"has a\nraw newline"\nzstd,ok\n' > t.csv2
for i in $(seq 1 300); do
  for cb in 4 8 16 64; do
    CSV2_PARALLEL_MIN_BYTES=1 CSV2_PARALLEL_CHUNK_BYTES=$cb csv2 -contains ok -i t.csv2 2>&1 | head -1
  done
done | sort | uniq -c
```

```
1185 csv2: record 1 (line 3), field 2: a raw newline inside a cell; .csv2 keeps one record per line…
  15 csv2: record 2 (line 4) has 1 fields but the header has 2; csv2 will not pad or truncate to fit
```

兩則都是拒絕（rc 非零），**沒有資料損失**。問題在於**原因不是同一個**：第二則描述的是「一個
從記錄中間開始的 chunk 所看到的東西」，而不是那個檔案真正的毛病。一個使用者拿著第二則訊息去
找第 4 行，會找到一列完全正常的資料。

**它一直都在，而 T118b 有 98.75% 的時間安靜地通過。** 它是在一次完整執行的負載下第一次被看見的
——那正是「間歇性失敗只在忙的時候現形」的樣子，也是為什麼「跑一次綠燈」不等於「它是綠的」。

**不要用「放寬 T118b」的方式修它。** 那個案例問的問題是對的（同一個檔案要有同一個說法），而
放寬它等於把這個工具的核心承諾改成「大部分時候」。要修的是平行路徑：哪一個 worker 的錯誤先
到達，目前決定了使用者看到哪一則訊息。

### 定位與修正（同日）

`Parallel.swift` 的 `ParallelBatchResults.store(error:)`：

```swift
if firstError == nil { firstError = error }   // ← 「第一個」是到達時間
```

**「第一個」指的是最先到達，不是檔案裡的第一個。** worker 是並行的，於是使用者看到哪一則訊息
由執行緒排程決定。那條「改用掃描」的退路是存在的，它只是輸掉了一場賽跑。

改成依**區塊索引**排序：索引最小的贏。那讓它同時是決定性的**且**正確的——單執行緒路徑回報的是
檔案裡最早的那個問題，而索引最小的區塊裝的正是同一個問題。在一批之內索引順序就是檔案順序；各批
依序執行，前一批的錯誤會在下一批開始之前拋出。

**證明它會咬**：把修正還原成「先到者勝」，1200 次執行回報 1162 對 38 並以 1 結束；改回來之後
1200 次全部同一則訊息。

守衛是 [`verifications/parallel_error_order.zsh`](../verifications/parallel_error_order.zsh)，
**不是** test_csv2.zsh 裡的一個案例：T118b 每個 chunk 大小只跑一次，因此大約每八十次執行才遇到
一次。一個「1.25% 的機率抓得到競態」的案例不是守衛，是彩券。

那支腳本的第一版用 `( while :; do :; done ) &` 製造負載，而那種行程**會繼承每一個已開啟的描述子**
——於是把腳本接進任何管線都會永遠掛住，等一個被那些迴圈持有著的 EOF。改成並行跑多個 csv2：爭用
一樣有，不需要善後，而且更接近這件事第一次出現時整套測試正在做的事。

Located and fixed the same day. `ParallelBatchResults.store(error:)` kept whichever error
arrived first, and the workers run concurrently, so scheduling decided which of two true
sentences the user saw; the fall-back to scanning existed and simply lost a race. Ordering by
chunk index makes it deterministic and correct at once, because the lowest chunk index holds
the same problem the single-threaded path would report first. Proven to bite: with the fix
reverted, 1200 runs gave 1162 against 38 and exited 1; restored, 1200 runs gave one message.
The guard is verifications/parallel_error_order.zsh rather than a case in the suite, because
T118b meets this about one run in eighty and a case that catches a race 1.25% of the time is
a lottery ticket, not a guard.

The same malformed file yields two different reasons about 1.25% of the time under load, and
30/30 runs were correct without load. Both are refusals and no data is lost, but the second
message describes what a chunk starting mid-record saw, not what is wrong with the file: a
user following it to line 4 finds an ordinary row. This has always been there and T118b has
been passing silently 98.75% of the time; it first appeared under the load of a full suite
run, which is what an intermittent failure looks like and why one green run is not proof.
Do NOT fix it by loosening T118b -- the question that case asks is the right one, and
loosening it would change the tool's promise to "most of the time". The fix belongs in the
parallel path, where which worker's error arrives first currently decides what the user sees.

---

## LF. 那則「`#` 開頭」的拒絕只說出需要改檔名的那條路（2026-09-04，Windows 節點回報）

節點要讀 `testapp/actions/` 底下帶 `#` 註解行的檔案，兩種試法都被拒，於是改用 Edit，並**正要把
「csv2 讀不了帶 # 註解的檔案」寫進它的 memory**。

那條限制**太寬了，而且有一條不用動檔案的路**：

```zsh
csv2 -r -si --headers 0 < actions.csv     # 每一行原樣讀出來，包含 # 那幾行
```

拒絕本身是對的，理由也是對的——CSV 沒有註解語法，`#` 是資料，`#id` 是合法欄位名，跳過 `#` 開頭
的行等於去猜哪些行是資料，而猜錯是無聲的。**問題在那則訊息只給了一條出路**：

> Remove the line, or read the file under a name with no .csv/.csv2 suffix

「以沒有副檔名的名字讀取」意思是**改檔名或複製一份**。對一個在版控裡的 `testapp/actions/` 來說
那不是可行的建議，於是讀到它的人合理地得出「沒有路」。而 `-si --headers 0` 一個旗標就到了。

第二次嘗試失敗的是另一回事，也值得寫在訊息裡：在 `.csv` 上 `--headers 0` 的意思是**沒有標頭列
的 CSV**（副檔名已經宣告了逗號分隔），不是「逐行讀」。逐行格式由「沒有副檔名」或 `-si` 抵達。
兩者用同一個旗標名字而意義不同，是這次誤解的第二半。

**這一條的代價形式與別的不同：它不會造成錯誤的結果，它造成的是一個被寫進別人 memory 的錯誤限制。**
那種東西比一個缺陷活得久，因為沒有任何測試會去讀它。

修法：那則訊息加上 `-si --headers 0`，並說明 `--headers 0` 在有副檔名時的意思。

The refusal for a `#` header names only the route that requires renaming the file, so a node
reading it concluded there was none and was about to write "csv2 cannot read files with #
comments" into its memory. There is a route that touches nothing: `-si --headers 0 < file`.
The refusal and its reasoning are right -- CSV has no comment syntax, `#` is data, `#id` is a
legal column name, and skipping such lines means guessing which lines are data -- but "read it
under a name with no suffix" means rename or copy, which is not advice for a file in version
control. Their second attempt failed for a different reason worth stating too: on a `.csv`,
`--headers 0` means a HEADERLESS CSV, not the line-oriented format, because the suffix has
already declared comma separation. This defect's cost is not a wrong result; it is a wrong
limitation written into someone's memory, which outlives a defect because no test reads it.

---

## LG. 我為 LC 加的守衛，建立在一個只看到一半機制的模型上（2026-09-04，自省時發現）

LC 的強制檢查是 T241a：每一個被設定的 `Txxx_SKIPPED` 旗標都必須被 `${Txxx_SKIPPED:-0}` 消費，
反之亦然。**那個模型漏了第二種機制。** `want_skip` 有兩種累加方式：

| 機制 | 誰用 |
|---|---|
| 旗標消費區塊的 `${X:-0}` | 跑在那個區塊**之前**的案例 |
| 案例自己 inline `(( want_skip += 1 ))` | 跑在那個區塊**之後**的案例，例如 T229 |

兩種都是對的：一個跑得晚的案例，它的旗標在區塊執行時還沒被設。

於是三件事一起錯了：

1. **我寫下「T229 設了旗標卻沒有被計數，在沒有 symlink 特權的 Windows 上會讓實際超過預期」
   ——那是假的。** 它一直都被計數。那句話進了 `mistakes.md` 的表、進了 commit message、也進了
   測試檔的註解。
2. **我為它補的那行消費是死碼**：它在 13908 執行，而 T229 的旗標到 14114 才被設。
3. **T241a 因此建立在一個錯的模型上。** T229 能通過它，只是因為那行死碼把名字補進了清單；把死碼
   拿掉，它就會對一個計數完全正確的案例判失敗。

**成因**：我跑了一個掃描、看到一個名字不在某份清單裡，就斷定它沒有被計數——**而沒有去讀那個旗標
周圍的程式碼**。那是第 2 條（證據就在附近而我沒讀）與第 3 條（規則只套用到一部分）的交集。

修法是讓機制只剩一種：每個旗標都由一行 `${X:-0}` 消費，而跑得晚的案例把那一行放在它後面。
T229 的 inline 加法與那行死碼都已移除，T241a 的模型重新成立。

**順帶記下一件不修的事，以及理由。** T69b 比的是兩個總數（`skip` 與 `want_skip`），不是兩個集合。
那看起來像個缺口——2026-09-03 的 LC 與 T240 正好是一對「多一個」與「少一個」，放著不管會互相
抵銷。但檔案裡那段設計註解已經想過這件事，而它的理由成立：**名字清單抓不到「某個案例安靜地不再
執行」，而數量抓得到。** 兩者各抓一種不同的失敗，正解是兩者都要，不是把其中一個換成另一個。
在有人真的把兩者都做出來之前，維持現狀比「用一個換掉另一個」好——而 T241a 現在已經擋住了
「預期值飄移」這條主要的路徑。

A guard written for LC rested on a model that saw only half the mechanism: `want_skip` is
accumulated both by `${X:-0}` consumers and by inline increments in cases that run after that
block, and both are correct. So the claim that T229 was an uncounted skip is FALSE -- it had
always been counted -- the consumer line added for it was dead code, and T241a passed on T229
only because that dead line supplied the name it wanted. The cause: a scan showed a name
missing from one list and I concluded it was uncounted without reading the code around the
flag. Fixed by leaving one mechanism only. Noted and deliberately NOT changed: T69b compares
totals rather than sets, which a cancelling pair can defeat -- but the design comment beside it
already reasoned that a name list cannot catch a case that quietly stops running, while a count
can. They catch different failures; the answer is both, not swapping one for the other.

---

## LH. 一個被殺掉的執行留下的暫存目錄，變成另一棵樹上每週好幾 GB（2026-09-05，母專案 session 回報）

**先承認一件事：這一條是在修好之後才寫的。** `CLAUDE.md` 說「不要在一個被回報的缺陷被寫下來之前
就去修它」，理由是「一個只存在於 session 逐字稿裡的缺陷，留給下一個讀者的是一棵乾淨的樹和一份
全過的測試」。我先修了，補記在這裡。

### 回報的症狀

母專案 session 量到：一天 **131 個殘留的 `tmp.*` 目錄、4,134 MB**，隔天又 **14 個、459 MB**，
每一個裝著一份 **229 MB 的 `csv2-payload.tar`**。它每天清一次，並指出「這只是把症狀掃掉」。

### 實際的鏈

| 環節 | 事實 |
|---|---|
| 1 | csv2 測試套件的 `$TMP` 是 `test/.test_csv2.XXXXXX`——**在 repo 裡面** |
| 2 | 它的 trap 是 `EXIT INT TERM`；**`KILL` 攔不到** |
| 3 | 2026-08-29 一次被殺掉的執行留下 `test/.test_csv2.REVUUi`：**228 MB、676 個項目** |
| 4 | `run_csv2_test.zsh` 把整個 `test/` 打包成注入 guest 的 payload |
| 5 | 於是從那天起**每一次** guest 執行都帶著 229 MB，而不是約 1 MB |
| 6 | 而那個 harness 當時不刪自己的 payload |

**代價落在別人的磁碟上，而病灶在這裡。** 兩者之間隔著一條打包路徑，兩邊各自看都不像問題。

### 兩半，各自的修法

**這一半（csv2）**：加一個回收器，靠**寫在目錄裡的 PID** 判斷一次執行是否還活著，不靠年齡。
年齡門檻必須猜「一次執行可能跑多久」；PID 給確定答案，而失敗方向是安全的那一邊——查不到、或被
回收給無關行程時，那個目錄會被**保留**。T243a/b/c 釘住它；T243b 專門要求「還活著的執行的目錄
不能被動」，因為動了它就等於會動一個並行執行的目錄。

**沒有把 `$TMP` 搬出 repo，而那是刻意的**：`/var/folders` 在開機卷宗上是大小寫**不**敏感的，
而 csv2 在 case-sensitive 的 sparse image 上。搬過去會改變被測的東西。

**另一半（母專案的 `run_csv2_test.zsh`）**：已由那個 session 於 2026-09-05 修好，就在被回報之後。
它的做法值得記：清理放在 `finish()` 裡、**在回傳判斷式之前**（放在之後，函式的退出碼會變成 `rm`
的）、在寫報告之後（它先前為此付過代價），並守著「已設定且是絕對路徑」——因為空值會讓
`${payload:h}` 變成 `.`，而那是一個非常不同的 `rm`。

### 兩句已經變假的話

修好之後，我在 `aade3cf` 的 commit message 裡寫著「仍未修：`run_csv2_test.zsh` 從不刪除它的
payload。第 206 行造出路徑、第 207 行建立目錄」。**那句話現在兩處都不成立**：它已經被修好，而且
因為修正插在前面，行號變成了 217/218。**commit message 改不掉**——這是這星期第三次。

測試檔裡對應的註解已經更正。這一條的存在，一半是為了讓下一個讀到那個 commit message 的人，
在別處找得到「它後來怎麼了」。

Reported by the parent project's session: 131 leftover directories in one day, 4.1 GB, each
holding a 229 MB payload. The chain: the suite's temp directory lives inside `test/`, its trap
cannot catch KILL, a run killed on 2026-08-29 left 228 MB behind, and the guest harness tars
`test/` into every payload. The cost landed on another tree's disk while the cause sat here,
with a tar between them so that neither side looked like a problem on its own. Fixed here with
a PID-based reaper (age would have to guess how long a run may take; a PID answers exactly and
fails safe by KEEPING the directory), and fixed there by the session that reported it. The
temp directory was deliberately not moved out of the repo: /var/folders is case-INSENSITIVE
while this repo is not. Recorded after the fix rather than before, against this project's own
rule -- and noting that aade3cf's message now carries two statements that are no longer true.

---

## LI. `--json` 的 meta 給得出中文標頭的順序，給不出英文的（2026-09-05，寫 csv2view 時發現）

meta 行長這樣：

```json
{"meta":{"format":"csv2","headers":2,"fields":6,"header_zh":["比較項目","csv2",...]}}
```

`header_zh` 是**位置性的陣列**。而英文標頭**不在裡面**——它的名字散在每一筆紀錄的 `fields`
物件的鍵上。

程式碼裡的理由寫著：「`.csv` 不受影響：它只有一列標頭，而 `fields` 的鍵已經就是它。」
**那對「名字」成立，對「順序」不成立。** JSON 物件的鍵沒有定義順序；輸出的文字碰巧是檔案順序，
但任何用標準 JSON 解析器解成字典的消費者都會失去它。

於是有一個不對稱：`.csv2` 的消費者拿得到**中文**欄名的順序，拿不到**英文**的；`.csv` 則連一個
位置性的標頭都沒有。

**而 README 的那句話被這件事反駁**：

> the first metadata line includes the positional `header_zh` array **so consumers can use
> either header row**

用不了「either」——英文那一列不在那裡。

**這是怎麼被發現的**：`csv2view` 用 `JSONSerialization` 解 meta 與紀錄，然後把欄位依「meta 的
標頭順序」排列。meta 沒有英文標頭，於是它退回「取第一筆的鍵並排序」，畫面上的欄序因此變成
`license, pkg_name, purpose, …`——**字母序，不是檔案序**。它不會出錯、不會報錯，只是安靜地把
使用者的欄位重排了。

**修法**：meta 一律帶 `"header"`（位置性的英文陣列），與 `header_zh` 對稱。成本是每次執行幾十個
位元組；收穫是那一行變成自我描述的，而 `header_zh` 那句宣稱也才成立。

**這同時推翻了計畫第 8 階段那句「這一節裡沒有任何一項需要 csv2 改變」**——第三到第五項要的資訊
`--json` 確實都提供了，而**欄位順序**不在那三項裡，是實作時才浮出來的第四件事。

The meta line carries `header_zh` as a positional array and never carries the English header:
its names live as the KEYS of each record's `fields` object, and a JSON object's keys have no
defined order, so any consumer decoding to a dictionary loses it. A `.csv2` consumer can
therefore obtain the Chinese column order and not the English one; a `.csv` gets no positional
header at all. The README's claim that the array is there "so consumers can use either header
row" is contradicted by the output. Found by csv2view, which fell back to sorting the keys and
so displayed the columns in alphabetical rather than file order -- silently, at rc=0. Fixed by
emitting a positional `"header"` alongside `header_zh`. This also reverses the plan's sentence
that nothing in that section needs csv2 to change: column ORDER was the item nobody listed.

---

## LJ. `--headers 0` 對一個「本來就是逐行」的檔案，把它變成 CSV（2026-09-06，母 session 實測回報）

```sh
printf 'a\nb\nx,y\n' > /tmp/p.txt
csv2 -r -i /tmp/p.txt              # a / b / x,y —— 正常
csv2 -r --headers 0 -i /tmp/p.txt  # csv2: record 3 (line 3) has 2 fields but the header has 1
```

**`.txt` 沒有宣告性後綴，所以它預設就是逐行格式；而明確指定 `--headers 0`——那個「本來就是它
現在用的格式」——反而讓它失敗。** `--help` 說 `--headers 0` 是「the line-oriented format …
which until now could only be had by having no suffix」，並且是「the one value a declaring
suffix does NOT override」。照那個描述，對一個無後綴檔案指定 0 應該是**無操作**。

成因在 `main.swift`：

```swift
if let h = o.headersOverride {
    return InputPlan(format: h == 2 ? .csv2 : .csv, headerRows: h, …)   // h == 0 掉進 .csv
}
```

那個三元只分辨「2」與「其他」，於是 `0` 變成「零列標頭的 CSV」——而在那裡，第一行決定欄數，
第三行有一個逗號，欄數就不一致。

**而同一個檔案的第 2345 行（stdin 那條路）寫的是正確的版本**：

```swift
format: h == 0 ? .lines : (h == 2 ? .csv2 : .csv)
```

第 12 階段加 `--headers 0` 時，`.md` 與 stdin 兩條路都改了，**這一條沒有**。這是 mistakes.md
第 3 條——一條規則只套用到它成立範圍的一部分——而正確的寫法就在同一個檔案裡，相距約五十行。

**回報者走到它的路徑值得記**：他先假設「`.txt` 被當成 CSV，所以要加 `--headers 0`」，加了之後
失敗；再假設「是我插入的那一列有逗號」，把每一列做了 CSV 引號包覆——**仍然失敗，而錯誤訊息從頭
到尾指的都是檔案的第 3 行，不是他的輸入**。真正拆穿它的是「把兩種寫法並排跑一次」，而不是繼續猜。

**那個錯誤訊息是誠實的，而它誠實地描述著一個不該存在的解析。** 訊息說「第 3 行有 2 欄」——在
`.csv` 底下那完全正確。錯的是「為什麼它是 `.csv`」，而訊息沒有理由提到那件事。

`--headers 0` on a file that is ALREADY line-oriented turns it into a CSV. A `.txt` has no
declaring suffix, so it defaults to the line-oriented format; asking for `--headers 0` -- the
format it is already using -- makes it fail on any line containing a comma. The cause is a
ternary that distinguishes 2 from everything else, so 0 becomes "a CSV with no header rows",
and the correct expression already exists about fifty lines above on the stdin path. Phase 12
updated the `.md` and stdin routes and not this one: mistakes.md entry 3. The reporter's route
to it is worth keeping -- two wrong hypotheses, both consistent with an error message that
truthfully described a parse that should never have happened, and what broke it open was
running both spellings side by side instead of guessing again.

---

## LK. `--dry-run` 在 `-md` 那條路上會**實際寫入**（2026-09-06，第 79 回合盲測，親手重現）

**狀態：已修（9481bb5，2026-09-06），由 T246a／T246b 釘住。** / Status: fixed, pinned by T246a/T246b.

```sh
printf '# Notes\n\n| pkg | version | license |\n|---|---|---|\n| zlib | 1.3.2 | Zlib |\n| zstd | 1.5.6 | BSD |\n' > doc.md
csv2 -update 2:version '9.9.9' -md -t --md-table 1 --dry-run -i doc.md --in-place
```

實得：

```
rc=0   stdout=0 bytes   stderr=0 bytes
sha 前=2f8b89e03e47401b   後=e8cf317d0dceb933
8c8
< | zstd | 1.5.6 | BSD |
---
> |zstd|9.9.9|BSD|
```

**一個「全部承諾就是不寫入任何東西」的旗標，寫了。** 而且是在 rc=0、兩個串流都零位元組的情況下
——那正是「看起來成功」的最完整形式：**沒有輸出、沒有錯誤、沒有退出碼可看，只有磁碟上的檔案變了。**

順帶，那一列的 padding 也被去掉了（`| zstd | 1.5.6 |` → `|zstd|9.9.9|`），所以就算有人事後 diff，
看到的也不只是他以為的那一格。

**README 有兩句因此是假的：**

- 「`--dry-run` … 不寫入任何檔案」——在 `-md` 在場時為假
- 「以 `old -> new` 印出每個變更儲存格」——在 `-md` 底下它什麼都不印

**對照組成立**：同樣的旗標拿掉 `-md`，行為完全正確——印出 `update 2:version: "1.5.6" -> "9.9.9"`
且檔案未動。所以缺的是 `-md` 那條路上的 dry-run 檢查，不是 dry-run 本身。

**這是第 79 回合唯一一個「我以為成功、其實是錯的」的任務**，而回報者是靠 sha256 前後比對抓到的
——不是靠輸出，因為根本沒有輸出。

`--dry-run`, whose entire promise is that it writes nothing, writes the file when `-md` is in
play: exit 0, zero bytes on stdout, zero bytes on stderr, and the file changed. That is the
most complete form of "looks like it succeeded" this tree collects -- no output, no error, no
exit status to read, only a different file on disk. The edited row also loses its padding, so
even a later diff shows more than the one cell the caller asked about. The same flags without
`-md` behave correctly, so what is missing is the dry-run check on the Markdown path.

---

## LL. `-update-where` 在 Markdown 上失敗，而 `-update` 在同一個檔案上成功（2026-09-06，第 79 回合，親手重現）

**狀態：已修（9481bb5，2026-09-06），由 T247a／T247b 釘住。** / Status: fixed, pinned by T247a/T247b.

```sh
printf '| pkg | version |\n|---|---|\n| zlib | 1.3.2 |\n| zstd | 1.5.6 |\n' > pure.md
csv2 -update       2:version '9.9.9' -md -t -i pure.md --in-place   # rc=0，改成功
csv2 -update-where '1.5.6'   '9.9.9' -md -t -i pure.md --in-place   # 失敗
```

失敗時的訊息是：

> record 2 (line 2) is a Markdown separator row in a file with one column, so this is -md
> output rather than CSV. Name it without a .md suffix …

**那則訊息說的是「這個檔案的格式不對」，而真正的原因是「這個動詞不走 Markdown 那條路」。**
同一個檔案、同一組旗標，`-update` 成功、`-update-where` 失敗——所以檔案的格式顯然沒有問題。

README 把 `-update-where` 列為支援的編輯動詞，並說「當目的地是 Markdown 時，編輯可以搭配 `-md`」。
兩句合起來承諾了一件做不到的事。

**這一條的形狀與 LK 相反而互補**：LK 是「一個承諾不做事的旗標做了事」，LL 是「一個被列為支援的
動詞其實不支援，而它的拒絕理由指向錯的東西」。兩者都會讓人往錯的方向找。

`-update-where` fails on a Markdown file where `-update` succeeds with the same flags, and the
refusal blames the file's format -- "this is -md output rather than CSV" -- when the actual
cause is that this verb does not take the Markdown path at all. The same file accepts
`-update`, so the format is evidently fine. The README lists `-update-where` among the edit
verbs and says an edit may use `-md` when the destination is Markdown; together those promise
something that does not work.

---

# 第 80 回合（2026-09-07）—— 四項，全部親手重現

第 4 類（工具壞了）是**空的**。以下四項都是文件與呈現的問題，而其中兩項是「一個數字被冠上一個
它不是的名字」，那與工具壞掉的差別只在誰該被修。

## LM. `--physical` 在 `--md-table` 底下回報的是表格相對行號，而它的名字說那是實體行

**狀態：已修（2026-09-07）——兩個出口都改為回報文件行號，由 T250a／T250b／T250c 釘住。** / Status: fixed; both surfaces now report the document line.

```sh
{ for i in $(seq 1 24); do echo "prose line $i"; done
  echo '| pkg | version |'; echo '|---|---|'
  echo '| pkg01 | 1.0 |'; } > big.md
csv2 -contains pkg01 --physical --md-table 1 -i big.md
```

實得 `1:1@L2`，而 `pkg01` 在**文件的第 27 行**。

**這比 `--json` 的 `line` 嚴重。** `line` 只是個數字，讀者還得自己決定它相對於什麼；`--physical`
這個旗標的**整個名字與它被記載的用途**都是「實體行」——它承諾了「不是相對的那一個」，然後給了
相對的那一個。一個錯的數字冠上一個說它是對的名字，比一個沒有名字的錯數字更難發現。

順帶：`--physical` 與 `--json` 不能併用（訊息清楚、rc=1），而 README 完全沒說。要「機器可讀 ＋
文件行號」的人會先撞上這一條，然後才撞上 LM。

`--physical` reports a TABLE-relative line under `--md-table` while its name and its documented
purpose both say physical. That is worse than `--json`'s `line`, which at least does not claim
to be the one thing it is not.

## LN. 「什麼時候該停止使用它」那張表說「限定一欄搜尋」做不到，而 README 早 260 行就記載了它

**狀態：已修（2026-09-07）——那一列改寫，並由 T252a 釘住，好讓它不能再悄悄過時。** / Status: fixed, and pinned by T252a so the row cannot go stale silently again.

```sh
printf 'pkg,license\nzlib,MIT\ntransMITter,BSD\n' > lic.csv
csv2 -contains MIT -i lic.csv                          # 兩筆：MIT 與 transMITter
csv2 -contains MIT --search-column license -i lic.csv  # 一筆
```

那張表寫的是「沒有任何東西做得到……用它計數會**安靜地錯**」。**兩句都不成立**，而第二句主動叫人
不要去找一個就在同一份文件裡的解法。

**這是我 2026-09-06 才編輯過的同一張表。** 我修掉了被指出的那一列（`-count`），沒有把其餘各列
重跑一遍——而那張表的前言，是我自己改寫成「每一列都是 2026-09-06 實測的」。**那句話在我寫下它
的時候就是假的。** 一張宣稱自己被重新量測過的表，比一張沒有這種宣稱的更危險。

## LO. `--json` 結尾 meta 的 `records` 是「到達過的最大紀錄號」，不是紀錄數

**狀態：已記載（2026-09-07），語意未改。** 那個數字定義一致、有 12 處測試釘著，而第 80 回合自己也把它歸在「文件寫錯」而非「工具壞了」。README 現在說的是它實際是什麼，T251a 釘住「records 與輸出筆數不同」的那個情況。/ Status: documented, semantics unchanged; T251a pins the case where it differs from the emitted count.

```sh
csv2 -r      --json -i twenty.csv | tail -1   # {"meta":{"records":20,...}}   檔案 20 筆
csv2 -mid 5,8  --json -i twenty.csv | tail -1 # {"meta":{"records":8,...}}    輸出 4 筆
csv2 -mid 15,16 --json -i twenty.csv | tail -1 # {"meta":{"records":16,...}}  輸出 2 筆
```

8 既不是總數（20）也不是輸出數（4）。README 對它唯一的說明把它當成筆數。

**它在全檔讀取時是對的**——而那正是它活下來的原因：最常見的用法會給出正確答案，於是沒有人去
問它在別的用法下是什麼。

## LP. README 說「加上那張表自己的偏移量」，而那不是一個數字

**狀態：已消失（2026-09-07）——隨 LM 一併解決：行號現在就是文件的，沒有東西要加。** / Status: gone with LM -- the number is the document's, so there is nothing to add.

那句話是我在 2026-09-06 為了說明 LM 的近親（`--json` 的 `line` 是表格相對）而寫的。實測：

| 東西 | csv2 的 line | 文件行 | 偏移 |
|---|---:|---:|---:|
| 標頭列 | 1 | 25 | **+24** |
| 第 1 筆資料 | 2 | 27 | **+25** |
| 第 20 筆資料 | 21 | 46 | **+25** |

`|---|` 分隔列存在於文件裡，卻不計入 csv2 的行號。因此「找到表格起始行、加上去」——那句話最直接
的實作——對標頭列會差一行。

**一條寫進文件、卻其實做不到的解法，比沒有解法更糟**，因為讀者會依賴它。而 T248e 只釘住了「第一筆
資料是 line 2」，沒有釘住我描述的那個換算——**測試涵蓋了那個事實，沒有涵蓋那個建議。**

A workaround written into the documentation that does not actually work is worse than no
workaround, because a reader relies on it. T248e pinned the fact and not the advice.

---

# 第 81 回合（2026-09-07，保護欄位）—— 四項，全部親手重現

第 4 類（工具壞了）是**空的**，這是連續第三個回合。這一輪的主題是 `-hash`／`-encrypt`／`-keyfile`，
而 README 的保護那一節只有八行——不足以完成任何一個需要金鑰的任務。

## LQ. `--yes` 會悄悄取用 `~/.multissh/generated/` 底下的一把金鑰，而 README 從未提到那個檔案

```sh
printf 'id,name,email\n1,Alice,a@x.com\n' > d.csv
csv2 -hash email -i d.csv -o plain.csv -t          # 標頭：email:hash
csv2 -hash email -i d.csv -o yes.csv   -t --yes    # 標頭：email:hmac:9c65c01a
```

`--yes` 產生的是一個**有金鑰**的雜湊，金鑰來自 `$HOME/.multissh/generated/mldsa44-ed25519.key.raw`
（本機上存在，64 bytes，權限 600）。README 寫的是：

> `-hash` uses SHA-256 without a key, or keyed hashing with `-keyfile`/`--yes`.

**那個斜線把兩者呈現成可互換的。它們不是。** 一個是你自己挑、可以備份的金鑰；另一個伸手去拿一個
**環境裡的**檔案，而那個檔案的存在讀者無從得知。照字面選了 `--yes` 的人，產出的東西只有在那台機器上
可重現，而金鑰是一個他不知道存在的檔案。

兩者同時給時 `-keyfile` 勝出（實測逐位元相同）。這件事也沒有寫。

## LR. 保護那一節的四個範例都帶著 `-t`，而 `-t` 在那裡是無作用的

```sh
csv2 -hash email -i d.csv -o w.csv -t
csv2 -hash email -i d.csv -o wo.csv        # 沒有 -t
cmp w.csv wo.csv                            # 逐位元相同
```

`-encrypt` 也一樣。兩者都一定會寫出標頭列——它們必須寫，因為保護標記就在標頭裡。

**這比「少寫了一件事」更糟**：四個範例一致地帶著一個不需要的旗標，讀者於是學到一條不存在的規則，
而那條規則在別處（`-md` 編輯**真的**需要 `-t`）是成立的——於是他無從分辨哪一個才是真的。

## LS. 受保護檔案上，`--json` 的 meta `header` 與紀錄的 `fields` 鍵不一致

```sh
csv2 -r --json -i kf.csv
{"meta":{...,"header":["id","name","email:hmac:6e9c89ad"],"protected":{...}}}
{"record":1,...,"fields":{"id":"1","name":"Alice","email":"df41068b..."}}
```

meta 說第三欄叫 `email:hmac:6e9c89ad`，紀錄說它叫 `email`。

README 明確叫人用 meta 的 `header` 取得欄序，「因為 `fields` 物件的鍵給不了」——**而在受保護的檔案上，
那兩組名字對不起來**，所以任何依名字把兩者接起來的腳本都會在這裡斷掉。

兩邊各自都是合理的（meta 反映檔案裡實際的標頭；`fields` 用的是你**定址時**用的名字），但沒有一句話
說出這件事，而 README 的指引正好要求把它們對起來。meta 裡還多了一個 `protected` 鍵，也沒有記載。

## LT. 「raw edits ... are refused」沒有說出那個範圍，而範圍不是直覺的

| 動詞 | 在受保護欄位上 |
|---|---:|
| `-update` | rc=1 |
| `-append` | **rc=1** |
| `-insert` | **rc=1** |
| `-delete -cell` | rc=1 |
| `-delete -col` | **rc=0（允許）** |

`-append` 與 `-insert` 被拒，是因為一整筆紀錄會把一個未經保護的原始值帶進那一欄；`-delete -col`
被允許，是因為刪掉整欄不寫入任何原始值。**兩者都正確，而兩者都不在那一頁上。** 「edits」這個字沒有
被界定到動詞層級，讀者無法預測。

## 一併記下：README 沒說「為什麼要用金鑰」

無金鑰的 `-hash` 就是**未加鹽的 sha256(值)**——實測 `sha256sum` 逐位元相同。README 說它「單向」，
而對 email 這種可猜的欄位，未加鹽的摘要用字典就能還原。**那正是「為什麼要用金鑰」的全部理由，
而那一頁從未給出這個理由**，於是讀者沒有依據去決定該不該用 `-keyfile`。

金鑰檔的要求（至少 16 bytes、怎麼產生）也只存在於**錯誤訊息**裡。那則訊息寫得比那一節好——它說出
下限、說出理由，並附上可直接貼的產生指令。這一輪最尖銳的一句觀察是回報者寫的：**csv2 的錯誤訊息
比 csv2 的 README 更像文件，而它們只有在你先犯一次錯之後才讀得到。**

The unkeyed digest is unsalted sha256 of the value, verified byte for byte against sha256sum.
The page calls it one-way and never says it is dictionary-reversible for a guessable column,
which is the entire reason to supply a key. The key file's requirements live only in an error
message -- one that is better written than the section, and reachable only by making a mistake.

---

# 第 82 回合（2026-09-07，加解密）—— 第 4 類**不是空的**

## LU. `--backup` 被 `-encrypt --in-place` 靜默忽略，明文就此消失（程式缺陷）

**狀態：已修（2026-09-07）——`runSelect` 現在在建立 sink 之前呼叫 `makeInPlaceBackup`，由 T254a／T254b／T254c 釘住。** / Status: fixed.

```sh
printf 'id,secret\n1,alpha\n2,beta\n' > b1.csv
head -c 32 /dev/urandom > key.bin
csv2 -encrypt secret -keyfile key.bin -i b1.csv --in-place --backup
```

實得：

```
rc=0   stdout=0 bytes   stderr=0 bytes
sha 前=6e2b9d50e4374b8b   後=c248cce2fffb5292
目錄內容：b1.csv key.bin        ← 沒有 b1.csv.bak
```

**對照組成立**：`csv2 -update 1:2 x -i c.csv --in-place --backup` 會建立 `c.csv.bak`。所以
`--backup` 本身是有效的，它只在這一條路上被忽略。

**這是這四個回合裡最嚴重的一個，而嚴重性不在於機率，在於不可逆。** 一般編輯弄丟備份，原值還在你
腦子裡或在版本控制裡；**加密弄丟備份，明文就真的沒有了**——那正是使用者打出 `--backup` 的理由。
而它 rc=0、兩條串流零位元組：沒有任何東西告訴他那個旗標沒有生效。

`--backup` is silently ignored by `-encrypt --in-place`: exit 0, nothing on either stream, the
plaintext overwritten and no `.bak` beside it. The same flag works for an ordinary edit. It
fails on the one path where losing the original is irreversible, which is the path the user
typed the flag for.

## LV. 「`KEYID` 標識那把金鑰，而它本身不是金鑰」對 `:enc:` 為假——那句是我寫的

**狀態：已修（2026-09-07）——README 現在用一張表分開兩種 KEYID，由 T254d 釘住。** / Status: fixed, pinned by T254d.

```sh
for i in 1 2 3 4 5; do csv2 -encrypt secret -keyfile k.bin -i d.csv -o e$i.csv; done
# KEYID：17186327 / 69c9d04d / 87f3729b / 1e1f43eb / d2d3914b   ← 同一把金鑰，五次全異
for i in 1 2 3; do csv2 -hash secret -keyfile k.bin -i d.csv -o h$i.csv; done
# KEYID：9e0e169e / 9e0e169e / 9e0e169e                          ← :hmac: 穩定
```

程式自己的錯誤訊息把設計說得很清楚：

> the key you gave derives 56a784c0 **against this file's stored salt**

那是一個對「金鑰 ＋ 每檔隨機 salt」取的指紋，因此它只在**單一檔案之內**標識那把金鑰。相信我那句話
的人，會寫一支「依 KEYID 把檔案分組、找出哪把金鑰開得了它們」的腳本——**那支腳本什麼也找不到，
而且每個檔案看起來都需要不同的金鑰。**

## LW. 標記的第四個欄位是 **salt**，不是 nonce——而我把它寫成 nonce，因此描述了一個壞掉的設計

**狀態：已修（2026-09-07）——改為 `name:enc:KEYID:SALT`，並明說真正的 nonce 是每格一個；T254e 釘住「相等性不洩漏」這個由它保證的性質。** / Status: fixed.

我在 2026-09-07 的第 81 回合修正裡寫下 `name:enc:KEYID:NONCE`。那個名字是我**從觀察猜的**，而程式
在它自己的兩則錯誤訊息裡都叫它 **salt**（「this header's **salt** has been altered」）。

**這比一個命名瑕疵嚴重。** 照我寫的讀，那是「一個 nonce 覆蓋整個欄位」的 ChaCha20-Poly1305——那是
**災難性的 nonce 重用**，任何只讀這一頁的安全審閱者都該據此否決它。真正的 AEAD nonce 是**每格一個**、
藏在各自的密文裡（回報者以「固定 28 bytes 的額外開銷（12 + 16）」與「相同明文得到不同密文」證明了
這件事）。

**實作是對的。文件描述了一個這支工具並不具有的、壞掉的設計。**

這是連續第二個回合，發現的是我前一輪「修正」時寫下的句子。第 80 回合是 LP（一個行不通的換算），
這一輪是 LV 與 LW。兩次的共同形狀：**我從觀察推出一個名字或一條規則，把它當成事實寫下，而程式
自己的錯誤訊息裡就有正確答案。**

The fourth field is the salt, not a nonce; the program says so in its own error messages. As
written the page describes one nonce covering a whole column under ChaCha20-Poly1305 -- textbook
catastrophic reuse -- which the implementation does not do. Second round running in which the
finding is a sentence I wrote while fixing the previous round, and both times the correct answer
was already in an error message I did not read.

## LX. `-encrypt` 沒有洩漏面說明，而 `-hash` 有

**狀態：已記載（2026-09-07）——新增一段洩漏面說明，並寫出 `--in-place`／重複加密／對未加密欄位解密的行為。** / Status: documented.

`-encrypt --in-place` 可用但沒有記載（保護那一節的每個範例都用 `-o`）；對已加密的欄位再加密會被
拒絕（訊息清楚，未記載）；對「未加密」或「已雜湊」的欄位解密的行為未記載。而最需要的是一段與
`-hash` 同等水準的洩漏面說明：密文長度是明文長度加 28 且沒有 padding、空儲存格分辨得出來、其他
欄位與紀錄數與列序都是明文、欄位名稱本身也是明文——以及**相等性不會洩漏**，那正是它相對於 `-hash`
的具體優勢，而現在讀者只能自己發現。

---

# 第 83 回合（2026-09-07，稽核記錄）—— 第 4 類再度不空

## LY. 稽核記錄裡的指令回音會吞掉 `--value-file`／`--value-stdin`，記下一個沒有發生過的指令（程式缺陷）

**狀態：已修（2026-09-07）——例外依旗標名稱而非「看起來像旗標」，由 T255a／T255b 釘住（後者確保 `-5` 這種值仍被遮蔽）。** / Status: fixed.

```sh
csv2 -log a1.log -update 1:license --value-file val.bin -i v.csv2 --in-place
# 記成： -update 1:license <value> /path/val.bin -i ... --in-place

printf 'GPL' | csv2 -log a2.log -update 1:license --value-stdin -i v.csv2 --in-place
# 記成： -update 1:license <value> -i ... --in-place

csv2 -log a3.log -update 1:license 'Apache' -i v.csv2 --in-place
# 記成： -update 1:license <value> -i ... --in-place        ← 與上一行逐字相同
```

**兩種壞法不同，而第二種比較嚴重。**

`--value-file`：那個旗標**消失了**，而它的路徑以明文懸在後面，讀起來像是 `-update` 的第三個位置
參數。記下來的命令列不是跑過的那一個，連語法形狀都不是。

`--value-stdin`：那個旗標被換成 `<value>`，後面什麼都沒有——於是**這筆紀錄與「用字面值更新」那一筆
逐字相同**。稽核軌跡分不出「值從 stdin 來」與「值就寫在命令列上」，而那正是它存在要回答的問題之一。

那個遮蔽器看來是「無條件替換 `-update` 位址後面的那個 token」，沒有先看它是值還是旗標。對一個普通
的字面值，那沒有害處；對這兩個旗標，它產生的是 (i) 不忠實的轉錄、(ii) 丟掉了一個實質改變執行方式
的旗標，以及 (iii) 在一個「什麼都沒被遮蔽」的位置暗示發生過遮蔽。rc=0，兩條串流都空的。

**這條與 LU 是同一種**：一個宣稱自己在保護你的機制，在它最該生效的地方安靜地沒有生效。

The log's invocation echo blanket-replaces the token after the `-update` address without
checking whether it is a value or a flag. `--value-file` vanishes and leaves its path dangling
as a positional argument; `--value-stdin` vanishes entirely, making that record byte-identical
to a literal-value update. The trail cannot answer one of the questions it exists to answer.

## LZ. `--dry-run` 搭配 `-log` 會寫入檔案，而兩份 README 都說它「不寫入任何檔案」

**狀態：已修（2026-09-07，文件）——行為不變，句子改為「不寫入任何**資料**檔」並說明 `-log` 會記下預覽；T255c 同時釘住兩半。** / Status: documented; T255c pins both halves.

```sh
csv2 -log dr.log -update 1:license 'NEVER' --dry-run -i d.csv2 --in-place
```

資料檔前後不變（正確）。**log 檔變了**（`e3b0c442…` → `dbe8fd1d…`），而它新增的內容包含你要求它
不要寫的那個值：

```
INFO  update 1:license: "seed" -> "NEVER"
INFO  dry run: 1 change(s), wrote nothing
```

**那行「wrote nothing」就寫在一個剛剛被寫入的檔案裡。**

英文寫的是「writes nothing」，中文更強：「**且不寫入任何檔案**」。

行為本身**大概是對的**——你會希望「預覽過什麼」留下軌跡——錯的是那個句子。它該說的是：不寫入任何
**資料檔**；若給了 `-log`，那次預覽仍會被記錄。

## MA. 「在 `--json` 底下，拒絕會是一個 JSON 錯誤物件」對編輯的拒絕拿不到

**狀態：已修（2026-09-07，文件）——明說編輯不能搭配 `--json`，那張表後面的重複承諾已移除；T255d 釘住。而這一次那張表的**每一列都重新量過**，不只改被指出的那一項——那是 mistakes 4.6 的矯正措施。** / Status: documented; every row of that table was re-measured this time, not just the one reported.

```sh
csv2 -update 1:license 'x' -i p.csv2 --in-place
# csv2: -update 1:license targets a column this file declares transformed; ...

csv2 --json -update 1:license 'x' -i p.csv2 --in-place
# {"error":{"code":"conflicting-options","message":"--json is an output shape and an edit writes CSV ..."}}
```

**加上 `--json` 會把真正的錯誤蓋掉，換成 `conflicting-options`。** 於是那個保護拒絕以機器可讀的形式
**取不到**——而那句承諾就寫在**編輯**那一節裡，「什麼時候該停止使用它」那張表還再說了一次：
「以程式分辨不同的拒絕，靠的是 `--json` 錯誤物件」。

**那張表這是第三次被抓到有錯的一列**（前兩次是 LN 的「限定一欄搜尋」與那個 `-count`）。三次都是
同一個形狀：一句對「它被寫下來的那一天」為真的話，在功能改變之後沒有人回去重跑它。

## MB. `-log` 的格式完全沒有記載，而且沒有任何一句話說它含有明文儲存格資料

**狀態：已記載（2026-09-07）——加入真實的三行輸出範例、格式說明，以及「那份記錄含明文、以 0644 建立、保護欄位不會保護它」的警告。** / Status: documented with a real sample.

整份 README 對它只有一句：「`-log` appends timestamped operation records」。沒有任何一行範例輸出，
而這份 README 在別處對「展示真實輸出」是嚴謹的。

更要緊的是：`-update`、`-update-where`、`-delete`、`-delete -cell` 都會把**明文的值**寫進那個檔案，
`-delete N` 會寫進**一整列**連同欄名；讀取指令也會被記錄，包含 `-contains` 的搜尋字串。檔案以 `0644`
建立。

**收容 `-log` 的正是那一節，仔細列出了「一個加密欄位會洩漏什麼」——而它沒有提到隔壁那個檔案裡放著
明文。**

## MC. `-hash` 會標記 `.csv2` 的**兩列**標頭

**狀態：已記載（2026-09-07），由 T255e 釘住。** / Status: documented, pinned by T255e.

```
pkg,license:hmac:49dd4744
名稱,授權:hmac:49dd4744
```

README 記載了標記，但沒說一個雙標頭檔案的兩列都會被標記。

---

# 第 84 回合（2026-09-07，索引）—— 第 4 類是空的，而索引那一節是全書照顧最少的一節

## MD. `CSV2_INDEX_MIN_BYTES` 被記載為「建立 sidecar 的最小檔案大小」，而 `--build-index` 完全不理它

**狀態：已修（2026-09-07，文件）——表格改為「**自動**建立的最小大小；`--build-index` 不理會它」，由 T256a 釘住。**

```sh
CSV2_INDEX_MIN_BYTES=999999999 csv2 --build-index -i b.csv   # 2.7 MiB 的檔案
# index built: 60000 records, stride 256, 235 grid points     ← 照樣建了
```

那個變數管的是**自動**建立，而**自動建立整件事沒有被記載**。因此就這一頁的現況而言，那句話描述的
恰好是它唯一不適用的那條路。回報者為了「跨過一個在那條路上並不存在的門檻」，特地造了一個 21.9 MiB
的檔案。

行為本身站得住——明確的要求勝過啟發式，那是對的設計。錯的只有那個句子。

## ME. 自動建立 sidecar 沒有被記載，而它會發生：`-tail` 與 `-update --in-place`

**狀態：已記載（2026-09-07）——列出哪些動詞會、哪些不會，並說明它是靜默的；T256b／T256c 釘住兩半。**

門檻之上（`CSV2_INDEX_MIN_BYTES=1000000`，檔案 2.7 MiB）：

| 動詞 | 是否寫出 `.index` |
|---|---|
| `-r`、`-count`、`-head`、`-mid`、`-get`、`-contains` | 沒有 |
| **`-tail`** | **會** |
| **`-update … --in-place`** | **會** |

而且沒有任何聲音：`-tail` 的 stderr 是 **0 bytes**、rc=0。

**README 只為 `-count` 說了「兩種情況都不會寫 sidecar」**——那句話邀請讀者把它當成通則。它不是。
一個在 500 MB 的 CSV 上跑 `-tail` 的人，會在他的資料旁邊得到一個他沒有要求的檔案，而兩條串流
都沒有提到它。

## MF. 壞掉的 sidecar 會**靜默地**被丟棄，而 README 只說「discarded in favour of a scan」

**狀態：已修（2026-09-07，文件）——加上 **silently**、說明後果，並指向 `-debug`；T256d 釘住「靜默」與「答案不變」兩半。**

```sh
printf 'X' | dd of=b.csv.index bs=1 seek=200 conv=notrunc
csv2 -mid 500,500 -i b.csv
# rc=0   stdout=500,aaaa...   stderr=0 bytes
```

那句話可以讀成兩種意思：「它會告訴你，然後掃描」或「它就只是掃描」。**是第二種。**

**這是這一輪最有後果的歧義**，因為它正是這棵樹存在所要防的那個形狀：一次執行以 0 結束、兩條串流
都不印任何東西，而它正在做的不是你以為的那件事。一個為了速度而建索引的人，可能因為一次 mtime 變動
就失去它而永遠不知道——他的讀取仍然正確，只是慢上數百倍。

一個字就能修：**silently** discarded，並指向 `-debug`。

## MG. 沒有任何一頁說得出「怎麼分辨快路徑與慢路徑」

**狀態：已記載（2026-09-07）——展示 `-debug` 的真實輸出，並說明 `read_bytes` 對 `file_bytes` 才是那個證據；T256e 釘住。**

答案是 `-debug`，而它的輸出從未被展示：

```
index hit
metrics: read_bytes=65536 file_bytes=2808905 peak_rss_bytes=9404416
```

`-debug` 只在稽核記錄那一節被提到一次，「索引與效能」那一節沒有交叉引用它。回報者是**用猜的**
找到這件事，而那正是任務 2（「證明快路徑真的生效」）唯一可能的答案。

## MH. 其餘四項，全部只能靠執行才知道

**狀態：已記載（2026-09-07）——編輯會維護索引、`--verify-index` 不與資料比對、無法使用的 sidecar 留在原地、`--build-index` 與 `--no-index` 互斥；T256f 釘住後兩項。**

- **編輯會維護索引**——而那一頁從未提過。編輯那一節完全沒有提到 sidecar；唯一的痕跡是 90 行之後
  那張表裡關於**並行**追加的一個子句，它藉由描述「維護失敗的情況」暗示了維護存在。照這一頁的字面
  讀，安全的假設是「每次編輯都讓索引失效」——那會讓這個功能對一個正在被編輯的檔案幾乎無用。
  事實相反，而且是好消息。
- **`--verify-index` 不與資料比對**。README 說它「performs a full validation」。你只能從**失敗**
  訊息學到真相：「It was not compared against the data」。那句話屬於功能說明，不屬於錯誤訊息。
- **`--build-index` 與 `--verify-index` 成功時的輸出從未被展示**，因此 `stride` 與 `grid points`
  是兩個只在執行期出現的未定義名詞。
- **`--build-index --no-index` 是硬錯誤**（訊息清楚），未記載。而 `--no-index` 的「停止**寫入**」
  那一半，對一般讀取沒有可觀察的意義——因為一般讀取本來就不寫。

---

# 第 85 回合（2026-09-07，串流）—— 第 4 類有一個**效能**缺陷

## MI. `-tail N` 的成本是 O(紀錄數 × N)（程式缺陷）

**狀態：已修（2026-09-07）——改成真正的環（固定容量＋head 索引）。20 萬筆上 N=16000 從 2.15 秒降到 0.19 秒，且不再隨 N 變化。T257a 量的是**形狀**（同檔兩個 N 的比值）而不是秒數，並已在舊實作上驗證它會失敗（0.042 對 0.217，比值 5.2 > 門檻 4）。T257b 對上系統 `tail(1)` 比對位元組——一個會漏掉紀錄的環仍然會很快。**

```sh
# 20 萬筆的檔案
csv2 -tail 1000  -i f.csv --no-index   # 0.26s
csv2 -tail 2000  -i f.csv --no-index   # 0.35s
csv2 -tail 4000  -i f.csv --no-index   # 0.71s
csv2 -tail 8000  -i f.csv --no-index   # 1.22s
csv2 -tail 16000 -i f.csv --no-index   # 2.15s
```

N 加倍、時間就加倍，而它本來根本不該取決於 N。回報者在 300 萬筆的檔案上量到
**`-tail 16000` 比讀完整個檔案慢十二倍**，而它給的是一個嚴格更小的答案；`-tail 100000` 在他的
時間內沒有跑完。

起因：那個變數叫 `tailRing`，而它是一個 `Array`，每超過第 N 筆就 `removeFirst()`——Swift Array 的
`removeFirst()` 會搬移其餘每一個元素。**名字描述的是意圖，程式做的是另一回事**，而這個專案的
註解與名稱一向可靠，於是沒有人去看那一行。

**沒有任何東西回報過它，因為每一個答案都是對的。** 這是「看起來成功」的另一個面向：不是錯的
結果，是對的結果加上一個沒有人在量的成本。`CSV2_MAX_BUFFER_RECORDS` 的預設值是 1,000,000 並被
記載為「正是這個緩衝的上限」——那一頁把一個「以耐心計算差了三個數量級才到得了」的值描述成一個界限。

`-tail N` cost O(records x N) because `tailRing` was an Array with `removeFirst()`, which shifts
every remaining element. The name has said "ring" since it was written. Nothing reported it
because every answer was correct -- this is the other face of "looks like it succeeded": not a
wrong result, but a right result at a cost nobody was measuring.

## MJ. 「`--headers 1|2` 對 `.csv2` 會被拒絕」是錯的——被拒絕的是**不一致**

**狀態：已修（2026-09-07，文件），由 T257d 釘住四種組合。**

```sh
csv2 -r --headers 2 -i two.csv2   # rc=0   ← 一致，被接受
csv2 -r --headers 1 -i one.csv    # rc=0   ← 一致，被接受
csv2 -r --headers 1 -i two.csv2   # rc=1   ← 不一致，被拒絕
csv2 -r --headers 2 -i one.csv    # rc=1   ← 不一致，被拒絕
```

真正的規則是「不一致的 `--headers` 會被拒絕，一致的是一個被接受的無操作」。

**周圍的論證讓這個錯誤更糟，而不是更好**：那一段建立了一個乾淨的二分法——`0` 特殊，因為副檔名
蓋不過它；`1|2` 被拒絕，因為副檔名蓋得過。那個框架是假的。而緊接在它下面的錯誤範例展示的正是
「不一致」那個情況，**它是對的**——於是唯一錯的東西是它上面那段散文。兩個語言版本帶著相同的錯誤，
所以那不是翻譯失誤。

## MK. 沒有任何地方說哪些動詞拒絕 stdin

**狀態：已記載（2026-09-07）——`-count` 與 `--in-place` 拒絕 stdin；T257e 釘住。**

```sh
csv2 -count -si --headers 1 < one.csv
# csv2: -count needs -i FILE      rc=1
```

`-count` 列在讀取選項裡、沒有任何但書，而它自己那一段還在討論「有索引與沒有索引時的複雜度」
——那些都沒有讓人預期到這件事。`--in-place` 有同樣的缺口（`--in-place needs -i FILE`）。

那一頁有一整節談 stdin、也有一整份讀取動詞清單，而**沒有任何東西把兩者連起來**。

## ML. 「經由 stdin 編輯」這件事本身沒有被記載

**狀態：已記載（2026-09-07）——含範例，並說明 `--in-place` 不可用、目的地是必要的；T257e 釘住。**

`-si` 只出現在「輸出格式與串流」那一節；整個編輯那一節用的都是 `-i FILE --in-place`。
一次編輯可以讀 stdin 並寫到 `-o FILE` 或 `-so`、`--in-place` 在那裡不可用、而目的地變成**必要的**
——三件事都沒有寫下來。實測 `csv2 -update 1:1 X -si --headers 1 -so < one.csv` 正常運作。

## MM. 兩件與「昨天剛寫的句子」有關的事

**狀態：已記載（2026-09-07）——串流那一節現在寫出「管線永遠單執行緒」與「`file_bytes=0` 讓那個比較在管線上失去意義」。**

- **stdin 是單執行緒的**。`-debug` 會說 `single-threaded: stdin`。README 說 `-contains`
  「在格式與門檻允許時」可以平行；管線永遠不允許，而那不在所列的條件裡。
- **`-debug` 的證據配方在管線上無效**。我在第 84 回合寫下「`read_bytes` 對上 `file_bytes` 就是
  那個證據」；在 stdin 上 `file_bytes=0`，於是那個比較是拿來跟零比。

**這是連續第三個回合，發現的是前一輪修正裡寫下的句子**（第 80 回合 LP、第 82 回合 LV/LW，
現在是 MM）。三次的共同形狀不是「寫錯」，是**寫得太一般**：我把一個在「我當時手邊那個情況」為真
的句子，寫成了沒有條件的通則。

Third round running in which a finding is a sentence written while fixing the previous round.
The shape is not "wrong" but "stated too generally": a sentence true of the case in front of me,
written without the condition that made it true.

## 附記：我自己的量測又錯了一次（mistakes 第 1 條，第十三次）

驗證 MJ 時我寫的是：

```zsh
"$C" -r ${=x} >/dev/null 2>&1
printf '  %-28s rc=%s\n' "${x%% -i*}  $(basename ${x##*-i })" "$?"
```

四個情況全部回報 `rc=0`，於是我一度以為 MJ 不成立。**那個 `$?` 是 `basename` 的。** 參數列裡的
命令替換會執行一個指令並重設 `$?`，而它排在 `"$?"` 前面。

與 2026-09-06 那次 `| head -2` 是同一條、不同機制：那次是管線，這次是**同一個參數列裡的命令替換**。
判準因此要再放寬一格：**要判斷一個指令的成敗，`$?` 必須是它之後執行的第一件事**——不只是「不要放進
管線」，而是「中間不要有任何會執行東西的展開」。修法是立刻存進區域變數：`local rc=$?`。

---

# 第 86 回合（2026-09-07，編輯動詞）—— 第 1 類與第 4 類**都是空的**

這是第一個「文件沒有寫錯任何一句話」的回合。所有發現都是**沒寫**與**不清楚**——而其中第一項有
資料遺失的半徑。

## MN. `-delete a,b` 是包含兩端的**範圍**，而 README 只展示過 `-delete 4`

**狀態：已記載（2026-09-07）——兩種寫法並列展示，並說明「兩者都以 0 結束、都不印任何東西」；T258a 同時斷言兩種、T258b 釘住那份沉默。**

```sh
printf 'name\nalpha\nbravo\ncharlie\ndelta\necho\n' > t.csv
csv2 -delete 2,4 -i t.csv --in-place
# rc=0   stdout=0 bytes   stderr=0 bytes
# 剩下：alpha echo          ← charlie 也不見了
```

想刪掉第 2 與第 4 筆的人，手上有兩種寫法：

| 寫法 | 結果 |
|---|---|
| `-delete 2 -delete 4`（重複旗標） | alpha charlie echo ← 他要的 |
| `-delete 2,4`（逗號） | alpha echo ← **中間那一筆被一起刪掉** |

**兩種寫法都沒有被記載。** README 只有 `-delete 4`。於是一個有兩筆要刪的讀者，是在擲硬幣：一面
做他想要的事，另一面**安靜地**把中間的全部刪掉——rc=0、兩條串流都不印任何東西。

**這個行為本身站得住**：逗號在 `-mid a,b` 就是包含兩端的範圍，`-delete a,b` 與它一致。回報者因此
**沒有**把它歸進第 4 類，而那個判斷是對的。**它是一個文件缺口，而那個缺口的半徑是資料遺失。**

`-delete a,b` is an inclusive range, consistent with `-mid a,b`, and neither that form nor the
repeated-flag form is documented -- so a reader with two records to delete has a coin flip
between the syntax that does what they meant and one that silently takes everything between.

## MO. 「一次可以給好幾個編輯動詞」從未被明說

**狀態：已記載（2026-09-07），由 T258d 釘住——而那個案例斷言的是「紀錄號指的是原始輸入」，那才是這件事真正的內容。**

「所有索引都以原始輸入為準，並在一次通過中套用」**暗示**了它，但編輯那一節的九行範例是九次
各自獨立的單動詞執行，沒有任何一行示範兩個動詞。實測 `-insert 2 'NEW' -delete 4` 正常運作，
且索引確實以原始輸入為準。

## MP. `-insert N` 的語意沒有寫，而 `-insert count+1` 會被拒絕

**狀態：已記載（2026-09-07），由 T258c 釘住兩半。**

`csv2 -insert 4 'a,b,c'` 可以讀成「新紀錄**成為**第 4 筆」或「插在第 4 筆**之後**」。實測是前者。
而 `-insert 6` 在一個 5 筆的檔案上被拒絕（訊息清楚），所以「用 `-insert count+1` 來追加」這條看起來
合理的路走不通——那一頁沒有說，只有執行期的錯誤訊息說了。

## MQ. 「All indexes refer to the original input」裡的 index 與 sidecar 撞名

**狀態：已修（2026-09-07）——改為 record numbers，並補上一個具體例子。**

在**這一份** README 裡，「index」壓倒性地指的是 `.index` sidecar——它有一整節。而這句話是任務 3 與
任務 4 的答案，它該用那個沒有歧義的詞：**record numbers**。回報者自陳第一次讀時把它解析成
「關於 sidecar 是否過期的宣稱」。

## MR. 格式表的「other or none」那一列從未指名一個具體副檔名

**狀態：已修（2026-09-07）——改為「other (`.txt`, `.log`, …) or none」。**

`.txt` 與 `.md` 都是「其他」，而 `.md` 被獨立成另一列、行為完全不同——於是「other」這個字在默默地
做事。讀者只能假設 `.txt` 落在那一列（它確實是）。

---

# 第 87 回合（2026-09-07，欄位操作）—— 這一系列最嚴重的程式缺陷

## MS. 結構性編輯與欄位定址併用時，**寫進錯的欄位**（程式缺陷，靜默資料損壞）

**狀態：已修（2026-09-07）——留下一份「抵達時的標頭」供位址解析用，因為紀錄那一側本來就保持輸入形狀到最後。同一個修正解掉了三個症狀：寫錯欄、被靜默丟棄的編輯（現在正確拒絕）、以及那句「the file has 4 columns」的假範圍錯誤。T259a–T259f 釘住六種情形，含反方向的 `-add-column` 與「不可退化」的常規路徑。**

```sh
printf 'a,b,c,d,e\nv1,v2,v3,v4,v5\n' > x.csv
csv2 -delete -col a -update 1:d 'CHANGED' -i x.csv --in-place
```

實得：

```
rc=0   stdout=0 bytes   stderr=0 bytes
b,c,d,e
v2,CHANGED,v4,v5          ← CHANGED 落在 c 欄
```

應為 `v2,v3,CHANGED,v5`。**對照組成立**：單獨 `-update 1:d 'CHANGED'` 正確地改到 `d`。

每有一次「發生在目標之前的結構性變動」，就偏移一格；`-delete -col`（往下移）與 `-add-column`
（往上移）兩個方向都會，`.csv` 與 `.csv2` 都會，`-update` 與 `-delete -cell` 都會。

**三個衍生後果，每一個都比上一個更難察覺：**

1. **當偏移後的索引正好落在「那個被刪掉的欄位」上，那次編輯被完全靜默地丟棄**——輸出與
   「只做刪除」的執行逐位元相同，rc=0。使用者要求的改動沒有發生，而沒有任何東西說。

2. **數字位址的範圍檢查用的是「刪除之後」的欄數。**
   ```
   csv2 -delete -col 2 -update 1:5 'X' -i x.csv --in-place
   csv2: column 5 is out of range; the file has 4 columns
   ```
   **那個檔案此刻有 5 欄。** 4 欄是一次還沒發生的編輯之後的事。合起來看：
   **在任何「同時刪掉一欄」的執行裡，一個檔案的最後一欄都無法被正確更新**——數字寫法會以一句
   不成立的敘述報錯，欄名寫法會靜默寫錯。

3. **`-log` 把那次寫錯的欄位記成正確的**，在同一行印出目標的**名字**與另一欄的**舊值**：
   `update 1:d: "v3" -> "CHANGED"`。稽核軌跡因此為那次損壞背書。

## MT. 「Several may be given in one invocation」是我 2026-09-07 寫下的，而程式做不到

**狀態：那句話現在**為真**（MS 已修），但它在寫下的那一刻不是。記為 mistakes 第 4 條第七次：推廣一個觀察，與量測那個推廣，是兩件事。**

那句話是第 86 回合的修正加進去的，沒有任何限定，涵蓋全部六個編輯動詞。它承諾了一種
**程式並不具備**的可組合性。

**這是連續第四個回合，發現的是前一輪修正裡寫下的句子**（第 80 回合 LP、第 82 回合 LV/LW、
第 85 回合 MM，現在是 MT）。而這一次不同於前三次：前三次我寫的是「太一般的真話」，這一次我寫的
是一句**假話**——我從「`-insert 2 X -delete 4` 可行」推廣到「幾個動詞都可以一起給」，而我沒有測
結構性動詞與欄位定址的組合。

**推廣一個觀察，與量測那個推廣，是兩件事。**

## MU. 欄位定址的其餘缺口

**狀態：已記載（2026-09-07）——`-add-column N NAME VALUE` 的三個參數與位置語意、單標頭與雙標頭的差別、標題會依逗號切開且無跳脫、`-delete -col` 可重複，以及「任何接受欄號之處都可用欄名」。**

- **`-add-column` 在單標頭 `.csv` 上的用法沒有範例**，只有 `.csv2` 那一個；單一標題的寫法只能猜。
- **`-add-column` 的第三個參數是什麼從未說明**——那是寫進每一筆既有紀錄的預設值。
- **`-add-column` 的位置 N 是什麼意思沒有寫**（之前／之後／成為第 N 欄）。
- **`-delete -col` 與 `-update` 可以用欄「名」定址這件事沒有寫。** `-get 1:license` 是全書唯一一個
  在位址裡出現名字的地方，而它是**讀取**。名字在每個地方都能用——**而名字那條路正是壞掉的那條**。
  一個從未猜到「名字可以用」的讀者，是靠運氣而安全。
- **`-delete -cell` 與 `-delete -col` 從未被列在任何選項清單裡**，只在三行相鄰的範例裡被示範過。
- **`-add-column` 的標題參數會依逗號切開**，因此一個含逗號的標題沒有任何被記載的跳脫方式。

Combining a structural column edit with a column address writes to the WRONG column, silently:
exit 0, both streams empty, the intended cell untouched and a neighbour overwritten. When the
shifted index lands on the deleted column the edit is discarded entirely. The numeric range
check reports a column count the file does not yet have, so the last column of a file cannot be
correctly updated in any run that also deletes a column -- the numeric form errors with a false
statement and the name form corrupts in silence. `-log` then records the wrong write as right.

---

# 第 88 回合（2026-09-07，搜尋）—— 第 4 類是空的，而回報者明說「我不會為了看起來徹底而填充它」

那個回合的總評一針見血：**每一種文字輸出格式都被記載了，而 `-contains` 底下的每一種 JSON 輸出格式
都沒有。** 這一頁精確地告訴你「人類可讀的定位報告長什麼樣」，卻把「腳本真正依賴的那個形式」留給
你自己去執行才會知道。

## MV. README 展示了一段**不是這支程式會印出來的**主控台轉錄（文件寫錯）

**狀態：已修（2026-09-07）——改用真實 fixture 的實際輸出，並以 `…` 明確標示節錄。而 T113 也強化了：它原本只比對那一行 meta，因此「只展示七行中的一行」自始至終都通過——**一個範例可以逐行為真，而作為一份轉錄為假**。現在第一行命中也比對，且要求區塊「要嘛完整、要嘛標示節錄」。**

README 第 90–91 行，以 `$` 提示符呈現成一次完整的執行：

```
$ csv2 -contains busybox --json -i test/fixtures/TARGET_PACKAGES.csv
{"meta":{"records":21,"matched":3}}
```

實測同樣的旗標組合印出**四行**（在較大的檔案上更多）：

```
{"meta":{"format":"csv","headers":1,"fields":2,"header":["pkg","license"]}}
{"record":1,"field":1,"header_en":"pkg","value":"zlib","line":2}
{"record":2,"field":1,"header_en":"pkg","value":"zstd","line":3}
{"meta":{"records":3,"matched":2}}
```

那段轉錄**只保留了最後一行，而沒有任何省略號**。**這是這一頁裡最可能造出一個壞掉的解析器的東西**，
因為它是全書唯一展示過的 `-contains --json` 輸出——而它與 570 行之後的「範例」那一節**直接矛盾**，
那一節用粗體警告 `--json` 會輸出**兩行** metadata，並說「一個把每一行都當成紀錄的解析器，第一行就
會撞上第一則」。

## MW. `-contains --json` 的紀錄形狀與 `-r --json` **完全不同**，而它從未被記載

**狀態：已記載（2026-09-07），由 T260b 釘住——那個案例同時斷言「有哪些鍵」與「**沒有** `fields`」，因為後者才是弄壞腳本的那一半；T260c 釘住 `-C` 之下的形狀變化與 `match` 旗標。**

```
-r --json        ：{"record":1,"line":2,"fields":{...}}
-contains --json ：{"record":1,"field":1,"header_en":"pkg","value":"zlib","line":2}
```

一筆對應一個命中的**儲存格**，而且**完全沒有 `fields` 物件**。一個照文件、對著 `.fields` 寫出來的
腳本，會在每一行拿到 `undefined`。

而在 `-A/-B/-C` 之下它又變回 `-r --json` 的形狀，並**多出一個 `"match": true|false`**——那是以程式
分辨「命中」與「它的上下文」的唯一方法，同樣未記載。

## MX. 定位報告的跳脫規則沒有記載

**狀態：已記載（2026-09-07），由 T260d 釘住 TAB 與換行兩種。**

實測：TAB → `\t`、換行 → `\n`、反斜線 → `\\`。

那一頁**花了篇幅解釋「為什麼這份報告用 TAB 分隔而不是 CSV」**，然後從未說明「那個分隔符自己受什麼
保護」。那正是「精確到腳本可以消費」所需要的資訊，而它不在。

## MY. 六件只能靠執行才知道的事

**狀態：已記載（2026-09-07）——`-A/-B/-C` 取代報告、`--` 分隔、三個旗標都需要 `-contains`、`.csv2` 欄名只能用英文列、沒有命中仍以 0 結束、`--a1` 的格式；T260e／T260f 釘住其中兩項。**

- **`-A/-B/-C` 會把輸出從定位報告換成整筆紀錄。** 選項清單只寫「命中前後的紀錄上下文」，沒有說它
  改變了輸出形態。
- **不相鄰的上下文群組之間有一行 `--`**，而重疊的群組會合併且沒有它。
- **`--filter`、`-A/-B/-C`、`--normalize` 全都需要 `-contains`。** 那一頁只為 `--search-*` 那一組
  說了這個要求，這暗示其餘的沒有。三者都會被拒絕，訊息都很好。
- **`.csv2` 的欄名只能用英文那一列。** `--search-column 授權` 會被拒絕，訊息會列出英文欄名。
- **一次沒有命中的搜尋以 0 結束。** 從未寫出來。任何把 `grep` 的慣用法搬過來的人
  （`if csv2 -contains …; then`）會在每一個檔案上得到偽陽性。
- **`--a1` 的輸出格式從未展示**：`2:2 [B3]`。

## MZ. `--normalize` 會**移除**一個命中，而措辭沒有暗示這件事

**狀態：已記載（2026-09-07），由 T260g 釘住——含 ASCII 對照組，那是證明「不是旗標本身壞掉」的東西。**

```sh
printf 'name\nJos\xcc\x81e\n' > n.csv        # NFD：s 之後接一個結合用尖音符
csv2 -contains Jos -i n.csv                  # 命中
csv2 -contains Jos --normalize -i n.csv      # 沒有命中
```

**這是正確的 Unicode 行為**：`Jos` + U+0301 的 NFC 是 `Jo` + `ś`(U+015B) + `e`——「s」這個字母在
正規化之後不再存在，因此 `Jos` 真的不是子字串。純 ASCII 的檔案不受影響，那證明不是旗標本身壞掉。

（我一度懷疑回報者把一個缺陷歸錯類，親手查證之後是**他對、我錯**。記在這裡，因為「懷疑一份回報」
與「查證它」之間的差別，正是這份流程的第 8 條。）

但那個措辭——「compare search text in NFC」——讀起來像是「只有搜尋字串會被正規化」，而**兩邊都會**；
它也邀請人讀成「不管有沒有重音都找得到」，而那是假的。**一個可能讓命中變少的旗標，需要一句話說
出這件事。**

---

# 第 89 回合（2026-09-07，格式判定）—— 一次修正在同一段裡留下了兩句假話

## NA. 我 2026-09-07 的修正，修掉了被指出的那一句，留下它旁邊的兩句（文件寫錯）

**狀態：已修（2026-09-07）——那一段改寫成一張四列的表，明說 `--headers 0` 在每種副檔名上的意思；T261a／T261b 釘住「都被接受」與「意思不同」兩半。記為 mistakes 4.8：**重新量測的單位是「段落」**。**

第 85 回合（MJ）指出「`--headers 1|2` 對 `.csv2` 會被拒絕」是錯的，我把它改成了「拒絕的是不一致」。
**同一段裡另外兩句我沒有重新量。** 兩句都是假的，而且**彼此矛盾，相距四行**：

```sh
csv2 -r --headers 0 -i one.csv    # rc=0
csv2 -r --headers 0 -i two.csv2   # rc=0
csv2 -r --headers 0 -i m.md       # rc=0
csv2 -r --headers 0 -si < one.csv # rc=0
```

1. **「`0` 則無論副檔名說什麼都會被拒」——假。** 四種都以 0 結束。
2. **「它也是唯一一個『會宣告的副檔名蓋不過去』的值」——對 `.csv`／`.csv2` 為假。** 實測：

```sh
printf 'a,b,c\n1,2\n' > ragged.csv
csv2 -r --headers 0 -i ragged.csv
# csv2: record 2 (line 2) has 2 fields but the header has 3; ...
```

`.csv` 搭配 `--headers 0` **仍然依逗號切割並強制欄數**——它不是逐行模式。那個副檔名確實蓋過去了。
只有 `.md` 那一句是真的。

**這是 mistakes 4.6 的重演，但這一次的範圍更小、也因此更難原諒**：上一次我沒有重新量一張表的其餘
各列，這一次我沒有重新量**同一段落裡的下一句**。

## NB. 我第 83 回合寫的 meta `fields` 規則，兩半都是假的

**狀態：已修（2026-09-07，文件）——`fields` 是**標頭的寬度**，0 表示「沒有標頭列」而非「不固定」；T261e 釘住。**

我寫的是：「meta 行的 `fields` 是每筆有幾個欄位：三欄的 CSV 是 3，而 `.lines` 檔是 0，因為那裡的
欄數不固定。」

```sh
csv2 -r --json --headers 0 -i one.csv     # {"meta":{"format":"csv","headers":0,"fields":0}}
csv2 -r --headers 0 -i ragged.csv         # 拒絕：has 2 fields but the header has 3
```

一個三欄的 CSV 以 `--headers 0` 讀，回報 `fields:0`——**而它的欄數是固定的**，同一次組態下不符會被
拒絕。**「3 代表三欄」與「0 代表不固定」在同一次執行上同時失效。**

## NC. 一則拒絕訊息指名了「一個那次執行宣告不存在的標頭」（程式缺陷）

**狀態：已修（2026-09-07）——`checkFieldCount` 加上 `headerRows`，零列標頭時訊息改指名第 1 筆；T261c／T261d 同時釘住兩種情況。**

```sh
csv2 -r --headers 0 -i ragged.csv
# csv2: record 2 (line 2) has 2 fields but the header has 3
```

那次執行說了**零列標頭**。第 1 筆是**資料**。訊息該指名的是第 1 筆，不是「the header」。

## ND. `fields:0` 與「欄數正被強制」同時成立（程式缺陷）

**狀態：改判為文件問題（2026-09-07）。** meta 行在任何紀錄之前送出，那時「被強制的寬度」還不存在，因此 `fields` 只能是標頭的寬度。程式沒有錯，是我把那個欄位的意義寫錯了——見 NB。

NB 的另一面：`--json` 回報 `fields:0`，而 NC 證明形狀被釘在 3 且不符會被拒。**一個信任 `fields`
的消費端會把它的列開錯大小。** 回報「0 表示不固定」而同時強制 3，是自相矛盾的。

## NE. 「a file with one column」被用來描述一個兩欄的檔案（程式缺陷）

**狀態：已修（2026-09-07）——訊息改為「is a Markdown separator row **and has one field**」；T261f 釘住，並斷言舊措辭不再出現。**

```sh
printf 'pkg,version\n套件,版本\n|---|---|\n' > t.csv2
csv2 -r -i t.csv2
# csv2: record 3 (line 3) is a Markdown separator row in a file with one column, ...
```

**那筆紀錄只有一個欄位；那個檔案有兩欄。** 對照組證明兩個檢查是分開的：同一個檔案裡一個非
Markdown 的單欄位紀錄，會得到正確的「has 1 fields but the header has 2」。

（順帶：那則正確的訊息寫的是「has 1 **fields**」。）

## NF. 三件關於副檔名的事沒有記載

**狀態：已記載（2026-09-07）——不分大小寫、最後一個副檔名勝出（`--backup` 的 `.bak` 因此不是 CSV）、`"lines"` 這個字面值、`-o` 的副檔名也宣告格式；T261g 釘住前兩項。**

- **副檔名比對不分大小寫**：`UP.CSV` 讀成 `csv`。
- **多重副檔名時最後一個勝出**：`b.csv.bak` 讀成 `lines`。**這件事對 `--backup` 產生的 `.bak` 檔
  正好要緊**——那些檔案不會被當成 CSV 讀回來。
- **`meta.format` 裡的字面值 `"lines"`**：格式表的第四列沒有名字，而 `--json` 會輸出
  `"format":"lines"`，散文也用「`.lines` 檔」的說法，彷彿那是一個副檔名。任何依 `meta.format`
  分支的人只能用猜的。
- **`.csv2` 搭配 `--headers 0` 會留下 `"format":"csv2"` 而 `"headers":0`**——一個文件從未展示過的
  組合，而一個依 `format` 判斷的消費端不會預期它。

## NG. 「write the records out and read them back in」讀起來像 csv2 會代勞

**狀態：已修（2026-09-07）——那一列現在說出「寫到無副檔名的路徑、自己寫第二列標頭、再讀回來」。**

那是「什麼時候該停止使用它」裡 `.csv`→`.csv2` 的替代方案。它實際的意思是：把紀錄倒出來、**在你的
shell 裡自己組出第二列標頭**、再讀回去；而且中間那個檔案**必須沒有副檔名**。錯誤訊息把兩件事都說
了，README 兩件都沒說。

---

# 第 90 回合（2026-09-07，錯誤與退出碼）—— 這棵樹最核心的那個承諾是假的

## NH. 「stdout remains empty, so failures can be handled safely in a pipeline」——假（文件寫錯）

**狀態：已修（2026-09-07，文件）——那個承諾被移除，改成說出實際會發生什麼、並要求檢查退出碼；同時保留「開始讀取之前發現的錯誤確實讓 stdout 空白」這個為真的一半。T262d 釘住**現實**，好讓那個句子不能漂回去。**

```sh
# 537 KB 的檔案，第 20001 筆有一個欄數錯誤
csv2 -r -i big.csv > out.csv
# rc=1   stdout = 524422 bytes / 19126 行
csv2 -count -i out.csv
# 19125          ← 那份被截斷的輸出，是一個完好的 CSV
```

**沒有任何標記。** 一支把 stdout 導向檔案、又沒有檢查退出碼的管線，會得到一個安靜截斷的檔案
——而它會通過後續的每一項驗證。**那正是這份 README 在別處費盡力氣要防的那一類。**

**而這不是一個小疏漏，它與同一頁另一句話直接矛盾**：`-si`／`-so`「兩者都不會把整個輸入載入記憶體」。
回報者的論點一針見血：

> **一個會串流的工具，不可能同時保證出錯時 stdout 是空的。** 兩句話必須去掉一句，而該去掉的是
> 那個安全承諾。

A tool that streams cannot also guarantee an empty stdout on error. The two sentences contradict
each other and the safety promise is the false one.

## NI. `-mid` 越界搭配 `--json` 會輸出一份**完整、格式正確、看起來合理的空結果**（程式缺陷）

**狀態：已修（2026-09-07）——越界檢查移到 `emitter.end` 之前。實際結果比預期更好：stdout 現在是**零位元組**（開頭那行 meta 還在緩衝裡，拋出時 sink 被中止）。T262a／T262b／T262c 三項同時釘住「不輸出」「錯誤仍抵達」「合法的空選取不受影響」。**

```sh
csv2 -mid 99,100 --json -i p.csv      # 檔案只有 3 筆
# rc=1
# stdout（121 bytes）：
#   {"meta":{"format":"csv","headers":1,"fields":3,"header":["pkg","version","license"]}}
#   {"meta":{"records":3,"matched":0}}
# stderr：{"error":{"code":"invalid-input","message":"-mid 99 starts after the last record ..."}}
```

**這比 NH 更糟，而且與串流無關**：一筆紀錄都沒有產生，兩行 meta 卻都寫出去了。那是一份語法正確、
語意完整的 JSON Lines 文件，宣告「零筆符合的紀錄」——**包含那行結尾的 meta**，而那正是 NH 那種截斷
情況裡，消費端唯一可以用來察覺的標記。**於是 NH 的緩解手段，恰好在這裡失效。**

一支讀 stdout 而忽略退出碼的管線，會得出「這個範圍是空的」，而事實是「這個範圍是無效的」。

**README 就在這個脈絡裡，用整整一段論證這件事不可以發生：**

> **`-mid a,b` 的 `a` 在最後一筆之後是錯誤** …… 這個不對稱存在，是因為空輸出與「這幾列真的是空的」
> 分不出來。

那個範圍檢查是在**第一行 meta 送出之後**才做的，而那正好抵銷了「這個檢查存在」的全部理由。
它應該在任何輸出之前執行。

## NJ. 一則錯誤訊息的英文半段在句子中間被截斷（程式缺陷）

**狀態：已修（2026-09-07）——補上 `read one`；T262e 釘住。**

```
csv2: ... "-md is one-way and csv2 cannot read it back", which stopped being true when it learned to
```

295 bytes，沒有結尾子句。**同一則訊息的繁中半段是完整的**（「……而在它學會讀回來的那一刻，那句話
就不再為真」）。不是長度限制：`--headers` 不一致那則有 407 bytes 且完整。

**而那被切掉的部分，正是告訴使用者怎麼補救的那一段。**

（我自己在 2026-09-07 稍早的工作中讀過這則訊息至少三次，而沒有注意到它是斷的。）

## NK. 退出碼與錯誤碼沒有契約

**狀態：已記載（2026-09-07）——「每一次失敗都以 1 結束」、三個 `code` 的表、`-get` 也拒絕 `--json` 且會**取代**真正的錯誤、錯誤永遠恰好兩行（`--json` 一個物件），以及把 `--in-place` 的全有全無寫成**承諾**而不是推論。並誠實說明 `invalid-input` 與 `conflicting-options` 的分法跟隨「檢查寫在哪裡」，不是呼叫端能推論的規則。**

- **沒有退出碼契約。** 全書只有「All errors exit non-zero」。回報者測了 30 種失敗，**全部是 1**，
  而那件事沒有被承諾。一句「每一次失敗都以 1 結束」就夠了。
- **沒有 `code` 值的清單。** README 說 `code` 是「stable」而只展示過一個（`not-found`）。要寫一支
  分支的腳本，得靠實驗找出 `invalid-input` 與 `conflicting-options`。
- **`code` 的分法沒有記載，而且看不出規則**：`--physical --json` 與 `--build-index --no-index` 是
  旗標衝突，卻回報 `invalid-input`；`-md --json` 與 `--search-row --search-column` 也是旗標衝突，
  卻回報 `conflicting-options`。
- **`-get` 拒絕 `--json`，這件事不在任何地方**——而它比 `--physical` 那個更要緊，因為那則訊息會
  **取代**真正的錯誤（越界的紀錄號、不存在的欄名）而不是補充它。
- **錯誤的行數保證沒有寫**：純文字錯誤永遠恰好 2 行、JSON 錯誤永遠恰好 1 行——那是腳本最需要的東西。
- **`--in-place` 的「全有全無」保證只以例外的形式存在。** 編輯那一節描述了暫存檔加 rename 的機制、
  然後為 `-append` 開了例外，讀者只能從那個例外**反推**出保證。它在六次失敗測試中都成立，
  **值得被寫成一個承諾，而不是一個推論。**

## NL. `-append` 的描述低估了它自己

**狀態：已修（2026-09-07）——改為「驗證**整個**檔案」，並附上「8000 筆中第 5000 筆有錯會被指名」的實例。**

「仍會讀取既有檔案以驗證最後一筆紀錄」——實測：對一個「第 5000 筆有錯、共 8000 筆」的檔案追加，
會被拒絕並**指名第 5000 筆**。它驗證的是**整個檔案**，不是最後一筆。行為是好的，描述不準確。

---

# 第 91 回合（2026-09-07，`--pretty` 與顯示寬度）

## NM. 「`--pretty`（另一個旗標）」——它不是另一個旗標，而那句是我寫的

**狀態：已修（2026-09-07，文件）——明說兩者是同一個設定的兩種寫法、輸出逐位元相同、共用同一個上限；T263a 釘住。**

```sh
csv2 -r -t -md --pretty          -i d.csv2 > a
csv2 -r -t -md --md-style pretty -i d.csv2 > b
cmp a b        # 逐位元相同
```

兩者共用同一個 `CSV2_PRETTY_MAX_BYTES`，而那個上限的錯誤訊息**即使你給的是 `--md-style pretty`，
也會說 `-md --pretty`**——指名了一個不在使用者指令裡的旗標。

那個括號是我在第 79 回合加的，**它存在的唯一目的就是告訴讀者「這兩個不一樣」**——而那正是一個讀者
在「該用哪一個來避開記憶體上限」時會依賴的句子。

`--md-style` 的表把 `pretty` 列為三個值之一，而散文把 `--pretty` 當成另一件事；於是這一頁把**同一個
設定描述了兩次**，卻從未說出它們是同一個。

## NN. `--pretty` 與 `--md-style` 併用時，**順序決定結果，而且完全靜默**（程式缺陷）

**狀態：已修（2026-09-07）——記住「明確給定的樣式」而不是最終狀態，兩種順序都拒絕。第一版只抓到一種順序，被 T263b 的「兩種順序」斷言抓到；記進 mistakes 第 1 條。T263c 確保一致的組合沒有被連坐。**

```sh
csv2 -r -t -md --pretty --md-style compact -i d.csv2   # |zlib|1.3|
csv2 -r -t -md --md-style compact --pretty -i d.csv2   # | zlib            | 1.3             |
```

**同一組旗標、兩種輸出，rc=0，stderr 零位元組。**

而這支工具在別處**正是**拒絕這種東西的：`--build-index` 與 `--no-index` 被以「兩者互相矛盾」拒絕；
`--md-style aligned` 被拒絕並附上合法值清單。

**一支「在使用者的旗標後面追加一個 style」的包裝腳本，會靜默地把它的輸出翻面。**

## NO. `--pretty` 與 `--md-style` 在沒有 `-md` 時是靜默的無操作（程式缺陷）

**狀態：已修（2026-09-07）——兩者都改為拒絕並指名 `-md`，與 `--filter` 少了 `-contains` 同一個形狀；T263d 釘住。**

```sh
csv2 -r -t          -i d.csv2 > p1
csv2 -r -t --pretty -i d.csv2 > p2
cmp p1 p2      # 相同；rc=0，stderr 零位元組
```

而 `--filter`、`-A`／`-B`／`-C`、`--normalize` 在沒有 `-contains` 時**全部會被拒絕**，README 還特地
寫著「少了它們會這樣說」。**同一種形狀的錯誤，一邊指名、一邊沉默。**

## NP. 兩個記憶體上限的單位不同，而它們在同一張表裡都寫成「16 MiB」

**狀態：已記載（2026-09-07）——表格改成「資料儲存格已跳脫的位元組」與「輸入檔的原始位元組」。**

回報者以五個檔案二分法量出來：

- `CSV2_PRETTY_MAX_BYTES` 數的是**資料儲存格的位元組**（已跳脫、不含標頭）
- `CSV2_MD_MAX_BYTES` 數的是**檔案的原始位元組**

表裡的描述是「maximum material held by `--pretty`」與「maximum Markdown input」——「material」與
「input」是唯一的信號，而那太薄了，薄到不能據以行動。

另外：`CSV2_PRETTY_MAX_BYTES=0` 會被拒絕（低於最小值 1），而 `CSV2_MD_MAX_BYTES=0` 被接受並生效。

## NQ. 超過上限時會發生什麼，完全沒有記載

**狀態：已記載（2026-09-07）——rc=1、stdout **空白**、訊息指名逃生口；T263e 釘住那個空白，因為「錯誤」那一節剛說過檔案中途的錯誤會留下紀錄。**

任務 3 從那一頁上得不到答案。實際行為（rc=1、stdout 空、雙語訊息並指名兩個逃生口）**很好，而且
完全沒有被寫下來**。而在「錯誤」那一節剛剛才說「檔案中途的錯誤不會讓 stdout 保持空白」之後，
讀者**有充分理由害怕這裡也會有部分輸出**，卻沒有任何方法查明。

## NR. 寬度模型只有一句話

**狀態：已記載（2026-09-07）——逐欄 `max(標頭, 最寬儲存格)` 兩側各一空格、量在已跳脫的文字上、以 grapheme cluster 為單位、CJK 算 2、結合字元算 0、ZWJ 序列算一個（並說明那一注押在哪一邊）、`.csv2` 量的是 `<br>` 接起來的字面值，以及「`preserve` 在 CSV 輸入上等同 `compact`」。**

「aligns by DISPLAY width, so the CJK titles count two columns each」就是全部。缺的是：以 grapheme
cluster 為單位、ZWJ 序列算一個、variation selector 會被尊重、結合字元寬度為零、寬度是量在**已跳脫**
的形式上、而 `.csv2` 量的是那個以 `<br>` 接起來的標頭字面值。

**回報者說：少了這些，任務 2 無法推理——「我自己的驗證程式錯了三次」。**

以及那個模型隱含的取捨：以 grapheme cluster 對齊，在支援 ZWJ 的終端機上是對的，在其他終端機上每個
ZWJ emoji 會短兩欄。**使用者需要知道這一注押在哪一邊。**

還缺：每欄寬度的實際規則（`max(標頭, 最寬的儲存格)` 兩側各加一個空格），以及「沒有任何**非
Markdown** 的對齊輸出」——那件事屬於「什麼時候該停止使用它」，而它不在那裡。

---

# 第 92 回合（2026-09-07，定址）—— 第 1 類是**空的**

回報者的判詞：**「定址被記載成一種語法，卻從未說出哪些位址是可以『寫』的、哪些只是會被『印』出來
的。」** 標頭位址（`0`／`0a`／`0b`）與 A1 儲存格（`[C3]`）看起來都像可以打進去的東西。兩者都不是。

## NS. `-rownum` 在定位報告上被靜默忽略，而完全相同的情況在 `--json` 下是硬拒絕（程式缺陷）

**狀態：改判——那個不對稱是真的，而回報者建議的方向是錯的（2026-09-07）。** 我照建議加了拒絕，而 **T15a／T15d 立刻失敗**：T15 的註解明說「`-rownum` 只作用在輸出側：它必須不改變定址」，而它正是以「跑 `-contains -rownum` 並檢查位址沒有移動」來斷言這件事。拒絕那一對，等於刪掉那個不變量被表達的方式——而那個不變量更早、也更承重。程式改動已撤回、理由寫在原處；`--json` 那個拒絕保留（那裡它不只是惰性的），而**不對稱本身被記載下來**。T264c 同時斷言兩半。

**這一項的價值不在缺陷，在於它示範了規則 8 的另一半**：驗證一項回報，不只是確認「它說的現象是真的」，還包括確認「它建議的補救不會踩掉一個更早的決定」。這棵樹的測試替我擋下了那一步。

```sh
csv2 -contains 1. -rownum -i p.csv2          # rc=0，stderr 0 bytes，輸出與不給 -rownum 完全相同
csv2 -contains 1. -rownum --json -i p.csv2   # rc=1
# "-rownum adds a column and --json names fields instead of numbering them, so it would be
#  ignored; --json already carries the record number in its `record` key"
```

**那則拒絕自己的理由——「so it would be ignored」——一字不差地適用於定位報告**，因為那裡的位址本來
就帶著紀錄號。

**這支工具拒絕了無害的那一個，而靜默地接受了完全相同的另一個。** 而靜默的那一支，才是會讓人賠掉
一個下午的那一支。

## NT. 標頭位址在四個入口得到三種品質的錯誤（程式缺陷）

**狀態：已修（2026-09-07）——`--search-row` 現在認得 `0`／`0a`／`0b` 並給出與 `-get`／`--search-cell` 相同的訊息；T264a 一次斷言全部四個入口，因為那個缺陷**就是**它們之間的分歧。**

```sh
csv2 -get 0:1 -i p.csv2                      # 「names a header cell ... no verb can address one」 ✅
csv2 -contains x --search-cell 0a:1 -i ...   # 同一則好訊息                                        ✅
csv2 -contains x --search-row 0a -i ...      # 「--search-row: not a number: 0a」                  ✖
csv2 -contains x --search-row 0 -i ...       # 「--search-row 0: a count must be at least 1」      ✖
```

**`--search-row 0` 正是一個讀者在讀完「標頭位址是 `0`」那句話之後，下一步會打的東西**——而它是唯一
一條用**錯誤的概念**回答他的路：一個列位址不是一個計數。

**那則好訊息已經在執行檔裡了，只是兩個呼叫點到不了它。**

## NU. 「Header addresses are `0` for `.csv`, and `0a`/`0b` for `.csv2`」——這一頁最誤導的一句

**狀態：已修（2026-09-07）——改寫成「標頭位址是 csv2 會**印出來**的東西，絕不是你可以**寫進去**的東西」，並列出三種會被拒絕的寫法與 `--include-headers` 這個出路。**

兩種讀法：(a)「這些是你可以寫的位址」、(b)「這些是報告會印出來的東西」。**只有 (b) 為真。**

而它的**位置**把讀者推向 (a)：它夾在 `-get r:c` 與 `--search-cell R:C` 之間，而那兩個都是**收位址**的。

修法用這支工具自己的話：在後面加上「**而沒有任何動詞可以定址它**」。

## NV. 七件沒有記載的事

**狀態：已記載（2026-09-07）——`--a1` 的列號是「標頭列數 ＋ 紀錄號」而非實體行號（T264e 釘住）、沒有動詞能定址標頭、`--a1` 需要 `-contains`、`-rownum` 的作用範圍、`-rownum --json` 的拒絕、欄名只能來自英文列，以及報告的欄名欄位跟隨 `--en`／`--zh`。**

1. **`--a1` 的列號怎麼算**：是「標頭列數 ＋ 紀錄號」，**不是實體行號**。唯一的範例 `2:2 [B3]` 沒有
   附檔案，因此兩種讀法都成立。**這是價值最高的那個遺漏**——`--a1` 存在的理由就是「交給一個開著
   試算表的人」，而那個數字會因為一個引號內的換行而差掉。
2. **沒有任何動詞可以定址標頭儲存格。**
3. **`--a1` 需要 `-contains`，且與 `--filter`、`-md`、`--json` 併用會被拒絕。**
4. **`-rownum` 只影響「紀錄輸出」**，在定位報告上是無操作。
5. **`-rownum` 與 `--json` 完全不能併用**（硬拒絕，未記載）。
6. **「欄名只能來自英文那一列」寫在錯的章節**——它在「搜尋範圍」底下，而需要它的讀者在「編輯」那一節
   讀到「任何接受欄號的地方都可以用欄名」。
7. **定位報告的欄名欄位跟隨 `--en`／`--zh`**，而且即使那個命中來自 `0b:`（中文列），預設仍是英文。

## NW. 「they combine freely with `--filter`、`-A`/`-B`/`-C`、`-rownum` 與 `--json`」——逐項為真、整句誤導

**狀態：已修（2026-09-07）——改成「它們**各自**都能與那四個配對，但那四個**彼此之間**並非都相容」，並舉出 `-rownum --json`。**

逐項檢查是對的（每一個範圍選項確實都能與其中每一個配對）。但一個四項的「可以自由併用」清單，自然
的讀法是**那些項目彼此也可以同時出現**——而 `-rownum --json` 是一個 rc=1 的硬拒絕。**兩種讀法，
一種是假的。**

---

# 第 93 回合（2026-09-07，`--value-file`／`--value-stdin`）—— 第 1 類是空的

「關於這兩個旗標的每一句肯定陳述都為真，而我逐句試著弄壞它。」——回報者。

## NX. `--value-file (path)` 是一個沒有被替換的佔位符（程式缺陷）

**狀態：已修（2026-09-07）——訊息現在指名路徑**與**成因，四種成因各有自己的說法（沒有這個檔案／那是一個目錄／不是一般檔案）；空的一般檔案仍然被接受。**

```sh
csv2 -update 1:3 --value-file /nowhere/NOSUCH.bin -i base.csv --in-place
# csv2: --value-file (path): cannot read the value file
```

**字面的 `(path)` 印在路徑該出現的位置**，兩種語言都是，涵蓋四種不同成因（檔案不存在、目錄、`-`、
`/dev/null`）。回報者以位元組層級確認過。

這支工具其他每一則同類訊息都指名它的主體——`cannot open input file: nosuch.csv`、
`the file has 2 records`、`naming 5000`。**一支對許多值檔案跑 `-update` 的腳本，拿到的是一個說不出
「哪一個失敗了」的錯誤。**

**同一則訊息還誤述了自己的成因**：`/dev/null` 被以「無法讀取」拒絕，而同樣大小的空**一般**檔案是
被接受的（rc=0，那一格被清空）。所以那個拒絕是關於「不是一般檔案」，不是關於「讀不到」或「是空的」。

## NY. 「為什麼這兩個旗標存在」是那一頁最需要說、而沒有說的一件事

**狀態：已記載（2026-09-07）——連同「那個截斷發生在 csv2 之前」這個事實，以及兩個可直接貼的範例。**

字面值那條路**會在 NUL 處靜默截斷**：

```sh
csv2 -update 1:3 "$(printf 'AA\000BB')" -i n.csv --in-place   # rc=0，存進去的是 AA
csv2 -update 1:3 --value-file v.bin     -i f.csv --in-place   # 存進去的是 AA\0BB
```

**這不是 csv2 的缺陷**：POSIX 的 `execve` 參數是 NUL 結尾的 C 字串，shell 根本傳不進一個 NUL，
csv2 收到的就是 `AA`。而那正是這兩個旗標存在的**全部理由**，加上「非 UTF-8 的字面值會被直接拒絕」。

回報者把它歸在「文件沒寫」而不是第 4 類——**那個歸類是對的**，而它是這一輪最有價值的一項。

## NZ. 十件沒有記載的事，其中第一件最大

**狀態：已記載（2026-09-07）——`-get` 的單一 LF 與一行 `cmp` 的往返檢查、`--json` 對非 UTF-8 的拒絕、`<non-UTF-8:>` 的呈現、`--value-file -` 不是 stdin、互斥與不可重複、`--in-place` 與 `--value-stdin` 可以併用。**

1. **怎麼把位元組讀回來。** 這兩個旗標賣的是位元組保真度，而那一頁從未說怎麼驗證它。
   `-get` 會加上**恰好一個** LF 結尾——每一次往返都需要知道這件事，而它不在任何地方。
2. **`--json` 會拒絕一個含有非 UTF-8 位元組的檔案。** README 把 `--value-file` 記載成「把任意位元組
   放進儲存格」的方法，把 `--json` 記載成機器可讀的輸出——**而從未說用了前者會讓後者失敗**。
   兩節必須互相引用而沒有。
3. **`<non-UTF-8: 58 ff 59>` 這個呈現**（定位報告與 `--dry-run` 都會用），沒有規格。
4. **跳脫清單不完整**：報告記載了 `\t`、`\n`、`\\`，而它也會輸出 `\x00` 與上面那個形式。
5. **沒有任何 `--value-stdin` 的範例**——四次提及、零個範例。
6. **在這兩個旗標之下，`-update` 只收一個參數**（位址）。
7. **空的輸入會被接受**，把那一格清空、rc=0、沒有任何輸出。
8. **`--value-file -` 不是 stdin。** 每一個讀者都會試。
9. **不可重複**，而且**兩者互斥**。
10. **`--in-place` 可以與 `--value-stdin` 併用**——那條「拒絕 stdin」講的是 `-si`（輸入），
    而一個自然的讀法會以為它禁止了這個旗標最自然的用法。

---

# 第 94 回合（2026-09-08，保護與復原）—— 第 1 類連續第三輪是空的

回報者逐一測了它依賴的每一項宣稱——原子 rename、失敗後逐位元不變、備份不覆寫的拒絕、`-append`
的整檔驗證、append/append 的並行例外、索引過期規則、`.bak` 讀成逐行模式、串流部分輸出的危險、
欄數不齊的拒絕、`--truncate-partial` 與 `-append` 的互斥——**每一項都與寫的完全一致**。

## OA. 同一支程式裡的兩則警告有兩種形狀，其中一則洩漏了稽核記錄的格式（程式缺陷）

**狀態：已修（2026-09-08）——WARN 到 stderr 改用 `csv2: <文字>`，與 `-add-column` 一致；`-debug` 的追蹤保留時間戳與等級（那裡順序與間隔本身就是資訊）。T266c／T266d 同時釘住兩半。**

```
csv2: 2026-09-08T01:14:06.597+08:00 WARN  --truncate-partial discarded 12 bytes: ...
csv2: -add-column 2 note: no Chinese title given, row 2 left empty; ...
```

第一則是在一次**從未給過 `-log`** 的執行上印出來的——ISO 時間戳與 `WARN` 等級，那是稽核記錄**檔案**
的格式。起因在 `Logger.log()`：它建**一個**字串，同時寫進檔案與 stderr。

在檔案裡，時間戳與等級**就是那筆紀錄**；在 stderr 上，它們是雜訊，而且與這支工具印出的其他每一則
訊息都不一樣。

## OB. 一次失敗的編輯留下 `.bak`，而那永久封死了那個路徑上未來的每一次 `--backup`（程式缺陷）

**狀態：已修（2026-09-08）——中止時連同備份一起移除。T266a 斷言**四種**狀態（失敗不留／之後可用／成功保留／重複仍拒），因為任一方向的修法都會通過其中兩種；T266b 另外斷言備份保存的是**編輯前**的位元組。**

```sh
csv2 -update 99:1 X -i f.csv --in-place --backup   # rc=1，而 f.csv.bak 被建立了
csv2 -update 1:1  X -i f.csv --in-place --backup   # csv2: backup path already exists ...
```

備份寫在編輯**之前**，那是必然的——它存在的理由就是保存「那次編輯即將取代的位元組」。但一次失敗的
編輯會讓輸入**逐位元不變**，於是那個 `.bak` 保存的是一份沒有東西動過的檔案；而 `makeInPlaceBackup`
拒絕覆寫既有的備份。

**於是 `--backup` 每個檔案只能用一次，而一次失敗就把那唯一的一次燒掉了。**

這與 T28d 是同一個形狀——那個案例斷言「一次失敗的就地編輯不會在輸入旁邊留下暫存檔」。**一個過期的
`.bak` 就是那份殘骸換了個名字。**

## OC. 我第 84 回合寫的 `-debug` 範例，是一份從未發生過的轉錄

**狀態：已修（2026-09-08）——改成真實輸出，並註明「它活下來是因為那個案例用子字串比對」。**

我寫的是裸的 `index hit` 與 `metrics: ...`。真實輸出是：

```
csv2: 2026-09-08T01:17:16.211+08:00 DEBUG index hit: record 500 via grid point 257 at byte 6297
```

**那與我在第 88 回合修掉的 MV 是同一個毛病**（一段假的主控台轉錄），而它活下來是因為釘住它的
T256e 用的是**子字串**比對——`== *'index hit'*` 對兩種形式都成立。

**一個用子字串比對輸出格式的案例，釘住的是內容、不是格式。**

## OD. 八件沒有記載的事

**狀態：已記載（2026-09-08）——破損的定義（未關閉的引號）、`--truncate-partial` 在讀取上也有效、rc=0 之下的警告形狀、`--backup` 每路徑一次、`-count` 不驗欄寬但會驗引號。T266e 釘住「欄位太少的最後一筆會被拒絕」這個界線。**

1. **「結尾不完整的紀錄」從未被定義。** 它指的是「檔案結束在一個未關閉的引號裡」。回報者的四種
   候選形狀有三種是**另一種**錯誤。
2. **`--truncate-partial` 在一般讀取上也有效**，不只在重寫時——那正是一個手上拿著破損檔案的人要的。
3. **rc=0 之下的 stderr 警告從未被提及。** 錯誤那一節寫著「永遠恰好兩行」與「每一次失敗都以 1 結束」；
   警告兩者皆非，而那一頁點名了三則警告，卻從未說它們長什麼樣、也沒說 stderr 在 rc=0 時可能非空。
4. **一次 SIGKILL 會永久留下 `.NAME.csv2tmp.PID`**——權限 0600、你的資料的一份部分複本，沒有東西會
   清掉它。那一頁只把私有暫存檔當成機制提過，從未當成殘骸。
5. **一次失敗的 `-o` 編輯不會產生輸出檔。** 行為是好的；那個保證只針對輸入被寫出來過。
6. **`-count` 不驗證欄寬。** 20000 筆中第 15000 筆不齊時，`-count` 在 rc=0 之下印出 `20000`，
   而 `-r` 拒絕那個檔案。**一個「沒有別的東西讀得了的檔案」的自信計數**，正是這一頁其餘部分費力
   要防的那一類。（它**會**檢查引號封閉。）
7. **沒有辦法驗證那個當機保證。** 那一頁承諾「不存在輸入寫到一半的狀態」，卻沒有給任何配方。
8. **`--backup` 每個路徑只能用一次**，而那一頁從未說要輪替 `.bak`。

## OE. 並行那個例外，範圍寫錯了

**狀態：已修（2026-09-08，文件）——那張表的一列改成「安全的並行寫入，**append 對 append 除外**」。未加測試：那是一場競賽，而一個有時通過的案例比沒有案例更糟。**

「兩個並行的 `-append --in-place` 是例外：兩筆紀錄都會完整落地」——**為真，但只限 append 對 append**。
一個 append 撞上一次就地改寫時，會**靜默地**遺失，rc=0、兩個行程的 stderr 都是空的、紀錄數不變。

那句話把「append」挖成例外，而它該挖的是「**append 對 append**」。

---

# 第 95 回合（2026-09-08，平行搜尋）—— **這一系列第一個當機**

## OF. `-contains` 在「有索引的逐行模式檔案」上以 SIGTRAP 死亡（程式缺陷）

**狀態：已修（2026-09-08）。** 根源不在那個切分器，在呼叫點的 `Format.from(path: p) ?? .csv`——`Format.from` 只為兩個**會宣告的**副檔名作答、其餘回傳 nil，而把那個 nil 預設成 `.csv`，**是一句關於「無副檔名的檔案是什麼」的假話**。改為 `?? .lines`（四處），並在 `parallelDeclineReason` 裡為 `.lines` 與 `.md` 各加一條指名的婉拒。T267a 一次斷言四種格式，因為那個缺陷就是「條件從未指名的那兩種」。

```sh
printf 'alpha\nbravo\ncharlie\n' > lines.txt          # 20 bytes，無宣告性副檔名
CSV2_INDEX_MIN_BYTES=0 csv2 --build-index -i lines.txt   # 成功：index built: 3 records
CSV2_INDEX_MIN_BYTES=0 CSV2_PARALLEL_MIN_BYTES=0 csv2 -contains alpha -i lines.txt
# rc=133 (128+5 = SIGTRAP)   stdout=0 bytes   stderr=0 bytes   三次全中
```

**這是這份 brief 所描述的最壞那一種失敗的反面**：不是一個謊稱自己成功的指令，而是一個**一句話都
不說就死掉**的指令。

而且整條路都是**被記載的指令**走出來的：`--build-index` 接受逐行模式的檔案，並回報成功。

## OG. 有索引的 `.md` 會以一則自相矛盾的訊息失敗（程式缺陷）

**狀態：已修（2026-09-08）——與 OF 同一個修正。判斷用的是**副檔名**而不是 `format`，因為 `Format` 裡沒有 `.md`：一個 Markdown 輸入在任何讀取器看到它之前就被翻譯成 `.csv`／`.csv2`，而 `o.input` 仍指著那個 `.md`——**那道縫正是平行路徑讀到原始表格的由來**。

```sh
printf '| p | v |\n|---|---|\n| a | 1 |\n' > t.md
csv2 -contains a --md-table 1 -i t.md                    # 1:1  p  a     ← 正常
CSV2_INDEX_MIN_BYTES=0 csv2 --build-index -i t.md
CSV2_INDEX_MIN_BYTES=0 CSV2_PARALLEL_MIN_BYTES=0 csv2 -contains a --md-table 1 -i t.md
# csv2: record 2 (line 2) is a Markdown separator row and has one field, so this is -md
#       output rather than CSV. Name it with a .md suffix ...
```

**它叫你把檔案改名成它已經有的那個副檔名。** 加上一個索引，就把一個能用的 `-contains` 變成了 rc=1。

起因：平行那條路解析的是**原始位元組**，而不是先經過 `MarkdownIn.translate`。

**這與第 79 回合的 LL 是同一個形狀**——那裡是 `-update-where` 的預掃描用 `ByteSource(path:)` 直接
開檔、繞過了 `openInput`。同一個不變量，第二個地方破掉。

## OH. 「Full read, parallel」那一列描述了一件不存在的事（文件寫錯）

**狀態：已修（2026-09-08）——查了量測腳本：那兩列跑的是 `-contains 'ZZ_NO_SUCH_STRING_ZZ'`，一次掃遍全檔的**搜尋**。標籤改為「Whole-file search」，並明說一般讀取永遠不會平行。**

量測表裡有一列「完整讀取，平行」，而 `-r -debug` 一字不差地說：
`parallelism applies to -contains only`。**那一列邀請讀者去期待一個不可能發生的 2.7 倍加速。**

## OI. 平行路徑的先決條件，最重要的那一條完全沒有記載

**狀態：已記載（2026-09-08）——加了一張「六條全部要成立」的表（動詞、具名檔案、格式、`.csv` 需要索引、大小門檻、核心數），附上 `-debug` 的真實輸出，並把 `CSV2_PARALLEL_MAX_BYTES` 補進環境變數表。**寫它的預設值時我先寫了一個沒有量過的 64 MiB，查程式碼才發現是 1 GiB。**

- **一個 `.csv` 沒有 `.index` sidecar 就永遠不會平行搜尋**，不論多大。**那是任何想用到這個功能的人
  最需要的一件事**，而它不在任何地方——回報者是從一個 `-debug` 字串裡拿到的。
- **`-debug` 會回報平行與否，這件事沒有被提過。** 那一頁的兩個 `-debug` 範例只涵蓋索引命中與
  `metrics:`。**任務 1 從 README 本身無法回答。**
- **`--filter`、`-A`／`-B`／`-C`、以及有範圍限定的搜尋，會靜默地強制單執行緒。** 未提及。
  這是一個活的陷阱：`--search-column license` 看起來像最佳化，而它讓你失去平行路徑。
- **`--no-index` 會關掉 `.csv` 的平行搜尋。** 而我在第 84 回合寫的那句「**寫入**那一半只對上面那兩個
  動詞有意義」，**主動把讀者從真相引開**——真正靠它的是**讀取**那一半。
- **`CSV2_PARALLEL_MAX_BYTES` 不在環境變數表裡**，而它在兩節之後的量測表裡被當成欄標題用。
  它是真的、也有效。
- **「format」從未被列舉**：`.csv2` 可以、`.csv` 有條件、逐行模式與 `.md` 不行——而**後兩者被強迫走上去
  就會當掉或失敗**（見 OF、OG）。

## OJ. 兩則診斷訊息說了假話

**狀態：已修（2026-09-08）——`.txt` 那則隨 OF 一起修好；`-A/-B/-C` 那則是把上下文的判斷移到 `--filter` 之前，因為前者在內部隱含後者。T267b／T267c 釘住兩者。**

- 一個 `.txt` 回報 `single-threaded: .csv with no index…`，而兩行之後同一次執行回報 `format=lines`。
- `-C 1` 與 `-A 2` 回報 `single-threaded: --filter`，而 `--filter` 從來沒有被給過。

**在這一輪裡，那些字串是回報者唯一的真相來源，而其中兩則是假的。**

## 附記：回報者查證了一件事，而結論是「文件對、程式的訊息太嚇人」

平行路徑的 `-debug` 說它「信任」索引，而若檔案在相同大小與 mtime 下被改動，紀錄號「將會是錯的」。
回報者把一個 28.5 MB 的檔案在**位元組數不變**的情況下竄改、用 `os.utime` 還原 mtime，然後搜尋：

**索引帶有內容戳記，竄改被抓到，索引被丟棄，搜尋退回單執行緒，而答案與 `--no-index` 完全一致。**

> **README 是對的，而程式自己的 `-debug` 訊息比事實更嚇人。**

（那個丟棄仍然是靜默的：沒有 `-debug` 時 stderr 是 0 bytes——那是第 84 回合 MF 已經記載的。）

---

# 第 96 回合（2026-09-08，install.zsh）—— 第 1 類是空的

「八次安裝呼叫，**零次失敗、零則錯誤訊息**。」那一句記載旗標的話是準確的——**它只是幾乎是那裡唯一
的一句話。**

## OK. 安裝器回報了一個它沒有做過的驗證，而那個宣稱是假的（程式缺陷）

**狀態：已修（2026-09-08）——「非登入找得到」那一支現在也跑一次登入 shell，若解析到不同的檔案，就改為回報「非登入 shell；而**登入** shell 會先找到 X」並指名那個競爭者。實測在本機（`/usr/local/bin/csv2` 存在）上如實回報。**

```
verified: a fresh zsh runs …/deeper/bin/csv2, and it is the file just installed
  reachable from: every shell, scripts over ssh included
```

而一個**登入** shell 跑的是 `/usr/local/bin/csv2`，不是剛裝的那個檔案。

那個探測是一個**階梯**：非登入 → 登入 → 登入互動，只要最受限的那一層找得到，就結論「每一種 shell」。
**那個推理在「登入 shell 只會增加 PATH」時成立**——而 macOS 上不成立：`path_helper` 由
`/etc/zprofile` 在登入 shell 執行，它會**重排** PATH。

**修法就寫在這份 README 自己的第 35–39 行**，而三行之上的那個檢查沒有用到它。

`reachable from: every shell` 對**可達性**為真、對**同一性**為假——而它旁邊那一行承諾的正是同一性：
「and it is the file just installed」。

**條件要誠實說**：這需要登入 PATH 上有另一個 csv2。回報者的機器上本來就有一個（9 月 2 日的
`/usr/local/bin/csv2`，不是那個回合放的）。**那不是什麼罕見的配置——那正是「你裝第二次」時會有的
東西，而 `--prefix` 與 `--dir` 存在的理由就是讓你裝第二次。**

**這是同一個教訓的第二層。** 2026-08-25 這支腳本已經學過一次：`zsh -c` 會繼承呼叫者的 PATH，於是
「csv2 在我已經有的 PATH 上嗎」被回報成「每一種 shell 都找得到」。那次的修法是「從零開始一個 shell」。
這一次是：**從零開始，但只從一種零開始。**

## OL. `--uninstall` 在 `$HOME` 留下殘骸（程式缺陷，輕微）

**狀態：已記載（2026-09-08），未改動行為。** 移除一個「使用者可能在別處也依賴」的啟動檔，比留下它更危險：`~/.zshenv` 是共用的，而這支安裝器只擁有它寫下的那個區塊。文件現在明說它會建立那個檔案、以及 `--uninstall` 不會移除它。

它移除自己標記的區塊，但不移除它**自己建立的** `~/.zshenv`——留下一個原本不存在的檔案，而且每一次
安裝／移除循環會多累積一個空行（實測：不存在 → 2 bytes → 3 bytes）。

## OM. 八件沒有記載的事

**狀態：已記載（2026-09-08）——旗標改成一張表並說明可組合、預設位置與它自身的警告的矛盾、會寫 `~/.zshenv`、`--uninstall` 單獨使用只看預設位置、裝到別處會留下孤兒，以及「rc=0 不代表可以用名字執行」。**

1. **預設安裝位置從未被寫出來。** 只有 `--dry-run` 找得到它。預設是 `/opt/homebrew/bin`——正是
   `README.md:35` 警告「經 ssh 的腳本不要用」的那個目錄。**這一頁勸退它自己的預設值，而沒有說那是
   預設值。**
2. **安裝器會編輯一個 shell 啟動檔，而兩份 README 都沒說。** 它寫的是 `~/.zshenv`，不存在時建立。
   `--no-rc` 被列出來但沒有任何說明，因此讀者看得出「有某種 rc 相關的事發生」，卻不知道是什麼、
   在哪裡、怎麼還原。
3. **`--uninstall` 單獨使用時只檢查預設位置**，其餘什麼也不移除、rc=0。
4. **`--uninstall` 可以與 `--prefix`／`--dir` 組合**——那是移除非預設安裝的唯一方法。
5. **裝到別處會把先前的執行檔留在磁碟上**，並靜默替換 PATH 區塊，讓前一個變成孤兒。
6. **rc=0 不代表「csv2 現在可以用名字執行」。** 在 `--no-rc` 之下明確地不代表。
7. **`--uninstall` 會留下 `~/.zshenv`**（見 OL）。
8. **`--prefix`／`--dir` 會建立不存在的目錄**（`mkdir -p`，可以任意深）。

## ON. 四處不清楚

**狀態：已修（2026-09-08）——旗標表取代了那個扁平清單；`--prefix`／`--dir` 明說會建立目錄；而「登入／非登入」那一項隨 OK 一起修好，訊息現在指名它探測的是哪一種。**

1. **「ask a fresh shell」是登入還是非登入。** 安裝器指的是非登入；而一個打開終端機的使用者拿到的是
   登入。**兩者不一致——那正是 OK 的來源。**
2. **五個旗標是一個扁平的逗號清單**，那邀請讀者把它們讀成互斥的選項。其中四個彼此可以組合，而
   `--uninstall` 若不能組合就是誤導。
3. **「install.zsh says which of the two you got」** 可以讀成「它回報它選了哪個目錄」或「它告訴你拿到
   的是哪一種可達性」。是前者。**而後者恰恰是後來被證明會出錯的那件事**，所以這句話很不巧。
4. **`--prefix DIR` 的 `DIR/bin` 需不需要事先存在**——它會建立。

---

# 第 97 回合（2026-09-08，「何時該停用」那張表）—— 第 4 類有一個吞掉編輯的洞

一個全新的 `claude -p` 行程，只讀 `README.md` 與 `README.zh-TW.md`，主題是那張「不提供什麼／
改用什麼」的表：每一列都做兩半——先用一個「沒讀過這張表的人」的方式去試那件不提供的事，再
**逐字**照著「改用什麼」那一欄做一遍。

第 3、4、5、7 列在直接測試下毫髮無傷。第 6 列照著做**不會產生任何轉換**。而在表格之外，
它撞到了這一頁的整套「我們拒絕，而不是安靜地做錯事」哲學裡唯一的一個洞。

A fresh `claude -p`, README-only, worked the "not offered / what to do instead"
table in both halves: try the missing thing the way someone who had not read
the row would, then follow the recipe verbatim. Rows 3, 4, 5 and 7 survived
without a scratch. Row 6's recipe produces no conversion. And outside the
table it hit the one hole in this page's "we refuse rather than silently do the
wrong thing" philosophy.

## OP. `-count` 靜默丟棄它旁邊的每一個旗標，包括五個編輯動詞

**狀態：已修（2026-09-08），由 T269a–T269e 釘住。**

`-count` 印出計數、以 0 結束，而**同一條命令列上要求的其他事情一件也沒有發生**——沒有訊息，
沒有非零狀態。最重的一種是它吞掉一次 `--in-place` 編輯：

```console
$ printf 'pkg,license,maintainer\nzlib,MIT,alice\ntransMITter,BSD,bob\nlibfoo,MIT,carol\nmitmproxy,Apache,dave\nbar,BSD,SMITH\n' > f.csv
$ md5 -q f.csv
b8effa8de6d933d8c11a457a9a94ac63
$ csv2 -count -update 1:1 'CLOBBERED' -i f.csv --in-place
5
$ echo $?
0
$ md5 -q f.csv
b8effa8de6d933d8c11a457a9a94ac63          # 一個位元組都沒動
$ csv2 -get 1:1 -i f.csv
zlib
```

**五個編輯動詞全部如此**，順序也不影響（`-update … -count` 與 `-count -update …` 相同）：

| 命令 | 印出 | rc | 檔案 |
|---|---:|---:|---|
| `csv2 -count -update 1:1 X -i e.csv --in-place` | `5` | 0 | 未改變 |
| `csv2 -count -append 'a,b,c' -i e.csv --in-place` | `5` | 0 | 未改變 |
| `csv2 -count -delete 1 -i e.csv --in-place` | `5` | 0 | 未改變 |
| `csv2 -count -insert 2 'x,y,z' -i e.csv --in-place` | `5` | 0 | 未改變 |
| `csv2 -count -update-where MIT ZZ -i e.csv --in-place` | `5` | 0 | 未改變 |

讀取端同樣被吞：`-head 2`、`-mid 2,3`、`-get 1:1`、`-t`、`-rownum`、`--json` 一律只印出 `5`，
rc=0。`-o` 也是——**目標檔連建立都沒有**：

```console
$ csv2 -count -o out.csv -i f.csv
5
$ ls out.csv
ls: out.csv: No such file or directory
```

而搜尋被吞掉的那一種，形狀最像一個真實的錯誤答案：**它回答了另一個問題**。

```console
$ csv2 -contains MIT -count -i f.csv
5
$ csv2 -contains ZZZNOMATCH -count -i f.csv
5
```

兩次都是「這個檔案有幾筆」，而使用者問的是「有幾筆含 MIT」。5 是一個看起來完全合理的數字，
沒有任何東西說它答的不是那個問題。

不是所有組合都這樣——有三個**確實**拒絕了，而它們正好證明這個洞是遺漏而非設計：

```console
$ csv2 -md -count -i f.csv
csv2: -md needs -t: a Markdown table has no shape without a header row
$ csv2 --search-column license -count -i f.csv
csv2: a search scope needs -contains
```

**為什麼這一條比它的體積重要。** 這一頁拒絕了 `-rownum --json`、`-md --json`、
`--physical --json`、`-get --json`、兩個 `--search-*` 併用、`--build-index --no-index`，而
「編輯」那一節拒絕 `--dry-run` 底下的編輯動詞，理由白紙黑字寫著：**「而不是回傳一個可能被
誤讀成『沒有變更』的空輸出」**。`-count` 是唯一一個既不拒絕、也不履行它同伴的旗標。因此正確
的修法是一則拒絕，不是一行文件。

`-count` prints a number, exits 0, and NOTHING ELSE asked for on that command
line happens -- no message, no non-zero status. The heaviest form swallows an
`--in-place` edit: the file is byte-identical afterwards. All five edit verbs
behave this way, in either order. Reads are swallowed too (`-head`, `-mid`,
`-get`, `-t`, `-rownum`, `--json`), and so is `-o` -- the destination file is
never even created. The search form is the one that reads as a wrong answer
rather than as nothing happening: `-contains ZZZNOMATCH -count` returns the
file's total, so the user asking "how many records mention MIT" gets a
perfectly plausible number to a question they did not ask. Three combinations
DO refuse (`-md`, `--search-column`, and a bare `--filter`), which is what
shows this is an omission rather than a design. The page refuses
`-rownum --json`, `-md --json`, `--physical --json`, `-get --json`, two
`--search-*` together and `--build-index --no-index`, and the Editing section
refuses edit verbs under `--dry-run` in so many words -- "rather than returning
empty output that could be mistaken for 'no changes'". `-count` is the single
flag that neither refuses nor honours its companions. The fix is a refusal.

## OQ. `-col` 用在 `-delete` 之外時，訊息從不提到 `-col`

**狀態：已修（2026-09-08），由 T270a–T270c 釘住。**

```console
$ csv2 -col license -i f.csv
csv2: unexpected argument "license"; csv2 takes flags only
csv2：非預期的參數「license」；csv2 只接受旗標
$ echo $?
1
```

`-col` **是**一個真旗標，只是它屬於 `-delete`。這則訊息指控的是那個值，而使用者打錯的是旗標
的所在位置。這一頁上其他每一則錯用旗標的訊息都會指名那個旗標。

`-col` IS a real flag; it belongs to `-delete`. The message accuses the value
while the user's mistake was the flag's context, and every other wrong-flag
message on this page names the flag.

## OR. 第 6 列的做法照字面執行不會轉換任何東西

**狀態：已修（2026-09-08），由 T273a–T273c 釘住。**

那一列寫的是：「把紀錄寫到一個**沒有副檔名**的路徑，自己撰寫第二列表頭，然後把它讀回來」。
第三步照字面做，得到的是 `.lines` 模式：

```console
$ csv2 -r -t -i p.csv -o step1
$ csv2 -insert 2 '套件,版本,授權' -i step1 --in-place
$ csv2 -r -i step1                      # 「把它讀回來」
pkg,version,license
套件,版本,授權
zlib,1.3.1,MIT
zstd,1.5.6,BSD
```

四行原封不動，包含兩列表頭——它本來就是這樣，什麼都沒有被轉換。真正完成轉換的那一步是**改名
成 `.csv2`**，而那一步不在這一列裡：

```console
$ cp step1 final.csv2 && csv2 -r -i final.csv2
zlib,1.3.1,MIT
zstd,1.5.6,BSD
```

同一列還少了兩件事：第一步需要 `-t`（「write the records」讀起來像是不要表頭，而不加 `-t`
會靜默丟掉表頭列），以及**反方向**——這一列的標題是「在 `.csv` 與 `.csv2` 之間轉換」，內文卻
只描述了「加上一列」，從未描述刪掉一列（`-delete 2`）。

Following row 6 literally converts nothing: reading the suffix-less path back
gives `.lines`, which is what it already was. The step that converts is the
rename, and the row does not mention it. It is also missing `-t` on step one
(without it the header row is dropped silently) and the entire reverse
direction, though the row is titled "between `.csv` and `.csv2`".

## OS. 兩個 jq 的做法，一個沒有 jq、一個在真實資料上會失敗

**狀態：已修（2026-09-08），由 T274a（釘住讓 `select(.record)` 成為必要的那個事實；jq 本身不在每個節點上） 釘住。**

1. **整頁沒有出現過任何一個 jq 運算式。** 第 1 列與第 2 列都以 `--json` 加 jq 為正解，兩列都
   只說「用 jq」。而最直觀的那個寫法是錯的——meta 那兩行會變成 `null` 混進欄位清單：

   ```console
   $ csv2 -r --json -i pkgs.csv | jq -r '.fields.license'
   null
   MIT
   BSD
   null
   ```

   要的是 `jq -r 'select(.record) | .fields.license'`。

2. **`--json` 在遇到非 UTF-8 位元組時是拒絕的**，而 `-get` 在同一格上照常運作：

   ```console
   $ csv2 -r --json -i u.csv
   {"error":{"code":"invalid-input","message":"record 2, field 2 is not valid UTF-8, and JSON is text: --json would put U+FFFD where those bytes are …"}}
   $ csv2 -get 2:2 -i u.csv | od -c
   0000000  377 376  \n
   ```

   那則訊息本身很好，還指向了 `-get`。但**表格不知道這件事**：它為兩列開的藥方，在
   `-get` 處理得了的資料上會失效。

No jq expression appears anywhere on the page although `--json`-plus-jq is the
prescribed workaround for two rows, and the obvious expression is wrong -- the
two meta lines arrive as `null`s in the column. Separately, `--json` refuses a
file with non-UTF-8 bytes that `-get` reads fine, so the prescription fails on
data the tool itself handles; the refusal points at `-get`, but the table does
not.

## OT. CRLF 會被靜默正規化，而 README 一次都沒提過 CRLF

**狀態：已修（2026-09-08），由 T271a–T271b 釘住。**

```console
$ printf 'a,b\r\n1,2\r\n' > crlf.csv
$ csv2 -r -debug -i crlf.csv 2>&1 | grep -i crlf
csv2: … INFO  input contained CRLF line endings; normalised to LF
$ grep -ci crlf README.md
0
```

`README.md` 裡「CRLF」出現 **0 次**。「輸出的紀錄分隔符永遠是 LF」暗示了這件事但沒有說出來，
而那則 INFO 只在 `-debug` 底下看得到，任何地方都沒有記載。對一個要在 Windows 節點上跑的工具，
這是讀者會直接撞上的事。

`README.md` contains the string CRLF zero times. "Output record separators are
always LF" implies the normalisation without stating it, and the INFO line that
announces it is visible only under `-debug` and documented nowhere.

## OU. `#` 的拒絕被寫成「在檔案開頭」，實際上是任何位置

**狀態：已修（2026-09-08），由 T272a 釘住。**

README 第 421 行：「A file with `# ...` **at the top** is refused by naming the `#`」。實際上
中段的 `#` 同樣被拒絕，而且訊息更好——它指名了紀錄與行號：

```console
$ printf 'a,b\n1,2\n#note\n3,4\n' > m.csv
$ csv2 -r -i m.csv > /dev/null 2> e; echo $?
1
$ cat e
csv2: record 2 (line 3) starts with '#'. csv2 has no comment syntax: …
```

這一次程式比文件好。而「at the top」讓讀者有理由相信中段的 `#` 是可以的——那是一個會在半個
檔案讀進去之後才發現的假設。

Line 421 says a file with `#` "at the top" is refused. A `#` anywhere is
refused, with a better message that names the record and the line. The tool is
ahead of the page here, and "at the top" invites the reader to assume a
mid-file `#` is fine.

## OV. 五處不清楚

**狀態：已修（2026-09-08）——五處全部改寫進表格與各自的段落。**

1. **第 6 列的「write the records」要不要 `-t`。** 兩者都不會報錯，產生的檔案不同。
2. **第 2 列的「use `--json` and one pass of your own」不是一份做法**，它只是說工具不幫忙。
3. **第 1 列的「`-get` per cell」沒有說迴圈的上界從哪裡來**（是 `-count`），也沒有警告
   直觀的 jq 寫法會混進 `null`。
4. **第 2 列沒有重複「沒有命中也是 rc=0」這件事。** 它寫在約 700 行之前的「讀取與選取」一節。
   而第 2 列正是使用者在 `-contains mit` 找不到 `MIT` 之後**降落的那一列**——`-contains mit`
   在 stdout 與 stderr 上都是空的、rc=0，與「沒有這筆資料」完全無法區分。
5. **第 7 列沒有說「活下來的是哪一個」**（最後改名的那個），也沒有說檔案仍然是有效的而不是
   壞掉的。這兩件事都會改變讀者要擔心到什麼程度。

---

# 第 98 回合（2026-09-08，公布的數字）—— 一份掛在「平行」標題底下的單執行緒量測

一個全新的 `claude -p` 行程，只讀兩份 README，主題是這一頁**公布的每一個數字**：能不能重現、
每一個預設值與門檻在兩側是否真的改變行為、以及那些帶日期的量測旁邊的句子是否仍然成立。

**第 4 類是空的**，而且是這一系列裡查得最徹底的一次空：十一個門檻逐一在「剛好」與「差一個位元組」
兩側量過，**全部落在被記載的那個位元組上**；十一個範例輸出逐位元相同；平行與單執行緒在
10,000,000 筆上輸出的 md5 相同。缺陷全部在量測那一節，而且方向一致：**這個工具比那一頁說的快，
而且比那一頁說的耗記憶體。**

Category 4 empty, and it is the most thoroughly checked empty in this series:
eleven thresholds probed a byte either side, all landing on the documented byte;
eleven example outputs byte-identical; parallel and single-threaded md5-identical
on ten million records. Every defect is in the measurement section and they all
run one way: the tool is faster than the page says and uses far more memory.

## OW. 「平行搜尋吞吐量與 RSS」那張表的 `.csv` 兩列是**單執行緒**跑出來的

**狀態：已修（2026-09-08）。** harness 現在會為 `.csv` 語料建索引，而表格已重新量測並帶上日期與儲存媒介。事實由 T276a／T276b 釘住；harness 本身當不了測試案例（1.3 GB、二十分鐘），因此釘住的是「索引才是讓 `.csv` 平行的東西」這個事實。新表最後一列就是舊表兩個 `.csv` 列的真身：peak RSS 9.44 MiB，對上舊表公布的 9.28 MiB。

那張表的標題是平行搜尋。而 `.csv` 需要一個 `.index` 才會走平行——**這一頁自己的需求表就是這樣
寫的**。產生那張表的 harness 從來不建索引：

```console
$ grep -c index verifications/measure_parallel_rss.zsh
0
```

親手證明（21,288,908 位元組、1,400,000 筆、每筆命中）：

```console
$ csv2 -contains needle -debug -i big.csv 2>&1 >/dev/null | grep -E 'single-threaded|parallel:'
csv2: … DEBUG single-threaded: .csv with no index proving one record per line; build one with --build-index

$ csv2 --build-index -i big.csv
$ csv2 -contains needle -debug -i big.csv 2>&1 >/dev/null | grep -E 'single-threaded|parallel:'
csv2: … DEBUG parallel: trusting index …
csv2: … DEBUG parallel: 6 chunks, 10 workers, chunk 4194304 bytes
```

`.csv2` 不需要索引，因此那張表的 `.csv2` 兩列是真的平行。**一張表裡有一半的列走的是另一條程式
路徑，而沒有任何東西說出來。**

後果有三個，而它們都朝著同一個方向：

1. **記憶體用量被低估了 4 到 19 倍。**「在 1.3 GB 的搜尋上 peak RSS 9.28 MiB」是**掃描**的成本，
   不是平行搜尋的成本。一個依這張表把容器開在 64 MiB 的人會 OOM。
2. **`CSV2_PARALLEL_MAX_BYTES` 那一欄是「關於什麼都沒有」的證據。** 9.28 對 9.30 MiB 讀起來像
   「這個旋鈕幾乎沒差」。它在單執行緒路徑上**不可能**有差——那條路徑上沒有任何 chunk 在飛。
   唯一為那個旋鈕提供的量測，正好取自它失效的地方。
3. **這一頁最大的一條調校事實，被它自己的 benchmark 藏了起來**：對一個 `.csv` 下
   `--build-index`，會把一次 30 秒的搜尋變成 9.6 秒。

## OX. 兩支量測腳本都不斷言「剛剛跑的是哪一條路徑」

**狀態：已修（2026-09-08）。** 兩支 harness 現在都斷言路徑並在不符時以非零結束。守衛的驗法是把 `measure.zsh` 的平行列指向一個沒有索引的 `.csv`——正是 OW 的條件——它以 rc=1 結束並印出真正的原因。

`measure_parallel_rss.zsh` 設了 `CSV2_PARALLEL_MIN_BYTES=1` 來強制平行——但 `.csv` 的阻擋者
不是大小門檻，是缺索引。它抓的是 `metrics:` 那一行（單執行緒也會印）與 `parallel: holding`
那幾行（單執行緒**一行都不會印**，而「沒有行」讀起來剛好像「沒有壓力」）。於是它量了另一條
路徑、完整地寫出一張表、以 0 結束。

`measure.zsh` 有同一個形狀的缺口，只是後果較輕：

```zsh
workers=$(grep -o '[0-9]* workers' $TMP/dbg.txt | head -1 | awk '{print $1}')
: ${workers:=1}
```

沒走平行時 `workers` 靜默地變成 1，而加速比就除以 1。**一個「找不到就給預設值」的退回，把
一次失敗的量測變成一個長得很合理的數字。**

Neither harness asserts which code path it just timed. The RSS one greps for
`metrics:` (printed on both paths) and `parallel: holding` (printed on neither,
when there is no cap pressure), so a single-threaded run produces a complete
table at exit 0. `measure.zsh` defaults `workers` to 1 when the grep finds
nothing, turning a failed measurement into a plausible number.

## OY. 密文以 base64 存放，因此「空儲存格可以分辨」是假的

**狀態：已修（2026-09-08），由 T277a 釘住。**

README：「Ciphertext length is the plaintext's plus 28 bytes with no padding, so
value lengths are visible and **an empty cell is distinguishable**.」

+28 是對的——但那是**原始位元組**。存進儲存格的是 base64：

```console
$ csv2 -encrypt secret -keyfile k.bin -i s.csv -o e.csv
plain_len=0  stored_len=40
plain_len=1  stored_len=40
plain_len=2  stored_len=40
plain_len=3  stored_len=44
plain_len=4  stored_len=44
plain_len=10 stored_len=52
```

長度只以 **3 個位元組為一階**可見，而**空儲存格與 1、2 位元組的值完全無法分辨**。這句話錯的
方向是保守的（它宣稱的洩漏比實際多），但一個為了「藏起空儲存格」而去補齊值的讀者，是依據一句
假話在行動；而一個要估算欄寬的讀者，從這一頁算不出任何儲存長度——**base64 這件事整頁從未出現。**

## OZ. `-count -debug` 不印 `index hit`，而那一頁說 `-debug` 是唯一的窗

**狀態：已修（2026-09-08），由 T275a／T275b 釘住。**

```console
$ csv2 --build-index -i s.csv
$ csv2 -count -debug -i s.csv 2>&1 >/dev/null
csv2: … INFO  csv2 -count -debug -i s.csv          ← 只有這一行

$ csv2 -mid 1,1 -debug -i s.csv 2>&1 >/dev/null
csv2: … INFO  csv2 -mid 1,1 -debug -i s.csv
csv2: … DEBUG single-threaded: not a search; parallelism applies to -contains only
csv2: … DEBUG index hit: record 1 via grid point 1 at byte 10
csv2: … DEBUG format=csv fields=2 records=1
```

`-count` 是**整頁最依賴索引的那個動詞**——它的全部賣點就是「有索引時 O(1)」——而它恰好是唯一
一個無法用被記載的方式確認索引有沒有被用到的動詞。只有計時看得出來。失敗的那一半是好的：
索引過期時它會說 `index … is stale, ignoring and scanning`。

## PA. 那張平行表沒有日期，而它是漂得最遠的一張

**狀態：已修（2026-09-08）。** 那張表現在帶著日期、儲存媒介、工作者數、區塊大小與「交錯三輪取最小值」。

這一頁其他每一組數字旁邊都有日期——「macOS arm64 2026-08-17」、「Windows x86_64 2026-08-27」、
「Linux aarch64 guest 2026-08-30」。**唯一沒有日期的那一張，正是唯一一張半數的列走錯路徑的。**
一個讀者無法對它做這一頁教給他的那件事：看日期，判斷它有多舊。

## PB. 三個「找不到」

**狀態：已修（2026-09-08）。** 三項都補進 README（`measure_parallel_rss.zsh` 的名字、那個 glob 不涵蓋它、以及 `RECORDS=`）。

1. **README 從未提到 `measure_parallel_rss.zsh`**（出現 0 次）。它指名了輸出檔，卻沒有指名產生
   那個檔的指令。受測者是用 `ls verifications/` 找到它的。
2. **`measure_output*.txt` 這個 glob 不涵蓋那張表自己的來源。** 它匹配三個檔，而那張表的來源是
   `measure_parallel_rss_output.txt`——不在其中。
3. **README 從未提到 `RECORDS=`。** 那一頁說「只比對 like-for-like 的列」，卻沒有給讀者換語料
   大小的方法。方法是存在的（`RECORDS=20000 ./measure.zsh`，寫在那支腳本自己的檔頭第 24 行），
   只是不在讀者讀得到的地方。**受測者據此結論「無法指定語料大小」——那個結論是錯的，而它會是
   錯的，正是因為這一頁沒說。**

## PC. guest 的「平行」列比它上面的單執行緒列**慢**，而沒有東西解釋

**狀態：已修（2026-09-08）。** README 現在解釋那一列。而它是不是平行已由證據定案，不是由推理：guest 的執行通過了新的斷言並回報 `speedup 0.88x on 4 workers`——四個工作者，確實走了平行路徑，而且確實比較慢。

guest 那一欄：單執行緒 93,000 µs、平行 101,000 µs。受測者由此推論那一列「不可能是平行跑的」，
理由是 2.48 MiB 遠低於這一頁記載的 16 MiB 下限。**那個推論是錯的**：`measure.zsh` 在那一列上
設了 `CSV2_PARALLEL_MIN_BYTES=1000`，而語料是 `.csv2`（不需要索引），所以它確實走了平行。

真正的原因是：**在 2.48 MiB 上，平行的額外成本超過它的收益。** 那是一個真實而且有用的事實，
而這一頁把它留成一個看起來像錯誤的數字。一個有能力自己算的讀者，會像受測者那樣得出一個錯誤
的結論——而那正是「一個沒有被解釋的數字」的代價。

## PD. `measure.zsh` 只認得 POSIX 那個執行檔名字

**狀態：已修（2026-09-08），由 T278a 釘住。** 修 OW 的過程中發現的。

三支量測腳本都寫著 `: ${CSV2:=$ROOT/release/csv2}`，而 `compile_csv2.zsh` 的 Windows 分支產生的是
`release/csv2.exe`：

```console
$ # 在一個剛剛建置成功的 Windows 節點上
$ ./verifications/measure.zsh
build first: /c/Users/lowei/proj/csv2/compile_csv2.zsh
$ echo $?
1
```

現存唯一一份 Windows 量測（`measure_output_windows.txt`，2026-08-30）是靠手動傳入 `CSV2=` 取得的，
而**那個咒語不存在於任何檔案裡**——README 說的是「執行這支腳本」，句號。於是那一欄實際上是不可重現的，
而它不可重現的方式看起來像「你忘了建置」。

Three measurement scripts named `release/csv2` unconditionally while the Windows
build produces `release/csv2.exe`, so the script exited "build first" on a node
that had just built successfully. The one Windows measurement on record was
taken by passing `CSV2=` by hand, an incantation that appears in no file.

## PE. 修好 OX 的那一版量測腳本，自己無聲地死掉

**狀態：已修（2026-09-08）。** 這一條是這個回合的主題演了第二遍。

`measure_parallel_rss.zsh` 的交錯版第一次執行時，在 `errexit` 與 `pipe_fail` 之下停在這一行：

```zsh
best_holding[$key]=$(grep -E 'parallel: holding' $log | head -1)
```

沒有 cap 壓力時就沒有 `holding` 行，於是 `grep` 回傳 1、命令替換繼承它、賦值失敗、`errexit` 殺掉
整支腳本——**而它已經先執行過 `: > $MEASURE_OUTPUT`**。留在磁碟上的是一個表頭和零列，stderr 上
一個字也沒有。

那個檔案讀起來像**一張被截斷的表**，不像一次死掉的執行。而「空的」才是那一列的正常情況。

修法有兩半：`|| true`，以及一個 `TRAPZERR`——因為一支安靜死掉的量測腳本，比大聲當掉的更糟，
它會留下一個看起來很合理的半成品。

The interleaved version of the RSS harness died silently on its first run: with
errexit and pipe_fail, a grep that finds nothing returns 1, the command
substitution inherits it, and the assignment kills the script -- after it has
already truncated the output file. What was left was a header and no rows, with
nothing on stderr: a file that reads like a table cut short rather than a run
that died. The empty case is the normal one.

## PF. 量測腳本在每個平台上寫同一個輸出檔名

**狀態：已修（2026-09-08），由 T278a 與 T279a／T279b 釘住。** 修 OW 的過程中撞到的。

這個 repo 為**每個平台**各保存一份已提交的量測紀錄（`measure_output.txt`、
`measure_output_windows.txt`、`measure_output_linux.txt`），而 `measure.zsh` 在所有平台上寫的都是
`measure_output.txt`。於是在 Windows 節點上執行那個**被記載的指令**，會覆蓋掉 macOS 的那份紀錄：

```console
$ # 在 Windows 節點上，跑完 ./verifications/measure.zsh 之後
$ git status --porcelain
 M verifications/measure_output.txt
$ git pull --rebase
error: cannot pull with rebase: You have unstaged changes.
```

**擋在「這件事」與「把 Windows 的數字掛在 macOS 的名字底下發表出去」之間的，只有 git 注意到有一個
未暫存的變更。** 一次 `git add -A` 就會跨過它，而 diff 裡看到的會是四個換了值的合理數字。

### 同一次還發現：表格與它自稱的來源不一致

README 說「原始量測保存在 `verifications/measure_output*.txt`」。而在 2026-09-08 稍早，表格引用的是
**五次交錯執行的最小值**，檔案裡是**單獨一次**執行——其中一列差了三倍（`0.0635` 對 `0.0212`）。
兩者都是同一個單位下看起來完全合理的數字，沒有任何東西回報這件事。

修法不是「把數字改對」，那只會撐到下一次量測。修法是 **T279**：把表格的十六個數字逐一與那四份
來源檔比對，並要求它們也出現在中文版裡。它會在任何一個節點重新量測之後失敗，直到表格被更新——
那是刻意付出的代價，另一個選擇是一頁引用著沒有任何檔案支持的數字。

The repo keeps one committed record per platform and this script wrote
`measure_output.txt` on all of them, so running the documented command on the
Windows node overwrote the macOS record in that node's working tree. The only
thing between that and publishing Windows numbers under the macOS name was git
noticing an unstaged change; `git add -A` steps over it and the diff shows four
plausible numbers with different values.

The same fix uncovered that the table and the files it names as its source
disagreed by 3x on one row, both being plausible figures in the same units. The
repair is not correcting the numbers -- that lasts until the next measurement --
but T279, which compares all sixteen published figures against the four files
and requires them in the translation too.

---

# 第 99 回合（2026-09-08，`--json` 作為機器介面）—— 弱點全在「封閉列舉」上

一個全新的 `claude -p` 行程，只讀兩份 README，主題不是「它會不會印出 JSON」，而是：**一個人能不能
對它寫一支腳本，而那支腳本會一直能用？**

**第 4 類是空的。** 二十個惡意值——含內嵌 NUL、單獨的 CR、ZWJ 序列、U+FFFE——在 `--json` 與
`--json-ascii` 底下**全部逐位元原樣返回**；非 UTF-8 是被拒絕而不是被 U+FFFD 汙染；輸出是真的串流
（24.7 MB 檔案第一行 0.01 秒、peak RSS 7.8 MB 平坦）；名為 `meta`、`record`、`fields`、`line`、
`error` 的欄位不會與外框衝突；重複欄名是被拒絕而不是靜默丟掉一個值。

**而這一頁的弱點全部是同一種：封閉的列舉。**「有三個碼」、「五個鍵」、「絕不是 JSON」——每一個都是
關於「什麼**不**存在」的承諾，而那正是**程式會去檢查、而讀散文的人不會**的那一種。

Category 4 empty. Twenty hostile values -- embedded NUL, lone CR, ZWJ, U+FFFE --
all returned byte-identical under both `--json` and `--json-ascii`; non-UTF-8 is
refused rather than corrupted; output is genuinely streamed; columns named like
the frame's own keys cannot collide; duplicate column names are refused rather
than silently dropping a value. Every weakness is the same shape: a CLOSED
ENUMERATION. Three codes, five keys, "never JSON" -- each is a promise about
what does NOT exist, and that is the kind a program checks and a prose reader
does not.

## PG. 「`#` 不論在哪裡都會觸發」過度概括了——真正的條件是「恰好一個欄位」

**狀態：已修（2026-09-08），由 T280a–T280d 釘住。** 四個案例覆蓋兩半：欄數相符的 `#` 行是資料、以 `#` 開頭的標頭是合法欄名、欄數不對的 `#` 行拿到的是不提 `#` 的欄數錯誤，以及分隔列只有在它是該行唯一欄位時才被拒絕。T272a 缺的正是後面那三個。

第 97 回合修 OU 時，我把那一段改成「它不論那一行在哪裡都會觸發」。實測：

```console
$ printf 'a,b\n1,2\n#note\n3,4\n' > one.csv        # 一個欄位
$ csv2 -r -i one.csv
csv2: record 2 (line 3) starts with '#'. …          rc=1     <- 觸發

$ printf 'a,b\n1,2\n#comment,x\n3,4\n' > two.csv    # 兩個欄位
$ csv2 -r -i two.csv
1,2
#comment,x                                          rc=0     <- 當成資料
3,4

$ printf '#a,b\n1,2\n' > hdr.csv                    # 標頭以 # 開頭
$ csv2 -r --json -i hdr.csv | head -1
{"meta":{…,"header":["#a","b"]}}                    rc=0     <- 合法欄名

$ printf 'a,b\n1,2\n#x,y,z\n' > three.csv           # 三個欄位
csv2: record 2 (line 3) has 3 fields but the header has 2     <- 從頭到尾沒提 '#'
```

真正的規則是：**一行恰好只有一個欄位時才會被那則訊息接住**，而 `#` 只是**選擇了訊息**，不是觸發
條件。觸發條件是欄數。這一頁自己寫著「一個叫 `#id` 的欄位是合法的」——那句才是行為，而我改寫的那
一段與它矛盾。

**而 T272a 通過了。** 它的 fixture 剛好是一個單欄位的 `#` 行，於是它釘住了程式的**窄**行為，卻沒有
釘住我寫進 README 的那句**寬**宣稱。一個與程式一致、卻與它本該保護的句子不一致的測試。

### 同一條規則的第二張臉：Markdown 分隔列

```console
$ printf 'a,b\n|---|,2\n' > md.csv
$ csv2 -r -i md.csv
|---|,2                                             rc=0
```

而這一頁說「一個含有 `|---|` 列的 `.csv` 或 `.csv2` **會**被拒絕」。同一個「恰好一個欄位」的述詞，
同一種「把訊息的選擇條件誤寫成觸發條件」的錯。

The predicate is ONE FIELD, not the `#`. A `#` merely selects which message a
one-field line gets; a `#` line with two fields is data at exit 0 and a header
starting with `#` is a legal column name -- which this page says elsewhere. The
sentence I wrote in round 97 claims more than the program keeps, and T272a
passed because its fixture happened to be the narrow case. The Markdown
separator claim has the identical shape.

## PH. 中文版仍然說「空儲存格也分辨得出來」，而英文版正在為那句話道歉

**狀態：已修（2026-09-08），由 T287a 釘住。** 那個案例檢查的是**那一對**文件的性質——兩份都要說 base64、兩份都不得再宣稱空儲存格分辨得出來——因為單看任一頁都讀得通，而那正是這個缺陷能存在的原因。

第 98 回合修 OY 時，我改寫了英文那一段（密文以 base64 存放，`4*ceil((len+28)/3)` 個字元，因此
**空儲存格分辨不出來**），也改了中文版的**量測表格**——但**沒有改中文版的加密段落**。

```console
$ grep -c base64 README.md README.zh-TW.md
README.md:2
README.zh-TW.md:0
$ sed -n '524p' README.zh-TW.md
空儲存格也分辨得出來。…
```

於是兩份文件現在在一個**與安全有關**的宣稱上互相矛盾，而英文那一段的內容，正是在說明那句中文話
為什麼是假的。

**這是 mistakes.md 第 3 條的形狀：一條規則只套用到它成立範圍的一部分。** 我修了兩份文件裡的一份，
而修的時候我兩份都開著。

I corrected the English paragraph in round 98 and the Chinese measurement tables
in the same commit, and left the Chinese encryption paragraph saying the exact
thing the English one now apologises for. The two pages contradict each other on
a security-relevant claim.

## PI. 「有三個碼」——而 `ambiguous-match` 是第四個

**狀態：已修（2026-09-08），由 T281a／T281b 釘住。** 修法不是把「三」改成「五」——那是同一個錯換個大小——而是說明這個集合**不是封閉的**並列出已見過的五個。T281b 用**正向**斷言（那兩頁必須說出它是開放的），因為第一版禁止舊字串時抓到了自己：修正後的段落在它自己的歷史註記裡引用了那句話。

```console
$ printf 'pkg,pkg,license\n1,2,MIT\n' > col.csv
$ csv2 -r --json -i col.csv
{"error":{"code":"ambiguous-match", …}}
$ grep -c ambiguous-match README.md README.zh-TW.md
0
0
```

`README.md:405` 寫著「There are three codes:」，而下一句是「**the `code` values themselves are
stable across versions**」——那句話讓這個列舉變成承重的。一支寫成三向分支加上
`default: unknown` 的腳本，在任何一個有重複欄名的檔案上都會掉進 default。

那則**訊息**本身很好，甚至指名了兩種解法；假的只有那個封閉列舉。

## PJ. 「一次編輯的拒絕絕不會是 JSON 錯誤物件」——它就是

**狀態：已修（2026-09-08），由 T282a 釘住。** 三處都改寫成那個窄的、為真的事實；「何時該停用」那張表底下移除該列的**理由**也一併更正。

```console
$ csv2 -update 1:a X --json -i e.csv --in-place
{"error":{"code":"conflicting-options","message":"--json is an output shape and …"}}
$ echo $?
1
```

這一頁在三個地方說了相反的事：「an edit's refusal is never a JSON error object」、
「an edit's refusal is available only as text on stderr」（在「何時該停用」那張表裡）、以及
「JSON error objects … are for READS」。

它們想說的那件事是**真的而且有價值**：你拿不到「那次編輯自己的錯誤」的 JSON，因為 `--json` 會先被
旗標衝突攔下來。但**照字面寫出來的那三句，是在叫一個腳本作者不要費事去解析**——而那讓他失去一條
本來可以運作的程式路徑。

## PK. `--include-headers` 多出一個鍵、`record` 是 0、而 `matched` 是 0

**狀態：已修（2026-09-08），由 T283a 釘住。**

```console
$ csv2 -contains pkg --include-headers --json -i h.csv
{"meta":{"format":"csv","headers":1,"fields":2,"header":["pkg","license"]}}
{"record":0,"field":1,"header_row":"0","header_en":"pkg","value":"pkg","line":1}
{"meta":{"records":1,"matched":0}}
```

三件事都沒有被記載：

1. **`header_row`。** 那一頁把 cell-hit 的形狀**逐一列舉**過（「carries `record`, `field`,
   `header_en` … `value` and `line`, and has no `fields` object at all」）。`grep header_row` -> 兩份
   文件皆 0 命中。
2. **`record` 是 `0`。** 這一頁說標頭位址印成 `0`／`0a`／`0b`，而**沒有任何動詞接受它**——所以一支
   把 `.record` 餵回 `-get` 的腳本會斷，而 `--json` 這一層沒有任何地方警告它。
3. **只有標頭命中時 `matched` 是 0**，而串流裡明明有一行命中。
   `if [ "$(… .meta.matched)" -gt 0 ]` 會回報「沒有命中」。

## PL. 早退的消費者拿到的是 141，而這一頁一次都沒提過

**狀態：已修（2026-09-08），由 T284a 釘住。**

```console
$ csv2 -r --json -i big.csv | head -1 >/dev/null
$ print $pipestatus
141 0
$ # stderr 是空的
```

`grep -c 141` 與 `grep -ci SIGPIPE`：兩份文件皆 **0**。而這一頁說「每一種失敗都以 1 結束」再加上
「你必須檢查結束狀態」，會直接把一個**正常**的早退消費者引導成「這是失敗」。

實際行為是理想的——141、乾淨、stderr 全空——而它值得一句話。

## PM. `--json` 的截斷**有**結構性標記，而這一頁說沒有

**狀態：已修（2026-09-08），由 T285a 釘住。**

```console
$ csv2 -r --json -i bad.csv > o; echo $?
1
$ wc -l < o
29052
$ tail -1 o
{"record":29051,"line":29052,"fields":{…}}          <- 不是 meta

$ csv2 -r --json -i good.csv | tail -1
{"meta":{"records":200000,"matched":0}}             <- 正常結尾
```

「錯誤」那一節說被截斷的 **CSV**「沒有任何標記」，那是對的；但它讓讀者以為 JSON 也一樣。
**JSON 有：結尾那行 meta 不見了。** 對一個 `--json` 的腳本作者來說，這是這一整節裡最有用的一件事。

## PN. `.md` 的 `format` 是 `"csv"`，而 `format` 的值域從未被列出

**狀態：已修（2026-09-08），由 T286a 釘住。**

```console
$ csv2 -r --json -i t.md | head -1
{"meta":{"format":"csv","headers":1,"fields":2,"header":["a","b"]}}
```

一個依 `meta.format` 分支的消費者，**分不出 Markdown 表與 CSV**。而 `format` 到底有哪些可能的值，
兩份文件都沒有列出——只有 `"lines"` 在一個表格註腳裡出現過。

## PO. 三個 Unicode 分行字元原樣輸出，而 `--json-ascii` 被描述成只是外觀

**狀態：已修（2026-09-08），由 T286b 釘住。**

U+0085（NEL）、U+2028（LINE SEPARATOR）與 U+2029（PARAGRAPH SEPARATOR）以原始位元組輸出。那是合法的
JSON、也是合法的 JSON Lines（分隔符是 `\n`），`jq` 與 `while IFS= read -r` 都沒問題。但一個用
Python `str.splitlines()` 分行的消費者——那是很平常的寫法——會把 8 行變成 11 行，其中 6 行是無法
解析的碎片。

`--json-ascii` 完全解決它（三者都變成 `\uXXXX` 轉義）而且不花任何代價。這一頁只把 `--json-ascii`
描述成「escapes non-ASCII characters」，讀起來像是外觀選項，從未把它與**分行安全**連起來。

## PP. 四個較小的缺口

**狀態：已修（2026-09-08）。** 第 1、3 兩項由 T286c 釘住；第 2、4 兩項是純敘述，已寫進 `--json` 那一節。

1. **`-t` 在 `--json` 底下是靜默無效的**（兩者都輸出 3 行）。這一頁很仔細地解釋了 `-rownum` 為什麼是
   **被拒絕**而不是被忽略；`-t` 什麼都沒有。
2. **`--filter --json` 的紀錄形狀從未被寫出。** 那一段列舉了 plain、`-A/-B/-C` 與 `-r` 三種形狀，
   跳過了這一種。
3. **沒有「零筆紀錄」的 `--json` 範例。** 那個退化輸出是兩行 meta、中間什麼都沒有。而
   「第一行與最後一行是 metadata」的說法，正好**邀請**讀者去切 `2 … n-1`——受測者的消費腳本就是
   這樣壞掉的。
4. **`meta.records` 的兩種讀法。**「記錄編號走到哪裡」照字面是對的，但它對**除了 `-head` 與
   `-mid a,b` 以外**的每一個動詞都等於檔案總筆數。那句話住在 `-contains` 那一節，離 `-head` 的
   說明約 200 行，而且緊鄰著「為什麼刻意沒有 `total`」那一段。一支把 `records` 讀成筆數的腳本，
   六次會對五次。

---

# 第 100 回合（2026-09-08，一個真的要交差的人）—— 這一系列最後一回合

前 99 回合每一次都是「章節取向」。最後一回合換一個從未用過的形狀：**給一份真實的、七步的工作**
——清理一份髒 CSV、做出互相吻合的報表與計數、去識別 email 但保留可比對性、可復原地改一格再復原、
加一欄並同時交給 JSON 消費端與一份已有其他表格的 Markdown 文件、對 20 萬筆做效能決策並驗證它有效，
最後寫出「README 沒給、但交接時必須說」的五句話。

**第 4 類是空的。** 九個結束狀態、每一則拒絕與它的 `code`、兩列標頭上的 `:hmac:` 標記、
`--json-ascii` 的分行保證、索引加速、`--dry-run` 的逐位元相同、失敗編輯的備份清理、`--md-table`
的文件行號、索引過期的靜默、串流截斷的陷阱——受測者測過的每一個被記載的宣稱，程式都是對的。

**而受測者自己回報了三次「我以為成功了、其實沒有」，第一次正是這棵樹的全部主題：**

> 我搜尋 `user042@example.com`，而那些 email 是 `user42@example.com`。零命中。csv2 以 0 結束、
> 什麼都沒印，而我從一次**什麼都沒找到的搜尋**上讀出了 2.8 倍的加速比，並且準備把它寫下來。

救他的是回頭重讀 `-debug` 那一行 `parallel: 200000 records, 0 matched`——那行字在他下結論之前就在
螢幕上了。

## PQ. 中文版那個自我指涉的註記，描述的是一個不再存在的矛盾

**狀態：已修（2026-09-08）。** 註記改成過去式，說出那一段**先前**是什麼。

第 99 回合修 PH 時，我在中文的加密段落**後面**加了一段斜體註記：「英文版在 2026-09-08 改對了，而
這一段在同一個 commit 裡被漏掉，於是兩份文件在一個與安全有關的宣稱上互相矛盾了一天。」

而它正上方那一段**已經在同一次編輯裡修好了**。於是這個註記緊接在一段正確的文字後面，宣稱它是錯的。
**一個讀者照著它做的事，是去不信任一段正確的段落。**

歷史註記在這棵樹上是有價值的（「這一頁直到 X 日為止說的是 Y」），但它必須說**那一段先前**是什麼，
而不是說**它現在**是矛盾的。我寫的時態是錯的。

A historical note must say what the paragraph USED to say. This one says the
paragraph IS missing the correction, sitting directly beneath the corrected
text, so a reader acting on it distrusts a correct paragraph.

## PR. 中文版仍然承諾「`code` 的值跨版本穩定」，而英文版已經移除

**狀態：已修（2026-09-08），由 T295a 釘住。** 那個案例把「兩頁一致」從**一對**升級成一個**類別**：機器介面上每一個承重的詞都必須同時出現在兩份文件，而且一個從某一頁移除的承諾不得在另一頁存活。T287a 抓不到 PR，因為它釘的是加密那一對。

```console
$ grep -c 'stable across versions' README.md
0
$ sed -n '382p' README.zh-TW.md
或把這兩個 code 當成同一類；`code` 這些值本身在版本之間是穩定的。
```

第 99 回合修 PI 時，我把英文那句「the `code` values themselves are stable across versions」拿掉了
——因為正是那句話讓封閉清單變成承重的——而中文版那句還在。於是一個讀中文頁的腳本作者會寫一個封閉的
switch，讀英文頁的會寫一個 default 分支。

**而我在同一個回合裡，才剛為 PH 寫下 T287a。** 那個案例釘住的是**加密那一對**，不是「兩頁必須一致」
這個**類別**。一個只釘住一個實例的守衛，擋不住同一個錯誤搬到隔壁段落。

I removed the stability promise from the English page in round 99 and left it in
the Chinese one -- in the same round in which I recorded PH (the same defect,
one paragraph away) and wrote T287a for it. That case pins ONE pair, not the
class, so the same mistake moved next door unobstructed.

## PS. 兩個無條件的宣稱，其實與緩衝區大小有關

**狀態：已修（2026-09-08），由 T294a／T294b 釘住。** 兩個宣稱都補上了前提；T294a 斷言小檔上是 0 而不是 141，T294b 要求兩份文件都寫著那個前提——因為只斷言行為，擋不住「未來某次編輯又把限定詞拿掉」。

```console
$ printf 'a,b\n1,2\n3,4\n' > small.csv
$ csv2 -r --json -i small.csv | head -1 >/dev/null
$ print $pipestatus
0 0                                   <- 不是 141

$ printf 'a,b\n1,2\nx,y,z\n' > bad.csv
$ csv2 -r --json -i bad.csv > o; echo $?
1
$ wc -c < o
0                                     <- 不是「非空」
```

兩句都在大檔上為真、在小檔上為假，因為輸出還沒離開緩衝區。我在第 99 回合寫「一個提早停止的消費者
拿到的是 141」時，寫成了無條件的。

**而這與它所取代的那個缺陷是同一個物種。** PI 的問題是「一個沒有說出例外的封閉列舉」；PS 的問題是
「一個沒有說出前提的承諾」。兩者都是**在一個為真的觀察上，去掉了讓它為真的那個條件**。一個拿小
fixture 去驗證的仔細讀者，會得到相反的結果，並得出「這一頁在說謊」的結論——而說謊的是緩衝區。

Both are true on a large file and false on a small one, because the output has
not left the buffer. I wrote the 141 sentence unconditionally in round 99. It is
the same species as the closed enumeration it replaced: a promise with its
precondition removed.

## PT. 沒有「精確整格」的搜尋，而那張限制表沒有列出這一條

**狀態：已修（2026-09-08），由 T291a 釘住。** 限制表新增了「精確的整格搜尋」那一列，含一份實測過的 jq 做法；T291a 釘住的是「限定欄位仍然是子字串比對」這個事實。

第 2 步要的是「哪些套件用了我在意的授權，只看授權那一欄，而且計數要與清單吻合」。最直覺的做法是
`-contains MIT --search-column license`——而 `-contains` 是**子字串**比對，所以一個值為 `MIT-0` 或
`NON-MIT` 的儲存格也會命中。

「何時該停用」那張表列出了「不分大小寫」與「不管在哪一欄」，卻**沒有列出「精確整格比對」**。於是
一個讀完整張表的人，會以為 `--search-column` 就是他要的那個限定。

`-update-where` **是**精確比對的（它的訊息是「no data cell equals」），所以這個工具裡兩種語意都有，
只是只有一種能拿來搜尋，而那一頁沒有把它們對照起來。

`-contains` is substring, so `-contains MIT --search-column license` also matches
`MIT-0` and `NON-MIT`. The limits table lists case-insensitivity and column
scoping and omits exact whole-cell matching, so a reader who read the whole table
believes `--search-column` is the constraint they wanted. `-update-where` IS
exact -- both semantics exist and the page never contrasts them.

## PU. `-add-column N` 在 `width+1` 是合法的並且會附加，而那一頁沒說

**狀態：已修（2026-09-08），由 T288a／T288b 釘住。**

```console
$ printf 'pkg,license\nzlib,MIT\n' > f.csv
$ csv2 -add-column 3 'note' -i f.csv -o a.csv        # 兩欄檔案，位置 3
$ head -1 a.csv
pkg,license,note                                     rc=0

$ csv2 -add-column 4 'x' -i f.csv -o b.csv
csv2: -add-column 4: this file has 2 columns, so the highest position is 3, which appends
```

**程式自己的錯誤訊息裡就寫著那一頁漏掉的規則。** 而旁邊的 `-insert` 明講它**不能**這樣做、並要人改用
`-append`——因此最自然的推論恰好是反的。

## PV. csv2 一次只報一個錯，而清理一份髒檔案因此是 N 趟

**狀態：已修（2026-09-08），由 T293a 釘住。**

一個含兩處欄數錯誤的檔案，只會得到**第一處**的訊息（兩行，那是同一則訊息的雙語）。要清乾淨一份
同事給的檔案，本質上是「修一處、再跑一次」重複 N 次。這一頁從未說出這件事，也沒有提供一個
「一次列出全部」的模式。對「把一份髒 CSV 弄到可讀」這個最常見的入門任務，那是它最先撞到的牆。

## PW. 同一個 N 上的多個 `-insert` 依「參數順序」解析

**狀態：已修（2026-09-08），由 T288b 釘住。**

```console
$ csv2 -insert 1 'a,1' -insert 1 'b,2' -i f.csv -o c.csv
$ csv2 -r -i c.csv | head -3
a,1
b,2
zlib,MIT
```

行為是明確且合理的，只是沒有被記載——而「兩個插入指向同一個位置」是一支腳本組出命令列時很容易產生
的情況。

## PX. `-o` 必須是一般檔案，而只有錯誤訊息說得出來

**狀態：已修（2026-09-08），由 T289a 釘住。**

```console
$ csv2 -r -i f.csv -o /dev/null
csv2: -o /dev/null is not a regular file; -o writes a temp file beside the destination and renames it
```

那則訊息很好，還說出了**為什麼**。但一個想「把輸出丟掉」的人，會先撞上它才知道。

## PY. `.csv2` 支援 RFC 4180 的引號，而格式表讀起來像是不支援

**狀態：已修（2026-09-08），由 T290a 釘住。**

格式表把「引號內的逗號與換行」記在 `.csv` 那一列，而 `.csv2` 那一列只寫「每行一筆；`\n` 與 `\r`
以跳脫表示」。實測：

```console
$ printf 'a,b\n甲,乙\n"x,y",2\n' > q.csv2
$ csv2 -get 1:1 -i q.csv2
x,y
```

它**支援**引號內的逗號與成對的雙引號，只禁止**原始的換行**。受測者說這是第 1 步唯一承重的事實，
而他是靠實測才知道的。

## PZ. 兩處易漏

**狀態：已修（2026-09-08）。** 第 1 項由 T292a 釘住；第 2 項是定義，已寫進 `-count` 那一段。

1. **`--md-style preserve` 在 CSV 輸入上的行為等同 `compact`。** 這一頁說過一次，而它很容易被略過
   ——受測者因此交給人類讀者一張沒有對齊的表，rc=0、沒有任何警告。
2. **`-count` 的「同伴」沒有定義。** 第 97 回合寫的是「`-count` 不接受同伴」，而「同伴」只能從
   「哪些不是同伴」的例子（`--no-index`、`--headers`、`-debug`）反推。

---

## QA. Windows：`-o` 或 `-log` 指向 `NUL` 時，csv2 **當機**而不是拒絕

**狀態：已修（2026-09-08），由 T289a 釘住。這是第 95 回合以來第一個第 4 類缺陷，而它是被第 100 回合
新增的 T289a 在「那個回合沒有測到的節點」上抓到的——而 T289a 是為了一個**文件**缺口而加的。**

macOS 與 Linux 上，`-o /dev/null` 會得到一則有記載的拒絕。Windows 上：

```console
$ csv2 -r -t -i t289.csv -o NUL
$ echo $?
132                     <- 128+4，SIGILL
$ # stderr：0 位元組
```

`/dev/null` 也一樣（MSYS 會把它改寫成 `NUL` 再交給原生程式）。

### 已確立的事實

| 目的地 | rc | 備註 |
|---|---:|---|
| 一般檔案 | 0 | 正常 |
| 一個目錄 | 1 | 訊息良好，指名原因與出路 |
| `NUL`、`nul`、`sub/NUL` | **132** | stderr 全空 |
| `NUL.txt`、`AUX`、`PRN`、`COM1` | 0 | 不觸發 |
| `-so > /dev/null`（文件建議的做法） | 0 | 正常 |
| `-log NUL` | **132** | 同樣的形狀 |

**崩潰早於「開啟 log」那一步。** `csv2 -r -t -i f.csv -o NUL -log g.log` 之下，`g.log`
**根本沒有被建立**——而 log 是在 `validate()` 之前開的。因此崩潰發生在參數解析之後、開 log 之前或
之中，這也解釋了為什麼連 `-debug` 的 INFO 那一行都沒有印出來。

`-count -o NUL` 會得到第 97 回合那道 `-count` 拒絕（rc=1），所以 `validate()` 最前面那一段確實跑到了。

### 那個 trap 是 `resolved()`

`URL(fileURLWithPath:).resolvingSymlinksInPath()` 在一個 Windows 裝置名字上會 trap。每一項觀察都只
指向這一個呼叫：

- `-o` 與 `-i` 的「是不是同一個檔案」比對在 `validate()` 的**前段**，早於「不是一般檔案」那則拒絕、
  也早於「目錄不存在」那則——那正是 `-o nodir/NUL` 死掉、而 `-o nodir/out.csv` 抵達了後者的原因。
- `-log NUL` 經由 `refuseLogAliases` 走到**同一個**比對，而它在 log 被開啟之前執行——那正是
  `-log g.log` 從未建立 `g.log` 的原因。
- `-i nosuch.csv -o NUL` 死在輸入被開啟之前。

**我第一次的夾擊指錯了函式。** 我把它夾到 `Platform.fileKind`，據此改寫了那個函式，推上去，
而在節點上崩潰**原封不動**。那次改動留著——它現在讓那則拒絕說得出正確內容——但它沒有修好任何東西。
夾擊的邏輯本身是對的（`-o NUL -so` 走到前面的拒絕、`-o nodir/NUL` 走不到後面的），錯的是我漏看了
「同一性比對排在那兩者之間」。**一個正確的推理，套在一份不完整的順序上。**

### 修法，以及它在 Windows 上花掉的三次建置

`Platform.normalisedPath` 改用 `GetFullPathNameW`；`fileKind` 改用「以零存取權開啟的 handle 上的
`GetFileType`」，因為 `GetFileAttributesW` 對 `NUL` **是有答案的**，而且答的是「不是目錄」——於是
只問屬性的版本仍然把裝置當成一般檔案，當機沒了，但拒絕變成了暫存檔那一則。

過程中有三個「只在 Windows 上出現」的建置失敗，而 macOS 每一次都毫無怨言地編譯完成：

1. `#endif` 收得太早，`let fmt = UInt32(st.st_mode)` 落在條件之外，指向一個 Windows 上不存在的變數。
2. Windows 分支被放進 `main.swift`，而那個檔案**沒有** import WinSDK——`Platform.swift` 才有。
3. `String(decodingCString:)` 已 deprecated，而這棵樹以 `-warnings-as-errors` 建置。

第 2 個尤其值得記：`Platform.swift` 的檔頭寫著它是「唯一一個知道這是哪個作業系統的檔案」，理由是
「在每個呼叫點旁邊各放 `#if canImport(...)` 正是移植腐化的方式……漏掉一處只會在那個平台上、幾個月後
才變成建置錯誤」。**那段文字預言了我當天犯的錯。**

The trapping call was `resolved()` --
`URL(fileURLWithPath:).resolvingSymlinksInPath()` on a Windows device name.
My first bracketing named `fileKind` instead; I rewrote that function on the
strength of it, pushed, and the crash was untouched on the node. The bracketing
logic was sound and the ordering I applied it to was incomplete: the identity
comparison sits between the two refusals I had used as bounds. The fix cost
three Windows-only build failures that macOS compiled without complaint, the
second of which was putting the Windows branch in main.swift -- a file whose
sibling's header already says why that goes wrong.

### 為什麼這一條重要

一個帶著**空 stderr** 的當機，是這個工具明確拒絕的那一種失敗：它既沒有說出原因，也沒有說出出路，
而 rc=132 在大多數腳本裡與「被訊號殺死」無法區分。而觸發它的，是一個完全合理的意圖——「把輸出丟掉」
——而那一頁對那個意圖的答案（`-so`）是好的，只是使用者要先撞上這個才會去讀它。

On Windows, `-o NUL` (and `/dev/null`, which MSYS rewrites to it) exits 132 --
SIGILL -- with an empty stderr, where macOS and Linux give the documented
refusal. `-log NUL` does the same. The crash precedes the opening of the log
file: with `-log g.log` alongside, `g.log` is never created, which also explains
why not even the `-debug` INFO line appears. A directory destination is still
refused correctly, and `NUL.txt`, `AUX`, `PRN` and `COM1` do not trigger it.

WHICH call traps is not yet established. Two candidates are untested:
`Platform.appendWrite`, which uses the non-throwing `FileHandle.write(_:)` that
fatalErrors on failure, and `resolved()`/`sameFile()`, which run
`resolvingSymlinksInPath()` over the destination. This entry deliberately
records that as unknown rather than guessing.

## QB. 修 QA 時把 Windows 的 symlink 處理弄壞了（七個案例）

**狀態：已修（2026-09-08），由既有的 T129b／T129c／T130a1／T130b／T229b／T229d／T229e 抓到並釘住。
這一條是我在修 QA 的過程中造成的，而它曾經存在於已推送的 commit（240fc30、a799de4）裡。**

修 QA 時，我把 Windows 的 `resolved()` 改成只用 `GetFullPathNameW`，並在註解裡寫下理由：

> *GetFullPathNameW does not follow symlinks. It does not need to: this function normalises spelling,
> and `sameFile` asks the filesystem for identity separately and treats that as the authority.*

**那句話是假的，而它是我寫的。** `resolved()` 不只用來判斷「兩個路徑是不是同一個檔案」，它也用來決定
**寫到哪裡**。Windows 節點用七個失敗說出這件事：

```
FAIL  T129b  the symlink was replaced by a regular file
FAIL  T129c  and the edit landed on the file it points at (got 'x', want …)
FAIL  T130a1 the symlink was replaced by a regular file
FAIL  T130b  and the data landed in the file it points at (got '9', want '1')
FAIL  T229b  backup is not a regular file
FAIL  T229d  the edit still reaches the symlink target (got 'old', want 'new')
FAIL  T229e  the input symlink was replaced
```

也就是說：一次經由 symlink 的 `--in-place` 編輯，會把**那個連結**換成一般檔案，而不是寫進它指向的
目標；而 `--backup` 備份的是連結而不是檔案。

**修法**：已存在的路徑改由 `GetFinalPathNameByHandleW` 解析（它會跟隨連結），並在 handle 開不起來時
——每一個還不存在的 `-o` 目的地——退回 `GetFullPathNameW`，那對它是正確的，因為沒有連結需要跟隨。
回傳值的 `\\?\` 前綴會被去掉，讓結果能與呼叫端打出來的路徑比較。

### 為什麼把它寫在這裡

它已經修好、四節點全綠，而且**抓到它的測試全部是既有的**——沒有補任何新案例。那正是它必須被寫下來
的理由：一個「已經修好、沒有留下新測試」的缺陷，在樹上完全看不見，而下一個動 `resolved()` 的人會
需要知道「那裡曾經有人踩過，而踩的方式是相信了一句自己寫的註解」。

**它的形狀是第 100 回合剛歸納出來的那一條，發生在第 100 回合自己的修正裡**：一次更正寫於信心最高的
時刻，而它的理由宣稱的比被檢查過的更多。`blind-test-flow.md` 結尾那一節開的藥方是兩次 grep——其中
第二次是「這個新句子在你做得出來的最小輸入上還成不成立」。我沒有跑那一次。

Fixing QA broke Windows symlink handling in seven cases, and the break shipped
in two pushed commits. I changed `resolved()` to use GetFullPathNameW alone and
wrote a comment saying following symlinks was unnecessary because `sameFile`
asks for identity separately. `resolved()` also decides WHERE TO WRITE: an
`--in-place` edit through a symlink replaced the link with a regular file
instead of writing to its target, and `--backup` backed up the link. Now
resolved through GetFinalPathNameByHandleW, which follows links, with
GetFullPathNameW as the fallback for a path that cannot be opened -- every `-o`
destination that does not exist yet -- where there is no link to follow.

Recorded although it is fixed and every case that caught it already existed:
a defect that leaves no new test behind is invisible in the tree, and the next
person to touch `resolved()` needs to know someone was here and got it wrong by
believing a comment they had just written themselves.

## QC. `release.zsh` 在唯一必須成功的那個 commit 上拒絕：一個 tag 上

**2026-09-10 發現，動手做 aarch64 封存之前。已修。**

`release.zsh` 檢查「執行檔回報的 build id 與 HEAD 相符」。它找的是短雜湊：

```zsh
HEAD_SHORT=$(git rev-parse --short HEAD)
if [[ $REPORTED != *"$HEAD_SHORT"* ]]; then ... exit 1
```

而執行檔裡的 build id 來自 `git describe --always --dirty`。**在一個 tag 所指的 commit 上，
`describe` 回答的是 tag 名稱，不含任何雜湊。**

### 重現

```
$ git worktree add --detach /tmp/wt v0.1.0 && cd /tmp/wt
$ ./compile_csv2.zsh && ./release/csv2 --version
csv2 0.1.0 (v0.1.0)
$ ./release.zsh
the binary reports [csv2 0.1.0 (v0.1.0)] but HEAD is 8d5600e; rebuild before releasing
執行檔回報 [csv2 0.1.0 (v0.1.0)]，而 HEAD 是 8d5600e；發行前請重新建置
rc=1
```

**重建不會有任何幫助**——重建產生的是同一個字串。那則訊息把讀者送去一個做了也不會改變結果的
動作，而那比不給建議更糟。

### 為什麼它是這一族的第三次

這道檢查**已經因為同一個理由被修過一次**。原本它比對相等；tag 出現後 `describe` 開始回答
`v0.1.0-4-g3515258`，於是它拒絕了 tag 之後的每一次建置，改成了「包含」。**而「包含」仍然
假設那個字串裡有雜湊。** 在 tag 上沒有。修一次、修的是它的一種形式，不是它成立的範圍——
`mistakes.md` 第 3 條。

### 修法

不要重新推導 build id，**問產生它的那個運算式**：

```zsh
EXPECTED_ID=$(git describe --always --dirty)
[[ $REPORTED == *"$EXPECTED_ID"* ]] || refuse
```

`compile_csv2.zsh` 與 `compile_csv2_linux.zsh` 用的就是這一行。同一個來源，因此兩者在形式上
不可能再分歧。

**但「包含」是錯的，而且錯得比原本的缺陷更糟。** 上面那個 `*"$EXPECTED_ID"*` 是這個修正的
第一版，它在測「拒絕」那個方向時被抓到：

```
EXPECTED_ID = v0.1.0
REPORTED    = csv2 0.1.0 (v0.1.0-13-g1750de3)
[[ $REPORTED == *"$EXPECTED_ID"* ]]  → 真
```

一個晚了十三個 commit 的執行檔**含有** `v0.1.0` 這個子字串，於是會被當成那次 release 出貨。
原本的缺陷只是拒絕了一個好的建置；這一版會放行一個壞的。

正確的是**錨定**——版本字串的格式是 `csv2 <版本> (<id>)`，所以比對結尾：

```zsh
EXPECTED_ID=$(git describe --always --dirty)
[[ $REPORTED != *"($EXPECTED_ID)" ]] && refuse
```

四種形式實測：`(v0.1.0)` 通過；`(v0.1.0-13-g1750de3)`、`(8d5600e)`、`(v0.1.0-dirty)` 全部拒絕。

**這道檢查至今錯了三次，三次都是同一個動作**：去列舉那個字串「可能長什麼樣」，而不是去問它、
或錨定它。T299 現在把這件事釘住——而且它是從 `release.zsh` 裡**取出那個運算式**來測的，不是
抄一份，因為抄一份就是第四個會忘記更新的地方。

`release.zsh` refused at a tag -- the one commit it exists to serve. It looked for the short
hash inside the reported build id, and `git describe` answers with the TAG NAME and no hash at
a tagged commit. Its advice, "rebuild before releasing", leads to the identical string. The
same check had already been corrected once for the same reason, from equality to containment,
and containment still assumed a hash was in there. The first attempt at the fix compared
CONTAINMENT against `git describe`'s answer and was worse than the bug: at v0.1.0 the expected
id is `v0.1.0`, which `csv2 0.1.0 (v0.1.0-13-g1750de3)` contains, so a binary thirteen commits
later would have shipped as the release. The original defect only refused a good build; that
one would have passed a bad one. It is anchored now -- the string ends with `(<id>)` -- and
all four forms were exercised. Three wrong versions of one check, each one enumerating the
shapes that string can take instead of anchoring it, which is why T299 pins it by EXTRACTING
the expression from release.zsh rather than copying it.

## QD. 內嵌的 build id 不可重現：同一份原始碼，兩次建置給出不同的版本字串（2026-09-10 修正，T303a–d）

**2026-09-10 發現，同日已修。** 它需要的是一個決定而不是一個 patch，而那個決定在同一天下了
（「兩者都印」，見底下）。

*這一行在修好之後仍然說著「未修」，直到有人問「還有什麼待辦」時逐條盤點才發現。一個標題底下的
狀態行，與它底下那些不斷追加的段落是反向漂移的：段落記錄了發生的事，狀態行記錄了寫下它時的
判斷，而沒有任何東西會把後者拉回來。* This status line went on saying "not fixed" after it was
fixed, and was caught only by a stocktake. A status line under a heading drifts away from the
sections appended below it: the sections record what happened, the line records what was
believed when it was written, and nothing pulls the second forward.

`--version` 印的 build id 來自 `git describe --always --dirty`，而 `describe` 的答案取決於
**建置當下有沒有 tag**，不取決於原始碼。

v0.1.0 已發布的三份封存裡，執行檔回報：

```
$ zstd -dqc dist/csv2-0.1.0-macos-arm64.tar.zst | tar -x && ./csv2-0.1.0-macos-arm64/csv2 --version
csv2 0.1.0 (8d5600e)
```

純短雜湊——因為它們是在 `v0.1.0` 這個 tag **被打之前**建的。而今天在**同一個 commit**
（8d5600e）上建置，得到的是 `csv2 0.1.0 (v0.1.0)`。

### 後果

1. **aarch64 那份補建的封存，版本字串會與另外三份不同**，即使原始碼一模一樣。這不是能靠
   重建解決的——那個差異來自 tag 的存在，而 tag 不會消失。
2. 更一般地：**一個內嵌的 build id 若不能從原始碼重現，它就不能用來回答「這個執行檔是從哪裡
   來的」**，而那是它存在的唯一理由。

### 兩個選項，尚未決定

- **改用 `git rev-parse --short HEAD`**：永遠可重現，但失去了「這是一個 release 建置」這個
  一眼可見的資訊。
- **兩者都印**：`csv2 0.1.0 (v0.1.0 / 8d5600e)`。可重現的部分與可讀的部分並存，代價是版本行
  變長，而且既有的三份封存仍然只有前者。

**這條先寫下來、不先修。** 它會改變一個對外可見的字串，而已經有三份封存帶著舊的形式出去了。

### 2026-09-10：已修，決定是「兩者都印」

使用者選了「兩者都印」。build id 現在**永遠帶著那個 commit**，而在有 tag 時也說出 tag：

| 情況 | `--version` 印出 |
|---|---|
| 正好在一個 tag 上 | `csv2 0.1.1 (v0.1.1 / a1b2c3d)` |
| tag 之後 N 個 commit | `csv2 0.1.1 (v0.1.1-5-ga1b2c3d)`（describe 本來就帶著雜湊，不重複印） |
| 沒有任何 tag | `csv2 0.1.1 (a1b2c3d)` |
| 沒有 `.git`（guest 的 payload） | `csv2 0.1.1 (unknown)`——關於那次建置的一句真話 |

規則放在**一個地方**：`build_id.zsh`，由 `compile_csv2.zsh`、`compile_csv2_linux.zsh` 與
`release.zsh` 共同 source。**「蓋章的一方」與「檢查那個章的一方」因此不可能對它的形狀有不同
意見**——而 release.zsh 的版本檢查已經錯過三次（QC），三次都是去列舉 `git describe` 可能回答的
形式。

`compile_csv2_win.bat` 帶著一份 batch 副本（它 source 不了 zsh）。T303 釘住兩者都必須滿足的那個
性質——**`--version` 一定含有 HEAD 的短雜湊**——所以一份漂掉的副本會被回報，而不是在某次出貨
當中才被發現。T303b 另外檢查三支 zsh 腳本真的在問 `build_id.zsh`：一支改回直接呼叫
`git describe` 的腳本，在「tag 之後的 commit」上會通過，**只在正好位於 tag 上時失敗，也就是某次
出貨當中**。

**已發布的三份 v0.1.0 封存維持舊形式**，那無法回頭改；而 v0.1.1 的四份會一致。

Fixed on 2026-09-10; the decision was to print both. The build id now always carries the
commit and says the tag when there is one, and the rule lives in one place -- `build_id.zsh`,
sourced by both compile scripts and by release.zsh -- so the thing that stamps and the thing
that checks cannot disagree about its shape, which is what went wrong three times in QC. The
batch build carries a copy that cannot source zsh; T303 pins the property both must satisfy, so
a drifted copy is reported rather than found during a release, and T303b checks the zsh scripts
still ask build_id.zsh, because one that went back to `git describe` would pass everywhere
except AT a tag.

### 未驗證的那一半：batch 副本在 tag 上的分支

`compile_csv2_win.bat` 那份副本，在 Windows 節點上**只驗到一半**：

| 分支 | 狀態 |
|---|---|
| tag **之後**（describe 已帶雜湊 → 不重複） | ✅ 實測 `BUILD=v0.1.0-33-g2348064` |
| **正好在 tag 上**（describe 沒有雜湊 → 要接起來） | ❌ **未驗證** |

而未驗證的那一條，正好**只在出貨當中才會觸發**。

停在這裡的理由是：五次遠端嘗試全部掛在「透過多層 shell 造一個 .bat」這件事上，不是掛在被測的
目標上（第一次抽取式的測試是成功的）。繼續下去是在除錯我的命令管線，不是在除錯那段 batch。

已做的補救：把原本的 `||` 改成 `if errorlevel 1`。`||` 放在括號區塊內、又接在重導之後，在 batch
裡的結合方式難以預測——而那正是這條分支的形狀。

**在那台機器上驗證它的一行指令**（在 `csv2` 的 checkout 內）：

```
git -c advice.detachedHead=false worktree add ..\csv2-tag v0.1.0
cd ..\csv2-tag && compile_csv2_win.bat && release\csv2.exe --version
```

預期看到 `csv2 0.1.0 (v0.1.0 / 8d5600e)`。看到 `(v0.1.0)` 就表示那條分支沒有觸發。

Half verified on the Windows node: the past-a-tag branch was exercised and gave
`v0.1.0-33-g2348064`; the AT-a-tag branch, which joins the two halves, was not -- and that is
the branch that only fires during a release. Five remote attempts all failed in the plumbing
that builds a .bat through several shell layers rather than in the target, so this stops here
rather than debugging the plumbing. The `||` was replaced with `if errorlevel 1`, since `||`
inside a parenthesised block after a redirect is the least predictable form in batch. The
one-line check for whoever is at that machine is above.

### 2026-09-10 稍晚：那個缺口關掉了，而關掉它的是一個暫時的 tag

不必等到出貨。在 Windows 節點上打一個**本地的**暫時 tag，建置，再刪掉：

```
git tag -a ztmp-buildid -m tmp
cmd //c ".\compile_csv2_win.bat"
release\csv2.exe --version     ->  csv2 0.1.0 (ztmp-buildid / ea96044)
git tag -d ztmp-buildid
```

`(ztmp-buildid / ea96044)`——**那正是「正好位於 tag 上」時該有的形式**，也就是先前唯一沒被執行過
的那條分支。tag 是本地的、沒有推出去，刪掉之後 `git describe` 回到 `v0.1.0-35-gea96044`。

> **2026-09-18 更正：上面那一行的 `cmd //c` 在那台機器上已經不成立，而它失敗的方式是 rc=0。**
>
> v0.1.2 出貨時照上面抄，得到 `build_rc=0`，而執行檔還是舊版本——`cmd` 開了一個**互動** shell、
> 讀到 stdin 結束就離開，退出碼 0，批次檔從頭到尾沒有被執行。當場量的：
>
> ```console
> $ cmd //c "echo SLASHSLASH > probe.txt"
> Microsoft Windows [Version 10.0.26200.9457]
> C:\Users\lowei>
> //c rc=0  檔案:                      ← 沒有產生
> $ cmd /c "echo SINGLE > probe.txt"
> /c  rc=0  檔案: SINGLE               ← 產生了
> ```
>
> `//c` 是 MSYS 的「不要把這個參數當路徑轉換」寫法，要靠那一層轉換把它變回 `/c`。那台機器現在的
> zsh 是 `5.9.999.3-test`，它不做那個轉換，於是 `//c` 原樣傳給 `cmd`，而 `cmd` 不認得它就當成
> 沒有給命令。**要用 `cmd /c`。**
>
> 值得記住的不是哪一個斜線，是**它的失敗形狀**：一個什麼都沒做的命令以 0 結束，而呼叫端正在用
> 退出碼判斷建置成不成功。抓到它的不是 `build_rc`，是接在後面那一行 `./release/csv2.exe --version`
> ——它說的是上一個 commit。**這就是為什麼「跑完之後去看產物」不能省。**
>
> Correction, 2026-09-18: `cmd //c` no longer works on that machine, and it fails with status 0.
> Copying the line above during the v0.1.2 release gave `build_rc=0` with the binary unchanged:
> `cmd` had started an INTERACTIVE shell, reached end of stdin and exited 0, and the batch file
> never ran. `//c` is MSYS's escape for "do not path-convert this argument" and depends on that
> conversion turning it back into `/c`; the zsh there is now `5.9.999.3-test` and does not convert,
> so `cmd` receives `//c`, does not recognise it, and takes no command. Use `cmd /c`. The part
> worth keeping is not which slash but the SHAPE: a command that did nothing exited 0 while the
> caller was using the exit status to judge a build. What caught it was the next line --
> `./release/csv2.exe --version` naming the previous commit -- not the status.
>
> **2026-10-07 再更正：這次 `cmd /c` 也不成立了，失敗方式同樣是 rc=0。** 那台的遠端 shell 環境現在是
> `MSYSTEM=MINGW64`，會做路徑轉換，於是 `/c` 被改寫成 `C:/`，`cmd` 又開了一個互動 shell 就離開：
>
> ```console
> $ cmd /c ver                              ← 印出開場橫幅，ver 沒有執行
> Microsoft Windows [Version 10.0.26200.9457]
> $ MSYS2_ARG_CONV_EXCL="*" cmd /c ver      ← 執行了
> Microsoft Windows [Version 10.0.26200.9457]
> ```
>
> `//c` 與 `/c` 各自只在其中一種 shell 下成立，而兩種都出現過。**`MSYS2_ARG_CONV_EXCL="*" cmd /c` 兩種下都
> 成立**（不轉換的 shell 會忽略那個變數）。**而那一行早就寫在 `compile_csv2.zsh` 的 Windows 分支裡，AGENTS.md
> 也早就說「不要自己叫批次檔，跑 `./compile_csv2.zsh`」。** 兩次更正都在教人怎麼繞過 dispatcher，而真正的
> 答案是不要繞。AGENTS.md 那句「手動的形式是 `cmd.exe //c`」也已改成「原樣照抄 dispatcher 那一行」。比斜線更重要的仍是同一句：建置後要讀 `--version`，**而且要它含
> HEAD 的雜湊**——這次那一行也抓到了 QT 的 `.bat` 退化（`unknown`，見 QT）。
>
> Corrected again, 2026-10-07: `cmd /c` now fails the same way. The remote shell runs with
> `MSYSTEM=MINGW64`, which path-converts `/c` into `C:/`. `//c` and `/c` each work under only one
> of the two shells, and both have occurred; `MSYS2_ARG_CONV_EXCL="*" cmd /c` works under both.
> After a build, read `--version` and require HEAD's hash in it.

**而在那之前先抓到了一個真的錯誤，是那台機器抓的，不是推理抓的。** 那台機器建置後回報
`csv2 0.1.0 (97e3908)`，而同一份 checkout 在 MSYS 下的 `git describe` 說 `v0.1.0-34-g97e3908`。
成因是我在改寫時多打了一個收尾括號：`echo(!_described!)` 把外層的 `if (` 區塊提前關掉，
`_described` 變成空的，於是退回純短雜湊。

**而那個退路仍然含有一個 commit，所以 T303a 的形狀檢查通過了。** 那是這棵樹一再記錄的那個形狀
——守衛在它沒有看的那一半上亮綠燈。T303d 因此被加上：比對**值**（必須等於 `build_id.zsh` 產生的
那個），但只在「這個執行檔是這個 commit 的建置」時才比。

Closed the same day, and what closed it was a TEMPORARY LOCAL TAG on the Windows node: tag,
build, read `--version`, delete the tag. It printed `(ztmp-buildid / ea96044)`, which is the
AT-a-tag form -- the one branch that had never been executed. Before that it caught a real
error, and the machine caught it rather than reasoning: the build said `(97e3908)` where MSYS
`git describe` says `v0.1.0-34-g97e3908`, because a closing paren I added to `echo(!_described!)`
closed the enclosing `if (` block early. The fallback still CONTAINED a commit, so the shape
check passed while the value was wrong, which is why T303d now compares the value.




### 2026-09-10 的決定（已被取代：同一天稍晚改成「兩者都印」並修好，見上方）

> **2026-10-07 加註。** 這一節是修好**之前**的決定，卻排在修好之後，於是從底下往上讀的人會讀到
> 「維持不修」而以為 QD 仍然開著——2026-10-07 盤點時就是這樣被讀錯，並回報給使用者說「QD 仍然開著」。
> 標題現在帶著修正標記，這一節保留原文作為當時的紀錄。v0.1.1、v0.1.2、v0.1.3 都以「兩者都印」的格式
> 出貨（例如 `v0.1.3 / fa2e792`）。
>
> Note added 2026-10-07: this section is the decision from BEFORE the fix, placed after it, so a
> reader working upward meets "leave QD unfixed" and concludes it is still open -- which is how it
> was misread during the 2026-10-07 stocktake. The heading now carries the fix marker; the text
> below is kept as the record of that moment.

**維持不修**，等下一次出貨前一併決定。同時決定 **aarch64 不補進 v0.1.0，改在 v0.1.1 與另外三個
平台一起出**——那時四份都在同一個 tag 上、用修好的 `release.zsh` 建，版本字串自然一致，也就不必
在 release notes 裡解釋一個沒有必要存在的差異。v0.1.0 維持三個平台。

Decided 2026-09-10: leave QD unfixed and settle it before the next release. aarch64 is NOT
back-filled into v0.1.0; it ships in v0.1.1 alongside the other three, built at one tag with
the fixed release.zsh, so the version strings agree without a note explaining why they do not.
v0.1.0 stays at three platforms.

The embedded build id is not reproducible: `git describe` answers according to whether a tag
existed when the build ran, not according to the source. The three published v0.1.0 archives
report `csv2 0.1.0 (8d5600e)` because they were built before the tag was cut; building the
same commit today gives `csv2 0.1.0 (v0.1.0)`. So an aarch64 archive added now cannot carry
the same version string as its three siblings, and no rebuild fixes that. More generally, a
build id that cannot be reproduced from the source cannot answer the one question it exists to
answer. Two options -- a bare short hash, always reproducible but silent about being a release
build, or printing both -- and neither is chosen here, because this changes an outward-facing
string and three archives already carry the old form.

## QE. `compile_csv2_linux.zsh` 在 repo 裡沒有執行位元，而它是 Linux 唯一的建置腳本

**2026-09-10 發現，在 guest 內做出貨預演時。已修。**

```
$ git ls-files -s '*.zsh' | awk '$1 != "100755"'
100644 compile_csv2_linux.zsh
```

十四支追蹤中的 `.zsh`，十三支是 `100755`，這一支是 `100644`。因此在任何一份新 clone 上：

```
$ cd /workspace/csv2 && ./compile_csv2_linux.zsh
zsh:1: permission denied: ./compile_csv2_linux.zsh
$ echo $?
126
```

**126 不是 127。** 那個差別是「找不到」與「找到了但不能執行」，而讀到 126 的人第一個念頭通常是
路徑打錯了。

### 為什麼一直沒有被發現

唯一會自動執行它的地方，是母專案的 `run_csv2_test.zsh`：

```zsh
guest_run "zsh $GUEST_CSV2/compile_csv2_linux.zsh > /tmp/csv2build.log 2>&1" BUILD 1800
```

**它把腳本交給直譯器，於是模式位元根本不參與。** 那條路徑在 guest 上跑過很多次、每次都成功，
而它證明不了「一個人打 `./compile_csv2_linux.zsh` 會發生什麼」——那是**相鄰的一件事**，不是同一件。

兩份 README 都沒有提到這支腳本，所以 Linux 使用者是靠自己找到它的；找到之後撞上的就是這個。

### 修法

`git update-index --chmod=+x compile_csv2_linux.zsh`。並加上 T300：**每一支被追蹤的 `.zsh`
在索引裡都必須是 `100755`**——這一條對十四支裡的十三支成立，而沒有任何東西指出第十四支。
那是 `mistakes.md` 第 3 條。

Thirteen of the fourteen tracked `.zsh` files are 100755; `compile_csv2_linux.zsh` was 100644,
so `./compile_csv2_linux.zsh` on any fresh clone exits 126 -- found, not executable, which
reads like a typo. It survived because the only automated caller, run_csv2_test.zsh, invokes
it as `zsh <path>`, where the mode bit takes no part: that path succeeded many times and
proves something ADJACENT to the question. Neither README mentions the script, so a Linux user
finds it themselves and then meets this. Fixed with `git update-index --chmod=+x`, and T300
now requires every tracked `.zsh` to be executable in the index, because the rule held for
thirteen of fourteen files and nothing named the fourteenth.

## QF. 這個專案存在所要消滅的作法，在它自己的測試裡有七處，而沒有任何東西在執行那條規則

**2026-09-10 發現。已修。** 起因是另一個 session 用同一個形狀去查它自己那棵樹，回報「合規，
但沒有任何東西在執行」——於是我用同樣的方式查了這裡，而這裡連合規都不是。

`M`（2026-08 記錄）修掉了測試裡十二處 `cut -d, -fN`，並建立了 `cell()`。**但沒有留下任何守衛**，
於是同樣的形狀又長回來七處：

| 位置 | 寫法 | 是不是刻意的 |
|---|---|---|
| T2（else 分支） | `awk -F',' '{print NF}'` 數 `TARGET_PACKAGES.csv` 的欄數 | **不是** |
| T15c | `cut -d, -f1` 取標頭第一欄 | **不是** |
| T99a×4、T206b | `cut -d, -f1` 取每筆的第一欄 | 不是，但 fixture 很小 |
| T64a、T65c | `cut -d, -f6` | **是**——這兩個案例存在的理由就是示範它會給出錯的值 |

### T2 那一處最值得看

```zsh
a=$("$CSV2" -r -i "$PKG" | awk -F',' '{print NF}' | sort -u | tr '\n' ' ')
b=$("$CSV2" -r -i "$TMP/t1.csv" | awk -F',' '{print NF}' | sort -u | tr '\n' ' ')
assert_eq "$a" "$b" "T2 field types are not moved between columns"
```

`$PKG` 就是 `TARGET_PACKAGES.csv`——**這棵樹用來示範「引號內的逗號是資料」的那個 fixture 本身**。
`awk -F','` 在它上面數出來的欄數是錯的。而這個斷言仍然通過，因為**兩邊用同一種錯的方式數**，
兩個錯的數字彼此相等。

**它不是「會失敗的測試」，是一個用被禁的工具、拿兩個錯值互相比較、然後通過的測試。**

而同一個檔案第 2569 行的註解寫著：

> Counted by csv2, not by `awk -F,` -- the field count of a CSV file is exactly
> what comma-splitting gets wrong.

**規則寫在那裡，違規在同一個檔案的前面兩千行。**

### 為什麼沒有東西發現

因為沒有守衛。`M` 修了實例、沒有留下檢查——這正是 `mistakes.md` 第 3 條：修好一處（或十二處），
而規則成立的範圍包含「之後才寫的東西」，那一半沒有任何東西在看。

### 修法

`column()`（比照既有的 `header_cell()`）以 `-count` 加 `-get r:c` 取一整欄，全程只用 csv2 的定址。
T15c 改用既有的 `header_cell()`。T2 改用 csv2 自己在 `--json` 中繼行裡回報的 `fields`——那是一個
真正的解析器數出來的欄數。

T64a／T65c 保留 `cut -d,`，因為它們的全部作用就是證明它是錯的；那兩行加上 `# CSV-SPLIT-OK:` 標記
並寫出理由。**T301 要求每一行逗號切割都帶著那個標記**，於是「刻意」與「順手」從此在檔案裡看得出
差別——而下一次有人順手寫一行時，它會叫。

The practice this project exists to eliminate had seven sites in its own suite, and nothing was
enforcing the rule. Defect M fixed twelve of them in August and left `cell()` behind but no
guard, so the shape grew back. The worst is T2, which counted fields with `awk -F','` on
TARGET_PACKAGES.csv -- the very fixture this tree uses to show that a comma inside quotes is
data -- and PASSED, because both sides counted the same wrong way and two wrong numbers agreed.
Not a failing test: a test using the banned tool to compare two wrong values. The rule was
written in a comment two thousand lines further down the same file. Fixed with a `column()`
helper alongside the existing `header_cell()`, and T301 now requires every comma-splitting line
to carry a `# CSV-SPLIT-OK:` marker with a reason, so the two deliberate demonstrations stay
and the next casual one is reported.

## QG. T2 的 else 分支不可能失敗，因為它比對的是 T1 剛證明逐位元相同的那兩個檔案

**2026-09-10 發現，在修 QF 之後、由另一個 session 的一句話帶出來的。已修。**

修 QF 時我把 T2 的欄數改成由 csv2 的 `--json` 中繼資料來數，取代了 `awk -F','`。**那修對了工具，
沒有看形狀。** 形狀是這樣的：

```zsh
# T1
"$CSV2" -r -t -i "$PKG" -o "$TMP/t1.csv"
assert_same "$PKG" "$TMP/t1.csv"          # ← 斷言兩者逐位元相同

# T2 的 else 分支
a=$(... -i "$PKG" ... )
b=$(... -i "$TMP/t1.csv" ... )
assert_eq "$a" "$b" "T2 field types are not moved between columns"
```

**T2 比對的兩個檔案，是 T1 上一行剛剛證明逐位元相同的那兩個。** 任何性質在它們身上都會相等。
那個分支只有在 T1 已經失敗時才可能失敗，也就是說它從來沒有貢獻過任何資訊。

而它是**常態路徑**：`$F/artifacts.csv` 在母專案裡，這棵樹上通常不存在，所以走的一直是 else。

### 它與 QF 的關係

QF 那一處（`awk -F','`）錯在**工具**：用被禁的方式數，兩邊得到同樣的錯值。QG 錯在**形狀**：
就算工具換對了，兩邊仍然是同一份資料。**我修好了前者、留下了後者，而且沒有察覺**——因為修完之後
它照樣通過，而那正是它一直以來的行為。

一個同儕 session 說出了那個一般形式：**不要讓一個比對同時宣稱「一致」與「正確」。** 那句話讓這
一處立刻現形。

### 修法

T2 現在自己造一個 fixture，重演 2026-08-15 那次真實事故的形狀——一個時間戳欄與一個 commit 欄，
其中一格的值帶著引號內的逗號——round-trip 之後**逐格依欄名定址**斷言：

```zsh
cell "$TMP/t2rt.csv2" 2 built_utc   # 必須仍是那個時間戳，不是 commit 字串
```

那與「兩個檔案相不相同」無關：即使某天 round-trip 不再逐位元相同（例如引號正規化改了），
這個斷言仍然在問它宣稱要問的那件事——**值有沒有換欄**。

T2's else branch could not fail: it compared a property of `$PKG` and `$TMP/t1.csv`, which the
line above it had just asserted were BYTE-IDENTICAL. Any property of two identical files
agrees, so the branch never contributed information -- and it is the normal path here, since
`artifacts.csv` lives in the parent project. Fixing QF corrected the TOOL it counted with and
left the SHAPE, without noticing, because it went on passing exactly as before. A peer session
stated the general form -- do not let one comparison claim both agreement and correctness --
and this surfaced immediately. T2 now builds its own fixture reproducing the 2026-08-15
incident (a timestamp column and a commit column, one cell carrying a quoted comma), round-trips
it, and asserts cell by cell BY COLUMN NAME, which stays meaningful even if the round-trip ever
stops being byte-identical.

## QH. T301 找了四種切逗號的形狀中的三種，漏掉的正好是造成 2026-08-15 那次事故的那一種

**2026-09-10 發現，由另一個 session 把它的守衛指向這棵樹時回報。已修。**

全域規則列的是四種寫法：

```sh
cut -d, -f3 file.csv          # 不要
awk -F, '{print $3}' file.csv # 不要
${line%,*}                    # 不要   ← T301 沒有找這一種
IFS=, read -r a b c           # 不要
```

**我實作了三種。** 而漏掉的那一種，正是 2026-08-15 改寫 `TARGET_PACKAGES.csv` 中 `status_notes`
欄中段的那一個——**這棵樹存在的直接原因**。

於是它在測試套件裡有兩處：

```zsh
# T34b（第 1239 行）——把密文那一格的第一個字元翻掉
_t34_pre=${_t34_enc_line%,*}          # everything before the LAST comma
_t34_ct=${_t34_enc_line##*,}          # secret is the last column in this fixture

# T197（第 11185 行）——重建標頭第一列
print -r -- "${_t197_a%%,*},${${_t197_a#*,}%%,*},secret"
```

兩處都是「偶然地正確」：這兩個 fixture 的相關欄位裡剛好沒有引號內的逗號。而註解自己就寫著
`secret is the last column in this fixture`——**那句話是一個對 fixture 的假設，不是對格式的保證。**

### 為什麼守衛沒有涵蓋它

沒有理由，就是漏了。T301 的樣式是我照著全域規則那四行寫的，寫了三行。**這是第 3 條**：一條規則
只套用到它成立範圍的一部分，而那一部分是被隨手決定的。

更糟的是它被發現的方式：**是別人把守衛指向這棵樹時看到的。** 我自己的守衛在自己的樹上、對著
自己最在意的那個形狀，回報了乾淨。

### 修法

T34b 現在用 `cell()` 讀出密文（csv2 的定址），翻掉第一個字元，然後**逐行做位元組替換**把那個
唯一的密文字串換掉——完全不解析 CSV。那其實更貼近它要模擬的事：儲存中的一個位元組被改掉。
（`-update` 走不通，而且那是對的：csv2 會拒絕寫入一個已宣告為轉換過的欄位，訊息說明了為什麼那會
把整欄一起帶走。）

T197 改用既有的 `header_cell()` 讀那兩個標頭名稱。

T301 的樣式加上 `${var%,*}`、`${var%%,*}`、`${var#*,}`、`${var##*,}` 四種形式，探針也一併加上。

T301 looked for three of the four comma-splitting shapes the rule names, and the missing one is
`${line%,*}` -- the one that rewrote the middle of `status_notes` in TARGET_PACKAGES.csv on
2026-08-15, which is the direct reason this tree exists. It had two sites in the suite, both
correct by accident because those fixtures carry no quoted comma in the relevant column; one of
them says so in its own comment, `secret is the last column in this fixture`, which is an
assumption about a fixture rather than a guarantee about the format. There was no reason for
the omission: the pattern was written from the four lines of the rule and stopped at three,
which is entry 3 with an arbitrary boundary. Worse is how it surfaced -- another session
pointed ITS guard at this tree. Mine, on its own tree, aimed at the shape this project cares
about most, reported clean.

### 同日追加：還有第五種，而它不在那條規則裡

`zsh` 自己的 `${(s:,:)line}` 直接以逗號切割。**那條四行的規則沒有列它**，因為那條規則是為可攜的
shell 寫的——而這個專案只用 zsh，所以它反而是這裡最可能被伸手去拿的那一種。目前的實例數是**零**，
而那正是「第一個違規不會被發現」的那個狀態。

也就是說這個樣式**短過兩次**：第一次是照著規則寫、停在第三行；第二次是規則本身沒有列全，而我
把「那條規則列了什麼」當成了「有哪些形狀」。**第二次比較難，因為「把規則讀得更仔細」並不會找到它。**

T301b 也跟著改：從「數命中行數」改成**逐一具名**——一個數字說不出少了哪一種，它只會說
「應為 5、實得 4」，而這個樣式的歷史正好就是一連串「少了哪一種」。現在九種形狀各自具名，另外兩行
（有標記的、註解）必須**不**被抓到。把舊的窄樣式放回去驗證，它失敗六項並逐一指名。

A fifth shape, and it is not in the rule at all: zsh's own `${(s:,:)line}`. The four-line rule
is written for portable shell; this project is zsh only, so that form is the one most likely to
be reached for here. Zero instances today, which is the state in which the first one goes
unnoticed. So the pattern was short twice -- once by stopping at three of the rule's four, and
once by treating "what the rule lists" as "what the shapes are", which reading the rule more
carefully would not have caught. T301b changed with it, from counting hits to NAMING each
shape: a count cannot say which one is missing. Verified by putting the old narrow pattern
back, which fails six of the nine and names each.

### 而這一段本身遲到了一個 commit

寫入它的那次編輯**失敗了**（錨點字串沒對上），而同一條命令裡的 `git add -A && git commit` 照樣
執行，於是 `95e56ce` 的訊息描述了這一段——而樹裡沒有它。程式碼的修正確實進去了（T301 與 T301b，
測試也通過），缺的只有這份紀錄。

**這是同一天內第二次「commit 訊息說了樹裡沒有的東西」**（第一次是 QE 的模式位元）。兩次的成因
一模一樣：**一條把「編輯」與「提交」串在同一行的命令，而編輯失敗不會阻止提交。** 兩次都是靠
「事後去看那個東西在不在」發現的，不是靠命令失敗。

This section arrived one commit late: the edit that wrote it FAILED on a stale anchor, while the
`git add -A && git commit` chained after it on the same line ran anyway, so 95e56ce's message
describes text the tree did not contain. The code fix was in; only the record was missing. That
is the second time in one day -- QE's mode bit was the first -- and both have the same cause: a
single command line chaining an edit to a commit, where a failed edit does not stop the commit.
Both were found by going to look at the thing afterwards, not by a command failing.

## QI. `release.zsh` 的版本號是寫死的，於是它用 0.1.1 的執行檔產生了一個叫 0.1.0 的封存——並覆蓋掉已發布的那一份

**2026-09-10 發現，就在出 v0.1.1 的當中。已修。**

```zsh
VERSION=${VERSION:-0.1.0}     # release.zsh:35
```

它**不問執行檔**。在 tag `v0.1.1` 上建置之後：

```
$ ./release/csv2 --version
csv2 0.1.1 (v0.1.1 / 29667b7)
$ ./release.zsh
/Volumes/LinuxCS/sos/csv2/dist/csv2-0.1.0-macos-arm64.tar.zst      ← 名字說 0.1.0
verified: extracted, ran, and read a CSV                            ← 而且它「驗證」通過了
```

**封存的名字與它的內容不一致，而那句 `verified` 是真的**——它確實解開了、執行了、讀了一個 CSV。
它驗證的每一件事都成立，只是沒有一件是「這個名字對不對」。

而它同時**覆蓋掉了 `dist/csv2-0.1.0-macos-arm64.tar.zst`**——那是 v0.1.0 已發布的那一份的本機
複本——連同它的 `.sha256`。兩者仍然自洽，但已經不是被發布出去的那個檔案。

### 這一條與 QC／QD 是同一族

那三條講的都是同一件事：**這支腳本對「它正在發行什麼」的認識，來自它自己寫在裡面的常數，而不是
來自那個執行檔。** QC 是「HEAD 是什麼」寫死了猜法；QD 是「build id 是什麼」取決於環境而非原始碼；
QI 是「版本是什麼」直接寫成一個字面值。

**而它在 v0.1.0 那次不會出事**，因為那時常數剛好是對的。一個「只有在版本改變時才會錯」的常數，
會在它唯一要緊的那一刻出錯。

### 修法

1. 版本**從執行檔取得**：`csv2 --version` 印的是 `csv2 <版本> (<id>)`，取第二個欄位，並要求它
   長得像一個版本號（`<數字>.<數字>.<數字>`），否則拒絕——不是切了就用。
2. **拒絕覆蓋 `dist/` 裡已存在的封存。** 那正是它蓋掉一份已發布產物的原因，而「產生一份封存」
   這個動作沒有任何理由需要覆寫。
3. 被蓋掉的那一份從**公開 URL** 重新下載回來，因為那才是權威的複本。

`release.zsh` hardcoded `VERSION=${VERSION:-0.1.0}`. Built at tag v0.1.1 from a binary reporting
`csv2 0.1.1`, it produced `csv2-0.1.0-macos-arm64.tar.zst` -- a name disagreeing with its
contents -- and said `verified: extracted, ran, and read a CSV`, which was TRUE: everything it
checked held, and none of it was the name. It also overwrote the local copy of the published
v0.1.0 macOS archive and its .sha256, leaving a self-consistent pair that is no longer the
published file. Same family as QC and QD: what this script knows about what it is releasing came
from a constant written inside it rather than from the binary. The constant was right for
v0.1.0, so it could only be wrong at the moment it mattered. Fixed by taking the version from
`--version` and requiring it to look like one, refusing to overwrite an archive that already
exists in dist/, and re-downloading the clobbered file from the public URL.

## QJ. `-append` 不遵守 `--headers 0`，而 `-insert` 遵守——因為快路徑自己算了一次格式

**2026-09-10 由另一個 session 回報，經親手重現。已修。**

### 重現

```console
$ printf 'line one\n- `-Z build-std=core,alloc`.\nline three\n' > r.md

$ csv2 --headers 0 -append 'TESTLINE' -i r.md --in-place
csv2: record 2 (line 2) has 2 fields but the header has 1; csv2 will not pad or truncate to fit
$ echo $?
1

$ csv2 --headers 0 -insert 2 'INSERTED' -i r.md --in-place
$ echo $?
0                                   ← 同一個檔案、同一個旗標，這個成功

$ csv2 --headers 0 -append 'TESTLINE' -i r.md -o out.md
$ echo $?
0                                   ← 不走 --in-place，也成功
```

那一行散文只是含一個半形逗號（`core,alloc`）。**它失敗得安全**：退出碼 1、檔案逐位元未變。所以
這是「不該拒絕時拒絕」，不是「寫壞」。

### 成因

`openInput()`（`src/main.swift`）有一條明確的規則：

```swift
if path.lowercased().hasSuffix(".md"), o.headersOverride == 0 {
    return InputPlan(format: .lines, headerRows: 0, ...)   // 當散文，逐行讀
}
```

而 `runAppendFast()`（`src/Run.swift`）**自己又算了一次**：

```swift
guard let fmt = Format.from(path: path) ?? (o.headersOverride.map { ... }) ?? ...
```

`Format.from(path:)` 先試副檔名，所以 `.md` 一定命中，而 `--headers 0` 只在「副檔名給不出格式」時
才被看到。於是快路徑用 CSV 的方式解析那個 `.md`，在第一個逗號上翻車。

**這是 `mistakes.md` 第 3 條**：同一條規則有兩份實作，而第二份少了一個情況。快路徑是後來加的。

### 修法：讓快路徑**退讓**，不是給它第三份副本

`canUseAppendFastPath()` 現在對 `.md` 輸入回傳 false，交給正常的編輯路徑——那條路徑本來就正確
（上面 `-o` 那次證明了）。

**不在快路徑裡複製那條 `.md` 規則**，因為那會是同一條規則的第三份副本，而這一整條缺陷就是第二份
造成的。而且 `.md` 表格在被解析之前會先被**翻譯**，快路徑無論如何都處理不了那種情況——它能安全
處理的是「逐位元組追加」，而那對一張需要翻譯的表沒有意義。

代價是 `.md` 追加不再走 O(1) 快路徑。那是這棵樹裡的文件檔，不是 GB 級的資料。

`-append` refused a `.md` under `--headers 0` while `-insert` accepted the same file with the same
flag, and `-o` accepted it too -- so the divergence was the `--in-place` append FAST PATH.
`openInput()` carries an explicit rule that a `.md` with `--headers 0` is prose read line by line;
`runAppendFast()` resolves the format itself, trying the extension first, so the override was
never consulted and the file was parsed as CSV until the first comma in prose. Entry 3: one rule,
two implementations, the second missing a case. Fixed by having the fast path DECLINE `.md`
rather than by giving it a third copy of the rule -- and a `.md` table is translated before
parsing anyway, which a byte-wise append cannot do. It failed safely: exit 1, file byte-identical.

### 一份重現必須指名它跑在哪一個執行檔上

回報這個缺陷的 session 隨後發現：**他們跑的是一個落後 46 個 commit 的執行檔**
（`/usr/local/bin/csv2`，`v0.1.0-4-g3515258`，今天工作開始之前的狀態）。他們自己把這件事講出來，
並問「T305 釘的是哪一版的行為」。

那個問題是對的，而答案是「現行版」——但**要靠查，不是靠推**：

| | 版本 | 結果 |
|---|---|---|
| 他們的重現 | `v0.1.0-4-g3515258` | `-append` 拒絕 |
| 我的重現 | `v0.1.1-8-g894fd04`（晚 45 個 commit） | `-append` 拒絕 |
| 修正後 | `v0.1.1-9-g3add10b` | `-append` 接受，`-insert`、`-o` 也都接受 |

而那段期間唯一動過 `src/Run.swift` 的 commit（`43cc9e6`）**沒有碰到追加快路徑**——`git show` 查的，
不是推的。所以兩份重現講的是同一段程式碼。

**一般教訓：這個檔案裡的每一份重現都該指名執行檔的版本。** 我的 QJ 紀錄原本也沒有指名——它寫了
指令與輸出，卻沒寫「那是哪一個 csv2」。一份重現的價值在於「日後判斷修正有沒有退化」，而一份不
知道跑在哪一版上的重現，無法回答那個問題：它可能在描述一個早就修好的東西。

A reproduction has to name the binary it ran on. The session that reported this found afterwards
that it had run a binary 46 commits behind, said so, and asked which version T305 pins. The
answer is the current one -- established by looking, not by assuming: their run and mine both
refused, on binaries 45 commits apart, and the only commit touching src/Run.swift in between did
not touch the append fast path. The general lesson is that every reproduction in this file should
name the version; this one did not until now, and a reproduction whose binary is unknown cannot
answer the question the file exists to answer, because it may be describing something already
fixed.

## QK. Windows 建置在 stderr 上印出三種錯誤，而其中一種是在執行註解的片段（2026-09-17 修正，T306a–c）

**2026-09-17 發現，在一次「專案狀態」盤點重建 HEAD 時。經親手重現。同日已修。**

修正後（`v0.1.1-10-gb9ded3a-dirty`，同一台機器、同一個帶著那個變數的環境）：完整建置的 stderr 只剩
連結器的 `Creating library release\csv2.lib and object release\csv2.exp`（那是 link.exe 的正常
訊息，不是錯誤）；到寫出 `BuildInfo.swift` 為止的前 128 行連跑 5 次，stdout 與 stderr 皆 0 位元組。
套件 0 FAIL（通過數刻意不寫：T69a 不准文件引用會增長的數字）。T306a–c 對修正前的腳本（`git show HEAD:compile_csv2_win.bat`）
三條全部失敗（非 ASCII 1080 位元組、有區塊內 `::`、PATH 沒有附加），對修正後的三條全部通過。

- 非 ASCII：十三行中文註解移除（中文說明在本條與 `build_id.zsh`）；`BuildInfo.swift` 在 Windows
  上只寫英文那一行註解，因為一個輸出非 ASCII 的 `echo` 是同一個危險。
- 區塊內的 `::`：那段說明移到區塊外。**沒有改成 `rem`**：那段文字含 `echo(` 與 `if (`，放在區塊內
  的括號是另一個要去證明安全的東西，而移出去就不用證明。
- vswhere：呼叫 `vcvars64.bat` 之前把 Installer 目錄**附加**到 PATH。沒有選「暫時清掉
  `NoDefaultCurrentDirectoryInExePath`」，因為那會讓 vcvars 從 repo 根目錄執行的每一個裸名都重新
  搜尋當前目錄——那正是那個變數要防的；附加在尾端則遮蔽不了 PATH 上既有的任何東西。

另外還有一件事：修正後第一次跑套件時被拒絕，理由是 `STALE BINARY … newer than it: BuildInfo.swift`——
那 5 次探測在建置之後又寫了一次 `BuildInfo.swift`。守衛是對的：重建後再跑才是上面那個數字。

建置本身成功，`--version` 也對（`csv2 0.1.1 (v0.1.1-10-gb9ded3a)`），所以沒有任何東西會因為它而
失敗。但 `compile_csv2.zsh` 在 Windows 上印出：

```console
$ ./compile_csv2.zsh          # HEAD b9ded3a，Windows 11 / Git Bash，Swift 6.3.3，VS 2022 17.14
'vswhere.exe' is not recognized as an internal or external command,
operable program or batch file.
The system cannot find the drive specified.
The system cannot find the drive specified.
The system cannot find the drive specified.
The system cannot find the drive specified.
The system cannot find the drive specified.
Building csv2.exe (-O)
   Creating library release\csv2.lib and object release\csv2.exp
OK: csv2 0.1.1 (v0.1.1-10-gb9ded3a) -> release\csv2.exe
```

**「沒有影響結果」正是危險的地方**：一段每次都印錯誤的建置，會讓下一個真的錯誤被當成同一批雜訊。

### 重現：三個成因，各自隔離

把 `compile_csv2_win.bat` 的前 121 行（到寫出 `BuildInfo.swift` 為止，不含 swiftc）複製成
`_probeA.bat` 放在 repo 根目錄，**保留 CRLF**，以 `cmd.exe /d /c` 執行；stdout 為 0 位元組，以下全在 stderr。

**同一個檔案連跑兩次，結果不同：**

```console
=== A 第 1 次
'vswhere.exe' is not recognized as an internal or external command,
'�碼，所以同一個' is not recognized as an internal or external command,      ← 註解的片段被執行
'��次出貨當中才被發現。' is not recognized as an internal or external command,
The system cannot find the drive specified.        （×5）
=== A 第 2 次
'vswhere.exe' is not recognized as an internal or external command,
The system cannot find the drive specified.        （×5）
```

1. **非 ASCII 的註解行 → 片段被當成指令執行，而且不是每次。** 那兩個片段來自第 81–86 行的中文
   `::` 註解，而且是從一個多位元組字元的中間切開的。這個檔案的開頭**已經寫著**「非 ASCII 位元組會
   破壞 cmd.exe 對後續行的解析，所以這是 csv2 唯一不雙語的檔案」——而 2026-09-10 的
   `2348064`、`97e3908`、`ea96044` 為 build id 加註解時，照專案其他地方的慣例寫成了雙語，加進 13 行
   中文。規則寫在同一個檔案的第 6 行，沒有任何東西在執行它。
   它今天印的是「not recognized」，是因為被切出來的片段剛好不是一個指令名。
2. **`::` 放在括號區塊內 → `The system cannot find the drive specified.`** 第 103–112 行的十行
   `::` 在 `if (...)` 區塊裡。`::` 是一個標籤，而標籤在區塊內不被當成註解；cmd 把它當成磁碟機代號
   `:` 去解析。把區塊內的 `::` 改成 `rem`（其餘不變）之後，五行全部消失——變體 B（只拿掉非 ASCII
   行）還剩 3 行，變體 C（再把區塊內的 `::` 換成 `rem`）剩 0 行。
3. **`vswhere.exe` 找不到 → 來自 `vcvars64.bat` 內部，不是這支腳本。** 四個變體都有它。
   `VsDevCmd.bat` 第 180–181 行先 `pushd` 到 Installer 目錄，再以**裸名** `vswhere.exe` 呼叫。
   cmd 預設會在當前目錄找執行檔，所以這行平常成立；但這個行程的環境帶著
   `NoDefaultCurrentDirectoryInExePath=1`（不在 `HKCU\Environment` 也不在 HKLM 的系統環境，
   是啟動這個 shell 的行程給的），而那個變數正是「不要在當前目錄找」：

   ```console
   $ cat vsw_probe.bat                      # cd 到 Installer 目錄，再呼叫裸名 vswhere.exe
   $ cmd.exe /d /c vsw_probe.bat            # 環境照繼承
   'vswhere.exe' is not recognized as an internal or external command,
   $ env -u NoDefaultCurrentDirectoryInExePath cmd.exe /d /c vsw_probe.bat
   17.14.37710.0
   ```

   VsDevCmd 用它讀產品版本，讀不到就略過，所以 MSVC 環境照樣建立——這就是為什麼建置仍然成功。

**附帶一件：`compile_csv2.zsh` 裡那段 `.\compile_csv2_win.bat` 的註解說「cmd.exe 不會為了找一個
執行檔而搜尋當前目錄」。那不是 cmd.exe 的一般行為，是同一個變數的行為。** 結論（要寫 `.\`）仍然對，
而且在那個變數存在時是必要的；錯的是那句理由的普遍性。

### 附帶：拿掉非 ASCII 的第一次嘗試本身就錯了

`grep -v` 過濾非 ASCII 行產生的變體 B，第一次是**純 LF**——MSYS 的 grep 以文字模式讀檔，CR 在
比對之前就被剝掉了（全域 `CLAUDE.md` 的「Line endings」一節）。那個變體跑出一個缺了第 3 行的
`BuildInfo.swift`，看起來像是「拿掉中文破壞了建置」。以 `awk '{printf "%s\r\n", $0}'` 補回 CRLF、
`tr -dc '\r' | wc -c` 確認 106 CR / 106 行之後才是有效的量測。

The Windows build succeeds but prints three kinds of error on stderr, and one of them is cmd.exe
executing fragments of comments, nondeterministically. (1) Thirteen Chinese `::` lines were added
on 2026-09-10 to a file whose sixth line says it is English-only because non-ASCII bytes corrupt
cmd.exe's parsing; the same 121-line copy run twice printed two such fragments once and none the
second time. (2) `::` inside a parenthesised block is a label, not a comment, and prints "The
system cannot find the drive specified" -- `rem` removes all five. (3) `vswhere.exe` is not found
inside VsDevCmd.bat, which pushd's into the Installer directory and calls it by bare name; this
process carries `NoDefaultCurrentDirectoryInExePath=1`, which disables exactly that lookup, and
removing the variable makes the same probe print `17.14.37710.0`. The comment in compile_csv2.zsh
attributing the need for `.\` to cmd.exe in general is really describing that variable.

## QL. `install.zsh` 在「scoop 管理 csv2」時並沒有拒絕：訊息被反斜線吃掉，而 `die` 只結束了一個子 shell（2026-09-17 修正，T307a–e）

**2026-09-17 發現，在第一次真正執行 `scoop install csv2` 之後。經親手重現。同日已修。**

修法：`die()` 與「未知選項」改為 `print -r`；`DEST_DIR=$(target_dir) || exit $?`，並在後面加上
「`DEST_DIR` 為空就拒絕」；`--uninstall` 在 scoop 管理時也拒絕，並指向 `scoop uninstall csv2`（修正前
它以 rc=0 預演 `rm -f /csv2.exe`）。同一台機器上重測：`--dry-run`、`--no-rc`、`--uninstall --dry-run`、
`--uninstall` 皆 rc=1、訊息完整、stderr 無 NUL／BEL；`--dir DIR --dry-run` 仍 rc=0；scoop 那一份不變。

T307 以四個假指令（`uname`、`brew`、`scoop`、`cygpath`）讓 Windows 那一支在每個平台都走得到。它對
三個版本量過：修正後五條全過；修正前、有建置五條全敗；修正前、**沒有**建置一過四敗。寫它時
踩到兩個「看起來通過」：

- 第一版的 T307b 只看 stdout 是否為空。修正前的腳本在沒有建置的樹上也會以 1 結束、stdout 為空——
  只是晚一步停在「no binary at …」。Mac 上正是那個情況。改成數 stderr 裡 `install.zsh:` 出現幾次。
- 第二版那個計數用 `grep -o`，對修正前的腳本得到 1——因為壞掉的訊息含 NUL，grep 把檔案當成二進位，
  以一行「Binary file matches」取代所有比對結果。加上 `-a` 之後是 2。

`19593e6`（install.zsh: refuse when scoop manages csv2）與 `894fd04`（Verified on the node, both
directions, and the gap is closed）宣稱這條路會拒絕。在一台 csv2 **真的**由 scoop 管理的機器上，
它不會。

### 重現

機器狀態：`scoop install https://raw.githubusercontent.com/raliclo/csv2/develop/scoop/csv2.json`
剛裝好 `csv2 0.1.1 (v0.1.1 / 4ae95f6)`；`scoop prefix csv2` → `C:\Users\lowei\scoop\apps\csv2\current`。
腳本：`install.zsh` @ `585dc9e`；要安裝的建置：`release/csv2.exe`，`csv2 0.1.1 (v0.1.1-10-gb9ded3a-dirty)`。

```console
$ zsh ./install.zsh --dry-run
install.zsh: scoop manages csv2 here (C: sersloweiscoopppscsv2 install / 安裝
  from    : /c/Users/lowei/proj/csv2/release/csv2.exe (csv2 0.1.1 (v0.1.1-10-gb9ded3a-dirty))
  to      : /csv2.exe                        ← 目的地是空字串加上檔名
  (dry run — nothing will be written / 預演，不會寫入任何東西)

  DRY  mkdir -p
  DRY  cp -f /c/Users/lowei/proj/csv2/release/csv2.exe /csv2.exe
  DRY  chmod 755 /csv2.exe
$ echo $?
0                                            ← 「拒絕」之後預演成功

$ zsh ./install.zsh --dry-run 2>err >/dev/null; od -c err
0000000   i   n   s   t   a   l   l   .   z   s   h   :       s   c   o
0000020   o   p       m   a   n   a   g   e   s       c   s   v   2    
0000040   h   e   r   e       (   C   :  \0   s   e   r   s   l   o   w
0000060   e   i   s   c   o   o   p  \a   p   p   s
0000073                                      ← 在 `\csv2` 的 `\c` 處截斷，沒有換行
```

不加 `--dry-run`（先確認 `mkdir -p ''` 在這裡會失敗、不會走到 `cp`，才跑的）：

```console
$ zsh ./install.zsh --no-rc
csv2 install / 安裝
  from    : /c/Users/lowei/proj/csv2/release/csv2.exe (csv2 0.1.1 (v0.1.1-10-gb9ded3a-dirty))
  to      : /csv2.exe
install.zsh: scoop manages csv2 here (C:sersloweiscoopppsmkdir: missing operand    ← stderr，已去掉 NUL 與 BEL
Try 'mkdir --help' for more information.
install.zsh: failed: mkdir -p
$ echo $?
1
$ ls /csv2.exe
ls: cannot access '/csv2.exe': No such file or directory
$ csv2 --version
csv2 0.1.1 (v0.1.1 / 4ae95f6)                ← scoop 那一份沒被動到
```

**它最後停下來，靠的是一個不相干的 `mkdir` 失敗，不是那道拒絕。**

### 成因：兩個，各自足以讓拒絕失效

1. **`die()` 是 `print -u2 -- "install.zsh: $1"`，沒有 `-r`。** zsh 的 `print` 會解讀反斜線跳脫，
   而 `scoop prefix` 給的是 Windows 路徑：`\U`（後面不是十六進位）→ NUL、`\l`、`\s` 的反斜線被丟掉、
   `\a` → BEL、`\c` → **停止輸出**，所以 `\current` 之後的整段訊息——包括「用 `scoop update csv2`
   或 `--dir DIR`」那兩條路——一個字都沒印出來。`say()` 在第 86 行就是 `print -r --`，`die()` 在第 87 行
   不是。同一個形狀還在第 81 行（`unknown option: $1`，`$1` 是使用者給的）。
2. **`die` 在 `target_dir()` 裡被呼叫，而 `target_dir` 是在 `DEST_DIR=$(target_dir)`（第 520 行）裡跑的。**
   命令替換是子 shell，`exit 1` 結束的是子 shell；主程式拿到空的 `DEST_DIR`，而那個指派的退出狀態沒有
   人看。第 467 行是 `target_dir()` 裡唯一的 `die`。

### 為什麼「在節點上雙向驗過」沒有抓到

`894fd04` 用一個放在 PATH 前面的假 `scoop` 製造「csv2 被管理」，然後看到「refused, naming scoop update
and --dir」。那兩條路**能**被印出來，表示假 scoop 回的路徑裡沒有 `\c`——而判定「拒絕了」看的是
**訊息**，不是**之後有沒有停**。成因 2 與路徑長什麼樣無關，所以那次驗證期間它同樣沒有停，只是沒有
人看退出碼與底下那幾行。套件裡沒有任何案例涵蓋這條路（`grep -n 'scoop manages' test/test_csv2.zsh` 無結果）。

**這是全域 `CLAUDE.md` 那句「看起來成功」的原型：一句正確的拒絕訊息，掛在一個照樣往下跑的程式上。**

`install.zsh` does not refuse when scoop really manages csv2, contrary to 19593e6 and 894fd04. Two
causes, each sufficient: `die()` prints without `-r`, so the Windows path from `scoop prefix` is
read as escapes (`\U` -> NUL, `\a` -> BEL, `\c` -> stop output), and the message is cut before the
two ways forward it was written to name; and `die` runs inside `DEST_DIR=$(target_dir)`, so
`exit 1` ends the command-substitution subshell and the script carries on with an empty
destination -- `--dry-run` exits 0 planning `cp ... /csv2.exe`. A real run stopped only because
`mkdir -p ''` failed; nothing was written and the scoop install was untouched. The node
verification judged "refused" from the message, which a fake scoop without backslashes printed in
full, and never looked at whether the script stopped.


---

## QM. 出貨時的版本號改寫會連**散文**一起改，於是一則有日期的查證紀錄會被改成假話（2026-09-18 修正，T308a–e）

**2026-09-18 發現，在準備 v0.1.2 出貨、讀 `Formula/csv2.rb` 時。經親手重現。同日已修。**

修法：新增 `prose_lines()`，回報一個檔案裡「哪些行只是在談論版本號」——`.rb` 是註解行，`.json` 是
`notes` 陣列裡的行——而 `data_text()` 給出扣掉那些行之後的檔案。改寫與「不得殘留舊版本號」那道讀回
檢查**共用這一份定義**。共用是重點：兩者若各有一份，被其中一個正確留下的散文會被另一個判定失敗，
而唯一能同時滿足它們的做法就是把散文改壞——這正是這個缺陷活下來的方式。`Formula/csv2.rb` 第 53 行
那句被 `38c7950` 改壞的話，一併改回 `v0.1.0`。

寫這個修正時踩到一個：`local file=$1 line old="" ln kind=${file:e}` 會失敗，因為 zsh 先展開 `local`
的**所有**字詞才做賦值，於是 `${file:e}` 讀到的是一個「已宣告為區域、但還沒有值」的 `file`——在
`no_unset` 之下那會死在發布途中。`kind` 已另起一行。另外 `prose_lines` 的「種類」是明白傳進來的，
不是從檔名推的：殘留檢查跑的對象是 `$file.rewriting.$$`，它的副檔名是一個 process id，用推的會把
「沒有任何一行是散文」當成結論，安靜地退回舊行為。

T308 有五個案例。T308a 確認那三個函式真的被抽出來了（否則底下每一個案例量的都是空檔案）。T308b
斷言每一行散文逐位元存活，T308c 斷言資料位置確實動了（否則 T308b 會在一個沒改過的檔案上通過）。
**T308d 是負控組**：它把舊的全域替換跑一遍，證明那確實會改掉 scoop 那筆帶日期的查證紀錄——沒有它，
T308b 對一個「從來就沒有運作過的改寫」也會通過。T308e 把一行過期的 `extract_dir` 種進去，確認放寬
之後那道檢查的牙齒還在。

`publish.zsh` 的 `rewrite_version()` 對「含有舊版本號的每一行」做全域替換：

```zsh
while IFS= read -r line || [[ -n $line ]]; do
    if [[ $line == *$old* ]]; then
        line=${line//$old/$VERSION}
        n+=1
    fi
    print -r -- "$line" >> $tmpf
done < $file
```

它不區分「版本號是這一行的**資料**」與「版本號是這一行**敘述的內容**」。兩個被改寫的檔案裡都有
後者，而它們記的是**歷史**——歷史不該隨著新版本前進。

### 重現一：已經出貨的那一次

`Formula/csv2.rb` 第 53 行現在寫著一句自相矛盾的話：

```console
$ grep -n 'aarch64 arrives' Formula/csv2.rb
53:    # aarch64 arrives in v0.1.1. It was absent from v0.1.1 not because it was
```

「從 v0.1.1 開始有。它在 v0.1.1 缺席」。原文不是這樣：

```console
$ git log --oneline -L53,54:Formula/csv2.rb | head -8
38c7950 v0.1.1 is published, on four platforms
-    # aarch64 arrives in v0.1.1. It was absent from v0.1.0 not because it was
+    # aarch64 arrives in v0.1.1. It was absent from v0.1.1 not because it was
```

**那一行是被 `38c7950`（也就是出貨那一步本身）改壞的。** 它已經隨 v0.1.1 出去了。

### 重現二：v0.1.2 會對 scoop 的查證紀錄做什麼

`scoop/csv2.json` 的 `notes` 裡有一筆帶日期的紀錄，寫的是「2026-09-17 在 Windows 11 上實際跑過
**這個**安裝」的結果。把同樣的替換套上去：

```console
$ while IFS= read -r line || [[ -n $line ]]; do
>   [[ $line == *0.1.1* ]] && line=${line//0.1.1/0.1.2}
>   print -r -- "$line"
> done < scoop/csv2.json > /tmp/csv2-0.1.2.json
$ diff <(sed -n '6,16p' scoop/csv2.json) <(sed -n '6,16p' /tmp/csv2-0.1.2.json)
6c6
<         "csv2 0.1.1 (v0.1.1 / 4ae95f6) from bash, cmd.exe and zsh, and reads a CSV.",
---
>         "csv2 0.1.2 (v0.1.2 / 4ae95f6) from bash, cmd.exe and zsh, and reads a CSV.",
```

**那會變成一句假話，而且是可以當場查核的假話**：它說 2026-09-17 那次查證印出的是 `csv2 0.1.2`，
而 0.1.2 那天還不存在；`4ae95f6` 又原封不動留著，那是 v0.1.1 的 commit。一則「宣稱被驗證過」的
紀錄，是讀者最沒有理由去懷疑的那一種。

### 為什麼現有的檢查抓不到

出貨結尾那道「兩個檔案裡不得再留著別的版本號」的檢查，方向正好相反：它要求**沒有**舊版本號殘留。
散文如果保持正確，那道檢查就會**失敗**。也就是說，現在這個設計把「散文被改壞」變成了**通過條件**。

那道檢查本身是對的，v0.1.0 的 `extract_dir` 與 `assert_match` 就是它會抓到的；問題在它與改寫共用
「整個檔案每一行都一樣」這個前提，而那個前提不成立。

### 這與 QI 的關係

QI 是「版本號寫死在腳本裡」，這一條是「版本號改寫改過頭」——同一個出貨步驟的兩端。兩次都不是靠
任何命令失敗發現的：QI 是靠檔名與內容對不上，這一條是靠**讀了那句話發現它自相矛盾**。

`publish.zsh`'s `rewrite_version()` replaces the old version on every line containing it, without
distinguishing a version that is the line's DATA from one that is what the line is TALKING ABOUT.
Both rewritten files contain the latter, recording history, and history does not move with the
new release. It has already shipped once: `38c7950`, the publish step itself, turned "aarch64
arrives in v0.1.1. It was absent from v0.1.0" into "absent from v0.1.1". Publishing 0.1.2 would
do worse -- scoop's notes carry a dated record of a real Windows verification, and the rewrite
would make it claim that run printed `csv2 0.1.2`, on a day 0.1.2 did not exist, while leaving
`4ae95f6` (v0.1.1's commit) beside it. The end-of-publish check that no OTHER version remains
cannot catch this; it points the other way, so prose staying correct makes that check FAIL. The
check is right -- it is what would have caught v0.1.0's `extract_dir` and `assert_match` -- but it
shares with the rewrite an assumption that every line in the file is the same kind of line.

---

## QN. `csv2_build_id` 在 Windows 上回報 `unknown`，因為 `git -C /c/...` 對 git for Windows 不是一個路徑（2026-09-18 修正，T309a–d）

**2026-09-18 發現，在 v0.1.2 出貨、於 Windows 節點跑 `./release.zsh` 時。經親手重現。同日已修。**

修法：`csv2_build_id` 改成在子 shell 裡 `cd` 進那個目錄再問 git，不再用 `git -C`——shell 進得去 MSYS
風格的路徑，而從目錄裡面問 git 根本不需要路徑。另外把「這裡沒有 git」與「我問錯了」分開：目錄裡有
`.git` 而 git 什麼都不答時，回傳非零並把 git 那句話印到 stderr，而不是答 `unknown`。T309a 掃描
`build_id.zsh` 裡註解之外的 `git -C`（第一版沒有排除註解，敗在它自己的說明上，與 T218a 同一個教訓），
T309b 要求絕對路徑與 `.` 給出同一個答案，T309c 用一個退出 128 的假 git 確認「有 .git 卻答不出來」會被
拒絕，T309d 確認沒有 `.git` 的 payload 仍然是 `unknown` 且以 0 結束——沒有 T309d，T309c 可以靠「什麼
都拒絕」來滿足。

`release.zsh` 用 `${0:A:h}` 取得自己所在的目錄，再交給 `csv2_build_id`：

```zsh
source "${0:A:h}/build_id.zsh"
EXPECTED_ID=$(csv2_build_id "${0:A:h}")
```

在那台 Windows 上，zsh 的 `pwd` 是 **MSYS 風格**的 `/c/Users/lowei/proj/csv2`，於是 `${0:A:h}`
也是那個形狀。而 **git for Windows 不認得它**：

```console
$ echo "HOME=[$HOME]"
HOME=[C:/Users/lowei]
$ cd ~/proj/csv2 && pwd
/c/Users/lowei/proj/csv2
$ git -C /c/Users/lowei/proj/csv2 describe --always --dirty
fatal: cannot change to '/c/Users/lowei/proj/csv2': No such file or directory
rc=128
$ git -C C:/Users/lowei/proj/csv2 describe --always --dirty
v0.1.2
rc=0
```

`csv2_build_id` 把兩次 `git` 失敗都寫成空字串（`2>/dev/null` 加上 `|| described=""`），於是它走到
「完全沒有 git」那一支並回傳 **`unknown`**——而那一支存在的理由是 guest：guest 從一個沒有 `.git`
的 tar payload 建置，`unknown` 對它是一句真話。**這裡不是那個情況。** 同一個回答被用來表示兩件
不同的事：「這裡沒有 git」與「我剛才問 git 的方式是錯的」。

```console
$ ./release.zsh
the binary reports [csv2 0.1.2 (v0.1.2 / 297d7c8)] but this checkout is [unknown]; rebuild before releasing
release_rc=1
```

而同一台機器上，只要路徑是原生的或相對的，同一個函式就正常：

```console
$ cd ~/proj/csv2 && source ./build_id.zsh
$ csv2_build_id .                          → v0.1.2 / 297d7c8
$ csv2_build_id ~/proj/csv2                → v0.1.2 / 297d7c8     ← $HOME 是 C:/Users/lowei，原生
$ csv2_build_id /c/Users/lowei/proj/csv2   → unknown
```

**它失敗在安全的方向**——`release.zsh` 的版本檢查拒絕了，沒有產生封存——但它擋住了 Windows 的出貨，
而那則訊息叫人「重新建置」，那是錯的建議：執行檔是對的，問錯問題的是檢查它的那一方。

這與已知的 multiscp 那一條是同一個家族：**Windows 要原生路徑，MSYS 風格的 `/c/...` 不會報錯，只是
做別的事。** 差別在 multiscp 那次是靜默地什麼都沒做，這次 git 有講話——只是那句話被 `2>/dev/null`
丟掉了。

`csv2_build_id` reports `unknown` on Windows because `${0:A:h}` is an MSYS-style path and git for
Windows cannot change to it. Both git calls fail, both are turned into empty strings by
`2>/dev/null` plus `|| x=""`, and the function falls through to the branch that exists for the
guest -- which builds from a tar payload with no `.git`, where `unknown` is true. One answer is
being used for two different things: "there is no git here" and "I asked git the wrong way". It
fails safe (release.zsh refuses and no archive is made) but it blocks the Windows release, and
its message says to rebuild, which is wrong: the binary is right and the checker asked a bad
question. Same family as the recorded multiscp lesson -- Windows needs native paths -- except
that git did say so, and `2>/dev/null` threw the sentence away.

---

## QO. `release.zsh` 把絕對的 MSYS 路徑交給原生 Windows 工具，於是 Windows 上做不出封存（2026-09-18 修正，T310a–c）

**2026-09-18 發現，在 v0.1.2 出貨、於 Windows 節點跑 `./release.zsh` 時（緊接在 QN 修好之後）。
經親手重現。同日已修：三處都改成「從正確的目錄裡以相對名稱呼叫」，與同檔案裡寫 sha256 那一段一致。**

QN 修好之後，同一次執行往前走了一步，然後倒在下一個相同形狀的地方：

```console
$ ./release.zsh
zstd: /c/Users/lowei/proj/csv2/dist/csv2-0.1.2-windows-x86_64.tar.zst: No such file or directory
release.zsh: a command failed; nothing in dist/ should be trusted
release_rc=1
```

`$DIST` 來自 `${0:A:h}`，在那台機器上是 MSYS 風格的 `/c/...`；而 `zstd` 是 scoop 的原生執行檔：

```console
$ which zstd
/c/Users/lowei/scoop/shims/zstd
$ echo hi | zstd -q -o /c/Users/lowei/proj/csv2/dist/probe.zst   → rc=1，No such file or directory
$ echo hi | zstd -q -o C:/Users/lowei/proj/csv2/dist/probe2.zst  → rc=0
$ echo hi | zstd -q -o dist/probe3.zst                           → rc=0
```

**相對路徑與原生路徑都可以，只有絕對的 MSYS 路徑不行。**

三處會踩到，全部是「把一個絕對路徑交給一個不是 MSYS 程式的工具」：

| 行 | 寫法 | 交給誰 |
|---|---|---|
| 206 | `tar -C "$DIST" -cf - "$STEM" \| zstd -19 -q -o "$ARCHIVE"` | zstd |
| 223 | `zstd -dq -c "$ARCHIVE" \| tar -C "$CHECK" -xf -` | zstd |
| 238 | `"$EXTRACTED" -get 1:license -i "$CHECK/probe.csv"` | `csv2.exe` 自己，也是原生程式 |

而**同一個檔案裡，寫 sha256 的那一段已經是對的**——它 `( cd -- "$DIST" && … )` 之後用相對檔名。
那個做法已經在這支腳本裡了，只是沒有被推廣到它成立的其餘範圍（mistakes 第 3 條的形狀）。

### 沒有確定的事，要說出來

那一行自 `8d5600e` 建立以來從未改過，而**同一台機器在 2026-09-08 用它做出過 v0.1.0 的 Windows
封存**（`dist/` 裡那份的時間戳就是那天）。也就是說它曾經在這裡成立，現在不成立，而**中間變的是
什麼，從這裡查不出來**。scoop 的 zstd 目錄時間是 6/20，不是新裝的。`dist/` 裡沒有 v0.1.1 的
Windows 封存，所以那一份不是在這個目錄、用這條路徑做出來的。這幾件事都量過了；它們之間的因果
沒有。

`release.zsh` hands absolute MSYS-style paths to native Windows tools. `$DIST` comes from
`${0:A:h}`, which on that machine is `/c/Users/...`, and scoop's `zstd` refuses it while accepting
both a relative and a native path. Three sites do it: the two zstd calls and the probe that hands
`csv2.exe` a path to read. The sha256 block in the same file is already right -- it `cd`s into
`$DIST` and uses a bare filename -- so the correct practice was present and simply not carried to
the rest of its range. The line has not changed since it was written, and this machine did build
v0.1.0's Windows archive with it on 2026-09-08; what changed in between is not established here,
and is not guessed at.

---

## QP. `Formula/csv2.rb` 在 Homebrew 7 下 **tap 不進去**：對 macOS x86_64 它一個 url 都沒有（2026-09-18 修正，T311a–d）

**2026-09-18 發現，在 v0.1.2 發布之後、第一次實際執行 `brew tap` 時。經親手重現。同日已修。**

修法：把 macOS arm64 那一筆**移到頂層**當預設 url／sha256，並在 `on_macos` 裡加上 `depends_on arch: :arm64`。
兩件事缺一不可：頂層那一筆讓每一個 (OS, 架構) 組合都有 url 可用（tap 過得去），而那道架構要求讓一台
Intel Mac 不會安靜地抓走一個它執行不了的 arm64 執行檔。**不能用「複製一份到 `on_macos { on_arm }`」
來修**：`publish.zsh` 的 `rewrite_pair` 要求每個平台恰好一個 url，看到兩個就拒絕——兩個要求只在這一種
形狀上相容。

修好之後在一個測試用 tap 上**真的裝過一次**：`brew readall` 無輸出、`brew install` rc=0、
`csv2 0.1.2 (v0.1.2 / 3a472bb)`、讀得了一個含引號逗號的欄位、`brew test` 通過；之後 uninstall 並
untap。T311a–d 釘住這個結構，其中 T311d 是負控組（拿掉頂層 url，T311a 必須失敗）。**T311 明白寫著
它是代理指標**——「brew 載不載得起來」只有 brew 回答得了，而四個節點裡有三個沒有 brew。

```console
$ brew tap raliclo/csv2 https://github.com/raliclo/csv2
raliclo/csv2/csv2: formula requires at least a URL
Error: Invalid formula (monterey): .../Formula/csv2.rb
raliclo/csv2/csv2: formula requires at least a URL
Error: Invalid formula (big_sur): .../Formula/csv2.rb
Error: Cannot tap raliclo/csv2: invalid syntax in tap!
```

**tap 失敗，所以 `brew install` 連試都試不到。** brew 自己把那個半成品的 tap 目錄回滾掉了。

在一個受控的 tap 裡重現（`brew tap-new raliclo/csv2probe` + `brew trust` + `brew readall`），它對
**每一個** macOS 版本都報同一件事：`golden_gate`、`tahoe`、`sequoia`、`sonoma`、`ventura`……

成因：這份 formula 只宣告

```ruby
  on_macos do
    on_arm do
      url  ...macos-arm64...
      sha256 ...
    end
  end
```

沒有頂層的 `url`，`on_macos` 裡也沒有 `on_intel`。Homebrew 7 會對它認識的每一種 (OS, 架構) 組合求值，
而在「macOS x86_64」那個情境下，這份 formula **沒有任何 url 可用**——那就是那句訊息的字面意思。

### 它從來沒有對過，而它曾經可以用

`git log -S'on_intel' -- Formula/csv2.rb` 只有一個 commit：`4243e51`（0.1.0 那一份）。那個 `on_intel`
從第一天起就在 **`on_linux` 底下**，不在 `on_macos` 底下。也就是說 macOS x86_64 從來沒有 url。

而 README 記著 2026-09-08 真的跑過 `brew install`（那次找出了缺少 `brew trust`），當時的 brew 是 6。
現在是 **Homebrew 7.0.2**。**同一份檔案，一邊能用一邊不能用，中間變的是 brew 而不是這棵樹。**
formula 裡那段註解寫的也還是「Homebrew 6」。

### 為什麼出貨流程沒有抓到

`publish.zsh` 會改寫這個檔案、讀回來、確認 url 與 hash 成對、確認沒有殘留的舊版本號——**那四件事
全部成立，而且與「這份 formula 載得起來嗎」無關。** 那個問題只有 brew 能回答，而在此之前沒有任何
一步問過它。這與 QI 是同一個形狀：每一項檢查都通過，而其中沒有一項是那個真正要問的問題。

`Formula/csv2.rb` cannot be tapped under Homebrew 7: it declares a url only inside
`on_macos { on_arm { ... } }`, so in the simulated macOS x86_64 context it has no url at all, and
Homebrew evaluates every (OS, arch) it knows. tap fails, so install is never reached. Reproduced
in a controlled tap with `brew readall`, which reports it for every macOS version. It has never
been right -- the only `on_intel` in this file's history has always been under `on_linux` -- and
it nonetheless worked on 2026-09-08 under Homebrew 6; what changed is brew, not this tree, and
the comment in the file still says Homebrew 6. publish.zsh's four checks all passed and none of
them was this question: only brew can answer whether a formula loads, and nothing had asked it.
Same shape as QI.

---

## QR. `install.zsh` 在「Homebrew 管理著 csv2」時不拒絕——它 `cp -f` 蓋掉 brew 的 symlink，而同一畫面上的警告是假的（2026-09-23 修正，T313a–e）

**2026-09-23 發現。母 session 建議「重建並重裝」以跟上 HEAD，我在照做之前先跑了 `--dry-run`。
經親手重現。同日已修：macOS 分支加上與 scoop 那側對稱的拒絕，偵測用 `brew list --formula csv2`。**

QL 是 scoop 這一側的同一件事，2026-09-17 修掉了。**macOS 這一側從來沒有對應的檢查**，而它更危險：
`install.zsh` 的目的地就是 `brew --prefix` 加上 `/bin`——也就是 **brew 自己放 symlink 的那個目錄**。

機器狀態：`brew install raliclo/csv2/csv2` 於 2026-09-18 裝好 0.1.2，
`/opt/homebrew/bin/csv2 -> ../Cellar/csv2/0.1.2/bin/csv2`，`brew list --formula` 列出 csv2。

```console
$ ./install.zsh --dry-run
csv2 install / 安裝
  from    : /Volumes/LinuxCS/sos/csv2/release/csv2 (csv2 0.1.2 (v0.1.2 / 3a472bb))
  to      : /opt/homebrew/bin/csv2
  DRY  cp -f /Volumes/LinuxCS/sos/csv2/release/csv2 /opt/homebrew/bin/csv2
  DRY  chmod 755 /opt/homebrew/bin/csv2
NOTE: this is NOT a Homebrew install / 注意：這不是 Homebrew 安裝
  brew list      will not show it / 不會列出它
  brew upgrade   will never update it / 不會更新它
```

`cp -f` 會把那個 symlink 換成一個普通檔案。brew 的資料庫仍然認為它擁有 `bin/csv2`，而那個檔案已經
不是它放的了——`brew upgrade`、`brew uninstall`、`brew doctor` 之後各自會做出一件不對的事。

**而那段 NOTE 在這個情境下每一行都是假的。** 它是為「brew 沒有管理 csv2」寫的：此刻 `brew list`
**會**列出它、`brew upgrade` **會**更新它（更新的是 Cellar 裡那份，而 bin 裡那個已經被換掉了）。
一段正確的警告，因為環境變成了它沒有預期的那一種而變成錯的——與 QL 的「一句正確的拒絕訊息掛在一個
照樣往下跑的程式上」是同一個形狀，只是這次錯的是**警告的內容**而不是它之後的控制流。

### 順手量到的陷阱：不能用 `brew --prefix` 當偵測

照 scoop 那次的修法，直覺會去用 `brew --prefix csv2`。**那是錯的**：

```console
$ brew list --formula csv2   ; echo $?     → 0   （已安裝）
$ brew list --formula cowsay ; echo $?     → 1   （未安裝）
$ brew --prefix csv2         → rc=0  /opt/homebrew/opt/csv2
$ brew --prefix cowsay       → rc=0  /opt/homebrew/opt/cowsay      ← 根本沒裝
$ brew --prefix nosuchformula123 → rc=1  Error: No available formula …
```

`brew --prefix <formula>` 對一個「formula 存在但沒有安裝」的名字回傳 **rc=0 與一個看起來完全合理的
路徑**。它回答的是「這個 formula 若安裝會在哪裡」，不是「它裝了沒有」。用它當偵測，那道拒絕會在
**每一台裝了 Homebrew 的 Mac 上**誤擋——包括從來沒碰過 csv2 的。

**這正是 scoop 那條陷阱的 brew 版本**（`scoop prefix` 失敗時也回 0，靠輸出區分），而它的方向相反：
scoop 那個是「該拒絕時沒拒絕」，這個若照抄會變成「不該拒絕時拒絕」。要問的是「它裝了沒有」，而
`brew list --formula <name>` 正是那個問題，rc 0／1 乾淨區分。

`install.zsh` does not refuse when Homebrew manages csv2, and its destination IS brew's own bin
directory, so `cp -f` replaces brew's symlink with a plain file while brew's database still
believes it owns that path. The NOTE printed alongside is false in this situation, line by line:
it was written for the case where brew does not manage csv2, and says `brew list` will not show
it while brew list does. QL is the same defect on the scoop side, fixed 2026-09-17; macOS never
had the equivalent check. Measured while looking for the detector: `brew --prefix <formula>`
returns 0 and a plausible path for a formula that is NOT installed -- it answers "where would
this go", not "is it installed" -- so copying the scoop fix would refuse on every Mac with
Homebrew. `brew list --formula <name>` is the question that was meant, and its status is clean.

---

## QS. `--headers N` 把一個沒有副檔名宣告的檔案變成 CSV，但**只在 `-append --in-place` 的快路徑上**——而那則拒絕指名了一個該旗標剛說不存在的標頭（2026-09-25 修正，T314a–e）

**2026-09-25 由母專案 session 回報，經親手重現。同日已修。**

修法：`runAppendFast()` 改用與讀取路徑**同一份**解析——`Format.from(path:) ?? .lines`，而 `--headers N` 只
決定標頭列數。順帶移除底下那道不可能觸發的 guard。沒有把讀取路徑那條規則抄過來第三份：抄第三份正是
QJ 註解指出的成因。

四節點驗證（`200b35e`，T314a–e 在每個節點都按名字確認通過）：

| 節點 | 日期 | 結果 |
|---|---|---|
| macOS | 2026-09-25 | 1432 / 0 / 1 |
| guest（aarch64） | 2026-09-26 `20260926T210602Z` | 1384 / 0 / 15，T47 十二組逐位元相同 |
| WSL2 | 2026-10-07 | 1431 / 0 / 1 |
| Windows | 2026-10-07 | 1397 / 0 / 16 |

wsl／win 晚了十二天，因為那台 Windows 在 9/25 起關機。這段期間 guest 映像又換了三次（09-27、10-02、
10-06），三輪 guest 套件的結果逐案與上一輪相同。

Four-node verification at `200b35e`: macOS 1432/0/1, guest 1384/0/15, WSL2 1431/0/1, Windows
1397/0/16, with T314a-e confirmed by name on each. wsl and win came twelve days late because the
Windows machine was off from 2026-09-25.

### 重現

```console
$ printf 'alpha\nbeta, gamma, delta\n' > f.txt

$ csv2 -append 'X=y' -i f.txt --in-place                 rc=0，檔案長成三行
$ csv2 --headers 0 -append 'X=y' -i f.txt --in-place
csv2: record 2 (line 2) has 3 fields but the header has 1; csv2 will not pad or truncate to fit
                                                          rc=1，檔案逐位元未變
$ csv2 --headers 0 -r -i f.txt                            rc=0，兩筆紀錄，逗號那行完整
```

**同一個檔案、同一個旗標**：讀得好好的，追加卻被拒絕。而那則訊息說「標頭有 1 欄」，可是
`--headers 0` 正是在宣告**沒有標頭**。

### 範圍：只有快路徑，而且不只 `--headers 0`

| | rc | |
|---|---|---|
| `--headers 0 -append -o OUT`（正常路徑） | 0 | 輸出正確 |
| `--headers 0 -insert 2 'X=y' --in-place` | 0 | 正確 |
| `--headers 0 -append --in-place` | **1** | 拒絕 |
| `--headers 1 -append --in-place` | **1** | 同樣拒絕 |

不依副檔名：`.txt`、`.zsh`、`.fragment` 行為相同（回報者測的）。旗標前後位置無差別。

### 成因

`src/Run.swift` 的 `runAppendFast()`：

```swift
guard let fmt = Format.from(path: path) ?? (o.headersOverride.map { $0 == 2 ? .csv2 : .csv }) ?? Format.lines as Format? else {
```

`.txt` 沒有會宣告格式的副檔名，`Format.from(path:)` 回 `nil`；接著 `o.headersOverride` **非 nil**
（`0` 也是一個值），於是 `.map` 把它變成 **`.csv`**，而 `.lines` 那個 fallback 永遠輪不到。之後
`headerRows = 0`，`headers` 陣列是空的，`expected = headers.first?.count ?? 1` 落到 `?? 1`——
於是 `beta, gamma, delta` 被當成 3 欄、與 1 比對、拒絕，而訊息裡那個「標頭」其實是那個 `?? 1` 預設值。

**讀取路徑解析的是同一個問題，答案卻不同**（`src/main.swift`）：

```swift
Format.from(path: p) ?? .lines          // headersOverride 不參與選格式
headerRows = o.headersOverride ?? fmt.headerRows   // 它只決定「幾列標頭」
```

也就是說 `--headers N` 在讀取路徑上**只決定標頭列數**，在 append 快路徑上**還會決定分隔方式**。
同一條規則的兩份實作，而它們不一致。

### 這是 QJ 的同一族，而 QJ 的註解已經寫下了它

`canUseAppendFastPath()` 裡那段為 QJ 寫的註解說：「這條路徑自己解析格式、而且先試副檔名，於是那個
覆寫從來沒有被看到——一個散文裡的逗號，讓 `-append` 拒絕了一個 `-insert` 在同一次執行、同一個旗標
下接受的檔案。」**這裡是逐字相同的句子，只是檔案從 `.md` 換成了 `.txt`。** QJ 的修法是讓快路徑對
`.md` 退讓；退讓的名單是列舉式的，而這個缺陷就住在沒有被列舉到的地方。

### 兩件順帶量到的事

1. **那道 guard 是死的。** `?? Format.lines as Format?` 讓整串永遠非 nil，所以底下
   `throw fault("\(path) declares no format")` 不可能被執行到。它上面的註解已經半承認了這件事
   （「這道守衛比那件事早」），但守衛本身留著。
2. **`--headers 0` 對 stdin 的文件說的是另一回事**：`-si` 缺 `--headers` 時的訊息是
   「0 reads it as lines — one field each, bytes verbatim」。而這個 map 把 0 映成 `.csv`。
   兩處對同一個旗標值的說法相反。

### 它失敗在對的方向

rc=1、訊息在 stderr、檔案逐位元未變（回報者查過，我也查過）。沒有靜默、沒有寫一半。**這是一則
令人困惑的拒絕，不是資料風險**，優先序照此判斷。

`--headers N` makes a file whose suffix declares no format parse as CSV, but ONLY on the
`-append --in-place` fast path, and the refusal names a header the flag has just said does not
exist. `runAppendFast()` resolves the format as `Format.from(path:) ?? headersOverride.map { ... }
?? .lines`, and since `0` is a value the map fires and yields `.csv`, so `.lines` is unreachable.
The read path resolves the same question as `Format.from(path:) ?? .lines`, using the override
only for the header COUNT -- two implementations of one rule, disagreeing. This is QJ's family,
and QJ's own comment describes it word for word with `.md` in place of `.txt`; that fix declined
one extension by name, and this defect lives where the enumeration does not reach. Two things
noted while measuring: the guard below that line is dead, because the chain cannot be nil; and
`--headers 0` on stdin is documented as "reads it as lines", which the map contradicts. It fails
in the right direction -- rc=1, stderr, file byte-identical -- so this is a confusing refusal,
not a data risk.

---

## QT. build id 裡的雜湊長度由「建置那份 clone 的物件數」決定，而不是由程式決定（2026-10-07 修正，T316a–b、T303a／c）

**狀態：已修（2026-10-07，`d50aab9` 與 `bc28f6f`），四個節點驗證過**：macOS 1444/0/1、WSL 1443/0/1、
Windows 1409/0/16（`.bat` 建出 `v0.1.3-11-gbc28f6f9`，T303d 確認與 `build_id.zsh` 相同）、guest 1389/0/17。
已發布的 0.1.3 不重建；從下一個版本起生效。
Fixed 2026-10-07 and verified on all four nodes; the published 0.1.3 is left as it is.

**回報**：linuxcs-0a 在 2026-10-07 以 `install_release.zsh --verify` 讀四個節點時發現，WSL 的那一份印
`csv2 0.1.3 (v0.1.3 / fa2e792b)`，另外三份印 `fa2e792`——同一個 commit，長度不同。使用者的決定：
**固定為 8 碼**（原話 "Fix 8"）。

**成因**：`build_id.zsh` 用 `git describe --always --dirty` 與 `git rev-parse --short HEAD`，兩者都不指定
長度，於是交給 git 的自動縮寫：它隨該 clone 的物件數成長，也受各機器的 `core.abbrev` 設定影響。WSL 那份
clone 約 56k 個物件，macOS 約 3.5k。`compile_csv2_win.bat` 裡的副本同一形狀。

**重現**（2026-10-07，macOS，對同一棵樹的一份 clone）：

```
$ git clone -q . /tmp/abbrev && cd /tmp/abbrev
$ git config core.abbrev 7;  zsh -c 'source ./build_id.zsh; csv2_build_id .'
v0.1.3-8-g03ad16a
$ git config core.abbrev 12; zsh -c 'source ./build_id.zsh; csv2_build_id .'
v0.1.3-8-g03ad16accc8d
$ git checkout -q v0.1.3;    zsh -c 'source ./build_id.zsh; csv2_build_id .'
v0.1.3 / fa2e792b3f17
```

同一份原始碼，三種長度，沒有任何東西報錯。

**為什麼現在沒有東西壞**：`publish.zsh` 的 `archive_commit_ok` 用 `[0-9a-f]{7,40}` 並以前綴比對；
`install_release.zsh` 只比 `(v<版本> / `。壞的會是**任何跨節點把雜湊當字串比的東西**——而那正是一個
build id 存在的用途。

**已發布的 0.1.3 不動**：封存已散出去，sha256 已在 Formula 與 scoop manifest 裡；重建它們會換掉使用者
已下載的東西的雜湊。下一個版本起一律 8 碼。

QT. The hash in the build id is as long as the building clone's object count (and its
`core.abbrev`) makes it, not as the program says: WSL's 0.1.3 reads `fa2e792b`, the other three
`fa2e792`. Reproduced above with core.abbrev 7 and 12 and at the tag. The user decided on a fixed
8. Published 0.1.3 archives are left as they are; the fix applies from the next release.

### QT 的修正本身弄壞了 Windows 的 build id，而測試會放過它（2026-10-07，未出貨，發現於四節點驗證）

`d50aab9` 在 `compile_csv2_win.bat` 寫了 `git describe --always --dirty --abbrev=8` 與
`git rev-parse --short=8 HEAD`。在 `for /f ... in (\`...\`)` 的命令裡，**未跳脫的 `=` 會被 cmd 換成空白**，
於是 git 收到 `--abbrev 8`、`--short 8`，把 `8` 當成一個 commit 而失敗；`2^>nul` 吞掉錯誤，兩個變數都是空的，
建置退回 `unknown`。Windows 節點上（`5c2a25e8`）：

```
build_rc=0
csv2 0.1.3 (unknown)
OK: csv2 0.1.3 (unknown) -> release\csv2.exe
```

**而套件會讓它通過**：T303a 把 `unknown` 當成「沒有 .git 的建置該說的話」（那是 guest），不問這裡有沒有 `.git`；
T303d 因為 id 不含 HEAD 的雜湊而不比對。抓到它的是建置後的一行「`--version` 必須含 HEAD 的雜湊」。

同一次還有另一個 rc=0 什麼都沒做的形狀，見 QK 那一則更正底下的 2026-10-07 補記：`cmd /c` 這次也不執行批次檔。

Fix: `--abbrev^=8`、`--short^=8`。T303a 改成：有 `.git` 時 `unknown` 判失敗。

QT's own fix broke the Windows build id: inside `for /f` an unescaped `=` becomes a space, so git
got `--abbrev 8` / `--short 8`, failed silently, and the build fell back to `unknown`. The suite
would have passed it -- T303a accepted `unknown` without asking whether a .git exists. Caught by
checking that `--version` carries HEAD's hash after the build.

## QU. 兩個案例把 `<(…)` 當路徑交給 `diff`，而 guest 沒有 `/dev/fd`：一個假失敗、一個空過（2026-10-10 發現於 v0.1.4 預演）

**發現**：v0.1.4 出貨前在三個遠端節點不打 tag 預演。guest 的 `/workspace/csv2`（完整的 git clone，不是
`run_csv2_test.zsh` 的 payload）在 `9612d1c7` 上：

```
通過 1430   失敗 2   略過 5
FAIL  T308b csv2.rb: the rewrite changed prose:  / 改寫動到了散文
FAIL  T308b csv2.json: the rewrite changed prose:  / 改寫動到了散文
```

失敗訊息裡該印 diff 的地方是空的。在 guest 上親手重現：

```console
$ diff <(echo a) <(echo a); echo rc=$?
diff: can't stat '/dev/fd/11': No such file or directory
rc=2
$ ls /dev/fd
ls: /dev/fd: No such file or directory
```

zsh 把 `<(…)` 展開成 `/dev/fd/N` 這個**路徑**，而 guest 的 devtmpfs 沒有 `/dev/fd` 這個連結。`< <(…)`（由 zsh
自己讀）不受影響——T232、T239、T315 在 guest 上都真的讀到了資料，逐一看過紀錄。受影響的是把那個路徑交給
外部程式的兩處，而它們壞的方向相反：

| 案例 | 寫法 | guest 上的結果 |
|---|---|---|
| T308b | `if diff -q <(a) <(b); then ok; else bad` | rc=2 被當成「不同」→ **假失敗** |
| T56i | `if diff -q <(--en) <(無旗標); then bad; else ok` | rc=2 被當成「不同」→ **空過**，從這個案例存在起，guest 上每一次都是 |

T56i 是比較糟的那個：它在 guest 上從來沒有量過 `--en`，而每一次都回報 PASS。T308b 先前沒有失敗，是因為 payload
裡沒有 `publish.zsh`，整段被略過；這次是它第一次在 guest 的完整 clone 上執行。

兩者是同一個缺陷：**`diff` 的退出碼有三個值（0 相同、1 不同、2 出錯），而兩個案例都只分成兩類。**

Fix: 兩處都先把兩邊寫進 `$TMP` 的檔案再比，並且只有 rc=1 才算「不同」，rc≥2 一律判失敗並說出來。T317 掃描
套件本身：不得再把 `<(…)` 交給 `diff`／`cmp`／`comm`，附負控組。

Two cases handed `<(…)` to diff as a path; the guest has no /dev/fd, so diff exits 2. T308b read
that as "different" and failed falsely; T56i read it as "different" and PASSED, vacuously, on the
guest every time since it was written. `< <(…)` is unaffected (zsh reads it itself). Both now
compare temp files and treat only status 1 as a difference.

## QV. T212 把動態載入器的一行訊息算成編譯警告：SwiftPM 第一次在 guest 跑得起來時就失敗（2026-10-10，母專案換映像後回報）

**發現**：母專案的 session（linuxcs-0a）在 2026-10-10 換了 guest 映像（busybox、zsh、git 更新，根檔案系統改為
唯讀，FoundationXML 現在載得進來），請這棵樹重跑 `run_csv2_test.zsh`。結果 `20261010T074409Z`：

```
（總數行略去：T69a 不准文件引用會增長的通過數。失敗 1 項、略過 17 項。）
FAIL  T212 … FAIL  the empty SwiftPM probe emitted a warning / 空的 SwiftPM 探測產生了警告
  warning: 'spm_probe': …/usr/bin/swiftc: /usr/lib64/libncurses.so.6: no version information available (required by …/usr/bin/swiftc)
```

與基準 `20261006T194516Z` 逐案比對：**狀態改變的只有 T212**；其餘差異全是那之後新增的案例（T315、T316、T317）。

在 guest 上親手重現（`/workspace/csv2` 所在的那台，新映像）：

```console
$ swift build -Xswiftc -warnings-as-errors      # 一個空 package
spm_rc=0
warning: 'p1': …/swiftc: /usr/lib64/libncurses.so.6: no version information available (required by …/swiftc)
…
Build complete! (1.97s)
$ swiftc --version
swiftc: /usr/lib64/libncurses.so.6: no version information available (required by swiftc)
Swift version 6.3.3 (swift-6.3.3-RELEASE)
```

**那一行不是編譯器說的。** 它是 glibc 的動態載入器印在 stderr 的：Ubuntu 建的 Swift 工具鏈要 `libncurses.so.6` 帶
符號版本，而 buildroot 建的那一份沒有。它在 10/06 與今天稍早的 console 紀錄裡就已經有了（每一次呼叫 swiftc 都印）。
SwiftPM 編譯 `Package.swift` 時把子行程的 stderr 轉述成 `warning: '<套件>': …`，於是 `module_api.zsh` 的
`grep -qi 'warning:'` 命中。

**為什麼今天才失敗**：建置成功（rc=0）才會走到那個 grep。先前的映像上這個探測怎麼結束的，紀錄裡**沒有**——
T212 通過時不保留 `t212.log`，所以「先前 SwiftPM 建不起空 package、整條 SPM 路徑被略過」是推論，不是量到的；
依據是母專案今天的 commit 寫著 FoundationXML 現在才載得進來。能確定的只有：今天它建得起來，而且那則訊息被轉述了。

> **同日補記：那個推論由母專案的 session 以二進位檔證實了。** `swift-build` 與 `swift-package` 的 DT_NEEDED 有
> `libFoundationXML.so`（對 staged 工具鏈跑 `readelf`），`swiftc`／`swift-frontend` 沒有；`libFoundationXML.so` 需要
> `libxml2.so.2`，而它在 `2777c66` 的 `prebuilt/libxml2.so.2` 之前不存在於任何 guest。所以在今天之前 SwiftPM 在
> guest 裡連啟動都不行，**T212 的 SPM 那一半在 guest 上每一次都被略過，而每一次都回報 PASS。** 這是對方量的，
> 不是這棵樹量的；在舊映像上 `swift build` 應以 `libxml2.so.2: cannot open shared object file` 結束。

**這帶出第二件事，而它是這棵樹自己的**：T212 在 SPM 路徑被略過時回報的是 PASS，`SKIP … the SPM path is
unchecked` 那一行只寫進一個通過後就丟掉的檔案。一條沒有被檢查的路徑，在紀錄上與檢查過的沒有分別。

歸類（母專案問的三選一）：**都不是**。不是 busybox／zsh 的行為，不是唯讀根，也不是 csv2——是「SwiftPM 現在
跑得起來」讓一則早就存在的載入器訊息第一次被一個把它當成警告的檢查讀到。

Fix: `module_api.zsh` 判斷警告時排除 `no version information available` 這一種載入器訊息，並印出一行 NOTE 說
排除了幾行（不靜默）；其他任何 `warning:` 照舊判失敗。T212 在 SPM 路徑被略過時，把那一行 SKIP 帶進套件的輸出。
要不要讓 ncurses 帶符號版本，是映像的事，交給母專案決定。

T212 counted a dynamic-loader line as a compiler warning. The loader has always complained that
buildroot's libncurses carries no symbol versions; SwiftPM relays a child's stderr as
`warning: '<pkg>': …`, and today -- the first image on which SwiftPM can build at all -- the
probe's grep saw it. Not busybox/zsh, not the read-only root, not csv2. Separately, T212 reported
PASS when the SPM path was skipped, with the SKIP line kept only in a discarded log.

## QW. 平行搜尋把超過 64 KiB 的最後一列標頭當成資料（2026-10-12 修正，T318）

最後一列標頭長 70,000 位元組時，單執行緒搜尋回報 `1:1`，平行搜尋卻回報 `2:1`，兩者皆以 0
結束。`runParallelSearch` 從最後一列標頭起點只重讀一次 64 KiB；找不到 LF 時仍用原起點切塊。
修正為使用 `RecordParser` 停止時的精確已讀位移，包含紀錄終止符。T318 比對 LF 與 CRLF 的超長
引號標頭下，單執行緒與平行 JSON 搜尋的完整輸出、首筆資料位址與總筆數，並確認平行路徑確實執行。

Parallel search counted a header longer than 64 KiB as data and shifted record addresses by one.
It now uses the parser's exact consumed position. T318 compares long quoted LF/CRLF headers,
addresses and counts, and verifies that the parallel path ran on multi-core hosts.

## QX. Markdown 就地編輯取代 symlink 而未改到目標（2026-10-12 修正，T320）

對 `link.md`（指向 `target.md`）執行 `-update 1:2 changed -md -t --in-place`，原本會以 0 結束，
把連結替換成一般檔案，而 `target.md` 保持未變。驗證階段已將 `o.output` 解析成目標，Markdown
驅動路徑卻仍寫入 `input`。現在使用已解析的輸出目標；T320 確認連結保留、目標更新，並且
`--backup` 保留目標的原始位元組。

Markdown in-place edits used the input spelling rather than the resolved output and replaced a
symlink while leaving its target unchanged. T320 checks the link, edited target and backup bytes.

## QY. 損毀索引在檢查碼驗證前觸發整數轉換 trap（2026-10-12 修正，T319）

將 sidecar 位移 16 的 stride 八個位元組寫成 `FF`，`--verify-index` 原本以 133 結束：程式在驗證
檢查碼之前先將 `UInt64` 轉成 `Int`。現在先驗證檢查碼，再用可失敗的整數轉換檢查 stride 與
紀錄數；格點數的向上除法也改為不會因加法溢位的形式。T319 涵蓋損毀檢查碼、檢查碼有效但
超出範圍的 stride／紀錄數、正常掃描後備路徑，以及接近 `Int.max` 的合法 stride。

Corrupt stride metadata trapped before checksum validation. Integrity is now checked before
bounded integer conversion, and ceiling division avoids overflow. T319 exercises both damaged
and checksum-valid out-of-range metadata, fallback reads and a large valid stride.

## QZ. 檢視器循序讀取 stdout／stderr 造成雙管線死鎖（2026-10-12 修正，檢視器 T94）

兩個各長 100,000 位元組的重複欄名，讓 csv2 產生約 200 KB 的 JSON 錯誤。直接執行正常以 1
結束，但檢視器先等 stdout EOF 才讀 stderr，子行程在 stderr 填滿後停止，兩邊互相等待。
現在離開 main actor 後，同時讀取兩條管線，再等待子行程。檢視器 T94 使用真實 csv2 驗證大型
錯誤及退出碼，並驗證大型 stdout 仍完整讀取；逾時會明確判失敗。

The viewer drained stdout before stderr and deadlocked on a real csv2 error larger than the pipe.
It now drains both concurrently before waiting. Viewer T94 checks large stderr errors with a
timeout and complete large stdout using the real binary.

---

# v0.1.4 的 Windows／WSL 預演（2026-10-12，`796fdb9b`）
# The Windows / WSL rehearsal for v0.1.4 (2026-10-12, at `796fdb9b`)

WSL：0 FAIL、1 SKIP（T47）。Windows：1 FAIL、16 SKIP，失敗的是 T212（見 RA）。通過的數量刻意不寫
——T69a 會擋下它，而它擋得對：那個數字每加一個案例就過期一次（這一段的第一版就寫了，被 T69a 抓到）。
Windows 的第一次執行不算數：它在 T90 被中斷，因為 scoop 在 17:57 把 zsh 換成
`5.9.999.3-test.20261012v1`，執行中的 shell 被抽走；第二次是在那個新 zsh 上量的。

WSL: 0 FAIL, 1 SKIP. Windows: 1 FAIL (T212, see RA), 16 SKIP. The first Windows run does not
count -- scoop replaced zsh underneath it at 17:57 and it stopped at T90.

## RA. T212 在 Windows 上失敗：SwiftPM 為工具鏈自己的 `WinSDK.swiftmodule` 印出警告（2026-10-12 修正，T212、T212x）

```console
$ ./verifications/module_api.zsh        # rc=1
PASS  the six-file subset builds as a module and a client can use it
FAIL  the SwiftPM module build emitted a warning / SwiftPM module 建置產生了警告
…\Windows.sdk\usr\lib\swift\windows\WinSDK.swiftmodule\x86_64-unknown-windows-msvc.swiftmodule:1:1:
  warning: reference to type 'wchar_t' broken by a context change; 'wchar_t' was expected to be
  in '_Builtin_stddef', but now a candidate is found only in 'SwiftShims'
```

**它與 csv2 的原始碼無關，這是量過的，不是推論：** 一個只有兩行的套件
（`import WinSDK` 加上一個呼叫 `GetCurrentProcessId()` 的函式，`swiftLanguageMode(.v6)`）
以 `swift build` 建置，得到同一則警告（`grep -c 'warning:' build.log` → 2），而它 `Build complete!`、
rc=0。同一個檔案以 `swiftc -swift-version 6 -emit-module` 直接編譯則沒有任何輸出。附註行寫著
「the module 'WinSDK' was built with a Swift language version set to 5.10 while the current
invocation uses 6.4」。所以：只有 SwiftPM 那條路徑、只有在 import WinSDK 時。`module_api.zsh` 的
空套件探測不 import WinSDK，因此探測通過、真正的建置失敗。

**還不知道的：** 這個節點上 T212 先前是否通過過（工具鏈目錄的時間是 2026-10-07 02:01，v0.1.3
的 Windows 封存是同日 03:56 建的；`Swift\Toolchains` 與 `Swift\Platforms` 的父目錄 mtime 是
今天 16:11–16:12，原因不明）。也沒有試過清 module cache。**在這兩件事查清楚之前不要選修法**——
把這則警告加進 `_loader_noise` 那一類的排除名單，與 QV 的排除是同一個動作，而 QV 的排除有
T212w 證明它旁邊的真警告仍被回報；這一則還沒有那樣的證明。

T212 fails on Windows because SwiftPM relays a warning about the toolchain's own
WinSDK.swiftmodule. Measured, not inferred: a two-line package that only imports WinSDK
reproduces it under `swift build`, and plain `swiftc` on the same file is silent. Unknown: whether
T212 ever passed on this node with this toolchain, and whether a stale module cache is involved.
Not fixed; do not pick a fix before those two are answered.

### 那兩件事的答案（同日稍後）

**上面「還不知道的」那一段保留原樣，因為它記的是當時真的不知道；下面是量到的答案。**

**一、它先前通過，是因為先前用的是另一個工具鏈。** 這台機器的 PATH（`reg query HKCU\Environment /v Path`）
仍然把 `Swift\Toolchains\6.3.3+Asserts\usr\bin` 排在 6.4.0 之前，而那個目錄已經不存在：
`Swift\Toolchains`、`Runtimes`、`Platforms` 三個目錄的 mtime 都是 2026-10-12 16:11–16:12，裡面只剩
6.4.0。也就是說直到今天 16:11 為止，這個節點的 `swiftc` 是 6.3.3；6.4.0 自 10-07 起就裝著，但從未被
用到。v0.1.3 的 Windows 封存是 6.3.3 建的（見 RC，那是量到的）。6.3.3 已經不在，所以「6.3.3 不印這則
警告」本身**無法再量**，是從上面這些推出來的。

**二、與 module cache 無關，成因是一個旗標。** 把 `swift build -v` 傳給 swiftc 的旗標逐一加到一行直接
的 `swiftc` 上（每次用全新的 `-module-cache-path`），十九個旗標裡只有一個引出警告：

```console
$ swiftc -swift-version 6 -parse-as-library -emit-module -module-cache-path mc P.swift            # 0 則
$ swiftc -swift-version 6 -parse-as-library -emit-module -module-cache-path mc \
         -index-store-path idx P.swift                                                            # 2 則
$ swift build                          # 警告
$ swift build --disable-index-store    # 0 則
$ swift build -c release               # 0 則
```

`P.swift` 是 `import WinSDK` 加一個呼叫 `GetCurrentProcessId()` 的函式。全新的 cache 照樣重現，所以
清 cache 不會有用。那則警告的附註指出型別「預期在 clang 的 `_Builtin_stddef`、實際在 SDK 的
`SwiftShims`」——是工具鏈在「邊建置邊索引」時解讀它自己預建的 `WinSDK.swiftmodule` 的問題。

### 修法，以及沒有選的那一個

`module_api.zsh` 的 `real_warnings` 現在以確切字句排除這一則，並由 `note_loader_noise` 說出排除了幾行
（這個節點上是 12 行），與 QV 對載入器訊息的處理相同。**沒有選** `--disable-index-store`：它更短，但它
會讓這項檢查不再建置「客戶端 `swift build` 真的會拿到的那種建置」，而且在三個不受影響的平台上也一併
關掉。T212x 以兩種形式的那則訊息加上一則同樣提到 WinSDK 的真警告，斷言被回報的只有後者——所以
「凡是提到 WinSDK 就丟掉」過不了。

Answers. (1) It passed before because this node compiled with Swift 6.3.3 until 16:11 today,
when 6.3.3 was removed and the already-installed 6.4.0 became the only toolchain; 6.3.3 is gone,
so its silence is inferred, not re-measured. (2) Not a cache: of nineteen flags SwiftPM passes,
`-index-store-path` alone produces the warning, with a fresh module cache, in one `swiftc` line.
Fixed by excluding the exact wording and counting it out loud, as QV did; `--disable-index-store`
was rejected because it stops checking the build a client actually gets. T212x proves a real
warning naming WinSDK beside it is still reported.

## RB. `release.zsh` 與 `publish.zsh` 都沒有 `--help` 分支，而前者因此真的打包了一份封存（2026-10-12 修正，T321a–g）

```console
$ ./release.zsh --help
…/dist/csv2-0.1.4-windows-x86_64.tar.zst
6954e746…  *csv2-0.1.4-windows-x86_64.tar.zst
verified: extracted, ran, and read a CSV / 已驗證：解開、執行過，而且讀得了一個 CSV

$ ./publish.zsh --help
no dist/csv2---help-*.tar.zst; each node runs ./release.zsh and the archives are collected here first
```

`release.zsh` 不看引數，所以 `--help` 等於「打包」。當時 `release\csv2.exe` 是
`csv2 0.1.4 (v0.1.4-6-g796fdb9b)`——**不在 tag 上**——於是 `dist/` 裡多了一份名字與正式封存
一模一樣、內容卻來自未打 tag commit 的檔案，而它說「已驗證」，那也是真的。那份封存已刪除。
`publish.zsh` 把 `--help` 當成版本號，報錯結束，沒有動到東西。`install.zsh --help` 是好的。

這是全域 `CLAUDE.md` 記過的同一個形狀（`test_P6.zsh --help` 落進啟動器、卡了五分鐘）：
一個想看一頁說明的人，付出的是一次真的執行。

Neither script has a `--help` branch. `release.zsh` ignores its arguments, so `--help` packaged an
archive from an untagged build under the release name and called it verified; that archive was
deleted. `publish.zsh` took `--help` as a version and stopped without touching anything.

**修正：** 兩支腳本都在做任何事之前回答 `-h`／`--help`（印出自己的檔頭）。`release.zsh` 對任何其他
引數以 2 拒絕，而不是忽略；`publish.zsh` 對「版本位置上的選項」以 2 拒絕。T321 從一份**複本**執行
它們，那個目錄沒有 `release/` 也沒有 `dist/`——help 分支若再消失，複本無物可打包而失敗，不會讓套件
每跑一次就往真正的 `dist/` 寫一份封存。

Fixed: both answer `-h`/`--help` before anything else; `release.zsh` refuses any other argument
with 2, `publish.zsh` refuses an option in the version's place. T321 runs copies in a directory
with nothing to package, so a regression fails instead of writing into the real dist/.

## RC. Windows 的封存只有 `csv2.exe`，而它需要「建置它的那一版」Swift runtime——少了就靜默地起不來（2026-10-12 發現；2026-10-14 決定：寫進文件，行為不變）

```console
$ csv2 --version ; echo rc=$?            # scoop 安裝的 0.1.3，從 bash 與 zsh
rc=127                                   # 沒有任何輸出

> csv2.exe --version & echo rc=!errorlevel!        # cmd /v:on
rc=-1073741511                           # 0xC0000139，STATUS_ENTRYPOINT_NOT_FOUND

$ zstd -dc dist/csv2-0.1.3-windows-x86_64.tar.zst | tar -tf -
csv2-0.1.3-windows-x86_64/csv2.exe
csv2-0.1.3-windows-x86_64/LICENSE
csv2-0.1.3-windows-x86_64/README.md
csv2-0.1.3-windows-x86_64/README.zh-TW.md
```

`csv2.exe` 動態連結 `swiftCore.dll`、`Foundation.dll` 等十餘個 DLL（`objdump -p … | grep 'DLL Name'`），
而它們由 PATH 上的 Swift runtime 提供。今天 16:11 這台機器的 Swift 6.3.3 被移除、只剩 6.4.0，
於是 6.3.3 建的 0.1.3（以及 10-08 建的 `release\csv2.exe`）在 6.4.0 的 DLL 上找不到進入點；
同一棵樹用 6.4.0 重建後 `--version` 正常。**沒有任何訊息**：shell 只看到 127，而那讀起來像
「找不到指令」。

**這不只是這台機器的事：** 封存不帶 runtime，`scoop/csv2.json` 沒有 `depends`，README 也沒有說
Windows 需要安裝 Swift runtime、更沒有說需要哪一版。一台沒裝 Swift 的 Windows 上 `scoop install csv2`
會成功，而 `csv2` 起不來。（「沒裝 Swift 的機器」這一半**沒有量過**——這個節點一直裝著 Swift；
量到的是「版本不符」那一半。）

待決定的修法，各有代價，沒有選：把 runtime DLL 一起打包（封存變大，且要確認再散布條款）；
在 scoop manifest 與 README 寫明所需的 runtime 版本；或靜態連結（Windows 上 Foundation 的靜態
連結是否可行，沒有試過）。在 0.1.4 發布之前，這台機器上已安裝的 0.1.3 會一直是壞的。

The Windows archive ships csv2.exe alone, dynamically linked against the Swift runtime of the
version that built it. With 6.3.3 removed today the installed 0.1.3 exits 0xC0000139 with no
output (127 from a shell). Nothing in the archive, the scoop manifest or the README states the
dependency. Measured: the version-mismatch half. Not measured: a machine with no Swift at all.
Not fixed -- bundling the DLLs, declaring the dependency, or static linking is a decision.

**2026-10-14，使用者的決定：寫進文件，照常發布。** 兩份 README 的「Install a release」在 Scoop 段落之後
說明了所需的 runtime 版本、版本不符時的症狀與 `where swiftCore.dll` 這個檢查；`scoop/csv2.json` 的
`notes` 帶著同一個要求，安裝時會顯示。**行為沒有變**：版本不符時 csv2 仍然什麼都不說就結束——那發生在
載入器裡，csv2 自己的任何一行程式都還沒執行，所以它無法替自己報錯。沒有斷言編號，因為沒有東西可斷言：
這是一段文件，而文件裡寫的版本（6.4.0）在下一次換工具鏈建置時會過期，**屆時要一起改**。打包 DLL 與
靜態連結都沒有試過，仍然是日後可以做的事。

Decided 2026-10-14: document it and ship as usual. Both READMEs and the scoop notes now state
the required runtime version, the symptom and the check. Behaviour is unchanged, and cannot be
changed from inside csv2 -- the loader fails before any of its code runs. The version named in
the docs (6.4.0) goes stale the next time the build toolchain changes and must be edited then.

### RC 的複測，以及一個差點推翻它的觀察（2026-10-14）

2026-10-14 `csv2 --version` 在這台機器上印出了 `csv2 0.1.3 (v0.1.3 / fa2e792)`，而 runtime 仍然只有 6.4.0。
那讀起來像 RC 整條不成立。**不是**：scoop 目錄裡的那個檔案被換過了。

```console
$ ls -la --time-style=long-iso ~/scoop/apps/csv2/current/csv2.exe
-rwxr-xr-x … 676352 2026-10-12 20:52 csv2.exe        # 10-12 稍早是 678400 位元組、10-07 03:56
$ sha256sum ~/scoop/apps/csv2/current/csv2.exe
bfd68a06…
$ zstd -dc dist/csv2-0.1.3-windows-x86_64.tar.zst | tar -xOf - csv2-0.1.3-windows-x86_64/csv2.exe | sha256sum
34a9b6dc…                                             # 已發布的那一份，不是同一個檔案
```

把**已發布**的那一份從封存解出來、以明確路徑執行：bash 下 `rc=127`、沒有輸出；`cmd /v:on` 下
`.\csv2.exe --version` 得到 `rc=-1073741511`（`0xC0000139`）。所以 RC 原樣成立，而今天能跑的是一份
10-12 20:52 被放進 scoop 目錄、同樣回報 `v0.1.3 / fa2e792` 的另一個建置——不是這個 session 放的，
是誰放的沒有查到。**scoop 不知道這件事**：`scoop-manifest.json` 仍記著原本的 hash。

值得記下的是那個差點發生的錯誤：「它現在跑得起來」加上「runtime 沒變」，足以讓人把 RC 與 README 裡
那段說明一起撤掉；而兩者都沒有錯，錯的是「那還是同一個檔案」這個沒有被問的前提。**同一個版本字串
不等於同一個執行檔**——這是 NN，第二次。

RC re-measured. The installed csv2 ran on 2026-10-14 with only the 6.4.0 runtime present, which
looked like a refutation; it was not. The file in scoop's directory had been replaced on 10-12
20:52 (different size, different sha256, same version string, not by this session). The PUBLISHED
0.1.3 binary, extracted from its archive, still exits 0xC0000139. Same version string, different
executable: NN again.

## RD. scoop 的 notes 說「需要 Swift 6.4.0」，而那份 manifest 下載的仍是 6.3.3 建的 0.1.3（2026-10-14 修正；使用者的審查回報，我在寫 RC 文件時造成）

`scoop/csv2.json` 在 `a1bf7f98` 上：

```console
$ grep -n '"version"\|needs Swift\|releases/download' scoop/csv2.json
    "version": "0.1.3",
        "install: v0.1.4 needs Swift 6.4.0 (Runtimes\\6.4.0\\usr\\bin on PATH, from the",
            "url": "https://github.com/raliclo/csv2/releases/download/v0.1.3/csv2-0.1.3-windows-x86_64.tar.zst",
```

那份 manifest 是從 `develop` 直接被安裝的（README 教的就是那個網址），而 `publish.zsh` 要到發布時才把版本
改成 0.1.4。在那之前照著 notes 裝 6.4.0 的人，拿到的是需要 6.3.3 的 0.1.3——RC 記的那個靜默失敗，由一則
為了避免它而寫的說明引過去。**這是 CN 那個形狀的又一次**：我加了一句對「下一版」為真的話，放在一個描述
「現在這一版」的檔案裡。

（0.1.3 是 6.3.3 建的，這一點是推論：它在 6.4.0 的 runtime 上找不到進入點，而這個節點的 PATH 把 6.3.3
排在前面直到它被移除。6.3.3 已不在，無法直接量。）

The scoop notes said v0.1.4 needs Swift 6.4.0 while the manifest, installed straight from
develop, still downloads the 0.1.3 built with 6.3.3 -- until publish.zsh rewrites the version.
A reader following the note installs the wrong runtime for what they get. Introduced by the RC
documentation; reported by the user's review.

**修正：** notes 不再只說「下一版」需要什麼，而是把兩個版本各自需要的 runtime 並列，並叫讀者先看
這份 manifest 裝的是哪一版——於是這段話在 `publish.zsh` 把版本改成 0.1.4 之前與之後都為真。兩份
README 補上同一件事：runtime 跟著那一版 release 走，`csv2 --version` 回報 0.1.3 時裝 6.4.0 是錯的解法。
沒有斷言：`publish.zsh` 刻意不改寫 notes（T308），所以沒有機制能讓它自動跟上，**下一次換工具鏈時
要手動加一行**。

Fixed by listing the runtime each version needs and telling the reader to look at which version
the manifest installs, so the note is true both before and after publish.zsh rewrites the
version. No assertion: publish.zsh deliberately leaves notes alone, so a line must be added by
hand when the toolchain next changes.

## RE. `VERSION=…` 環境變數讓 `release.zsh` 用任意版本號為封存命名，而且照樣說「已驗證」（2026-10-14 修正，T322a–f；使用者的審查回報）

```console
$ ./release/csv2.exe --version
csv2 0.1.4 (v0.1.4 / a1bf7f98)
$ VERSION=9.9.9 ./release.zsh ; echo rc=$?
…/dist/csv2-9.9.9-windows-x86_64.tar.zst
dd2ff6ee…  *csv2-9.9.9-windows-x86_64.tar.zst
verified: extracted, ran, and read a CSV / 已驗證：解開、執行過，而且讀得了一個 CSV
rc=0
```

`release.zsh` 寫的是 `VERSION=${VERSION:-}`，然後 `if [[ -z $VERSION ]]` 才去問執行檔：環境裡只要有一個
`VERSION`，那段「從執行檔讀版本、並要求它長得像版本號」的程式就整段被跳過。後面三道拒絕比對的是
build id（commit），沒有一道比對版本號，所以它們全部成立。那份 9.9.9 封存已刪除。

**這就是 QI，從另一扇門回來。** QI 是「版本來自一個寫死的常數」，修法把常數換成「空的預設值」，而
`${VERSION:-}` 的另一半——「如果環境裡已經有了就用它」——原封不動留著。T304a 檢查的是「沒有版本
字面值被指派給 VERSION」，那句話到今天都為真。`VERSION` 又是一個再普通不過的環境變數名稱，CI 與
許多建置腳本都會 export 它。

`VERSION` in the environment names the archive and skips the check that reads the version from
the binary; the three later refusals compare the build id, never the version, so all hold and the
run says "verified". This is QI through another door: QI replaced a constant with an empty default
and left the "use the environment's value" half of `${VERSION:-}` in place. T304a still passes.

**修正：** 每一次都去問執行檔。環境裡的 `VERSION` 若與執行檔相符就沒事；不相符則以 1 拒絕並指出兩個值，
而不是靜默覆蓋——設定它的人預期的是一個這次執行不會產生的東西。T322 用一個回報 1.2.3 的假執行檔，
從複本執行：不符的被拒且沒有寫入任何東西，相符的與沒設的都通過版本檢查。

Fixed: the binary is asked every time; a VERSION that agrees is harmless and one that disagrees
is refused with both values named. T322 runs a copy beside a stub reporting 1.2.3.

## RF. `install.zsh` 在一台沒有 Homebrew 的 Linux 上，說「這不是 Homebrew 安裝」並教人別用 `brew uninstall`（2026-10-14 發現；2026-10-22 修正，T328a–c）

在 WSL 上以 root 把 0.1.4 裝進 `/usr/local/bin`（`install.zsh --no-rc --dir /usr/local/bin`）時，輸出裡有：

```console
NOTE: this is NOT a Homebrew install / 注意：這不是 Homebrew 安裝
  brew list      will not show it / 不會列出它
  brew upgrade   will never update it / 不會更新它
  brew doctor    will report it as an unbrewed file / 會回報它是 unbrewed 檔案
  …
```

那台機器沒有 `brew`。條件是 `[[ $DEST_DIR == */homebrew/bin || $DEST_DIR == /usr/local/bin || … ]]`——
`/usr/local/bin` 只在 Intel macOS 上是 Homebrew 的 prefix，條件卻不看平台、也不看 `brew` 存不存在。
安裝本身正確（`verified: a fresh bash runs /usr/local/bin/csv2`）；錯的是那段說明，它對一個不存在的
套件管理員發出警告。與 CN 同一族：一句只在某些機器上為真的話，被印在所有機器上。修法大概是加上
`command -v brew` 的條件，**還沒做**，記在這裡等決定。

On WSL, installing into /usr/local/bin printed the "NOT a Homebrew install" note on a machine with
no brew: /usr/local/bin is Homebrew's prefix only on Intel macOS, and the condition checks
neither the platform nor whether brew exists. The install itself was correct. Not fixed.

### 修正（2026-10-22）

`/usr/local/bin` 那個情況改成問 brew：`command -v brew` 找得到、而且 `brew --prefix` 回報 `/usr/local` 時才印。
`*/homebrew/bin` 與 `*/linuxbrew/*/bin` 兩個名字只有 Homebrew 會用，維持原樣。這同時修掉了一個記錄時沒寫到的情況：
**Apple silicon** 上 brew 的 prefix 是 `/opt/homebrew`，`/usr/local/bin` 在那裡也只是普通目錄，舊的條件一樣會印。

T328 用三種 PATH：一個回報 `/usr/local` 的假 brew（說明是對的，T328a）、一個回報 `/opt/homebrew` 的（T328b），
以及一條拿掉所有含 brew 項目的 PATH（T328c）——這台機器上有真的 brew，不拿掉就測不到「沒有 brew」。
舊的 `install.zsh` 在 T328b、T328c 失敗，新的三項全過。

Fixed: the /usr/local/bin case now asks brew, and prints the note only when `brew --prefix` says
/usr/local. That also covers a case the record did not mention: on Apple silicon the prefix is
/opt/homebrew and the old condition printed the note there too. T328b and T328c fail on the old
install.zsh.

## RG. Markdown 就地編輯，兩張表之間沒有空白行時，刪掉第一張之後的一切（2026-10-22 發現並修正，T325a–e；使用者的審查回報，P1）

重現於 `csv2 0.1.4 (v0.1.4 / 95e1d719)`（已發布、已安裝的那一份）與 `csv2 0.1.4 (v0.1.4-6-gcf413318)`（develop），兩者相同：

```console
$ print -rl -- '| a | b |' '|---|---|' '| 1 | 2 |' '| x | y |' '|---|---|' '| 3 | 4 |' > two.md
$ csv2 -r --md-table 2 -i two.md
3,4                                   ← 讀取器分得出兩張表
$ csv2 -update 1:b 9 -md -t --md-table 1 -i two.md --in-place; echo rc=$?
rc=0
$ cat two.md
| a | b |
|---|---|
|1|9|
$ csv2 -r --md-table 2 -i two.md
csv2: --md-table 2: two.md has 1 table(s)
```

第二張表的標頭、分隔列與資料全部消失，退出碼 0。審查說「第二張表消失」；實際上被刪的是第一張表
**之後的一切**，直到第一個空白行或非表格行。

成因：同一件事寫了兩份。`MarkdownIn.translate`（`Markdown.swift`）找表時，遇到分隔列就知道「它上面那一行是
另一張表的標頭」——這條規則本身就是為了「兩張表被讀成一張」那個缺陷加的。`runMarkdownEdit` 的替換範圍
（`Run.swift`）是**另一份獨立的掃描**，只看「這一行是否以 `|` 開頭」，沒有那條規則。讀取器對、寫回器錯，
而寫回器決定哪些位元組被刪掉。

修法：把「一張表在哪一行結束」抽成一個函式，讀取器與替換範圍都呼叫它；不在 `Run.swift` 補第二份規則，
因為兩份規則正是這次的成因。

Markdown in-place editing deleted everything after the edited table when two tables were not
separated by a blank line. The reader already knew a separator means the line above it is the
next table's header; the replacement range in Run.swift was a second, independent scan that
only checked for a leading `|`. Exit 0. Reproduced on the released 0.1.4 and on develop. Fix:
one function decides where a table ends, and both callers use it.

## RH. 過長的 A1 欄位字母讓位址解析整數溢位而崩潰（2026-10-22 發現並修正，T326a–d；使用者的審查回報，P2）

重現於 `csv2 0.1.4 (v0.1.4 / 95e1d719)` 與 `csv2 0.1.4 (v0.1.4-6-gcf413318)`：

```console
$ print -rl -- k,v a,1 > a.csv
$ csv2 -get '1:1 [ZZZZZZZZZZZZZZ2]' -i a.csv; echo rc=$?
rc=133                                ← macOS arm64 上是 SIGTRAP；審查在另一個平台看到 132
$ csv2 -get '1:1 [ZZZZ2]' -i a.csv; echo rc=$?
csv2: -get: the address names column 1 and  [ZZZZ2] says column ZZZZ; they cannot both be right
rc=1                                  ← 短一點的字母正常拒絕
```

`a1ColumnNumber`（`main.swift`）做 `n = n * 26 + …`，沒有溢位檢查；14 個 Z 超過 `Int.max`，Swift 的算術溢位
是陷阱，行程直接死掉，什麼都沒印。修法：溢位時回報參數錯誤並以非零結束，與其他壞位址一樣。

Too many A1 column letters overflowed `n * 26` in a1ColumnNumber and trapped (rc 133 here, 132
in the review), with no message. Fix: refuse it as a malformed address.

### RH 修正時多找到的一件事

只擋住溢位還不夠：`a1ColumnNumber` 回傳 nil 之後，`[ZZ…Z2]` 不再被認作位址裝飾，於是被當成欄名去查，
訊息成了 `no column named "1 [ZZZZZZZZZZZZZZ2]"`。同樣是溢位、但溢位的是列號的 `[A99999999999999999999999]`
早就得到正確的說法（「is an address as --physical or --a1 prints it」），因為 `strippedLocation` 認得
「**一個**字母接數字」——兩個字母以上它就認不得。改成「字母接數字」後，兩種溢位走同一條拒絕（T326b）。

Stopping the overflow was not enough: with a1ColumnNumber returning nil, `[ZZ…Z2]` was no longer
recognized as a decoration and was looked up as a column name. strippedLocation only knew ONE
letter followed by digits; it now takes letters then digits, so both overflows get the same
refusal.

## RI. 平行搜尋在「標頭含引號內換行」時，回報的實體行號少了標頭多出的行數（2026-10-22 發現並修正，T327a–c；使用者的審查回報，P2）

重現於 `csv2 0.1.4 (v0.1.4 / 95e1d719)` 與 `csv2 0.1.4 (v0.1.4-6-gcf413318)`：

```console
$ printf '"a\nb\nc",v\nx,hit\ny,hit\n' > h.csv
$ csv2 --build-index -i h.csv
$ CSV2_PARALLEL_MIN_BYTES=1 csv2 -contains hit --json -i h.csv
{"record":1,"field":2,"header_en":"v","value":"hit","line":2}
{"record":2,"field":2,"header_en":"v","value":"hit","line":3}
$ CSV2_PARALLEL_MIN_BYTES=999999999 csv2 -contains hit --json -i h.csv
{"record":1,"field":2,"header_en":"v","value":"hit","line":4}
{"record":2,"field":2,"header_en":"v","value":"hit","line":5}
```

單執行緒正確（標頭佔第 1–3 行，`x,hit` 在第 4 行）；平行路徑少了 2。審查的例子標頭只有一個換行，所以差 1
（2、3 對 3、4）。

成因：`runParallelSearch`（`Parallel.swift`）把每個區塊的起始行號算成 `span.firstRecord + headerRows`，
也就是假設「標頭每一列恰好一行」。平行路徑的前提「每筆紀錄一行」由索引的 `noEmbeddedNewlines` 證明，
而它說的是**資料**；標頭不在那個證明裡。紀錄號是對的，只有行號錯——正是「在錯誤的位址回報正確的儲存格」
那一類，`planChunks` 上方的註解警告的就是它。修法：數標頭位元組裡的換行，以它取代 `headerRows` 作為行號的基底。

Parallel search assumed each header row is one physical line, so a header with quoted newlines
shifted every reported `line` back by the extra lines; record numbers were right. The index's
one-record-per-line proof covers data, not the header. Fix: count the line feeds in the header
bytes and use that as the line base.

## RJ. Linux 建置把工具鏈的**絕對路徑**寫進 RPATH，換工具鏈後執行檔就跑不起來（2026-10-22 發現；同日決定正式的 Linux 建置一律靜態，T329a–c）

**2026-11-04：底下的 glibc 加 `-static-stdlib` 已由 musl 全靜態取代**（使用者決定，見 plan.md「Linux 建置：musl」）。
RJ 本身仍然成立：產物不帶 RPATH、不依賴工具鏈，現在連 glibc 也不依賴。T329 改為 a–d。

guest 從 Swift 6.3.3 換成 6.4.0、移除 6.3.3 之後，已發布的 `csv2-0.1.5-linux-aarch64` 在 guest 裡無法執行：

```console
$ readelf -d csv2 | grep RPATH        # csv2 0.1.5 (v0.1.5 / 695d5bd5)，已發布的那份
 (RPATH)  Library rpath: [/workspace/opt/swift-6.3.3-RELEASE-ubuntu24.04-aarch64/usr/lib/swift/linux]
```

swiftc 在 Linux 上預設加 RPATH，而且把 `/workspace/opt/swift` 這個 symlink **解開**成帶版本號的真實路徑——在 6.4.0
上重建，得到的是 `…/swift-6.4.0-RELEASE-…/usr/lib/swift/linux`，下次換工具鏈時會用同樣的方式壞掉。改 RPATH 解決不了：
Swift 在 Linux 上沒有 ABI 穩定性保證，讓 6.3.3 建的執行檔去載入 6.4.0 的 runtime，最好的情況是載入失敗，最壞的是跑起來、
結果是錯的。

`-static-stdlib` 解決它（WSL 6.4.1 與 guest 6.4.0 上實測）：

| | 動態（現行） | `-static-stdlib` |
|---|---|---|
| Swift／Foundation 依賴 | 15 個 | 0 個（只剩 libc、libm、libstdc++、libgcc_s） |
| RPATH | 帶版本號的絕對路徑 | 沒有 |
| `env -i` 下執行 | — | ✅ |
| 大小 | 約 1 MB | 57–59 MB（strip 後；37 MB 是 FoundationInternationalization 的 ICU 資料） |
| guest 套件 | 1490/0/5 | 1490/0/5 |

**這次的處理（使用者決定）**：不出新版，在已發布的 v0.1.5 補上傳 `csv2-0.1.5-linux-aarch64-static.tar.zst`（sha256
`1a3d3ce1…`，guest、本機、公開 URL 三處相同），原本那份不動，release notes 加一段說明。guest 的 prebuilt 改取自它。
Homebrew 的 Linux arm64 項目仍指向原版。

**決定（使用者，2026-10-22）**：正式的 Linux 建置一律靜態。`compile_csv2.zsh` 的 Linux 分支與 `compile_csv2_linux.zsh`
都加 `-static-stdlib`，`-O` 建置在連結後 strip（WSL 6.4.1 實測：未 strip 71674008 bytes，strip 後 58678560），
所以測試跑的就是要封存的那一份。`--debug` 不 strip，留給要看符號的人。

WSL 那台的 RUNPATH 是 `/usr/local/swift/usr/lib/swift/linux`，不帶版本號，所以 6.4 → 6.4.1 時沒有出事；但那是
那台機器的安裝方式碰巧對了，不是建置保證的。下一次不相容的 Swift 更新會在那裡用同樣的方式壞掉。

T329（只在 Linux 上執行）用 `readelf -d` 讀受測的執行檔：沒有 RPATH／RUNPATH（T329a）、沒有任何 libswift*、
libFoundation*、libdispatch、libBlocksRuntime 依賴（T329b），並在 `env -i` 下執行（T329c）。舊的動態建置在
T329a、T329b 失敗。

仍未做：評估只 `import FoundationEssentials` 能不能拿掉那 37 MB 的 ICU。macOS 不受影響（runtime 在系統裡）；
Windows 的對應問題是 RC，做法會是把 runtime DLL 一起打包。

Decided the same day: every regular Linux build is static. Both Linux build paths pass
`-static-stdlib` and an `-O` build is stripped right after linking, so the suite runs the binary
that gets archived. WSL's unversioned RUNPATH survived 6.4 -> 6.4.1 by how that machine installed
Swift, not by anything the build guarantees. T329 (Linux only) pins it.

The Linux build writes the toolchain's absolute, version-numbered path into RPATH (swiftc
resolves the /workspace/opt/swift symlink), so the published 0.1.5 aarch64 binary stopped running
when the guest moved from Swift 6.3.3 to 6.4.0. Changing RPATH cannot fix this: Swift has no ABI
stability on Linux. `-static-stdlib` does -- no Swift dependency, no RPATH, same suite result --
at 57 MB instead of 1 MB. For now a static aarch64 asset was added to v0.1.5 and the guest's
prebuilt takes it. The regular Linux builds went static the same day; see above.

## RK. 沒有結尾換行的檔案，經 csv2 寫出後被補上一個，而 README 沒有說（2026-10-22 回報；同日決定：是缺陷，不補）

使用者回報：`--in-place` 更新時，原本沒有結尾換行的檔案會被加上一個。實測（`csv2 0.1.5 (v0.1.5 / 695d5bd5)`，
Homebrew 安裝的那一份）：

```console
$ printf 'a,b\n1,2' > t.csv
$ csv2 -update 1:2 X -i t.csv --in-place; echo $?
0
$ od -c t.csv
0000000    a   ,   b  \n   1   ,   X  \n
$ printf 'x\ny' > t.txt
$ csv2 -update 2:1 Z -i t.txt --in-place; od -c t.txt
0000000    x  \n   Z  \n
$ printf 'x\ny' > u.txt
$ csv2 -r -t -i u.txt -o u2.txt; od -c u2.txt         # 沒有任何編輯，只是讀進來再寫出去
0000000    x  \n   y  \n
$ printf 'a,b\n1,2' | csv2 -r -t -i - | od -c          # stdout 也一樣
0000000    a   ,   b  \n   1   ,   2  \n
```

**這不是 `--in-place` 專屬的**：每一條寫出路徑都把每一筆紀錄以 LF 結束，`-o` 與 stdout 也是。它來自
計畫裡兩個已定的決定——「輸出的紀錄分隔符永遠是 `\n`」，以及「`.csv` 缺少結尾換行時補上 LF」（後者原本是
為了追加，否則新紀錄會黏在最後一筆的尾巴上）。同一條規則也讓 CRLF 變成 LF，那一項 README 有寫（OT）。

**缺陷是文件**：`plan/plan.md` 第 5 條說「兩個代價，兩個都在 README 裡」——CRLF 變 LF，以及結尾少一個換行
的檔案會被補上一個。README 只寫了前者。`grep -ci 'final newline' README.md` 是 0，中文版也沒有對應的句子。
使用者因此把一個已定的政策當成了程式缺陷，而那正是 OT 對 CRLF 記錄過的同一種落差。

**決定（使用者，2026-10-22）**：這是缺陷。結尾既沒有 LF 也沒有 CRLF 的檔案，編輯之後也不該多出一個；CRLF
照舊變成 LF。兩者的差別在於：CRLF → LF 是「把一個行尾換成另一個」，而補上結尾換行是「憑空多出一個行尾」。

修法：編輯路徑（`-update`、`-insert`、`-delete`、`-append` 等，寫到 `--in-place`、`-o` 或 `-so` 都算）的輸出，
結尾有沒有換行跟著輸入走。解析器記下「最後一筆紀錄是在檔案結束時才結束的」，寫出端把每一筆紀錄的 LF 延到下一筆
寫出時才補，最後一筆的則看輸入。`.csv2` 不受影響：它缺少結尾換行本來就會被當成撕裂的寫入而拒絕。

**`-append` 是例外，照舊**：它加上的紀錄是新的、由 csv2 寫出，和 csv2 寫出的每一筆一樣帶著行尾；原本缺的那個
換行則成為舊的最後一筆與新紀錄之間的分隔。這是第 73 回合定的（T202b：最後一筆被切斷的 CRLF 檔案，追加的紀錄
以 CRLF 結尾）。我一度把 `-append` 也改成不補，T202b 抓到了，於是撤回。單獨的 `-append`（快速路徑）與和其他
編輯一起的 `-append`（一般路徑）寫出相同的位元組（T330e、T330f）。

**Markdown 就地編輯是同一個缺陷的另一處，而且多一項**：它先丟掉文件結尾所有的空行，再固定補一個 `\n`。
實測（同一個 0.1.5）：

```console
$ printf '| a | b |\n|---|---|\n| 1 | 2 |\n\ntext' > m2.md
$ csv2 -update 1:2 X -i m2.md -md -t --md-table 1 --in-place; od -c m2.md | tail -2
0000020    -   -   |  \n   |   1   |   X   |  \n  \n   t   e   x   t  \n
```

表格後面那行沒被動到的 `text` 多了一個換行；以空行結尾的文件則失去那些空行。修法是「怎麼拆開就怎麼接回去」，
只替換表格那幾行（T330h–j）。

**我先前的判讀是錯的**：我依計畫把它歸為「已定的政策，缺的只是文件」，並且一度寫好了 README 的說明句。計畫裡
那條「`.csv` 缺少結尾換行時補上 LF」是為了**追加**而定的，它被擴大解讀成了「每一次寫出都補」。

Reported: an in-place update adds a final newline to a file that had none. Measured on the
Homebrew 0.1.5 build: it is not specific to `--in-place` -- `-o` and stdout do it too, because
every record is written LF-terminated by decided policy, the same rule that turns CRLF into LF.
The defect is documentation: plan.md says both costs are in the README, and only the CRLF one
is. Decided the same day: it is a defect. An edit's output now ends the way its input
did; CRLF still becomes LF. The plan's "add an LF to a .csv that lacks one" was decided for
appending and had been read as "on every write".

## RL. 單欄檔案沒有結尾換行時，被改成空值的最後一筆紀錄消失（2026-10-29 回報；RK 引入的退化，v0.1.6；同日修正，T331a–f）

使用者回報：原始檔沒有結尾換行時，最後一筆空紀錄會不見。實測（`csv2 0.1.6 (v0.1.6 / bc3d5024)`，Homebrew
安裝的那一份），單欄檔案、最後一筆被 `-update` 改成空字串：

```console
$ printf 'a\nx' > u.csv; csv2 -count -i u.csv
1
$ csv2 -update 1:1 '' -i u.csv --in-place; echo $?; xxd -p u.csv; csv2 -count -i u.csv
0
610a
0
$ printf 'a\ny\nx' > v.csv
$ csv2 -update 2:1 '' -i v.csv -so | xxd -p                # -so 也一樣
610a790a
$ printf 'a\r\nx' > w.csv
$ csv2 -update 1:1 '' -i w.csv --in-place; xxd -p w.csv   # CRLF 也一樣
610a
```

紀錄從 1 筆變成 0 筆、從 2 筆變成 1 筆，rc 0，什麼都沒印。同樣的三個指令在
`csv2 0.1.5 (v0.1.5 / 695d5bd5)`（dist/ 裡的發布封存）寫出 `610a0a`、`610a0a`、`610a790a0a`，筆數不變。

**原因**：單欄的空紀錄編碼成零個位元組，它**只靠**那個結束它的換行而存在。RK 讓最後一筆紀錄的 LF 跟著輸入
（輸入沒有結尾換行，輸出也不寫），於是那一筆什麼都沒有寫出來。RK 的測試（T330a–j）沒有一個案例的最後一筆是空的。
多欄的空紀錄（`,`）與引號空字串（`""`）都有位元組，不受影響，實測保留下來了。

**修法**：最後一筆紀錄編碼之後若一個位元組都沒有，它的 LF 照寫——那個換行就是這筆紀錄本身，不是「憑空多出的
行尾」。否決的另一個做法：把它寫成 `""`。那樣保住了「沒有結尾換行」，但改寫了一個 csv2 沒被要求改的欄位編碼，
而且與 0.1.5 寫出的位元組不同。

Reported: when the source has no final newline, an empty last record disappears. Measured on
0.1.6: in a one-column file, `-update` of the last record to '' writes nothing for it -- 1
record becomes 0, rc 0, silent; `-so` and CRLF input too. 0.1.5 wrote `a\n\n` and kept it. A
one-column empty record is zero bytes and exists only through the newline that ends it, and RK
withholds the last record's LF when the input had none. Fix: if the last record encodes to no
bytes, its LF is written; that newline is the record, not an invented line ending. Rejected:
writing `""`, which keeps the missing newline but rewrites a field encoding nobody asked to change.

**測試**：T331a–e 釘住空的最後一筆（單欄、CRLF、stdout、修改後的筆數、lines 檔）；T331f 釘住另一個方向——有自己
位元組的最後一筆仍不補結尾換行，確認修正沒有過頭。負控組：同一組指令在 Homebrew 的 0.1.6 上，a–e 五項失敗、f 通過。

---

# 2026-10-29 全面程式碼審查的發現（RM–SB）

以下 15 項來自兩個審查 agent 對 `src/` 的唯讀審查，每一項都在記錄前由主 session 親手重現。執行檔是
`csv2 0.1.6 (v0.1.6-4-g5af6b9d3-dirty)`——程式碼與 5af6b9d 相同（之後的 d9e4290..45bad1e 只改註解與文件）。
除 RO 外都與 RK/RL 無關；0.1.5 也有的會註明。各項的狀態寫在它的標題上。 `n.csv` = `printf 'h\n1\n2\n3\n4\n5\n'`。

The fifteen findings below came from a read-only review of src/ and were each reproduced by hand
before being written down. None is fixed yet.

## RM. `-delete a,` 與 `-delete ,b` 只刪一筆，不是一個範圍（rc 0；0.1.5 亦同）（2026-10-29 修正，T335a–d）

```console
$ csv2 -delete 2, -i n.csv -so | tr '\n' ' '      → h 1 3 4 5
$ csv2 -delete ,3 -i n.csv -so | tr '\n' ' '      → h 1 2 4 5
$ csv2 -delete 2,,4 -i n.csv -so | tr '\n' ' '    → h 1 5
$ csv2 -mid 2,,4 -i n.csv                          → csv2: -mid takes a,b (either side may be empty)
```

README 說 `-delete a,b` 與 `-mid a,b` 讀法相同，而 `-mid 4,` 是「4 到結尾」。原因：`src/main.swift` 以
`split(separator: ",")` 切，空的一段被丟掉。應該：與 `-mid` 同樣切法；開放端要嘛照 `-mid` 的意思支援，要嘛拒絕；`2,,4` 拒絕。

## RN. lines 檔的 `-update` 值裡有換行時，安靜地多出紀錄（rc 0；0.1.5 亦同）（2026-10-29 修正，T336a–d）

```console
$ printf 'x\ny' > ln.txt
$ csv2 -update 2:1 "$(printf 'a\nb')" -i ln.txt --in-place; echo $?; csv2 -count -i ln.txt
0
3
$ csv2 -insert 1 "$(printf 'p\nq')" -i ln4.txt -so
csv2: -insert 1: the value spans more than one record
```

`-insert`／`-append` 會拒絕，`-update` 不會。另見審查回報：`--value-file` 內容為 `a\r` 時寫出一個 csv2 自己隨後拒讀的檔案。
應該：`.lines` 的 `-update`（含 `-update-where`、`--value-file`、`--value-stdin`）以與 `-insert` 相同的訊息拒絕。

## RO. 從 stdin 編輯 `.csv2` 時寫出一個被自己判定為撕裂寫入的 `.csv2`（RK 引入的退化）（2026-10-29 修正：stdin 上撕裂的 `.csv2` 與檔案一樣被拒絕，T333a–d）

```console
$ printf 'a,b\n甲,乙\n1,2' | csv2 -update 1:1 Q -si --headers 2 -o o.csv2; echo $?
0
$ tail -c 3 o.csv2 | xxd -p
512c32
$ csv2 -r -i o.csv2
csv2: o.csv2 does not end with a newline; in .csv2 that means the last record is incomplete (a torn append). Pass --truncate-partial to drop it ...
```

0.1.5 寫出的檔案以 LF 結尾。原因：撕裂檢查只在 `-i` 時跑，`-si` 不跑，於是 RK 把沒有結尾換行的輸入當成「保留沒有結尾換行」。
應該：`.csv2` 的輸出一律以 LF 結尾；並讓 `-si` 讀 `.csv2` 時也做撕裂檢查。

## RP. 刪掉沒有結尾換行的最後一筆時，前一筆（沒被編輯）失去它的 LF——待決定（2026-10-29 使用者決定保留前一筆的 LF，同日修正，T334a–d）

```console
$ printf 'h,k\n1,a\n2,b' > b.csv
$ csv2 -delete 2 -i b.csv -so | xxd -p
682c6b0a312c61          # 0.1.5：682c6b0a312c610a
```

筆數正確；之後的 `-append` 會補回分隔。但一筆沒被編輯的紀錄少了自己的結尾位元組。RK 的規則是「輸出最後一筆照輸入最後一筆
的方式結束」，沒有測試釘住這種情況的任一種讀法。**需要使用者決定**：保留前一筆原有的 LF，或維持現狀並寫明。

## RQ. 欄名是數字時，`-update-where` 拒絕一個唯一的命中（2026-10-29 修正，T340a–b）

```console
$ printf '2,1\na,b\n' > nm.csv
$ csv2 -update-where b Z -i nm.csv -so
csv2: "2" is both a column NUMBER and the NAME of a column (position 1); ... address it by a number that is not also a name
```

`-contains b` 只命中一格。原因：命中的欄位被轉回數字字串再解析一次。使用者沒有打過那個位址，訊息給的建議也無從照做。
應該：內部直接帶著已解析的欄位編號。

## RS. `-hash --in-place` 仍替沒有結尾換行的檔案補上一個（RK 沒涵蓋到）（2026-10-29 修正，T341a–c）

```console
$ printf 'h,k\n1,a' > f.csv; csv2 -hash k -i f.csv --in-place; tail -c 1 f.csv | xxd -p
0a
```

它走 `runSelect`，不是 `runEdit`。RK 的決定是「編輯不補結尾換行」；`--in-place` 的改寫算不算編輯，需要確認範圍。

## RT. CRLF 的 Markdown 表讀不了，而且錯誤訊息講錯原因（2026-10-29 修正，T342a–b）

```console
$ printf '| a | b |\r\n|---|---|\r\n| 1 | 2 |\r\n' > m4.md
$ csv2 -r -t -i m4.md
csv2: m4.md line 2: a Markdown table's second line is the separator (|---|---|), and this is not one. ...
```

原因：Swift 的 `"\r\n"` 是一個 Character，`String.split(separator: "\n")` 不會在 CRLF 處切開（`src/Markdown.swift`）。
`--in-place` 編輯同一個檔案則回報「沒有 Markdown 表」。應該：以位元組或 unicodeScalars 切，或先把 CRLF 正規化。

## RU. 平行搜尋在 worker 開不了檔案時安靜地丟掉整段結果，rc 0（嚴重）（2026-10-29 修正，T332a–b）

```console
$ sh -c 'ulimit -n 8; CSV2_PARALLEL_MIN_BYTES=1 CSV2_PARALLEL_CHUNK_BYTES=2048 csv2 -contains x -i fd.csv2 --json > o.out; echo $?'
0
$ tail -1 o.out
{"meta":{"records":20000,"matched":10401}}     # ulimit -n 64：matched 20000；stderr 兩次都是空的
```

`fd.csv2` 有 20000 筆含 `x` 的紀錄。原因：`src/Parallel.swift` 的 worker 在 `FileHandle(forReadingAtPath:)` 失敗時 `return`，
沒有記錄錯誤。應該：存下一個「無法開啟」的錯誤，整次執行以非零結束（或退回單執行緒）。

**修正時在 aarch64 guest 上多量到一件事**：worker 改成拋出錯誤之後，guest 上同一條指令以 **rc 133（SIGTRAP）**
結束，stdout 與 stderr 都是空的。單執行緒路徑在 `ulimit -n 8` 下正常；平行路徑在上限 16 以上正常；`-Onone` 的建置也一樣
不留訊息——那不是 Swift 的檢查，是 Linux 的 libdispatch 拿不到自己的描述子時直接中止。所以修法有兩層：開檔上限低於 64 時
根本不啟動平行路徑（`-debug` 印 `single-threaded: the open-file limit is N, under 64`，T332b），worker 開不了檔案時
拋出錯誤留作第二道防線。Windows 沒有可讀的上限，T332b 在那裡略過。

While fixing it, the guest showed a second failure under the same limit: rc 133 with nothing on
stdout or stderr, at -O and -Onone alike -- libdispatch trapping when it cannot get a
descriptor. The parallel path is now declined when the open-file limit is under 64 (T332b), and
the worker's open failure is an error as the second line.

## RV. `-md` 寫出的 Markdown，資料列像分隔線時讀回來是錯的（2026-10-29 修正，T343）

```console
$ printf 'a,b\n1,2\n---,:-:\n3,4\n5,6\n' > dash.csv; csv2 -md -t -i dash.csv -o dash.md; echo $?
0
$ csv2 -r -i dash.md --md-table 1; echo $?
0                                  # 三筆資料一筆都沒有
$ csv2 -r -i dash.md --md-table 2
3,4
5,6                                # "1,2" 成了標頭，"---,:-:" 不見了
```

`-md` 不跳脫只由 `-`／`:` 組成的儲存格，而讀取端（RG 之後）把它當成新表的分隔線。審查回報另外指出 `-append --md-table 1 --in-place`
會把新列插在既有資料前面。應該：`-md` 跳脫這種儲存格，讓自己的輸出讀得回來。

## RW. 平行路徑的 `--include-headers` 在 `.csv2` 上丟掉 0a/0b 標記（HG 在平行路徑上重現）（2026-10-29 修正，T344a）

```console
$ CSV2_PARALLEL_MIN_BYTES=1 CSV2_PARALLEL_CHUNK_BYTES=700 csv2 -contains a -i final.csv2 --include-headers | head -1
0:1	name	name
$ CSV2_PARALLEL_MIN_BYTES=999999999 csv2 -contains a -i final.csv2 --include-headers | head -1
0a:1	name	name
```

原因：`src/Parallel.swift` 設了 `hh.number = 0` 卻沒設 `hh.headerRow`。審查回報另指出 `--a1` 因此指向錯的儲存格。應該：與單執行緒路徑逐位元組相同。

## RX. 平行路徑 `--json` 的 meta `records` 在 `.csv` 沒有結尾換行時少一筆（2026-10-29 修正，T344b）

```console
$ CSV2_PARALLEL_MIN_BYTES=1 CSV2_PARALLEL_CHUNK_BYTES=1024 csv2 -contains x -i nofinal.csv --json | tail -1
{"meta":{"records":1999,"matched":2000}}
$ CSV2_PARALLEL_MIN_BYTES=999999999 csv2 -contains x -i nofinal.csv --json | tail -1
{"meta":{"records":2000,"matched":2000}}
```

`nofinal.csv` 有 2000 筆、沒有結尾換行、有索引。原因：平行路徑以 LF 計數。

## RY. 暫存檔名可預測，而且開檔時沒有 O_EXCL／O_NOFOLLOW：預先放好的 symlink 會把寫入導到別處（安全）（2026-10-29 修正：隨機後綴加排他開檔，T337）

```console
$ printf 'a,b\n1,2\n' > in.csv; echo precious > victim.txt
$ sh -c 'ln -s victim.txt .out.csv.csv2tmp.$$; exec csv2 -r -t -i in.csv -o out.csv'; echo $?
0
$ cat victim.txt; ls -l out.csv | cut -c1
a,b
1,2                 # victim.txt 被覆寫
l                   # out.csv 成了指向 victim.txt 的 symlink
```

暫存名是 `.<base>.csv2tmp.<pid>`（`src/Core.swift`），以 `open(O_WRONLY|O_CREAT|O_TRUNC)` 開（`src/Platform.swift`）。
應該：`O_CREAT|O_EXCL|O_NOFOLLOW` 加上隨機後綴，遇 EEXIST 重試。

## RZ. 加密的儲存格可以在紀錄之間互換而不被偵測（加密）（2026-10-29 使用者決定寫進文件而非改 AAD；README 已寫明，T338a–b）

```console
$ cat pay.csv
name,salary
alice,100
bob,999999
$ # 用 csv2 -encrypt salary 加密後，以 CSV 解析器把兩筆的 salary 密文對調，存成 pay.swap.csv
$ csv2 -decrypt salary -keyfile key.bin -i pay.swap.csv; echo $?
name,salary
alice,999999
bob,100
0
```

原因：AAD 只有欄名（`src/Ops.swift`），沒有綁定紀錄。認證失敗的訊息還說 tag 偵測得到「儲存格被改過」。
應該：把一個在紀錄間穩定的值綁進 AAD，或在 README 寫明儲存格只按欄認證、不按位置。**需要使用者決定**（改 AAD 會讓既有密文無法解開）。

## SA. 分兩次加密的兩欄，`-decrypt` 一次解時以錯誤的診斷失敗（2026-10-29 修正，T345a–b）

```console
$ csv2 -encrypt a ... -o two1.csv; csv2 -encrypt b ... -i two1.csv -o two2.csv
$ csv2 -decrypt all -keyfile key.bin -i two2.csv; echo $?
csv2: authentication failed at record 1, column b -- ... the key is not the one this column was encrypted with ...
1
```

同一把鑰匙逐欄解開都成功。原因：金鑰只由第一欄的 salt 衍生、只檢查第一欄的指紋，卻套用到每一欄。應該：每欄以自己的 salt 衍生並檢查。

## SB. `--json` 遇到非 UTF-8 的標頭時安靜地失真，紀錄以 "" 為鍵（2026-10-29 修正，T346a–b）

```console
$ printf 'caf\xe9,b\n1,2\n' > lh.csv; csv2 -r -t --json -i lh.csv; echo $?
{"meta":{"format":"csv","headers":1,"fields":2,"header":["caf�","b"]}}
{"record":1,"line":2,"fields":{"":"1","b":"2"}}
{"meta":{"records":1,"matched":0}}
0
```

非 UTF-8 的**值**會被拒絕（FE），標頭卻會通過。應該：標頭與值同樣拒絕。

### 審查回報、但主 session 尚未親手重現的（不列代號）

**狀態：全部已處理。** 重現後分別記為 SD–SL（見上方各條）；錯誤時部分輸出較少的那一項記在下方「不修」。
All handled: reproduced and recorded as SD–SL above; the partial-output item is under "not fixed" below.

- 平行路徑退回單執行緒時，stdout 已送出的部分會再印一次（需要一份「說沒有內嵌換行、其實有」的過期索引才觸發）。
- 建立索引期間檔案被換掉，索引以新檔的戳記存檔並被信任；`recordBeginsAt` 只檢查欄數。
- `--pretty` 把只有零寬字元的字素算成寬 1；Markdown 讀取端接受 `\x+f` 與 `\<`；錯誤時平行路徑印出的部分輸出比單執行緒少。
- 程式碼層面：`src/Platform.swift` 有一個掛到 `processID()` 上的孤立 `@discardableResult`；`install.zsh` 結尾的 bash 區塊
  假設 PATH 寫進 `.bashrc`，但 `rc_files` 寫的是 `~/.profile`；`verifications/measure_parallel_rss.zsh` 的 Linux 輸出檔名
  不含架構，guest 與 WSL 會互相覆蓋；`loggedArg` 的說明說它不跳脫，但它呼叫了 `reportEscape`；`RecordParser.endRecord` 的一則
  錯誤訊息字串仍寫著「until 2026-08-26 ...」。

## SC. lines 檔的 `-update --value-file`，值檔以換行結尾時，拒絕訊息講錯原因（2026-10-29 回報，同日修正，T339a–b；README 加上把一行換成好幾行的做法，T347）

使用者回報「`--value-file` 也一樣被拒絕」。實測（`csv2 0.1.7 (v0.1.7 / f563f75d)`）：

```console
$ printf 'class A {\n  int x = 1;\n}\n' > A.txt
$ printf '  String s = "a, b";\n' > v.txt          # 編輯器與 echo 都會在結尾加一個換行
$ csv2 -update 2:1 --value-file v.txt -i A.txt -so; echo $?
csv2: -update 2:1: the value spans more than one record
1
$ printf '  String s = "a, b";' > v2.txt
$ csv2 -update 2:1 --value-file v2.txt -i A.txt -so   # 沒有結尾換行：照常寫入
```

拒絕本身是對的：`--value-file` 原樣保留每個位元組（README），而在 lines 檔裡換行就是紀錄的結尾（RN）。缺陷是訊息：
值只有一行、外加一個結尾換行時，說它「跨越不只一筆紀錄」會讓人去找一個不存在的第二行。應該：只有結尾一個換行時，
說出那個換行，並給出去掉它的寫法。另外確認了：含逗號與引號的 Java 行在 lines 檔裡不會被當成 CSV 拆開，同一次呼叫裡
的多個 `-insert` 也各自落在正確的位置。

Refusing is right -- --value-file keeps every byte, and in a lines file a newline ends the
record -- but "spans more than one record" is wrong for one line plus its trailing newline. The
message should name that newline and how to drop it.

---

# 2026-10-29 審查中未給代號的那幾項，重現後的紀錄（SD–SM）

執行檔：`csv2 0.1.7 (v0.1.7-2-g8db32268-dirty)`，程式碼為 09a9a22。每一項都在記錄前親手重現。

## SD. 平行搜尋退回單執行緒時，已送到 stdout 的結果再印一次（rc 0）（2026-10-29 修正，T348a–b）

觸發條件：一份過期的索引宣稱「沒有內嵌換行」，而檔案（同大小、同 mtime）其實有。

```console
$ { print 'k,v'; for i in {1..20000}; do print "r$i,v${i}x"; done } > stale.csv; csv2 --build-index -i stale.csv
$ # 以同樣長度把 r15000 那一行換成含內嵌換行的引號欄位，並把 mtime 還原到奈秒
$ CSV2_PARALLEL_MIN_BYTES=1 CSV2_PARALLEL_CHUNK_BYTES=1 csv2 -contains x -i stale.csv | wc -l; echo $?
32158          # 單執行緒、不用索引：20000
0              # 其中 12158 行重複
```

原因：前面幾批已經把超過緩衝區的結果寫進 fd 1，偵測到「區塊邊界落在引號內」之後退回單執行緒重跑，又全部印一次；
`abort()` 對 stdout 只丟得掉還沒送出的那一段。**計畫**：退回之前看輸出是否已經有位元組送出——寫到檔案（`-o`）的暫存檔
可以丟掉重跑；已經送上 stdout 的就不能重跑，改為以錯誤結束，指名索引與 `--no-index`／重建索引的做法。

## SE. 建立索引期間檔案被換掉，索引以新檔的戳記存檔並被信任（2026-10-29 修正，T349（競態的那一半無法穩定重現，未釘））

```console
$ # 2600 萬位元組的 big.csv；背景跑 csv2 --build-index，0.3 秒後以 os.replace 換成第 3 筆多 7 個位元組的版本
$ csv2 --verify-index -i big.csv
index MISMATCH: record 257: index says byte 2604, actual 2611
$ csv2 -mid 257,257 -i big.csv          # 走索引
,v256x                                  # rc 0；--no-index 給的是 r257,v257x
```

原因：`save()` 用的是掃描結束時的戳記，掃描開始時沒有留一份來比；而 `recordBeginsAt` 只檢查欄數，沒檢查前一個位元組
是不是 LF，所以落在紀錄中間的 seek 也會通過。**計畫**：掃描開始時取戳記，結束時再取一次，不同就不存檔並說明；
seek 之後確認 offset−1 是 LF（或 offset 是檔頭結束處）。

## SF. `--pretty` 把只有零寬字元的字素算成寬 1（2026-10-29 修正，T350）

```console
$ printf 'a,b\nxy,1\nx\xe2\x80\x8by,2\n' > zw.csv; csv2 -r -t -md --pretty -i zw.csv
| xy  | 1 |
| x​y | 2 |         # 少一個補白，終端機上欄位對不齊
```

原因：`src/Width.swift` 對每個字素取 `max(width, 1)`。**計畫**：字素裡每個 scalar 都是零寬時寬度為 0。

## SG. Markdown 讀取端接受 `-md` 從不寫出的跳脫（2026-10-29 修正，T351a–c）

```console
$ printf '| a |\n|---|\n| \\x+f |\n' > hx.md; csv2 -r -t -i hx.md | xxd -p
610a0f0a            # \x+f 被讀成位元組 0x0F，rc 0
$ printf '| a |\n|---|\n| \\<b |\n' > lt.md; csv2 -r -t -i lt.md
\<b                 # 不是 \<br> 的 \< 被當成字面，而其他未知跳脫（如 \q）都被拒絕
```

原因：`UInt8(_, radix: 16)` 接受正負號；`\<` 後面不是 `br>` 時沒有拒絕。**計畫**：`\x` 後面必須恰好兩個十六進位數字；
`\<` 只接受 `\<br>`，其餘與 `\q` 一樣拒絕。

## SH. Markdown 就地編輯丟掉檔頭的 UTF-8 BOM（2026-10-29 修正，T352a–b）

```console
$ printf '\xef\xbb\xbfx\n\n| a | b |\n|---|---|\n| 1 | 2 |\n' > bom.md
$ csv2 -update 1:2 X -i bom.md -md -t --md-table 1 --in-place; head -c 3 bom.md | xxd -p
780a0a              # BOM 不見了
```

BOM 在表格之外，而 Markdown 就地編輯的原則是「只換表格那幾行，其餘原樣」（RG、RK）。**計畫**：輸入有 BOM 就原樣保留。

## SI. `-so` 時 `-debug` 仍印「atomic rename OK」（2026-10-29 修正，T353）

```console
$ csv2 -update 1:1 Z -i d.csv -so -debug 2>&1 >/dev/null | grep rename
csv2: ... INFO  wrote 1 records, 2 fields, atomic rename OK
```

寫到 stdout 時沒有 rename。**計畫**：只有真的做了 rename 才這樣說；寫到 stdout 時說寫到了 stdout。

## SJ. 一則錯誤訊息的字串裡還帶著經過（2026-10-29 修正，T262e 改為釘住新句尾）

`src/Core.swift` 的 `RecordParser.endRecord`，Markdown 分隔線那則錯誤訊息（中英兩版）寫著「until 2026-08-26 this sentence
ended ...」。註解清理只動註解，所以它留下來了，而它會被印給使用者。**計畫**：改成只陳述現況的訊息。

## SK. bash 使用者有 `~/.bash_profile` 時，install.zsh 寫的 PATH 讀不到（2026-10-29 修正，T354a–b）

```console
$ print 'export X_EXISTING=1' > $HOME/.bash_profile        # 在一個暫時的 HOME 裡
$ SHELL=/bin/bash zsh install.zsh --dir $T/bin
  added the PATH line to .../.profile
  made .../.bash_profile source ~/.bashrc
install.zsh: wrote the PATH line to .../.profile and a fresh bash still cannot run csv2
$ bash -lc 'command -v csv2' || echo NOT-FOUND
NOT-FOUND
```

登入的 bash 有 `~/.bash_profile` 時就不讀 `~/.profile`；而 install.zsh 把 PATH 寫進 `~/.profile`，再讓 `.bash_profile` 去讀
`~/.bashrc`——那裡也沒有 PATH。install.zsh 自己驗出失敗並以非零結束，所以不是靜默的，但安裝沒有成功。**計畫**：bash 時
把 PATH 寫進登入 bash 實際會讀的那一個（`.bash_profile` > `.bash_login` > `.profile`），移除時也找同一個。

## SL. `measure_parallel_rss.zsh` 的 Linux 輸出檔名不含架構（2026-10-29 修正，T355）

`verifications/measure_parallel_rss.zsh` 以 `uname -s` 命名：guest（aarch64）與 WSL（x86_64）都寫進
`measure_parallel_rss_output_linux.txt`，互相覆蓋。`measure.zsh` 已因同樣的問題（PF）加上架構。**計畫**：照 `measure.zsh` 的命名。

## SM. README 的「Build the index」條列數字與表格不符（2026-10-29 修正）

README 寫「31.150 s to 9.636 s」，而上面的表格與 `verifications/measure_parallel_rss_output.txt` 都是 30.492 s（無索引）與
9.781 s（有索引）；31.150、9.636 在量測檔裡找不到。**計畫**：改成量測檔裡的數字（中英兩版）。

### 只改註解或測試描述、不是程式缺陷的

**狀態：已修（f08e4a4）。** Platform.swift、Support.swift、Parallel.swift 的錯置說明與孤立的 `@discardableResult` 已移正或移除；各測試的註解與描述已改成與程式相符。
Fixed in f08e4a4 (Parallel.swift alongside the SD work).

- `src/Platform.swift`：`// MARK: - Durability` 底下有一個孤立的 `@discardableResult`，實際套用在 `processID()` 上；幾段說明掛在
  錯的函式上（`writeAll` 的說明在 `ensureBinaryMode` 上、`fileKind(path:)` 的說明在 `enum FileKind` 上），`Parallel.swift` 與
  `Support.swift` 各有一兩處相同情形。`loggedArg` 的說明說「不跳脫」，但它呼叫 `reportEscape`（實測 `x\y` 記成 `x\\y`，只跳脫一次）。
- 測試：T137、T140、T126b、T61c 的註解描述的檢查與程式碼不符；T117 引用的「T137 的 command-not-found 防護」編號可能錯；
  T154e 的描述說「parser 知道的每個旗標」，實際比對的是 `--help` 印出的旗標；T204a 的縮排與鄰行不同。

### 不修

- 錯誤發生時，平行路徑印出的部分輸出比單執行緒少（批次為單位丟棄）。兩者 rc 與 stderr 相同，README 沒有承諾錯誤時的部分輸出，
  所以這不是缺陷；記在這裡，避免下次又被當成新發現。

## SN. 沒有標頭列的檔案上，`-update-where` 一律失敗（RQ 引入的退化，只在未發布的 develop）（2026-10-29 修正，T356a–b）

Swift-Cross-UI-M4 回報，`csv2 0.1.7 (v0.1.7-7-gf49f5f92-dirty)`：

```console
$ printf 'a\nx1\nb\n' > r.txt
$ csv2 --headers 0 -update-where 'x1' 'y' -i r.txt --in-place; echo $?
csv2: \x1F1: this file has no header row, so a column can only be addressed by NUMBER here
1
$ /opt/homebrew/bin/csv2 --headers 0 -update-where 'x1' 'y' -i r.txt -so    # 0.1.7
a
y
b
```

`.csv` 加 `--headers 0` 也一樣。原因：RQ 讓 `-update-where` 帶著「已解析的位置」（以 U+001F 開頭的 token），而
`resolveColumn` 認得它；但套用更新時，沒有標頭列的那條分支不呼叫 `resolveColumn`，直接以 `Int(token)` 讀欄號，
讀不出來就拒絕。RQ 的測試（T340）只用了有標頭的檔案。那是 swift-cross-ui 的 CLAUDE.md 裡記載的「安全的單行編輯」，
每個用它的 session 都受影響。**計畫**：沒有標頭的分支也接受已解析的位置；加上無標頭 lines 檔與 `.csv --headers 0` 的測試。

Reported by another session: on the unreleased develop, -update-where fails on every file with
no header row. RQ's resolved-position token is understood by resolveColumn, but the headerless
branch reads the column with Int(token) instead. T340 only used a file with a header.

## SO. T212 的 SwiftPM 建置在 Swift 6.3.3 上失敗：那個 package 沒有宣告平台，而 `FileHandle.close()` 要 macOS 10.15（2026-11-04 修正，T212）

**修正與證實**：`ec307d5` 讓 T212 的 package 宣告 `.macOS(.v10_15)`。release.yml 第 4 次執行起，macos-26 與
macos-26-intel（Swift 6.3.3）上 T212 都通過，推論成立。

來源：`.github/workflows/release.yml` 第 2 次執行（2026-11-04，`2c6103f`），macos-26 與 macos-26-intel 兩個 runner，
映像的工具鏈是 `Apple Swift version 6.3.3 (swiftlang-6.3.3.1.3 clang-2100.1.1.101)`。節點（Swift 6.4）上 T212 一直通過。

```console
# macos-26-arm64
FAIL  T212     |          `- note: add '@available' attribute to enclosing instance method 386 | } 387 |   / 實得如上
# macos-26（Intel）
FAIL  T212 1216 |     } 1217 | } [9/9] Compiling CSV2Core Width.swift  / 實得如上
```

T212 只印 `module_api.zsh` 輸出的最後三行，所以錯誤本文沒有留下來。**成因是推論，不是讀到的**：兩個行號落在子集裡
僅有的兩處 `try? FileHandle.close()`——`src/Support.swift:385`（`Logger.close()`）與 `src/Core.swift:1215`
（`ByteSource` 的 deinit）。會丟錯的 `close()` 是 macOS 10.15 才有的 API，而 `module_api.zsh` 寫出的
`Package.swift` 沒有 `platforms`，SwiftPM 6.3 就以它的預設最低版本 macOS 10.13 編譯，於是要求
`@available`。`swiftc` 的一般建置以主機的 macOS 為目標，所以不受影響；節點上的 SwiftPM 6.4 預設值顯然較高。

這對用 SwiftPM 引用 CSV2Core 的用戶端（第 9 階段，SoftPCB）是真的：一個沒有宣告平台的 package，用 6.3 以前的
工具鏈就建不起來。**計畫**：T212 的 package 明確宣告 `.macOS(.v10_15)`，讓結果不再取決於工具鏈的預設值；
plan.md 第 9 階段寫明用戶端需要 macOS 10.15 以上。若下一次 CI 執行 T212 在 6.3.3 上通過，推論即成立。

From CI run 2 on macos-26 runners (Swift 6.3.3): T212's SwiftPM build of the CSV2Core subset fails. The
error text was cut to three lines; the line numbers point at the subset's two `try? FileHandle.close()`
calls, an API from macOS 10.15, while the generated Package.swift declares no platform and SwiftPM 6.3
defaults to macOS 10.13. Inferred, not read. Plan: declare `.macOS(.v10_15)` in T212's package and
state the minimum for clients in plan.md phase 9; T212 passing on 6.3.3 confirms the inference.

## SP. macOS x86_64 上，未加 `--pretty` 的 `-md` 的 RSS 隨輸入成長（2026-11-04 修正，T19d）

**修正與證實**：`8f9f838` 在 Darwin 上每一列以 `Platform.drainingPool` 排空一次 autorelease pool。release.yml 在
`a902504` 的執行（41828812851）裡，macos-26-intel 的 T19d 通過，`4001792B→3919872B`（修正前是 `4067328→14548992`），
整套 1577/0/1。假設成立。

來源：`.github/workflows/release.yml` 第 2 次與第 3 次執行（2026-11-04，`2c6103f`、`e9db7d2`），macos-26-intel runner，
`Apple Swift version 6.3.3`。兩次都重現。macos-x86_64 過去從未出貨、也從未在任何節點上測過，所以這是第一次量到。

```console
# macos-26-intel，第 2 次與第 3 次執行
FAIL  T19d -md streaming RSS (small→4067328, big→14548992)
FAIL  T19d -md streaming RSS (small→4087808, big→14790656)
# 同一個 runner、同一次執行，一般串流不受影響
PASS  T9a -si/-so RSS does not grow with the input (77601B→3997696B, 3329563B→4091904B)
# 對照：第 4 次執行（ec307d5）的 macos-26（arm64）與 Linux musl
PASS  T19d -md without --pretty still streams (9207808B→9388032B RSS)      # macOS arm64
PASS  T19d -md without --pretty still streams (18526208B→18526208B RSS)    # linux-x86_64-musl
```

m_big 是 80000 列、3,329,563 位元組。Intel 上 `-md` 多了約 10 MB（約為輸入的三倍），arm64 只多了約 180 KB，Linux 沒有變。
只有 `-md` 的路徑會長，`-si/-so` 不會，所以問題在 `-md` 每列做的事，不在讀取。

**成因是假設，尚未證實**：`MarkdownOut.cell`（`src/Support.swift`）對每個儲存格呼叫 Foundation 的
`String(bytes:encoding:)` 與四次 `replacingOccurrences`。在 Darwin 上它們經過 NSString 橋接，可能產生 autoreleased
物件，而 `MarkdownWriter.emit` 的串流迴圈裡沒有 autorelease pool，所以要到行程結束才釋放。arm64 與 x86_64 對
autoreleased 回傳值的最佳化不同，可以解釋只有 Intel 會長。**計畫**：在 Darwin 上把每一列的儲存格算繪包進
autorelease pool（經由 Platform.swift，不在呼叫點寫 `#if`）；若 T19d 在 macos-26-intel 上通過，假設即成立，
否則撤回這個修正、改找別的成因。

From CI runs 2 and 3 on macos-26-intel: `-md` without `--pretty` grows by about 10 MB on a 3.3 MB input,
while `-si/-so` on the same runner stays flat, arm64 macOS grows by 180 KB and Linux not at all. Hypothesis,
unproven: MarkdownOut.cell's Foundation calls leave autoreleased objects that the streaming loop never drains,
and x86_64 does not elide them the way arm64 does. Plan: an autorelease pool per row on Darwin, through
Platform.swift; T19d passing on macos-26-intel confirms it, otherwise revert.

## SQ. 以 tag push 觸發的 release.yml，建出的執行檔 build id 說的是前一個 tag，publish.zsh 因此拒絕發布（2026-11-06 修正，release.yml 的 build id 檢查）

**修正與證實**：`6159840` 讓 release.yml 在 checkout 之後執行 `git fetch --force --tags origin`，並在建置後加上
「build id 指名 tag」這一步。刪掉 `v0.2.0` 後在 `6159840` 重新打 tag，tag push 觸發的執行 42177822755 中，八個
建置 job 的這一步全部通過。publish.zsh 讀到的八份 build id 都是 `v0.2.0 / 61598406`，v0.2.0 已於 2026-11-06 發布。
那次執行的 macos-x86_64 第一次因為 GitHub runner 斷線失敗（「The hosted runner lost communication with the
server」，失敗前 build id 那一步已經通過）；只重跑那一個 job 就通過了，與本缺陷無關。

Fixed in `6159840`: the tags are re-fetched with --force after checkout, and a
tag build fails at once unless its id is `v<version> / <commit>`. Run
42177822755, started by pushing the re-made v0.2.0 tag, passed that check on all eight
jobs, and publish.zsh read `v0.2.0 / 61598406` from every archive.

來源：v0.2.0 的發布（2026-11-05），`./publish_matrix.zsh 0.2.0 --publish` 在使用者的機器上執行。tag `v0.2.0`
是 annotated（tag 物件 `4b5cc1e`，指向 `3aa9df0`）。它觸發的 release.yml 執行 41874784865 全部成功，八份封存都
下載到了 dist/，但 GitHub 上沒有出現 release。

```console
$ ./publish.zsh 0.2.0            # 不加 --publish 的空跑
csv2-0.2.0-linux-aarch64-glibc.tar.zst: the binary carries no build id of the form "v0.2.0 / <commit>"
$ ./csv2-0.2.0-macos-arm64/csv2 --version        # 從 dist/ 的封存解出來的
csv2 0.2.0 (v0.1.9-4-g3aa9df06)
# CI log，macos-arm64 job 的 checkout 步驟
git -c protocol.version=2 fetch --prune --no-recurse-submodules origin +refs/heads/*:refs/remotes/origin/* +refs/tags/*:refs/tags/*
git rev-parse refs/tags/v0.2.0
git -c protocol.version=2 fetch --no-tags --prune --no-recurse-submodules origin +3aa9df0636df9e7b7921e9f7302d8ffc9ad3ad9a:refs/tags/v0.2.0
git checkout --progress --force refs/tags/v0.2.0
OK: csv2 0.2.0 (v0.1.9-4-g3aa9df06) -> release/csv2
```

**成因**：`actions/checkout@v5` 遇到 tag push 時，先抓下所有 tag，接著以 commit 的 sha 把 `refs/tags/v0.2.0` 覆寫
一次。覆寫後它指向 commit 本身，不再指向 tag 物件，變成一個輕量 tag。`build_id.zsh` 的 `git describe`（不加
`--tags`）只認 annotated tag，於是跳過它，往回找到 `v0.1.9`。工作流程把 RELEASE_TAG 留空、讓 checkout 用預設的
ref，正好是會被覆寫的那一條路。v0.1.9 走的是 workflow_dispatch，所以沒碰到。

**沒有造成損害**：publish.zsh 比對每一份執行檔內嵌的 build id，八份都對不上，因此沒有發出任何東西。那個檢查
就是為了這種情況而存在（QD）。CI 的整套測試也全部通過，T303a 還印出了 `v0.1.9-4-g3aa9df06`，因為它只要求
build id 帶有一個 commit。

**計畫**：release.yml 的建置 job 在 checkout 之後，以 `git fetch --force --tags` 把 tag 物件抓回來；建置的
ref 是 tag 時，建置後立刻檢查 build id 是否就是 `v<版本> / <commit>`，不對就讓那個 job 失敗，不必等到
publish.zsh 才發現。tag 只要還沒有 release，就可以移動到修正的 commit（retag_unreleased）。

A tag-push run of release.yml builds binaries whose build id names the
previous tag. actions/checkout re-fetches the pushed tag by commit sha,
which turns the annotated v0.2.0 into a lightweight ref, and `git
describe` without --tags skips it, landing on v0.1.9: `csv2 0.2.0
(v0.1.9-4-g3aa9df06)`. publish.zsh refused all eight archives, as it is
meant to, so nothing was published. Plan: re-fetch the tags with --force
after checkout, and fail the build job at once when a tag build's id is
not `v<version> / <commit>`.

## ST. `publish_matrix.zsh` 每次都把下載的封存留在 `$TMPDIR`：最後一行 `exec` 讓 EXIT trap 永遠不會執行（2026-11-07 修正，T357a–b）

**修正與證實**：publish_matrix.zsh 改為一般呼叫 publish.zsh，再以它的退出碼結束。上面那個最小重現改成同樣寫法
之後，暫存目錄就被清掉了。T357a 檢查腳本有 EXIT trap 且沒有任何一行 `exec`；T357b 是負控組，把舊的那一行放回
一份複本，檢查必須看得到。M4 上整套測試 1580/0/1。真正的發布要到下一次才會走過這條路。

來源：v0.2.0 發布後，使用者要求清理 `/private/var/folders`（2026-11-07）。在 `$TMPDIR` 找到兩個 publish_matrix
的暫存目錄，各 64M，分別來自 11/5 被 SQ 擋下的那次和 11/7 成功的那次：

```
$ du -sh $TMPDIR/csv2-matrix.*
 64M	/var/folders/27/1t3nl4gn2wd1q6l1z8g600gr0000gn/T/csv2-matrix.5c7XUH
 64M	/var/folders/27/1t3nl4gn2wd1q6l1z8g600gr0000gn/T/csv2-matrix.X9Rcx0
$ ls $TMPDIR/csv2-matrix.5c7XUH
csv2-0.2.0-build.md  csv2-linux-aarch64-glibc  csv2-linux-aarch64-musl  csv2-linux-x86_64-glibc ...
```

**成因**：`publish_matrix.zsh` 第 179–180 行建立暫存目錄並設定 `trap 'rm -rf -- "$tmp"' EXIT`，但腳本最後一行是
`exec ./publish.zsh "$VERSION" --publish`。`exec` 以 publish.zsh 取代目前的 shell，原本的 shell 不會「結束」，
所以 EXIT trap 不會執行。成功與失敗都一樣（publish.zsh 拒絕時也一樣），因為兩者都經過 `exec`。
`--fetch` 模式以 `exit 0` 結束，不受影響。最小重現（zsh 5.9，macOS）：

```
$ cat demo.zsh
tmp=$(mktemp -d "${TMPDIR:-/tmp}/sr-demo.XXXXXX")
trap 'rm -rf -- "$tmp"' EXIT
print -r -- "$tmp"
exec true
$ d=$(zsh demo.zsh); [[ -d $d ]] && print "left behind: $d"
left behind: /var/folders/27/1t3nl4gn2wd1q6l1z8g600gr0000gn/T//sr-demo.vkCxkJ
```

**影響**：只有磁碟空間，每次發布約 64M；發出去的東西不受影響。macOS 會定期清 `$TMPDIR`，所以不會無限累積，
但腳本宣稱會清，實際沒有。

**計畫**：不用 `exec`，改為一般呼叫 publish.zsh，再以它的退出碼結束，讓 EXIT trap 照常執行。考慮過在 `exec`
之前先 `rm -rf "$tmp"`，不採用：那樣 trap 仍然是一句不會生效的話，下一個在 `exec` 之後才用到 `$tmp` 的修改
會再踩一次。

`publish_matrix.zsh` leaves its download directory (~64M) in `$TMPDIR` on
every run, because its last line `exec`s publish.zsh: the shell is
replaced rather than exited, so the `EXIT` trap that removes the directory
never fires. Plan: call publish.zsh normally and exit with its status.

## SU. macOS 15／Swift 6.1 上，Markdown 就地編輯在 UTF-8 BOM 之後又寫出第二個 BOM（T352a）（2026-11-07：超出支援範圍，不修正）

來源：`.github/workflows/release.yml` 第 1 次執行（41818689081，2026-11-04，`965dcd1`），macos-15 runner 的 job 126535987651，
`Apple Swift version 6.1.2`。

```console
FAIL  T352a the BOM is still the first three bytes / BOM 仍是開頭的三個位元組 (got 'efbbbfef', want 'efbbbf78')
PASS  T352b a file without a BOM does not gain one / 沒有 BOM 的檔案不會多出一個
```

T352 的輸入是 `\xef\xbb\xbfx\n\n| a | b |…`，以 `-update 1:2 X -md -t --md-table 1 --in-place` 編輯。預期開頭是
`ef bb bf 78`（BOM 之後是 `x`），macOS 15 上得到 `ef bb bf ef`，也就是 BOM 之後緊接著另一個 BOM 的開頭。沒有 BOM 的檔案
（T352b）正常。同一次執行的 Linux 與 Windows、之後所有 macos-26 runner（Swift 6.3.3）與各節點（macOS 26、Swift 6.4）都通過。

**成因沒有調查**。推測是舊版 Foundation 在把位元組轉成字串或寫回時，自己保留或補上了 BOM，而 csv2 又寫了一次。

**決定（使用者，2026-11-07）**：macOS 的最低支援版本定為 26。已發布的 macOS 執行檔（v0.1.x 到 v0.2.0）本來就宣告
minos 26.0，在 macOS 15 上根本啟動不了，所以沒有任何使用者會用發布的執行檔遇到這個問題；只有在 macOS 15 上用 Swift 6.1
自行建置才會。compile_csv2.zsh 以 `MACOS_MIN=26.0` 固定 `-target`，T358 檢查執行檔確實宣告它，Formula 加上
`depends_on macos: :tahoe`，README 寫明需求。若日後要支援 macOS 15，這一條要先調查再修，並在 CI 加回 macos-15 的測試 job。

From CI run 1 on macos-15 (Swift 6.1.2): a Markdown in-place edit of a file starting with a UTF-8 BOM wrote a
second BOM after the first. It passes on macOS 26 everywhere. Not investigated: the user set macOS 26 as the
minimum on 2026-11-07, and every published macOS binary already declares minos 26.0 and cannot start on 15.

## SV. macOS 15／Swift 6.1 上，T276b 的 `.csv2` 標頭兩列欄數不同（2026-11-07：超出支援範圍，不修正）

來源：同上，第 1 次執行（41818689081），macos-15 runner 的 job 126535987651。

```console
FAIL  T276b [csv2: … INFO  csv2 -contains needle -debug -i …/t276/s.csv2
csv2: …/t276/s.csv2: header row 0a has 2 fields, row 0b has 3; a .csv2 header must have the same field count on both rows
csv2：…/t276/s.csv2：標頭 0a 有 2 欄，0b 有 3 欄；.csv2 的兩列標頭欄數必須相同] / 實得如上
```

T276b 以 `sed '1a\' + 換行 + '套件,授權'` 在 `pkg,license` 之後插入第二列標頭，產生 `s.csv2`。macOS 15 上 csv2 讀到的第二列
有 3 欄。**成因沒有調查**，可能在測試資料的產生（macOS 15 的 BSD sed 處理多位元組字元或 `a\` 的方式），也可能在 csv2 的讀取；
這兩者沒有分辨過。macos-26 runner 與各節點都通過。

**決定**：同 SU，超出支援範圍。若日後要支援 macOS 15，先分辨是 sed 產生的檔案不同，還是 csv2 讀同一個檔案的結果不同。

From the same run on macos-15: T276b's .csv2, built with `sed '1a\'`, read back with 3 fields on header row 0b
instead of 2. Not investigated, and not told apart whether sed or csv2 differs there. Outside support, as SU.

## SW. `-count` 不接受 stdin：`-si` 一律被拒絕，呼叫端只能改用 `-get 2:1` 必須失敗之類的繞路（2026-11-07 修正，T257e）

**修正與證實**：`runCount` 只在有 `-i FILE` 時查索引、做截斷附加檢查；stdin 交給原本的掃描計數。
`--headers 0/1/2` 數出 3/2/1、只有標頭得 0、空輸入得 0；引號沒收尾仍以 rc=1 拒絕；沒給 `--headers` 仍以 rc=1
要求它；`--in-place` 仍拒絕 stdin。T257e 改為斷言：stdin 的答案與檔案相同、`--headers 0` 作用得到、
`--in-place` 拒絕並指名 `-i FILE`。負控組：brew 的 0.2.0 對同一個檢查回 `-count needs -i FILE`、rc=1。
M4 上整套測試 1581/0/1；aarch64 Linux guest（複本 `/workspace/csv2-sw`，以 nohup 執行）1566/0/7，七個略過都是
環境因素；T47 跨平台比對 24 項通過。README 兩個語言版本的那一句已改寫。

來源：使用者回報（2026-11-07）。一個 agent 想確認管線輸入只有一筆紀錄，發現 `-count` 只能用在檔案上，只好改成
「`-get 2:1` 必須失敗」的間接檢查。使用者要求把它當成缺陷修正。

```
$ csv2 --version
csv2 0.2.0 (v0.2.0 / 61598406)
$ printf 'a,b\n1,2\n3,4\n' | csv2 -count -si --headers 1
csv2: -count needs -i FILE
csv2：-count 需要 -i FILE
rc=1
$ printf 'a,b\n1,2\n3,4\n' | csv2 -r -si --headers 1      # 同一份輸入，讀取可以
1,2
3,4
rc=0
$ csv2 -count -i c.csv                                   # 同樣內容存成檔案
2
```

**成因**：`runCount`（src/Run.swift）第一行就是 `guard let path = o.input else { throw … }`。它需要路徑只為了兩件事：
查旁邊的索引（O(1) 的快速路徑），以及 `checkTornAppend`。這兩件事對 stdin 都不適用，但底下的 O(n) 掃描本來
就經由 `openInput`，對 stdin 一樣能用。MK（2026-09-07）只把這個拒絕寫進文件、以 T257e 釘住，沒有說明為什麼
不支援；README 也寫著「`-count` 和 `--in-place` 直接拒絕 stdin」。`--in-place` 拒絕 stdin 有理由（沒有檔案可以
寫回），`-count` 沒有。

**影響**：沒有錯誤的答案，只是拒絕回答。呼叫端被迫繞路，而繞路的檢查比較難讀，也比較容易寫錯。

**計畫**：沒有 `-i` 時跳過索引與截斷附加檢查，直接掃描計數，與其他讀取路徑相同（`if let p = o.input { … }`）。
`-si` 仍然需要 `--headers`，與每一個 stdin 讀取相同。T257e 改為斷言 `-count` 在 stdin 上回答正確的筆數，
`--in-place` 仍然拒絕；README 的那一句改寫。

`-count` refused stdin outright (`-count needs -i FILE`), although the
scan it falls back to without an index already reads stdin through
openInput. The path was needed only for the index lookup and the
torn-append check, neither of which applies to a pipe. MK documented the
refusal without a reason; --in-place has one (nothing to write back to),
-count does not. Plan: skip both when there is no -i and count by scanning.

## SR. Windows 上 Swift 一升級，已安裝的 csv2 與建置、測試都改用一個已被刪除的 Swift

來源：2026-11-06 13:11，這台 Windows 11 上的 Swift 由 6.4.1 升到 6.4.2，安裝程式刪掉了 `Toolchains\6.4.1+Asserts`、
`Runtimes\6.4.1` 與 `Platforms\6.4.1`。在那之前開啟的 shell，PATH 與 SDKROOT 仍指向那三個目錄。以下由 CSV2-W11
session 在這樣一個 shell 裡親手重現（Git Bash，同日）：

```console
$ ls ~/AppData/Local/Programs/Swift/{Toolchains,Runtimes,Platforms}
6.4.2+Asserts   6.4.2   6.4.2
$ printf '%s\n' "$SDKROOT"
C:\Users\lowei\AppData\Local\Programs\Swift\Platforms\6.4.1\Windows.platform\Developer\SDKs\Windows.sdk
$ ~/scoop/shims/csv2 --version              # scoop 裝的 0.1.8，動態連結
C:/Users/lowei/scoop/shims/csv2.exe: error while loading shared libraries: ?: cannot open shared object file: No such file or directory
$ echo $?
127
$ PATH="$HOME/AppData/Local/Programs/Swift/Runtimes/6.4.2/usr/bin:$PATH" ~/scoop/shims/csv2 --version
csv2 0.1.8 (v0.1.8 / 8a7fa704)
$ swiftc --version
bash: swiftc: command not found
```

**三件事，同一個成因。**

1. **已安裝的 csv2 跑不起來。** Windows 的封存只有一個動態連結的 `csv2.exe`，它從 PATH 載入建置它的那一版 Swift
   runtime（RC）。runtime 目錄被刪除後，舊 shell 裡的 csv2 什麼都不印、以 127 結束；換上 6.4.2 的 runtime 又能跑——
   所以檔案本身沒壞，壞的是「它需要的東西不在它找的地方」。新開的 shell 讀登錄檔的 PATH，所以沒事，這使得症狀看起來
   像是隨機的。
2. **建置找不到 swiftc。** `compile_csv2.zsh` 在 Windows 上直接呼叫 `compile_csv2_win.bat`，用的是呼叫者 PATH 上剛好有的
   swiftc。舊 shell 的 PATH 只有已刪除的 6.4.1，於是建置失敗。
3. **測試帶著過期的 SDKROOT。** Swift-Cross-UI-Windows session 同日回報（**未在此重現**）：它把 6.4.2 加進 PATH 但沒有改
   SDKROOT，整套測試的結果是 1 FAIL，即 T212：`no such SDK ... 6.4.1 ... unable to load standard library`。T212 的
   SwiftPM 建置會讀 SDKROOT，而測試沒有自己決定用哪一版 Swift。

另一個觀察，不是 csv2 的缺陷：這個 Git Bash 的 PATH 上，`~/.local/bin`（第 9 項）排在 `~/scoop/shims`（第 36 項）之前，
而 `~/.local/bin/csv2` 是一份 2026-08-20 的舊建置，所以在這裡打 `csv2` 拿到的不是 scoop 裝的那一份。

**計畫**：

- **(1)** `compile_csv2_win.bat` 加上 `-static-stdlib`，把 Swift runtime 與 Foundation（含 ICU）連進執行檔。執行檔
  由約 0.7 MB 變成約 53 MB。VCRUNTIME140 與 MSVCP140 仍是動態的：它們屬於 Microsoft 的 VC++ 可轉散發套件，裝在
  System32，不隨 Swift 升級而消失。T329 原本在 Windows 上 SKIP（「那是 RC」），改成在 Windows 上也檢查兩件事：
  匯入表裡沒有 Swift runtime 的 DLL，以及執行檔在環境變數全空時能跑。
- **(2)、(3)** 新增 `swift_windows_env.zsh`，移植自 multissh 的 `helper/swift_windows_env.zsh`：挑出「有相同版本
  runtime」的最新工具鏈，從 PATH 移除其他所有 Swift 項目，並把 SDKROOT 指向該版本的 SDK。`compile_csv2.zsh`
  在呼叫 batch 之前、`test/test_csv2.zsh` 在開頭，都在 Windows 上 source 它。T357 用一棵假的 `Programs\Swift`
  檢查它的選擇。（rebase 到上游時改號為 T359：上游已用掉 T357 與 T358。）
- **還沒決定**：Windows 封存要不要附上 VCRUNTIME140、MSVCP140（LZFSE2-Win 的做法），以及 README 的
  「On Windows, csv2 needs the Swift runtime...」那一段要改成什麼。那一段在靜態建置發布之後就過期了。

On 2026-11-06 the Windows Swift moved from 6.4.1 to 6.4.2 and the installer
deleted the 6.4.1 toolchain, runtime and SDK. In a shell opened before that,
three things broke at once. The scoop-installed csv2 0.1.8, dynamically
linked, prints nothing and exits 127; with the 6.4.2 runtime prepended it
runs. compile_csv2.zsh finds no swiftc, since it uses whatever the caller's
PATH holds. And T212 fails on a stale SDKROOT that still names the 6.4.1 SDK
(reported by Swift-Cross-UI-Windows, not reproduced here). Plan: build
statically (-static-stdlib; VCRUNTIME140 and MSVCP140 stay dynamic). T329
checks on Windows too: no Swift DLL is imported, and the exe runs with an
empty environment. Add swift_windows_env.zsh, sourced by the build and the
suite, which chooses the newest installed toolchain that has a matching
runtime and sets SDKROOT to match (T357; T359 after the rebase onto
upstream, which had taken T357 and T358). Open: whether the archive should
bundle the VC++ DLLs, and the README's Windows runtime section.

**2026-11-07 追記**：上面「還沒決定」的兩件事已在 b19d381 決定——使用者選了附上 VC++ DLL，`release.zsh` 從
`swift_windows_runtime_bin` 依匯入表遞移複製 vcruntime140.dll、vcruntime140_1.dll、msvcp140.dll；README 的
Windows 段落改寫為以 2026-11-06 為界的兩段。原文保留，因為它記錄的是寫下時的狀態。

使用者在自己的終端機對 b19d381 跑完整測試，得到兩個 FAIL（總結行裡的 PASS 數量不抄進來：T69a 不准文件
引用它，因為它每次提交都會過期。這段第一版就抄了，於是下一輪測試在 T69a 失敗）：

```
FAIL  T300a not executable in the index: 100644 swift_windows_env.zsh  / 索引裡不可執行的如上
FAIL  T312b 7-char gave [refused], 8-char gave [refused] / 兩種長度的結果如上
```

- **T300a 是 b19d381 本身的缺陷**：新增的 `swift_windows_env.zsh` 以 100644 進了索引。它有 shebang 與可直接
  執行的 `--help`，T300 要求這種檔案在索引裡是 100755（`git ls-files -s swift_windows_env.zsh` 讀到 100644）。
  在 Windows 上 `chmod` 不會改變 git 看到的模式，要用 `git update-index --chmod=+x`。
- **T312b 仍未解**。先前在本 session 把它歸因於「msys2 的 `zstd` 排在 PATH 前面、從 zsh 呼叫以 127 結束」，並
  斷定那只是這個 Claude session 的環境。使用者的終端機也失敗，所以那個斷定不成立：HKCU 與 HKLM 的 Path 都沒有
  msys2，`~/.zshrc`（轉發到 lzfse2 的 `zshrc.zsh`）也沒有加它。拿掉 msys2 之後，在套件外以同一形狀重現
  （`zsh -fc` 與 `zsh -ic` 兩種、TMP 放在 `test/` 底下、source 了 `swift_windows_env.zsh`、`no_unset pipe_fail`）
  都得到 `ok v9.9.9 / abcdef1`。`_t312_try` 把子 shell 的 stderr 丟進 `/dev/null`，所以套件的輸出不說
  `archive_commit_ok` 為什麼拒絕。下一步是在使用者那個終端機讀 `whence -a zstd tar grep` 與 `TMPDIR`。
- **T312b 的原因（同日查明）**：上一條「那個斷定不成立」本身也錯了一半。使用者的終端機（`uname -s` 讀到
  `MSYS_NT-10.0-26300`）PATH 上同樣是 msys2 排第一：`whence -a zstd` 第一個是
  `/c/Users/lowei/scoop/apps/msys2/current/usr/bin/zstd`。所以原先的歸因（msys2 的 zstd）是對的，錯的是「只有
  這個 session 才有」。msys2 是從哪裡進到那個 PATH 的還不知道，登錄檔沒有。用 `~/t312diag.zsh`（測試那一段
  的複本，stderr 不丟棄、開 xtrace）在使用者終端機讀到：

  ```
  == make rc=127
  ls: cannot access '/c/Users/lowei/proj/csv2/test/.t312diag.1LBZsN/a.tar.zst': No such file or directory
  +archive_commit_ok:5> tar -xf - csv2-9.9.9-probe/csv2
  tar: This does not look like a tar archive
  a.tar.zst: the binary carries no build id of the form "v9.9.9 / <commit>"
  RESULT refused
  ```

  而 msys2 的 zstd 從 bash 呼叫正常、從這個 zsh 呼叫**不印任何東西就以 127 結束**：

  ```
  $ ~/scoop/apps/msys2/current/usr/bin/zstd --version            # bash
  *** Zstandard CLI (64-bit) v1.5.7, by Yann Collet ***
  $ zsh -fc '/c/Users/lowei/scoop/apps/msys2/current/usr/bin/zstd --version; print rc=$?'
  rc=127
  ```

  **這是測試的缺陷，不只是環境**：T312 的前提只問 `command -v zstd`，那只證明 PATH 上有一個叫 zstd 的檔案，
  不證明它能跑。三份合成封存因此一份都沒建出來，而 T312b 把「沒有封存」讀成「拒絕」。更糟的是負控組：
  T312c、T312d 期待的正是 `refused`，所以它們在**什麼都沒量到**的情況下 PASS 了——就是本檔反覆出現的那種
  「看起來成功」。修法：前提改成 zstd 要真的能執行（`zstd --version` 成功），否則 SKIP 並寫出是哪一支
  zstd、結束碼多少；並在 `_t312_make` 之後確認封存真的存在，不存在就 FAIL，讓 T312c、T312d 不能再靠空檔
  通過。不改成「挑一支能跑的 zstd」：`publish.zsh` 用的是 PATH 上第一個 `zstd`，測試若換一支，量的就不是
  發布時真正會跑的那一支。

On 2026-11-07 the user ran the full suite on b19d381 in their own terminal
and got two FAILs. (Its PASS count is left out: T69a forbids quoting one, and
the first draft of this entry did, so the next run failed T69a.) T300a is a defect of b19d381 itself: the new
swift_windows_env.zsh entered the index as 100644, while T300 requires a
script with a shebang to be 100755; on Windows `chmod` does not reach the
index, so the fix is `git update-index --chmod=+x`. T312b is still open. This
session had blamed an msys2 zstd that exits 127 from zsh and called it local
to this session; it fails in the user's terminal too, where neither registry
Path nor the zsh rc adds msys2, so that explanation does not hold. Outside the
suite, the same shape passes. `_t312_try` discards the child's stderr, so the
suite does not say why archive_commit_ok refused.

Found the same day: the user's terminal (uname MSYS_NT) also has msys2's
usr/bin first, so the msys2 zstd was the cause after all; what was wrong was
"only in this session". That zstd works from bash and exits 127, silently,
from this zsh. No synthetic archive was ever written, and T312b read "no
archive" as "refused". Worse, the controls T312c and T312d expect "refused",
so they passed having measured nothing. The suite's guard asked only
`command -v zstd`. Fix: require `zstd --version` to succeed, otherwise SKIP
naming the binary and its exit code, and FAIL when a synthetic archive was
not written. Rejected: picking some zstd that works, because publish.zsh runs
the first zstd on PATH and the test would then measure a different binary.

**2026-11-07 追記二：b19d381 的 VC++ DLL 收錄在 Windows 上從來沒有執行過。** 在 2b9b585 的乾淨 worktree 裡
建置後跑 `release.zsh`（PATH 拿掉 msys2），它以 0 結束並印出：

```
/c/Users/lowei/proj/csv2-reltrial/dist/csv2-0.2.0-windows-x86_64.tar.zst
755b776385836fe2e1d5273dbcbcfb2c4033acc2e2e0919b288c33528031a45b *csv2-0.2.0-windows-x86_64.tar.zst
verified: extracted, ran, and read a CSV / 已驗證：解開、執行過，而且讀得了一個 CSV
```

沒有「bundled VC++ runtime DLLs」那一行，而封存裡只有 csv2.exe、LICENSE 與兩份 README，**一個 DLL 都沒有**。
原因在 `release.zsh` 選執行檔的那一段：先問 `[[ -x $HERE/release/csv2 ]]`，再問 `csv2.exe`。MSYS／Cygwin 的
zsh 對不帶副檔名的名字會自動找 `.exe`：

```
$ ls release/
csv2.exe  csv2.exp  csv2.lib
$ zsh -fc 'if [[ -x release/csv2 ]]; then printf "%s\n" "-x release/csv2: true"; fi'
-x release/csv2: true
```

所以 Windows 也取了 `BIN_NAME=csv2`。（`cp` 到 `csv2` 時 MSYS 又自動補上 `.exe`，封存裡的檔名因此看起來是對的，
這一層掩蓋了上一層。）所有 `[[ $BIN_NAME == csv2.exe ]]` 的分支都被跳過：DLL 收錄、拒絕匯入 Swift DLL 的檢查，
以及「只含系統目錄的 PATH」驗證——驗證用的是完整 PATH，而 6.4.2 的 runtime 就在上面，於是缺 DLL 也照樣通過。
這是 b19d381 本身的缺陷，PD 時代的判斷順序在 SR 之前沒有後果，因為那時兩個分支做的事一樣。

修法：依 `uname -s` 決定檔名，不依「哪個檔案存在」；Windows 上就是 `csv2.exe`，找不到才報錯。並加一個測試釘住
「Windows 不會取到 BIN_NAME=csv2」。

The DLL bundling added in b19d381 never ran on Windows. release.zsh picked
the binary with `[[ -x release/csv2 ]]` first, and MSYS/Cygwin zsh answers
that true for csv2.exe, so Windows took BIN_NAME=csv2 and skipped every
csv2.exe branch: the bundling, the refusal of Swift DLL imports, and the
System32-only verification. MSYS's cp then appended .exe on the copy, so the
archive's file name looked right. A trial run in a clean worktree exited 0,
said "verified", and shipped no DLL. Fix: choose the name from `uname -s`,
not from which file exists, and pin it with a test.

**2026-11-11 追記三：README 與 scoop notes 的分界寫錯了。** 兩份 README 與 `scoop/csv2.json` 寫「2026-11-06 以後
的建置完全不需要 Swift」。SR 還沒推上去時，上游在 2026-11-07 打了 v0.2.1 並發布，它是在那之後建置的，Windows 封存
卻仍是動態連結：rebase 時上游的 README 寫著「v0.2.1 was built with Swift 6.4.2」、scoop notes 寫著
`csv2 0.2.1  was built with Swift 6.4.2  -> needs Runtimes\6.4.2\usr\bin on PATH`。日期描述的是「SR 寫好的那一天」，
不是「SR 進入 release 的那一天」，而兩者之間隔著一個 release。改成以版本為界：v0.2.1 之後的 release 不需要
Swift，v0.2.1 以前（含）需要。README 保留了錯誤寫法的說明。分界只能用版本寫，因為只有 tag 決定一份 release 帶不帶
某個 commit。

The two READMEs and the scoop notes said a build "made on or after
2026-11-06" needs no Swift. Upstream tagged and shipped v0.2.1 on 2026-11-07,
before SR was pushed, and its Windows archive is dynamic. The date named the
day SR was written, not the release it entered. The line is now drawn by
version: releases after v0.2.1 need no Swift. Only a tag decides whether a
release carries a commit, so only a version can draw that line.

## SX. 無法從無到有建立只有標頭的 `.csv2`；`-mid` 的拒絕也沒有指出既有的 `-r -t -o` 複製路徑（2026-11-14 修正，T361a–k）

來源：com-openfarm-M4（openfarm-com `d94e773`）經 Multissh-M4 轉達（2026-11-14）。LiveFiles 的 `auth.csv2` 一開始
只有標頭；它想用 csv2 建立這個檔，三種寫法都被拒絕，最後改用 `cp` 一份追蹤中的範本
（`setup/livefiles-samples/auth.csv2.sample`）。Multissh-M4 在 GCP VM 上遇到同一件事，當時用了 `printf`。

M4 親手重現（範本 `tmpl.csv2` 內容為 `user,hash` 與 `string,string` 兩列標頭、零筆資料）：

```
$ csv2 --version
csv2 0.2.2 (v0.2.2 / 1f3be1c5)
$ csv2 -mid 1,2 -t -i tmpl.csv2 -o new.csv2
csv2: -mid 1: this file has no data records at all, so no window can start there
csv2：-mid 1：這個檔案完全沒有資料紀錄，因此沒有任何視窗能從那裡開始
rc=1
$ csv2 -mid 1,2 -t --headers 2 -i tmpl.csv2 -o new.csv2          # 同上，rc=1
$ cp tmpl.csv2 auth.csv2.sample
$ csv2 -mid 1,2 -t -i auth.csv2.sample -o new.csv2
csv2: the input has 0 header row(s) and …/new.csv2 declares 2 by its suffix. csv2 will not convert between them: …
rc=1
$ csv2 -append 'a,b' -i missing.csv2 --in-place
csv2: missing.csv2 does not exist; -append will not create a file with no header row
rc=1
```

**但回報的「沒有辦法」不完全成立**：只要有範本，`-r -t -o` 已經能寫出只有標頭的檔，回報者沒有試到：

```
$ csv2 -r -t --headers 2 -i auth.csv2.sample -o auth.csv2; echo rc=$?
rc=0                                       # 與範本逐位元組相同；umask 077 下為 -rw-------
$ printf 'user,hash\nstring,string\n' | csv2 -r -t --headers 2 -si -o p.csv2   # stdin 亦可，rc=0
$ csv2 -append 'x,x' -i auth.csv2 --in-place && csv2 -update 1:1 bob -i auth.csv2 --in-place
$ cat auth.csv2
user,hash
string,string
bob,x
```

**真正的缺口有兩個**：
1. **沒有範本時，無法讓 csv2 寫出標頭。** 唯一的入口是自己寫出標頭文字（`printf` 或範本檔），也就是標頭名稱裡的
   逗號與引號仍由呼叫端處理——全域 CLAUDE.md 的寫入規則正是禁止這件事。
2. **能用的路徑找不到。** `-mid` 對只有標頭的檔案的拒絕本身沒錯（沒有第 1 筆可以開始），但訊息沒有提到
   `-r -t -o` 可以複製標頭；README 也沒有「只複製標頭」的範例。回報者讀了訊息與 README 仍然繞去 `cp`。

**影響**：沒有錯誤的資料；是拒絕與找不到路徑。代價是呼叫端退回 `cp` 或 `printf`，後者正是這個工具要取代的做法。

**待決定（使用者）**：(a) 只補文件與 `-mid` 的提示，指向 `-r -t -o`；或 (b) 另加一個從欄名建立檔案、由 csv2 負責
引號的寫法（拼法未定，例如 `-new`）。(b) 需要設計：`.csv2` 第二列（型別）要怎麼給、與 `-t`／副檔名規則如何一致。

**決定與修正（2026-11-14）**：使用者選 (b)，並選「一列標頭一個參數」：`csv2 -create 'user,hash' '使用者,雜湊' -o auth.csv2`。
（上面「第二列（型別）」是記錄時的誤解：`.csv2` 的第二列是繁體中文標題。）設計見 plan.md 第 13 階段：`-o` 的副檔名決定
列數；空標題、重複的英文標題、欄數不等及含冒號的標題都拒絕；絕不取代既有檔案（POSIX 用 link(2)，
無法建立硬連結時拒絕）；不相容的旗標逐一點名拒絕。README 兩個語言版本加了一節，
並寫出「用 `-r -t -o` 複製範本的標頭」這條既有路徑，補上第 2 個缺口。M4 整套測試 1596/0/1。

There is no way to create a header-only .csv2 from nothing: -mid refuses a
file with no data records, the 0-to-2 header conversion is refused, and
-append will not create a file. But the report's "no way at all" is not
quite true: with a template, `csv2 -r -t --headers 2 -i T -o f.csv2` already
writes a byte-identical header-only file (stdin works too), and it honours
the umask. The gaps are that csv2 cannot write a header from field names
itself, so the caller still quotes them, and that neither the -mid refusal
nor the README points to the -r -t -o path. Decision pending: document the
existing path only, or add a create verb.

## SY. `-append`／`-insert` 的 ROW 少了收尾引號時，訊息說「第 1 筆」並建議 `--truncate-partial`，而那個旗標與 `-append` 併用會被拒絕（2026-11-27 修正，T365）

來源：實作 `-create`（第 13 階段）時，M4 親手發現。

```
$ csv2 --version
csv2 0.2.2 (v0.2.2 / 1f3be1c5)
$ printf 'a,b\n1,2\n' > f.csv
$ csv2 -append 'x,"y' -i f.csv --in-place
csv2: record 1: the input ends inside a quoted field -- the closing quote is missing. The record is incomplete; pass --truncate-partial to discard it.
csv2：第 1 筆：輸入在引號欄位內就結束了——缺少收尾的引號。該紀錄不完整；要丟棄它請給 --truncate-partial。
rc=1
$ csv2 -append 'x,"y' -i f.csv --truncate-partial --in-place
csv2: --truncate-partial is refused with -append, whatever the file contains: …
rc=1
```

**成因**：`parseRowLiteral`（src/Ops.swift）把 ROW 交給讀檔用的解析器，它的錯誤原文描述的是「檔案」：「第 1 筆」指的是 ROW
本身而不是檔案的第 1 筆，而 `--truncate-partial` 是丟掉檔案撕裂尾巴的旗標。

**影響**：拒絕是對的，檔案沒有被動到；錯的是訊息把人指向檔案的第 1 筆，並建議一個接著就會被拒絕的旗標。

**修正**：`parseRowLiteral` 現在明確指出交入的 ROW 缺少收尾引號，請修正參數；不再指出檔案的第 1 筆，
也不建議無法併用的 `--truncate-partial`。T365 檢查兩個動詞的診斷與原檔未變。

When -append's or -insert's ROW is missing its closing quote, the message is
the file parser's: it says "record 1" (meaning the argument, not the file's
first record) and suggests --truncate-partial, which -append then refuses.
The refusal itself is right and the file is untouched. Fixed on 2026-11-27:
the diagnostic names the supplied ROW and asks for its closing quote, without
suggesting --truncate-partial. T365 covers both verbs and unchanged input.

## SZ. `-log` 指向 `--value-file` 時，log 先寫進值檔，那一格被寫成「原值＋一整行 log」，值檔也被改掉，rc=0（2026-11-15 修正，T361l）

來源：2026-11-15 有人在 M4 未提交的 `-create` 工作上做了修正（不是 csv2-M4 這個 session；使用者 2026-11-18 決定保留），
修正與 T361l 一起出現，**但沒有先記在這裡**。2026-11-18 由 csv2-M4 在已發行的 0.2.2 上親手重現並補記。

```
$ csv2 --version
csv2 0.2.2 (v0.2.2 / 1f3be1c5)
$ printf 'a,b\n1,2\n' > a.csv; printf 'original payload' > value
$ csv2 -update 1:2 --value-file value -log value -i a.csv --in-place; echo rc=$?
rc=0
$ cat a.csv
a,b
1,"original payload2026-11-18T11:56:37.157+08:00 INFO  csv2 -update 1:2 --value-file value -log value -i a.csv --in-place
"
$ cat value          # 值檔本身也多了三行 log
original payload2026-11-18T11:56:37.157+08:00 INFO  csv2 -update …
… INFO  update 1:b: "2" -> "original payload…"
… INFO  wrote 1 records, 2 fields, atomic rename OK
```

**成因**：log 在讀取值檔之前就已開啟並寫入第一行；`refuseLogAliases` 檢查了 log 與輸入、輸出是否同一檔，沒有檢查 `--value-file`。

**影響**：資料損毀且 rc=0：寫進儲存格的值不是呼叫端給的值，而值來源本身也被改寫。

**修正**：`refuseLogAliases` 多檢查 `--value-file`（以 `sameFile` 判斷，`./value` 這類別名也算），拒絕並以 rc=1 結束，什麼都不寫。
T361l 斷言：拒絕、值檔與輸入檔逐位元組未變。

-log naming the --value-file: the log's first line is appended to the value
file before it is read, so the cell receives the payload plus a log line, the
value file itself is rewritten, and the run exits 0. Fixed by refusing the
alias in refuseLogAliases (T361l). The fix was made on 2026-11-15 by someone
other than csv2-M4 without an entry here; reproduced on released 0.2.2 and
recorded on 2026-11-18.

## TA. `--version`／`--help` 在解析時立即結束，因此夾在 `-create` 旁邊時，驗證被跳過、rc=0、什麼都沒建（2026-11-15 修正，T361m；未出貨）

來源：同 SZ，2026-11-15 的那次修正，未先記錄；2026-11-18 由 csv2-M4 補記。只影響尚未出貨的 `-create`。

在修正前的 `-create` 實作裡，`--version` 與 `--help` 在 `parseArgs` 中直接 `exit(0)`，因此 `csv2 -create a,b -o m.csv --version`
印出版本、rc=0、沒有建立 `m.csv`，也沒有說 `-create` 不能與它併用。

**修正**：兩者改為記下 `informationalFlag`，解析完整條命令列後才印出；有 `-create` 時先跑 `validate`，因此它們會被逐一點名拒絕
（T361m）。**附帶的行為改變**：因為解析不再在 `--version` 處停下，後面的未知旗標現在會被拒絕：

```
$ csv2 --version -bogus            # 0.2.2
csv2 0.2.2 (v0.2.2 / 1f3be1c5)
rc=0
$ ./release/csv2 --version -bogus  # 修正後
csv2: unknown flag -bogus; run csv2 --help
rc=1
```

--version and --help exited inside parseArgs, so beside -create they skipped
validation and exited 0 with nothing created. They now print after the whole
command line is parsed and, with -create, after validate (T361m). Side
effect: an unknown flag after --version is now refused instead of ignored.

## TB. 無標頭 CSV 的平行搜尋讀取不存在的標頭而崩潰（2026-11-27 修正，T362）

對約 20 MB 的無標頭 CSV 執行 `--headers 0 --build-index` 後，再用預設門檻搜尋會進入平行路徑。
該路徑以 `headers[0]` 決定欄數，但標頭陣列為空，於是以 133 結束；單執行緒搜尋則正常。
現在 `--headers 0` 明確退回單執行緒，並在 `-debug` 指出理由。T362 比對 CSV 與 CSV2 的搜尋輸出。

Headerless CSV could enter parallel search through an index and trap on
headers[0]. It now explicitly falls back to the single-threaded scan; T362
checks both suffixes, matching output and the reported fallback reason.

## TC. Markdown 寫入失敗留下本次備份，阻止修好權限後重試（2026-11-27 修正，T363）

經 symlink 編輯位於不可寫目錄的 Markdown 時，備份可在連結旁建立，但目標旁的暫存檔無法建立。
原程式留下 `.bak`，恢復權限後重試便因備份已存在而失敗。現在失敗時清理本次備份與暫存檔，
成功時保留備份；原有備份仍拒絕覆寫且不會被清理。T363 驗證失敗、重試及備份位元組；權限可被
略過或無法建立 symlink 的環境明確略過此權限案例。

Failed Markdown publication left a new backup behind and blocked retry.
The driver now rolls back its own backup and temp file on failure. T363
checks permission failure, retry and preservation of existing backups.

## TD. A1 位址驗證在紀錄號加上標頭列數時溢位（2026-11-27 修正，T364）

`-get '9223372036854775807:1 [A2]'` 原本會在加上標頭列數時溢位，以 133 結束。現在使用
`addingReportingOverflow`，以一般錯誤說明超出試算表列號範圍。T364 涵蓋讀取、更新與清空儲存格，
確認以 1 拒絕且輸入不變。

A decorated Int.max record address trapped when adding the header count.
Overflow is now checked and reported as an ordinary refusal; T364 checks
read and edit verbs and confirms that the input stays unchanged.

### 2026-11-27 驗證範圍 / Verification scope

SY 與 TB–TD 的新增回歸案例已在 macOS 與 aarch64 Linux guest 執行。guest 的 root 會略過
T363 權限案例，因此另以現有的 dev（uid 100）執行，確認失敗清理、修復後重試及既有備份保留。
macOS 完整套件完成；guest 原完整套件最後紀錄停在 T212，未取得總結，所以本次 guest 的結果是
獨立回歸案例與既有跨平台輸出比對，不能視為 guest 完整套件通過。

The new SY and TB–TD regressions ran on macOS and aarch64 Linux. T363 was
also run as the guest's existing dev user, since root bypasses directory
permissions. The macOS full suite completed. The guest full-suite log stopped
at T212 without a summary; guest evidence covers the targeted regressions
and existing cross-platform output comparisons, not a completed full suite.

---

## 2026-12-01：agy 的程式碼審查（374ad3a）——事後補記 / backfilled

來源：另一個 agent（agy）在 2026-12-01 審查並直接修正、提交為 374ad3a（以使用者帳號署名），
**沒有先記在這裡**，測試編號用了已屬於 RG 的 T325。M4 在同日逐條以已發布的 **csv2 0.2.3**
（`v0.2.3 / f85591b8`）重現，記錄如下；測試改編為 T366a–p。底下每一條的「0.2.3」輸出都是
2026-12-01 親手執行的結果。

Source: another agent (agy) reviewed and fixed these directly in 374ad3a on
2026-12-01, without recording them here first, and numbered its tests T325,
which RG already used. M4 reproduced each one against released csv2 0.2.3 the
same day; the tests are renumbered T366a–p.

共用素材 / shared fixture：`printf 'a,b\n1,2\n3,4\n' > base.csv`

## TE. `-insert`／`-append` 的列不經過同一趟的 `-hash`／`-encrypt`，明文存進受保護的欄位，rc=0（2026-12-01 修正，T366e、T366o）

```
$ csv2 -insert 1 'k,secretval' -hash b -i base.csv -o o2.csv     # 0.2.3
rc=0
$ cat o2.csv
a,b:hash
k,secretval
1,d4735e3a…
$ csv2 -append '3,plain' -hash secret -i f.csv -o z.csv           # 0.2.3, f.csv = id,secret
rc=0  → 第 3 筆 / record 3: 3,plain
```

**影響**：標頭宣告該欄已雜湊，但新列是明文——這是本工具最不該發生的那一類：成功結束、輸出看起來合法、
秘密留在檔案裡。現在插入與追加的列也套用同一個轉換（`applyTransform`）。

Rows added by -insert/-append skipped the run's own -hash/-encrypt, so a
column declared `:hash` held plaintext, at rc=0. They are now transformed too.

## TF. `-add-column` 與 `-insert`／`-append` 併用時，字面列以舊欄數寫進新形狀的檔案，rc=0（2026-12-01 修正，T366c、T366d）

```
$ csv2 -add-column 3 c -append 'x,y' -i base.csv -o o1.csv       # 0.2.3
rc=0
$ cat o1.csv
a,b,c
1,2,
3,4,
x,y
```

輸出不再是合法的 `.csv`（欄數不等）。字面列該符合舊形狀還是新形狀無法判斷，現在比照 `-delete-column`
直接拒絕，請分成兩道指令。

-add-column with -insert/-append wrote the literal row with the old field
count. Now refused, like -delete-column.

## TG. `-append` 讓越界的 `-update` 靜默消失，rc=0（2026-12-01 修正，T366f）

```
$ csv2 -update 3:1 NEW -append '5,6' -i base.csv -o o3.csv       # 0.2.3, 2 records
rc=0
$ cat o3.csv
a,b
1,2
3,4
5,6
```

越界檢查在追加之後才做，於是 `total` 已經包含追加列，`-update 3` 被放行，卻沒有任何一筆被更新。
現在先檢查、後追加。

The range check ran after the appends had raised the record count, so an
out-of-range -update passed and changed nothing. The check now runs first.

## TH. 無標頭檔案上 `-update` 指定不存在的欄號，以 133 崩潰（2026-12-01 修正，T366g）

```
$ printf 'line1\nline2\n' > plain
$ csv2 -update 1:99 foo -i plain -o plain_out                     # 0.2.3
rc=133
```

現在以一般錯誤說明該筆只有幾欄。/ Now an ordinary refusal naming the field count.

## TI. `-tail N -contains X --filter` 輸出不符合的紀錄（2026-12-01 修正，T366h）

```
$ csv2 -tail 2 -contains NOTPRESENT --filter -i base.csv          # 0.2.3
1,2
3,4
rc=0
```

`-tail` 的環狀緩衝在結尾直接輸出，沒有經過搜尋判斷。現在與一般路徑共用 `processRecord`。

The -tail ring was emitted without the search test. It now goes through the
same per-record path.

## TJ. 讀 Markdown 時裁掉全形空白等 Unicode 空白，並猜測儲存格結尾孤立反斜線的意思（2026-12-01 修正，T366i、T366j）

```
$ printf 'a,b\n1,\xe3\x80\x80中文\xe3\x80\x80\n' > u.csv
$ csv2 -r -t -md -i u.csv -o u.md && csv2 -get 1:2 -i u.md        # 0.2.3
中文                      ← 前後的 U+3000 不見了 / both U+3000 gone
$ printf '|a|b|\n|---|---|\n|foo\\ |bar|\n' > bs.md && csv2 -r -i bs.md
foo\,bar
rc=0
```

儲存格只裁 ASCII 空白與 TAB；`-md` 從不寫出孤立的結尾反斜線，遇到就拒絕，不猜。

Cells were trimmed of Unicode whitespace, losing U+3000 data; a lone trailing
backslash was kept as a guess. Only ASCII space/tab are trimmed now, and the
backslash is refused.

## TK. Markdown 就地 `-add-column`（preserve 樣式）保留舊的分隔列，表格少一欄，rc=0（2026-12-01 修正，T366k）

```
$ printf '|a|b|\n|---|---|\n|1|2|\n' > add.md
$ csv2 -add-column 3 c -md -t -i add.md --in-place                # 0.2.3
rc=0
$ cat add.md
|a|b|c|
|---|---|
|1|2||
```

標頭換了形狀時，原本的分隔列不再適用，改用新的。/ The old separator is kept only when the header is unchanged.

## TL. `--filter` 與編輯動詞併用、沒有 `-contains` 時被靜默忽略（2026-12-01 修正，T366l）

```
$ csv2 -update 1:1 X --filter -i base.csv -o o4.csv               # 0.2.3
rc=0
```

`--filter needs -contains` 原本對有編輯動詞的命令放行。現在一律拒絕。

## TM. 資料引數恰好是 `json` 時，錯誤訊息改成 JSON 格式（2026-12-01 修正，T366m）

```
$ csv2 -contains json -i missing.csv                              # 0.2.3
{"error":{"code":"not-found","message":"cannot open input file: missing.csv",…}}
rc=1
```

判斷 `--json` 時把每個引數都當旗標正規化，搜尋詞 `json` 也算。現在只比對 `--` 之前、拼寫完全是
`--json`／`-json`／`--json-ascii`／`-json-ascii` 的引數，而 `--json-ascii` 的錯誤也改用 ASCII。

## TN. `-hash` 取代了 log 的遮蔽集合，使既有受保護欄位的值明文寫進 log（2026-12-01 修正，T366n）

```
$ printf 'id,secret:hash,email\n1,deadbeef,a@b.c\n2,cafebabe,d@e.f\n' > red.csv
$ csv2 -hash email -delete 1 -i red.csv -o red_out.csv -log red.log   # 0.2.3
rc=0
$ grep -c deadbeef red.log
1
```

`redactedColumns = Set(...)` 改為 `formUnion`，`-encrypt`、`-decrypt` 同理。

## TO. 結尾引號後緊接孤立 CR，CR 被當成已關閉欄位的資料，rc=0（2026-12-01 修正，T366a；T366b 為欄位開頭 CR 的防護）

```
$ printf 'a,b\n"foo"\r,bar\n' > cr1.csv
$ csv2 -get 1:1 -i cr1.csv | od -c                                # 0.2.3
f o o \r \n
```

結尾引號後只能接分隔符或換行；現在指出 0x0d 並拒絕。

## TP. `-md` 遇到非 UTF-8 位元組改為拒絕，不再換成 U+FFFD（2026-12-01 行為改變，T164d）

0.2.3 的 `-md` 會把非 UTF-8 位元組換成 U+FFFD，README 也照實寫了（舊 T164d）。agy 改成與 `--json`
一樣拒絕：替換會靜默遺失位元組。這是**刻意的行為改變**，不是缺陷修正；README 已同步。

-md now refuses non-UTF-8 bytes instead of substituting U+FFFD, like --json.
A deliberate behavior change; the README says so.

## TQ. log 記錄的命令列把 `--` 之後的值明文寫出（2026-12-01 修正，T366p）

```
$ csv2 -update 1:2 -- -SECRETV -i base.csv -o l1.csv -log l1.log  # 0.2.3
$ grep 'csv2 -update' l1.log
… INFO  csv2 -update 1:2 <value> -SECRETV -i base.csv …
```

佔位符落在 `--` 上，真正的值印在後面。現在 `--` 照記、其後的值記成 `<value>`；`-update-where`、
`-insert`、`-append`、`-add-column` 的值同理。（`update 1:b: "2" -> "-SECRETV"` 那一行是未受保護欄位的
既有設計，不在此列。）

## TR. 374ad3a 中沒有個別重現、也沒有專屬測試的其他修正

以下是 agy 在同一個 commit 裡改的，M4 讀過 diff、完整套件通過，但當時**沒有**在 0.2.3 上逐條重現，
也沒有專屬測試。2026-12-04 補上專屬案例，對應與驗證界線見本節末尾；沒有回頭逐條重跑 0.2.3。

- index：拒絕尾端有多餘位元組、偏移量越界或非遞增、標頭結束位置超過檔案大小的 sidecar；寫 index 改用
  隨機後綴與排他開檔，並沿用資料檔的權限。
- Windows：`_wstat64`／`_waccess` 處理非 ASCII 路徑；append 描述子加 `_O_BINARY`；`ensureBinaryMode`
  只設定傳入的描述子；追加開檔改為 `OPEN_EXISTING`。
- 訊號：父行程忽略的訊號（如 nohup 的 SIGHUP）維持忽略；`forgetTemp` 在交換指標時遮蔽訊號。
- `copyMode` 不再複製 setuid／setgid／sticky 位元。
- ChaCha20 區塊計數器超過 2^32 時以 precondition 終止，不再回繞重用金鑰流。
- 平行搜尋：`--truncate-partial` 退回單執行緒；規劃期間檔案變短時報錯。
- Markdown：剝除開頭 BOM；分隔列欄數必須等於標頭欄數；`-md` 的標頭也拒絕非 UTF-8。
- 位址宣稱：同一命令中多個帶裝飾的位址全部驗證，不只最後一個。
- `-delete` 的 log 在有位址標頭時用它命名欄位。
- 顯示寬度：DEL 與 C1 控制字元寬度為 0。
- log 檔寫不進去時的 stderr 警告不再帶時間戳與 `WARN`，與其他警告同形。

Other changes in 374ad3a that M4 read and the full suite covers, but that were
neither reproduced on 0.2.3 nor given a dedicated test: index sidecar
validation and temp-file hardening, Windows wide-char stat/access and binary
mode, preserving ignored signals, signal-safe forgetTemp, no setuid bits in
copyMode, a ChaCha20 counter precondition, parallel-search declines, Markdown
BOM and separator-width checks, validating every decorated address, column
names in -delete's log, zero width for DEL/C1, and the log-file warning's
format.

### Dedicated coverage added 2026-12-04 / 2026-12-04 補上的專屬涵蓋

| Contract / 合約 | Test / 測試 |
|---|---|
| Checksum-valid malformed index: trailing bytes, header end beyond EOF, out-of-bounds and decreasing offsets; refusal and correct fallback / 檢查碼有效的畸形索引：尾端多餘位元組、標頭越界、格點越界與倒退；拒絕並正確退回掃描 | `test/test_csv2.zsh` T367 |
| Markdown BOM, mismatched separator width, invalid UTF-8 header; every decorated address; delete log column name; log warning format; truncate-partial serial fallback / Markdown BOM、分隔列欄數、非法 UTF-8 標頭；全部裝飾位址；刪除日誌欄名；日誌警告格式；truncate-partial 退回序列 | T368 |
| Unicode stat/access paths, append to existing files only, LF/CRLF and Ctrl-Z preservation, writing a file leaves stdout's CRT mode alone / Unicode stat/access 路徑、追加限既存檔案、保留 LF／CRLF 與 Ctrl-Z、寫檔不改 stdout CRT 模式 | `test/TRChecks.swift`, invoked by T212 through `verifications/module_api.zsh` / 由 T212 經 module_api 呼叫 |
| Ignored SIGHUP survives temp registration, pointer cleared after cleanup, special permission bits excluded / 註冊暫存檔後仍忽略 SIGHUP、清理後指標歸零、不複製特殊權限位元 | `TRChecks.swift`, POSIX branches only / 僅 POSIX 分支 |
| Index sidecar inherits private 0600 permissions; exclusive open refuses an existing file / 索引 sidecar 沿用私有的 0600 權限；排他開檔拒絕既存檔案 | `TRChecks.swift`; mode assertion POSIX only / 權限斷言僅 POSIX |
| ChaCha20 final counter permits one block but traps on the next; DEL/C1 zero width / ChaCha20 最後計數器允許一個區塊、下一個觸發 trap；DEL／C1 零寬 | `TRChecks.swift` plus a separate overflow process / 加上獨立溢位行程 |
| Random exclusive index temp creation, signal-mask ordering, short-read refusal during chunk planning / 隨機排他索引暫存檔、訊號遮蔽順序、區塊規劃短讀拒絕 | T369 source guards, not runtime race reproductions / 原始碼檢查，非執行期競態重現 |

The internal harness is built with native Swift 6 and warnings as errors. If swiftc is absent, T212's existing
explicit skip also means these internal checks were not run. On musl CI the CLI checks use the musl binary;
the internal harness uses the runner's native toolchain. Windows-specific branches require a Windows run.
Adversarial race timing still needs separate runtime evidence; static guards alone do not establish race safety.

內部測試使用原生 Swift 6 建置，警告視為錯誤；若沒有 swiftc，T212 既有的明確略過也代表內部檢查未執行。
musl CI 的 CLI 案例使用 musl 執行檔，內部測試則用 runner 原生工具鏈。Windows 專屬分支仍須 Windows 實跑。
刻意安排的競態時序仍需各自的執行期證據；靜態防護檢查本身不證明競態安全性。

Validation on 2026-12-04 / 2026-12-04 驗證：macOS 完整套件通過；Linux guest 完成建置、12 組
跨平台位元組比對與第一版內部測試，但完整套件停在 T212 的 SwiftPM 空套件探測，已中止該次執行。
最後補上的 sidecar 權限斷言當時只有 macOS 執行結果。

CI validation update (2026-12-04, checked 2026-12-08) / CI 驗證更新（2026-12-04 執行，2026-12-08 核對）：
修正 TT、TU、TV 後，於 `b8534a1`（GitHub Actions run `47237934531`）**全部 8 個平台**通過完整測試與
`TRChecks.swift`：`macos-arm64`、`macos-x86_64`、`linux-x86_64-glibc`、`linux-x86_64-musl`、
`linux-aarch64-glibc`、`linux-aarch64-musl`、`windows-x86_64` 與 `windows-arm64`（包含 Windows 專屬分支
與 Linux/macOS 的 sidecar `0600` 權限斷言）。
After fixing TT, TU, and TV, commit `b8534a1` (GitHub Actions run `47237934531`) passed the full test suite and
`TRChecks.swift` on all 8 platforms (`macos-arm64`, `macos-x86_64`, `linux-x86_64-glibc`, `linux-x86_64-musl`,
`linux-aarch64-glibc`, `linux-aarch64-musl`, `windows-x86_64`, and `windows-arm64`), closing the Linux POSIX
sidecar-mode and Windows CI verification gaps.

## TS. `publish.zsh` 的 `TRAPEXIT` 在每個 `$(...)` 結束時都會執行，上傳第一個 asset 後就刪掉讀回目錄，v0.2.4 發布中止（2026-12-02 發現並修正；dbfc5db 帶入，未出貨）

來源：使用者執行 `./publish_matrix.zsh 0.2.4 --publish`，M4 同日以最小腳本重現。

```
$ ./publish_matrix.zsh 0.2.4 --publish
    draft release 465479678
./publish.zsh:414: no such file or directory: /var/folders/…/T/tmp.QeCrkZybY8/csv2-0.2.4-linux-aarch64-glibc.tar.zst
publish.zsh: a command failed and errexit stopped the run …
```

重現（zsh 5.9，macOS）：

```
typeset -a TMP_PATHS
TRAPEXIT() { local p; for p in $TMP_PATHS; do rm -rf -- "$p"; done }
d=$(mktemp -d); TMP_PATHS+=("$d")
x=$(echo hi)
[[ -d $d ]] || print "after \$(...): dir DELETED"     ← 印出 / printed
```

dbfc5db 把暫存清理改成頂層的 `TRAPEXIT`。zsh 的 `$(...)` 與 `( )` 是子 shell，結束時同樣執行
`TRAPEXIT`，於是 `asset_id=$(gh api … --input "$f")` 一結束，`rtmp` 就被刪了，下一行把讀回的
asset 寫進不存在的目錄。草稿 release 已建立、只有 1 個 asset，Formula 與 scoop 都沒被改寫。

**修正**：`TRAPEXIT` 開頭加上 `(( ZSH_SUBSHELL )) && return 0`，只在主 shell 結束時清理。
以同一份最小腳本驗證：`$(...)` 與 `( )` 之後目錄仍在，主 shell 結束後目錄被刪除。沒有自動化測試：
`publish.zsh` 只在發布時執行，而它的每一條路徑都會碰 GitHub。

dbfc5db moved publish.zsh's temp cleanup into a top-level TRAPEXIT. zsh runs
TRAPEXIT when a `$(...)` or `( )` subshell exits too, so the first asset
upload's command substitution deleted the read-back directory and the v0.2.4
publish stopped after creating a draft with one asset. TRAPEXIT now returns
at once when ZSH_SUBSHELL is non-zero; verified with the same minimal script.
No automated test: publish.zsh only runs against GitHub.


## TT. `verifications/module_api.zsh` 的空 SwiftPM 探測沒有逾時保護，Linux guest 卡在 `swift build` 時 T212 永久停滯（2026-12-04 修正，T370）

來源：2026-12-04 驗證 `d0d72bc`（TR 補測）時，Linux guest 完整測試套件停在 T212 的空 SwiftPM 探測而被迫中止（見上方 TR 驗證紀錄）。

```
# 模擬一個掛住的 swift 放在 PATH 前方：
$ mkdir -p /tmp/tt_fake && printf '#!/usr/bin/env zsh\nsleep 30\n' > /tmp/tt_fake/swift && chmod +x /tmp/tt_fake/swift
$ PATH="/tmp/tt_fake:$PATH" ./verifications/module_api.zsh
# 修正前：空套件探測沒有逾時，整支 T212 一直等下去直到被強制中止
```

**成因**：`verifications/module_api.zsh` 的 `spm_probe` 原意是「SwiftPM 在該環境跑不起來時乾淨 `SKIP`」，讓 `swiftc` 編譯的 `CSV2Core` 與 `TRChecks` 仍能完成並回報；但它只處理 `swift build` **以非零結束**的情況，沒有處理 `swift build` 在無網路／低記憶體的 Linux guest 上**掛住不返回**的情況。

**影響**：整個 `./test/test_csv2.zsh` 在 T212 卡死，連帶讓後段測試無法執行。

**修正**：在 `verifications/module_api.zsh` 加入純 zsh、不依賴外部 `timeout(1)`（macOS 原廠沒有）的 `run_with_timeout`，包住 `spm_probe` 的 `swift build`（預設 `CSV2_SPM_PROBE_TIMEOUT=60` 秒，可由環境變數覆寫）。逾時時先送 `SIGTERM`、兩秒後送 `SIGKILL`，回傳 `124` 並印出符合 T212 判別規則的 `SKIP  SwiftPM empty probe timed out ... so the SPM path is unchecked`（附帶 log 尾行）。T370a–b 直接抽取並驗證 `run_with_timeout` 的正常回傳與逾時中止行為。

`verifications/module_api.zsh` ran the empty `spm_probe` `swift build` with no timeout, so when SwiftPM stalled on the offline Linux guest (2026-12-04 validation of `d0d72bc`), `T212` hung indefinitely instead of taking the `SKIP` branch. Fixed with a pure-zsh `run_with_timeout` helper (default `CSV2_SPM_PROBE_TIMEOUT=60`, portable across macOS/Linux/busybox/MSYS2 with no `timeout(1)` dependency) that terminates a stalled probe and reports an explicit `SKIP ... SPM path is unchecked` line; verified by T370a–b.

## TU. Windows CI 的 `module_api_win.bat` 以反斜線路徑呼叫 `zsh.exe "%~dp0module_api.zsh"`，導致 T212 找不到 `src/Platform.swift`（2026-12-04 修正）

來源：2026-12-04 `d0d72bc` 首次啟用 Windows 完整測試 CI（run `47221944341`），`windows-x86_64` 與 `windows-arm64` 皆於 T212 失敗：`FAIL T212 missing src/Platform.swift`。

```
# module_api_win.bat 第 13 行已 cd /d "%~dp0.." 切到 repo 根目錄，
# 但第 66 行傳入 Windows 反斜線路徑：
zsh.exe "%~dp0module_api.zsh"   # $0 = D:\a\csv2\csv2\verifications\module_api.zsh
# MSYS2 zsh 的 ${0:A:h:h} 不把反斜線視為路徑分隔符，解出的 ROOT 不是 repo 根目錄。
```

**修正**：`verifications/module_api_win.bat` 第 66 行改傳 POSIX 相對路徑 `zsh.exe verifications/module_api.zsh`（第 13 行已位於 repo 根目錄）。

In `verifications/module_api_win.bat`, passing `"%~dp0module_api.zsh"` gave MSYS2 `zsh.exe` a backslash Windows path, breaking `ROOT=${0:A:h:h}` and causing `T212` to fail with `missing src/Platform.swift` on Windows CI (`47221944341`). Fixed by passing `verifications/module_api.zsh` from the repo root (`cd /d "%~dp0.."`).

## TV. T229／T320 以 `ln -s` 成功與否取代 `HAVE_SYMLINKS`，在 Windows MSYS2 上複製檔案並失敗（2026-12-04 修正）

來源：2026-12-04 `d0d72bc` Windows 完整測試 CI（run `47221944341`），`T229d`/`T229e`/`T320b`/`T320c` 在 `windows-x86_64` 與 `windows-arm64` 皆失敗，而同一趟裡使用 `(( HAVE_SYMLINKS ))` 的 `T43h`/`T129a-d`/`T130a-c`/`T337`/`T363` 皆正確略過。

**成因**：MSYS2 未啟用原生 symlink 時，`ln -s` 會**複製檔案**並以 rc=0 結束，所以 `if ln -s ...` 誤判系統支援 symlink，後續斷言 symlink 未被取代且目標檔被改寫全部失敗。

**修正**：`test/test_csv2.zsh` 的 T229 條件改為 `if (( HAVE_SYMLINKS )) && ln -s ...`，與其他所有 symlink 測試共用同一份執行期探測。

`T229`/`T320` tested `if ln -s ...` instead of `(( HAVE_SYMLINKS ))`; on MSYS2 without native symlinks `ln -s` copies the file and exits 0, causing `T229d`/`T229e`/`T320b`/`T320c` to fail on Windows CI (`47221944341`). Fixed to guard with `(( HAVE_SYMLINKS ))`.

## TW. 把 ugrep 當成 `grep` 時，測試有三項失敗：兩項是樣式方言，一項是 ugrep 7.8.5 本身漏比對（2026-12-10 發現）

來源：2026-12-10 另一個專案（multissh）在 VM 上發現 `Test/test_cmake_configure_marker.zsh` 的 grep 樣式中段有 `$`，
GNU／BSD grep 當普通字元，ugrep 當行尾。為確認 csv2 有沒有同類寫法，在 M4 上把 `ugrep` 7.8.5（brew）以 `grep`
之名放在 PATH 最前面跑完整測試：

```
$ ln -s /opt/homebrew/bin/ugrep $S/ugpath/grep
$ env PATH=$S/ugpath:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin zsh -c './test/test_csv2.zsh'
FAIL  T241a set-but-not-counted: T129_MODE_SKIPPED T129_SKIPPED T130C_SKIPPED ...
FAIL  T355 the x86_64 Linux output has a name of its own (got '0', want '1')
FAIL  T357a publish_matrix.zsh no longer sets the EXIT trap this case is about; update T357
```

**T355、T357a：樣式方言。** 兩者都是不帶 `-F` 的 BRE，樣式中段有 `$`：
`grep -c 'measure_parallel_rss_output_linux_$(uname -m).txt'` 與
`grep -q "trap 'rm -rf -- \"\$tmp\"' EXIT"`。BSD grep 把中段的 `$` 當字元，ugrep 當行尾錨點：

```
$ printf 'x measure_parallel_rss_output_linux_$(uname -m).txt y\n' > dl.txt
$ /usr/bin/grep -c 'measure_parallel_rss_output_linux_$(uname -m).txt' dl.txt
1
$ /opt/homebrew/bin/ugrep -c 'measure_parallel_rss_output_linux_$(uname -m).txt' dl.txt
0
```

**T241a：ugrep 7.8.5 的錯誤，不是方言。** `grep -oE '\$\{T[0-9A-Za-z_]*SKIPPED:-0\}'` 在 ugrep 下一筆都抽不出來。
縮到最小的一例如下。觸發條件沒有釐清：都是「帶星號的字元類別後面接一段字串」，但 `PP` 會漏、`PQ` 不會，
類別一個字元都沒吃時也不會；下面「修正」裡另有一個排除式類別的例子同樣漏抓。BSD grep、`ugrep -P` 與 ugrep 7.8.4（Claude Code 內建）都是 1：

```
$ echo aXPP | /opt/homebrew/bin/ugrep -cE 'a[A-Z]*PP'
0
$ echo aXPP | /usr/bin/grep -cE 'a[A-Z]*PP'
1
$ echo aXPQ | /opt/homebrew/bin/ugrep -cE 'a[A-Z]*PQ'
1
$ echo aPP  | /opt/homebrew/bin/ugrep -cE 'a[A-Z]*PP'
1
$ echo aXPP | /opt/homebrew/bin/ugrep -cP 'a[A-Z]*PP'
1
$ /opt/homebrew/bin/ugrep --version | head -1
ugrep 7.8.5 aarch64-apple-darwin27.0.0 +neon/AArch64; ...
```

2026-12-10 查 Genivia/ugrep：master 即 v7.8.5，2026-11-01 之後的 issue（#577–#587）沒有這一條。
**目前只在 macOS arm64 重現**：M4 的 brew 7.8.5（`aarch64-apple-darwin`，`+neon/AArch64`）與 raliclo/ugrep 4a1ef41
在 macos-arm64 的建置都印 0。其他平台都印 1：csv2-win 回報的 x86_64（`+avx2`）上游 Windows 執行檔與 WSL 建置；
LinuxCS-M4 回報的 guest `/bin/grep`（aarch64 Linux，`+neon`，由 6d5d57e 建置），`-E` 與不加 `-E` 皆是。
所以不是單純的 NEON 路徑，差別可能在編譯器、建置選項或 CPU。raliclo/ugrep 的 BRE 錨點修正（4a1ef41）與這一條無關。

**修正**：T355、T357a 改用 `grep -F`（固定字串，不分實作）。T241a 抽取「取用」的部分不再用 grep，改用 zsh 自己的 `=~`（C 函式庫的 regex）：
試過的改寫在 ugrep 7.8.5 下也一樣漏抓，例如

```
$ echo '(( ${T129_SKIPPED:-0} ))' | /opt/homebrew/bin/ugrep -oE '\$\{T[^}:]*SKIPPED:-0\}'
$ echo '(( ${T129_SKIPPED:-0} ))' | /usr/bin/grep -oE '\$\{T[^}:]*SKIPPED:-0\}'
${T129_SKIPPED:-0}
```

所以不再猜測哪一種寫法安全。新的抽取在 BSD grep 與 ugrep 的 PATH 下都得到 55 個旗標，與舊寫法以 BSD grep 抽出的
集合逐位元組相同。抽取「設定」的 `\bT[0-9A-Za-z_]*SKIPPED=1` 在 ugrep 下正確，維持不動。
修正後再以同一個 PATH 跑完整測試，三項皆通過。

With ugrep 7.8.5 on PATH as `grep`, three cases failed. T355 and T357a are a dialect difference: a `$` in the
middle of a BRE is a literal to BSD/GNU grep and an end anchor to ugrep; both now use `grep -F`. T241a is an
ugrep 7.8.5 bug, seen only on macOS arm64 builds: `echo aXPP | ugrep -cE 'a[A-Z]*PP'` prints 0 (BSD grep, `ugrep -P`,
ugrep 7.8.4, x86_64 builds and an aarch64 Linux build print 1);
rewording the pattern did not escape it (`\$\{T[^}:]*SKIPPED:-0\}` also extracts nothing), so the "uses" are now
extracted with zsh's own `=~`, giving the same 55 flags under either grep.
Root cause (2026-12-10): not NEON but libc++. `reflex::Ranges` searched for the first overlapping range with a
key that is not a strict weak ordering; libc++ returns a different equivalent node than libstdc++, and a range was
lost from the DFA cut's lookback set. Fixed in raliclo/ugrep 22167db with a point key; six `-E` cases in its
tests/verify.sh fail against the unfixed header under Apple clang.

**成因與修正（2026-12-10，raliclo/ugrep 22167db）**：不是 NEON，也不是 CPU，而是 C++ 標準函式庫。在同一台 M4 上，
Apple clang＋libc++ 建置印 0，gcc 16＋libstdc++ 建置印 1；`--disable-neon`、`-O0`、ASan／UBSan 與 libc++ debug
hardening 都不改變結果、也不回報任何錯誤。以 RE/flex `-DDEBUG` 追蹤兩種建置：DFA 完全相同，分歧在 DFA cut 的 lookback
集合（libc++ 是 `A..O a`，應為 `A..Z a`）。根源在 `include/reflex/ranges.h`：`reflex::Ranges` 以 `[lo,hi]` 本身為鍵，用
`std::set::find`／`lower_bound` 找第一個重疊範圍；這個鍵可能同時與兩個已存範圍等價，而它們彼此並不等價——不是嚴格弱序，
結果未定義。libc++ 回傳它最先遇到的等價節點，接著往前的合併就漏掉 `Q..Z`。單獨重現：

```
$ cat oranges_t.cpp    # 依序 insert 65..79、81..90、97、80，印出結果
$ clang++ -std=c++11 -I include oranges_t.cpp && ./a.out | tail -1
insert 80 (want 65,91) [65,80) [97,98)
$ g++-16 -std=c++11 -I include oranges_t.cpp && ./a.out | tail -1
insert 80 (want 65,91) [65,91) [97,98)
```

修正改以單點鍵 `[lo,lo]` 搜尋（最多與一個已存範圍等價），再檢查是否與 `[lo,hi]` 重疊。fork 的 `tests/verify.sh` 加了
六個 `-E` 案例：以 Apple clang 對未修正的標頭建置時 `make test` 失敗（`'a[A-Z]*PP' on 'aXPP' expected 1 got 0`），
修正後 Apple clang 與 gcc 16 都 ALL TESTS PASSED。csv2 的 T241a 仍以 zsh 抽取、T375 仍在：未修正的 ugrep（例如 brew 7.8.5）
依然可能出現在某些節點上。

## TX. `--regex 'x?^*?a'` 在內容為 `x` 的一行上永不結束（ICU／NSRegularExpression，2026-12-12 發現，同日第 18 階段 A 修正，T383）

來源：第 17 階段 A（`exp/17A-required-literal`）的差分模糊測試，1500 個隨機樣式，比較 dfddc40 與新建置。
樣式 `#{0,2}^*?[]a]|  ` 讓**兩個**建置都卡住，所以不是 17A 帶來的；縮到最小如下（M4，macOS，dfddc40 建置，
每個樣式等 3 秒）：

```
$ printf 'x\n' > h5.txt
$ csv2 -contains 'x?^*?a' --regex -i h5.txt     # 3 秒後仍在跑，CPU 100%
HANG
$ csv2 -contains 'x?^*a'  --regex -i h5.txt     # rc=0，立刻結束
$ csv2 -contains 'x?^a'   --regex -i h5.txt     # rc=0
$ printf '#\n' > h5.txt
$ csv2 -contains '#?^*?a' --regex -i h5.txt     # HANG
$ printf 'a\n' > h5.txt
$ csv2 -contains '#?^*?a' --regex -i h5.txt     # rc=0
```

條件看來是：可省略的字元吃掉了整行、其後是**惰性**量詞套在零寬錨點上（`^*?`），然後還要再比對一個字元。
貪婪的 `^*`、`^+?` 都會結束。csv2 只是把樣式交給 `NSRegularExpression`，迴圈在 ICU 裡，所以這多半是 ICU 的
問題；尚未在 Linux（swift-corelibs-foundation 也用 ICU）與 Windows 上確認，也還沒查上游。沒有修：一個合理的
樣式不會把量詞放在錨點上，而 csv2 這一側能做的只有拒絕這類樣式或加逾時，兩者都需要先討論。

`--regex 'x?^*?a'` never returns on a line holding `x` (likewise `#?^*?a` on `#`); the greedy `^*` and `^+?`
finish. Found by the Phase 17 A differential fuzz, where the dfddc40 build hangs the same way, so it predates 17A.
The loop is inside NSRegularExpression (ICU). Not fixed; not yet checked on Linux or Windows, nor upstream.

**修正（第 18 階段 A）**：每格時限 `CSV2_REGEX_TIME_LIMIT_MS`（預設 5000 毫秒）。看門狗執行緒看著每個 `--regex` 比對器，一格在 `firstMatch` 裡待滿時限，就以指名紀錄與欄位的錯誤、rc=1 結束，絕不當成沒命中；`(a+)+b` 這類災難性回溯一併涵蓋。`.reportProgress` 能停下 ICU，但讓經過 ICU 的搜尋慢 3.3 倍，所以沒採用。T383a–f。Fixed by a per-cell time limit enforced by a watchdog thread; T383a–f.

**平台差異（2026-12-12，修正後的 guest 執行）**：aarch64 Linux guest 的 ICU 跑 `x?^*?a` 會正常結束（rc=0），只有 macOS 的 ICU 會無限迴圈；`(a+)+b` 在兩邊都被看門狗停下。所以 T383 以 `(a+)+b` 驗證停下與指名，`x?^*?a` 只要求「絕不卡住」（T383a2）。On the Linux guest's ICU `x?^*?a` finishes; only macOS's loops. T383 therefore uses `(a+)+b` for the stop, and asks of `x?^*?a` only that it never hangs (T383a2).

## TY. `--regex` 看不到儲存格開頭的 U+FEFF：Foundation 的 UTF-8 解碼把它當 BOM 丟掉，rc=0（2026-12-12 發現，同日第 18 階段 B 修正，T384）

來源：做第 17 階段 D（純字面交替不經 ICU）時，為了讓位元組搜尋與 ICU 逐位元組相同，先查 `CellMatcher.matches`
在交給 `NSRegularExpression` 之前做了什麼。它用 `String(bytes:encoding: .utf8)` 解碼，而在 macOS 上這個解碼會把
**開頭**的 `EF BB BF` 丟掉——不只是檔案開頭，是任何一格的開頭。於是 `--regex` 判定的文字比檔案裡少一個字元：
非 UTF-8 拒絕訊息說要避免「拿檔案裡不存在的位元組決定命中」，這裡是反面——拿少了位元組的文字決定。
M4、csv2 0.2.5 (v0.2.4-39-gdfddc401)。下面的輸出把看不見的 U+FEFF 寫成 `<FEFF>`：

```
$ printf 'h\nx\xef\xbb\xbfy\n\xef\xbb\xbfab\nab\xef\xbb\xbf\n' > bom.csv
$ csv2 -contains $'﻿' -i bom.csv            # 不加 --regex：三筆都含 U+FEFF
1:1	h	x<FEFF>y
2:1	h	ab
3:1	h	ab<FEFF>
$ csv2 -contains $'﻿' --regex -i bom.csv    # 第 2 筆不見了
1:1	h	x<FEFF>y
3:1	h	ab<FEFF>
$ csv2 -contains '\x{FEFF}' --regex -i bom.csv   # 同上
1:1	h	x<FEFF>y
3:1	h	ab<FEFF>
$ csv2 -contains '^ab$' --regex -i bom.csv       # 第 2 筆是 EF BB BF a b，卻被當成「整格就是 ab」
2:1	h	ab
```

附帶觀察：上面報告裡第 2 筆印成 `ab`，同樣少了開頭的 U+FEFF（`csv2 -contains ab -i bom.csv | od -c` 第 2 筆是
`a b \n`），`-get 2:1` 則是 `357 273 277 a b`，原樣。報告的輸出路徑看來也經過同一種解碼。Linux／Windows 的
swift-corelibs-foundation 是否同樣丟掉它，未查。

**第 17 階段 D 的處理**：不修，照抄。位元組搜尋只在「解碼後的 UTF-8 與原始位元組完全相同」時使用；開頭是 BOM
（或解碼以任何方式改動了位元組）的格，仍交給 ICU 判定，所以這一條的行為在 D 前後相同，而且不論各平台的
Foundation 怎麼解碼都相同。要修這一條時，`CellMatcher.matches` 的兩條路要一起改。

`--regex` does not see a U+FEFF at the start of a cell: `String(bytes:encoding: .utf8)` drops a leading
`EF BB BF` on macOS, from any cell, so the pattern is matched against text one character shorter than the
file -- `^ab$` matches a cell holding `EF BB BF a b`, and `\x{FEFF}` misses it. The report output drops it
too; `-get` does not. Not fixed. Phase 17 D copies the behaviour on purpose: the byte search is used only
when the decoded UTF-8 equals the cell's bytes, and any other cell still goes to ICU, so this entry behaves
the same before and after D, whatever each platform's Foundation does.

**範圍比上面寫的大（2026-12-12 補記，修正前）。** 同一種解碼還用在 `--json` 的字串輸出（`Support.swift`
`string`）、報告的儲存格輸出（`cell`）、`--normalize`（`normalizedBytes`）、欄寬（`Width.of`）、錯誤訊息裡的值
（`echoValue`）與標頭名稱。M4、`19eb1bb`：

```
$ printf 'h\n\xef\xbb\xbfab\n' > bom.csv
$ csv2 -r --json -i bom.csv | sed -n 2p | od -c | head -3     # 第 1 筆輸出成 "ab"，少了 U+FEFF
0000000    {   "   r   e   c   o   r   d   "   :   1   ,   "   l   i   n
0000020    e   "   :   2   ,   "   f   i   e   l   d   s   "   :   {   "
0000040    h   "   :   "   a   b   "   }   }  \n
$ csv2 -contains ab -i bom.csv | od -c | head -1               # 報告也印成 ab
0000000    1   :   1  \t   h  \t   a   b  \n
```

`--json` 是給其他工具讀的格式，在這裡少一個字元等於轉換時丟資料。修法見 plan.md 第 18 階段 B。
The same decoding feeds `--json`, the report, `--normalize`, widths, error echoes and header names;
`--json` prints `EF BB BF a b` as `"ab"`. Fix: plan.md Phase 18 B.

**修正（第 18 階段 B）**：所有把儲存格轉成 String 的地方改經 `decodeUTF8`（Core.swift）：以 EF BB BF 開頭的值在 Foundation 確認合法後以 `String(decoding:)` 解碼，保留每一個位元組；其他值照舊。檔案自己的 BOM 仍由解析器剝除（T7、T384f）。第 17 階段 D 的「解碼結果等於原始位元組」條件已移除，T382c 的寫死答案改為第 11、12 筆。T384a–f。Fixed via `decodeUTF8`; T384a–f.

## TZ. T357a／T359／T359e 在 Linux guest 的 payload 裡失敗：被測的腳本不在 payload 中，測試卻沒有像 T360 那樣略過（2026-12-12 發現並修正，`bfcff60`）

來源：2026-12-12 `ca4c13e`（第 17 階段整合後）以 `sos/test_submodules/run_csv2_test.zsh` 在 aarch64 Linux guest 跑完整測試，
有三項失敗，外層 `[FAIL] suite passes in the guest`。這三項與第 17 階段無關（T373–T382 在 guest 全數通過）：

```
FAIL  T357a publish_matrix.zsh no longer sets the EXIT trap this case is about; update T357 / ...
cat: can't open '/workspace/csv2/publish_matrix.zsh': No such file or directory
FAIL  T359 off Windows it changes nothing / ... (got 'zsh:source:1: no such file or directory: /workspace/csv2/swift_windows_env.zsh SDKROOT=old', want '/c/gone/Programs/Swift/Runtimes/6.4.1/usr/bin SDKROOT=old')
FAIL  T359e --help prints the header and exits 0 / ... (got '127 0', want '0 1')
```

**成因**：`run_csv2_test.zsh` 的 payload 是 `tar -cf $payload src compile_csv2_linux.zsh compile_csv2.zsh compile_csv2_win.bat install.zsh test verifications README.md README.zh-TW.md`，
不含 `publish_matrix.zsh` 與 `swift_windows_env.zsh`。T360 對不在樹裡的 `release.zsh` 會 `skipt` 並設 `T360_SKIPPED`，T357 與 T359 卻直接讀那兩支腳本，
把「檔案不在」報成「腳本的行為錯了」。

The guest payload carries neither `publish_matrix.zsh` nor `swift_windows_env.zsh`; T357 and T359 read them without checking, so a missing
file is reported as a wrong script, where T360 skips for a missing `release.zsh`.

**修正**：`bfcff60`。T357 與 T359 在被讀的腳本不存在時 `skipt` 並設 `T357_SKIPPED`／`T359_SKIPPED`，計入略過總數，與 T360 相同。
guest 重跑 0 FAIL，多出的兩個 SKIP 就是這兩項。Fixed in `bfcff60`: both skip when their script is absent, counted like T360.

## UA. `--include-headers` 下，`--regex` 對標頭格的拒絕訊息說「第 0 筆」，而不是「標頭第 0 列」（2026-12-12 發現，同日第 18 階段 C 修正，T385）

來源：寫第 18 階段 A 的 T383c 時發現。單執行緒路徑（`Run.swift`）先以 `matchesIn(h)` 比對標頭，**之後**才把那一列標成
`headerRow = i`，所以比對期間 `cellLabel` 看到的是一筆 `number = 0` 的資料紀錄。平行路徑（`Parallel.swift`）在比對前就設好
`headerRow`，說得對。M4、`19eb1bb`（第 18 階段之前的建置）：

```
$ printf 'x\xff\n1\n' > nu_h.csv
$ csv2 -contains q --regex --include-headers -i nu_h.csv
csv2: record 0, field 1: --regex matches text, and this cell is not UTF-8; ...
csv2：第 0 筆第 1 欄：--regex 比對的是文字，而這一格不是 UTF-8；...
rc=1
```

應該是 `header row 0, field 1` / `標頭第 0 列第 1 欄`，與報告把標頭命中標成 `0a`／`0` 的方式一致。第 18 階段 A 的看門狗訊息
用的是同一份資訊，所以也會說「第 0 筆」。

Under `--include-headers` the single-threaded search matches a header row before marking it as one, so a refusal
(and the Phase 18 A timeout) names it "record 0" instead of "header row 0"; the parallel path is right.

**修正（第 18 階段 C）**：`Run.swift` 在比對之前就把標頭列標成 `headerRow`，與平行路徑相同。T385a–c。Fixed by marking the header row before matching; T385a–c.

## UB. `publish_matrix.zsh` 把等 CI 時的一次網路逾時說成「CI failed」，rc=1（2026-12-13 發現，發布 0.2.5 時）

來源：發布 0.2.5。`publish_matrix.zsh` 以 `gh run watch "$run_id" --exit-status` 等待 release CI，並把它的任何非零結束都當成 CI
失敗。`gh run watch` 在 API 連線逾時時也以非零結束，於是一個還在跑、最後全綠的 run 被報成失敗。M4、`80c1cac`：

```
$ ./publish_matrix.zsh 0.2.5 --publish
  pushed / 已推送：v0.2.5
  waiting for CI / 等待 CI：https://github.com/raliclo/csv2/actions/runs/49015162613
failed to get run: Get "https://api.github.com/repos/raliclo/csv2/actions/runs/49015162613?exclude_pull_requests=true": read tcp 192.168.0.134:58801->20.27.177.116:443: read: operation timed out
CI failed: https://github.com/raliclo/csv2/actions/runs/49015162613 -- nothing was downloaded or published
CI 失敗：https://github.com/raliclo/csv2/actions/runs/49015162613——沒有下載也沒有發布任何東西
rc=1
$ gh run view 49015162613 -R raliclo/csv2 --json status -q .status
in_progress
```

該 run 之後以 success 結束，八個平台全過；同一行指令重跑一次就沿用 tag 與 run 完成發布。沒有發布錯東西——失敗方向是「停下」，
不是「放行」——但訊息說的是一件沒發生的事，讀者會去查一個綠的 CI。修法方向：`gh run watch` 失敗後，以 `gh run view --json
status,conclusion` 讀 run 本身；只有 `completed` 且 conclusion 不是 success 才報 CI 失敗，讀不到就重試或報「無法取得 CI 狀態」。

While waiting for release CI, `publish_matrix.zsh` treats any non-zero exit of `gh run watch` as a CI failure, and
`gh run watch` also exits non-zero on an API read timeout; a run that was still in progress (and finished green) was
reported as failed. Nothing wrong was published -- it fails closed -- but the message names a failure that did not happen.

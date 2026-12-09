# mistakes — 這棵樹上「不會報錯的那一類錯誤」

供 [`mistakes_prevention`](file:///Users/raliclo/.claude/skills/mistakes_prevention/SKILL.md)
skill 使用。次數的權威來源是 [`mistakes_counter.csv2`](./mistakes_counter.csv2)，**一律經由
`csv2` 讀寫**——`corrective`、`shape`、`guard` 三欄都含引號內的逗號。

The authoritative counts live in `mistakes_counter.csv2` and are read and written through
`csv2` only: three of its columns contain commas inside quotes.

## 為什麼這份紀錄在這裡，而不是在母專案

**紀錄寫在 git project root。** 這裡是一個 repo（`sos/csv2` 是 submodule，`git rev-parse
--show-toplevel` 給的是這個目錄），母專案 `/Volumes/LinuxCS` 是另一個。兩者各有自己的一份，
互不寫入。

理由與「誰擁有一個目錄，誰就對它有最終判斷」是同一條：一次發生該歸在既有哪一條、還是另立新條，
擁有這棵樹的 session 知道得比別人多。跨 repo 寫進別人的紀錄，與在別人的目錄裡改檔是同一件事。

The record lives at the git project root — this directory, not the parent repo. Each tree
keeps its own; neither writes into the other's. Which entry an occurrence belongs to is a
judgement the owning session is best placed to make.

---

## 1. 測試碰到的不是被測物（環境、工具，或 fixture 弄丟了那個屬性）

**25 次 / 14 天**（2026-08-20、2026-08-27、2026-08-29、2026-09-02、2026-09-03、2026-09-06、
2026-09-07、2026-09-08、2026-09-09、2026-09-10、2026-09-18、2026-10-07、2026-10-14、2026-12-09），單日最多 3 次（2026-08-27）。

*這一行直到 2026-09-08 為止寫的是「9 次 / 6 天」，而 `mistakes_counter.csv2` 當時已經是 17 次 / 8 天。
數字的權威來源是那個檔案；這裡是它的副本，而副本會漂。* **這一條本身就是第 1 類**——比對的不是被測物
（計數表），而是一份看起來很像它的東西（這一行）。

標題裡的「環境或工具」在第七次之後太窄了：那一次量尺完全正常，是 **fixture 自己弄丟了被測的
那個屬性**。共同的部分不是「環境」，是**測試碰到的不是它以為的那個東西**。

| 日期 | 案例 | 量尺是什麼 | 症狀 |
|---|---|---|---|
| 2026-08-20 | T129d/T129e（DR） | 那個平台沒有 `stat` | 測試在 macOS 通過、guest 失敗，程式兩邊做的事一模一樣 |
| 2026-08-27 | T203e/f 等三項（d2cdc50） | macOS 沒有 `getent` | **在 macOS 上通過**，因為它走的是退路，不是它指名的那條路 |
| 2026-08-29 | T217i（KF） | guest 的 `diff` 不印 `<`／`>` | 回報 `0 diff lines`，而三個節點給 6 |
| 2026-08-29 | **T218a** | guest 的 grep 沒有 `--include`（GNU 專屬） | **在 guest 上通過**，因為它什麼都沒掃 |
| 2026-09-02 | **T237d** | fixture 的暫存複本命名成 `t237w`，弄丟了副檔名 | **四個案例失敗，而程式四次都是對的** |
| 2026-09-03 | **T241a** | guest 的 busybox 沒有 `comm` | 在 guest 上失敗，而**同一個檔案裡早就寫著「這裡沒有 comm」** |
| 2026-09-06 | **「沒有管道」** | 一份流程文件說 Windows 是撥接端 | **四天沒有連 Windows**，而設定檔就在那裡、檔頭寫著相反的事 |
| 2026-09-08 | **交錯量測第 2 輪** | 量尺是那支腳本自己 | 我在迴圈**正在執行** `measure.zsh` 的時候改了它。那一輪的兩個寫入列回報 `0`，而 `0` 在一張時間表裡看起來像「這一列沒跑」，不像「量尺在跑到一半時被換掉了」 |
| 2026-09-09 | **guest 有沒有 zstd** | 量尺是一份**描述那台機器的檔案**——而且是上游自帶的範例 | 那台機器**當時開著**。`command -v zstd` 一行就能問。我讀了 24 行 defconfig，得到相反的答案，然後把它寫進 tag、release notes、兩份 README，還據此請另一個 session 改他們的設定 |
| 2026-10-14 | **「沒有 root」** | 量尺是 `sudo -n true`——問的是「sudo 要不要密碼」 | 問題是「這個 session 能不能以 root 寫 WSL 的 `/usr/local/bin`」。`wsl.exe -u root` 不需要密碼就能做到，而我沒有試；據此告訴另一個 session 與使用者「做不到」，由使用者指正 |
| 2026-12-09 | **「grep -F 0.04 秒」** | 量尺是互動 shell 裡的 `grep`——一個轉呼 ugrep 的 shell 函式 | README 寫 csv2 比 `grep -F` 慢約 100 倍；plan.md 同一天就寫著「grep（ugrep 7.8）」。macOS 的 `/usr/bin/grep` 量到 0.9 秒，差距是 4.4 倍。是寫 CI 紀錄腳本時，腳本裡的 `grep` 量出不同數字才發現 |

### 第六次發生在「為了防這條錯誤而寫的那個檢查」裡

T218a 是為了強制 zstat 規則而寫的——那條規則本身正是為了避免依賴 `stat(1)` 這種不可攜的工具。
它用 `grep --include='*.zsh'` 收集檔案，而**那個選項是 GNU 專屬的**。guest 的 grep 沒有它，
於是那次執行掃到了零個檔案，`_t218_hits` 是空的，T218a **通過**。

抓到它的是 **T218b**——那個「證明檢查會咬」的配對案例，在它為了這個理由被加進來的**一個 commit
之後**就派上了用場。少了它，這棵樹會多一個「在四個平台裡有一個平台上完全不做事」的檢查，而它
每一次都回報通過。

skill 裡有一模一樣的先例：「這一次發生在為了防它而寫的腳本裡」。

### 第二十一次：守衛問了索引，而問題是「一份 clone 拿到什麼」——而索引在下一秒被改寫

修第二十次時我打的是：

```zsh
git update-index --chmod=+x compile_csv2_linux.zsh   # 索引 → 100755
# ...跑測試，T300a 通過...
git add -A && git commit ...                          # 索引 ← 工作區（磁碟上仍是 644）
```

**`git add -A` 把它改了回去。** 那個 commit 帶著一段說明「已修」的訊息出去了，而樹裡沒有那個修正。

而 T300a **通過了**——它是在 `git add -A` 之前跑的，讀的是當時的索引。**一道守衛對著一個下一條
命令就會覆蓋掉的狀態回報了綠燈。**

我在那個案例的註解裡寫著「看**索引**，不看工作區……一份 clone 拿到什麼」。那句話自己就矛盾：
**一份 clone 拿到的是 commit。** 索引不是比工作區小的錯，它是三者裡唯一「會被下一條命令改寫」
的那個——我挑中的正好是最不穩的那一個，還為它寫了理由。

改成讀 `git ls-tree HEAD`。而順序也跟著改：**一個活在 commit 裡的性質，必須在 commit 之後驗，
不是之前。**

The twenty-first: fixing the twentieth, `git update-index --chmod=+x` set the index to 100755,
T300a passed, and the `git add -A` in the same line re-staged the file from disk -- still 644
-- putting 100644 back. The commit went out with a message describing a fix the tree did not
contain, and the guard had already gone green against a state the next command destroyed. The
case's own comment said "the INDEX, not the working tree ... what a clone gets", which
contradicts itself: a clone gets the COMMIT. The index is not a smaller mistake than the
working tree; it is the one of the three that the next command rewrites, and I picked it and
wrote down a reason for it. Now it reads `git ls-tree HEAD`, and the order changed with it: a
property that lives in a commit has to be verified after the commit, not before.

### 第二十次：唯一會執行它的地方，繞過了正要被測的那個性質

`compile_csv2_linux.zsh` 在 repo 裡是 `100644`，而另外十三支 `.zsh` 都是 `100755`。所以在一份
新 clone 上：

```
$ ./compile_csv2_linux.zsh
zsh:1: permission denied
$ echo $?
126
```

它從來沒有被發現，因為唯一會自動執行它的地方是母專案的 `run_csv2_test.zsh`，而那裡寫的是

```zsh
guest_run "zsh $GUEST_CSV2/compile_csv2_linux.zsh > /tmp/csv2build.log 2>&1"
```

**`zsh <path>` 把腳本交給直譯器，於是模式位元根本不參與。** 那條路徑在 guest 上成功過很多次，
而它證明的是「這個腳本的內容能跑」——與「一個人打 `./compile_csv2_linux.zsh` 會發生什麼」是
**相鄰**的兩件事。這一條的形狀從來都是這個：量到的東西挨著被問的東西，而不是就是它。

而它現形的方式也正好說明了一件事：**是我在做出貨預演時打了 `./` 才撞到的。** 那個預演的全部
理由就是「不要在真的要出貨時第一次跑它」，而它在第一分鐘就付清了自己的成本。

The twentieth: the only thing that ever ran `compile_csv2_linux.zsh` invoked it as
`zsh <path>`, where the mode bit takes no part, so a 100644 file in a tree of 100755 ones went
unseen for as long as it existed. That caller succeeded many times and proved the script's
CONTENTS run -- adjacent to, not the same as, what a person typing `./compile_csv2_linux.zsh`
gets, which is 126. It surfaced during a release rehearsal whose entire purpose was not to run
the procedure for the first time during an actual release; it paid for itself in the first
minute.

### 第十九次：測試假設了「一個完整的 checkout」，而 guest 拿到的是 payload 子集

2026-09-10 加入的 T298 比對 `mistakes.md` 的次數與 `mistakes_counter.csv2`。它在 macOS 上通過，
在 guest 內 **FAIL**：

```
FAIL  T298 mistakes.md or mistakes_counter.csv2 is missing
```

兩個檔案確實不在。`run_csv2_test.zsh` 送進 guest 的 payload 是

```
src test verifications README.md README.zh-TW.md compile_csv2*.zsh install.zsh
```

——沒有 `plan/`、沒有 `todo/`、沒有 `mistakes.md`。**被測的東西不在那台機器上**，而測試沒有
問過它在不在，直接把「不在」讀成「不一致」。

它與這一條的其他十八次一樣，只是這次朝「會叫」的方向壞掉，所以被看見了。往另一個方向壞的
那種——在缺少某樣東西的平台上**安靜地通過**——才是這一條真正貴的形式。

**修法不是「檔案不在就略過」**，那會讓「有人在 host 上刪掉 mistakes.md」也變成一次安靜的略過。
改成問一個能區分兩種情況的問題：`plan/plan.md` 在不在。一個完整的 checkout 一定有它，而 payload
一定沒有。有 `plan/plan.md` 卻沒有 `mistakes.md` 是壞掉的樹，要 FAIL；兩者都沒有是 payload 子集，
略過並說出理由。

A test added the same day compared mistakes.md against its counter and FAILED in the guest,
where neither file exists: the payload carries `src test verifications README*` and the build
scripts, not `plan/`, `todo/` or `mistakes.md`. The subject was not on that machine and the
test read "absent" as "inconsistent". The fix is not "skip when absent" -- that would make
deleting mistakes.md on the host a silent skip too -- but asking a question that separates the
two cases: `plan/plan.md` is in every checkout and in no payload, so its presence is what makes
a missing mistakes.md a failure rather than a skip.

### 第十八次：我問了描述那台機器的檔案，而那台機器就開著

2026-09-09。「guest 的映像裡有沒有 zstd？」——這個問題有兩種問法。我選了讀
`sos/buildroot/configs/aarch64_efi_defconfig`，看到 `grep -c ZSTD` 是 0，結論是「沒有」。

那個檔案是 **Buildroot 上游自帶的範例**（`git log` 顯示最後一次改動是上游的 commit）。這個專案實際
餵給 buildroot 的是 `sos/linux_kernal_vm_interactive/build/buildroot-multissh.config`，它第 297 行是
`BR2_PACKAGE_ZSTD=y`，而第 260 行是一段**解釋為什麼需要它**的註解。guest 裡有 `/usr/bin/zstd`，
205848 bytes。

**這一條與前十七次的差別，在於它連測試都沒有——只有一次閱讀。** 但形狀相同：我碰的不是被問的那個
東西。而代價比前幾次大，因為那個假前提沒有停在我的推論裡：它進了 `git tag -a v0.1.0` 的訊息（**改
不了**）、release notes（已更正）、兩份 README（已更正），以及一個**送給另一個 session、請他們在重建
裡加一行他們早就加過的設定**的請求。對方得進 guest 裡實際 `ls` 一次來反駁我。

**現行防範：** 一個「關於某台機器」的問題，只有那台機器能回答。設定檔回答的是「有人打算讓它是什麼
樣子」，而那與「它現在是什麼樣子」是兩件事——中間隔著這份設定有沒有被用到、建置有沒有成功、以及
之後有沒有人改過它。那台機器開著的時候，問它；沒開的時候，說「我不知道」，不要用檔案代替。

同一天同一個形狀還小規模地出現了第二次：我估 rootfs 成本時用的是**手邊 Debian 的** zstd（1 MiB），
而 guest 裡實際是 205 KB。

### 第十七次：量尺是那支腳本自己

2026-09-08，第 98 回合。一個交錯執行的 benchmark 正在跑「SSD 對 sparse image」，而我在它執行到
一半時去修 `measure.zsh`——那正是它每一輪都在呼叫的那支腳本。第 2 輪的兩個寫入列因此回報 `0`。

**這一條之所以屬於第 1 類，是因為量尺與被測物之間的界線在這裡消失了。** 前十六次是「工具沒有那個
能力」或「fixture 弄丟了那個屬性」；這一次是**我自己在量測期間改變了量尺**。而它的症狀與前面每一次
相同：一個看起來合理的結果（`0`），在一張全是數字的表裡讀起來像「那一列沒跑」。

它沒有造成錯誤的結論，只因為我**看了那一列**並且問了「為什麼是 0」。若那兩格填的是任何一個似真的
數字，它會直接進到 README 裡。

**現行防範：** 一次量測開始之後，在它結束之前，不要碰它會讀到的任何東西——腳本、輸入、被測的執行檔。
這條與 skill 的「關口 2」是同一件事的另一半：那裡說的是「量測方法」（交錯、取最小值、10 輪），
這裡說的是「量測期間」。跑 benchmark 時要做的別的事，等它結束。

**修法有兩半，兩半都必要：**

1. 檔案清單改用 zsh 的 glob（`$ROOT/**/*.zsh(N)`），完全不經過 grep 的選項。
2. **glob 收到少於 4 個檔案時直接判失敗。** 零個檔案代表 glob 壞了，不代表樹是乾淨的——
   少了這一行，這個檢查會在它停止運作的那一刻通過得最徹底。

那個 2026-08-27 的 commit 標題就是這一條最好的名字：**「三項在 macOS 上通過、而理由都不是
重點的檢查」**。

### 第七次：量尺沒問題，是 fixture 弄丟了被測的那個屬性

T237d 要證明的是「`.csv` 與 `.csv2` 仍然拒絕插入空列，因為副檔名說了一筆紀錄有幾欄」。它把
兩個 fixture 複製到暫存檔再動手，而那個暫存檔叫 **`t237w`——沒有副檔名**。

**副檔名就是這裡被測的整個機制。** 於是 csv2 正確地把複本當 `.lines` 讀、正確地插進了空行，
四個案例全部失敗，而程式四次都是對的。它們印出的 stderr 是空的——那不是「訊息不見了」，那是
**一次成功執行的忠實回報**，而我一開始把它讀成引號在 `eval` 兩層之間走失了（那是同一段程式的
前一個問題，已經修掉，於是我拿一個剛用過的解釋去套一個新的症狀）。

前六次壞的是量尺，這一次壞的是**被測物本身**——測試拿到的是一個不具備待測屬性的複本。症狀
因此反過來：前面幾次危險的那一半是「無聲通過」，這一次是**大聲失敗而程式無辜**。它不會造成
錯誤的信心，但它會把人送去改一個沒有壞的地方。

**矯正：暫存複本一律保留原檔名的辨識部分。** 這棵樹上「副檔名決定格式」是核心設計，任何把
fixture 複製到新名字的動作都在冒著改變格式的險；用 `w_$name` 這種前綴，不要用固定的暫存名。

**2026-09-07，第十二次，與上面那一次逐字相同。** 為 T254 寫的 fixture 用 `cp t254.csv t254.orig`
留了一份「原始」複本，然後拿 `t254.orig` 當 `-encrypt` 的輸入——沒有 `.csv` 副檔名，於是它被當成
`.lines` 讀，`secret` 這一欄不存在，六次執行全部沒有產生輸出檔。

**症狀不是「測試失敗」，是六行 `head: ... No such file or directory`**——抓到它的是 run_checked 的
shell 層級失敗掃描，不是那個案例的斷言。那個案例自己算出「3 個 KEYID 裡有 1 個相異」並照實回報，
它對「它拿到的東西」的描述完全正確。

同一條、同一個機制、同一個修法（複本保留副檔名），相隔三週。這一次值得記的是**它被什麼抓到**：
不是斷言，是關口 1 的那支腳本——而如果我當時只看 `PASS/FAIL` 那一行，我會看到「FAIL 1」而不知道
原因，因為那六行在 stderr 上、不在任何一個案例的訊息裡。

Twelfth, and a verbatim repeat of the seventh: a scratch copy named `.orig` lost the suffix, so
the file was read as `.lines`, the column did not exist, and six runs produced no output. What
caught it was the shell-level failure scan in run_checked, not the case's own assertion -- the
case computed its answer from what it actually got and reported it correctly.

**2026-09-07，第十三次：同一條，第三種機制。** 驗證第 85 回合的 MJ 時我寫的是
`"$C" -r ${=x} >/dev/null 2>&1` 然後 `printf '... rc=%s' "...$(basename ...)..." "$?"`。四個情況
全部回報 `rc=0`，我一度據此判定「那項回報不成立」。**那個 `$?` 是 `basename` 的**——同一個參數列裡
的命令替換會執行一個指令並重設它，而它排在 `"$?"` 前面。

三種機制，同一條規則：管線（09-06）、`| head` 取到下游的狀態（09-06）、參數列裡的命令替換（09-07）。
**判準因此要再放寬一格**：要判斷一個指令的成敗，`$?` 必須是它之後執行的**第一件事**——不只是「不要
放進管線」，而是「中間不要有任何會執行東西的展開」。做法固定為：下一行立刻 `local rc=$?`。

Thirteenth, and the third mechanism for one rule: a pipeline, then `| head` taking the
downstream status, now a command substitution earlier in the same argument list. `$?` must be
the first thing executed after the command -- not merely "not in a pipeline". Capture it into a
variable on the very next line.

**2026-09-07，第十四次：busybox 上缺工具，第四次；而這一次我自己寫的守衛沒有擋住它。**

為第 85 回合的 T257a 寫比值判斷時我用了 `python3`。guest 上沒有它，於是那個比較變成空的，案例回報
**「那個緩衝不是一個環」**——而它印出的兩個時間是 `0.040s` 對 `0.040s`，也就是**環是好的**。
一則指名了錯誤原因的失敗訊息，比沒有訊息更糟：它把讀者送去看一個沒有問題的地方。

**兩天前我為了防這件事寫了 T249c，而它沒有攔到。** 它問的是「含有 python3 呼叫的那個**檔案**，
裡面某處有沒有守衛」——而 `test_csv2.zsh` 有一個，是 T166e 的，在幾百行之外。**一道守衛，若它的
單位比它要守的東西粗，就會通過它被寫來針對的那個情況、而漏掉下一個。** 現在它是逐**呼叫**檢查，
並要求守衛在上方 30 行之內。

修好它的過程本身又踩了兩次同一類：
1. 「跳過整行註解」我寫成 zsh 樣式 `[[:space:]]#`，那需要 `EXTENDED_GLOB`；沒開時 `#` 是字面字元，
   於是**每一行提到那個字的註解都被當成呼叫**。改用 `grep -qE '^[[:space:]]*#'`。
2. 掃描抓到了**它自己**——先是它的正規表示式（第 14538 行），修好之後又是它的 `ok`／`bad` **訊息**。
   T249a 與 T249b 早就為了這件事把關鍵字組出來，而我在它們旁邊寫 T249c 時沒有照做。**同一個案例裡，
   三個掃描有兩個套了規則。**

那第二點是 T241a 的逐字重演，連順序都一樣：先被程式碼抓到、修好、再被散文抓到。

Fourteenth: a tool absent on busybox for the fourth time, and this time the guard I wrote two
days earlier to prevent exactly it did not catch it -- because its unit was the FILE while the
thing it guarded was the CALL. Fixing it, I twice repeated the class again: a zsh pattern that
needed EXTENDED_GLOB silently matched nothing, and the scan caught its own regex and then its
own message, which is T241a verbatim including the order.

**2026-09-07：一個「只做了一半」的修法，被我自己的測試抓到。** 修 NN（`--pretty` 與 `--md-style`
順序相依）時，我的第一版比對的是**最終**的 `o.mdStyle`——而當 `--pretty` 排在後面時它就是 `.pretty`，
於是只抓得到一種順序。**同一個檔案裡、`langFlags` 旁邊那段註解，說的正是該怎麼做**：「數旗標，
不要數它們留下的狀態」。我讀了它、照它加了計數器，然後在判斷式裡回頭去看狀態。

抓到它的是我寫的測試**跑了兩種順序**——而我之所以寫兩種，是因為那個缺陷本身就是關於順序的。
**當一個缺陷的形狀是「A 與 B 不對稱」時，測試必須同時測 A 與 B**；只測其中一邊的案例，會通過一個
只修好一邊的修法。

A half-fix caught by my own test. Fixing an order-dependent flag pair, I compared against the
FINAL state, which is exactly what the comment beside `langFlags` in the same file says not to
do. The test caught it only because it ran both orders -- and it ran both because the defect
was about order. When a defect's shape is "A and B are asymmetric", the case must exercise both.

**2026-09-07：我比對的是「我傳出去的字串」，而不是「程式收到的字串」。** T265b 檢查
`--value-file` 的錯誤訊息有沒有指名路徑，做法是拿 `$_v`（測試傳出去的那個值）去 `grep` 那則訊息。
macOS、guest、WSL 全過，**Windows 三種情形全失敗**。

原因不是程式：**MSYS 在 csv2 被啟動之前就把那個參數改寫成原生路徑**。一個寫作
`/tmp/tmp.XXX/NOSUCH.bin` 的參數，csv2 收到的是 `C:/Users/lowei/scoop/.../tmp/tmp.XXX/NOSUCH.bin`
——**那則訊息完全正確，它指名的是它真正收到的東西**。

| 那個檢查問的（代理） | 它以為在問的（問題） |
|---|---|
| **訊息裡有沒有「我傳出去的那個字串」** | **訊息有沒有指名它處理的那個檔案** |

**在一個會改寫參數的平台上，「我給了什麼」與「它收到了什麼」是兩個不同的字串**，而一個比對前者的
測試，會在程式完全正確時失敗。改成比對 **basename**——那是兩種形式共有的部分；而 `/dev/null` 連
名字都被換成 `nul`，那一個完全豁免名稱檢查，只斷言「不是裸的佔位符」。

**而我沒有用猜的。** 第一反應是「大概是路徑轉換」，但我去問了那台機器實際印出什麼——那一步把
「大概」變成了一行可以貼進註解的證據。

I compared the string the test PASSED against a message naming the string csv2 RECEIVED. On
Windows MSYS rewrites the argument before the program starts, so the message was right and the
comparison was wrong. The basename is the part both forms share. And I asked the node what it
actually printed instead of assuming the cause -- which turned a guess into a line I could put
in the comment.

**2026-09-08：一個用子字串比對的案例，釘住的是內容、不是格式。** 我在第 84 回合把 `-debug` 的輸出
寫進 README，寫成裸的 `index hit` 與 `metrics: ...`。真實輸出是
`csv2: 2026-09-08T01:17:16.211+08:00 DEBUG index hit: ...`——帶前綴、時間戳與等級。

**那與我在第 88 回合修掉的 MV 是同一個毛病**：一段假的主控台轉錄。而它活過了 T256e，因為那個案例
寫的是 `[[ $x == *'index hit'* ]]`——**子字串比對對兩種形式都成立**。

同一天同一件事的第二面：T170b 斷言那則警告含有 `WARN`，而那只是「偵測到有警告」的廉價手段；它的
標題說的是「會就它**丟掉的東西**發出警告」，而它對「丟掉的東西」什麼也沒檢查。格式一改它就壞了。

**判準：一個案例若要釘住「輸出長什麼樣」，就必須比對整行；若要釘住「輸出說了什麼」，就比對內容
而不要比對外包裝。** 兩者混在一起時——像 T256e 那樣——它既不保護格式，也不保護內容。

A case matching a substring pins the content, not the shape. My `-debug` example was a
transcript that never happened -- the same fault as MV, corrected two rounds earlier -- and it
survived because the case matched `*'index hit'*`, true of both forms. The same day, T170b
asserted the token `WARN`, which was a cheap way to detect that a warning happened and checked
nothing its own title claimed. Pin the whole line to pin a shape; pin the content to pin a
message; do not half-do both.

**2026-09-08，第十六次：`$?` 又一次不是我以為的那個指令的。** 追第 95 回合那個當機時，我寫了
`"$C" ... 2>&1 | LC_ALL=C cut -c1-100` 然後 `echo "  rc=$?"`，得到 rc=0，於是一度以為當機已經修好。
**那是 `cut` 的退出碼。** 分開重測是 133。

這是同一條的第四種機制（管線、`| head`、參數列裡的命令替換，現在是 `| cut`），而它出現在
**我剛剛才在同一個 session 裡記過這條規則之後**。判準沒有變，變的是我沒有套用它：**要判斷一個指令的
成敗，`$?` 必須是它之後執行的第一件事。**

**同一天的另一件**：我把 `CSV2_PARALLEL_MAX_BYTES` 的預設值寫成 64 MiB 放進 README，那是一個
**我沒有量過的數字**。去看程式碼是 `1 << 30`，也就是 1 GiB。那是 mistakes 4.7（「推廣一個觀察，
與量測那個推廣，是兩件事」）的近親：**寫下一個值，與查證那個值，是兩件事**——而查證只需要一次 grep。

Sixteenth, and the fourth mechanism for one rule: a pipeline into `cut` gave `cut`'s status and
I briefly believed a crash was fixed. Separately the same day I wrote a default value into the
README from memory -- 64 MiB for a knob whose default is 1 GiB -- which one grep would have
caught. Writing a value and checking it are two acts.

### 共同形狀

**測試碰到的是環境，不是被測物。** 三次都一樣：程式在各平台行為相同，不同的是量尺。

而它會往**兩個方向**壞，其中一個方向沒有人會去看：

- **在缺少某個工具的平台上「通過」** —— 走了退路，而一個通過的案例不會有人回去讀。這是危險的那一半。
- **在輸出格式不同的平台上「失敗」** —— 樣式沒命中。這一半至少會叫。

### 矯正措施

一個測試只在某個平台失敗（或只在某個平台通過）時，**先問「它在那裡量的是不是同一樣東西」，
再問「被測物有沒有平台差異」**。順序反過來就會去改程式。

- 測試不得依賴外部工具的**輸出格式**（`diff` 的 `<`／`>`、`wc` 的補空白）。
- 也不得依賴某個工具的**存在**（`stat`、`getent`）——若它可能缺席，那個案例要 SKIP 並說出原因，
  不是安靜地走退路。
- 要比較就用 `cmp`，或在 zsh 裡逐行比。
- **四個節點裡三個通過時，那三個是診斷的證據，不是把它打發掉的理由。** 真正的行為差異不會只在
  一個平台出現而另外三個一致。

### 現行防範：一個具體形狀被擋住了，一般形式還沒有

跨了三天、共五次。依 skill 的判準（**知道之後仍再犯**，而非同一個下午沒意識到），需要的是
**強制檢查**，不是再寫一次提醒。

**已落地：T218**（2026-08-29）。任何 `.zsh` 呼叫 `stat(1)` 都會被測試抓到；註解裡的反面示範
被刻意排除；檔案清單來自 zsh 的 glob，並在收到少於 4 個檔案時判失敗。而這個檢查**自己也被證明
會咬**——一個確實呼叫 `stat -c` 的探針檔會產生非空結果，那是 KF 之後加上的要求：在故意弄壞被
證明會產生非空結果之前，一個空的結果什麼都證明不了。

**那個要求在一個 commit 之後就收回了它的成本**：T218a 的第一版用了 `grep --include`，在 guest
上什麼都沒掃並以空結果通過，而 T218b 是唯一說出這件事的東西。見上表第四列。

寫它時它還抓到了**自己**：T218b 那行探針字串。那是一次正確的命中（對象是字串，不是呼叫），也
順帶證明了這個檢查真的在掃整棵樹，包括測試檔本身。探針的文字因此改成組出來的。

**仍缺：一般形式。** T218 擋的是「用 `stat(1)`」這一個具體形狀，擋不住這一條真正的樣子——
依賴別的外部工具的**輸出格式**（KF 那次是 `diff` 的 `<`／`>`），或依賴某個工具**存在**而在它
缺席時安靜地走退路（T129d 的 `stat`、T203e/f 的 `getent`）。**後者是危險的那一半，因為它的
症狀是「通過」。**

下一個候選：在 `run_csv2_test.zsh` 的報告裡，把「只有一個平台不同意」當成**獨立的一類**標出來
——今天它混在 FAIL 清單裡，與「四個平台一起失敗」看起來一模一樣，而兩者要做的事完全不同。

### 一般形式（2026-09-04 終於講得出來）

這一條真正的樣子是：**那個檢查量的是一個「代理」，而不是那個問題本身；代理為真，而答案為假。**

先前的每一次都是這個形狀的特例，只是當時只看得到特例：

| 那個檢查問的（代理） | 它以為在問的（問題） |
|---|---|
| `stat` 印了什麼 | 那個檔案的模式是什麼（T129d：那個平台沒有 `stat`） |
| `getent` 怎麼回答 | 那個帳號的家目錄在哪（T203e/f：macOS 沒有 `getent`，於是走了退路） |
| `grep --include` 掃到什麼 | 樹上有沒有人呼叫 `stat(1)`（T218a：guest 的 grep 沒有那個選項，掃到零個檔案） |
| 副檔名沒了的複本怎麼被讀 | `.csv` 會不會拒絕空列（T237d：副檔名就是被測的機制） |
| 有沒有 `${X:-0}` 消費者 | 那個跳過有沒有被計數（T241a：inline 加法是第二種機制） |

**最後一列是這次講得出一般形式的原因**，因為它與前面幾列不同：那裡沒有缺少任何工具，環境完全
正常。壞掉的是**模型**——T241a 對「被計數」的定義只涵蓋一半的事實，而它對它所量的那件事回答得
完全正確。**一個正確回答了錯問題的檢查，看起來與一個正確回答了對問題的檢查一模一樣。**

**這一次不另外計數。** 同一次發生已經記在第 3 條（第十次）；一次事件在兩條裡各記一筆會讓兩邊
都膨脹。這裡記的是它讓這條規則的一般形式終於寫得出來。

**另一棵樹的同一形狀，作為佐證（不計入本樹次數）**：母 session 重啟 VM 的等待迴圈只問「埠起來
了沒」，沒問「那個行程還在不在」。它用的 `setsid` 在 macOS 上不存在，行程在第一毫秒就死了，而
那個迴圈花了 **240 秒**才放棄——原因就寫在 log 的第一行。**埠沒起來是真的，而「為什麼」不在那個
訊號的涵蓋範圍內。**

### 第九次：我量的是一份文件，而問題是一台機器

2026-09-02 到 09-06，我四次告訴使用者與另一個 session「Windows 沒有管道」，並把 Windows 的工作
改成靠轉述進行——那讓 LB 被誤診兩次，其中第二次我還把「從轉述的訊息推出來的東西」當成了結論。

**而那條路一直都在。** `~/.multissh/generated/config2Win`，埠 16888，檔頭第一行寫著
「macOS → Windows……對外撥接的是本機」。使用者說了一句「應該從 Mac 發起」，我一試就通了。

我讀的是 `multissh_upgrade_flow.md`，它說 Windows 是撥接端。**兩份文字描述同一件事、互相矛盾，
而沒有任何東西會發現。**

放進上面那張表：

| 那個檢查問的（代理） | 它以為在問的（問題） |
|---|---|
| **一份流程文件怎麼寫** | **這台機器連不連得到那一台** |

**這是這張表裡唯一一個「代理根本不是量測」的**——前面幾列至少都執行了某個東西（`stat`、`getent`、
`grep`）。這一列我什麼都沒執行：一次 `nc -z` 或一次 `multissh` 就會給出答案，而我用讀的取代了它。

**判準（已寫進 blind-test-flow 11b）：當兩份文字對一個系統的說法不一致時，相信機器會讀的那一份。**
設定檔會被執行，流程文件不會——這兩者之中有一份是承重的，而只有描述可以在不弄壞任何東西的情況下
漂走。

### 第十次：我量的是 `head` 的退出碼，而問題是 csv2 的

2026-09-06，驗證盲測第 79 回合回報的 LL 時，我寫的是：

```zsh
./release/csv2 -update-where '1.5.6' '9.9.9' -md -t -i "$T/b.md" --in-place 2>&1 | head -2
echo "  rc=$?"
```

它印出 `rc=0`。**而 csv2 實際上是以 1 結束的。** 那個 0 是 `head` 的。

於是那一格的證據自相矛盾——訊息說「拒絕」，退出碼說「成功」——而我沒有當場停下來。真正的
狀態是在下一次、把兩條串流各自導向檔案、不經管線之後才拿到的。

**這一次的特別之處是時機。** 派出那個回合的 brief 就在我自己的 context 裡，而它有一整段就在講
這件事：「三個先前的回合把自己的 shell 當成這個工具的缺陷回報……一個管線回傳了 `head` 的退出碼
而不是那個工具的。」我讀完那段話，寫了那份 brief，然後在**一則訊息之後**做了同一件事。

放進上面那張表：

| 那個檢查問的（代理） | 它以為在問的（問題） |
|---|---|
| **`head` 以什麼狀態結束** | **csv2 以什麼狀態結束** |

**知道一條規則，與在動手的那一刻套用它，是兩件不同的事**——而這一條的證據特別強：知道與犯錯之間
只隔了一則訊息。規則寫在檔案裡擋不住它；擋得住的是「不要把待測指令放進管線」這個當場的動作。

**判準：要判斷某個指令的成敗時，它必須是那一行裡最後一個執行的東西。** 需要看輸出就導向檔案，
之後再讀；`$pipestatus[1]` 可行但要記得寫，而導向檔案不需要記得任何事。

### 第十一次：一個因為「兩邊都空」而通過的斷言，而 guest 上沒有那支工具

同一天稍晚，T246a——我為 LK 新寫的那個回歸案例——在 aarch64 guest 上**通過了**，而它什麼都沒量。

它取的是前後兩次 `shasum -a 256`。macOS 有 `shasum`；guest 的 busybox 有 `sha256sum` 而**沒有**
`shasum`。於是兩次擷取都是空字串，`$before == $after` 成立，案例回報 PASS。

**唯一揭發它的是這套測試自己的「缺指令」處理常式**，它數出四次 `shasum` 呼叫並各記一次 FAIL。
少了那個處理常式，這一輪會是「1195 通過、0 失敗」，而其中一個案例在那個平台上從來沒有執行過它
要驗的那件事。

放進上面那張表：

| 那個檢查問的（代理） | 它以為在問的（問題） |
|---|---|
| **兩個字串是否相等** | **那個檔案的位元組有沒有變** |

**這是 busybox 上的第三次了**（`comm`、`getconf`，現在是 `shasum`），而它與前兩次有一個差別：
前兩次會**大聲失敗**——那些指令找不到時，用到它們的案例就爛掉了。這一次不會，因為
`$(缺少的指令)` 的結果是空字串，而**空字串等於空字串**。一個「不存在的工具」在比較的兩邊同時
缺席時，會安靜地把那個比較變成恆真。

而那個輔助函式**早就在同一個檔案裡**（第 1766 行的 `sha256_of`），它的註解一字不差地寫著這件事：
「macOS 提供 `shasum`，guest 的 busybox 提供 `sha256sum`，兩邊都不會同時有」。它對這裡沒有用——
它雜湊的是一個**字串**——但它的註解已經把答案寫在那裡了。

**矯正（機械式的）：要斷言「一個檔案沒有被改動」，用 `cmp -s` 與一份 `cp` 出來的原始複本比。**
不要對同一個路徑取兩次校驗和。`cmp` 比的是兩個**都必須存在**的檔案，因此它不可能以「兩邊都空」
的方式通過；而它在 macOS、busybox、WSL、Windows 上都在。

**判準：一個由「兩個擷取值相等」構成的斷言，必須問一句「如果兩次擷取都失敗了，它會怎樣？」**
若答案是「通過」，那不是斷言。

### 矯正措施（一般形式的）

**寫下一個檢查之前，把它量的東西與它要回答的問題並排寫出來，然後問這兩句話在什麼情況下會分岔。**
若答得出任何一種情況，那個檢查就要嘛涵蓋它、要嘛在遇到它時**大聲拒絕**——不是安靜地回答那個代理。

實作上有一條便宜的規則涵蓋了其中一大類：**一個回答「沒有找到」的檢查，必須先證明它讀到了東西。**
T218a 的檔案數守衛、T231b 的門檻、T241a 的旗標數下限，都是這條規則的具體化。它們擋的是最危險的
那半邊——**代理為真、而那個檢查其實什麼都沒做**。

**仍缺守衛。** 這條一般形式目前沒有、也可能不會有一個機械化的檢查：它要判斷的是「這個檢查的模型
對不對」，而那與寫那個檢查是同一件事。因此它留在矯正措施這一層，並且靠上表——每多一列，下一個
讀者就多一個現成的對照。

---

### 第二十二次（2026-09-18）：一個新測試在它所量的檔案不存在時，通過了

T310 掃描 `release.zsh` 有沒有把絕對路徑交給原生工具。在 guest 裡 `release.zsh` **不存在**——它不在
那份 tar payload 裡。三個 grep 在一個不存在的檔案上什麼都比不到，`|| true` 把那個「什麼都沒有」變成
空結果，於是三個案例全部回報成功。

**它量到的是那個檔案的缺席，而不是那個檔案的內容。** 同一天寫的 T308、T309 是在那裡**失敗**——那還
算好的一種，紅燈會被讀；T310 的綠燈不會有人再讀第二次。

這與 T218a 那次（`grep --include` 是 GNU 專屬的，guest 沒有它，於是那個檢查什麼都沒掃並以空結果通過）
是同一件事，而 T218a 的守衛就寫在這個檔案裡。**我在同一天、在一則講「不要這樣做」的 commit 訊息旁邊，
又寫了一次。** 現在三個區塊各自守著它所量的檔案，不在就具名略過。

Twenty-second: a case added that day passed in the guest having measured nothing. T310 greps
release.zsh, which is not in the guest payload; the greps found nothing in a file that is not
there, `|| true` turned that into an empty result, and three cases reported success. It measured
the file's absence, not its contents. T308 and T309 FAILED there, which is the better failure --
a red line gets read. Same shape as T218a, whose guard is written in this file, rewritten the
same day beside a commit message saying not to do it.

### 第二十三次（2026-10-07）：替身讓每個節點都印兩行，而真的 guest 只印一行

母專案的 `helper/install_release.zsh`（我寫、交給 linuxcs-0a 審）以 `${${(M)${(f)OUT}:#csv2 *}[1]}`
取版本行。只有一行時巢狀展開的結果是**純量**，`[1]` 取到的是第一個**字元**——真的 guest 回報成
`PATH reports [c]`。密封測試 23 條全綠，因為替身對每個節點都先印 `command -v` 的路徑、再印版本：
**兩行**。guest 的讀法只有 `--version`，只印一行——那正是觸發這個錯的屬性，而替身把它弄丟了。
是對真機唯讀跑一次 `--verify` 才看到的。

同一個形狀，我在**同一個 session** 稍早的 `publish.zsh` `archive_commit_ok` 已經犯過一次
（`${${(f)ids}[1]}` 取到第一個字元），那次修好了，沒有往外搜。

修的時候第二層也露出來：把變數取名 `LINES`（zsh 的特殊整數參數）讓腳本一開始就崩潰，而測試裡
「暫存目錄已清掉」「--verify 沒送出安裝命令」兩條**照樣打勾**——腳本沒跑，自然什麼都沒建、什麼
都沒送。那兩條現在要求「先發生過」：暫存目錄建立過、四個節點都在摘要裡被判定過，才去看「之後
沒有東西」。

Twenty-third: a stub printed two lines for every node; the real guest prints one. A nested
`${${(f)OUT}[1]}` collapses to a scalar on one line and `[1]` takes its first character, so the
guest was reported as `[c]`. 23 hermetic checks were green because the stub lost exactly the
property that triggers it; a read-only live `--verify` showed it. I had made the same mistake in
publish.zsh earlier in this session and did not search outward. While fixing it, naming an array
`LINES` (a zsh special) crashed the script at start-up, and two "nothing happened afterwards"
checks still passed -- they now require that the thing happened first.

### 第二十四次：問了 sudo，而問題是 root（2026-10-14）

Multissh-Win 請 csv2-win 重新安裝 WSL 的 `/usr/local/bin/csv2`（root 擁有）。我只問了一件事：

```console
$ wsl.exe -- zsh -lc 'sudo -n true'
sudo: interactive authentication is required
```

然後回覆對方、也告訴使用者：「這個 session 沒有 root，無法寫入 `/usr/local/bin`。」使用者指正：
`wsl.exe -u root` 直接以 root 進 WSL，不需要任何密碼。之後的安裝就是這樣做完的。

**量尺問的是「sudo 要不要密碼」，我以為它在問「我能不能成為 root」。** 在一台 WSL 上這兩件事
不相等：Windows 這一端的使用者本來就能用 `-u` 指定 WSL 的任何帳號。同一個工作階段稍早我已經用
`wsl.exe -- …` 叫過 WSL 十幾次，`-u` 這個選項一直就在同一支程式上——這與「guest 有沒有 zstd」
是同一個形狀：可以直接問那台機器的方法就在手邊，而我讀了一個代理的答案。

這次的結論還被**往外送了**：一則訊息給另一個 session、一段回覆給使用者，兩者都說「做不到」。
另一個 session 若照單全收，會去找一個不需要的 sudo 密碼。

**這次的矯正**：要宣稱「做不到 X」之前，那個否定句必須來自**對 X 本身**的嘗試，不是對某一條通往
X 的路徑的嘗試。`sudo -n` 失敗只證明「這條路要密碼」；要說「沒有 root」，得先問過所有手邊的路——
在 WSL 上那包括 `wsl.exe -u root`。「做不到」是最難被事後發現的結論，因為沒有人會去重試一件
被告知做不到的事。

Twenty-fourth: asked to reinstall WSL's root-owned /usr/local/bin/csv2, I probed `sudo -n true`,
got "interactive authentication is required", and told another session and the user that this
session had no root. `wsl.exe -u root` enters WSL as root with no password; the user pointed it
out. The probe measured "does sudo need a password", not "can I become root" -- on WSL those
differ. The wrong negative was sent outward twice. A claim that something cannot be done must
come from attempting the thing itself, not one path to it; a "cannot" is the conclusion least
likely ever to be retried.

---

## 2. 證據就在輸出裡，而我沒有讀它

**6 次 / 4 天**（2026-08-29、2026-09-01、2026-09-02、2026-09-18），單日最多 3 次。

**第五次是對這個關口本身做的。** 前四次是我寫的過濾器太窄；這一次我把 `run_checked` 的輸出
整個丟進 `/dev/null`，只留退出碼。它回 1、而測試自己回報 `FAIL 0`——那個矛盾本身就是全部的
訊息，而唯一說得出原因的那段話（它掃到的兩行、以及「指令以 0 結束但輸出中有失敗訊號」那句）
已經被我丟掉了。我因此又跑了一輪才知道命中的是 T102 的**案例標題**。

skill 說「摘要樣式是附加的，失敗掃描是強制的」。**把整個輸出丟掉，是把強制的那一半也丟掉。**
一個只回傳退出碼的關口，退化成一個更難解讀的布林值——它比沒有關口更糟，因為它會讓人以為
自己走過關口了。

| 日期 | 發生什麼 | 當時的證據 |
|---|---|---|
| 2026-08-29 | T214 撞上 Windows 節點那組「警告即錯誤」的案例 | 沒有查——rebase 乾淨合併了，因為兩組在檔案的不同段落 |
| 2026-09-01 | T219 撞上 `-update-where` 的案例 | **`grep -c 'T219'` 印出 10，就在螢幕上** |
| 2026-09-02 | 改了 `--prefix` 的語意，弄壞六個既有案例 | **查了，然後親手把輸出截斷**：`grep -rn -- '--prefix' \| head -5`，而測試檔裡有 14 處 |
| 2026-09-02 | 新測試用了一個不存在的變數，`no_unset` 中止了整份測試 | **崩潰訊息被我的過濾器濾掉**：`grep -E 'T203\|T236\|^FAIL\|^PASS [0-9]'` 不匹配 `test_csv2.zsh:13148: PLATFORM: parameter not set` |
| 2026-09-02 | 判定測試是否通過 | **把 `run_checked` 的輸出整個丟進 `/dev/null`**：`run_checked ... >/dev/null 2>&1`，然後只看 `rc=$?`。它回 1 而測試 `FAIL 0`，而唯一說得出原因的那段話已經被我丟掉了 |

第二次比第一次糟：**證據已經取得、已經顯示，而下一步的動作與它矛盾。** 我把那個查詢當成一個
不需要看輸出的步驟跳過去了。編號當時早已到 229，而我假設下一個空號是 219。

**第三次又換了一種偽裝，而這一次是我親手把證據截掉的。** 要改 `--prefix` 的語意之前，我查了
既有用法——那一步是對的——然後在指令尾巴加了 `| head -5`。`test/test_csv2.zsh` 裡有 14 處，
而輸出停在第 5 行，看起來就像是全部。於是我在「已經查過、沒有其他呼叫端」的認知下改了語意，
弄壞了六個案例。

**`head` 的存在理由是讓輸出好讀，而它同時讓「還有多少沒被顯示」變得看不見。** 這與 skill 記載的
第三種偽裝是同一個東西（`test.zsh | grep ... | tail -1` 藏掉了結尾的失敗行）——只是那次藏的是
失敗，這次藏的是「數量」。

**第四次是同一天的第二次，而這次過濾器藏的是一次崩潰。** 我為新案例寫了 `$PLATFORM`，而這個
檔案裡沒有那個變數——`setopt no_unset` 因此中止了整份測試，那一行之後的一切都沒有執行，包括
統計。而我用來看結果的過濾器是 `grep -E 'T203|T236|^FAIL|^PASS [0-9]'`，它不匹配
`test_csv2.zsh:13148: PLATFORM: parameter not set`。

於是我看到的是**一整片 PASS，和一個不存在的總計**。那個「總計不見了」本身就是唯一還看得見的
症狀，而我一開始把它讀成「grep 沒抓到」而不是「測試沒跑完」。**是 `run_checked.zsh` 印出那一行的
——它掃描失敗訊號，不只印我指定的樣式，而那正是它存在的全部理由。**

這與 skill 記載的第六種偽裝是同一個形狀：**「這一次工具就在手邊，只是沒用。」**

### 矯正措施

在「取一個新的識別碼／編號／名稱」之前，不是查一下就算了——**要讀那個查詢的輸出**。而更好的
做法是讓工具回答，不要靠人記得去讀：取新編號時直接問「最大的是幾號」，而不是假設下一個空號。

**要改一個既有旗標或函式的語意之前，先 `grep -c` 數一次。** 一個數字回答的是「有沒有被截斷」，
而那正是 `| head -N` 讓人看不見的問題。要看內容再另外跑一次不帶 `head` 的——或者至少讓那個數字
與顯示的行數對得起來。

**判定一次測試是否通過，走 `run_checked.zsh`，不要自己寫過濾器。** 這是 skill 的關口 1，而它
存在的理由正是「我寫的樣式只涵蓋我預期中的訊息」。2026-09-02 那次崩潰，我自己的 grep 看不見，
它一行就印出來了。**一個總計不見了，永遠要先當成「測試沒跑完」，不是「grep 沒抓到」。**

### 現行防範：T231

**T231a 判定撞號的方式是「跨度」，不是「次數」。** 一個案例合理地會有好幾行 `ok`／`bad`
（迴圈、多個失敗分支），因此用出現次數去判會標出十幾個誤報——我第一版就是那樣，抓到 11 個，
其中 10 個是誤報。改看「同一個編號是否出現在相距 100 行以上的兩處」之後，在 1135 個案例上
**唯一超過門檻的就是那個真正的撞號，零誤報**。

**T231b 確認那次掃描真的讀到了檔案。** 與 T218a 的守衛同一個理由：一個安靜地什麼都沒讀的檢查，
會在它停止運作的那一刻通過得最徹底。那個門檻刻意設在遠低於實際值的地方——第一版寫 100 對上實際
502 之前，我先寫成 500，那是一道「差兩行就會被無關改動觸發」的守衛，而一道會亂叫的守衛是會被人
關掉的那種。它要分辨的是「讀到檔案」與「什麼都沒讀到」，那兩者相差好幾百，不是二。

---

### 第六次（2026-09-18）：我把證據送進 `/dev/null`，然後照它沒說的話行動

v0.1.2 出貨時，在 WSL 上跑：

```zsh
git fetch --tags --force origin >/dev/null 2>&1 && git checkout -q v0.1.2 && git describe && ./compile...
```

`build_rc=128`，而執行檔仍回報 `dedf635d`——上一個 commit。fetch 失敗了，`&&` 讓後面全部沒跑，而
**它為什麼失敗，被我自己丟掉了**。接著 `release.zsh` 以 0 結束並產生了一份封存：那一份是用舊執行檔
打的，而它的檢查通過，因為 checkout 與執行檔**彼此一致**——只是兩者都停在舊 commit。

拿掉那個重導再跑一次，它就成功了，並印出 `t [tag update] v0.1.2 -> v0.1.2`。

**這正是 v0.1.1 出貨時記下來的那一條**（「`git fetch --tags` 在遠端 tag 移動過時會失敗，而我用 `&&`
串接又把訊息丟掉了——於是兩個節點的 merge 從來沒執行，卻回報 `at=v0.1.1`」）。那一次我把訊息丟在
`&&` 裡，這一次我明確地把它重導到 `/dev/null`。**同一個結論，換一種丟法。**

抓到它的不是退出碼——`release_rc=0`。是我讀了 `./release/csv2 --version` 那一行，看到它說的是舊 commit。
現在每一個節點的那一輪都先印 `at=$(git rev-parse --short HEAD)`，而封存收下之前先看執行檔裡刻的 id。

Sixth: I redirected the evidence to `/dev/null` and then acted on what it had not said. On WSL
during the v0.1.2 release, `git fetch --tags --force origin >/dev/null 2>&1 && ...` -- the fetch
failed, `&&` stopped everything after it, and why it failed was thrown away by me. release.zsh
then exited 0 and produced an archive from the STALE binary, because its check compares the
binary against the checkout and both were consistently one commit behind. Re-run without the
redirection it succeeded, printing `t [tag update]`. This is the lesson recorded during v0.1.1 --
discarded there by `&&`, discarded here by an explicit redirect. What caught it was reading the
`--version` line, not the exit status, which was 0.

---

## 3. 一條規則只套用到它成立範圍的一部分

**23 次 / 10 天**（2026-09-01、2026-09-02、2026-09-03、2026-09-04、2026-09-06、2026-09-07、
2026-09-08、2026-09-10、2026-09-18、2026-10-07），單日最多 5 次（2026-09-03）。

*數字的權威來源是 `mistakes_counter.csv2`；這一行是它的副本。副本會漂，而那本身是第 1 類——
2026-09-08 第 1 條的這一行就被抓到落後了八次。*

| 日期 | 案例 | 規則被套用到哪裡 | 沒有被套用到哪裡 |
|---|---|---|---|
| 2026-09-01 | **KU** | 「無後綴檔案裡沒有東西可疑」用在資料列上 | 同一張表的 `\|---\|` 分隔列 |
| 2026-09-02 | **KV** | `--prefix` 要裝進 `DIR/bin` | **正確的用法就在同一個函式裡** |
| 2026-09-02 | **KW** | 2026-08-25 修過的「位元組相等」問法 | 同一個檔案裡的第二處 |
| 2026-09-02 | **KX** | `.lines` 裡空行是資料（讀取、`-update` 都同意） | `-insert`／`-append` |
| 2026-09-03 | **LC** | 「不要把跳過寫成數字，讓案例自己記錄」 | Windows 那一支的 `+= 6`，**而那條規則就寫在它上面的註解裡** |
| ~~2026-09-03~~ | ~~**T229**~~ | **這一列是錯的，見下方更正**——T229 一直都被計數，只是走另一個機制 | 而錯的原因本身是同一個形狀 |
| 2026-09-03 | **strerror** | 「Windows 上不能用 deprecated 的 CRT 函式」 | 既有 5 個呼叫都在 `#if` 分支內，我新加的那個不在——**弄壞了 Windows 建置** |
| 2026-09-03 | **T241 自己** | T218 記著它的掃描需要兩半：組出探針字串、排除註解裡的反面示範 | 我只套用了第一半——**在為這一條而寫的那道守衛裡** |
| 2026-09-03 | **`comm`** | 「不要依賴外部工具的存在」，而且同一個檔案裡有一個 `only_in_first()` 就是為此而寫的 | 我在它下方八百行處寫了第二份實作，用的正是那段註解說「這裡沒有」的工具 |
| 2026-09-04 | **`errnoText`** | 「errno 要轉成文字」，而 `Platform.errorText()` 早就存在、有 Windows 分支、被六個地方呼叫 | 我在同一個檔案裡、相隔七十行，寫了第二份實作，而它在 Windows 上編不過 |
| 2026-09-06 | **LJ** | 第 12 階段把 `--headers 0` 映射成 `.lines`——`.md` 那條路改了、stdin 那條路改了 | **無後綴檔案那條路沒改**，而正確的寫法在同一個檔案裡、相距五十行 |
| 2026-09-08 | **PH** | 第 98 回合修正了「密文是 base64、所以空儲存格分辨不出來」——改了英文那一段，也改了中文的**量測表格** | **中文的加密段落**。兩份檔案在同一個 commit 裡都開著，而那一段被留在原地，繼續說著英文段落正在道歉的那件事 |
| 2026-09-08 | **PR** | 第 99 回合把「`code` 跨版本穩定」那句承諾從**英文版**移除——因為正是它讓封閉清單變成承重的 | **中文版**。而這是在我**同一個回合裡**才剛記下 PH（同一個錯，隔壁一段）並為它寫了 T287a 之後 |
| 2026-09-08 | **PS** | 第 99 回合把「早退的消費者拿到 141」寫進兩份文件 | **它的前提**。那句話在大檔上為真、小檔上為假，而我是在一個大檔上觀察到它的。一個宣稱的**邊界**也是它成立範圍的一部分 |
| 2026-09-08 | **QB** | 修 QA 時把 Windows 的 `resolved()` 改成只做「拼法正規化」，並在註解裡說「不必跟隨 symlink，因為 `sameFile` 會另外問身分」 | **`resolved()` 也決定「寫到哪裡」**。七個 Windows 案例：經由 symlink 的 `--in-place` 會換掉那個連結，而不是寫進它的目標 |

### 為什麼它不會報錯

**因為被套用到的那一部分是對的。** 測試通過、編譯器沉默、修正看起來完成了。沒有任何東西
知道「這條規則還有第二處」——那個知識只存在於「剛剛想通它的那個人」腦中，而那個人已經去
處理下一件事了。

KV 是最純粹的形式：**正確的寫法就在同一個函式裡**，相隔幾行。LC 更難堪一點——那條規則
不只存在，還被寫成一段註解放在違反它的那一行**正上方**，說「把數字寫在這裡，是多一個會
忘記的地方」。它說出了病因，然後留下了病。

### 第八次發生在「為這一條而寫的那道守衛」裡

T241 第一次執行就失敗了，抓到的是**它自己**：探針字串 `T999_SKIPPED=1` 就寫在測試檔裡，於是
掃描把它當成一個未被計數的旗標。

`mistakes.md` 早就記著這件事——第 1 條裡寫著 T218b 出過一模一樣的事，「探針的文字因此改成組出
來的」。**我讀過那段，然後照樣寫下了字面值。**

修好之後它再次失敗，這次抓到的是我**註解裡**那句解釋（它提到了旗標樣式）。而 T218 的紀錄裡，
那個修法有**兩半**：「探針的文字改成組出來的」**和**「註解裡的反面示範被刻意排除」。

**我讀了那個先例，套用了第一半，漏了第二半。** 那正是這一條本身的定義——十分鐘內，在為這一條
而寫的那道守衛裡面。

這件事對「該用什麼矯正措施」是決定性的：**再寫一次提醒沒有用，因為提醒已經寫過了，而且我讀了
它。** 有用的是那道會自己失敗的檢查——它在兩輪之內把我的兩次疏漏各指名了一次。

skill 裡有一模一樣的先例：「這一次發生在為了防它而寫的腳本裡。」現在這棵樹有兩個。

### 第十次重複的是一整個函式，而它就在同一個檔案裡相隔七十行

`errnoText` 是我在 2026-09-03 為了「不要把每種 stat 失敗都塌縮成 nil」而加的。它需要「把 errno
轉成文字」，而 `Platform.errorText()` **早就存在**：同一個檔案、相隔約七十行、已經有一個
`#if canImport(ucrt)` 分支，而且被六個地方呼叫——也就是說**那個 Windows 分支早就被編譯過**。

我寫的那一份在 Windows 上編不過。有趣的是它壞的地方不是我以為的那一行：`strerror_s` 一個字都
沒被抱怨，炸的是下一行的 `String(cString: buf)`——被廢棄的是吃**陣列**的 overload，而這棵樹
其他地方用的指標形式不是。既有的 `errorText` 兩者都避開了，它用 `String(decoding:as:)`。

**我花了兩輪往返去問一台編得起來的機器，而答案就在同一個檔案裡。**

那兩輪還包括我為了「`size_t` 到底映射成 Int 還是 UInt」而加的 `numericCast`——一個為了迴避
「我答不了的問題」而寫的防禦。而既有的 `errorText` 直接寫 `buffer.count`，且已經編過，所以那個
問題早就有答案了。**一個為了未知而寫的防禦，在那個未知其實已被回答時，只是多一份要維護的東西。**

修法：刪掉那 47 行，改用 `Platform.errorText(e)`。

### 第十二次：那道守衛的誘餌，是由寫樣式的同一個人想出來的

2026-09-06。使用者問「我們不是說過這個專案不用 Perl 嗎，為什麼有 `shasum`」——`shasum` 在 macOS 上
是一支 Perl 腳本。我寫了 T249 去機械式地擋住它，樣式是「找位於**指令位置**的那個名字」：

```zsh
grep -qE "(^|[|;(&])[[:space:]]*${_b}[[:space:]]"
```

同時我寫了 T249b 當作否定測試：造一個含有呼叫的誘餌檔，要求掃描命中。**T249b 通過了。**

然後我把一個真的違規植回 `install.zsh`：

```zsh
sum_of() { shasum -a 256 "$1" | cut -d" " -f1 }
```

**T249a 照樣 PASS。** 那個名字在 `{` 之後，而 `{` 不在我的字元類裡。

**而 T249b 在同一刻也是通過的**——因為那個誘餌是我寫的，而我會把違規寫成我想像得到的形狀。

| 那個檢查問的（代理） | 它以為在問的（問題） |
|---|---|
| **這個樣式抓不抓得到我想像的違規** | **這個樣式抓不抓得到違規** |

**一個否定測試，若它的誘餌由寫樣式的同一個人設計，只證明得了那個人與自己一致。** 這與本檔第 1 條
裡那句「用 csv2 自己算 SHA-256 只能證明它與自己一致」是同一個形狀，只是換到了守衛這一層——而那句話
就寫在同一個檔案裡，相隔幾百行。

**修法有兩層。** 樣式改成「在程式碼裡找**任何位置**的那個名字」，因為位置猜不過去，而註解改用「剝掉
整行註解」來排除；誘餌則改成**那個打敗了第一版的形狀**（函式主體裡、大括號之後），並在註解裡寫明為什麼
是那個形狀。

**判準：一道新守衛在被相信之前，必須對一個「不是你為它設計的」違規失敗一次。** 最好的來源是那個真的
發生過的違規——這次它就在 git 歷史裡，我只要把它貼回去。

### 第十八次：那條規則已經有名字、有紀錄、有修正，而我又寫了一次

2026-09-10 寫 `publish.zsh` 時，我寫下：

```zsh
inner=$(zstd -dq -c -- "$a" | tar -tf - | grep -E "^$stem/csv2(\.exe)?$" | head -1)
[[ -n $inner ]] || { print -u2 -- "$base 裡面沒有 $stem/csv2"; exit 1 }
```

底下那一行是我特地為「封存裡沒有它宣稱的執行檔」寫的拒絕。它永遠不會執行。在 `errexit`
與 `pipe_fail` 之下，一個找不到東西的 `grep` 回傳 1、命令替換繼承它，於是那個**賦值**先把
腳本殺掉——在拒絕來得及說明之前。

這個形狀有名字：`todo/known-defects.md` 的 **PE**，`measure_parallel_rss.zsh` 裡的同一個
寫法，已經診斷過、已經修好、已經連同重現步驟寫下來。我沒有查那份紀錄，我憑記憶重寫了一支
腳本裡的同一段邏輯。

**它與這一條的其餘十七次是同一件事，只是方向反過來。** 前面那些是「修好一處，樹裡還有第二處
沒修」；這一次是「修好之後，新寫的程式碼又長出一處」。規則成立的範圍包含**之後才寫的東西**，
而那一半沒有任何東西在看。`grep -c` 找得到既有的重複，找不到還沒被寫出來的那一個。

The eighteenth is the same entry inverted. The other seventeen were "fixed one site, a second
site in the tree still has it". This one was "fixed it, then grew a fresh site in new code".
The scope where a rule holds includes what gets written after it, and nothing watches that
half: counting existing duplicates cannot find the one not yet typed. The shape already had a
name -- PE in `todo/known-defects.md`, with the reproduction -- and I rewrote it from memory
instead of reading the record.

### 第二十一次：快路徑自己算了一次格式，而正常路徑那條規則它沒有

`openInput()` 帶著一條明確的規則：**一個 `.md` 加上 `--headers 0` 是「散文、逐行讀」**。而
`runAppendFast()` 自己又算了一次格式，先試副檔名——於是 `.md` 一定命中，那個覆寫從來沒被看到。

結果是：同一個檔案、同一個旗標、同一次執行，`-insert` 成功而 `-append` 拒絕，理由是散文裡的一個
逗號。

```
csv2 --headers 0 -append 'X' -i r.md --in-place   → record 2 has 2 fields but the header has 1
csv2 --headers 0 -insert 2 'X' -i r.md --in-place  → 成功
csv2 --headers 0 -append 'X' -i r.md -o out.md     → 成功
```

**三個結果把範圍縮到只剩一個東西**：`--in-place` 的追加**快路徑**。而快路徑是後來加的——這一條
的形狀從來都是這個：規則先存在，第二份實作後來長出來，而它少了一個情況。

**修法是讓快路徑退讓，不是給它第三份副本。** 一份新的副本會是同一個機制的下一個實例；而
`.md` 表格在被解析之前先被翻譯，逐位元組追加本來就服務不了它。

**這一次是別人找到的。** 我沒有在找它，而它已經在那裡一段時間了。

The twenty-first: `openInput()` carries the rule that a `.md` with `--headers 0` is prose read
line by line; the append FAST PATH resolves the format itself, extension first, so the override
was never seen. Same file, same flag, same run: `-insert` accepted it and `-append` refused over
a comma in prose, while `-o` accepted it too -- three results narrowing it to one thing. The fast
path was added later, which is always this entry's shape: the rule exists, a second
implementation grows beside it, and it is short a case. Fixed by having the fast path decline
rather than by writing a third copy. Found by someone else; I was not looking for it.

### 第二十次：守衛找了四種形狀裡的三種，而漏掉的正是這棵樹存在的那一種

全域規則列了四種「自己切 CSV」的寫法。我照著那四行寫 T301 的樣式，**寫了三行**：

```
cut -d, -f3        ✓
awk -F, '{...}'    ✓
${line%,*}         ✗   ← 漏了
IFS=, read -r a b  ✓
```

漏掉的那一個，正是 2026-08-15 改寫 `TARGET_PACKAGES.csv` 中 `status_notes` 欄中段的那一個——
**這棵樹存在的直接原因**。它在測試套件裡有兩處（T34b、T197），兩處都「偶然地正確」，而其中一處的
註解自己就寫著 `secret is the last column in this fixture`：**那是一個對 fixture 的假設，不是對
格式的保證。**

沒有理由，就是停在第三行。而這一條真正的形狀就是這個：**範圍的邊界是被隨手決定的，而沒有任何
東西會指出那個邊界在哪裡。**

**最難看的是它被發現的方式：另一個 session 把它的守衛指向這棵樹。** 我自己的守衛，在自己的樹上、
對著這個專案最在意的那個形狀，回報了乾淨。一個只涵蓋四分之三的檢查，與一個完整的檢查，在輸出上
分不出差別——兩者都印 PASS。

The twentieth: the pattern was written from the four lines of the rule and stopped at three, and
the missing shape, `${line%,*}`, is the one that rewrote status_notes in TARGET_PACKAGES.csv --
the direct reason this tree exists. Two sites in the suite, both correct by accident, one of
them saying so in its own comment: "secret is the last column in this fixture", an assumption
about a fixture rather than a guarantee about the format. No reason for the boundary; it was
simply where writing stopped, which is what this entry always is -- an arbitrary edge with
nothing to point at it. It was found because another session aimed ITS guard at this tree.
Mine, on its own tree, at the shape this project cares about most, reported clean: a check
covering three quarters and a complete one are indistinguishable in their output. Both print
PASS.

### 第十九次：修好了一種形式，而範圍還有第三種——而那一次的修正比缺陷更糟

`release.zsh` 檢查「執行檔回報的 build id 與這個 checkout 相符」。它到今天為止錯了三次，每一次
都是去**列舉** `git describe` 可能回答的形式：

| 版本 | 寫法 | 它涵蓋不到的 |
|---|---|---|
| 1 | 拿 `(SHORTHASH` 比相等 | tag 出現後的 `v0.1.0-4-g3515258` |
| 2 | 「雜湊出現在任何位置」 | **tag 上的 `v0.1.0`——裡面沒有雜湊** |
| 3 | 「那個 id 出現在任何位置」 | 什麼都涵蓋得到，但**它放行了不該放行的** |

第 2 版讓它在 `v0.1.0` 上拒絕——**那是一支發行腳本存在所要服務的唯一那個 commit**——訊息還說
「發行前請重新建置」，而重建產生的是同一個字串。

**第 3 版是我今天寫的，而它比它取代的缺陷更糟。** `v0.1.0` 是 `v0.1.0-13-g1750de3` 的子字串，
所以一個晚了十三個 commit 的執行檔會被當成那次 release 出貨。原本的缺陷只是拒絕了一個好的建置；
我的修正會放行一個壞的。

**它是靠測「拒絕」那個方向抓到的。** 三個版本的「通過」方向看起來都是對的——那個方向從第 1 版
起就一直對。一道守衛的價值全部在它拒絕的那一側，而那一側不會有人主動去看。

正確的寫法不是第四種列舉，是**錨定**：版本字串的格式是 `csv2 <版本> (<id>)`，所以比對結尾
`*"($EXPECTED_ID)"`。T299 把它釘住，而且是從 `release.zsh` 裡**取出**那個運算式來測的——抄一份
就是第四個會忘記更新的地方。

The nineteenth is the same check corrected twice and still not covering its range -- and the
correction I wrote today was worse than the defect. Version 1 compared equality against
`(SHORTHASH` and broke when v0.1.0 made describe answer `v0.1.0-4-g3515258`. Version 2 looked
for the hash anywhere and still assumed one was there, so it refused AT a tag, where describe
answers `v0.1.0` and nothing else -- the one commit a release script exists for -- advising a
rebuild that produces the identical string. Version 3, mine, looked for the id anywhere:
`v0.1.0` is a substring of `v0.1.0-13-g1750de3`, so a binary thirteen commits later would have
shipped as the release. The original defect refused a good build; my fix would have passed a
bad one. It was caught by testing the REFUSAL direction -- the passing direction had looked
right in all three versions, which is the half of a guard nobody re-reads. The answer was not
a fourth enumeration but an anchor, and T299 pins it by extracting the expression from
release.zsh rather than keeping a fourth copy of it.

### 最危險的形式：兩個方向相反的錯誤互相抵銷

2026-09-03 一天之內出現了一對：**LC** 讓預期略過數多了一，而同一天加入的 **T240** 有跳過
卻沒有計數、讓它少了一。

**放著不管，它們會抵銷。** 那個檢查會通過、兩個錯都留在原地，而下一次真正的漂移會藏進那個
總和裡。一道驗證「總數」的守衛可以被兩個錯誤打敗。

這就是矯正措施的形狀：**驗證對應關係，不要驗證總和。**

### 現行防範：T241

**T241a 檢查的是對應關係**——每一個被設定的 `Txxx_SKIPPED` 旗標都必須被預期略過數消費，
反之亦然。兩個方向相反的錯誤在這裡不會抵銷，因為它比對的是兩個集合而不是兩個數字。

**更正（2026-09-04）：那個「找到 T229」是假的。**

T241a 在被寫出來的過程中回報 `T229_SKIPPED` 有設定、沒有消費，而我把它當成「一個從未被計數的
跳過」寫進了這張表、寫進 commit message、也寫進測試檔的註解。**它一直都被計數著**——`want_skip`
有兩種累加方式，而我只看到一種：

| 機制 | 誰用 |
|---|---|
| 旗標消費區塊的 `${X:-0}` | 跑在那個區塊**之前**的案例 |
| 案例自己 inline 加 | 跑在那個區塊**之後**的案例，例如 T229 |

兩種都對——一個跑得晚的案例，它的旗標在區塊執行時還沒被設，只能自己加。

**所以那不是「守衛抓到一個既有實例」，是「守衛的模型只涵蓋一半，而我沒有去讀旗標周圍的程式碼
就相信了它的輸出」。** 我為它補的那行消費是死碼（在 13908 執行，而旗標到 14114 才被設），
而 T241a 能通過只是因為那行死碼把名字補進了它要的清單——把死碼拿掉，它就會對一個計數完全正確的
案例判失敗。

這件事本身是這一條的又一個實例，而且是最難看的一種：**一條不成立的缺陷記錄比沒有記錄更糟**，
因為下一個讀者會相信它，而它旁邊沒有任何東西會反駁它。修法是讓機制只剩一種：每個旗標都由一行
`${X:-0}` 消費，跑得晚的案例就把那一行放在它後面。見 known-defects 的 LG。

**這一條真正的第一個實例仍然成立**（T218b 抓到 T218a 的空洞通過），只是它不在這裡。

T241b 用一個真的含有「未計數旗標」的檔案證明那個掃描會咬，並使用**同一份實作**而不是複本
——與 T218b、T239b 同一個理由。

**仍缺：一般形式。** T241 擋的是「跳過旗標」這一個具體形狀。KV、KW、strerror 那種
「程式碼裡同一條規則的第二處」還沒有守衛，而那是這七次裡的三次。目前能做的只有矯正措施
那一行：**修好一處之後先數，再宣稱修好。**

**「總數」與「集合」各擋一半，正解是兩者都要**——而**這條規則早就寫在
[`blind-test-flow.md`](./blind-test-flow.md) 第 11 節裡**：「要看 SKIP 清單，不要看 PASS 數……
真正要緊的答案是那七個 SKIP 是同樣的七個」。2026-09-04 我在比對 guest 新舊 image 時把它當成一個
新的洞見講了一遍，而它就在我自己這棵樹的流程文件裡。

**那件事本身就是這一類的一個實例**（不另計數）：我沒有去讀已經存在的規則，於是寫了第二份。
一份規則存在於兩個地方就會漂移，而這棵樹已經為此刪掉過全域 `CLAUDE.md` 裡那張缺陷表。因此這裡
**不重述那條規則**，只記它適用於預期略過數：T69b 目前只比總數，那是刻意的（理由在它旁邊的設計
註解），缺的是另一半而不是換掉這一半。詳見 known-defects 的 LG。

---

### 第二十二次（2026-09-18）：正確的做法就在同一個檔案裡，往下二十行

`release.zsh` 在三個地方把絕對路徑交給原生 Windows 工具（兩次 `zstd`、一次 `csv2.exe` 自己），而
Windows 上 `${0:A:h}` 是 MSYS 風格的 `/c/Users/...`，那些工具開不了它。QO。

**而寫 sha256 的那一段，就在同一個檔案裡再往下二十行，本來就是對的：**

```zsh
( cd -- "$DIST" && sha256sum "$STEM.tar.zst" > "$STEM.tar.zst.sha256" )
```

先 `cd` 進去，再用裸檔名。那個做法已經被發現、被寫下、被採用過一次——只是沒有被推廣到它成立的
其餘範圍，而沒有任何東西會指出這件事。

**這一次的特別之處是「範圍」的形狀**：不是「同一種寫法出現了 N 次而我修了 N-1 次」，而是「一個
正確的做法只長在它第一次被需要的那個位置」。它更難用 grep 找——要找的不是一個錯的樣式，是一個
對的樣式的**缺席**。

Twenty-second: release.zsh handed native Windows tools an absolute MSYS path in three places,
while the sha256 block twenty lines further down in the same file already did the right thing --
cd into the directory, use a bare filename. The practice had been found, written and adopted
once, and never carried to the rest of its range. The shape here is harder than the usual one:
not a wrong pattern repeated N times and fixed N-1, but a correct practice growing only where it
was first needed. grep finds a wrong pattern; it does not find the absence of a right one.

### 第二十三次（2026-10-07）：dispatcher 早就知道，而我兩次替「繞過它」寫更正

QT 的四節點驗證，我對 Windows 下的遠端命令是 `cmd /c ".\\compile_csv2_win.bat"`——照 09-18 我自己寫在 QK 底下的
那則更正抄的。在 MINGW64 的路徑轉換下 `/c` 變成 `C:/`，批次檔沒有執行，rc=0。我接著寫了**第二則**更正，說
「`MSYS2_ARG_CONV_EXCL="*" cmd /c` 兩種 shell 下都成立」。

那一行一字不差地寫在 `compile_csv2.zsh` 的 Windows 分支裡，從 KY 之後就在；AGENTS.md 用粗體寫著「不要自己叫
`compile_csv2_win.bat`，跑 `./compile_csv2.zsh`」，並說明 KY 的成因**正是**「叫節點直接跑批次檔」。兩則更正都
在改進繞路的方式，沒有一則說「不要繞」。而 AGENTS.md 自己的最後一句（「手動的形式是 `cmd.exe //c`」）也是
只在一種 shell 下成立的寫法——規則對了，它附帶的例外寫法沒跟上。

是使用者要求「第 3 項也做」時，去搜尋誰在說明這個呼叫，才看到的。現在 AGENTS.md 的例外改成「原樣照抄
dispatcher 那一行」，遠端命令一律 `cd ~/proj/csv2 && ./compile_csv2.zsh`，已在 Windows 上驗證會建出新的執行檔。

Twenty-third: I built on Windows with a hand-written `cmd /c`, copied from my own correction of
09-18, and when it built nothing I wrote a second correction improving the bypass -- while the
dispatcher had carried the working line since KY, and AGENTS.md said in bold not to invoke the
batch file at all. AGENTS.md's own fallback (`cmd.exe //c`) was shell-dependent too. Found only
when searching for every place that explains the call.

---

## 4. 說了要做，然後沒有做，而沒有任何東西會回報

**10 次 / 4 天**（2026-09-02、2026-09-03、2026-09-07、2026-09-10）。前五次全部在同一次
盤點中被發現；第 6 次之後不是。

被說出口、然後沒有做的：

| 說過的 | 它留在原地做了什麼 |
|---|---|
| 改寫 `AGENTS.md` 為「跑 dispatcher」 | **仍在教人繞過 dispatcher，而那正是 KY 的成因** |
| 在 KY 補上「dispatcher 早就擋掉了」 | 一條讀起來像「這棵樹缺守衛」的缺陷記錄 |
| 改 `fileKind` 不要把每種 stat 失敗塌縮成 nil | 一句在每個平台上都可能為假的訊息 |
| T203 的 skip 理由實測不成立 | 兩個過期的前提，等下一個人再花一輪去量 |
| `mistakes.md` 第 2 條記那次 | 一條少算一次的紀錄 |

**是使用者問「有沒有做」才發現的。** 沒有任何機制追蹤一個說出口的意圖——它不是任務、不是
測試、不是檔案，它只是對話裡的一句話。而其中三件不只是「沒做」，是**留在原地繼續誤導人**。

這與這個 repo 自己的規則是同一件事：`CLAUDE.md` 說「不要在一個被回報的缺陷被寫下來之前就
去修它」，理由是「一個只存在於 session 逐字稿裡的缺陷，留給下一個讀者的是一棵乾淨的樹和
一份全過的測試」。**一個只存在於逐字稿裡的承諾是同一種東西。**

### 第六次：我把「每一列都重新量測過」寫進一張表，而我只量了一列

2026-09-06，盲測回報「什麼時候該停止使用它」那張表裡有一列已經過時（`-count` 早就做出來了）。我修掉
那一列，**並把那張表的前言改寫成「下表每一列都是 2026-09-06 實測的」。**

我沒有量其餘各列。

隔天第 80 回合回來，指出同一張表裡的另一列說「把搜尋限定在一欄」根本不提供，還警告用 `-contains`
計數會「安靜地錯」——而 `--search-column` 就記載在**同一份文件、上面 260 行處**。

**那句前言在我寫下它的那一刻就是假的。** 而它比原本沒有那句話更糟：一張自稱「每一列都被重新量測過」的表，
會勸退下一個原本想去查證的人。我不只留下了一個錯誤，還在它上面加了一道保證。

| 我說了會做的 | 實際做的 | 什麼會回報這件事 |
|---|---|---|
| 重新量測那張表的每一列 | 量了被指出的那一列 | **沒有東西** |

**這一條與本節其他幾次的差別，在於那個宣稱是「關於我自己的工作」。** 前幾次是說了要做某件事然後忘了；
這一次我把「已經做完」寫進了成品，於是那份成品開始替我背書。

**矯正（機械式的）：不要寫「全部都檢查過了」這種宣稱，除非那個檢查是一支跑得起來的東西。** 如果檢查
是手動的，就寫出「檢查了哪幾列、什麼時候」——一份具體的清單會露出它的缺口，一句概括不會。而這次真正的
修法是 T252a：把那一列變成一個**會失敗的測試**，那樣它就不能再悄悄過時。

I rewrote a table's preamble to say every row had been re-measured, having
re-measured the one row I was told about. The next round found another false row
in the same table, documented 260 lines above it. The sentence was untrue at the
moment I wrote it, and it was worse than saying nothing: a table claiming to be
verified discourages the next person from checking. Do not write "all of these
were checked" unless the check is something that runs; if it is manual, list
which ones and when -- a list shows its gaps, a summary hides them.

### 第七次：我把一個觀察推廣成一句通則，而沒有量那個推廣

2026-09-07，第 86 回合的修正裡我寫下：「**一次執行可以給好幾個編輯動詞。**」——沒有任何限定，
涵蓋全部六個動詞。

我測過的是 `-insert 2 'NEW' -delete 4`。那一對可行。

第 87 回合測了另一對——`-delete -col a` 加上以欄名定址的 `-update 1:d`——而程式**寫進了錯的欄位**，
rc=0、兩條串流都空的。我那句話承諾了一種程式並不具備的可組合性。

| 我量的 | 我寫的 |
|---|---|
| **兩個「列」動詞可以一起給** | **任意幾個動詞都可以一起給** |

**推廣一個觀察，與量測那個推廣，是兩件事。** 前三次（第 80、82、85 回合）我寫的是「太一般的真話」
——一句在我當時情況下為真、但少了條件的句子。這一次不同：**我寫的是一句假話**，而它假的地方，
正是我沒有去試的那一半。

**判準：一句宣稱「X 類的東西都可以」的話，要嘛至少量兩個彼此不同的 X，要嘛就把它縮回你真的量過
的那一個。** 那句話現在為真了——因為 MS 被修好了——但它在寫下的那一刻不是。

I generalised one measurement into a rule and did not measure the generalisation. I had tested
two ROW verbs together and wrote that any verbs may be combined; the next round combined a
structural COLUMN verb with a column address and the program wrote to the wrong column. The
previous three of these were true statements missing their condition; this one was false. A
claim that "any X may be combined" needs at least two unlike X measured, or it needs shrinking
back to the one that was.

### 第八次：同一段落裡，我修了被指出的那一句，沒有量它旁邊的兩句

2026-09-07。第 85 回合指出「`--headers 1|2` 對 `.csv2` 會被拒絕」是錯的，我把它改成「拒絕的是不一致」。

隔天第 89 回合回來，指出**同一段落裡另外兩句也是假的**，而且**彼此矛盾、相距四行**：

- 「`0` 則無論副檔名說什麼都會被拒」——四種副檔名全部 rc=0
- 「它也是唯一一個『會宣告的副檔名蓋不過去』的值」——`.csv` 搭配 `--headers 0` 仍然依逗號切割

**這是第六次（4.6）的縮小版，而縮小讓它更難原諒。** 那一次我沒有重新量「一張表的其餘各列」；
這一次我沒有重新量「同一個段落裡的下一句」——而我正在編輯那個段落，那兩句就在我游標的四行之內。

**判準因此要縮到最小的可操作單位：改一句話時，把它所在的那個段落整段重跑一遍。** 不是那份文件、
不是那一節——是那一段。段落是「一組彼此有關的宣稱」的自然邊界，而彼此有關的宣稱正是最容易一起
過時、也最容易只修一句的東西。

Eighth, and a smaller version of the sixth which makes it harder to excuse. Fixing one false
sentence, I did not re-measure the two beside it -- in the same paragraph, four lines from my
cursor, and contradicting each other. The unit of re-measurement is the PARAGRAPH: a paragraph
is the natural boundary of a group of related claims, and related claims are exactly what goes
stale together and gets fixed one at a time.

### 第九、第十次：commit 訊息描述了樹裡沒有的東西，兩次都是同一條命令列造成的

2026-09-10，同一天兩次：

| 次 | 訊息說了什麼 | 樹裡實際是什麼 |
|---|---|---|
| 9 | 「`compile_csv2_linux.zsh` 已改為可執行」 | 索引被 `git add -A` 改回 100644（QE） |
| 10 | 「QH 的追加已寫入 known-defects.md」 | 那段編輯失敗了，紀錄不存在 |

**兩次的成因一模一樣，而且它不在人的注意力上，在命令列的語法上：**一次編輯與一次提交之間，
用的是**換行**而不是 `&&`。換行是一個「無論如何都繼續」的分隔符。

**編輯失敗不會阻止提交。** 第 9 次是編輯其實成功了、但被後續的 `git add -A` 抵銷；第 10 次是編輯
本身以非零結束——而兩次的下一條命令都照跑不誤。

### 2026-09-17：拿那張表去對一次，而一份紀錄可以有兩種壞法

`mistakes_prevention` 的那張表寫著：**同一天內重複 → 固化做法就夠；跨天重複 → 必須是機械的。**
我讀過它很多次，一直當成一張**分類**的表——用來說明「這一條屬於哪一種」。它其實是一張**決策**的
表：拿每一條去對，它會說出「這一條現在該有什麼」。

對這裡七條跑一次：六條跨天，五條有機械守衛（T218／T231／T241／T297…）。剩下兩條——

- **第 7 條**沒有守衛，而條目自己說明了為什麼：失敗發生在**下判斷之前**，不在任何產物上，沒有東西
  可以掃。那是一個**有理由的例外**。
- **第 4 條**的 `guard` 欄寫著「這是單日集中……**若再跨一天發生**，就需要一道真正的檢查」，而同一份
  計數器往左三欄寫著 **10 次 / 4 天**。

**那個條件早就滿足了**，而 `mistakes.md` 的內文在 2026-09-10 當天就記下了矯正措施（用 `&&` 而不是
換行）。只有那一欄沒動。

### T298 為什麼看不到它

T298 比對的是「內文裡的次數」與「計數器裡的次數」。**兩份紀錄對數字是一致的，對那些數字的意義才
不一致。** 一個數字更新了，而「根據那個數字該做什麼」的判斷停在寫下它的那一天。

### 兩種壞法，而比較輕的那一種比較難發現

另一個 session 對它自己的樹跑了同一次盤點，找到的是不同的東西，而那個對照值得留著：

| | 形狀 | 怎麼浮現 |
|---|---|---|
| **自相矛盾** | 條件寫在紀錄裡、已經滿足、而結論沒動 | 兩欄對不上，**比對得出來** |
| **標準未達** | 規則寫在 skill 裡、適用、而沒有人做 | **沒有任何一欄會與另一欄對不上** |

**後者比較輕——沒有一份文件在說謊——但它更難自己浮現。** 要發現它，只能主動拿那張表去對每一條；
沒有任何內部的不一致會把它推到眼前。

A record can fail in two ways, and the milder one is harder to surface. The table in the
mistakes_prevention skill says same-day clustering needs a solidified practice while a cross-day
repeat needs a mechanical check. Read as a classification it explains which kind an entry is;
read as a DECISION it says what each entry should have by now. Running it over these seven found
six cross-day, five with a mechanical guard, entry 7 a justified exception, and entry 4 carrying
a guard column that said "if it ever repeats across a day, a real check is needed" beside a count
of ten over four days -- the condition had been met and the prose had recorded the corrective the
same day, while that one column never moved. T298 cannot see this: both records agree about the
numbers and disagree about what the numbers mean. The other session's audit of its own tree found
the other shape -- a standard in the skill that applies and was never met -- which is milder,
since no document is lying, and harder to notice, since no column contradicts another. Only
taking the table to each entry deliberately finds it.

### 這一次有機械修法了

第 4 條在此之前寫的是「依 skill 的判準這是單日集中而非跨日再犯……若再跨一天發生，就需要一道真正
的檢查」。**它跨天再犯了**，所以那道檢查是這個：

> **把編輯與提交用 `&&` 串起來，不要用換行。**

它是語法層面的，不需要記得，而且第 10 次會被它擋下來。它擋不住第 9 次那種「編輯成功、被後續命令
抵銷」的形式——那一種只能靠**提交之後去看那個東西在不在**，而那也正是兩次真正被發現的方式：
不是靠命令失敗。

**附帶一個當場的示範**：這一節的第一版寫不進去，因為我在裡面放了一段示範用的 shell 程式碼，而
那段程式碼裡有一行字面上的 heredoc 結束標記——它把承載這一節的那個 heredoc 提前關掉了。一段
關於 shell 陷阱的說明，本身踩了一個 shell 陷阱。

Ninth and tenth, on one day, with one cause that lives in the command line rather than in
anyone's attention: an edit and a commit separated by a NEWLINE instead of `&&`. A newline is a
"continue regardless" separator, so a failed edit does not stop the commit after it. Once the
edit succeeded and a later `git add -A` undid it (QE); once the edit exited non-zero and the
commit ran anyway (QH's addendum). Entry 4 previously said a cross-day repeat would need a real
check, and this is one: join the edit to the commit with `&&`, never a newline. It is
syntactic, so it does not depend on remembering. It does not cover the ninth's shape -- an edit
undone by a later command -- and nothing does except going to LOOK at the thing after
committing, which is how both were actually found. The first attempt at writing this section
failed for a related reason: it contained an illustrative shell snippet whose text included a
literal heredoc terminator, which closed the heredoc carrying the section early.

### 另一半，2026-09-17：那道檢查造出來了

上面那一段說 `&&` 擋不住第 9 次的形狀（編輯成功、被後續命令抵銷），而那一種「只能靠提交之後去看
那個東西在不在」。**去看**這件事現在有工具了：

```
~/.claude/skills/mistakes_prevention/scripts/claim_check.zsh [-C REPO] <commit> <樣式> [<樣式> ...]
```

對每個樣式在 `<commit>` 與 `<commit>~1` 各數一次命中，只有「之前 0、之後 >0」算通過。
`0 → 0` 是「訊息說了樹裡沒有的東西」；而「改動之前就已經在」也算失敗——**包含 `1 → 2`**，
那是刻意的，因為一個改動前就存在的樣式對那次改動什麼都沒說。

**它先被證明會咬，才被採用**，而且用的是這棵樹自己一個真的沒落地的 commit，不是造出來的例子：
`69277a5` 的訊息描述了一筆它本身不包含的 known-defects 紀錄（那就是第 10 次），工具回報 `0 → 0`；
隔一個 commit 的補記 `572425e` 回報 `0 → 1`。

四種情況一律**退出 2**而不是靜默通過：零個樣式（一個什麼都沒檢查而回報成功的檢查，正是本檔要擋的
形狀）、merge commit（`^` 與 `~1` 都是第一個 parent，對 merge 而言那是工具沒有依據去做、卻會安靜
做掉的選擇）、root commit、以及含換行的樣式（`git grep` 逐行，它永遠不可能命中，而它的零讀起來
會像「那個宣稱不存在」）。

merge 那一條是另一個 session 同一天的經驗換來的：他們用 `HEAD^` 當基準驗證自己的 commit，而這個
session 在那之間推了東西上去，於是 `HEAD^` 是**他們自己**先前的 commit——**四個檢查全部回報「前後
相同」，而那次執行看起來完全正常。** 它被抓到，只因為「前後相同」在這裡同樣算失敗；**若第三列
寬鬆一點，那一次就會靜靜地過**，而這正是那一列不放寬的理由。

**第一個撞到那一列的人是造它的人。** 拿它驗自己的 `e27778d`，先挑 `scoop prefix csv2` 得到 `8 → 9`、
再挑 `一則紀錄` 得到 `2 → 2`，兩次都落在第三列。因為訊息裡先講明了「`1 → 2` 也算失敗，那是刻意的」，
它沒有被誤診成工具故障——改挑那次 commit 獨有的字面就通過了。那句話是對方要求加的，而它在加上去
的第一天就用掉了。

The other half arrived on 2026-09-17. `&&` stops the edit that fails; nothing stopped the edit
that was undone by a later command, and that one could only be caught by going to LOOK after
committing. `claim_check.zsh` is that look: it counts a literal at `<commit>` and `<commit>~1`,
and absent-before-present-after is the only pass. It was proved to bite against this tree's own
un-landed commit before being adopted. Present-before fails deliberately, `1 → 2` included, and
the message says so -- which is what stopped its author, the first person to hit it, from
thinking it was broken. Zero patterns, merges, root commits and multi-line patterns are refused
rather than passed; the merge refusal is another session's same-day experience, where `HEAD^`
turned out to be their own earlier commit and all four checks reported "unchanged" while the run
looked entirely normal.

### 矯正措施

**在使用者可見的文字裡說出「我會做 X」的當下就記下來**（TaskCreate），不要等做完再回頭數。

依 skill 的判準這是**跨日再犯**——10 次 / 4 天——因此規則不夠，必須有一道機械檢查。兩半都齊了：
`&&` 擋住「編輯失敗、提交照跑」，`claim_check.zsh` 擋住「編輯成功、被後續命令抵銷」。

**這一段本身曾經是這一條的實例。** 它在 2026-09-17 之前寫的是「這是單日集中而不是跨日再犯（兩天，
而且全部在同一次盤點中浮現），因此需要的是把做法固化，不是強制檢查。若它再跨一天發生，就要有一道
真正的檢查。」——而那時它已經 10 次 / 4 天，上面幾節早就記下了 `&&` 與第 6、7、8 次。**條件早就
滿足了，結論沒有動。** 計數檔的 guard 欄也是同一句話，同一天一起修。

This section was itself an instance of this entry: it went on saying "same-day clustering, two
days, so a solidified practice is enough; if it ever repeats across a day a real check is needed"
while the count beside it read ten over four days and the prose above it had already recorded the
corrective. The condition had been met and the conclusion never moved. Both halves now exist.

---

## 5. 一則診斷訊息宣稱了它不可能知道的事

**4 次 / 3 天**（2026-08-31、2026-09-08、2026-09-10），單日最多 2 次（2026-09-10）。

四支腳本的 `TRAPZERR` 都寫著：

```zsh
TRAPZERR() {
    print -u2 -- "publish.zsh stopped at line $LINENO"
}
```

`$LINENO` 在函式內回報的是**那個函式**裡的行號。2026-09-10 `publish.zsh` 為一個發生在第 151
行的失敗印出「停在第 2 行」——第 2 行是 `TRAPZERR` 內的第二行。我照著那個行號去看，那裡是一則
`print`。

### 為什麼它不會報錯

`zsh -n` 過。腳本以非零結束，而那**正確**。訊息印出來了，格式完好，內容具體到帶一個行號。
一則診斷訊息唯一的讀者檢驗方式，是拿它去對照原始碼——而那正是我做的，然後我開始懷疑錯的東西。

**一則只在出錯時才會執行的訊息，是這棵樹裡唯一從來不被測試碰到的程式碼。** 它被讀到的時刻，
也正好是讀者最沒有能力懷疑它的時候：你之所以在讀它，是因為你已經不知道發生了什麼事。

### `benchmark.zsh` 那一份在同一句話裡說了兩個假話

它寫「benchmark.zsh stopped at line $LINENO」。行號是假的（同上），而**「stopped」也是假的**：
那支腳本沒有設 `errexit`。`TRAPZERR` 在任何非零返回時都會觸發，與 `errexit` 無關——所以它會
印出「停止了」，然後繼續跑完，並印出一整張數字表。一個讀者若看到那則訊息，會以為表格是截斷的；
實際上表格是完整的，而其中某一列可能是錯的。那是更糟的一種。

### 矯正措施

**一則診斷訊息只能說出它有辦法知道的事。** 要指出「失敗在哪裡」，就讓每一步自己說——腳本在
做每一件事之前先印出它要做什麼——而不要靠一個 trap 事後推斷。trap 唯一有資格說的是「有東西
失敗了」。宣稱「停止了」之前，先確認它真的會停。

### 現行防範：T297

T297a 掃描每一支 `.zsh`，找出在函式內讀取 `$LINENO` 的位置；註解行排除，理由與 T218a 相同
（那四支腳本的說明文字都必然要引用它）。T297b 用一個確實這樣做的探針證明它會咬。

**用掃描而不是寫成一條規則，是因為那個分布。** 依 skill 的判準，四次／三天屬於「知道之後仍
再犯」那一格——但這裡更精確的說法是：它不是被決定的，是被**複製**的。第一份寫於 2026-08-31，
其餘三份都是從它抄過去的。下一支腳本一樣會抄。規則擋不住一個靠複製繁殖的東西，掃描可以。

只擋住 `$LINENO` 這一個具體形狀。一般形式——「診斷訊息宣稱了它不可能知道的事」——還沒有機械
檢查，而且我還想不出它該長什麼樣子。

Four times over three days: every `TRAPZERR` in this tree printed a line number taken from
`$LINENO` inside the handler, which is the handler's own line and not the failing one. A
failure at line 151 was reported as "line 2". Nothing catches this: `zsh -n` passes, the exit
status is correctly non-zero, and the message is well-formed and specific. An error message is
the one piece of code a test suite never reaches, and it is read at the moment its reader is
least equipped to doubt it. The `benchmark.zsh` copy made two false claims in one sentence: it
said "stopped", and that script does not set `errexit` -- TRAPZERR fires on any non-zero return
regardless, so it announced a stop and then ran to completion, printing a full table of numbers
one row of which may be wrong. T297a scans for `$LINENO` read inside a function and T297b
proves the scan bites. It is a scan rather than a rule because the idiom spread by being
copied, and the next script will copy it too.

---

## 6. 用字串切割解析一個有結構的格式，於是安靜地拿到一個看起來合理的錯值

**2 次 / 2 天**（2026-09-10、2026-09-17）。一次對 JSON，一次對這份 Markdown 自己。

`publish.zsh` 要把套件檔裡的版本號換掉，所以它得先讀出「這個檔案目前宣告的版本」。我寫的是
「第一個引號之後、到下一個引號為止」：

```zsh
old=${${line#*\"}%%\"*}
```

在 Homebrew 的 `  version "0.1.0"` 上，它得到 `0.1.0`。**對的。**

在 scoop 的 `    "version": "0.1.0",` 上，它得到 `: `。因為那一行的第一個引號在 `version`
前面，於是「第一個引號之後到下一個引號」是 `version` 本身；我為此加了一個 fallback，而那個
fallback 拿到的是 `: `。

接著那個值被拿去做全域替換。38 行的 JSON，22 行被改成類似 `"version"0.1.1"0.1.0",` 的東西。

### 為什麼它不會報錯

**每一步都成功了。** 切割成功（`: ` 是一個合法的字串）、替換成功（22 行，比 3 行還多，看起來
更像有做事）、寫檔成功、函式回傳 0。若我當時只檢查「改寫有沒有回報成功」，我會得到一個肯定的
答覆，然後把一個壞掉的 scoop manifest 發布出去。

**而這棵樹存在的理由，就是 `cut -d,` 會安靜地給出半個欄位。** 我對 JSON 做了完全同一件事。
全域 `CLAUDE.md` 上那一整頁講的就是這個，而它寫的是 CSV，於是我沒有把它讀成一條關於**格式**
的規則。

### 矯正措施

**沒有解析器可用時，不要切字串——比對一個能自我驗證的樣式。** 現在的寫法是「提到 `version`
的那一行上的第一個 `X.Y.Z` token」：

```zsh
[[ $line == (#b)*([0-9]##.[0-9]##.[0-9]##)* ]] && old=$match[1]
```

它抽出來的東西**如果不是一個版本號，它就抽不出東西**。`: ` 沒有機會出現。

**而真正救回這一次的不是那個樣式，是做法：改寫先在一份複本上跑，然後檢查產物。** 不是檢查
「改寫有沒有回報成功」——它回報了成功。是 `grep '0\.1\.0'` 那份複本，然後看到了那 22 行。

`rewrite_version` 現在把這一步內建了：它寫到暫存檔、檢查產物裡不再有其他版本號 token，然後
才 `mv`。那擋得住這一個具體形狀的後果，擋不住「切錯欄位」本身。

### 第二次：用 awk 拼接這個檔案，而那個錨點在檔案裡有六個

2026-09-17，要把一節新內容插進第 4 條時，我寫了一段 awk：在 `^### 矯正措施$` 之前插入，並吃掉到
下一個 `---` 為止的舊內容。**這個檔案裡有六個 `### 矯正措施`**，而 awk 命中的是第一個——第 1 條的
那一節。**50 行插入、153 行刪除**，而 awk 以 0 結束、`mv` 成功、檔案看起來完好。

**這與 JSON 那一次是同一件事**：拿一個扁平的行樣式去指涉一份有結構的文件裡的一個位置。
`^### 矯正措施$` 不是「第 4 條的矯正措施」，它是「任何一條的」——就像 `${${line#*"}%%"*}` 不是
「版本號」而是「第一組引號之間的東西」。兩次都得到一個**看起來合理的錯目標**，兩次都沒有任何一步
失敗。差別只在這一次的後果是刪掉 153 行，而上一次是寫壞 22 行。

**救回它的是這一條自己的矯正措施**：檢查產物，不是檢查命令有沒有回報成功。skill 規則 5 的後半句
要求「若非用腳本改檔不可，事後一律 `git diff --stat`」，那一行印出 `50 insertions(+), 153
deletions(-)`，而預期是大約 50 插入、6 刪除。**是那個形狀不對，不是那個命令失敗了。**

重做時用的是 Edit 工具，錨在第 4 條獨有的那段散文上——那也就是規則 5 本來說的：改檔用 Edit／
Write，要腳本就用 zsh。當時有一條 session 層級的指示要求盡量以 Bash 完成工作，而它同樣寫著
「Bash 真的做不到時再用專用工具」；**一個有六個相同錨點的檔案就是那個「做不到」**，只是我先試了
才知道。

**這一次還先放錯了條**：它原本被寫進第 4 條（「說了要做然後沒有做」），因為那是我當時正在編輯的
地方。但第 4 條講的是一個沒有被追蹤的意圖，而這一次的意圖有被完成——錯的是**指涉的方式**。歸錯條
的紀錄會讓兩條的次數都失真，而更糟的是它會把矯正措施指向錯的方向。

The same mistake as the JSON one, on a different structured format: an anchor of
`^### 矯正措施$` names "any entry's corrective", not "entry 4's", exactly as `${${line#*"}%%"*}`
names "whatever lies between the first quotes", not "the version". Both produced a
plausible-looking wrong target with every step succeeding; this one deleted 153 lines with exit
status 0. What caught it is this entry's own corrective -- check the PRODUCT, not whether the
command reported success: `git diff --stat` read 50 insertions and 153 deletions against an
expectation of 50 and 6. It was also first filed under entry 4, where I happened to be editing;
entry 4 is about an intention nobody tracked, and this intention was carried out. What went
wrong was how the place was named.

Splitting strings to read a field out of a structured format. `${${line#*"}%%"*}` gives
`0.1.0` on Homebrew's `version "0.1.0"` and `: ` on scoop's `"version": "0.1.0",` -- a legal
string, no error -- and that value was then used for a global replace, mangling 22 of a
38-line JSON file. Every step succeeded: the split, the replace (22 lines, which looks more
productive than 3), the write, the return code. This tree exists because `cut -d,` silently
returns half a field; I did the same thing to JSON, and did not read that page as a rule about
FORMATS because it is written about CSV. The fix is a self-validating pattern -- the first
`X.Y.Z` token on a line mentioning version, which cannot yield `: ` -- but what actually
caught it was the method: rewrite a COPY, then grep the PRODUCT, rather than checking whether
the rewrite reported success. It did report success.

---

## 7. 相信一段自己剛寫下的說明，因為它讀起來像已經查證過的結論

**5 次 / 3 天**（2026-09-08、2026-09-10 三次、2026-10-07）。

| 日期 | 那段文字 | 它被當成前提之後 |
|---|---|---|
| 2026-09-08 | 「跟隨 symlink 沒有必要，因為 `sameFile` 另外問身分」 | 七個 Windows 案例壞掉，而且在兩個已推送的 commit 裡出去了（QB） |
| 2026-09-10 | 「在字串的**任何位置**找那個雜湊」，附一整段解釋它為何正確 | 在一個 tag 上拒絕——那是發行腳本唯一要服務的 commit（QC） |
| 2026-09-10 | 「看**索引**，不看工作區……一份 clone 拿到什麼」 | 修正沒有進到 commit，而守衛通過了（第 1 條第二十一次） |

### 第四次：對象不是一段說明，是一行我剛剛動過的程式碼

同一個機制，另一張臉。修 QF 時我改了 T2 的一行——把 `awk -F','` 換成 csv2 自己的 `--json` 欄數。
幾小時後才發現：**那一行比對的兩個檔案，是上一行剛剛斷言過「逐位元相同」的那兩個。** 它不可能
失敗。

我當時在看「它用什麼工具」，而不是「它在比什麼」。而**動過那一行的人，最不會再去問它在比什麼**
——因為剛看過、剛想過、而且它照樣通過。

**把一個空洞測試「算兩邊的方式」改對，並不會讓它不再空洞。**

它與前三次的差別只在對象：那三次是「一段自己剛寫下的說明」，這一次是「一行自己剛動過的程式碼」。
共同的機制是同一個——**最近性會抽掉懷疑**。別人寫的那一行會引發「這在比什麼」；自己五分鐘前
動過的不會。

### 因此矯正措施多一句

**一次讓測試仍然通過的編輯，對那個測試什麼都沒有證明。** 動過一個測試之後，把它弄壞一次——
那與「守衛必須先證明它會咬」是同一條規則，只是套用在編輯上而不是套用在新寫的守衛上。

QG 的改寫就是這樣做的：新的 T2 在被寫下之前，先把兩欄對調、確認 `-get 1:built_utc` 會回傳那個
commit 字串。

The fourth has a different subject and the same mechanism: not a note just written, but a LINE
just edited. Fixing QF changed T2's `awk -F','` to csv2's own field count, and hours later it
turned out that line compared two files the line above had just asserted were byte-identical --
it could not fail. I was looking at what tool it used, not at what it compared, and the person
who just edited a line is the least likely to ask what it compares: freshly read, freshly
thought about, and still passing. Correcting how a vacuous test computes its two sides does not
stop it being vacuous. So the corrective gains a clause: an edit that leaves a test passing has
proven nothing about that test. After touching a test, break it once -- the same rule as "a
guard must be shown to bite", applied to edits rather than to new guards.

### 為什麼它不會報錯

**因為它讀起來完全像是查證過的。** 一段解釋「為什麼這樣是對的」的文字，一旦寫成中英雙語、附上
理由與反例，就取得了結論的形狀。而它與「引用別人的說法」的差別，正是那一層自然的懷疑：別人的
說法會引發「這是哪來的」；自己五分鐘前寫的不會。

第三個例子最尖銳，因為那句話**當場自相矛盾**——「一份 clone 拿到什麼」的答案是 commit，而同一
句話說的是索引。它仍然被寫了下來、附了理由，並在幾分鐘後被拿來當作選擇的依據。

### 矯正措施

**一段在同一次編輯裡寫下的說明，不是證據——它是那次編輯的一部分。**

實務上的判準只有一句：**如果一段註解在說「為什麼不必做 X」，就先做一次 X，看看差在哪。**
上表三個實例裡有兩個，只要跑一次「做得出來的最小輸入」就會當場推翻：QB 只需要一次經由 symlink
的 `--in-place`；T300 只需要在 `git add -A` 之後再看一次索引。

這與 `blind-test-flow.md` 結尾那一節的第二問是同一句話——「這個新句子在你做得出來的最小輸入上
還成不成立」。那一節寫在第 100 回合，而三天之內它被違反了三次。

### 唯一可靠地破解它的，是一個不是自己的來源

2026-09-10 這棵樹拿到六件東西，**沒有一件是自己回頭看找到的**：

| 東西 | 誰指出的 |
|---|---|
| QF：測試套件裡七處逗號切割 | 另一個 session 說「我那棵樹合規，但沒有東西在執行」 |
| QG：一個不可能失敗的測試 | 同一個 session 講出「不要讓一個比對同時宣稱一致與正確」 |
| QH：T301 漏掉四種形狀裡的第三、第五種 | 對方把**他們的**守衛指向這裡 |
| 第 7 條的第四張臉（對象是一行剛動過的程式碼） | 對方把它說成「一個修正會製造它自己的盲點」 |
| 第 4 條的機械檢查（`&&` 而不是換行） | 對方回報同一個形狀 |
| 這一整節 | 對方問「該記在哪一棵樹」 |

而同一天，**我自己回頭核對 24 個 commit 的那一次，唯一報出的問題是我的檢查樣式寫錯了**——樹是對的。
自我核對找到的是零。

**上面那張表只寫了一個方向，而那是不準確的。** 交換是雙向的，另一側同一天拿到的是：

| 這裡給出去的 | 對方拿它做了什麼 |
|---|---|
| 「動過一個測試之後，把它弄壞一次」 | 當場抓到他們守衛的四個缺陷，包括「自我測試根本抓不到它要測的那個 bug」 |
| 「把編輯與提交用 `&&` 串起來」 | 規則寫下不到一小時就擋掉一次空訊息 commit |
| 「自己造的樣本會繼承自己的盲點」 | 解釋了他們的正控組為什麼一路通過 |
| 「`${(s:,:)}` 你漏了」 | 他們去量，發現自己漏的是**三種** |
| 「一個手寫的檢查回報有問題時，也可能是它自己錯了」 | 他們四個核對全報命中，其中一個命中的是雙語註記的**英文那一半** |

**最後那一條是這一整天最尖銳的對照**：我那次是一筆假的「不在」，他們那次是一筆假的「在」——而
**沒有人會去複查一筆綠燈**。那句話讓他們加了負控組，而負控組接著又抓到兩個。

**這件事對這一條的意義，比「有人幫了忙」大得多。** 如果只有單向，那是運氣；雙向意味著**機制是
對稱的**——兩邊各自的自我檢查產出都是零，而各自指向對方的檢查都有產出。那不是誰比較細心，是
「檢查一份你參與產生的理解」這件事本身沒有產出。

The table above records one direction and that is not accurate. The exchange was two-way: the
same day, the other side took "after touching a test, break it once" and found four defects in
its own guard including a self-test that could not catch the bug it existed for; took "join the
edit to the commit with &&" and had it stop an empty-message commit within the hour; took
"self-made samples inherit your own blind spots" as the explanation for why its control group
passed; measured `${(s:,:)}` after being told of it and found it was short by THREE shapes; and
took "a hand-written check can be wrong when it reports a problem too" -- whereupon its four
verifications, all reporting hits, turned out to include one matching the English half of a
bilingual note. Mine was a false absence; theirs was a false presence, and nobody re-checks a
green. That mattered more than the courtesy: one direction would be luck, and two means the
mechanism is symmetric. Both sides' self-review produced nothing; each side's review of the
other produced everything.

### 為什麼「更仔細」不是解法

**自己造的樣本會繼承自己的盲點。** 一個守衛的樣式與它的正控組，出自同一份不完整的理解，所以兩邊
自然對得上——對方寫守衛時就撞到了這個：他們造的正控組一路通過，直到把守衛指向**別人真的寫出來
的程式碼**才現形。

這與第 7 條前面幾次是同一個機制的極限情形：那幾次是「相信自己五分鐘前寫的一句話」，這一次是
「相信自己整個理解的邊界」。**而後者沒有一個「再讀一遍」版本的解法**，因為要讀的那份東西就是
產生盲點的那份。

### 因此矯正措施的第二半

**把你的檢查指向不是你寫的程式碼，或者請一個不是你的來源指出你漏了什麼。**

具體的兩個形式，兩個今天都發生過：

1. **把守衛指向別人的樹**——它會找到你的樣式漏掉的形狀，因為那棵樹不是照你的樣式長的。
2. **把發現交出去，而不是自己修**——對方會問一個你不會問的問題（「那一半你驗了嗎」）。

這一節本身也遵守它：它是在對方問「這個結構該記在哪一棵樹」之後才被寫下來的。**我沒有想到要記。**

The only thing that reliably breaks this is a source that is not you. Six things arrived in this
tree on 2026-09-10 and not one came from looking back over its own work: two defects named by
another session's observations, one found by pointing THEIR guard at this repository, two
mechanisms they articulated, and this section, which exists because they asked where it should
be recorded. On the same day, a self-audit of twenty-four commits reported exactly one problem
and it was the audit's own pattern; the tree was right. Reading more carefully is not the
answer, because a guard's pattern and its own control group come from one incomplete
understanding and therefore agree: they hit that too, and what exposed it was pointing the guard
at code somebody else had actually written. So the corrective gains a second half -- aim your
check at code you did not write, or hand the finding to someone who is not you, who asks the
question you would not have asked.

### 為什麼這裡沒有守衛

問題發生在**下判斷之前**，不在任何一個產物上。沒有東西可以掃描——那段文字在被寫下的當下是
無害的，危險的是「下一步把它當成前提」。這一條目前只能靠那個習慣擋。

Believing a note one has just written, because it has the shape of a checked conclusion. Three
times over two days: a comment saying following symlinks was unnecessary (QB, seven Windows
cases, shipped in two pushed commits); a reasoned paragraph explaining why looking for the hash
ANYWHERE in the version string was right, which still assumed a hash was in there (QC, refused
at a tag); and a comment reading "the INDEX, not the working tree ... what a clone gets", which
contradicts itself in its own sentence and was acted on minutes later. The difference from
quoting someone else is one layer of natural doubt: another person's claim prompts "where is
that from", and one's own from five minutes ago does not. There is nothing to scan -- the text
is harmless when written; the danger is the next step treating it as a premise. The one
operational rule: when a comment says why X is unnecessary, do X once and see. Two of the three
would have fallen to a single smallest-input run.

### 第五次（2026-10-07）：檢查要求的，正是同一次編輯寫壞的那個寫法

QT 把 `compile_csv2_win.bat` 改成 `--abbrev=8`、`--short=8`，同一次編輯也把 T303c 改成「batch 必須含
`rev-parse --short=8 HEAD`」。在 `for /f` 的命令裡，未跳脫的 `=` 會被 cmd 換成空白，所以那個寫法是壞的。
**而那個檢查是照著我剛寫下的程式碼寫的，不是照著那條規則寫的**：它要求的是我打出來的字，於是它替壞掉的
寫法背書。macOS、WSL、guest 都過了，因為它們根本不會執行 `.bat`。

Windows 上建出來的是 `(unknown)`，`build_rc=0`。T303a 也會放過它：它把 `unknown` 當成「沒有 .git」，而
T303 只在有 `.git` 時才執行，那條分支只可能替一次壞掉的建置開脫。抓到它的是建置後我加上的一行「`--version`
必須含 HEAD 的雜湊」。那一行是同一天稍早才加的，因為第一次 Windows 執行根本沒有建置（`cmd /c` 在 MINGW64
下被路徑轉換，以 rc=0 結束），而執行檔停在上一個 commit。

判準與這一條的矯正措施相同，只是換了物件：**一個檢查若是從剛寫下的實作抄出來的，它驗證的就只是「實作等於
實作」。** 要讓它變成證據，得在它唯一會執行的那個地方，對產物跑一次。

Fifth: QT wrote `--short=8` into the batch file, and the same edit made T303c require that exact
spelling. Inside `for /f` an unescaped `=` becomes a space, so the spelling was broken and the
check, copied from the implementation rather than the rule, vouched for it. Three nodes passed
because they never run the batch file. Windows built `(unknown)` with rc=0, which T303a would also
have excused. A post-build line requiring HEAD's hash in `--version` caught it; that line had been
added earlier the same day after `cmd /c` built nothing at all under MINGW64 path conversion.

---

## 3. A rule applied to only part of where it holds

The count is in `mistakes_counter.csv2` and is deliberately not repeated here. This sentence
carried a number twice and was wrong both times -- "seven times over three days" until
2026-09-08, then "fourteen times over seven days" until 2026-09-10 -- each correction leaving
a fresh copy to go stale. T298 now checks the copies that remain. The part a rule WAS applied
to is correct, so nothing reports the rest: tests pass, the compiler is silent, the fix looks done. With KV the correct usage sat a
few lines away in the same function; with LC the rule was written as a comment directly above
the line that broke it, saying "a number written here is a second place to forget".

The dangerous form is a cancelling pair. On 2026-09-03 a stale entry made an expected count
one too high and a new case added the same day made it one too low. Left alone they cancel:
the check passes, both errors remain, and the next real drift hides inside the sum. So the
guard verifies the CORRESPONDENCE, not the total -- T241a pairs every skip flag with its
consumer in both directions, which two opposite errors cannot defeat. It appeared to find a
seventh instance, T229, while being written -- a claim later shown FALSE: T229 had always been
counted, by an inline increment the scan's model did not know about, and the "fix" added for
it was dead code. Corrected on 2026-09-04; see LG. There is now one mechanism, so the model
is true again.

Still missing: the general form. Three of the seven were a second site of the same rule in
ordinary code, which no check covers.

The two 2026-09-08 occurrences are the sharpest lesson in this entry, because
the guard existed and was too narrow. Round 99 recorded PH and wrote T287a for
it -- and T287a pins ONE PAIR of paragraphs. One round later the identical
mistake happened one paragraph away (PR) and T287a could not see it. A guard
written against an instance does not defend the class; T295a now takes the
load-bearing tokens of the whole interface and requires each in both pages.

QB is the same day's third, and the one that shipped: the comment justifying
the change was written by the same hand in the same minute, and it asserted a
property of `resolved()`'s callers that had not been looked at. `blind-test-flow`
had just gained a section prescribing two greps after any correction, the second
being "does the new sentence hold on the smallest input you can build". That
grep was not run.

PS is the same entry seen from a different side: a claim's PRECONDITION is part
of where it holds. "A consumer that stops early gets 141" was observed on a
large file and written down without the size, so it is false on the three-record
fixture anyone would verify it on.

The 2026-09-08 occurrence is the clearest form yet. Round 98 corrected the
English paragraph on what an encrypted column leaks, and corrected the Chinese
measurement tables, in one commit with both files open -- and left the Chinese
encryption paragraph asserting the very thing the English one now apologises
for. Either page reads fine alone; only the PAIR is wrong, which is why the
test that pins it (T287a) asserts a property of the pair.


## 4. Saying it would be done, and nothing tracking that it was not

Five in two days, all surfaced by the user asking whether they had been done. Three of the
five were not merely undone but actively misleading where they sat -- AGENTS.md went on
telling readers to bypass the dispatcher, which is what caused KY in the first place. This
repo already has the rule for its defects: one that exists only in a session transcript
leaves the next reader a clean tree and a passing suite. A promise that exists only in a
transcript is the same object. Record the intention when it is stated, not when it is kept.

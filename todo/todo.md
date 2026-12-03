# todo

Items that are decided but not yet designed in full. The design itself lives in
[../plan/plan.md](../plan/plan.md).

尚未完整設計、但已確定要做的項目。設計本體見 [../plan/plan.md](../plan/plan.md)。

---

## Where these came from / 這些項目的來源

Items here are **decided but not yet designed in full**. Two other places hold
different things, and mixing them up makes all three useless:

此處的項目是**已確定要做、但尚未完整設計**的。另有兩處放的是不同的東西，混在一起會
讓三者都失去作用：

| Place | Holds |
|---|---|
| [`../plan/plan.md`](../plan/plan.md) phase checkboxes | what is built, ticked only when its test passes / 已完成的部分，測試通過才打勾 |
| `plan.md` 待決問題 | questions with **no decision yet** -- not todos / 尚**未有決定**的問題，不是待辦 |
| this file | decided, not yet designed / 已決定、尚未完整設計 |

The 2026-08-16 code review (`sos/review.md`) raised two csv2 items, **both now
closed**: the guest comparison swallowing csv2's exit status (fixed -- csv2 now
runs on its own, its status is checked, and only stdout is hashed), and the work
not being reproducible from parent HEAD (fixed -- both repositories are pushed
and the gitlink is updated). Nothing from that review is outstanding for csv2.

2026-08-16 的 code review（`sos/review.md`）提出兩項與 csv2 有關的問題，**兩項均已關閉**：
guest 比對吞掉 csv2 的結束狀態（已修——csv2 單獨執行、檢查狀態，且只對 stdout 計算
雜湊），以及工作無法由 parent HEAD 重現（已修——兩個 repo 都已推送、gitlink 已更新）。
該次 review 中沒有任何 csv2 項目仍待處理。

---

## ~~1. Install into the package manager's bin directory / 安裝到套件管理員的 bin 目錄~~ 已完成

> **2026-10-07 關閉。** 最後那一件「實際跑一次安裝」在 2026-09-17（scoop）與 2026-09-18（brew）都跑過了，
> 而且兩次各找出一個只有跑了才看得到的缺陷（QL、QP）。2026-10-07 v0.1.3 出貨時，四個節點上安裝的那一份
> 都再升級一次：brew、scoop、WSL 的 `/usr/local/bin`，以及 guest 的 `/workspace/csv2`。底下保留原本的
> 紀錄。
>
> Closed on 2026-10-07: the remaining item -- actually running an install -- was done for scoop on
> 2026-09-17 and brew on 2026-09-18, each finding a defect only running could find (QL, QP), and every
> node's installed copy was upgraded again with v0.1.3.

> **狀態（2026-09-10 逐項重測）：五件全部完成。剩下的不是「做」，是「跑一次」。**
>
> Windows 的 scoop shim 於 2026-09-10 完成（`target_dir()` 改為讀 `csv2.shim`，在節點上雙向實測）。
> 而先前記著的那個阻礙——「兩者都還需要一個安裝端抓得到的 URL」——在 v0.1.1 出貨後不存在了：
> `Formula/csv2.rb` 有三個 v0.1.1 的 url 與 hash，`scoop/csv2.json` 有一個，全部由 `publish.zsh`
> 從封存產生、讀回確認，並在發布後從公開 URL 重新下載比對過。
>
> **仍然沒做的只有一件，而它正是這個專案自己的判準：實際跑一次安裝。**
> `brew install raliclo/csv2/csv2` 上一次實跑是 2026-09-08 的 v0.1.0（那一次找出了缺少
> `brew trust`——**那是靠跑它找到的，不是靠讀它**）。v0.1.1 的兩份套件檔尚未被任何一次真正的
> 安裝執行過。`scoop install csv2` 則從未跑過：那台機器上有一個 scoop 不管理的手放 shim，
> 安裝會與它相撞。
>
> **這件事需要動到使用者機器上的 Homebrew／scoop 狀態，所以留給人決定，不由測試代跑。**
>
> **2026-09-17：scoop 那一半跑了，由使用者決定。** 先以 `./install.zsh --uninstall` 移除手放的
> `%LOCALAPPDATA%\csv2\csv2.exe`（0.1.0），再照 README 原文執行
> `scoop install https://raw.githubusercontent.com/raliclo/csv2/develop/scoop/csv2.json`：下載、hash
> `ok`、解開、`WARN Overwriting shim`，shim 從 `AppData\Local\csv2` 改指 `scoop\apps\csv2\current`。
> 在 bash、全新的 cmd.exe、全新的 zsh 裡 `csv2 --version` 都是 `csv2 0.1.1 (v0.1.1 / 4ae95f6)`
> （`4ae95f6` 就是 `v0.1.1^{}`），並讀得了一個含引號逗號的 CSV。**跑它又找到一件讀不出來的事：**
> 之後的 `./install.zsh --dry-run` 本該拒絕，卻印出一段被反斜線吃掉的訊息、再以 rc=0 規劃
> `cp … /csv2.exe`——見 known-defects 的 QL。`brew install` 的 v0.1.1 仍未實跑（這台是 Windows）。
>
> **~~2026-09-18：兩邊都跑了，這一項關掉。~~ 已完成**
>
> | | 做了什麼 | 結果 |
> |---|---|---|
> | Homebrew（本機 arm64） | 先 `./install.zsh --uninstall` 移除 2026-09-10 手放在 `/opt/homebrew/bin/csv2` 的 0.1.1，再照 README 原文跑 `brew tap` / `brew trust` / `brew install` | shim 指向 `Cellar/csv2/0.1.2`，`csv2 0.1.2 (v0.1.2 / 3a472bb)`，含引號逗號的欄位完整讀回、其後欄位沒有左移，`brew test` rc=0 |
> | scoop（Ralic-W11） | `scoop update csv2`（0.1.1 → 0.1.2，manifest 來自 raw URL） | hash `ok`、shim 重新連到 `apps\csv2\current`，bash／cmd.exe／zsh 三者都是 `csv2 0.1.2 (v0.1.2 / 3a472bb)`，同樣讀得了含引號逗號的欄位 |
>
> **而跑它又找到一件事，而且比上一次那件更嚴重：`brew tap` 整個失敗。** 這份 formula 只在
> `on_macos { on_arm }` 裡有 url，於是 macOS x86_64 那個情境一個 url 都沒有，而 Homebrew 7 會對它
> 認識的每一種 (OS, 架構) 求值——**tap 失敗，所以 `brew install` 根本輪不到**。見 QP。它從來沒有對過，
> 只是在 Homebrew 6 之下能用；變的是 brew，不是這棵樹。
>
> **兩次實跑，兩次都找到只有「跑它」才看得見的東西**（2026-09-17 是 QL，2026-09-18 是 QP），而兩次
> 之前所有讀過這些檔案的人——包括寫它們的我——都沒有看出來。這一項之所以值得留到最後親手做，理由
> 就在這裡。
>
> Both halves were run on 2026-09-18 and each found something only running could find. Homebrew:
> the hand-placed 0.1.1 was removed with install.zsh --uninstall, then tap/trust/install per the
> README -- and `brew tap` failed outright, because the formula had no url in the macOS x86_64
> context and Homebrew 7 evaluates every (OS, arch) it knows, so install was never reached (QP).
> After the fix: 0.1.2 installed, quoted comma read back whole, `brew test` rc=0. scoop: `scoop
> update csv2` took the node from 0.1.1 to 0.1.2, hash ok, and all three shells report
> `csv2 0.1.2 (v0.1.2 / 3a472bb)`. Two real installs, two defects that reading had not found.
>
> **另外那個「未處理」的缺口，2026-09-10 稍晚關掉了。** 它原本記著「csv2 由 scoop 自己管理時的
> 行為未處理，因為那條分支在節點上執行不到」。**執行不到的是那個事實，不是那個查詢**——那台
> 機器上 scoop 管理著別的 app（`scoop prefix zsh` 回傳一個真的路徑），而一個放在 PATH 前面的
> 假 `scoop` 就能製造出「csv2 被管理」這個條件。兩者可以分開，而我先前沒有分開。
>
> 順帶量到一件事：**`scoop prefix csv2` 失敗時仍然回傳 rc=0**，只印一句「Could not find app
> path」。所以判別式看的是**輸出**（必須長得像 Windows 路徑、且指向一個存在的目錄），不是退出碼。
>
> The gap recorded here as "not handled" was closed later the same day. What could not be
> exercised was the FACT that csv2 is not a scoop app on that node, not the query itself: scoop
> manages other apps there, and a fake `scoop` early on PATH produces the condition. Also
> measured: `scoop prefix csv2` exits 0 while printing "Could not find app path", so the
> discriminator is the output, not the status.
>
> Status re-measured 2026-09-10: all five parts are done, and what remains is not building
> something but RUNNING it. The Windows shim landed today; the blockage recorded here -- both
> halves needing a URL the installing machine can fetch -- ended when v0.1.1 shipped. What has
> not happened is an actual install from the published v0.1.1 files. `brew install` was last run
> for real against v0.1.0 on 2026-09-08, which is how the missing `brew trust` was found: by
> running it, not by reading it. `scoop install` has never been run, because that machine
> carries a hand-placed shim scoop does not manage. Both change state on the user's machine, so
> the decision is theirs rather than a test's.
>
> ---
>
> **以下為 2026-09-05 那次盤點的原文，保留。**
>
> | 這一條宣稱的 | 現況 |
> |---|---|
> | 問 `brew`，絕不寫死 | ✅ `install.zsh` 裡 `brew --prefix` 出現 3 次 |
> | 明說「這不是 Homebrew 安裝」 | ✅ |
> | 沒有 brew 時退回 `~/.local/bin` | ✅ |
> | **Windows 的 scoop shim** | ✅ 2026-09-10 完成——`target_dir()` 現在讀 `csv2.shim`，在節點上雙向實測 |
> | 以執行來驗證，而非檢查檔案存在 | ✅ 以 `--version` 驗證 |
>
> 真正的 Homebrew formula 先前記著「被『`raliclo/csv2` 尚未公開』擋住」。**2026-09-08 實測時
> 那個 repo 已經是公開的、不帶憑證也抓得到**（`git ls-remote https://github.com/raliclo/csv2`
> 回傳 HEAD），所以那個阻礙不在了。剩下的是真正的工作：一個有版本的、可下載的產物。
>
> **這段狀態是因為一次盤點才寫的**：先前這一條看起來像「整條未開始」，而它其實只差一件。
> 一個「未關閉」的項目與一個「幾乎做完」的項目，在標題上長得一模一樣。
>
> Status measured item by item on 2026-09-05: four of the five are done, and only the Windows
> scoop shim is missing -- `install.zsh` has no `scoop` outside comments. The real Homebrew
> formula is separately blocked on the repository being private. Written down because a
> stocktake read this as "not started" when only one part remained: an open item and an
> almost-finished one look identical from the heading.

> **2026-09-10：Windows 的 shim 那一項完成了，而它揭示的是一個假設而不是一個缺口。**
>
> `install.zsh` 的 Windows 分支原本無條件印出 `%LOCALAPPDATA%/csv2`，附一段註解說明「那台機器上的
> shim 指的正是那個目錄」。**它確實是**——在節點上量測，`csv2.shim` 的內容是
> `path = "C:\Users\lowei\AppData\Local\csv2\csv2.exe"`。但那是一個關於**某一台機器**的事實，
> 而它上面六行的 macOS 分支並沒有對 Homebrew 做等價的假設：那裡跑的是 `brew --prefix`。
>
> 現在它**問 shim**。兩個方向都在節點上實測過：
>
> | 測試 | 結果 |
> |---|---|
> | 真實的 shim | `/c/Users/lowei/AppData/Local/csv2`（與寫死的值相同——所以這一半什麼都沒證明） |
> | 一個指向 `FAKEDIR` 的假 shim 放在 PATH 前面 | `/c/Users/lowei/FAKEDIR` ✅ **它真的在讀** |
>
> 第一次的「假 shim」測試沒有咬——**而錯的是測試**：我寫的是 `PATH=x cmd`，那只作用於 `cmd`
> 那一個命令，而 `command -v` 是稍後在函式裡執行的。改成先 `export` 再呼叫才測到。**一個
> 「沒咬」的結果，第一件要懷疑的是測試本身。**
>
> **仍未處理，且刻意不猜**：一個由 scoop **自己管理**的 csv2。那個節點上 `scoop prefix csv2`
> 回答「Could not find app path」——那裡的 shim 是手放的——所以那條分支在這裡無法被執行，而
> 一個沒被測過的拒絕比一個誠實的缺口更糟。真的遇到時要決定的是：寫進 scoop 的 app 目錄會與
> scoop 的 hash 驗證與升級衝突，所以正確的行為多半是**拒絕並要求用 `scoop update csv2`**。
>
> The Windows shim item is done. The branch used to print `%LOCALAPPDATA%/csv2` unconditionally
> with a comment saying the shim on that machine names that directory. It does -- measured --
> but that is a fact about one machine, and the macOS branch six lines up runs `brew --prefix`
> rather than assuming the equivalent. It now asks the shim, verified in both directions on the
> node: the real shim gives the same answer the hardcoded value did, which proves nothing on its
> own, and a fake shim naming FAKEDIR is followed to FAKEDIR, which does. The first attempt at
> that second half did not bite, and the TEST was wrong: `PATH=x cmd` applies to that one
> command, while `command -v` runs later inside the function. A check that does not bite is
> first of all a suspect check. Still unhandled and deliberately not guessed at: a csv2 that
> scoop itself manages, which cannot be exercised on that node.

**Status (corrected 2026-09-08): the drop-in half is DONE, and so is the local
Windows half. What remains -- a Homebrew tap and a public scoop manifest -- was
recorded as one blockage wearing two names, "this repository is private". THAT
IS NO LONGER TRUE: on 2026-09-08 `git ls-remote https://github.com/raliclo/csv2`
returned HEAD with no credentials at all. What both still need is a URL the
installing machine can fetch, and that is now ordinary work -- a tag, a
downloadable artefact, a sha256 -- not a blockage.
/ 狀態（2026-09-08 更正）：drop-in 那一半、以及 Windows 的「本機」那一半**都已完成**。
剩下的——Homebrew tap 與一份公開的 scoop manifest——先前被記成同一個阻礙的兩個名字：「本 repo
尚未公開」。**那已經不成立**：2026-09-08 時 `git ls-remote https://github.com/raliclo/csv2`
在完全不帶憑證的情況下回傳了 HEAD。兩者仍然需要一個「安裝端抓得到」的 URL，但那現在是**普通的
工作**——一個 tag、一份可下載的產物、一個 sha256——而不是一個阻礙。**

*這一段是第三次因為過期而被更正（2026-08-19、2026-08-20、2026-09-08），而前兩次的更正就寫在下面。
一個寫進檔案裡的「阻礙」，會與它所描述的世界反向漂移，而沒有任何東西會回報它——那正是
`todo/known-defects.md` 開頭要求「缺陷清單不要放在指令檔裡」的同一條理由。下次要寫阻礙時，
連同「怎麼一行指令驗證它還成不成立」一起寫。*

This line was corrected once already, on 2026-08-19, and it went stale again
within a day: "no Windows build exists" survived a round in which the Windows
node built, installed and ran the suite. Correcting a status does not make it
self-maintaining, which is the whole reason the paragraph below says a status
is a claim about the world with nothing re-checking it.
這一行在 2026-08-19 才更正過一次，一天之內又過期了：「沒有 Windows build」熬過了一個
「Windows 節點完成建置、安裝並跑完測試」的回合。更正一行狀態，不會讓它從此自我維護——
而那正是下面那一段說「一行狀態是一個關於世界的宣稱，沒有任何東西會重新檢查它」的理由。

This section said "to do" long after `install.zsh` was written, which is the
same decay the stale PASS counts had: a status line is a claim about the world
and nothing re-checks it. `plan/plan.md`'s phase 7 had it ticked; this file did
not. When two places disagree about whether something is done, the one with a
test behind it wins -- and here that is the plan, because `install.zsh` ends by
running `csv2 --version` in a fresh shell and comparing.

這一節在 `install.zsh` 寫好之後很久仍寫著「待辦」，而那與那些過期的 PASS 數量是同一種衰減：
一行狀態是一個關於世界的宣稱，而沒有任何東西會重新檢查它。`plan/plan.md` 的第 7 階段已經
打勾，這個檔案沒有。**當兩個地方對「這件事做完了沒有」意見不同時，以「背後有測試的那一個」
為準**——而此處那是計畫，因為 `install.zsh` 的結尾是「在全新 shell 中執行 `csv2 --version`
並比對版本」。

| Part | State |
|---|---|
| drop-in `install.zsh` | **done** — `$(brew --prefix)/bin`, `/usr/local/bin` where the guest's PATH already has it, `~/.local/bin` fallback, `--uninstall`, `--dry-run`, verified by running / **已完成** |
| Homebrew tap + formula | **no longer blocked** — the repo is public and fetchable anonymously as of 2026-09-08; what remains is a tagged, downloadable artefact with a sha256 / **阻礙已解除**——2026-09-08 起該 repo 公開且匿名抓得到；剩下的是一個有 tag、可下載、附 sha256 的產物 |
| Windows scoop shim (the local half) | **done, and by not creating one** — `install.zsh` writes to `%LOCALAPPDATA%\csv2\csv2.exe`, the path the machine's existing shim already names; measured 2026-08-20: `command -v csv2` resolves through `~/scoop/shims/csv2.shim` to the build just made, and the suite runs there with no failures, skipping only what MSYS2 cannot offer / **已完成，而且是靠「不建立 shim」完成的**——`install.zsh` 寫到該機器既有 shim 本來就指著的位置；2026-08-20 實測如上。**一份公開的 scoop manifest（讓別人 `scoop install csv2`）與 Homebrew tap 被同一件事擋著：repo 尚未公開**——`plan/plan.md` 第 7 階段講的是那一半，這一列講的是本機這一半 |

`install.zsh` puts the built `csv2` binary where the platform's package manager
already has a directory on `PATH`, so that using the tool does not require
remembering a path.

`install.zsh` 把建好的 `csv2` 放到該平台套件管理員既有的、且已在 `PATH` 上的目錄，
使得使用這支工具不必記住任何路徑。

### macOS and Linux: ask `brew`, never hardcode / macOS 與 Linux：問 `brew`，絕不寫死

There are three different answers and **all three are wrong on the other two
platforms**:

| Platform | Homebrew prefix |
|---|---|
| macOS, Apple Silicon | `/opt/homebrew` — verified on this machine |
| macOS, Intel | `/usr/local` |
| Linuxbrew | `/home/linuxbrew/.linuxbrew` |

有三個不同的答案，而**任何一個寫死都會在另外兩個平台上錯**。

So the install directory is `$(brew --prefix)/bin`, obtained by running `brew`,
never a literal path. Hardcoding `/usr/local/bin` is the common version of this
mistake and it silently installs to a directory that exists but is not the one
`brew` is using.

因此安裝目錄一律是 `$(brew --prefix)/bin`，由執行 `brew` 取得，不寫任何字面路徑。
寫死 `/usr/local/bin` 是這個錯誤最常見的形式：它會安靜地裝進一個「存在、但不是
`brew` 正在使用」的目錄。

### This is NOT a Homebrew install, and the installer must say so / 這不是 Homebrew 安裝，安裝程式必須講明

Copying a binary into `$(brew --prefix)/bin` puts it in Homebrew's directory
without Homebrew knowing anything about it. Concretely:

- `brew list` will not show it
- `brew upgrade` will never update it
- `brew doctor` will report it as an unbrewed file
- a future `brew` operation on that directory may remove or overwrite it

把執行檔複製進 `$(brew --prefix)/bin`，是放進 Homebrew 的目錄而 Homebrew 對它一無所知：
`brew list` 不會列出它、`brew upgrade` 不會更新它、`brew doctor` 會回報它是 unbrewed
檔案，日後對該目錄的 `brew` 操作也可能移除或覆蓋它。

Therefore:

- The installer **prints this** rather than leaving it to be discovered. A user
  who believes `brew upgrade` maintains this binary will run an old version for
  a long time without noticing.
- `install.zsh --uninstall` **must exist**, because `brew uninstall` cannot
  remove something brew never installed.

因此：安裝程式**要主動印出這件事**，而不是留給使用者日後自行發現——以為
`brew upgrade` 會維護它的人，會在不知情的狀況下用著舊版本很久；並且
`install.zsh --uninstall` **必須存在**，因為 `brew uninstall` 無法移除 brew 沒裝過的東西。

### A real formula needs a public repository / 真正的 formula 需要公開的 repo

The proper answer is a tap (`raliclo/homebrew-tap`) with a formula. It is
blocked, and the blocker is specific rather than vague: **`raliclo/csv2` is
private**, and a Homebrew formula needs a source URL that the machine running
`brew install` can fetch.

正解是建立 tap（`raliclo/homebrew-tap`）與 formula。目前被擋住，而阻礙是具體的：
**`raliclo/csv2` 是 private**，而 Homebrew formula 需要一個「執行 `brew install`
的那台機器抓得到」的來源 URL。

So this is deferred until, and only until, the repository is made public. Until
then the drop-in above is the whole story, and the caveats above are why it has
to be honest about what it is.

因此這一項延後到 repo 公開之後才做，在那之前上述的 drop-in 就是全部——而正因如此，
它必須誠實說明自己是什麼。

### No brew: fall back to `~/.local/bin` / 沒有 brew 時退回 `~/.local/bin`

It needs no privileges, it conflicts with no package manager, and it is the
conventional user-level location.

**But check it is actually on `PATH`, and warn loudly if it is not.** A binary
installed to a directory that is not on `PATH` produces `command not found`,
which reads as "the install failed" when in fact it succeeded — and the user
will go looking in the wrong place.

它不需要權限、不與任何套件管理員衝突，也是慣用的使用者層級位置。**但必須檢查它確實在
`PATH` 上，不在就要大聲警告**：裝到不在 `PATH` 的目錄會得到 `command not found`，
那看起來像「安裝失敗」，實際上安裝是成功的——於是使用者會去查錯的方向。

### Windows: a scoop shim / Windows：scoop shim

Shims live in `%USERPROFILE%\scoop\shims` for a user install, `$env:SCOOP\shims`
when `SCOOP` is set, and `C:\ProgramData\scoop\shims` for a global install.
Resolve it by asking scoop, for the same reason as `brew --prefix`.

shim 位於使用者安裝的 `%USERPROFILE%\scoop\shims`、設有 `SCOOP` 時的
`$env:SCOOP\shims`，或全域安裝的 `C:\ProgramData\scoop\shims`。與 `brew --prefix`
同理，要用詢問的方式取得，不要寫死。

**The blocker to state up front: there is no Windows build of csv2.** The
targets today are the macOS host and aarch64 Linux. A shim has to point at
something, so this item is really a choice between two:

**必須先講明的阻礙：csv2 目前沒有 Windows build。** 現有目標是 macOS host 與
aarch64 Linux。shim 必須指向某個東西，所以這一項實際上是二選一：

| Option | Cost |
|---|---|
| Native Windows build | Swift on Windows — a real porting effort, and a third platform to keep green |
| `wsl.exe` wrapper shim | Cheap, and **the project has already done this**: `raliclo/zsh`'s `develop` branch is a Windows portable runtime built on exactly this pattern (MSYS2 shim, scoop packaging, `wsl.exe` wrapper) |

The wrapper is the recommendation. It reuses a pattern this project has already
paid for, and it does not add a platform to the test matrix — the binary being
wrapped is the Linux one that is already tested.

建議採用 wrapper：它沿用本專案已經付出過代價的模式，且不會為測試矩陣增加一個平台
——被包起來的執行檔就是那個已經在測的 Linux 版。

**Carry over one lesson from `swift_tar/build_tool_install-win.sh`:** check for
a scoop package with `scoop list <name>`, not by looking on `PATH`. Some names
resolve to a tool bundled with a different package, so a `PATH` check reports
"already installed" for something that is not the package you wanted.

**沿用 `swift_tar/build_tool_install-win.sh` 的一個教訓**：檢查 scoop 套件要用
`scoop list <name>`，不要查 `PATH`。有些指令名會解析到「別的套件所附帶的工具」，
於是查 `PATH` 會對一個並非你要的套件回報「已安裝」。

### Verify by running it, not by checking the file exists / 以執行來驗證，而非檢查檔案存在

The install step ends by running `csv2 --version` **in a fresh shell** and
comparing the output against the version just built.

Checking that the file landed proves nothing about which `csv2` will actually
run. `PATH` order decides that, silently, with no diagnostic — and that exact
risk is one of the reasons the plan rejected the name `csv` in the first place.
An installer that verifies the wrong thing is worse than one that verifies
nothing, because it reports success.

安裝的最後一步是**在一個全新的 shell 中**執行 `csv2 --version`，並與剛建置的版本比對。

檢查「檔案有沒有放進去」對「實際會執行到哪一支 `csv2`」毫無證明力：那是由 `PATH`
順序決定的，靜默、且沒有任何診斷訊息——而這正是計畫當初否決 `csv` 這個名字的理由之一。
一個驗證了錯誤對象的安裝程式，比完全不驗證更糟，因為它會回報成功。


---

## 2. Closed on 2026-08-16 / 2026-08-16 已關閉

Three items that were listed here are now implemented and tested. They are
recorded in [`../plan/plan.md`](../plan/plan.md) under "收尾時定案的三件事", with
the reasoning, and their tests are T48-T51. Kept as a short note rather than
deleted, so that a reader who remembers seeing them here can tell they were
finished rather than dropped.

原先列在此處的三項現已實作並通過測試。理由記在
[`../plan/plan.md`](../plan/plan.md) 的「收尾時定案的三件事」，測試為 T48–T51。
此處保留簡短紀錄而非直接刪除，讓記得曾在這裡看過它們的人能分辨那是「做完了」而不是
「被丟掉了」。

| Was | Now |
|---|---|
| `--a1` / `--physical` untested | shape fixed in the plan first, then T49 -- including the A1 path past column Z, which had never run / 先在計畫中訂下形狀才寫 T49，含從未被執行過的「Z 之後」路徑 |
| `-debug` had one of five levels | T50. A TRACE line was added first; a flag lowering the threshold to a level nothing logs at would be an option that does nothing / T50。先加了一行 TRACE 才加旗標——把門檻降到沒有東西記錄的層級，會是一個什麼也不做的選項 |
| an index only appeared as a side effect | `--build-index`, T51, with the rule intact: it changes no output and never fails the operation / `--build-index`、T51，並守住規則：不改變輸出、絕不使操作失敗 |

## ~~3. The UAX #11 width table is a hand-written subset / UAX #11 寬度表是手寫的子集~~ 已完成

> **2026-10-07 關閉：表格現在由 Unicode 17.0.0 的資料產生。**
>
> 底下那段說「真正關閉它的做法是從 Unicode 字元資料庫產生，但那是本專案不該引入的建置期依賴」。
> **前半句對，後半句不必成立。** `unicode/17.0.0/` 放著固定版本的 `EastAsianWidth.txt` 與
> `DerivedGeneralCategory.txt`（附 `LICENSE-UNICODE.txt`），`unicode/gen_width.zsh` 只在升級 Unicode
> 時執行一次，把表格寫進 `src/Width.swift` 裡 `BEGIN GENERATED`／`END GENERATED` 之間那一段。
> 建置看到的仍然只是一個已提交的 `.swift` 檔，沒有任何新依賴。T315a 檢查那一段正好等於產生器從
> 那兩個檔案產生的結果（那一段帶著兩個檔案的 sha256），T315b 是負控組，T315c 用 `--pretty` 量五個
> 新舊表結果不同的樣本。
>
> 切換前，先拿產生的表與手寫表做完整的差集，而不是只挑幾個樣本：
>
> | | 區間 | 碼位 | 對輸出的實際影響 |
> |---|---|---|---|
> | 新增為寬 | 15 | 372 | **有**：手寫表落後的那些，例如 U+1F6D5..1F6D8、U+1F6DC..1F6DF（Unicode 12–15 的 emoji）、易經卦象 4DC0..4DFF |
> | 不再是寬 | 34 | 372 | 幾乎全是手寫表整塊包進來的**未指派**空位；唯一的真實字元是 U+3248..324F（East Asian Ambiguous），改成與其他 Ambiguous 字元一致的 1 |
> | 新增為零寬 | 360 | 1686 | **幾乎沒有**：cluster 寬度取各 scalar 的最大值，記號接在基底後面時算 0 或 1 結果都一樣 |
> | 不再是零寬 | 2 | 22 | 全是未指派的空位 |
>
> 差集同時抓到一件必須處理的事：**區域指示符號 1F1E6..1F1FF 在資料裡是 `N`**，嚴格照資料產生會
> 把每一面國旗量成 1，而計畫實測 🇹🇼 是 2、T48 釘住它。產生器因此把它們列為一條**明文的例外**。
> 這是切換前做差集時發現的，不是事後靠測試失敗發現的。
>
> 第一版把表格放在獨立的 `src/WidthTable.swift`，T212 拒絕了它：`Width.swift` 是
> `verifications/module_api.zsh` 替一個 GUI 呼叫端建成 library 的六個檔案之一，多一個依賴檔會改變
> 別人依賴的檔案清單。所以表格改寫進 `Width.swift` 本身。
>
> 底下保留原本的紀錄。
>
> Closed on 2026-10-07: the table is now generated from Unicode 17.0.0. Generating it never had to
> be a build-time dependency -- the pinned data and a zsh generator live in unicode/, the generator
> runs only when the version is raised, and it rewrites a marked region of src/Width.swift that
> T315 checks byte for byte. Diffing the generated table against the hand-written one before
> switching found 372 code points newly wide (emoji from Unicode 12-15, Yijing hexagrams), one real
> narrowing (U+3248..324F, East Asian Ambiguous), and that Regional Indicators are N in the data,
> which would have measured every flag as 1 -- so they are a written exception. A separate table
> file was refused by T212, because Width.swift is one of the six files a GUI caller builds as a
> library.

**Status (before 2026-10-07): accepted, and now pinned by a test. / 狀態（2026-10-07 之前）：接受現狀，且已有測試釘住。**

`src/Width.swift` carries about 90 ranges chosen to cover what this project
actually stores: Han, Hangul, fullwidth forms and the emoji blocks. It is not
the full East Asian Width table and it does not track Unicode revisions, so an
emoji added in a later Unicode version measures as width 1 and `--pretty`
misaligns that row by one column.

`src/Width.swift` 含約 90 個區間，涵蓋本專案實際會儲存的東西：漢字、諺文、全形形式與
emoji 區塊。它不是完整的 East Asian Width 表，也不追蹤 Unicode 修訂，因此較新 Unicode
版本新增的 emoji 會被算成寬度 1，`--pretty` 那一列就會歪一欄。

**What changed:** T48 now pins every sample from the plan's measured table --
`ok` 2, `套件名稱` 8, and each of the five emoji forms 2. That does not make the
table complete, but it means a regression in the ranges it DOES cover is caught,
which is the part that was missing.

**已改變的部分：** T48 現在釘住了計畫實測表中的每一個樣本——`ok` 2、`套件名稱` 8，
以及五種 emoji 形式各為 2。那不會讓這張表變完整，但它讓「已涵蓋範圍內的退步」會被抓到，
而那正是先前缺少的部分。

Still acceptable because `--pretty` is opt-in and the default minimal form needs
no width information at all -- that is precisely why the default is the minimal
form. It becomes a real problem only if `--pretty` ever becomes the default,
which it should not.

之所以仍可接受：`--pretty` 是選擇加入的，而預設的最小形式完全不需要寬度資訊——那正是
預設採用最小形式的理由。只有在 `--pretty` 變成預設時它才會成為真正的問題，而它不應該
變成預設。

The honest way to close it would be generating the ranges from the Unicode
character database rather than hand-picking them, which is a build-time
dependency this project does not currently have and should not take on for one
opt-in flag.

真正把它關閉的做法，是從 Unicode 字元資料庫「產生」這些區間而非手選——那是本專案目前
沒有、也不該為了一個選擇加入的旗標而引入的建置期依賴。

## ~~平行搜尋的記憶體沒有上界~~(2026-08-20 修正,見 known-defects 的 AR)

| 檔案大小 | 單執行緒峰值 RSS | 平行峰值 RSS |
|---|---|---|
| 25,888,899 | 9,207,808 | 60,456,960 |
| 51,888,899 | 9,207,808 | 102,023,168 |

**單執行緒對兩種大小都是 9.2 MB;平行約為檔案的兩倍,隨輸入線性成長。** 而它與
`CSV2_PARALLEL_CHUNK_BYTES` 無關——chunk 從 256 KiB 調到 16 MiB,RSS 都落在 50–60 MB,
所以「調小 chunk」救不了它。

README 已改為如實陳述(AO)。**尚未決定的是要不要改程式。**

要點:

- T9a／T9b／T9c 守的是 `-si`／`-so` 串流路徑的「RSS 不隨輸入成長」,而它們是對的。
  **沒有任何測試量過平行路徑的記憶體。** 無論最後怎麼決定,那個測試都該補上——否則
  下一次有人動平行路徑時,同樣沒有東西會說話。
- 1 GiB 的檔案在平行路徑上會是約 2 GiB。那可能超過使用者願意付的代價,而目前唯一的
  逃生口是 `CSV2_PARALLEL_MIN_BYTES` 調高到把平行整個關掉。
- 若要改:先弄清楚那兩倍是誰持有的。它不隨 chunk 變,所以不是「每個工作者各持一塊」。

Parallel search memory is unbounded: single-threaded peak RSS is 9 MB for both
a 25 MB and a 52 MB file, while parallel is roughly twice the file and grows
with it. It does not track CSV2_PARALLEL_CHUNK_BYTES, so shrinking chunks does
not help. The README now states this (AO); whether to change the code is open.
Whatever is decided, the missing test should be added -- T9a/b/c cover the
streaming path only, and nothing has ever measured the parallel path's memory.


**上面那一節已經解決,保留是因為它的推論錯了而那個錯誤值得留著。** 它假設記憶體由
「同時在飛的區塊」持有,並據此判斷「調小 chunk 救不了」。真正的成因是 `planChunks`
少了一個 autorelease pool——同一個缺陷的第三個發生地。拆穿那個假設只花了一次量測:
把批次強制降到 1,峰值 RSS 只變動百分之零點五。修正後 615 MB 的檔案從 608 MB 降到 23 MB。
測試 T108 已補上,那也是這一節當初點名缺少的東西。

## ~~4. 讓 `--physical` / `--a1` 的位址可以被接受,並且驗證它~~ 已完成（2026-09-10）

### 2026-09-10：完成

四個動詞（`-get`、`-update`、`-delete -cell`、`--search-cell`）都接受帶裝飾的位址，並驗證那個
宣稱。驗證放在**分派之前的單一位置**（`validateLocationClaim`），四個動詞因此不可能各自漂走。

實作時發現的、原本沒有寫在這一節裡的三件事：

1. **兩種記法宣稱的是不同的東西。** `@L` 是實體行（`Record.line`），`[A3]` 是試算表列
   （紀錄號＋標頭列數）**與欄**。它們只在「紀錄跨行」時不同，而 `Ops.swift` 早就把這件事寫在
   印出它們的地方。因此 `[A3]` 那一半根本不需要掃描——它是算術——**只有 `@L` 需要停用索引 seek**。
2. **兩段裝飾會同時出現。** `--physical --a1` 一起給時印的是 `3:1@L6 [A4]`，而只剝一層會留下
   `3:1@L6`，接著以「沒有這個欄名」失敗。改成剝到沒有為止，並且**每一個宣稱都驗**——只驗第一個
   等於一道「在它沒看的那一半上放行」的守衛。
3. **`[A3]` 也宣稱了欄**，所以它抓得到一個「列的檢查」看不見的欄列對調。

`T132d`／`T132e` 原本斷言「帶裝飾的位址會被拒絕」，現在改成斷言那趟**來回**：報告印出來的位址
貼回去，要拿到報告裡那個值。那是比原本更強的斷言。

T302 共 19 個案例：四個動詞 × 兩種記法 × 成立／不成立，加上兩段並存時各自出錯、欄位對調、
有索引時仍然正確（那是唯一說出「seek 被停用」的案例），以及「沒有裝飾的位址不受影響」。
fixture 刻意含一筆跨三行的紀錄——**那是兩種記法唯一會不一致的情況，沒有它的 fixture 會讓一個錯的
實作把兩半都通過。**

Done. All four verbs accept a decorated address and validate the claim, in ONE place before the
dispatch so they cannot drift apart. Three things the section above did not know: the two
notations claim DIFFERENT things (physical line versus spreadsheet row plus column), so only the
`@L` half needs the index seek disabled and the `[A]` half is arithmetic; both decorations
appear together when both flags are given, and stripping once left an address that failed as a
column name; and `[A3]` claims a column too, which catches a transposition the row check cannot
see. T132d/e asserted the old refusal and now assert the round trip, which is the stronger
claim. T302 is nineteen cases over four verbs, two notations, both directions, with a fixture
carrying a record that spans three lines -- the only case where the notations disagree, and
without it a wrong implementation passes both halves.



`--physical` 印 `1:1@L2`、`--a1` 印 `1:1 [A2]`。目前把它們餵回去會被拒絕,而訊息會指出
那段結尾是裝飾(DX、T132d/e)。**拒絕是對的,但不是最好的答案。**

更好的答案是接受它們,並且**驗證那段裝飾**:`@L2` 說「這筆在第 2 實體行」,若檔案在你搜尋
之後變了,那個斷言就不成立,而那正是應該拒絕的時刻——一個帶著自我驗證的位址,比一個只能
自己記得「當時是第幾行」的位址有用得多。

需要的是「由紀錄號求出實體行號」這條路徑。索引 sidecar 已經記錄了紀錄邊界,但那是位元組
位移而非行號,而含有內嵌換行的檔案兩者不相等——這正是 `csv2view` 也在等的那一項
(見 README 的「Designed but not built」)。兩者可以一起做。

### 2026-09-10：這一節的前提是錯的，而修正它讓這件事小了一圈

上面寫著「需要的是**由紀錄號求出實體行號**這條路徑。索引 sidecar 已經記錄了紀錄邊界，但那是
位元組位移而非行號」。**讀程式碼之後：那條路徑已經存在。** `Record` 在 `src/Core.swift:256` 上
就有 `var line: Int`，而解析器一路在維護它——`--physical` 印得出 `@L2` 正是因為它拿得到。

真正的限制窄得多，而且只有一條：**索引 seek 之後行號不再是真的。** `planIndex()` 會從一個
位元組位移開始讀（`index hit: record N via grid point … at byte offset`），而那時已經跳過的
換行沒有被數。

於是設計決定是：**位址帶著位置宣稱時，不走索引 seek。** 那條宣稱講的正是檔案的實體排版，而索引
記的不是排版——用一個記不住行號的加速路徑去驗證一個關於行號的宣稱，本來就不成立。代價只落在
「有帶裝飾的那一次呼叫」上。

### 要做的四件事

1. **`parsedLocation(token)`**：擴充既有的 `strippedLocation()`（`src/main.swift`），讓它除了回傳
   去掉裝飾的字串，也回傳那個宣稱：`@L<n>` → 行號 n；` [A<n>]` → 欄號（由字母換算）與行號 n。
   `[A2]` 同時宣稱了欄與行，兩者都要驗。
2. **`parseCellAddress()`**：裝飾在**欄的那一段**上（`1:1@L2` 以 `:` 切開後是 `1` 與 `1@L2`）。
   剝掉它、把宣稱記進 `Options`。四個呼叫點：`--search-cell`、`-get`、`-update`、`-delete -cell`。
3. **索引**：有宣稱時停用 seek（不是停用寫入）。
4. **驗證**：在那一筆被取到的地方比對 `r.line`；不符就以「宣稱不成立」拒絕，而**不是**以「格式
   錯誤」拒絕——那兩者要說的是完全不同的事。

### 為什麼「不符」時要拒絕

`@L2` 是一個關於「你搜尋當下那個檔案」的宣稱。若檔案之後變了，那個宣稱就不成立——而那正是
應該拒絕的時刻。**一個帶著自我驗證的位址，比一個只靠自己記得「當時是第幾行」的位址有用得多**：
後者會安靜地編輯到別的紀錄。

### 測試要涵蓋的（每一項都要證明它會咬）

- 四個動詞 × 兩種記法 × （宣稱成立／宣稱不成立）
- **一個含有內嵌換行的檔案**——那是唯一「行號 ≠ 紀錄號」的情況，也是這整件事存在的理由
- 有索引存在時仍然正確（也就是 seek 真的被停用了）
- `[A2]` 的欄宣稱與位址的欄不一致時要拒絕

The premise of this section was wrong, and correcting it makes the work smaller. It said a
record-number-to-physical-line path was needed. `Record.line` already exists in Core.swift and
the parser maintains it -- which is how `--physical` prints `@L2` at all. The single real
constraint is narrower: after an INDEX SEEK the line number is no longer true, because the
newlines skipped over were never counted. So the design decision is that an address carrying a
location claim does not take the index seek. The claim is about physical layout; the index does
not record layout, and validating a claim about line numbers with a path that cannot count
lines was never going to work. The cost falls only on the decorated call.

Accept `--physical` / `--a1` addresses AND validate the decoration: `@L2` is a
claim about where that record was, and refusing when it no longer holds is more
useful than refusing the notation. Needs record-number-to-physical-line, which
is the same thing csv2view is waiting for.


---

## 5. ~~第 11 階段的六條：一個編輯器有、而這個沒有的東西~~（2026-08-29 定案，2026-08-30／31 實作完成）

**六條全部落地，實測確認過每一條都在**（2026-09-01 的 code review）：`-update-where`
（唯一命中改值、多重命中列出每一個位址後拒絕、零命中拒絕）、`--value-file`／`--value-stdin`
（NUL 完整往返——那正是命令列傳不了、而這個旗標存在的理由）、`--dry-run`（不寫、無殘留暫存檔、
與 `--backup` 互斥）、`--backup`（含 `-append` 快路徑與 symlink 輸入兩個曾經漏掉的案例）、
`--md-style preserve`（編輯路徑也保留排版：只有被改的列變 compact）、`--json` 錯誤物件
（走 stderr、kebab-case code、結束狀態維持 1）。

計畫的核取方塊只剩「四個平台」未打勾。下方原文保留，因為它記著每一條的**理由**，而理由不會
因為實作完成而失效。



**設計本體在 [`../plan/plan.md`](../plan/plan.md) 的第 11 階段**，此處只列出「要做什麼」與
「彼此的相依」。每一條在寫進計畫之前都先實測過現況——KA 的教訓是「一張表的形式」很容易被當成
「一條具體的條目」引用出去。

決定連同一條貫穿的約束一起給出：**輸出永遠以 LF 作為行尾。** 那不是附帶條件，它是第 3 條當時
還沒有答案的那個衝突（散文原樣保留 vs 分隔符永遠 LF）的答案。

### 相依順序，不是優先順序

Markdown 那三條是一串，而**中間那一條是前提**：

```
2a. 編輯可以輸出 -md   ←── 沒有它，下面兩條都做不到
      ↓
1.  --md-table N --in-place   （把改好的表寫回原文件，散文保留）
      ↓
3a. --md-style preserve|compact|pretty   （預設 preserve）
```

`2a` 不是一個獨立提案。今天 `-md is an output shape and an edit writes CSV, so the two
cannot be combined` 這道拒絕，正好禁止「編輯一個 `.md` 並把 `.md` 寫回去」——而那就是第 1 條
本身。那道拒絕的推理在它涵蓋的範圍內成立，它漏掉的是：只有在**形狀與目的地互相矛盾**時兩者才
衝突，而 `-update … -md -o out.md` 是把同一種形狀說了兩次。

其餘三條彼此獨立，可以任何順序做。

| | 項目 | 一句話 |
|---|---|---|
| 2a | 編輯可以輸出 `-md` | 形狀與目的地一致時不再拒絕。前提。 |
| 1 | `--md-table N --in-place` | 只換掉第 N 張表的那幾行，散文帶著走（行尾正規化為 LF） |
| 3a | `--md-style preserve\|compact\|pretty` | 預設 `preserve`；輸入不是 `.md` 時 `preserve` 等於 `compact` |
| 4 | `-update-where OLD NEW` | 整格相等才算命中；0 個與 >1 個**都拒絕**，>1 時列出每一個位址 |
| 5 | `--value-file PATH` / `--value-stdin` | 檔案的位元組**就是**值，不裁切；只在「恰好一個吃值的動詞」時允許 |
| 6 | `--dry-run` | 一個旗標不是兩個（提案的 `--diff` 與它是同一件事）；印逐格前後對照，走 stdout |
| 7 | `--json` 錯誤物件 | 走 stderr、一行；**離開碼維持 1**；代碼是穩定的 kebab-case 字串 |
| 8 | `--in-place` 的 `--backup` | `-append --in-place` 是唯一沒有暫存檔可退的編輯 |

### 兩條沒有進來，理由不同

**「非 CSV 檔的 raw/line 模式」不做——實測發現已經可用。** `.txt`、`.swift` 與任何不是
`.csv`／`.csv2` 的副檔名，早就以 `lines` 讀進來，而 `-update 2:1` 在一個 `.swift` 上會改一行、
其餘不動，tab 與行尾空白都活著。代價有兩個而且都有文件：CRLF 會變 LF（**包括沒被編輯的那些
行**），沒有結尾換行的檔案會被補上一個。那兩件事現在是已定的政策，不再是開著的問題。

**`--backup` 在 2026-08-29 的第二份清單裡沒有出現，但也沒有被撤回。** 它留在這裡（第 8 項）。
若要撤回，說一聲就好——這裡不替使用者刪掉一個他已經說過要做的東西。

### 第 3a 條的量測（獨立回報，已在此重現）

同一天由 Windows 節點回報，對象是經 scoop shim 安裝的 `csv2 0.1.0 (30425be)`。四行的表，
改一格：

| 算繪模式 | 變動的 diff 行數 |
|---|---|
| 預設 `-md` | 6 |
| `--pretty` | 6 |
| 一個保留排版的寫出器會給 | 2 |

`--pretty` **連分隔列也會加寬**（`|---|` → `|------|`），因此它不是比較小的改動；它在第一次
接觸就是整表重寫，即使什麼都沒編輯。而「統一用 `--pretty` 就好」也不成立：只要任何一個值的
寬度改變，它就把每一列重排一次。

**值本身早就逐位元正確**——儲存格內被跳脫的 `\|`、backtick、`**bold**` 都活過往返——因此
`preserve` 只需要帶著 padding 走，永遠不需要對值做推理。那讓這件事是格式問題，不是資料問題，
也決定了它的優先順序：`git blame` 是這筆代價中比較持久的那一半，一次 code review 是一位讀者
一次，而 blame 是之後每一位讀者。

---

## ~~`.csv2` 的讀取比 `.csv` 貴 1.8 倍~~（2026-08-31 由 `ba16417` 修正，2026-09-05 複量確認）

第 77 回合量到、我親手重現：45 萬筆相同資料、輸出逐位元相同，`-r` 是 422 ms（`.csv`）對
767 ms（`.csv2`）。差值在 `-r`、`--json`、`-md` 上都是平的（約 350 ms），因此是「每個值都要付
的工」。**兩份 fixture 裡一個反斜線都沒有**，所以付的是「找跳脫」的錢，不是「解跳脫」的錢。

未評估的方向：欄位裡沒有 `\` 時走一條不配置、不複製的路徑（memchr 找 `\`，找不到就把原 slice
交出去）。若那條路徑存在而沒有被走到，這 350 ms 大部分是可以拿掉的。

**在動手之前**：先量「有多少比例的欄位真的含有跳脫」，以及那條路徑現在是不是已經存在——這棵樹
今天已經有一次「以為知道而沒有量」的紀錄（JM）。已寫進 README 作為使用者要知道的成本；這一條
是「能不能讓那個成本消失」，不是同一件事。


### 已關閉（2026-09-05）

**修正**：`ba16417`（2026-08-31）。原本每個欄位都要**再掃一次**找反斜線才決定要不要
`unescape`；現在解析器在**已經逐位元組讀過去的時候**順手記下 `fieldHasBackslash`，只在旗標為真
時才呼叫。那把整趟第二次掃描拿掉了。

**複量（2026-09-05，交錯 10 輪、各取最小值）**：

| 格式 | 最小值 |
|---|---|
| `.csv` | 612 ms |
| `.csv2` | 614 ms |
| **比值** | **1.00x** |

原本記錄的是 **1.82x**（422 對 767 ms）。

**只有比值可比，絕對毫秒數不可比**：這次的 fixture 是為複量現造的（45 萬筆、四欄、18 MB、
一個反斜線都沒有），不是 2026-08-26 那一份。所以 612 對 422 什麼也說不了；而這一條當初宣稱的
就是比值，比值現在是 1.00。

**這一條是在一次盤點中被使用者指出「已經不成立」才發現的。** 同一次盤點還抓到 LB 的內文仍寫著
「已索取、尚未收到」，而答案早在前一天就到了。**一份 todo 與一份缺陷清單都會與它們描述的程式
反向漂移，而沒有任何東西會回報那件漂移**——這棵樹已經為此從全域 `CLAUDE.md` 刪掉過一張五條全部
不成立的表。唯一抓得到的動作是**回去量**。

Closed 2026-09-05. Fixed by ba16417 on 2026-08-31: the parser now records `fieldHasBackslash`
while it is already walking the bytes, instead of scanning each field a second time to decide
whether to unescape. Re-measured with ten interleaved rounds, minimum of each: 612 ms for
`.csv` against 614 ms for `.csv2`, a ratio of 1.00x where the entry recorded 1.82x. Only the
RATIO is comparable -- the fixture was made for this re-measurement and is not the original --
and the ratio is what the entry claimed. Found because a stocktake was told the claim was no
longer true; the same stocktake found LB still saying an answer had not arrived a day after it
had. A todo list and a defect list both drift away from the program they describe, nothing
reports the drift, and the only thing that catches it is measuring again.

## ~~guest 那個節點無法確認任何個別案例~~ 已修（2026-09-10）

### 2026-09-10：修好了，而這一條的前半在被修之前就已經過期

**動手前先讀了現況**，發現這一節寫的「report 完全沒有逐案例行，連 `T1` 都沒有一行」**已經不成立**
——`run_csv2_test.zsh` 後來補上了 `grep -E '^(FAIL|SKIP)'` 與總案例數。照著這一節去修，會產生一個
「看起來成功而什麼都沒改變」的 commit。

**真正還缺的只有一件**：一個**通過**的案例無法被指名確認。要回答「T249 在 guest 裡跑過嗎」，
只能跨兩份報告做算術。

而資料一直都在：csv2 的測試套件把每一個案例寫進 `test/test_csv2.log`，那在 repo 裡、也就是在
workspace 映像裡。缺的是「在每次執行的複本被刪掉之前把它取出來」。

**修法（母專案 `a2da14c`，第 6c 步）**：關機之後用 `debugfs` 從**映像**裡 dump——與 payload 進去時
同一支工具、同一個方向，不碰那條會截斷的主控台通道。

驗證不是問 `stat`，是問那個檔案一件**自洽**的事：逐案例的行數必須等於摘要行說的總數，因為兩者
出自同一次執行。實測 `1360 + 0 + 10 = 1370`，而一次「只取到一半」的 dump 在 `stat` 眼中是成功。

實測結果：不需要 e2fsck 重播；`T249a`–`T249d2` 在取出的 log 裡全部具名為 PASS。

Fixed, and the first half of this entry had gone stale before it was fixed: the report gained
FAIL/SKIP case names and a total after this was written, so following it would have produced a
commit that looked successful and changed nothing. What was actually missing was confirming a
PASSING case by name. The data was always in the workspace image; step 6c dumps
`/csv2/test/test_csv2.log` with debugfs after shutdown -- same tool and direction as the
payload, never the truncating console -- and verifies it by a self-consistency the file carries
(case lines against the summary's own total) rather than by `stat`, which calls a half-taken
dump a success.

`sos/test_submodules/run_csv2_test.zsh` 匯出的 report 與 console log **完全沒有逐案例行**——
連 `T1` 都沒有一行。2026-09-06 為了確認 T249 是否在 guest 內執行而查，才發現這件事。

因此四個節點裡有一個，我們只能靠「總數有沒有照預期移動」來判斷，而那是**代理**，不是量測。
這次它剛好夠用（1191 → 1194 恰好是 T249a/b/c，而 T55a0 因 busybox 沒有 openssl 而缺席），但
**一個案例若在 guest 裡安靜地不執行，只有總數會說話**，而總數同時被許多東西影響。

那支腳本在**母專案的樹**底下，不在這裡。依「誰擁有一個目錄，誰就對它有最終判斷」，這一項是
**要回報給母專案的建議**，不是這裡逕行修改的東西。建議的形狀：把 guest 內 `test_csv2.log` 的
內容一併帶回 host 端的 report，或至少帶回所有 `FAIL`／`SKIP` 行與案例總數的分項。

The guest harness exports only totals -- no per-case lines at all, not even T1. So on one of
the four nodes a case that silently stops running is visible only as a moved total, which is a
proxy rather than a measurement. The script belongs to the parent project's tree, so this is a
suggestion to report there, not something to change from here.

## ~~待確認：`run_csv2_test.zsh` 免疫於那個通道問題嗎~~ 已確認免疫

**2026-09-10 開啟，同日結案。** VM 回來後在同一個 commit 上走了這條路徑：12 組呼叫 host 與
guest 逐位元相同，套件在 guest 內的統計行**完整回來**——四位數的 PASS、一個 FAIL、六個 SKIP，
每一行都讀得懂，而那個 FAIL 是真的（T69b 的略過計數），已修。**零截斷。** 理由與這兩組證據已經寫進 `run_csv2_test.zsh` 的檔頭註解。

另外，擁有那台 VM 的 session 同日量了 multiscp：一個 2 MiB 隨機檔兩端 sha256 相同——**所以缺陷
在「命令輸出的回傳路徑」，不是整條連線。** 那 408 行仍然一條都不記成 csv2 的缺陷。

走 `helper/run_remote.zsh guest` 跑完整套件，得到 408 行輸出，而其中的失敗訊息斷在字中間、只剩一個
字元、是空字串。那些案例檢查的都是命令的**輸出**，所以那是通道在截斷，不是 csv2 變了。母專案那個
session 從另一側獨立撞到同一件事（大量輸出後掛住 500 秒），並已表示會查那支 helper 並替它加上時間
上限。

**要做的**：VM 回來後，在同一個 commit 上走 `sos/test_submodules/run_csv2_test.zsh` 跑一次。

- **通過** → 通道問題定案，而且「那條路為什麼存在」有了證據。**那時要把理由連同那四行證據補進
  `run_csv2_test.zsh` 的註解裡**——對方明確說了，那個理由目前不存在於任何檔案，所以下一個人還是會
  選看起來比較方便的 `run_remote.zsh`。
- **不通過** → 那就不是通道，我得回頭逐條查那些失敗。

**在它有結果之前，不要把那 408 行裡的任何一條記成缺陷。** 它們每一則都言之有物，而那正是它們危險的
地方。

Whether `run_csv2_test.zsh` is immune to the channel that truncated a full suite
run through `helper/run_remote.zsh guest` is not established. Run it on the same
commit when the VM returns. If it passes, the reason that path exists is proven
and belongs in that file's comments -- it is currently written down nowhere,
which is why the more convenient route gets picked. Until then, record none of
those 408 lines as defects: each one argues for itself, and that is exactly what
makes them dangerous.

## ~~aarch64 Linux 的封存還沒補上，而我先前寫的理由是假的~~ 已由下一節取代

**2026-09-09 開啟；2026-09-10 由「v0.1.1 要做的」那一節取代。** 這一條的診斷仍然為真（封存
缺席沒有好理由），但它提議的動作——補進 v0.1.0——已經被否決了，理由是 QD：內嵌的 build id
取決於建置當下有沒有 tag，所以現在補建的封存回報 `(v0.1.0)`，而已發布的三份回報 `(8d5600e)`。
同一份原始碼、兩種字串，重建改不了。**留著這一節而不標示，會讓讀的人自己去判斷哪一節是現行的。**

Superseded on 2026-09-10. The diagnosis holds; the proposed action, back-filling v0.1.0, does not,
because QD means an archive built now cannot carry its siblings' version string.

**2026-09-09。**

v0.1.0 出了三個平台。aarch64 Linux 有測試（1333/0/5）而沒有封存——**原因只是還沒在那台機器上跑
`release.zsh`**，沒有別的。

而我先前在這裡、在 `plan.md`、在 tag 訊息、在 release notes、以及在送給母專案 session 的一個請求裡，
都寫了另一個理由：「那個映像沒有 zstd」。**那是假的。** guest 裡有 `/usr/bin/zstd`，205848 bytes。

錯在第一步：我讀了 `sos/buildroot/configs/aarch64_efi_defconfig`——那是 **buildroot 上游自帶的範例**，
`git log` 顯示它最後一次改動是上游的 commit——而這個專案實際餵給 buildroot 的是
`sos/linux_kernal_vm_interactive/build/buildroot-multissh.config`，它的第 297 行就是
`BR2_PACKAGE_ZSTD=y`，而第 260 行是一段**解釋為什麼需要它**的註解。

**後面每一步推論都成立，而且每一步都忠實地繼承了那個假前提**：defconfig 裡沒有 → rootfs 裡沒有 →
guest 裡包不出來 → 只能出三個平台 → 去請別人加一行設定。一條推理鏈不會因為它自己是對的就變成真的。

### 要記住的那一句

**去問那台機器，不要問描述它的檔案。** 那台 guest 當時開著。`command -v zstd` 一行，比讀完那份
24 行的 defconfig 還快。

同一個形狀當天出現了第二次、小一號：我估 rootfs 成本時用的是**手邊 Debian 的** zstd（1 MiB），
而 guest 裡實際是 205 KB。

### 已修與改不了的

- release notes：**已更正**，明說先前那個理由是錯的、錯在哪。
- `git tag -a v0.1.0` 的訊息：**改不了**。tag 已推送，重打會動到別人可能已經抓過的東西，那比留著
  一句被更正過的話更糟。
- 送出去的那個請求：已致歉並說明。

### 待辦

新 VM 重建完成後，在 guest 裡跑 `./release.zsh`，把 aarch64 的封存掛到 v0.1.0 上。那時
`release.zsh` 自己的第三道拒絕會檢查 `zstd` 在不在——**而那正是這次我用「讀檔案」代替「執行」的
那一道**。

The aarch64 archive is simply not built yet. The reason I gave everywhere else --
that the image has no zstd -- was false: it has `/usr/bin/zstd`, 205848 bytes. I
read Buildroot's own upstream example defconfig and used it to answer a question
about OUR image; the configuration this project actually feeds to Buildroot sets
`BR2_PACKAGE_ZSTD=y` and carries a comment above it explaining why. Every step
after that first one was sound and faithfully inherited a false premise. The
lesson is one sentence: ask the machine, not the file that describes it. It was
booted at the time.

## 多平台發布與 `-musl` / Every platform from CI, and `-musl`（2026-11-04 起）

Asked for on 2026-11-04: a `-musl` flag modelled on swift_tar and multissh, and a
publish path covering {linux, macos, windows} x {x86_64, arm64}. The user then
settled the libc question (after 64f5fec had made every Linux build musl): the
Linux VM and the default build stay glibc, and the Linux release archives are
`-musl` only. Eight archives per release (after the change below).

2026-11-04 要求：比照 swift_tar 與 multissh 加上 `-musl`，並讓發布涵蓋 {linux, macos, windows} x
{x86_64, arm64}。之後使用者定案了 libc（在 64f5fec 把所有 Linux 建置改成 musl 之後）：Linux VM 與預設
建置維持 glibc，Linux 發行封存只有 `-musl`。每次發布八份封存（依下方的改變）。

**Done / 已做：**

- `compile_csv2.zsh -musl`（或 `--musl`）：僅限 Linux，轉交 `compile_csv2_linux.zsh`；在其他平台上拒絕
  而不是忽略。`compile_csv2_linux.zsh` 預設回到 RJ 的 glibc；`-musl` 才走 64f5fec 的 musl 流程，而且沒有
  `readelf` 時拒絕（64f5fec 原本是略過檢查）。
- `release.zsh`：平台改從**執行檔的檔頭**讀（ELF e_machine 與 PT_INTERP、Mach-O cputype、PE machine），
  不再用 `uname`。原因：Windows arm64 上 MSYS2 以 x64 模擬，`uname -m` 說 x86_64（multissh 2026-11-04
  遇過）；`uname` 分不出 glibc 與 musl；Rosetta 下的 shell 也說 x86_64。認不得的格式（含 universal
  Mach-O、32 位元 PE）一律拒絕。本機以 `/bin/ls`、`gcc -static` 的執行檔與手工組出的 Mach-O／PE 檔頭
  驗證過每一個分支。平台判定放在版本檢查**之後**（第 1 次 CI 執行時 T322b/c/f 因順序與措辭而失敗）。
- `compile_csv2_win.bat`：依 `swiftc -print-target-info` 的 triple 選 `vcvarsarm64.bat` 或
  `vcvars64.bat`。第 1 次 CI 執行：windows-arm64 與 windows-x86_64 都建置並打包成功。
- `.github/workflows/release.yml`：六個目標各在自己平台的 runner 上建置、（Linux 與 macOS）跑整套測試、
  `release.zsh` 打包；**不發布**。
- `publish_matrix.zsh <X.Y.Z> [--fetch|--publish]`：先做 publish.zsh 的拒絕（在推送 tag、啟動 runner
  之前）、推 tag、等 CI、下載、要求**恰好**六份、再 `exec ./publish.zsh --publish`。以假 `gh` 模擬過：
  缺一份、多一份、CI 失敗、dist/ 已有檔案、tag 指向別的 commit——全部拒絕；全部齊全時放進 dist/。
- `publish.zsh`：拒絕 glibc 的 Linux 封存；第一次 `-musl` 發布時把 Formula 裡 `linux-<arch>.tar.zst`
  那一筆改寫成 `-musl`，之後直接沿用。在 Formula 副本上模擬過連續兩次發布。
- T329 依執行檔分流：有程式直譯器 → glibc 的檢查（RJ）；沒有 → a–d。

**CI run 1 (2026-11-04, 8 targets, before the libc decision) / 第 1 次 CI 執行：**

- musl 兩個 job 編譯失敗於 `RLIMIT_NOFILE.rawValue`——那正是 f151afe 修掉的，rebase 後已包含。
- glibc Linux 的套件失敗：T19a（容器沒有 UTF-8 locale，zsh 的 `${(m)#}` 數位元組）、T203（root 的登入
  shell 不是 zsh）、`xxd` 不存在——都是環境，已在 workflow 補上。T322b/c/f 是我造成的，已修。
- macOS 15 runner（Swift 6.1.2）：T212（`if #available`）、T276b、T352a（就地編輯後出現兩個 BOM）。
  節點（macOS 26、Swift 6.4）上這三個都通過，所以 runner 改為 macos-26。**若 macos-26 上仍失敗，
  它們就是 csv2 在那個環境的缺陷，要先寫進 `todo/known-defects.md` 再修。** T352a 尤其值得注意：
  它表示某個 Foundation 版本下就地編輯會多寫一個 BOM。
  **結案（2026-11-07）**：只在 macOS 15／Swift 6.1 上失敗，已記為 known-defects 的 SU（T352a）與 SV（T276b）。
  使用者決定 macOS 26 為最低支援版本、不支援 macOS 15，所以兩者不修正；`040c2ed` 在建置中固定 26.0、
  以 T358 檢查、在 Formula 宣告 `depends_on macos: :tahoe`，隨 v0.2.1 出貨。

**Considered and rejected / 考慮過但否決：**

- 讓 CI 自己建立 release（multissh 的做法）。否決：publish.zsh 已經是唯一的發布者，並拿每個執行檔的
  build id 與 commit 比對（T312）；第二個發布者就是第二套檢查。
- `release.zsh -musl` 旗標。否決：release.zsh 不收引數（RB），而平台可以從執行檔本身讀出（QI）。
- Windows 上用 `PROCESSOR_ARCHITECTURE` 判斷 arm64。否決：在 MSYS2 的 x64 模擬下它可能說 AMD64。
- ~~同時發布 glibc 與 musl 的 Linux 封存。否決：使用者選了只發布 musl。~~ **同一天改為採用**：使用者要八份封存，
  Linux 的 glibc（`linux-<arch>`）與 `-musl` 都發布；Formula 在 Linux 上指向 `-musl`，publish.zsh 改寫套件檔時
  略過 glibc 那兩份。0.1.9 那次六份封存的發布執行（41831258677）在發布之前被取消；它已推送的 `v0.1.9` tag 沒有
  任何 release，以 release.yml 的 `retag_unreleased` 移到新的頂端。

**Completed; reconciled 2026-12-04 / 已完成；2026-12-04 核對更新：**

1. [`Formula/csv2.rb`](../Formula/csv2.rb) 已有 macOS x86_64，
   [`scoop/csv2.json`](../scoop/csv2.json) 已有 Windows arm64；兩者都有 v0.2.4 的正式 URL 與 SHA-256。
   Both package manifests now contain the previously missing architectures with release URLs and checksums.
2. README 的「安裝發行版」已說明八份封存，v0.2.4 的發布紀錄也列出八個目標。
   The README and release record already describe all eight archives.
3. [`plan/plan.md`](../plan/plan.md) 的 Linux `-musl` 全靜態驗證已勾選；下方 v0.2.4 紀錄有兩種 Linux 架構的
   musl 完整套件結果。The static-musl checklist is checked, with full-suite results recorded below for both Linux architectures.

Windows CI follow-up / Windows CI 後續：發布 workflow 已加入 x86_64 與 arm64 的完整套件步驟，
在打包前執行並保存測試 log；這是 CI 設定的補齊，實際 runner 結果仍須由後續 CI 執行確認。
The workflow now gates both Windows archives on the full suite and retains logs; runner results remain to be confirmed by a CI run.

## ~~v0.2.4~~ 已出貨

### 2026-12-02：v0.2.4 出了，11/27 的修正（SY、TB–TD）與 agy 審查的修正（TE–TQ）

`https://github.com/raliclo/csv2/releases/tag/v0.2.4`，tag 指向 `75b116a`，由 release.yml 執行 46653831023
（tag push 觸發）建置。內容見 `release-notes/0.2.4.md`；缺陷與重現在 `known-defects.md` 的 SY、TB–TS。

| 平台 | build id | 套件 | 封存 sha256 |
|---|---|---|---|
| linux-x86_64-glibc | `v0.2.4 / 75b116a1` | 1628/0/5 | `420616a9…` |
| linux-aarch64-glibc | `v0.2.4 / 75b116a1` | 1628/0/5 | `831be114…` |
| linux-x86_64-musl | `v0.2.4 / 75b116a1` | 1629/0/5 | `f3f690b4…` |
| linux-aarch64-musl | `v0.2.4 / 75b116a1` | 1629/0/5 | `84a8eb67…` |
| macos-x86_64 | `v0.2.4 / 75b116a1` | 1639/0/1 | `760c8e55…` |
| macos-arm64 | `v0.2.4 / 75b116a1` | 1639/0/1 | `0920026d…` |
| windows-x86_64 | `v0.2.4 / 75b116a1` | 未跑（release.zsh 解開、執行、讀 CSV） | `bb613823…` |
| windows-arm64 | `v0.2.4 / 75b116a1` | 未跑（同上） | `c3b5bb2b…` |

發布本身走了三次，每一次都由使用者在 M4 的 Claude Code session 裡以 `!` 執行：

1. `publish_matrix.zsh 0.2.4 --publish`：CI 的 macos-x86_64 在 Test 步驟約 50 分鐘時「The hosted runner lost
   communication with the server」，沒有任何測試回報失敗；該 job 的 log 已取不到（BlobNotFound），所以斷線原因無法查證。
   M4 以 `gh run rerun --failed` 重跑，第二次 8 個平台全部成功。
2. 同一指令再執行：tag 與 run 都沿用，下載 8 份封存後，publish.zsh 在上傳第一個 asset 後中止——**TS**：dbfc5db 的
   `TRAPEXIT` 在每個 `$(...)` 結束時都執行，刪掉了讀回目錄。留下草稿 465479678（1 個 asset），Formula/scoop 未動。
3. M4 修好 TS（`6bbb31b`）。tag **沒有移動**：封存是在 75b116a 建置並測試的。改在一個停在 v0.2.4 的暫存 worktree 裡，
   只換上修好的 `publish.zsh`（以 `skip-worktree` 讓 porcelain 檢查保持乾淨），使用者先刪草稿再執行
   `./publish.zsh 0.2.4 --publish`：16 份資產上傳並讀回、公開後再從公開 URL 逐一比對，成功。

- **合併前的測試**（75b116a 的內容）：macOS 1640/0/1；aarch64 Linux guest（nohup，`/workspace/csv2-024`）1618/0/8，
  T363 的權限案例在 root 下略過。csv2-win 在 Windows x86_64 本機：0 失敗、20 略過（T363 也略過；T203、T354 照舊略過，
  所以 `install.zsh` 新的 rc 處理在 Windows 上沒有被執行到）。
- **Formula/scoop**：publish.zsh 改寫並讀回，`4c83d3c` 提交；帶著它們 M4 整套測試 1640/0/1。`$TMPDIR` 沒有留下 `csv2-matrix.*`。
- **節點升級**（2026-12-02）：第一次 `brew upgrade` 回報「0.2.3 already installed」——Formula 還沒推送，brew 讀的是
  GitHub 上的檔案；推送 `4c83d3c` 後 M4 由 `helper/install_release.zsh csv2 0.2.4 --skip win --skip wsl --skip guest`
  升級並讀回 `csv2 0.2.4 (v0.2.4 / 75b116a1)`（rc=3，因為刻意略過三個節點）。M6 經 multissh（`m6-tb2`）`brew upgrade`，
  讀到同一個 build id，`-count -si --headers 1` 印出 1。guest 與 prebuilt 由 LinuxCS-M4 升級（LinuxCS `bed372e`，
  使用者核可）：guest 的 `/workspace/csv2/release/csv2` 原地替換，M4 讀回 `v0.2.4 / 75b116a1`、sha256 `e0b98ff4…`
  （57458344 bytes，與 LinuxCS-M4 回報一致）、`-count -si --headers 1` 印出 1；prebuilt 封存 `831be114…` 與 release 相符
  （LinuxCS-M4 的回報，M4 未另行讀 prebuilt）。M4 測試留在 guest 的 `/workspace/csv2-024` 與 `/tmp/g024.*` 已刪。
  Windows 由 csv2-win 以 `scoop update; scoop update csv2` 升級：PATH 解析到 `~/scoop/shims/csv2`，bash 與 cmd 都讀到
  `v0.2.4 / 75b116a1`，快取封存 sha256 `bb613823…` 與 release 相符，`-count -si --headers 1` 印出 1。WSL（Ubuntu）：
  linux-x86_64-glibc 以一般使用者解開、`sha256sum -c` 通過，使用者核可後以 `wsl -u root install -m 0755` 裝到
  `/usr/local/bin/csv2`（原為 0.2.3），`command -v csv2` 是它、讀到 `v0.2.4 / 75b116a1`、同一個 smoke 印出 1，暫存目錄已刪。
  兩者都是 csv2-win 的讀回；M4 連不到那台機器（它在訪客 Wi-Fi 上）。**所有節點都已是 0.2.4。**
- **Windows 的整套測試沒有在 CI 跑**，與先前各版相同；windows-arm64 只建置與打包。

## ~~v0.2.3~~ 已出貨

### 2026-11-18：v0.2.3 出了，`-create`（SX）、`-log` 指向 `--value-file` 被拒絕（SZ）

`https://github.com/raliclo/csv2/releases/tag/v0.2.3`，tag 指向 `f85591b`，由 release.yml 執行 44239189346
（tag push 觸發）建置，`publish_matrix.zsh 0.2.3 --publish` 由使用者在 M4 的 Claude Code session 裡以 `!` 執行，
發布者 raliclo，16 份資產，一次就成功。（第一次嘗試打在一個連到 M6 的 Terminal 分頁，`cd` 失敗、什麼都沒發生。）
內容：SX（`-create`）、SZ、TA 的副作用（`--version` 後的未知旗標被拒絕），見 `release-notes/0.2.3.md`。

| 平台 | build id | 套件 | 封存 sha256 |
|---|---|---|---|
| linux-x86_64-glibc | `v0.2.3 / f85591b8` | 1596/0/4 | `c7b179c5…` |
| linux-aarch64-glibc | `v0.2.3 / f85591b8` | 1596/0/4 | `35964f8d…` |
| linux-x86_64-musl | `v0.2.3 / f85591b8` | 1597/0/4 | `77635002…` |
| linux-aarch64-musl | `v0.2.3 / f85591b8` | 1597/0/4 | `b5cf9acd…` |
| macos-x86_64 | `v0.2.3 / f85591b8` | 1600/0/1 | `1d116014…` |
| macos-arm64 | `v0.2.3 / f85591b8` | 1600/0/1 | `4f9fe45a…` |
| windows-x86_64 | `v0.2.3 / f85591b8` | 未跑（release.zsh 解開、執行、讀 CSV） | `beb1afc1…` |
| windows-arm64 | `v0.2.3 / f85591b8` | 未跑（同上） | `1bea989e…` |

- Windows 封存以 `tar -tvf` 看過：x86_64 的 `csv2.exe` 52955648 bytes 加三個 VC++ DLL；arm64 的 51105280 bytes 加
  `vcruntime140.dll`、`msvcp140.dll`。
- **Formula/scoop**：publish.zsh 改寫並讀回，`f00988b` 提交；改寫後 M4 上整套測試 1601/0/1。`$TMPDIR` 沒有留下 `csv2-matrix.*`。
- **節點升級**（2026-11-18）：M4 `brew` → `csv2 0.2.3 (v0.2.3 / f85591b8)`。M6 從 M4 經 multissh（`m6-tb2`）`brew upgrade`，
  讀到同一個 build id，並在 M6 上實際 `-create` 一個 `.csv2`，rc=0、兩列標頭正確。guest 與 prebuilt 由 LinuxCS-M4 升級
  （LinuxCS `094d9d8`，使用者核可），M4 讀回：guest 讀到 `v0.2.3 / f85591b8`，guest 的執行檔、prebuilt 封存裡的執行檔與
  MANIFEST 第 1 列的 sha256 都是 `a0268c8b…`；它也在 guest 上 `-create` 了一個 `.csv`（4 bytes、0600）。
  Windows 由 csv2-win 以 `scoop update csv2` 升級：快取封存 `beb1afc1…` 相符，bash、zsh、cmd 都找到 scoop 的 shim，讀到
  `v0.2.3 / f85591b8`，`PATH` 只有 System32 與 Windows 時亦同。**`-create` 第一次在 Windows 上執行**（NTFS 暫存目錄）：
  建立 `.csv2` rc=0，內容 `a,"b, c"\n甲,乙\n`（17 bytes，只有 LF）；再執行一次 rc=1「already exists」，檔案未變、沒有暫存檔
  留下（MoveFileExW 不帶 REPLACE_EXISTING 那段實際生效）；之後 `-append --in-place` rc=0、`-count` 印出 1。
  WSL：csv2-win 已把 linux-x86_64-glibc 解到 `~/csv2-0.2.3-stage`，`sha256sum -c` 通過、讀到 `v0.2.3 / f85591b8`；
  寫入 `/usr/local/bin` 需要 root；使用者核可後安裝：58810104 bytes、root 0755，是 WSL PATH 上唯一的 csv2，讀到
  `v0.2.3 / f85591b8`，`-count -si` 印出 1，暫存目錄已刪（csv2-win 的讀回；M4 連不到 WSL）。**所有節點都已是 0.2.3。**
- **Windows 的整套測試沒有在 CI 跑**，與先前各版相同。

## ~~v0.2.2~~ 已出貨

### 2026-11-14：v0.2.2 出了，Windows 版不再需要 Swift（SR）

`https://github.com/raliclo/csv2/releases/tag/v0.2.2`，tag 指向 `1f3be1c`，由 release.yml 執行 43540364342
（tag push 觸發）建置，`publish_matrix.zsh 0.2.2 --publish` 由使用者在 M4 上執行，發布者 raliclo，16 份資產，
一次就成功。準備工作（版本號、README、scoop 說明、`release-notes/0.2.2.md`）由 csv2-Cloud 在 `1f3be1c` 完成；
發布前 M4 上整套測試 0 失敗、develop 上的 CI 執行 43539286643 全綠。內容只有 SR，見 `release-notes/0.2.2.md`。

| 平台 | build id | 套件 | 封存 sha256 |
|---|---|---|---|
| linux-x86_64-glibc | `v0.2.2 / 1f3be1c5` | 1580/0/4 | `bec47731…` |
| linux-aarch64-glibc | `v0.2.2 / 1f3be1c5` | 1580/0/4 | `e119c265…` |
| linux-x86_64-musl | `v0.2.2 / 1f3be1c5` | 1581/0/4 | `bcf0e716…` |
| linux-aarch64-musl | `v0.2.2 / 1f3be1c5` | 1581/0/4 | `7c910522…` |
| macos-x86_64 | `v0.2.2 / 1f3be1c5` | 1584/0/1 | `81f63b2e…` |
| macos-arm64 | `v0.2.2 / 1f3be1c5` | 1584/0/1 | `5fde88c6…` |
| windows-x86_64 | `v0.2.2 / 1f3be1c5` | 未跑（release.zsh 解開、執行、讀 CSV） | `44ab84f7…` |
| windows-arm64 | `v0.2.2 / 1f3be1c5` | 未跑（同上） | `aff66b33…` |

- **Windows 是第一個靜態版本。** M4 上用 `tar -tvf` 看過兩份封存：x86_64 的 `csv2.exe` 52936192 bytes，旁邊有
  `vcruntime140.dll`、`vcruntime140_1.dll`、`msvcp140.dll`；arm64 的 51086848 bytes，有 `vcruntime140.dll`、
  `msvcp140.dll`（arm64 不匯入 `vcruntime140_1.dll`，與 release notes 相符）。這一項是 csv2-win 要求的檢查：
  `507cf71` 之前 release.zsh 會跳過 DLL 卻仍印出「verified」。
- **Formula/scoop**：publish.zsh 改寫並讀回，`a4acede` 提交；改寫後 M4 上整套測試 0 失敗。scoop 的說明保留
  「v0.2.1 以前需要 runtime、0.2.2 起不需要」的逐版列表。
- 發布之後 `$TMPDIR` 裡沒有 `csv2-matrix.*` 留下。
- **節點升級**（2026-11-14 讀回）：M4 `brew` → `csv2 0.2.2 (v0.2.2 / 1f3be1c5)`。M6 依使用者要求從 M4 經
  multissh（`m6-tb2`）執行 `brew update && brew upgrade raliclo/csv2/csv2`：0.2.1 → 0.2.2，rc=0，
  `/opt/homebrew/bin/csv2` 讀到 `v0.2.2 / 1f3be1c5`，`-count -si` 印出 1。guest 與 prebuilt 由 LinuxCS-M4 升級
  （LinuxCS `e13e32f`，使用者核可），M4 親自讀回：guest 讀到 `v0.2.2 / 1f3be1c5`、`-count -si` 印出 1，
  guest 的執行檔、prebuilt 封存裡的執行檔、MANIFEST 第 1 列三者的 sha256 都是 `195725c6…`。
  Windows 由 csv2-win 以 `scoop update csv2` 升級：快取封存 sha256 `44ab84f7…` 相符，內含 52936192 bytes 的
  `csv2.exe` 與三個 VC++ DLL，scoop 那份讀到 `v0.2.2 / 1f3be1c5`；**在 `PATH` 只有 System32 與 Windows 的情況下
  （`env -i` 的 bash 與 cmd.exe）也能執行，rc 0**，這是 SR 在使用者機器上的第一次證實。PATH 仍先找到
  `~/.local/bin/csv2.exe`（develop `506e7c4` 靜態建置，`v0.2.1-7-g506e7c45`），依先前決定不動。
  WSL：csv2-win 以一般使用者把 linux-x86_64-glibc 封存解到 `~/csv2-0.2.2-stage`，`sha256sum -c` 通過、讀到
  `v0.2.2 / 1f3be1c5`；寫入 `/usr/local/bin` 需要 `wsl -u root`，被它的權限檢查擋下，等使用者核可；
  使用者核可後 csv2-win 安裝：`/usr/local/bin/csv2` 58789624 bytes、root 0755，是 WSL PATH 上唯一的 csv2，
  讀到 `v0.2.2 / 1f3be1c5`，`-count -si` 印出 1，暫存目錄已刪。（M4 連 WSL 仍是 socket error 60，
  這一項是 csv2-win 的讀回，不是 M4 的。）**所有節點都已是 0.2.2。**
  Windows 的 PATH：使用者要求後，csv2-win 把 `~/.local/bin/csv2.exe`（`v0.2.1-7-g506e7c45`）移到
  `~/backup/csv2-win-dev-0.2.1-7-g506e7c45-removed-20261114/`（可以還原）；之後 bash、zsh、cmd 都找到
  `~/scoop/shims/csv2`，讀到 `v0.2.2 / 1f3be1c5`，`-count -si` 印出 1。`~/.local/bin/csv2.old-6.3-dynamic`
  不會被 `csv2` 叫到，留著沒動。
- **Windows 的整套測試沒有在 CI 跑**，與先前各版相同。

## ~~v0.2.1~~ 已出貨

### 2026-11-07：v0.2.1 出了，`-count` 讀 stdin、macOS 26 成為明文的最低版本

`https://github.com/raliclo/csv2/releases/tag/v0.2.1`，tag 指向 `fd6ae75`，由 release.yml 執行 42375934968
（tag push 觸發）建置，`publish_matrix.zsh 0.2.1 --publish` 在使用者的機器上發布，發布者 raliclo，一次就成功。
內容：SW（`-count` 讀 stdin）、040c2ed（macOS 26 在建置中固定，Formula 宣告 `depends_on macos: :tahoe`）。
見 `release-notes/0.2.1.md` 與 known-defects.md。

| 平台 | build id | 套件 | 封存 sha256 |
|---|---|---|---|
| linux-x86_64-glibc | `v0.2.1 / fd6ae75f` | 1576/0/4 | `fe873085…` |
| linux-aarch64-glibc | `v0.2.1 / fd6ae75f` | 1576/0/4 | `fa4a8a8c…` |
| linux-x86_64-musl | `v0.2.1 / fd6ae75f` | 1577/0/4 | `5b18106b…` |
| linux-aarch64-musl | `v0.2.1 / fd6ae75f` | 1577/0/4 | `d353dd2b…` |
| macos-x86_64 | `v0.2.1 / fd6ae75f` | 1580/0/1 | `437e9eb0…` |
| macos-arm64 | `v0.2.1 / fd6ae75f` | 1580/0/1 | `425c8dc4…` |
| windows-x86_64 | `v0.2.1 / fd6ae75f` | 未跑（release.zsh 解開、執行、讀 CSV） | `c72162b1…` |
| windows-arm64 | `v0.2.1 / fd6ae75f` | 未跑（同上） | `01636823…` |

- **ST 的修正在這次發布中證實**：發布之後 `$TMPDIR` 裡沒有 `csv2-matrix.*` 留下。
- **Formula/scoop**：publish.zsh 改寫並讀回，`d0584e5` 提交；提交前 M4 上整套測試 0 失敗。
- **Windows 仍是動態建置，需要 Swift 6.4.2 runtime。** csv2-win 的 SR（靜態 Windows 建置，develop `506e7c4`）
  在這一版之後；v0.2.1 之後的第一版才是不需要 Swift 的 Windows 版。
- **節點升級**（2026-11-11 讀回）：M4 `brew` → `csv2 0.2.1 (v0.2.1 / fd6ae75f)`。Windows 與 WSL 從 M4 連不上，
  由 csv2-win 代為升級：scoop 的 `csv2.exe` 與 WSL 的 `/usr/local/bin/csv2` 都讀到 `v0.2.1 / fd6ae75f`。
  **但兩邊的 PATH 都先找到 `~/.local/bin/csv2`**：Windows 那份是使用者要求安裝的 develop `506e7c4` 靜態建置
  （`v0.2.1-7-g506e7c45`，比 0.2.1 新）；WSL 那份是 11/06 從 `61598406` 建的開發版（`v0.1.9-6-g61598406`），
  比 0.2.1 舊，沒有 SW，所以 WSL 的 login shell 上 `-count -si` 仍會被拒絕。**使用者決定移除（2026-11-11）**：
  csv2-win 確認版本字串相符後，把它移到 `~/backup/csv2-wsl-dev-0.2.0-61598406-removed-20261111`（可以還原）。
  之後 `zsh -lc` 的 `command -v csv2` 是 `/usr/local/bin/csv2`，讀到 `v0.2.1 / fd6ae75f`，`-count -si` 印出 1。
  guest 與 prebuilt 由 LinuxCS-M4 升級（2026-11-12，LinuxCS `03f05cf`，使用者核可）：guest 的
  `/usr/local/bin/csv2` 是指向 `/workspace/csv2/release/csv2` 的 symlink，讀到 `v0.2.1 / fd6ae75f`，
  執行檔 sha256 `2d07c483…`，`-count -si` 印出 1。`prebuilt/csv2.tar.zst` 是從 aarch64-glibc 資產
  （`fa4a8a8c…`）重新打包的，所以封存本身的 sha256（`d6ae0e96…`）與 release 不同，但裡面的執行檔是同一個
  `2d07c483…`（M4 親自解開比對過），MANIFEST 第 1 列也是這個值。M6 由使用者在 11/07 自行
  `brew upgrade`；2026-11-13 從 M6 本機（Mulitissh-M6）與從 M4 經 multissh（Thunderbolt Bridge，
  `~/.multissh/harvest/m6-tb2.conf` 的 `m6-tb2`，10.77.2.2:16888）各讀一次：`/opt/homebrew/bin/csv2`、
  `csv2 0.2.1 (v0.2.1 / fd6ae75f)`、`-count -si` 印出 1。**所有節點都已是 0.2.1。**
- **Windows 的整套測試沒有在 CI 跑**，與 0.2.0 相同。

## ~~v0.2.0~~ 已出貨

### 2026-11-06：v0.2.0 出了，Linux 封存改名為 -glibc／-musl，第一次在使用者的機器上發布

`https://github.com/raliclo/csv2/releases/tag/v0.2.0`，tag 指向 `6159840`，由 release.yml 執行 42177822755
（tag push 觸發）建置。發布者是 raliclo：`publish_matrix.zsh 0.2.0 --publish` 在使用者的機器上執行。
內容：glibc 的 Linux 封存改名為 `linux-<arch>-glibc`，執行檔本身不變；publish.zsh 拒絕不帶後綴的 Linux 名稱；
SQ 已修正（見 `release-notes/0.2.0.md` 與 known-defects.md）。

| 平台 | build id | 套件 | 封存 sha256 |
|---|---|---|---|
| linux-x86_64-glibc | `v0.2.0 / 61598406` | 1574/0/3 | `80f5465b…` |
| linux-aarch64-glibc | `v0.2.0 / 61598406` | 1574/0/3 | `748620b3…` |
| linux-x86_64-musl | `v0.2.0 / 61598406` | 1575/0/3 | `e4b41cbb…` |
| linux-aarch64-musl | `v0.2.0 / 61598406` | 1575/0/3 | `46a09d65…` |
| macos-x86_64 | `v0.2.0 / 61598406` | 1577/0/1 | `37ceeb94…` |
| macos-arm64 | `v0.2.0 / 61598406` | 1577/0/1 | `708c1b53…` |
| windows-x86_64 | `v0.2.0 / 61598406` | 未跑（release.zsh 解開、執行、讀 CSV） | `2e93724c…` |
| windows-arm64 | `v0.2.0 / 61598406` | 未跑（同上） | `24d17477…` |

- **到發布成功之前失敗了兩次，都沒有發出任何東西**：第一次是 SQ（build id 說 `v0.1.9-4-g3aa9df06`，publish.zsh
  拒絕）；tag 刪掉、修正後重打。第二次是 macos-x86_64 的 GitHub runner 斷線；只重跑那一個 job 就通過。
- **Formula/scoop**：publish.zsh 改寫並讀回，`02faf84` 提交；提交前 M4 上的整套測試 0 失敗。
- **母專案的 `helper/install_release.zsh`** 原本下載不帶後綴的 `linux-x86_64`，0.2.0 起已沒有這個檔名。
  母專案 `8a81db0` 讓它依版本選名，0.2.0 起用 `-glibc`。
- **節點升級**：M4 `brew upgrade` → `csv2 0.2.0 (v0.2.0 / 61598406)`。Windows、WSL 從 M4 連不上（不在同一個區域
  網路），由 csv2-win 代為升級：scoop 的 `csv2.exe` 與 WSL 的 `/usr/local/bin/csv2` 都讀到 `v0.2.0 / 61598406`。
  **但兩邊 login shell 的 PATH 先找到的都是 `~/.local/bin/csv2`**：Windows 那份是 2026-08-20 的舊動態建置，執行時
  rc=127（cmd.exe 不受影響）；WSL 那份是 11/06 從 61598406 建的開發版，印 `v0.1.9-6-g61598406`。前者由 csv2-win
  以靜態建置取代。guest 與 prebuilt 由 LinuxCS-M4 處理（母專案 `5d96598`）：
  prebuilt 取自已發布的 linux-aarch64-glibc 封存（`748620b3…`），guest 的 `/workspace/csv2/release/csv2` 讀到
  `v0.2.0 / 61598406`。M6 沒有從這裡升級。
- **Windows 的整套測試沒有在 CI 跑**，與 0.1.9 相同。

## ~~v0.1.9~~ 已出貨

### 2026-11-04：v0.1.9 出了，八個平台，第一次全由 release.yml 建置與發布

`https://github.com/raliclo/csv2/releases/tag/v0.1.9`，tag 指向 `427bca3`，由 release.yml 執行 41836252844 的
tag job 打上、在同一次執行裡建置與發布。內容：Linux 兩種（glibc 與 `-musl`）、新平台 macos-x86_64 與
windows-arm64、SP、SO、Windows 改用 Swift 6.4.2（見 `release-notes/0.1.9.md` 與 known-defects.md）。

| 平台 | runner | build id | 套件 | 封存 sha256 |
|---|---|---|---|---|
| Linux x86_64（glibc） | ubuntu-24.04，swift:6.4.2-noble | `v0.1.9 / 427bca31` | 1574/0/3 | `4e354133…` |
| Linux aarch64（glibc） | ubuntu-24.04-arm | `v0.1.9 / 427bca31` | 1574/0/3 | `b113a360…` |
| Linux x86_64 musl | ubuntu-24.04 | `v0.1.9 / 427bca31` | 1575/0/3 | `d67731c8…` |
| Linux aarch64 musl | ubuntu-24.04-arm | `v0.1.9 / 427bca31` | 1575/0/3 | `25ccf125…` |
| macOS x86_64 | macos-26-intel，Swift 6.3.3 | `v0.1.9 / 427bca31` | 1577/0/1 | `6f37efc3…` |
| macOS arm64 | macos-26，Swift 6.3.3 | `v0.1.9 / 427bca31` | 1577/0/1 | `9387eac2…` |
| Windows x86_64 | windows-2025，Swift 6.4.2 | `v0.1.9 / 427bca31` | 未跑（release.zsh 解開、執行、讀 CSV） | `2b34d884…` |
| Windows arm64 | windows-11-arm，Swift 6.4.2 | `v0.1.9 / 427bca31` | 未跑（同上） | `6f8dae0e…` |

- **發布由 release.yml 的 publish job 執行**：雲端 session 推不了 tag（git 403），經 API 建 tag 或 release 也被
  proxy 拒絕，所以以 `release_version` 觸發 workflow，由它的 GITHUB_TOKEN 打 tag，並在最後一個 job 執行
  publish.zsh。publish.zsh 先建草稿、16 個資產逐一上傳後讀回比對，才公開，接著從公開 URL 重新下載比對 8 份封存。
- **到發布成功之前失敗了三次，都沒有發出任何東西**：一次是六份封存時被取消（使用者改要八份）；一次是 T239a
  （release_build_notes.zsh 寫死了 Windows 架構名）；一次是 runner 上較新的 gh 拒絕輸出含跳脫序列的 job log，
  改用 curl。三次之間 `v0.1.9` tag 以 `retag_unreleased` 移動過兩次，每次都先確認沒有任何 release 或草稿。
- **Formula/scoop**：publish job 改寫並提交 `87c684c`（macOS arm64、Linux 兩個 `-musl`、Windows x86_64）；使用者
  要求之後，`d455b1d` 依實際 hash 補上 macos-x86_64 與 windows-arm64。
- **發布者顯示為 github-actions**：因為 release 是用 workflow 的 GITHUB_TOKEN 建立的。使用者希望顯示為本人
  （LZFSE2-Cloud 轉達，lzfse2 已改），決定 0.1.9 維持原樣、不重建；從 0.2.0 起在使用者自己的機器上以
  `publish_matrix.zsh` 發布，CI 的 `release_version` 只作備用。
- **節點升級沒有做**：這次沒有逐一在節點上 `brew upgrade` 或替換 PATH 上的那一份；guest 的 prebuilt 歸 LinuxCS-M4。
- **Windows 的整套測試沒有在 CI 跑**；v0.1.8 是在 Ralic-W11 上跑的 1537/0/19。這次只有 release.zsh 的「解開、執行、
  讀 CSV」。若要相同的保證，需要在 Windows 節點上對 0.1.9 跑一次整套測試。

## ~~v0.1.8~~ 已出貨

### 2026-10-29：v0.1.8 出了，四個平台，五個節點都升級了

`https://github.com/raliclo/csv2/releases/tag/v0.1.8`，tag 指向 `8a7fa70`。
內容：RQ、RS、RT、RV、RW、RX、SA、SB、SC、SD、SE、SF、SG、SH、SI、SK（見 known-defects.md）。
SN 是 RQ 造成、從未出貨的退化，已在本版之前修好。

| 平台 | 建置於 | build id | 套件 | 封存 sha256 | 升級後 PATH 上的那一份 |
|---|---|---|---|---|---|
| macOS arm64 | M4 | `v0.1.8 / 8a7fa704` | 1578/0/1 | `2a973393…` | M4、M6 `brew upgrade` → 0.1.8 |
| Linux aarch64 | guest VM | `v0.1.8 / 8a7fa704` | 1564/0/6 | `3fd36c11…` | `/workspace/csv2/release/csv2`，在 tag 上建 → 0.1.8 |
| Linux x86_64 | WSL2 | `v0.1.8 / 8a7fa704` | 1575/0/2 | `1eafcacb…` | `/usr/local/bin/csv2` → 0.1.8 |
| Windows x86_64 | Ralic-W11，Swift 6.4.1 | `v0.1.8 / 8a7fa704` | 1537/0/19 | `f64b3c54…` | scoop → 0.1.8 |

- **Windows 由 csv2-M4 建置**：同 v0.1.7，在 `C:/Users/lowei/proj/csv2-m4-verify` 建置與測試，封存複製到
  `C:/Users/lowei/proj/csv2/dist/`；csv2-win 的工作樹沒有被動到。
- **發布由使用者執行**：auto mode 的分類器再次擋下 `publish.zsh --publish`，使用者以 `!` 自己跑。
- **guest 的 prebuilt**：母專案 `prebuilt/csv2` 歸 LinuxCS-M4，已請它換成 0.1.8 的封存。
- **v0.1.7 紀錄最後一條「其餘各項仍待處理」已不成立**：那些項目都在本版出貨，known-defects 裡沒有未處理的缺陷。

## ~~v0.1.7~~ 已出貨

### 2026-10-29：v0.1.7 出了，四個平台，五個節點都升級了

`https://github.com/raliclo/csv2/releases/tag/v0.1.7`，tag 指向 `f563f75`。
內容：RL、RU、RO、RM、RN、RY、RP、RZ（見 known-defects.md）。

| 平台 | 建置於 | build id | 套件 | 封存 sha256 | 升級後 PATH 上的那一份 |
|---|---|---|---|---|---|
| macOS arm64 | M4 | `v0.1.7 / f563f75d` | 1542/0/1 | `15d7f9d5…` | M4、M6 `brew upgrade` → 0.1.7 |
| Linux aarch64 | guest VM | `v0.1.7 / f563f75d` | 1530/0/5 | `176c820a…` | `/workspace/csv2/release/csv2`，在 tag 上建 → 0.1.7 |
| Linux x86_64 | WSL2 | `v0.1.7 / f563f75d` | 1541/0/1 | `bd3d1b31…` | `/usr/local/bin/csv2` → 0.1.7 |
| Windows x86_64 | Ralic-W11，Swift 6.4.1 | `v0.1.7 / f563f75d` | 1503/0/18 | `798edb1c…` | scoop → 0.1.7 |

- **Windows 由 csv2-M4 建置**：csv2-win 不在線上，所以在另外 clone 的 `C:/Users/lowei/proj/csv2-m4-verify` 建置與測試，
  封存複製到 `C:/Users/lowei/proj/csv2/dist/` 供 collect_release 收取；csv2-win 的工作樹沒有被動到。
- **發布由使用者執行**：auto mode 的分類器擋下了 `publish.zsh --publish`，使用者以 `!` 自己跑。
- **T323 是測試的錯誤**：全新的 Windows clone 裡 msys 對 `-x release/csv2` 回答真，T323d 失敗；1b3d6d0 修正。
- **guest 的 prebuilt**：母專案 `prebuilt/csv2` 歸 LinuxCS-M4，已請它換成 0.1.7 的封存。
- **RM–SB 的其餘各項仍待處理**：RQ、RS、RT、RV、RW、RX、SA、SB，以及未給代號的那幾項。

## ~~v0.1.6~~ 已出貨

### 2026-10-22：v0.1.6 出了，四個平台，五個節點都升級了

`https://github.com/raliclo/csv2/releases/tag/v0.1.6`，tag 指向 `bc3d502`。
內容：RJ（Linux 一律靜態建置，T329）、RK（編輯不再補上原本沒有的結尾換行，T330a–j）。

| 平台 | 建置於 | build id | 套件 | 封存 sha256 | 升級後 PATH 上的那一份 |
|---|---|---|---|---|---|
| macOS arm64 | M4 | `v0.1.6 / bc3d5024` | 1515/0/1 | `e5909926…` | M4、M6 `brew upgrade` → 0.1.6 |
| Linux aarch64 | guest VM | `v0.1.6 / bc3d5024` | 1503/0/5 | `8948e512…` | `/workspace/csv2/release/csv2`，在 tag 上建 → 0.1.6 |
| Linux x86_64 | WSL2 | `v0.1.6 / bc3d5024` | 1514/0/1 | `e286280b…` | `/usr/local/bin/csv2` → 0.1.6 |
| Windows x86_64 | Ralic-W11，Swift 6.4.1（csv2-win 建置） | `v0.1.6 / bc3d5024` | 1477/0/17 | `07883182…` | scoop → 0.1.6 |

- **Linux 封存變大**：壓縮後約 16 MB（aarch64 16304529、x86_64 16841441 bytes），原本約 0.3 MB；這是 RJ 的代價，已寫進 README 與 release notes。
- **Windows 多一個 SKIP**：T329 在 Windows 上略過（它檢查的是 ELF／Mach-O），17 個都由 T69b 交代。
- **guest 的測試不經過 runner 的時限**：`run_csv2_test.zsh` 的 SUITE 1800 秒在 T212 用完，使用者決定保留那個上限，在常駐 guest 裡以 nohup 跑完整套件。
- **guest 的 prebuilt**：母專案 `prebuilt/csv2` 歸 LinuxCS-M4；在它換成 0.1.6 的發布封存之前，guest 重建後會退回舊版。

v0.1.6 shipped on 2026-10-22 from tag bc3d502 with RJ and RK. All four archives were built at the
tag on their own nodes (Windows by csv2-win) and collected over two channels; install_release.zsh
read 0.1.6 back on M4, Windows, WSL and the guest, and M6 read it back after `brew upgrade`.

## ~~v0.1.5~~ 已出貨

### 2026-10-22：v0.1.5 出了，四個平台，五個節點都升級了

`https://github.com/raliclo/csv2/releases/tag/v0.1.5`，tag 指向 `695d5bd5`（csv2-win 依使用者要求打的，沒有移過）。
內容：RG（Markdown 就地編輯刪掉相鄰的表）、RH（過長 A1 欄位崩潰）、RI（平行搜尋行號）、RF（Homebrew 說明誤印）。

| 平台 | 建置於 | build id | 套件 | 封存 sha256 | 升級後 PATH 上的那一份 |
|---|---|---|---|---|---|
| macOS arm64 | M4 | `v0.1.5 / 695d5bd5` | 1502/0/1 | `93750d70…` | M4、M6 `brew upgrade` → 0.1.5 |
| Linux aarch64 | guest VM | `v0.1.5 / 695d5bd5` | 1490/0/5 | `0f993ae4…` | `/workspace/csv2/release/csv2`，在 tag 上建 → 0.1.5 |
| Linux x86_64 | WSL2 | `v0.1.5 / 695d5bd5` | 1501/0/1 | `8b839dd6…` | `/usr/local/bin/csv2` → 0.1.5 |
| Windows x86_64 | Ralic-W11，Swift 6.4.1 | `v0.1.5 / 695d5bd5` | 1467/0/16 | `ccabe669…` | scoop → 0.1.5（見下） |

- **Windows 第一次沒升上去**：scoop 的 csv2 是從 csv2-win 暫存目錄裡的一份本機 manifest 裝的，`scoop update` 重讀那份
  0.1.4，回報「已是最新」，而 `install_release.zsh` 讀回 0.1.4、以 1 結束——那正是它存在的理由。csv2-win 改用已發布的
  manifest 重裝後讀回 0.1.5。**下次預演若又用本機 manifest，出貨後要記得換回來。**
- **Windows 的 runtime**：那台在 10-19 換成只有 Swift 6.4.1。一個在那之前啟動的 shell 仍帶著指向已刪除的 6.4.0 的
  PATH，在那裡 csv2 會印 `error while loading shared libraries`、rc 127；新登入與 ssh 讀的是登錄檔裡的 6.4.1，正常。
- **guest 的 prebuilt**：母專案 `prebuilt/csv2` 仍是 0.1.4，已請 LinuxCS-M4 換成 0.1.5 的發布封存；換之前，guest
  每重建一次就會退回 0.1.4。

v0.1.5 shipped on 2026-10-22 from tag 695d5bd5 with RG, RH, RI and RF. All four archives were built at
the tag on their own nodes and collected over two channels; every node, M6 included, reads 0.1.5.
Windows first stayed on 0.1.4 because scoop had been installed from a local manifest; it was
reinstalled from the published one. The parent's guest prebuilt is still 0.1.4 until LinuxCS replaces it.

## ~~v0.1.4~~ 已出貨

### 2026-10-19：v0.1.4 出了，四個平台

`https://github.com/raliclo/csv2/releases/tag/v0.1.4`，tag 指向 `95e1d719`（移過三次，都是使用者親手移的）。

| 平台 | 建置於 | build id | 套件 | 封存 sha256 | 升級後 PATH 上的那一份 |
|---|---|---|---|---|---|
| macOS arm64 | M4 | `v0.1.4 / 95e1d719` | 1485/0/1 | `a458b9dc…` | M4 與 M6 都 `brew upgrade` → 0.1.4 |
| Linux aarch64 | guest VM | `v0.1.4 / 95e1d719` | 1473/0/5；`run_csv2_test.zsh` 27 項全過 | `cc17d479…` | 10-20 在重建後的 guest 內依 tag 重建 → 0.1.4（見下） |
| Linux x86_64 | WSL2 | `v0.1.4 / 95e1d719` | 0 FAIL / 1 SKIP | `1abef927…` | `/usr/local/bin/csv2` → 0.1.4 |
| Windows x86_64 | Ralic-W11 | `v0.1.4 / 95e1d719` | 0 FAIL / 16 SKIP | `233afab3…` | scoop → 0.1.4 |

四份都由 `collect_release.zsh` 以兩條通道收回；`publish.zsh` 上傳前讀了每份封存內嵌的 build id，上傳後從公開
URL 重新下載比對。

- **publish 在一個 detached 於 tag 的 worktree 裡跑**：`publish.zsh` 要求 tag 就是 HEAD，而 develop 已經多了
  T324 與一筆 mistakes。把 tag 移到 develop 會讓 Windows 與 WSL 的封存作廢，所以沒有移；改寫後的 Formula 與
  scoop 檔原樣帶回 develop（`773a177`），那兩個 commit 都沒動到套件檔。
- **guest 晚一天才讀回**：10-19 `install_release.zsh` 連不上它（`no common host-key algorithm`），當時跑的 VM 是
  另一個 session 啟動的另一份映像，沒有去動它。10-20 母專案重建 guest（multisshd 換成 multissh `cb5c504`）後連得上，
  但 **`/workspace/csv2/release/csv2` 是 0.1.0**：prepare 每次都放 LinuxCS 的 `prebuilt/csv2`（2026-08-25 收錄，
  來源 `50b4e05-dirty`）。所以**每次 guest 重建，那一份都會退回 0.1.0**，而 `install_release.zsh` 只會在下次讀回時
  說出來。這次在 guest 裡 `git checkout --detach v0.1.4` 重建，讀回 `csv2 0.1.4 (v0.1.4 / 95e1d719)`；
  `install_release.zsh --verify` 五個節點（含 M6 以外的四個）都是 0.1.4。要不要把 0.1.4 收錄成 prebuilt，
  由使用者決定（母專案的事）。
- **M6 是新節點**：`Ralics-Mac-Mini.local`（`192.168.213.177`），Apple M6，csv2 由 brew 的 `raliclo/csv2` tap
  管理，沒有 checkout。`install_release.zsh` 還不知道它，這次以 ssh 手動 `brew upgrade`。`.177` 的 16888 埠開著，
  但那是 M6 的 multissh，不是 Windows——曾經被誤認過一次。
- **本機 `brew upgrade` 第一次卡了 7 小時**，卡在 Homebrew 呼叫的 `xcodebuild -find ld`。停掉重跑即正常，原因
  沒查到。`install_release.zsh` 的遠端呼叫沒有逾時。

v0.1.4 shipped on 2026-10-19 from tag `95e1d719`, four platforms, all collected over two channels
and verified by publish.zsh. It was published from a worktree detached at the tag because develop
had moved past it; the rewritten package files were brought back verbatim. Every node's PATH now
reads 0.1.4. The guest was read back a day later: after the parent rebuilt it, its
release/csv2 was the parent's prebuilt 0.1.0, which every rebuild restores; it was rebuilt
at the tag in the guest. M6 is a new node, upgraded by hand
over ssh. The first local `brew upgrade` hung for seven hours in `xcodebuild -find ld`; a rerun
was fine.

## v0.1.4：tag 已打，**尚未發布**（2026-10-10）——以下是當時的紀錄

tag `v0.1.4` 指向 `7ce19e1d`，已推送。**沒有任何東西從它發布過**（`gh release view v0.1.4` 查不到），所以它
還可以移動；一旦發布就不行。使用者的決定：先打 tag，四份封存齊了才發布，不出只有兩個平台的版本——
`publish.zsh` 會把 Formula 的版本改成 0.1.4，而 linux-x86_64 那一段的網址若沒有對應封存會留在 0.1.3。

| 平台 | 在 tag 上 | 狀態 |
|---|---|---|
| macOS arm64 | `v0.1.4 / 7ce19e1d`，1446/0/1 | **封存已建**，`dist/` 與 `~/backup/csv2-release-0.1.4/` 各一份，sha256 `175c5cd1…` |
| Linux aarch64（guest） | 未建 | 預演已過（未打 tag 的 `7ce19e1d`：clone 內 1434/0/5、`release.zsh` 驗證通過；`run_csv2_test.zsh` 1391/0/17、T47 27 項全過）。要在 tag 上重建時，母專案的 session 正在重建 VM 映像，VM 是關的 |
| Linux x86_64（WSL） | 未建，**也沒預演過** | 主機 `192.168.213.118` 沒有回應；使用者說先跳過 |
| Windows x86_64 | 未建，**也沒預演過** | 同上 |

**2026-10-10 稍晚：tag 必須移動一次，還沒移。** 母專案同日換了 guest 映像，SwiftPM 第一次在 guest 裡跑得起來，
T212 因此在 `7ce19e1d` 上失敗（QV，測試的缺陷，已於 `0d679b8` 修正）。封存必須在 tag 上建、而且那個 commit 的套件
要通過，所以 tag 要移到含 QV 修正的 commit；`7ce19e1d` 上建的 macOS 封存屆時作廢重建。**刻意還不移**：WSL 與
Windows 還沒預演，等它們預演過再移，才只需要移一次。移之前照例先確認 `gh release view v0.1.4` 仍查不到。
QV 的修正在 macOS 與 guest 上都驗證過了：`run_csv2_test.zsh` 在新映像上 0 FAIL（紀錄 `20261010T083932Z`，報告
27 項全過），T212 那一行寫著「SwiftPM path checked; 2 loader note(s)」——那是它的 SwiftPM 那一半第一次在 guest 裡
真的執行。（第一次重跑停在 `e2fsck rc=8`，是母專案當時正在重建 workspace 映像，與 csv2 無關。）

**2026-10-12：v0.1.4 也要包含 QW、QX、QY、QZ（使用者決定）。** 這四個修正是使用者以 Codex 寫的，由本 session
審閱後提交。tag 因此要移到含它們的 commit，而不只是含 QV 的那一個；移動仍然只做一次，仍然等 WSL 與 Windows 預演過。
驗證到哪裡：macOS 套件與檢視器套件 0 FAIL；guest 上 `run_csv2_test.zsh` 0 FAIL（紀錄 `20261011T222118Z`，映像
LinuxCS `383700e`，busybox `45ad4ce5`），先前的每一個案例狀態都沒變。QW、QX、QY 以已安裝的 0.1.3 重現過
（`2:1` 對 `1:1`、symlink 被換掉、rc=133）；QZ 只有檢視器 T94 通過，沒有用舊版重現。**WSL 與 Windows 還沒跑過這些修正。**

**2026-10-14 稍晚：下面這一段（「tag 還沒移」「RC 未修」「被權限規則擋下」）已經過期，保留是因為它記的是
當時的事。現況如下。**

- **tag 移過兩次，都是使用者親手執行的**：先到 `1e87d2f0`，再到 `a1bf7f98`（含 RC 的文件）。之後使用者的
  審查又找到兩條（RD、RE），連同 T181 的逾時保護與 `install.zsh` 的「replaces」那一行，都在 `a1bf7f98`
  **之後**的 commit 裡——所以 **tag 還要再移一次**，移到含這些修正的 commit，而那個 commit 要先在四個
  節點上通過。`release.zsh` 本身被改了（RE），所以這一次不能說「只是文件」。
- **RC 已決定**（使用者）：寫進文件，照常發布，行為不變。
- **Windows 與 WSL 已預演**；macOS 與 guest 還沒跑過 `a1bf7f98` 之後的任何 commit。
- 這台 Windows 上 scoop 目錄裡的 `csv2.exe` 在 10-12 20:52 被換成另一個建置，scoop 並不知情
  （見 `known-defects.md` RC 的複測）。0.1.4 發布後的 `scoop update csv2` 會把它蓋掉，那正是想要的結果；
  在那之前不要拿「它現在跑得起來」當成任何事情的證據。

Later on 2026-10-14: the paragraph below is stale and kept as the record of that moment. The tag
was moved twice by the user (to 1e87d2f0, then a1bf7f98). RD, RE, the T181 time limit and
install.zsh's "replaces" line landed AFTER a1bf7f98, so the tag must move once more, to a commit
all four nodes have passed; release.zsh itself changed, so this is not a docs-only move. RC is
decided: documented, shipped as usual. macOS and the guest have run nothing past a1bf7f98.

**2026-10-14：WSL 與 Windows 預演過了，tag 還沒移。** 兩台都在 `1e87d2f0` 上 0 FAIL（Windows 16 SKIP、
WSL 1 SKIP）。預演找到三條，記在 `known-defects.md` 的 RA、RB、RC：RA（T212 在 Swift 6.4.0 的 Windows 上
失敗）與 RB（`release.zsh --help` 會真的打包）已修並含在 `1e87d2f0` 裡；**RC 未修，是出貨前要決定的事**——
Windows 封存只有 `csv2.exe`，需要「建置它的那一版」Swift runtime，而這個節點現在只有 6.4.0。
`1e87d2f0` 已推送。**macOS 與 guest 還沒跑過 `1e87d2f0`**：它改了 `test_csv2.zsh`、`module_api.zsh`、
`release.zsh`、`publish.zsh`，沒有動 `src/`。

所以下面第 0 步的「移 tag」現在要移到 `1e87d2f0`（或更後面、macOS 與 guest 也通過的那個 commit）。
Windows 節點的 session 試過 `git tag -f` 加 `git push --force origin v0.1.4`，被該 session 的權限規則擋下
（強制更新已推送的 tag），**沒有執行**；遠端的 tag 仍指向 `7ce19e1d`，`gh release view v0.1.4` 仍查不到。

一件沒有重現的事，記下來是為了下次看到時認得：WSL 在 `1e87d2f0` 上的第一次執行停在
`--- T181: -i on a FIFO ---` 的標題之後，直到一小時上限被中止，沒有留下任何 FAIL；同一棵樹緊接著再跑一次
完整通過，`796fdb9b` 上也通過。只發生過一次，沒有查到成因。

2026-10-14: WSL and Windows are rehearsed at 1e87d2f0, 0 FAIL on both, and the tag has NOT moved.
RA and RB (found by the rehearsal) are fixed in that commit; RC -- the Windows archive needs the
Swift runtime of the version that built it -- is open and is a decision to make before shipping.
macOS and the guest have not run 1e87d2f0. The tag move was attempted from the Windows session
and blocked by its permission rules, so nothing was force-pushed. One unreproduced hang: the first
WSL run stopped after T181's heading until its one-hour limit; the next run passed.

剩下的步驟，依序：

0. WSL 與 Windows 回來後在 develop 上預演（guest 已過）。都通過才把
   tag 移到那個 commit，macOS 重建封存。
1. guest：`git fetch --tags && git checkout --detach v0.1.4`，`./compile_csv2.zsh`，確認 `--version` 是
   `csv2 0.1.4 (v0.1.4 / 7ce19e1d)`，跑套件，`./release.zsh`。
2. WSL 與 Windows：同上（Windows 一律 `./compile_csv2.zsh`，見 AGENTS.md）。**這兩台沒有預演過**——若在那裡
   發現缺陷，tag 要移動，macOS 與 guest 的封存作廢重建。移動前先確認 release 仍查不到。
3. 母專案：`helper/collect_release.zsh csv2 0.1.4`，備份到 `~/backup/csv2-release-0.1.4/`。
4. `./publish.zsh 0.1.4`（預演），看過再 `--publish`。
5. 母專案：`helper/install_release.zsh csv2 0.1.4`，退出碼 0 才算結束。
6. 把這一節改寫成出貨紀錄。

v0.1.4 is tagged at 7ce19e1d and NOT published; nothing has been released from the tag, so it may
still move. The user decided to publish only when all four archives exist. macOS is built and
backed up. The guest was rehearsed untagged and must be rebuilt at the tag (its VM was down for
an image rebuild by the mother session). WSL and Windows are neither built nor rehearsed: their
host was unreachable.

## ~~v0.1.3~~ 已出貨

### 2026-10-07：v0.1.3 出了，四個平台，四個節點的安裝都升級了

`https://github.com/raliclo/csv2/releases/tag/v0.1.3`，tag 指向 `fa2e792`。

| 平台 | 建置於 | build id | 套件 | 升級後 PATH 上的那一份 |
|---|---|---|---|---|
| macOS arm64 | 本機 | `v0.1.3 / fa2e792` | 1432/0/1 | `brew upgrade` → `Cellar/csv2/0.1.3`，`brew test` 通過 |
| Linux aarch64 | guest VM | `v0.1.3 / fa2e792` | 1384/0/15，T47 逐位元相同 | rootfs 裡刻意沒有 csv2；guest 的 `csv2` 解析到 `/workspace/csv2/release/csv2`，也就是在 tag 上建的那一份，已是 0.1.3 |
| Linux x86_64 | WSL2 | `v0.1.3 / fa2e792b` | 1431/0/1 | `/usr/local/bin/csv2` 0.1.0 → 0.1.3（經 `wsl.exe -u root`，使用者選的） |
| Windows x86_64 | Ralic-W11 | `v0.1.3 / fa2e792` | 1397/0/16 | `scoop update` → 0.1.3，bash／cmd.exe／zsh 一致 |

與 v0.1.2 那次相比，**這次 tag 一次都沒有移動**。差別在於先在三個遠端節點不打 tag 預演 `release.zsh`，產物丟棄，
確認沒問題才打 tag。封存由 `helper/collect_release.zsh` 收集，`publish.zsh` 在上傳前用 `archive_commit_ok`
讀了每份封存內嵌的 build id。這兩支工具都是 v0.1.2 出貨之後才寫的，這是它們第一次正式用在出貨上。

封存在發布前另外複製了一份到內接磁碟的 `~/backup/csv2-release-0.1.3/`，因為 `dist/` 所在的外接磁碟兩週內
掉了三次。

WSL 上原本那份是 2026-09-08 以 root 放進 `/usr/local/bin` 的 0.1.0，比另外兩台落後兩個版本，而且沒有任何
東西會回報這件事。`install.zsh` 預設會裝到 `~/.local/bin`（一般使用者寫不進 `/usr/local/bin`），但那裡不在
PATH 上，結果會留下兩份，而實際跑到的仍是舊的。所以這次改成在原地取代。

v0.1.3 shipped on 2026-10-07, tag at `fa2e792`, never moved: release.zsh was rehearsed untagged on
the three remote nodes first. It is the first release to use collect_release.zsh and publish.zsh's
build-id check. The installed copy on every node was upgraded; WSL's had been a root-owned 0.1.0
in /usr/local/bin, two releases behind, which nothing reported.

## ~~v0.1.2~~ 已出貨

### 2026-09-18：v0.1.2 出了，四個平台

`https://github.com/raliclo/csv2/releases/tag/v0.1.2`，tag 指向 `3a472bb`。

| 平台 | 建置於 | build id | 套件 |
|---|---|---|---|
| macOS arm64 | 本機 | `v0.1.2 / 3a472bb` | 1413/0/1 |
| Linux aarch64 | guest VM | `v0.1.2 / 3a472bb` | 1374/0/13，T47 十二組逐位元相同 |
| Linux x86_64 | WSL2 | `v0.1.2 / 3a472bb3` | 1412/0/1 |
| Windows x86_64 | Ralic-W11 | `v0.1.2 / 3a472bb` | 1378/0/16 |

四份都在 tag 上建，sha256 由建置節點算一次、本機算一次、上傳後再從公開 URL 算第三次；收下之後
另外**逐一檢查執行檔裡刻的 `v0.1.2 / 3a472bb`**，不從「產生它的流程」推論。

程式面只有一件使用者可見的修正（QJ），另外兩件決定安裝能不能成立（QK、QL）。**其餘四件全部是
準備這次出貨時才浮現的，而且都在出貨路徑本身：**

| | 是什麼 | 怎麼浮現 |
|---|---|---|
| **QM** | 版本號改寫連散文一起改 | 讀 Formula 時看到一句自相矛盾的話——而它已經隨 v0.1.1 出去了 |
| **QN** | `git -C /c/...` 對 git for Windows 不是路徑 | Windows 節點的 `release.zsh` 拒絕了一個正確的執行檔 |
| **QO** | `zstd` 拿到絕對 MSYS 路徑 | QN 修好之後，同一次執行倒在下一個相同形狀的地方 |
| — | 三個新案例在 guest 裡失敗／空過 | guest 的 payload 不含 `publish.zsh`、`build_id.zsh`、`release.zsh` |

**這四件沒有一件會被「再讀一次程式碼」找到。** QM 是讀到那句話才發現的；QN、QO 是真的去那台機器
上跑；最後一件是把 guest 的條件在本機重現出來。

### tag 移動過兩次，而這件事值得寫下來

`v0.1.2` 從 `297d7c8` 移到 `dedf635`，再移到 `3a472bb`。每一次都是因為「要出貨的東西」在出貨途中
被發現有缺陷，而封存必須**在 tag 上**建（QD）。移動的前提每一次都先查過：`gh release view v0.1.2`
必須查不到——**沒有任何東西從那個 tag 發布過，才可以移動它**。一旦發布，就只能往下一個版本號走。

一個代價要記著：每移動一次，四個節點的封存全部作廢，要重建、重測、重收。第三次之所以只有一次，
是因為改用了「先不打 tag，在四個節點上把 `release.zsh` 預演一遍、產物丟棄」——這棵樹 2026-09-10
對 aarch64 用過同一招。**預演抓到的東西，就是本來會逼出第四次移動的那些。**

v0.1.2 shipped on four platforms on 2026-09-18, tag at 3a472bb, every archive built AT the tag
and its embedded build id checked after collection rather than inferred. One user-visible program
fix (QJ) and two that decide whether an install works (QK, QL); the other four were found while
preparing the release, all of them in the release path itself, and none would have been found by
re-reading code. The tag moved twice, each time because something being shipped turned out to be
defective mid-release; the precondition was checked every time -- nothing published from it yet --
and the cost is that all four archives are void and must be rebuilt, retested and recollected. It
moved only twice because the third round was preceded by rehearsing release.zsh on all four nodes
without a tag, products discarded, which is the manoeuvre this tree used for aarch64 on
2026-09-10. What the rehearsal caught is exactly what would have forced a fourth move.

## ~~v0.1.1 要做的：aarch64 與另外三個平台一起出~~ 已出貨

### 2026-09-10：v0.1.1 出了，四個平台

`https://github.com/raliclo/csv2/releases/tag/v0.1.1`

| 平台 | 建置於 | build id |
|---|---|---|
| macOS arm64 | 本機 | `v0.1.1 / 4ae95f6` |
| Linux aarch64 | guest VM | `v0.1.1 / 4ae95f6` |
| Linux x86_64 | WSL2 | `v0.1.1 / 4ae95f63` |
| Windows x86_64 | Ralic-W11 | `v0.1.1 / 4ae95f6` |

**四份全部在 tag 上建置**，各自在「跑那個平台測試的那台機器」上；每一份的 sha256 都由產生它的
節點算一次、由這台機器獨立再算一次，兩者一致才收下。發布後每一個 asset 又從公開 URL 重新下載
比對過一次。

四節點在同一個 commit 上的測試：macOS 1385/0/1、WSL2 1380/0/1、guest 1360/0/9（T47 十二份輸出
逐位元相同）、Windows 1346/0/16。

### 出貨當中抓到的三件事

**沒有一件是靠推理抓到的，三件都是機器說的。**

1. **QI**：`release.zsh` 的版本號寫死（`VERSION=${VERSION:-0.1.0}`），於是它用一個 0.1.1 的執行檔
   產生了一份叫 `csv2-0.1.0-macos-arm64.tar.zst` 的封存，並回報「已驗證」——**那是真的**，它檢查
   的每一件事都成立，而其中沒有一件是那個名字。它同時覆蓋掉了已發布的 v0.1.0 封存的本機複本
   （已從公開 URL 還原）。
2. **`compile_csv2_win.bat` 裡一個多餘的 `)`**：它把 `if (` 區塊提前關掉，`_described` 變空，
   build id 退回純短雜湊——而那**仍然含有一個 commit**，所以形狀檢查（T303a）通過而值是錯的。
   T303d 因此改為比對**值**。
3. **`git fetch --tags` 在遠端 tag 移動過時會失敗**（拒絕覆蓋既有 tag），而我用 `&&` 串接又把訊息
   丟掉了——於是兩個節點的 merge 從來沒執行，卻回報 `at=v0.1.1`。要 `--force`。

### `publish.zsh --publish` 那條路現在走過了

先前只走過 dry run。這一次 `gh release create`、tag 推送、公開 URL 重新下載、Formula／scoop 的
改寫與讀回，全部實際執行過。**第 2 步（從各節點收集封存）仍然是手動的**，理由不變：那用的是這台
機器的 multissh 設定。

順帶記下收集時的兩件事：multiscp 對 Windows 節點要用 `C:/Users/...` 這種原生路徑形式，`/c/Users/...`
會**靜默地什麼都不做**（沒有錯誤、沒有完成訊息）；而 IPv6 位址要寫成 `[addr]:path`。

v0.1.1 shipped on four platforms, all four archives built AT the tag on the machine that runs
that platform's tests, each sha256 computed by the building node and independently by this one,
and every asset re-downloaded from its public URL afterwards. Three defects were caught during
the release and none by reasoning: release.zsh's hardcoded version naming a 0.1.1 build 0.1.0
while reporting "verified" (QI); a stray `)` in the batch build id, whose fallback still
contained a commit so the shape check passed on a wrong value; and `git fetch --tags` failing
when a remote tag has moved, chained with `&&` and its message discarded, so two nodes never
merged while reporting the tag they were still on.

---

### 原本的計畫（保留）


**2026-09-10 決定。** aarch64 的原始碼與測試在 guest 上都已驗證（T47 通過、套件在 guest 內
執行），但 **v0.1.0 不補封存**。理由是 QD：`--version` 內嵌的 build id 取決於「建置時有沒有
tag」，所以現在補建的 aarch64 會回報 `(v0.1.0)`，而已發布的三份是 tag 之前建的、回報 `(8d5600e)`
——同一份原始碼，兩種字串，而重建改不了。

**v0.1.1 時四個平台在同一個 tag 上、用修好的 `release.zsh`（QC）一起建**，版本字串自然一致。
屆時 aarch64 那一份的產生路徑是：在 guest 內跑 `./release.zsh`，**只回傳一行 sha256**，封存用
`multiscp` 拉回，host 端再算一次比對——兩條獨立的通道都要說同一個數字才算數。那條命令輸出通道
會截斷（見 `blind-test-flow.md`），所以「短到截不掉、而且截掉了看得出來」是設計的一部分。

Decided 2026-09-10: aarch64 ships in v0.1.1 with the other three rather than being back-filled
into v0.1.0, because QD means an archive built now cannot carry its siblings' version string.
The route is: run release.zsh in the guest returning ONE line of sha256, pull the archive with
multiscp, recompute on the host and compare -- two independent channels having to agree,
because the command-output channel truncates.

### 2026-09-10：那條路徑已經預演過一次，端到端

不是等到出貨才第一次跑。在 guest 內走完了整條路，產物丟棄：

```
guest  ./compile_csv2_linux.zsh          build_rc=0
       ./release/csv2 --version          csv2 0.1.0 (v0.1.0-18-ge204ad8)   ← 與 HEAD 相符
       ./release.zsh                     release_rc=0
       sha256                            266117c5be1ee2b5…005637db          ← 只回傳這一行
host   multiscp 拉回                      321,620 bytes
       openssl dgst -sha256              266117c5be1ee2b5…005637db          ← 獨立算出同一個
       封存內容                            csv2/ LICENSE README.md README.zh-TW.md
       那個執行檔                          ELF 64-bit LSB pie, ARM aarch64
```

**三個到 v0.1.1 才會第一次揭曉的問題，現在有答案了：**

1. `release.zsh` 結尾那段「解開封存、執行它、再讀一個 CSV」**從來沒有在 aarch64 上跑過**——現在跑過了，通過。
2. 「只回傳一行 sha256」在那條會截斷的通道上穩不穩——穩；而且就算它被截斷，第 3 步也會發現。
3. multiscp 拉回來的封存兩端對不對得上——對得上。

**而它在第一分鐘就付清了自己的成本**：`./compile_csv2_linux.zsh` 回傳 126——那個檔案在 repo 裡
從來沒有執行位元（QE）。接著它又抓到第二件事：那個修正並不在聲稱修好它的 commit 裡，而守衛
通過了（`mistakes.md` 第 1 條第二十、二十一次）。**兩件都只會在「有人打 `./`」時出現，而在此之前
沒有任何自動化路徑會那樣打。**

Rehearsed end to end on 2026-09-10, product discarded. All three questions that would otherwise
have first been answered during a release are now answered: release.zsh's extract-run-read tail
had never executed on aarch64 and does; the one-line-sha256 shape holds on the truncating
channel, and step 3 would catch it if it did not; multiscp's copy matches. It paid for itself
in the first minute -- `./compile_csv2_linux.zsh` exited 126, the file having never carried an
executable bit (QE) -- and then caught a second thing, that the fix was not in the commit that
claimed it while the guard passed anyway.

## ~~已安裝的那一份沒有東西讓它跟上 / Nothing keeps the installed copy current~~ 已決定

> **2026-10-07：使用者做了「什麼時候」的決定——每次出貨都要升級 WSL。** 底下一直寫著「`install.zsh`
> 應該在什麼時候被呼叫是母專案的決定，不是這棵樹的」，而這一節開著就是在等那個決定。現在有了：
>
> | 節點 | 怎麼跟上 |
> |---|---|
> | macOS | `brew upgrade raliclo/csv2/csv2`，由 brew 管理 |
> | Windows | `scoop update csv2`，由 scoop 管理 |
> | **WSL** | **每次出貨**都在原地取代 `/usr/local/bin/csv2`（那裡沒有套件管理員；經 `wsl.exe -u root`，使用者選的做法） |
> | guest | 跑的是在 tag 上建的 `/workspace/csv2/release/csv2`，映像裡刻意沒有 csv2 |
>
> 為了讓那一步不會是被跳過的那一步，`publish.zsh` 發布完成時印出的「接下來」清單現在列著四個節點，
> 並明寫 WSL 是**每次**。實際執行那一步（要用這台機器的 multissh 設定）屬於母專案的 `helper/`，與
> `collect_release.zsh` 同一個分工；已向母專案 session 提議。
>
> 2026-10-07: the user made the "when" decision -- WSL is upgraded on every release. publish.zsh's
> closing checklist now names all four nodes and says "every release" for WSL. Performing the step
> needs this machine's multissh setup, so the script for it belongs in the mother project's
> helper/, the same split as collect_release.zsh; proposed to that session.

**2026-09-10 加入，由另一個 session 回報。**

`/usr/local/bin/csv2` 在那台機器上停在 `v0.1.0-4-g3515258`（今天工作開始之前的狀態），而那個
session 用它做了一整天的文件編輯——包括寫下那些關於「工具與它描述的東西反向漂移」的條目。

**沒有東西壞掉、沒有東西沉默。** `csv2 --version` 一整天都誠實地回報 `v0.1.0-4-g3515258`。
**只是沒有人看。**

那與今天 `sync_all.zsh` 那個 `Done.` 是同一個形狀：資訊在，沒有人加總。

### 這裡能決定的與不能決定的

**能決定的（屬於這棵樹）**：`install.zsh` 存在、可用、而且會以「執行它」驗證安裝結果。它沒有
問題。

**不能決定的**：`install.zsh` 應該在**什麼時候**被呼叫。那是母專案的節奏問題——這棵樹不知道別人
什麼時候需要一個新的 csv2，也不該替他們決定往 `/usr/local/bin` 寫入。已由那個 session 報給
使用者。

### 一個這裡可以做、而且不需要那個決定的東西

**讓落差自己說出來。** 目前要發現它，得有人主動去比對 `csv2 --version` 與 submodule 的 HEAD。
一個可行的形式是：`install.zsh` 在安裝前印出「現有的那一份是哪一版、要裝的是哪一版」——那不
需要任何排程，而且它出現的時機正是有人在意這件事的時機。

**尚未實作，因為它會改變一個對外可見的輸出**，而今天已經有一次「順手改掉一個訊息」的教訓。

> **2026-10-14：已實作（使用者要求），T323a–e。** 上面那一句保留，因為它記的是當時為什麼沒做。
> `install.zsh` 現在在 `to :` 之後多印一行 `replaces:`，內容是靠**執行**目的地那一份問出來的版本；
> 目的地是空的就說空的，同一個建置就說同一個建置，**跑不起來的就說跑不起來**——最後這一種是 RC
> 帶來的：一份什麼都不印的 csv2 若被回報成「這裡沒有東西」，是錯的。`--dry-run` 同樣會印，那是
> 不寫入任何東西就能看到落差的方式。它**沒有**解決「什麼時候該升級」，那仍然是母專案的決定。
>
> 2026-10-14: implemented at the user's request, T323a-e. install.zsh prints a `replaces:` line
> with the version the copy at the destination reports when run -- or that the destination is
> empty, or that the copy there does not run. It does not answer WHEN to upgrade.

Nothing keeps `/usr/local/bin/csv2` in step with the submodule. On the machine that reported
this it sat at `v0.1.0-4-g3515258` all day while being used for documentation edits, including
entries about tools drifting away from what they describe. Nothing broke and nothing was silent
-- `--version` said so all along, and nobody looked. Same shape as `sync_all.zsh`'s unconditional
`Done.`: the information was there and nothing added it up. What this tree can decide is that
install.zsh works; WHEN it should run is the parent project's rhythm and its decision, since
writing to /usr/local/bin is not ours to schedule. What could be done here without that decision
is to make the gap announce itself -- install.zsh printing which version is already in place and
which is about to replace it -- but that changes an outward-facing output and is not implemented
today.

### 2026-10-07：又一次，這次是落後兩個版本

v0.1.3 出貨後盤點四個節點的 PATH，WSL 上跑到的是 `/usr/local/bin/csv2` → `csv2 0.1.0 (4e25ee2c)`，
2026-09-08 以 root 放進去的。macOS 與 Windows 由 brew、scoop 管理，都跟上了 0.1.2；這一份沒有套件管理員，
於是停在 0.1.0 將近一個月，而那段期間 WSL 跑了好幾輪完整的測試套件——**測的是 `release/csv2`，不是 PATH 上的
那一份**，所以全部綠燈也說明不了什麼。已以原地取代升到 0.1.3（使用者選的做法）。

這是這一節記下的形狀第二次發生，而且這次沒有人回報，是盤點時才看到的。**「什麼時候升級」仍然是母專案的
決定**；這裡多了一個事實可以帶給那個決定：由套件管理員管理的兩台跟上了，沒有套件管理員的那一台沒有。

On 2026-10-07 WSL's PATH still resolved to a root-owned 0.1.0 placed on 2026-09-08, two releases
behind, while the suite ran green there repeatedly -- against release/csv2, not the copy on PATH.
The two package-managed nodes had kept up; the unmanaged one had not. Upgraded in place; WHEN to
upgrade remains the mother project's decision.

### 2026-10-07：工具已有，安裝路徑在真機上跑過

母專案的 `helper/install_release.zsh csv2 <版本>`（linuxcs-0a 維護）會升級四個節點 PATH 上的那一份，
再讀回來比對；`--verify` 只讀不裝。2026-10-07 經使用者同意實際跑過一次安裝，四個節點都通過。

**附帶一件事：build id 的雜湊長度不一致——已決定固定為 8 碼（QT）。** WSL 的那一份印 `(v0.1.3 / fa2e792b)`，另外三份印
`fa2e792`——同一個 commit。原因不是損壞：`build_id.zsh` 用 `git rev-parse --short`，長度由 git 依該 clone
的物件數自動決定，而 WSL 那份 clone 有約 56k 個物件（macOS 約 3.5k）。`publish.zsh` 的 `archive_commit_ok`
是前綴比對，`install_release.zsh` 只比 `(v<版本> / `，所以目前沒有東西壞；但任何跨節點把雜湊當字串比的
東西都會誤判。使用者決定**固定為 8 碼**（"Fix 8"）：`describe --abbrev=8`、`rev-parse --short=8`，
`.bat` 的副本相同。已發布的 0.1.3 不重建；下一個版本起生效。見 known-defects.md QT。

The installed-copy tool now exists (`helper/install_release.zsh`, mother project) and its install
path ran for real on 2026-10-07. Decided (QT): WSL's build id carries an 8-character hash
(`fa2e792b`) where the other three carry 7, because `rev-parse --short` scales with the clone's
object count (WSL ~56k, macOS ~3.5k). Nothing breaks today -- the comparisons are prefix-based --
but a string comparison across nodes would. The user decided on a fixed 8 characters; the
published 0.1.3 is left alone and the fix applies from the next release.

## ~~出貨流程只有一半是腳本 / Half the release is scripted~~ 已完成

> **2026-10-07 關閉。** 底下刻意留在外面的第 2 步（從各節點收集封存）現在由母專案的
> `helper/collect_release.zsh csv2 <版本>` 負責：它從 `helper/run_remote.zsh` 讀 host 表（不複製）、
> 每份封存由節點與本機各算一次 sha256、兩者一致才落地。放在 `helper/` 而不是這棵樹，理由正是底下寫的那一句：
> 收集用的是這台機器的 multissh 設定。能不能出貨則由 `publish.zsh` 的 `archive_commit_ok` 把關，它讀每份
> 封存內嵌的 build id。v0.1.3 是第一次用這兩支出貨，tag 一次都沒有移動。
>
> Closed on 2026-10-07: step 2, collection, is now `helper/collect_release.zsh` in the mother
> project, which reads the host table from run_remote.zsh rather than copying it and requires the
> node's and this machine's sha256 to agree; publish.zsh's archive_commit_ok decides whether an
> archive may ship. v0.1.3 was the first release to use both.

**加入於 2026-09-08，出完 v0.1.0 之後。2026-09-10 由 `publish.zsh` 做掉了第 1、3–7 步；
第 2 步（收集）刻意留在外面，理由見下。**

`release.zsh` 負責「一個節點」那一段，而且做得夠嚴：拒絕不乾淨的工作區、拒絕
「`--version` 與 HEAD 不符」的執行檔、指名檢查 `zstd`，最後解開封存、執行解開後的執行檔、
再讓它讀一個 CSV。

**其餘七步這次全是手動的：**

1. `git tag -a` 並推 tag
2. 用 `multiscp` 把封存從三個節點各自收回（它不支援多來源下載，所以是一個檔一次）
3. 收回後重新比對 sha256（傳輸會說「transfer complete」，那是宣稱不是驗證）
4. `gh release create` 與 release notes
5. 發布後從**公開 URL** 重新下載並再驗一次
6. 把三個 sha256 抄進 `Formula/csv2.rb`
7. 把其中一個 sha256 抄進 `scoop/csv2.json`

**為什麼這是待辦而不是「就這樣也行」**：這次出貨唯一的錯誤——formula 與 README 裡的 brew 指令
少了 `brew trust`——就落在手動那一半。它之所以被抓到，只是因為我去跑了那兩行；沒有任何東西會
回報它。而第 6、7 步是**抄一個 64 字元的十六進位字串**，抄錯了同樣沒有人會說話。

一支 `publish.zsh` 應該做完 1–7，而且要沿用 `release.zsh` 的態度：sha256 從封存**現算**、不從
別處抄；formula 與 manifest 的 URL 與 hash **產生**而非手填；發布後那一次公開 URL 的重新驗證是
流程的一部分，不是額外的好習慣。

### 2026-09-10：`publish.zsh` 做掉了第 1、3–7 步

預設是試跑，`--publish` 才會動。它在碰任何對外的東西之前先拒絕：工作區不乾淨、HEAD 領先
origin、tag 已存在、沒有 `gh` 或未登入。每一份封存的 sha256 都**現算**，並與建置節點寫下的
`.sha256` 比對（不一致代表檔案在傳輸中變了）；每一份都必須解得開、而且裡面有它宣稱的執行檔。
發布之後從**公開 URL** 重新下載每一個 asset 再比一次——「`gh release create` 以 0 結束」說的是
「上傳被接受了」，那與「陌生人下載到的就是我建出來的」是兩件事。第 6、7 步由 `rewrite_version`
與 `rewrite_pair` 產生，然後讀回來；兩個檔案裡只要還留著任何一個不是本次版本的版本號就拒絕。

**第 2 步（從三個節點收集）刻意不在裡面。** 它用的是這台機器的 multissh 設定——埠、主機名、
`~/.multissh/generated/` 底下那兩個 config——那不是這個 repo 裡的腳本能知道的事。同樣不在
裡面的還有建置與測試：一份封存必須在它的執行檔被建置**且**被測試的那台機器上產生，那正是
`release.zsh` 已經在做的事。

**尚未實測的那一半**：`--publish` 這條路只能靠真的發布一次來驗證，因此目前只走過 dry run
（用三份形狀正確的假 0.1.1 封存，六個步驟都列了出來）。風險最高的兩支——`rewrite_version` 與
`rewrite_pair`——是直接在 `Formula/csv2.rb` 與 `scoop/csv2.json` 的**複本**上跑過並檢查產物的，
其中一次就抓到了一個會弄爛 JSON 的缺陷（見 `mistakes.md` 第 6 條）。剩下沒被執行過的是
`gh release create`、tag 推送，以及公開 URL 的重新下載。

`publish.zsh` now does steps 1 and 3-7, dry-run by default. Step 2 -- collecting the archives
from three nodes -- is deliberately left out: it uses this machine's multissh setup, which a
script in this repository cannot know. Building and testing stay out for the same reason
`release.zsh` exists. Untested: the `--publish` path can only be verified by publishing, so
only the dry run has been exercised; the two riskiest functions were run against COPIES of the
package files and their products inspected, which is how a JSON-mangling defect was caught.

Half the release is scripted. `release.zsh` covers one node and is strict about
it; the other seven steps -- tag, collect from three nodes, re-checksum after
transfer, create the release, re-verify from the public URL, and copy three
sha256s into the formula and the manifest -- were done by hand for v0.1.0. The
only mistake in that release (the brew instructions were missing `brew trust`)
lived in the manual half, and steps 6 and 7 are transcribing a 64-character hex
string, which nothing reports getting wrong. A `publish.zsh` should compute the
hashes from the archives rather than copy them, and treat the post-publish
re-download as part of the procedure.

# csv2

`csv2` 是以 Swift 撰寫的命令列 CSV 解析器與編輯器。它支援 RFC 4180
CSV、雙標頭 `.csv2`、Markdown 表格、JSON Lines、串流輸入輸出、索引讀取、
平行搜尋，以及受保護欄位。

English documentation: [README.md](README.md)。

## 狀態

解析器、編輯器、Markdown 讀寫、索引、平行搜尋、加密、記錄，以及跨平台建置
都已實作並由測試涵蓋。
公開 Swift module surface 已提供，並已在 macOS、aarch64 Linux、WSL 與 Windows
透過獨立 module／client 檢查完成驗證。

## 安裝發行版

從 v0.1.9 起，每個版本發布八份封存：x86_64 與 arm64 上的 macOS、Windows，以及 x86_64 與 aarch64
上的 Linux 各兩種——glibc 與完全靜態的 musl。每一份都在它自己平台的機器上建置、測試並打包，而打包腳本的結尾是**解開封存、執行解開後的
執行檔、並讓它讀一個 CSV**。v0.1.8 與更早的版本發布四份。

```sh
curl -LO https://github.com/raliclo/csv2/releases/download/v0.2.5/csv2-0.2.5-macos-arm64.tar.zst
curl -LO https://github.com/raliclo/csv2/releases/download/v0.2.5/csv2-0.2.5-macos-arm64.tar.zst.sha256
sha256sum -c csv2-0.2.5-macos-arm64.tar.zst.sha256
zstd -d csv2-0.2.5-macos-arm64.tar.zst -c | tar -x
./csv2-0.2.5-macos-arm64/csv2 --version
```

其餘的把 `macos-arm64` 換成 `macos-x86_64`、`linux-x86_64-musl`、`linux-aarch64-musl`、`linux-x86_64-glibc`、
`linux-aarch64-glibc`、`windows-x86_64` 或 `windows-arm64`。在 Linux 上，沒有特別理由就選 `-musl`：它不需要機器上
的任何東西，也是 Homebrew 安裝的那一份。`-glibc` 是 glibc 建置；v0.1.9 把它們命名為不帶字尾的 `linux-<arch>`，
到 v0.1.8 為止那是唯一的 Linux 封存。

**macOS 封存需要 macOS 26 以上。** 執行檔宣告的最低版本是 26.0，較舊的 macOS 會拒絕啟動；Homebrew 在安裝時就會說明。
到目前為止的每一個版本其實都是如此（下限跟著建置用的 macOS 走），從 2026-11-07 起明文寫出，並在建置中固定下來。
不支援在較舊的 macOS 上從原始碼建置：在 macOS 15、Swift 6.1 上，整套測試有兩個案例失敗（`todo/known-defects.md`
的 SU、SV）。

**`-musl` 的 Linux 封存對 musl 完全靜態連結**（從 v0.1.9 起）。它們不需要 Swift 工具鏈，也不需要 glibc，
因此在同架構的任何 Linux 上都能跑，機器上的 Swift 換了版本也照樣能跑。v0.1.6 到 v0.1.8 只把 Swift
靜態連進去，仍需要機器上的 glibc、libstdc++ 與 libgcc_s。v0.1.5 的 aarch64 執行檔在 RPATH 裡以版本號
指名自己的工具鏈，那份工具鏈一被換掉它就起不來了。代價是大小：解開後約 57 MB，原本約 1 MB。

**aarch64 Linux 的封存從 v0.1.1 起才有**；v0.1.0 沒有。aarch64 的建置每一次執行都會測——**T47**
拿十二組呼叫與 macOS 逐位元比對。

**在 Linux 上**，下面這段取機器架構對應的靜態 `-musl` 封存，以發布的雜湊值核對，再把執行檔放進 `/usr/local/bin`。
需要 `curl`、`zstd` 與 `sha256sum`（Debian、Ubuntu 上沒有 `zstd` 就 `sudo apt install zstd`）：

```sh
v=0.2.5
name=csv2-$v-linux-$(uname -m)-musl      # uname -m：x86_64 或 aarch64
curl -fLO https://github.com/raliclo/csv2/releases/download/v$v/$name.tar.zst
curl -fLO https://github.com/raliclo/csv2/releases/download/v$v/$name.tar.zst.sha256
sha256sum -c $name.tar.zst.sha256
zstd -dc $name.tar.zst | tar -x
sudo install -m 0755 $name/csv2 /usr/local/bin/csv2
hash -r; csv2 --version
```

`csv2 --version` 應該印出 `csv2 0.2.5 (v0.2.5 / …)`。升級就是換個版本號再做一次，`install` 會在原地取代
舊的執行檔。想留著舊的，先複製一份（`sudo cp -p /usr/local/bin/csv2 /usr/local/bin/csv2.bak`）。

沒有 root 時，改裝進自己的 `bin`，並確認它在 `PATH` 上：

```sh
install -D -m 0755 $name/csv2 ~/.local/bin/csv2
```

裝完後開一個新 shell 執行 `csv2 --version`，不要只跑解開的那一份：算數的是 `PATH` 找到的那一份，而
`PATH` 上排在前面的舊 csv2（另一個 `bin`、Homebrew 裝的）會安靜地勝出。Linux 上也可以用 Homebrew（見下方），
它裝的是同一份 `-musl` 執行檔。

用 Homebrew——這個 repo 就是它自己的 tap，不需要第二個：

```sh
brew tap raliclo/csv2 https://github.com/raliclo/csv2
brew trust raliclo/csv2
brew install raliclo/csv2/csv2
```

**`brew trust` 那一行不是可省的。** Homebrew 6 會拒絕載入一個未受信任的第三方 tap 的 formula，
而那則拒絕出現在 `brew install`，不是 `brew tap`。

用 Scoop：

```powershell
scoop install https://raw.githubusercontent.com/raliclo/csv2/develop/scoop/csv2.json
```

**在 Windows 上，v0.2.1 之後的 release 完全不需要 Swift。** 它把 Swift runtime 與 Foundation 靜態連結進去，
所以 `csv2.exe` 約 53 MB，而不是 0.7 MB。它的封存還在旁邊附上它匯入的 Microsoft VC++ runtime DLL
（`vcruntime140.dll`、`vcruntime140_1.dll`、`msvcp140.dll`），所以在沒有安裝 VC++ 可轉散發套件的 Windows 上也能啟動。
打包腳本會用只含 `C:\Windows\System32` 與 `C:\Windows` 的 `PATH` 執行解開後的副本來確認這件事。
請讓這些 DLL 與 `csv2.exe` 待在同一個目錄，Windows 會先找那裡。原因寫在 `todo/known-defects.md` 的 SR。
簡單說：Swift 從 6.4.1 升到 6.4.2 時刪掉了舊的 runtime，於是升級前開啟的每一個 shell 裡，已安裝的 csv2 都跑不起來。

**v0.2.1 以前（含 v0.2.1）的 release，需要「建置它的那一版」Swift runtime，而封存與 Scoop 都不會替你安裝它。**
（到 2026-11-11 為止，這一段是本節的開頭，講的是每一個 release。上一段的初稿把分界寫成「2026-11-06 以後的
建置」；v0.2.1 在那之後才建置，卻仍是動態連結，因為打 tag 時靜態建置還沒進 develop。）它們的 Windows 封存裡
只有 `csv2.exe`；它從 `PATH` 載入 `swiftCore.dll`、`Foundation.dll` 以及另外十來個 DLL。封存裡沒有 DLL 的，
就是這一類。v0.2.1 是用 **Swift 6.4.2** 建置的，所以請安裝 Swift 6.4.2 的 runtime——也就是
`%LOCALAPPDATA%\Programs\Swift\Runtimes\6.4.2\usr\bin` 這個目錄，由
[swift.org](https://www.swift.org/install/windows/) 的 Swift 6.4.2 安裝程式建立並加進 `PATH`。

版本不同的 runtime 可能跑不起來，而且失敗時什麼都不說。一個用 Swift 6.3.3 建置的 v0.1.3，在只有 6.4.0
的機器上完全沒有輸出，在 `cmd.exe` 下以 `0xC0000139`（找不到進入點）結束，在 bash 與 zsh 下則是
`127`——讀起來像「找不到指令」，而那個檔案明明就在那裡。
如果 `csv2 --version` 什麼都沒印，先檢查這件事：

```bat
where swiftCore.dll
```

它應該指向建置那一版 release 的 Swift 所屬的 `Runtimes\<版本>` 目錄。（到 2026-11-06 為止這裡寫的是
`Runtimes\6.4.1`，與上一段說的版本已經對不上。）完全沒有安裝 Swift 的機器沒有拿這些動態建置測過；請預期它同樣起不來。

差一個修補版號的 runtime 看過能跑——用 6.4.0 建置的 v0.1.4 在 6.4.1 上能跑——差一個次版號則如上所述
跑不起來。其餘都沒量過，因此穩妥的選擇是「建置那一版 release 的 runtime」。

runtime 跟著「那一版 release」走，不是跟著最新的 Swift：v0.1.9 到 v0.2.1 用 6.4.2，v0.1.5 到 v0.1.8 用 6.4.1，v0.1.4 用 6.4.0 建置，v0.1.3 與更早的版本
用 Swift 6.3.3。如果 `csv2 --version` 回報的是 0.1.3，那麼安裝 6.4.x 是錯的解法。

## 從原始碼建置與安裝

需求：Swift 6.3 以上，並將警告視為錯誤（6.3.3 是能通過整套測試的最舊版本）；在 macOS 上需要 macOS 26 以上。建置使用純 Swift 原始檔、Foundation 與
Dispatch，不使用 SwiftPM 或 SwiftNIO。下面的 `-musl` 建置還需要與工具鏈同一版的
Swift Static Linux SDK（以 `swift sdk install` 安裝，附上 swift.org 列出的 checksum）；缺少時建置會停下，
並指名它需要的那一份。

```zsh
./compile_csv2.zsh
./test/test_csv2.zsh
./install.zsh
```

建置腳本會自動辨識 macOS、Linux 與 Windows。POSIX 系統輸出
`release/csv2`，Windows 輸出 `release/csv2.exe`。`install.zsh` 接受：

| 旗標 | |
|---|---|
| `--dry-run` | 說出它會做什麼，不寫入任何東西 |
| `--prefix DIR` | 裝進 `DIR/bin`，不存在時建立 |
| `--dir DIR` | 就裝進 `DIR` 這個目錄，不存在時建立 |
| `--no-rc` | 不寫任何啟動檔——因此之後 `csv2` **不會**能用名字執行 |
| `--uninstall` | 移除那個執行檔，以及它寫下的那個區塊 |

它們可以組合：`--uninstall` 單獨使用時只看預設位置，會在什麼都沒移除的情況下以 0 結束，因此請把它
與你當初安裝時用的那個 `--prefix`／`--dir` 一起給。

**預設是 Homebrew 的 `bin`**——正是下面那一段叫你「經 ssh 的腳本不要用」的那個目錄。`--dry-run` 會印出
它。裝到別處會把先前的執行檔留在磁碟上並替換那個啟動區塊，於是舊的那個還在、只是不再被找到。

**它會寫 `~/.zshenv`**，不存在時建立；而 `--uninstall` 移除的是它自己標記的區塊，不是那個檔案。
rc=0 **不代表** `csv2` 可以用名字執行：在 `--no-rc` 之下明確地不代表——那也正是這支安裝器要去探測、
並把探測結果印出來的理由。

在 macOS 上，如果有「經 ssh 執行的腳本」需要找到它，請裝到 `/usr/local/bin` 而不是 Homebrew
的目錄：一個乾淨的非登入 shell，PATH 裡有 `/usr/local/bin`，而**沒有** `/opt/homebrew/bin`
——後者是 `path_helper` 從 `/etc/zprofile` 加的，那只在登入 shell 執行。install.zsh 會說出
你拿到的是哪一種。

### 靜態的 Linux 建置：`-musl`

```zsh
./compile_csv2.zsh -musl
```

僅限 Linux，且需明確指定。它以 Swift 的 Static Linux SDK 把 csv2 對 musl 完全靜態連結，所以這個執行檔
在該架構的任何 Linux 上都能執行，不需要 Swift runtime，也不挑 glibc 版本。它需要與 `swiftc` 完全相符的
Static Linux SDK；會在 swift_tar 與 multissh 找的那些位置尋找，或以 `SWIFT_STATIC_SDK`（SDK 的
`swift-linux-musl` 目錄）指定。結果若仍指名 program interpreter，建置會拒絕完成。

**預設的 Linux 建置仍是 glibc。** 那是 Linux VM 建置與測試的對象（`compile_csv2_linux.zsh`），`-musl`
在那裡什麼都不改變。`release.zsh` 從執行檔自己的檔頭讀出平台，所以 `-musl` 建置會被打包成
`linux-<arch>-musl`，與 glibc 封存並存，而不是覆蓋它。兩種都會發布，分別是 `linux-<arch>` 與
`linux-<arch>-musl`。

### 發布所有平台

```zsh
./publish_matrix.zsh 0.2.5              # 說出它會做什麼
./publish_matrix.zsh 0.2.5 --publish    # 打 tag、等 CI、下載、./publish.zsh
```

`.github/workflows/release.yml` 建置、測試並打包八個目標，每一個都在它自己平台的 runner 上：x86_64 與
arm64 上的 macOS、Windows，以及 x86_64 與 aarch64 上 glibc 與 `-musl` 兩種 Linux。Linux 上的 Homebrew
指向 `-musl`。`publish_matrix.zsh` 推送 tag、等那次
執行完成、八份封存沒有全部回來就拒絕，然後交給 `publish.zsh`，由它以既有的檢查完成其餘步驟。`--fetch`
在下載後就停止。

**請在自己的機器上用 `publish_matrix.zsh` 發布。** release 以你的 gh 登入建立，GitHub 上顯示的發布者就是你。

只有在不能推送 tag 的地方（Claude Code 的雲端 session 就不能），才手動執行這個 workflow，把 `release_version`
設為 `X.Y.Z`：它在 develop 的頂端打 tag、在 tag 上建置，並在最後一個 job 執行同一支 `publish.zsh`，同時把
Formula/ 與 scoop/ 提交到 develop。不論哪一種方式，release notes 都取自發布之前寫好的
`release-notes/X.Y.Z.md`，而每一套測試結果的那一行由那次執行產生。以這種方式建立的 release 會顯示
「github-actions released this」，所以它只是備用：v0.1.9 是這樣發的，從 v0.2.0 起在使用者自己的機器上發布。

## 格式

輸入副檔名會宣告格式：

| 副檔名 | 標頭 | 規則 |
|---|---:|---|
| `.csv` | 1 列 | RFC 4180；支援引號內逗號與換行 |
| `.csv2` | 2 列 | 英文與繁體中文標頭；引號規則與 `.csv` 相同（RFC 4180）——引號內的逗號與成對的雙引號都可用——**唯一的例外**是「一筆一行」：欄位內的換行以跳脫寫出而不是用引號包住，歸位字元亦然 |
| `.md` | 從表格還原 | Markdown 表格；文件有多張表時使用 `--md-table N` |
| 其他（`.txt`、`.log`…）或沒有副檔名 | 0 列 | 每行一欄；位元組原樣保留。`--json` 稱它為 `"format":"lines"` |

副檔名的比對**不分大小寫**（`DATA.CSV` 是一個 `.csv`），而當一個名字有好幾個副檔名時，**最後一個**
說了算——因此 `--backup` 寫出的 `data.csv.bak` 會被讀成逐行模式，而不是 CSV。`-o` 那個路徑的副檔名
同樣會宣告格式，並會與輸入的標頭列數對照檢查。`.csv2` 搭配 `--headers 0` 會留下 `"format":"csv2"`
與 `"headers":0` 並存。

**沒有副檔名的檔案沒有結構可與之矛盾，因此裡面沒有任何東西是可疑的。** `#`、一個 JSON
物件、一行 XML 宣告、一張 Markdown 表的資料列與它的 `|---|` 分隔列，全都會以自己的位元組
回來——那正是「一份含表格的文件可以逐行編輯」的原因。而一個 `.csv` 或 `.csv2`，若其中有一列分隔列
**而那列是該行唯一的欄位**，**會**被拒絕，因為那裡的副檔名宣告的是另一回事，而一個「只有一欄、
又長得像 Markdown」的檔案，是被冠上錯誤名字的 `-md` 輸出。兩欄檔案裡的 `|---|,2` 是資料、rc=0——
與底下 `#` 那條規則是同一個「恰好一個欄位」的述詞，而那則拒絕自己就說了：
「is a Markdown separator row **and has one field**」。

**空行在那裡也是一筆紀錄**，所以 `-insert N ''` 與 `-append ''` 會放進一個真正的空行——
散文絕大部分是空行，而一份插不進空行的文件不算可以編輯。`.csv` 與 `.csv2` 仍然拒絕 `''`，
因為那裡的副檔名已經說了一筆紀錄有幾欄，而空字串不是其中之一。

輸出的紀錄分隔符一律是 LF，而且 **CRLF 輸入在進來時會被正規化成 LF**——一個在 Windows 上
寫出的檔案讀得正確，出去時帶的是 LF 結尾，那是對**位元組**的改動，不只是對「新增內容」的改動。
`-debug` 會說出這件事（`input contained CRLF line endings; normalised to LF`）；正常路徑上不印
任何東西。加引號 CSV 欄位內的 CR 與其他位元組都是資料，會被保留。UTF-8 BOM 會被移除；
UTF-16 輸入會拒絕並提供轉換指令。

選取輸出預設不含標頭，給 `-t` 才會包含。把沒有標頭的資料列寫到
`.csv` 或 `.csv2` 路徑會被拒絕，因為副檔名會錯誤描述檔案。csv2 不會靜默
把單標頭格式與雙標頭格式互相轉換。

## 讀取與選取

```sh
csv2 -r -i data.csv
csv2 -head 10 -t -i data.csv2
csv2 -tail 5 -i data.csv
csv2 -mid 20,30 -i data.csv
csv2 -contains MIT -i data.csv
csv2 -contains MIT --filter -t -o matches.csv -i data.csv
```

`-contains --json` 會在兩行 metadata 之間，為**每一個命中的儲存格**輸出一個物件。在一個三筆紀錄的
檔案上：

```text
$ csv2 -contains busybox --json -i test/fixtures/TARGET_PACKAGES.csv
{"meta":{"format":"csv","headers":1,"fields":7,"header":["pkg_name",…]}}
{"record":1,"field":1,"header_en":"pkg_name","value":"busybox","line":2}
…此處省略另外四行命中，值也已截短…
{"meta":{"records":21,"matched":3}}
```

那些 `…` 是**這一頁的**，不是程式印的：共有五個儲存格命中，分佈在三筆紀錄裡。

**那個紀錄形狀與 `-r --json` 用的不是同一個。** 一個命中的儲存格帶的是 `record`、`field`、
`header_en`（`.csv2` 還有 `header_zh`）、`value` 與 `line`，而且**完全沒有 `fields` 物件**——因此一個
對著 `.fields` 寫成的腳本，會在每一行拿到 `undefined`。在 `-A`／`-B`／`-C` 之下形狀又變回整筆紀錄
（有 `fields` 物件），並多出 `"match": true|false`——那是以程式分辨「命中」與「它的上下文」的唯一方法。

結尾的 `records` 是「紀錄編號走到了哪裡」，而 `matched` 數的是命中的**紀錄**——三筆紀錄裡的五個
儲存格會回報 `matched:3`，因此它**不是**上面那些命中行的行數。

讀取選項：

```text
-r                 讀取紀錄（預設）
-contains S        回報命中的儲存格：record:field TAB 欄名 TAB 值
--filter           搭配 -contains 時輸出命中的紀錄
--include-headers  搜尋標頭列
--normalize       **兩邊**都以 NFC 比對；可能讓命中變少，見下
--regex            S 是正規表示式，在每一格內比對
-A N -B N -C N     命中前後的紀錄上下文
-head N -tail N    前 N 筆／後 N 筆紀錄；N 至少要是 1
-mid a,b           包含兩端的紀錄範圍；任一端可省略
-t                 輸出標頭列
-rownum            在最前面加入紀錄號欄位
--physical         在位址中加入來源行號；不可與 --json 併用
--a1               在位址中加入試算表 A1 表示法
-get r:c           輸出一個儲存格的值
-count             輸出這個檔案有幾筆資料紀錄
```

`-count` 輸出一行：資料紀錄的筆數。它**數**它們，但不檢查每一筆是否符合這個檔案的欄寬，因此它可以
對一個 `-r` 會拒絕的檔案自信地作答——20000 筆中第 15000 筆欄數不齊時，它仍以 rc=0 給出 `20000`。
它**會**檢查引號是否封閉，因此一個斷在引號中間的檔案會被拒絕。檔案旁有可用的 `.index` sidecar 時是 O(1)，否則是 O(n)，
而兩種情況都**不會**寫出 sidecar。只有標頭列的檔案數出 0，那不是錯誤。`--json` 的 meta 裡刻意
**沒有** `total`：那個數字只有在索引存在時才知道，因此那個欄位會時有時無，而讀不到它的呼叫端
分不出「空檔案」與「這次執行沒有索引」。

**`-o` 必須指向一個一般檔案。** `-o /dev/null` 會被拒絕，而那則拒絕說出了原因：`-o` 會在目的地旁邊
寫一個暫存檔再改名，而一個裝置節點做不到這件事。要丟棄輸出，請改用 `-so` 重導。

**`-count` 不接受同伴，並且會逐一指名地拒絕它們。** 這裡的「同伴」，指的是任何會改變**產出什麼**的
東西——一個動詞、一種輸出形狀、一個目的地、一次搜尋。只改變「同一個計數怎麼得到或怎麼回報」的旗標
——`--no-index`、`--headers`、`-debug`——不是同伴，仍然可用。 它是一次「整個檔案」的計數，除此之外什麼都
不做，因此把它與一個動詞、一種輸出形狀或一個目的地併用都會被拒絕：那則拒絕恰好列出**被打出的**
那些旗標。所以 `-contains ZZZ -count` 是一個錯誤，而不是整個檔案的筆數。

**`-mid a,b` 的 `a` 在最後一筆之後是錯誤**，而訊息會說出總筆數。`b` 在最後一筆之後則不是：一個
起點在檔案內、卻要得比現有的多的視窗，有一個明確的答案——現有的這些。這個不對稱存在，是因為空
輸出與「這幾列真的是空的」分不出來——那正是 `-get` 越界一直都是錯誤的同一個理由。

紀錄號計算資料紀錄，不是實體行。

**標頭位址是 csv2 會「印出來」的東西，絕不是你可以「寫進去」的東西。** 定位報告為 `.csv` 的標頭印
`0`、為 `.csv2` 的兩列印 `0a`／`0b`——而**沒有任何動詞收它**。`-get 0:1`、`--search-cell 0a:1` 與
`--search-row 0` 全部會被拒絕。要搜尋標頭列，請用 `--include-headers`。

`-contains` 預設搜尋所有欄位；使用 `--search-cell R:C`、
`--search-row R` 或 `--search-column C`，即可限定只搜尋一格、一筆或一欄。
這些範圍選項**彼此**互斥，且必須搭配 `-contains`；它們**各自**都能與 `--filter`、`-A`／`-B`／`-C`、`-rownum` 與 `--json` 配對——但那四個**彼此之間**
並非都相容：`-rownum --json` 會被拒絕，而 `-rownum` 用在定位報告上會被接受並忽略。在 `.csv2` 上，欄名必須來自**英文**那一列標頭。

`--filter`、`-A`／`-B`／`-C`、`--normalize` 與 `--regex` 同樣需要 `-contains`，少了它們會這樣說。
**一次沒有命中的搜尋仍然以 0 結束**，因此 `if csv2 -contains X …; then` 在每一個檔案上都成立
——那與 `grep` 的行為不同。

定位報告的格式是 `record:field`、TAB、欄名、TAB、值。值裡面的 TAB 會寫成 `\t`、換行寫成 `\n`、
反斜線寫成 `\\`，因此一行永遠只描述一個儲存格，而那個分隔符不可能出現在儲存格內部。
`--a1` 會把試算表的格號加進位址：`2:2 [B3]`。它的**列號**是「標頭列數 ＋ 紀錄號」——**不是實體行號**
——因此一個含有引號內換行的值，會讓兩者分開。它需要 `-contains`，並且與 `--filter`、`-md`、`--json`
併用會被拒絕。A1 只會被**印出來**、絕不會被接受：`-get C3` 會像標頭位址一樣被拒絕。

`-rownum` 是在**紀錄**前面加上一欄紀錄號。在定位報告上它是**惰性的**——會被接受、然後被忽略——因為
那份報告的位址本來就帶著紀錄號，而 `-rownum` 只作用在輸出側：它**絕不可以**改變一個位址的意義。
在 `--json` 底下它則會被**拒絕**，因為在那裡它不只是惰性的：`--json` 是替欄位命名而不是編號，
那一欄無處可去。

那份報告的欄名欄位跟隨 `--en`／`--zh`，預設是英文——即使那個命中的值來自 `.csv2` 的中文標頭列。

`-A`／`-B`／`-C` 不是「加在那份報告上」——它們**取代**它，改為輸出整筆紀錄，並在**不相鄰**的群組之間
放一行 `--`。重疊的群組會合併成一個，而且沒有分隔線。

`--normalize` 會在比對之前把**搜尋字串與儲存的文字兩邊**都正規化成 NFC，而它可能讓一個命中
**消失**：在一個存著 `Jos` 後接結合用尖音符的檔案裡，`-contains Jos` 命中原始位元組，而在 NFC 之後
不命中——因為把那個重音組合起來之後，`s` 被換成了 `ś`。它從不改變被儲存的東西。

**`--regex` 讓 `S` 成為正規表示式**（ICU 語法，依 `NSRegularExpression` 的讀法，每個平台相同）。樣式在
一格裡任何位置比對成功，那一格就命中；`^` 與 `$` 是那一格自己的兩端，不是引號儲存格裡的各行。子字串做不到的
兩種搜尋因此有了：

```sh
csv2 -contains '^MIT$' --regex --search-column license -i f.csv   # 整格就是 MIT
csv2 -contains '(?i)mit' --regex -i f.csv                          # 不分大小寫
csv2 -contains 'status=500|ERROR' --regex -i app.log                # 兩者之一
```

`-contains` 的其他一切不變：報告、`--filter`、`-A`／`-B`／`-C`、`--search-*` 範圍、`--json` 與平行路徑。
不加 `--regex` 時同一段文字是字面子字串，所以 `-contains 'a|b'` 找的就是那三個字元。不合法的樣式在讀取任何
輸入之前就是用法錯誤。不是 UTF-8 的儲存格會被拒絕，並指名它的紀錄與欄位：樣式比對的是文字，以 U+FFFD 解碼
等於拿檔案裡不存在的位元組決定命中；請不加 `--regex` 搜尋，或用 `-get` 讀它。`--regex` 搭配 `--normalize`
會被拒絕：NFC 會把樣式本身當成文字改寫，請把樣式寫成兩種形式都能比對。
有些樣式在 ICU 裡永遠跑不完（套在錨點上的惰性量詞，例如 `x?^*?a`），或耗時呈指數成長（`(a+)+b`）；一格超過
5 秒就以 rc=1 結束這次執行，並指名紀錄與欄位，絕不當成沒命中。一格開頭的 U+FEFF 是資料，和其他字元一樣被比對與
印出；只有檔案自己的 BOM 會被剝除。
欄名不可包含 `:`，因為該字元保留給 `r:c` 定址語法。`:hash`、`:hmac:` 與 `:enc:`
後綴是 csv2 保留的保護標記，不是使用者定義的欄名。

## 輸出格式與串流

```sh
csv2 -r --json -i data.csv2
csv2 -r --json --json-ascii -i data.csv2
csv2 -r -t -md --pretty -i data.csv2
csv2 -r -si --headers 1 -so < data.csv
```

`--json` 輸出 JSON Lines；第一行與最後一行是 metadata，中間才是紀錄。
第一行 metadata 會帶 `header`——欄名，依**檔案自己的順序**；`.csv2` 還會帶 `header_zh`，
也就是第二列標頭在相同的位置上。因此消費端可以使用任一列標頭，**而且知道欄位的順序**——
那是一個 `fields` 物件的鍵給不了的東西。只要那個檔案**有**標頭列，`header` 就一定在——
因此沒有標頭列的 `.lines` 檔**完全不帶 `header` 這個鍵**，而不是帶一個空陣列；從那裡讀
欄序的腳本必須預期這件事。若要在**不讀紀錄**的情況下取得欄序，只取第一行即可：
`csv2 -head 1 --json -i f.csv | head -1`。沒有「只回傳標頭」的動詞。沒有標頭列時，`fields` 物件
以「位置的十進位字串」為鍵——`{"1":"one"}`——因此一個依**欄名**寫成的腳本在那裡拿到的是數字，
而不是一個錯誤。

meta 行的 `fields` 是**標頭的寬度**：三欄的 CSV 是 3，而**只要沒有標頭列就是 0**——`.lines` 檔，
或任何以 `--headers 0` 讀的檔案。`0` **不表示**寬度不固定：一個以 `--headers 0` 讀的 `.csv` 仍然把
它釘在第 1 筆，仍然會拒絕欄數不齊的檔案。只有在它非零時，才用它來決定列的大小。

`--json-ascii` 會跳脫非 ASCII 字元，**而那是一個「分行」的保證，不是外觀選項。** 純 `--json` 會把
U+0085、U+2028 與 U+2029 以原始位元組輸出。那是合法的 JSON、也是合法的 JSON Lines——紀錄分隔符是
`\n`，`jq` 與 `while IFS= read -r` 都不受影響——但一個依 **Unicode 行邊界**分行的消費端（Python 的
`str.splitlines()` 就是這樣做的）會在字串中間看到一個換行，拿到無法解析的碎片。`--json-ascii` 把
三者都跳脫掉，而且不花任何代價。

`-md` 與 `--json` **互斥**，而且會明講；沒有任何一次執行能同時輸出兩者。

**`meta.format` 的值是 `csv`、`csv2` 或 `lines`，而一張 Markdown 表回報的是 `csv`。** 一個 `.md`
輸入會在任何讀取者看到它之前先被轉換成 CSV，因此消費端**無法**用這個欄位分辨 Markdown 表與 CSV；
需要知道時請看路徑。

**`meta.records` 是「紀錄編號走到哪裡」，而它對除了 `-head` 與 `-mid a,b` 以外的每一個動詞都等於
檔案總筆數**——那兩個動詞會讓讀取者提早停下。它不是筆數，而且刻意沒有 `total`，見 `-count`。

**一次零筆紀錄的讀取，是兩行 metadata、中間什麼都沒有。** 一個只有標頭的 `.csv`，或一個以 `.lines`
讀取的空檔案，產生的正是那個。一個切「第 2 行到第 n-1 行」的消費端——那正是上面那個說法所**邀請**的
寫法——在這種檔案上會選到結尾那行 metadata 並在它上面失敗。請改用**結構**來選：紀錄行就是那個
**沒有** `meta` 鍵的行。

**`-t` 在 `--json` 底下會被接受但沒有效果**：標頭已經在 meta 那一行裡，它沒有東西可以加。它是被
忽略而不是被拒絕，這與 `-rownum` 不同——後者會需要憑空造一個鍵出來。

**在 `--filter` 之下，`--json` 輸出的是紀錄形狀**——`record`、`line`、`fields`——與 `-r` 相同，沒有
任何欄位指出是哪一格命中。那件事屬於定位報告。

**`--include-headers` 會多出第六個鍵與兩個 0。** 標頭列上的命中會輸出 `record: 0`、多一個值為 `"0"`
（`.csv2` 則是 `"0a"`／`"0b"`）的 `header_row`，而且**不會**讓 `matched` 加一——`matched` 數的是資料
紀錄。因此一支以 `matched > 0` 當閘門的腳本，會在串流裡明明有一行命中時回報「沒有命中」；而把
`.record` 餵回 `-get` 會被拒絕，因為沒有任何動詞接受標頭位址。

**一個提早停止的消費者拿到的是 141，不是 1——前提是輸出大到會塞住。** `csv2 -r --json -i big.csv |
head -1` 會讓 csv2 被 SIGPIPE 殺死，而 stderr 是空的，與「失敗」可以區分（後者是 1 加上一個錯誤
物件）。而在一個小到「整份輸出塞得進管線緩衝區」的檔案上，csv2 會在 `head` 關閉之前就跑完，狀態是 0。
因此請把 0 與 141 都當成「消費者提早停止」、把 1 當成失敗；**不要**把 141 當成必然。

**在 `--json` 之下，一次被截斷的執行是可以用結構偵測出來的**，這與「錯誤」那一節描述的 CSV 輸出不同。
一個在中途發現的錯誤，會在 stdout 上留下**已經寫出去的**那些紀錄行，而**沒有結尾那行 metadata**。
要求那一行存在，是一個消費端能做的最便宜的完整性檢查；而且不論有沒有紀錄行流出去，它都成立：在小
檔案上，錯誤會在緩衝區沖出之前就被發現，於是 stdout 是空的——那同樣沒有結尾那行 metadata，同一個
檢查照樣接得住。

`-md` 輸出 Markdown，必須搭配 `-t`。`--md-style` 選擇排版，而這三個名字**只關於 padding**
——沒有任何一個會改動值：

| `--md-style` | 作用 |
|---|---|
| `preserve`（預設） | 保留**每一列你沒有動過的**原始間距。**在 CSV 輸入上沒有「原始間距」可保留，因此它的行為與 `compact` 完全相同**——如果你是要把一個 CSV 渲染進一份給人閱讀的文件，請指定 `pretty`。你編輯過的那些列會以精簡形式重新輸出，所以它的意思是「保留你沒碰的列」，不是「保留原始排版」 |
| `compact` | `\|zstd\|1.5.6\|BSD\|`——任何地方都沒有 padding |
| `pretty` | 把整張表的每一欄重新對齊到共同寬度 |

因此就地編輯一份文件時，`preserve` 給出最小的 diff，而那正是它是預設值的原因。在 CSV 輸入上，
那裡沒有「原始間距」可以保留，它的行為等同 `compact`。

**`--pretty` 就是 `--md-style pretty`**——同一個設定的兩種寫法，輸出逐位元相同，共用同一個上限。
兩者以**不同的值**同時給出時會被**拒絕**，而不是替你決定。
兩者都需要 `-md`，少了它會被拒絕。

對齊依的是**顯示寬度**，逐欄計算：每一欄的寬度是「它的標頭與它的儲存格之中最寬的那個」，兩側各加
一個空格。寬度量在**已跳脫**的文字上，單位是 grapheme cluster——一個 CJK 字元算 2、一個結合字元算 0，
而一個 ZWJ emoji 序列算**一個** cluster：那在「會把該序列算繪成一個字形」的終端機上是對的，在不會的
終端機上會窄兩欄。`.csv2` 量的是那個以 `<br>` 接起來的標頭字面值。

「為了對齊而必須持有整張表」正是 `CSV2_PRETTY_MAX_BYTES` 所限制的東西。超過它時，該次執行以 1 結束、
stdout 空白，訊息會指名兩個逃生口。**那個上限數的是「資料儲存格」已跳脫的位元組**，而
`CSV2_MD_MAX_BYTES` 數的是**輸入檔的原始位元組**。它們在下面那張表裡都寫成「16 MiB」，而它們量的
不是同一樣東西。

以 `--md-table N` 從一份文件中選出一張表時，每一筆 `--json` 紀錄上的 `line` 就是**文件裡**的
行號——與你的編輯器顯示的同一個數字——而 `--physical` 的 `@L` 也是同一個數字。一筆位於文件第 27 行
的紀錄就回報 27，無論那張表位於檔案多下面。不需要另外加上表格的偏移量。

`--physical` 不能與 `--json` 併用：它加的是「定位報告」裡的位址，而 `--json` 不產生定位報告。
請直接用 `--json` 自己的 `line`。

**印出來的位址可以貼回去，而且它的裝飾會被驗證。** `-get 2:1@L5` 與 `-get '2:1 [A3]'` 都指向
`-get 2:1` 的那一格；兩個旗標一起印出來的 `2:1@L5 [A3]` 也一樣。那段裝飾不會被忽略：它是一個
**關於「位址被印出來時那個檔案」的宣稱**，而當它不再成立時 csv2 會拒絕——

    csv2：-get：@L9 說第 2 筆從實體第 9 行開始，而在這個檔案裡它從第 5 行開始；
    這個檔案在那個位址被印出來之後變過了

**那個拒絕正是重點。** 一個你昨天存下來的位址，今天仍然指著「第 2 筆」，但第 2 筆可能已經是
另一筆紀錄了；一個帶著「它預期會找到什麼」的位址，可以說出這件事，而不是去改錯一列。`@L` 宣稱
的是**實體行**，`[A3]` 宣稱的是**試算表列**與欄——兩者只在「紀錄跨行」時不同，而且各自獨立
檢查。

一個關於實體行的宣稱，會讓那一次呼叫停用索引 seek，因為 seek 到一個位元組位移會跳過換行而不去
數它。代價是一次掃描，而且只發生在帶裝飾的那一次呼叫上。

人類可讀的輸出可用 `--en` 或 `--zh` 選擇標頭語言。`--version`／`-V` 會印出
建置版本；`--help`／`-h` 會印出完整選項清單。

`-si` 從 stdin 讀取，`-so` 寫到 stdout；兩者都不會把整個輸入載入記憶體。
使用 stdin 時必須給 `--headers`，因為 stdin 沒有可以用來宣告格式的副檔名。

對**讀取**而言，`-so` 是預設值，給了它不會改變任何東西。對一次經由管線的**編輯**，它變成兩個
目的地之一，而其中一個是**必要的**——`-o FILE` 或 `-so`；`--in-place` 在那裡不可用，因為沒有一個
具名的檔案可以寫回去：

```sh
csv2 -update 1:1 'X' -si --headers 1 -so < data.csv
```

`-count` 也能讀 stdin，和其他讀取一樣要給 `-si --headers N`；管線旁邊沒有索引，所以一律掃描。
`--in-place` 會拒絕 stdin，並指名 `-i FILE`：沒有檔案可以寫回。

從管線讀取**永遠是單執行緒**的，因此無論門檻允許什麼，`-contains` 在那裡都不會走平行路徑；而
`-debug` 會回報 `file_bytes=0`——那讓「索引」那一節描述的「`read_bytes` 對上 `file_bytes`」比較，
在管線上失去意義。

**`--headers 0` 會把輸入逐行讀** —— 每行一個欄位，位元組原樣。那是「沒有 `.csv`／`.csv2`
副檔名的檔案」本來就有的格式，而 stdin 與散文 `.md` 就是用它來要求這個格式。一個會宣告的副檔名
拒絕的是**不一致**：
`.csv2` 搭配 `--headers 1`、`.csv` 搭配 `--headers 2`，兩者都是錯誤；而一個**與副檔名一致**的
`--headers` 會被接受，且什麼也不做。

**`--headers 0` 在每一種副檔名上都會被接受**，而它接下來的意思**取決於副檔名**——這一段值得讀兩次：

| 輸入 | `--headers 0` 的結果 |
|---|---|
| 沒有副檔名，或 `.txt`、`.log`… | 每行一個欄位、位元組原樣——逐行模式 |
| `.md` | 同上：散文，可以當成散文編輯並寫回去 |
| `.csv`、`.csv2` | 無標頭的 CSV——**仍然依逗號切割**，欄數由第 1 筆釘住 |
| stdin | 逐行模式；那裡必須給 `--headers`，因為沒有副檔名 |

所以在 `.csv` 上它只是拿掉那一列標頭，其餘不變。以那種方式讀一個欄數不齊的檔案仍然會被拒絕，
而訊息指名的是**第 1 筆**，不是一列並不存在的標頭。

以這種方式讀的 `.md` 是散文，可以當成散文編輯並寫回去——給那些「裡面**含有**一張表」而不是
「本身就是一張表」的文件用。

**以 `--headers 0` 讀進來的輸入，不能寫到 `.csv` 或 `.csv2`。** 它沒有標頭列，而 `-o` 的副檔名宣告了
一列或兩列；csv2 不會替你發明標頭，也不會丟掉它們。如果輸入其實帶著標頭列——例如經 stdin 送進來的
`.csv2`——就用 `--headers` 說明有幾列，並加上 `-t` 把它們寫出：

```sh
# 拒絕，rc=1，不建立檔案：逐行模式沒有標頭列，而 .csv2 宣告兩列
csv2 -r -si --headers 0 -o out.csv2 < in.csv2
# 逐位元組相同的複本：stdin 帶著兩列標頭，-t 把它們寫出
csv2 -r -t -si --headers 2 -o out.csv2 < in.csv2 && cmp in.csv2 out.csv2
# 從檔案讀時，副檔名已經宣告了標頭列數
csv2 -r -t -i in.csv2 -o out.csv2 && cmp in.csv2 out.csv2
```

這些指令要用 `&&` 串接，不要用 `;` 或換行：被拒絕的寫入會讓目的檔維持原狀，而接在後面的步驟
（`git add`、`git commit`）就會對著舊檔案執行。

## 錯誤

錯誤會寫到 stderr，先是英文行、再是繁體中文行——**永遠恰好兩行**，或在 `--json` 之下恰好一個
JSON 物件。**每一次失敗都以 1 結束。**

**當錯誤是在讀到檔案中途才發現時，stdout 並不是空的，你必須檢查退出碼。** csv2 是串流的，而一個
會串流的工具，不可能同時保證「在它停下來之前沒有任何東西到達 stdout」：一個 537 KB、第 20001 筆
有問題的檔案，寫出了 19126 筆好的紀錄然後失敗，而**那份被截斷的輸出讀回來是一個完好的 CSV，
19125 筆，沒有任何標記**。`csv2 -r -i data.csv > out.csv` 而不檢查 `$?`，就是「安靜地得到一個變短的
檔案」的方法。

**csv2 會停在第一個錯誤。** 一個有兩處壞紀錄的檔案，只會回報第一處，對第二處隻字不提，因此清理一份
同事給的檔案，是「一個錯誤一趟」。沒有一個「一次列出全部」的模式：要回報第二個錯誤，就得先決定第一個
錯誤**是什麼意思**，而在那裡猜錯，正是一個修復工具弄壞檔案的方式。請預期要反覆幾次。

在**開始讀取之前**就發現的錯誤——不能併用的旗標、找不到的檔案、副檔名衝突——確實會讓 stdout 保持
空白，而那是其中的大多數。

在 `--json` 之下，一次拒絕是 stderr 上的一個物件，帶有 `code`、`message` 與 `message_zh`。
**這組 code 不是封閉的——請給你的消費端一個 default 分支。** 以下是已觀察到的：

| `code` | 由什麼引發 |
|---|---|
| `not-found` | 輸入、輸出或金鑰檔開不起來 |
| `unknown-flag` | 這個版本不認得的旗標 |
| `ambiguous-match` | 兩欄同名，因此一個位址解析不出來 |
| `invalid-input` | 一個檔案無法滿足的值或位址，以及**部分**旗標衝突 |
| `conflicting-options` | **其餘的**旗標衝突 |

後兩者的分法跟隨的是「那個檢查寫在哪裡」，而不是一條你推論得出來的規則——`--physical --json` 回報
`invalid-input`，而 `-md --json` 回報 `conflicting-options`，兩者都是旗標衝突。請以退出碼分支，
或把這兩個 code 當成同一類。

`-get` 同樣拒絕 `--json`，而那個拒絕會**取代**你原本會拿到的錯誤——因此 `-get --json` 之下一個越界
的紀錄號，回報出來的是旗標衝突而不是那個範圍。

**一次失敗的編輯，會讓輸入逐位元不變。** `--in-place` 寫的是一個私有的暫存檔再 rename，因此不存在
「輸入寫到一半」的狀態；`-append --in-place` 是有記載的例外，它直接追加。

```text
csv2: vs-sqlite.csv2 declares 2 header row(s) by its suffix, but --headers says 1. The suffix declares the format; --headers is for input with no suffix to declare it. Drop --headers to read the file as it is. Renaming it instead makes the suffix agree with --headers, which is NOT the same thing: a header row then becomes data record 1, at rc=0, and nothing afterwards can tell it was one
csv2：vs-sqlite.csv2 的副檔名宣告了 2 列標頭，但 --headers 說 1 列。副檔名宣告格式，--headers 是給「沒有副檔名可宣告」的輸入用的。請拿掉 --headers，照這個檔案原本的樣子讀它。改檔名是讓副檔名去遷就 --headers，那不是同一件事：一列標頭會因此變成第 1 筆資料，rc=0，而事後沒有任何東西看得出它曾經是標頭
```

**`#` 開頭的一行是資料，不是註解。** CSV 沒有註解語法，而一個叫 `#id` 的欄位是合法的，
因此跳過這樣的一行就等於去猜哪些行是資料。**觸發條件是欄數，而 `#` 只是選擇了訊息。** 一行在檔案的
任何位置、只要**恰好只有一個欄位**，就會以「指名那個 `#`」的方式被拒絕，而不是以欄數——因為對那一行
來說，欄數離原因有兩步之遙；出現在**中段**的 `#` 也會拿到那則訊息，並指名紀錄與行號。而一個欄數與
檔案相符的 `#` 行是**資料**：`#comment,x` 在兩欄檔案裡是紀錄內容、rc=0；`#x,y,z` 在兩欄檔案裡是普通
的欄數錯誤，從頭到尾不會提到 `#`。以 `#` 開頭的**標頭**是合法欄名——那正是上面兩句所說的「`#id`
是合法的」。

**要在不動那個檔案的前提下把它當成一行行來讀，用管線送進來**：`csv2 -si --headers 0 < FILE`。
以「沒有 `.csv`／`.csv2` 副檔名」的名字讀取效果相同；移除那一行則會讓它成為一份 CSV。注意：
在**有**那兩種副檔名的檔案上，`--headers 0` 的意思是「沒有標頭列的 CSV」而不是逐行——副檔名
已經宣告了逗號分隔。

## 編輯

```sh
csv2 -update 12:3 'new value' -i data.csv --in-place
csv2 -update-where 'pending' 'done' -i data.csv --in-place
csv2 -update 12:3 --value-file value.bin -i data.csv --in-place
csv2 -insert 4 'a,b,c' -i data.csv --in-place
csv2 -append 'a,b,c' -i data.csv --in-place
csv2 -delete 4 -i data.csv --in-place
csv2 -delete -cell 4:3 -i data.csv --in-place
csv2 -delete -col 3 -i data.csv --in-place
csv2 -add-column 3 'note,備註' 'todo' -i data.csv2 --in-place
```

支援的編輯動詞是 `-insert`、`-append`、`-delete`、`-update`、`-add-column`，以及依內容定位的
`-update-where`。**一次執行可以給好幾個動詞。**

所有**紀錄號**都以原始輸入為準，而每一次編輯都在同一次通過中套用——因此
`-insert 2 'NEW' -delete 4` 刪掉的是「插入**之前**排第 4 的那一筆」，不是插入之後排第 4 的那一筆。

**`-delete a,b` 刪掉的是一個包含兩端的「範圍」**，讀法與 `-mid a,b` 相同。要刪掉**不相鄰**的紀錄，
請重複那個旗標：

```sh
csv2 -delete 2,4 -i data.csv --in-place         # 刪掉 2、3 和 4
csv2 -delete 2 -delete 4 -i data.csv --in-place # 刪掉 2 和 4，保留 3
```

兩種寫法都以 0 結束、都不印任何東西，因此選錯的那一種會讓你少掉一筆紀錄，而沒有任何跡象顯示
發生過非預期的事。

`-insert N` 會讓新紀錄**成為**第 N 筆；原本在第 N 筆的那一筆與其後全部往後移。它不能定址到
「最後一筆的下一個」——那請用 `-append`。

`-delete -cell` 會清空欄位，
不改變欄數；`-delete -col` 會從每筆紀錄及每列標頭移除欄位。`-add-column N NAME VALUE` 會讓新欄位**成為**第 N 欄——原本在第 N 欄的那一欄與其後全部右移——並把
VALUE 寫進每一筆既有紀錄的那一格。在 `.csv` 上 NAME 是一個標題；在 `.csv2` 上它是兩個、以逗號分隔，
而省略繁中的那一半會留下空白標頭並發出警告。NAME **一律**以逗號切開，因此一個含逗號的標題無法表達。

**N 可以是「最後一欄的下一個」，而那會附加。** 在一個兩欄的檔案上 `-add-column 3` 是合法的，會把新欄
放在最後；`-add-column 4` 會被拒絕，而那則拒絕說出了規則——「this file has 2 columns, so the highest
position is 3, which appends」。**這與 `-insert` 相反**：`-insert` 拒絕「最後一筆的下一個」並要人改用
`-append`，因此從旁邊那個動詞推論出來的結果，恰好是反的。

**同一個 N 上的兩個 `-insert`，依它們被給出的順序解析**，所以 `-insert 1 A -insert 1 B` 會讓 A 在前、
B 在後。沒有東西被丟掉、也沒有東西被拒絕；一支由片段組出命令列的腳本，得到的是一個有定義的答案，
而不是一個意外。

`-delete -col` 可以重複，在一次執行裡移除好幾欄。

`-delete -col` 與 `-add-column` 都不能與 `-insert` 或 `-append` 併用：字面的 ROW 必須符合舊形狀或新形狀
其中之一，而沒有任何東西說明是哪一個。請分成兩道指令執行。

**任何接受欄號的地方都可以改用欄「名」定址**——`-update 1:license`、`-delete -cell 1:license`、
`-delete -col license`。名字與號碼都指向「**輸入裡**」的那一欄，因此一個位址在同一次執行裡與
`-delete -col` 或 `-add-column` 併用時仍然正確。

`--in-place` 透過私有暫存檔與 rename 寫回，`-append` 除外：它使用追加快路徑。
`-append` 寫入前會驗證輸入，只寫入新增的位元組，但仍會讀取既有檔案來驗證它——**整個**檔案，不只是最後一筆：對一個「8000 筆中第 5000 筆有錯」的檔案追加，會被拒絕並指名第 5000 筆。平行追加可保證完整寫入，但不支援一般平行編輯。

`-append --in-place` 不使用暫存檔，也不會 rename 結果；它會開啟既有檔案並直接追加。
如果程序在寫入開始後被訊號中斷，檔案可能留下部分紀錄。一般就地編輯所提供的「失敗時
原檔完整保留」保證，不適用於這條只追加的快路徑。

`--truncate-partial` 丟棄結尾不完整的紀錄——而那指的是**一件特定的事**：這個檔案結束在一個
**沒有被關閉的引號裡面**。一個「最後一行欄位太少」的檔案是**另一種**錯誤，它會被拒絕、不會被截斷。
它在**一般讀取**上也有效，不只在重寫時——而那正是一個手上拿著破損檔案的人想要的；它與 `-append`
併用會被拒絕，因為追加無法移除既有位元組。當它真的丟棄時，會在 **rc=0** 之下於 stderr 說出來：

```text
csv2: --truncate-partial discarded 12 bytes: an unterminated record beginning at byte 4
```

**一次成功的執行，stderr 並不一定是空的。** 警告是一行、只有英文、不改變退出碼；`-add-column`
少了繁中標題時也會發出一則。以上就是全部。

`-update-where OLD VALUE` 要求資料區中恰好有一個儲存格的完整內容等於 `OLD`。
零個命中、多個命中，或重複指定而命中同一格，都會在寫出任何內容前被拒絕。
這是整格更新，不是子字串取代。

`--value-file PATH` 與 `--value-stdin` 會把 `-update` 的值當成原始位元組讀取，包括結尾換行與空白。

**它們存在的理由是：一個命令列參數帶不了每一種位元組。** 一個參數是 NUL 結尾的字串，因此一個含有
NUL 的值會**在 csv2 看到它之前**就被切掉——靜默地、rc=0——而一個不是合法 UTF-8 的字面值則會直接被
拒絕。這兩個限制都不適用於這兩個旗標，而那正是要用它們的全部理由：

```sh
printf 'before\0after' > value.bin
csv2 -update 1:3 --value-file value.bin -i data.csv --in-place
printf 'from a pipe' | csv2 -update 1:3 --value-stdin -i data.csv --in-place
```

在這兩個旗標之下，`-update` **只收位址**——那個放值的位置消失了。它們必須恰好搭配一個 `-update`
（`-update-where` 不算），不可重複，彼此互斥，也不可與字面值或 `-si` 併用。`--value-file -` **不是**
stdin，它是一個名字叫 `-` 的檔案。一個空的**一般**檔案會被接受並把那一格清空（rc=0）；而一個目錄、
一個像 `/dev/null` 的裝置、以及一個不存在的路徑，都會被拒絕，並指名路徑與理由。

**在 lines 檔裡，一個值就是一行。** `.lines` 的一筆紀錄是一行，所以含換行的值放不進一格，`-update`
會拒絕它，`--value-file` 也一樣。用 `echo` 或編輯器寫出的值檔通常以換行結尾；請改用 `printf '%s'` 寫。
要把一行換成好幾行，就在同一次呼叫裡：第一行用 `-update`，其餘每一行用 `-insert`。每個位置都指向原始檔，
所以其餘幾行都插在原本的下一行之前：

```sh
# 第 2 行變成三行（中間那行是空的）
csv2 -update 2:1 '  String s = "a, b";' -insert 3 '' -insert 3 '  foo(1, "x");' \
    -i Example.txt --in-place
```

逗號、引號與空行都照原樣保留。要換的是最後一行時，其餘幾行用 `-append` 加上，因為 `-insert` 不能指到
結尾之後。`.csv` 不需要這些：含換行的值會加上引號，留在同一格裡。

`--in-place` 可以與 `--value-stdin` 併用——這一頁別處那條「拒絕 stdin」講的是 `-si`（**輸入**），
不是「值從哪裡來」。

**怎麼把位元組讀回來。** `-get r:c` 會寫出被儲存的位元組，加上**恰好一個** LF 結尾，因此往返檢查是
`cmp <(csv2 -get 1:3 -i f.csv) <(cat value.bin; printf '\n')`。定位報告印不出非 UTF-8 的位元組，
會把那樣的儲存格呈現為 `<non-UTF-8: 58 ff 59>`；而 `--json` 會以 `invalid-input` **拒絕整個檔案**，
不會拿 U+FFFD 去替換。`-md` 也同樣拒絕，因為 Markdown 是 UTF-8 文字。因此一個存著任意位元組的
欄位，用 `-get` 讀得回來，用 `--json` 或 `-md` 讀不回來。

`--dry-run` 目前預覽 `-update` 與 `-update-where`，會以 `old -> new` 印出每個變更儲存格，
且不寫入任何**資料**檔。但若你同時給了 `-log`，它在磁碟上並不是沉默的：那次預覽會被追加到記錄裡，
**包含那個新值**，後面跟著一行 `dry run: N change(s), wrote nothing`。**那一行對資料檔為真，
對它自己所在的那個檔案為假。**

其他編輯動詞會被拒絕，而不是回傳一個可能被誤認為「沒有變更」的空輸出。`--in-place` 搭配
`--backup` 會把原始輸入備份為旁邊的 `INPUT.bak`，若備份已存在則拒絕覆寫——因此**每個路徑只能用一次**，
第二次帶備份的編輯必須先把那個 `.bak` 移開。而一次**失敗**的編輯會把它剛取的備份移除，因為輸入並未
改變，而一個留下來的 `.bak` 會擋住之後每一次使用。

**編輯根本不能搭配 `--json`**，因此你拿不到「一次編輯**自己的**錯誤」的 JSON 物件：把 `--json`
加到編輯上，會把原本該回報的東西換成 `conflicting-options`——那是一個關於「旗標」的拒絕，而不是
關於那次編輯的。**但你拿到的仍然是 stderr 上一個可解析的物件**，帶有 `code`、`message` 與
`message_zh`、離開碼 1——`csv2 -update 1:license X --json -i f.csv --in-place` 印出的正是那個。
所以一個消費端可以解析這個工具產生的**每一則**拒絕；它做不到的是「從 JSON 得知那次編輯**本來**
會如何失敗」，因為那次執行根本沒有走到編輯。

目的地是 Markdown 的編輯**必須同時**給 `-md` 與 `-t`，兩者都不是選配——`-t` 之所以必要，與讀取時
同一個理由：一張 Markdown 表少了標頭列就沒有形狀。本節的範例都是 CSV 編輯，因此兩者都沒有出現。編輯一個 `.md` 檔而不給它會被拒絕、
訊息會指名那個副檔名，而檔案不會被動到。搭配 `--md-table N --in-place` 時，只替換選定的表格；
周邊散文會被帶回，所有輸出行尾統一為 LF。`--dry-run` 在這裡的行為與在別處相同：印出每一個
變更的儲存格，且不寫入任何東西。

### 建立一個只有標頭列的檔案

```sh
csv2 -create 'user,hash' '使用者,雜湊' -o auth.csv2
csv2 -create 'user,"note, misc"' -o notes.csv
```

`-create` 寫出一個**新**檔，裡面只有標頭列、沒有資料，之後就能用 `-append` 加上第一列。每個參數是
一列標頭，寫法與 `-append` 的 ROW 完全相同，是一行 CSV 文字：含逗號的標題要加引號，而 csv2 以自己
的加引號規則寫出每一個標題。`-o` 的副檔名決定要幾列——`.csv` 一列，`.csv2` 兩列，先英文、再繁體
中文——其他目的地（包括 `-so`）一律拒絕。

以下情況會被拒絕，什麼都不寫：`-o` 已經存在（它絕不取代檔案；要加列請用 `-append`，或先移除該檔）、
任一列有空標題、同一個英文標題給了兩次（沒有任何以名稱定址的動作能到達其中任何一欄）、欄數不相等，
以及含 ':' 的標題（包含保護標記）。只允許搭配 `-o`、`-log` 和 `-debug`。新檔案是 0600，與
`-o` 建立的檔案相同。在 POSIX 上，將新檔案放到目標路徑需要硬連結支援；不支援時，`-create`
會失敗，且不取代任何檔案。

若要改為複製一個現有檔案的標頭，用 `-r -t` 讀它：`csv2 -r -t --headers 2 -i template.csv2.sample -o auth.csv2`
在範本沒有資料紀錄時，只寫出它的標頭列。`-mid` 會拒絕這樣的檔案，因為沒有任何視窗能從第 1 筆開始。

## 保護與稽核記錄

```sh
csv2 -hash email -i data.csv -o masked.csv -t
csv2 -encrypt secret -keyfile key.bin -i data.csv -o encrypted.csv -t
csv2 -decrypt secret -keyfile key.bin -i encrypted.csv -o clear.csv -t
csv2 -log audit.log -update 1:2 value -i data.csv -o result.csv
```

沒有金鑰的 `-hash` 就是那個值的、**未加鹽的** SHA-256。它是單向的，也保留相等比較，但「未加鹽」
意味著任何人都可以把自己的猜測拿去雜湊再比對：對一欄 email 或郵遞區號而言，那等於把值還原回來。
**那正是「要給金鑰」的理由**，而不是它的一個精緻版本。

`-keyfile PATH` 從檔案讀取金鑰——至少 16 bytes，`head -c 32 /dev/urandom > key.bin` 是個好做法。
`--yes` 是**另一件事**，不是同一件事的另一種寫法：它使用一把**環境裡的**金鑰，位於
`~/.multissh/generated/mldsa44-ed25519.key.raw`，由 `mssh-keygen` 產生。以那種方式加金鑰的輸出，
只有在持有那個檔案的機器上才可重現，因此凡是你需要重現或備份的東西，請用 `-keyfile`。
兩者同時給時，`-keyfile` 勝出。

`-encrypt` 使用 ChaCha20-Poly1305，每次都用新的 nonce，因此同一份輸入加密兩次會得到不同的位元組；
兩份都解得開。

**每一格是按欄認證的，不是按位置。** tag 涵蓋密文與該欄的欄名，不涵蓋它所在的那一筆紀錄。單獨被改過的
儲存格、或被搬到別欄的儲存格，都會解密失敗；但同一欄裡兩筆紀錄的密文互換，會順利解開，各自變成對方的值，
而紀錄被調換時不會出現任何錯誤。如果值的位置很重要，請用別的方式保護整個檔案，例如對它做簽章。

**`-hash` 與 `-encrypt` 不需要 `-t`**，給了也不會改變任何東西——上面的範例帶著它，但它不是必要的。這兩個動詞**一定**會寫出標頭列，因為保護標記
就在那裡。`-md` 編輯**真的**需要 `-t`；這兩個不需要。

受保護的欄位會標記在標頭裡：`name:hash`、有金鑰的雜湊是 `name:hmac:KEYID`、密文是
`name:enc:KEYID:SALT`。

第四個欄位是**每檔一個的 salt**，不是 nonce：csv2 不會讓一個 nonce 覆蓋整個欄位。AEAD nonce 是**每格一個**、藏在各自的密文裡；那正是同一個明文在同一欄的兩列中會加密成不同位元組的原因。

那兩個 `KEYID` 不是同一種東西：

| 標記 | `KEYID` |
|---|---|
| `name:hmac:KEYID` | 對某把金鑰**穩定**。同一把金鑰在每個檔案、每次執行都給出同一個值 |
| `name:enc:KEYID:SALT` | 對「金鑰**與**該檔的 salt」取的指紋，因此即使金鑰完全沒變，每次加密都不同 |

所以 `:enc:` 的 KEYID **只在單一檔案之內**標識那把金鑰。不要用它把檔案分組來找「哪把金鑰開得了它們」
——那什麼也找不到，而且每個檔案看起來都需要不同的金鑰。金鑰不對時由解密回報，它會說出兩個指紋並指名
那個 salt。

**一個加密欄位仍然洩漏什麼。** 密文是明文長度加 28 bytes 且沒有 padding，而它以 **base64** 儲存，
因此一個儲存格裡是 `4 * ceil((len + 28) / 3)` 個字元。長度因此是**以三為一階**可見的：0、1、2 位元組
的明文都存成 40 個字元，所以一個**空儲存格與一個 1 或 2 位元組的值分辨不出來**；3 與 4 位元組都存成
44 個字元。

欄位自己的名稱、其他每一欄、紀錄筆數與列的順序，全都是明文。**不會**洩漏的是
相等性：兩筆持有相同值的紀錄會加密成不同的位元組，而那正是它相對於 `-hash` 的具體優勢。

`-encrypt`、`-decrypt` 與 `-hash` 都接受 `--in-place`，而 `--backup` 對它們有效——那正是「原檔一旦失去就無法復原」的路。對一個已經加密的欄位再加密會被拒絕；對一個從未加密、或是被
雜湊而非加密的欄位解密，同樣會被拒絕——雜湊是單向的，沒有東西可以還給你。

「會把原始值放進受保護欄位」的編輯會被拒絕——而它涵蓋的動詞比「編輯」二字暗示的多：

| 對受保護欄位的動詞 | |
|---|---|
| `-update`、`-update-where`、`-delete -cell` | 拒絕 |
| `-append`、`-insert` | **拒絕**——一整筆紀錄會把一個原始值帶進那一欄 |
| `-delete -col` | **允許**——刪掉整欄不寫入任何原始值 |

在 `--json` 底下，一個受保護檔案的 meta `header` 帶的是**儲存時的**標記（`email:hmac:6e9c89ad`），
而每一筆紀錄的 `fields` 以**基底名稱**為鍵（`email`）——那也是你**定址時**使用的名字。兩者是刻意
不同的；要把它們依名字接起來的腳本，必須在第一個 `:` 處把標記切掉。meta 行還會多出一個 `protected`
物件，列出每個受保護的欄位與它的種類。

`-hash` 與 `-encrypt` 會標記 `.csv2` 的**兩列**標頭，因此一個有英文與中文標頭的檔案會得到
`license:hmac:KEYID` 與 `授權:hmac:KEYID`。

金鑰從檔案讀取，不接受命令列上的秘密值。`-debug` 將診斷寫到 stderr；`-log` 追加帶時間戳的操作
記錄——純文字、一行一筆、只追加、只有英文，檔案不存在時會被建立：

```text
2026-09-07T15:37:42.384+08:00 INFO  csv2 -log a.log -update 1:license <value> -i d.csv --in-place
2026-09-07T15:37:42.388+08:00 INFO  update 1:license: "MIT" -> "Zlib"
2026-09-07T15:37:42.398+08:00 INFO  wrote 2 records, 2 fields, atomic rename OK
```

第一行是把**值**遮蔽後的指令；`--value-file` 與 `--value-stdin` 會以它們自己的樣子被記下來，
因此那筆紀錄說得出「值從哪裡來」，一次 `--value-stdin` 的執行與一次字面值的執行分得出來。

**那份記錄含有明文的儲存格資料，而且以 0644 建立。** 那正是它的用途——上面第二行才是讓這份紀錄
有價值的東西——但那意味著 `-update`、`-update-where`、`-delete` 與 `-delete -cell` 會把值寫進去，
`-delete N` 會寫進一整筆紀錄，而一次 `-contains` 搜尋會記下它的搜尋字串。**保護一個欄位，並不會
保護它旁邊的那份記錄**：請把它放在你放資料的地方，而不是放建置產物的地方。那份記錄**不會**含有的
是金鑰——`-keyfile` 記的是路徑，而在「金鑰該標識自己」的位置出現的是它的指紋。

沒有 `-key` 選項：命令列上的秘密會被其他行程看見，也可能留在 shell 歷史中。
請改用 `-keyfile`。

## 索引與效能

索引 sidecar 是完整資料檔名再加 `.index`，例如 `data.csv.index`。它只是最佳化，
不是資料來源，也不是必要條件：

```sh
csv2 --build-index -i data.csv
csv2 --verify-index -i data.csv
csv2 -contains needle --no-index -i data.csv
```

缺少、過期、損毀或不支援的索引會被**靜默地**捨棄並改用掃描。那次執行以 0 結束、答案正確，
而兩條串流都不印任何東西——因此一個你為了速度而建的索引，可能因為一次 mtime 變動就失去，
**而沒有人會告訴你**。讀取仍然正確，只是慢上許多。`-debug` 是唯一看得見這件事的窗口，它會印出
`index hit`，或印出它沒有用到索引的理由：

```text
$ csv2 -mid 500,500 -debug -i data.csv 2>&1 >/dev/null
csv2: 2026-09-08T01:17:16.211+08:00 DEBUG index hit: record 500 via grid point 257 at byte 6297
csv2: 2026-09-08T01:17:16.212+08:00 DEBUG metrics: read_bytes=65536 file_bytes=76898 peak_rss_bytes=9404416
```

每一行 `-debug` 都帶前綴、時間戳與等級，並且走 stderr。

`read_bytes` 對上 `file_bytes`，就是「這個視窗是 seek 過去的、不是掃出來的」的證據；一個被捨棄的
索引會顯示整個檔案都被讀過。

**有些動詞會在你沒有要求的情況下建立 sidecar。** 在 `CSV2_INDEX_MIN_BYTES` 之上，`-tail` 與任何
`-update … --in-place` 都會在資料旁邊寫出一個，而且是**靜默的**——`-r`、`-count`、`-head`、`-mid`、
`-get` 與 `-contains` 不會。要阻止它請用 `--no-index`。

**編輯會維護索引，而不是讓它失效**，因此一個正在被編輯的檔案，它的 sidecar 仍然有用。例外是兩個
並行的 `-append --in-place`，其中第二個會警告它無法更新索引。

`--verify-index` 檢查的是 sidecar **自身的**完整性——它的檢查碼、檔頭與形狀——並在它不存在或無效時
以非零結束。它**不會**把索引拿去與資料比對，它自己的失敗訊息也這麼說。無法使用的 sidecar 會原封不動留在磁碟上；`--build-index` 會取代它。

`--build-index` **不理會** `CSV2_INDEX_MIN_BYTES`——明確的要求勝過啟發式——而把它與 `--no-index`
併用會以「兩者互相矛盾」被拒絕。`--no-index` 同時停用讀取與寫入 sidecar；「寫入」那一半只對上面
那兩個動詞有意義。

`-contains` 可以使用平行搜尋，而且**只有** `-contains`——一般讀取**永遠不會**平行，不論檔案多大。
`--headers 0` 的無標頭輸入固定使用單執行緒掃描。
輸出與單執行緒路徑逐位元相同。底下量測裡「掃遍全檔的搜尋」那兩列量的是**搜尋**，不是一般讀取，
因此不要期待 `-r` 會有那個加速。

底下每一條都必須成立，平行路徑才會啟用；而 `-debug` 會指名第一個不成立的：

| 條件 | 註 |
|---|---|
| 動詞是 `-contains` | 而且不是 `--filter`、`-A`／`-B`／`-C` 或 `--search-*` 範圍——那些每一個都會強制單執行緒 |
| 具名檔案，不是 stdin | 那個檔案必須可 seek |
| `.csv` 或 `.csv2` | 無副檔名的檔案與 `.md` 被排除 |
| `.csv` 需要一個 `.index` | 「一筆一行」必須被**證明**，而只有建出來的索引能證明它——因此 `--no-index` 同樣會關掉 `.csv` 的平行 |
| 至少 `CSV2_PARALLEL_MIN_BYTES` | 邊界值算符合 |
| 不只一個核心 | |

```text
$ csv2 -contains x -debug -i data.csv 2>&1 >/dev/null | grep single-threaded
csv2: 2026-09-08T02:00:12.643+08:00 DEBUG single-threaded: .csv with no index proving one record per line; build one with --build-index
```

`CSV2_PARALLEL_MAX_BYTES` 限制「同時持有在手上的量」，它在底下那張表裡。

測試與調校使用的環境變數：

| 變數 | 預設值 | 用途 |
|---|---:|---|
| `CSV2_INDEX_MIN_BYTES` | 16 MiB | **自動**建立 sidecar 的最小檔案大小；`--build-index` 不理會它 |
| `CSV2_PARALLEL_MIN_BYTES` | 16 MiB | 平行搜尋的最小檔案大小 |
| `CSV2_PARALLEL_CHUNK_BYTES` | 4 MiB | 搜尋區塊大小 |
| `CSV2_PARALLEL_MAX_BYTES` | 1 GiB | 平行搜尋同時持有的檔案量上限 |
| `CSV2_PRETTY_MAX_BYTES` | 16 MiB | `--pretty` 可以持有的「**資料儲存格**已跳脫位元組」上限 |
| `CSV2_MD_MAX_BYTES` | 16 MiB | Markdown **輸入檔的原始位元組**上限 |
| `CSV2_MAX_BUFFER_RECORDS` | 1,000,000 | `-tail` 與上下文緩衝上限 |
| `CSV2_REGEX_TIME_LIMIT_MS` | 5000 | `--regex` 在一格上最多可以花多久，超過就讓這次執行失敗 |

## 測試與量測

```zsh
./test/test_csv2.zsh
../test_submodules/run_csv2_test.zsh
./verifications/measure.zsh
```

本地測試會回報通過、失敗與略過數量，任何失敗都以非零結束。母專案 runner
會在 aarch64 Linux guest 建置 csv2、比較 host 與 guest 輸出、執行 guest 測試，
並保存量測結果。

**guest 略過的案例比 host 多，而其中每一個都是環境差異，不是 csv2 的功能缺口。** 出現過這些類：
送進 guest 的 payload 不帶 `.git`，所以會讀取 repo 自身歷史的案例會略過；那個映像沒有 `iconv`
也沒有 `python3`，所以需要「第二份實作來對照」的案例會略過；而 guest 以 root 執行，一個檔案
無法對 root 拒絕讀取，所以需要「一個讀不到的檔案」的那個案例會略過。

**這裡刻意不寫數量**：一個被寫進文件的數字，會與產生它的測試套件反向漂移，而沒有任何東西會回報
這件事。列出類別，是因為一個拿某個平台的執行去跟另一個比的讀者，否則會把「略過數比較多」讀成
退步。**權威在那次執行本身**——`run_csv2_test.zsh` 每一次都會在它寫出的報告裡，把每一個被略過的
案例逐一具名。

### 讀寫效能量測

以下是基準資料集的 wall-clock 完整執行時間，以微秒（µs）表示。這不是固定的每筆成本保證；
數字包含行程啟動、儲存裝置、資料集大小與主機條件。macOS 與 Windows 使用 200,000 筆
（25.4 MiB）；Linux guest 使用 20,000 筆（2.48 MiB），因此只能比較資料量相同的列。

每個數字都是**一次** `measure.zsh` 的執行——而它本身每一列都取 best-of-N——而每一欄就是它旁邊那個
檔案。這一頁上沒有別的東西是像這樣跨機器量測的，因此檔名直接寫出來，不用暗示：

| 欄位 | 檔案 | 量測時間 |
|---|---|---|
| macOS arm64，sparse image | `measure_output.txt` | 2026-09-10，`c0ea3c5` |
| macOS arm64，本機 SSD | `measure_output_macos_ssd.txt` | 2026-09-10，`c0ea3c5` |
| WSL2 x86_64 | `measure_output_linux_x86_64.txt` | 2026-09-10，`62d1e1c` |
| Windows x86_64 | `measure_output_windows.txt` | 2026-09-10，`62d1e1c` |
| Linux aarch64 guest | `measure_output_linux.txt` | 2026-09-10，`35a951c` |

`c0ea3c5..62d1e1c` 只動到 `verifications/measure.zsh`，`src/` 之下一個檔案都沒動，因此那四個
2026-09-10 的欄位跑的是**同一個** csv2。guest 那一欄比較舊，而它自己說了。

| 量測項目 | macOS arm64<br>sparse image | macOS arm64<br>本機 SSD | WSL2<br>x86_64 | Windows<br>x86_64 | Linux aarch64<br>guest |
|---|---:|---:|---:|---:|---:|
| 掃遍全檔的搜尋，單執行緒 | 544,000 µs | 534,000 µs | 1,179,000 µs | 1,822,000 µs | 62,000 µs |
| 掃遍全檔的搜尋，平行 | 205,000 µs | 201,000 µs | 456,000 µs | 820,000 µs | 70,000 µs |
| 小型耐久編輯 | 56,800 µs | 7,800 µs | 11,200 µs | 74,600 µs | 13,800 µs |
| 整檔重寫 | 1,258,000 µs | 587,000 µs | 1,323,000 µs | 2,131,000 µs | 155,000 µs |

**WSL2 與 guest 都是 Linux，因此它們的輸出檔依架構命名**，而 `measure.zsh` 會拒絕覆蓋一個
「`host` 行指名另一台機器」的檔案。

**那兩個 macOS 欄位是同一台機器、同一個執行檔、同一分鐘。** 唯一的差別是語料放在哪個檔案系統上。
兩個讀取列察覺不到它（2%），而兩個寫入列差了 **7.3 倍與 2.1 倍**，因此寫入列量到的，有一大部分是**儲存裝置**而不是 csv2。

**寫入列在多次執行之間會移動，讀取列不會。** 七次執行裡，sparse image 的小型編輯落在
35,800–56,800 µs、整檔重寫落在 1,201,000–1,322,000 µs；SSD 則是 5,800–7,800 µs 與
587,000–619,000 µs。兩個讀取列都在 2% 以內。而**兩種媒介之間**的小型編輯比值，一次是
4.8 倍、兩星期後的另一次是 7.3 倍——同樣那兩個檔案系統。任一媒介上的**單一**寫入數字，
值多少就看它的區間說了多少。

**guest 在另一台機器、另一個檔案系統上說了同一件事。** 同一份原始碼在那裡量了三次，小型編輯得到 9,000、11,600、13,800 µs，整檔重寫落在
150,000–155,000 µs；而兩個讀取列每一次都回到彼此 1,000 µs 之內。兩台不共用任何硬體的機器，
對「哪幾列是穩定的」給出相同的答案——那比其中任何一台單獨所能主張的都更強。

**guest 的平行列比它的單執行緒列慢，而那就是真正的結果。** 在 2.48 MiB 的語料上，找邊界的那一遍
與工作者交接的成本，超過四個工作者省下來的：harness 回報 `speedup 0.88x on 4 workers`。它是一次
**真正的**平行執行——harness 會拒絕回報一個「沒有走它自己命名的那條路徑」的列——而它就是
「小檔案該不該平行」這個問題的誠實答案。

原始量測保存在 `verifications/measure_output*.txt`，由
`verifications/measure.zsh` 以 best-of-N 時間產生。
`RECORDS=20000 ./verifications/measure.zsh` 量測較小的語料，那正是與 guest 欄位做 like-for-like
比較的方式；這支腳本**不收位置參數**，給了會被靜默忽略。它也會自己在每一列上設定
`CSV2_PARALLEL_MIN_BYTES`，以強制該列所要量的那條路徑，因此執行前 export 那個變數不會有作用。

**語料放在哪裡，對這些數字的影響大於這一頁上的任何其他因素。** harness 會把語料造在它自己的目錄
裡，因此一份放在 sparse image 上的 checkout，量到的就是那個 sparse image。

### 平行搜尋吞吐量與 RSS

平行搜尋量測使用相同的 10,000,000 筆資料：`.csv` 檔案為
1,307,777,815 位元組，`.csv2` 檔案為 1,307,777,833 位元組。每筆資料都命中
`needle`。2026-09-10 於 `c0ea3c5`、macOS arm64（sparse image）量測，10 個工作者、4 MiB 區塊，
交錯執行三輪取最小值；時間與峰值 RSS 取自**同一次**執行。來源是
[`verifications/measure_parallel_rss_output.txt`](verifications/measure_parallel_rss_output.txt)，
而底下每一個數字都由測試套件對著它檢查。

**一個 `.csv` 必須有 `.index` 才會被平行搜尋**，因此底下的 `.csv` 各列都有一個。最後一列是同一個
檔案但沒有索引——因為那是這裡最有用的一條調校事實。

| 格式 | 索引 | `CSV2_PARALLEL_MAX_BYTES` | 時間 | 吞吐量 | 峰值 RSS |
|---|---|---:|---:|---:|---:|
| `.csv` | 有 | 預設 1 GiB | 9.781 秒 | 127.5 MiB/s | 52.89 MiB |
| `.csv2` | 不需要 | 預設 1 GiB | 32.814 秒 | 38.0 MiB/s | 52.12 MiB |
| `.csv` | 有 | 8 MiB | 39.601 秒 | 31.5 MiB/s | 51.28 MiB |
| `.csv2` | 不需要 | 8 MiB | 34.552 秒 | 36.1 MiB/s | 52.59 MiB |
| `.csv` | **沒有——單執行緒** | — | 30.492 秒 | 40.9 MiB/s | **9.28 MiB** |

**沒有索引的 `.csv` 會以單執行緒搜尋**，不論 `CSV2_PARALLEL_MIN_BYTES` 怎麼設，而它的 9.28 MiB 是
掃描路徑的記憶體。`CSV2_PARALLEL_MAX_BYTES` 在那裡什麼都做不了：單執行緒路徑上沒有任何 chunk 在飛。
要開容器，請依平行那幾列的大小，不要依那一列。

這張表說的是：

- **去建索引。** 同一個檔案、同一次搜尋，30.492 秒變成 9.781 秒。
- **這裡的 cap 花掉時間、而且沒省下記憶體。** 有索引的 `.csv` 從 9.781 秒變成 39.601 秒，而峰值
  RSS 幾乎沒動。在「每一筆都命中」的情況下，峰值由**輸出端**主導而不是由飛行中的 chunk 主導，
  因此限制 chunk 只會掐住搜尋，卻碰不到真正大的那一塊。在命中率低的語料上，同一個旋鈕正是讓記憶體
  有界的東西——這也正是為什麼這是**一種工作負載的量測**，而不是一條規則。
- **而那個代價並不均勻。** 同一個 cap 讓沒有索引的 `.csv2` 慢 5%（32.814 → 34.552 秒），卻讓有索引
  的 `.csv` 慢 4 倍。而相隔兩星期的兩次「三輪取最小值」之間，帶 cap 的 `.csv` 那一列從 34.259 秒
  移到 39.601 秒——16%。所以要讀的是**比值**，不是小數第二位。

這是量測結果，不是效能保證；只有在二進位檔、資料筆數、主機、**儲存裝置**與搜尋條件相同時才適合
比較。它由 `verifications/measure_parallel_rss.zsh` 產生——那是與上面那支不同的腳本，而且**不在**
`measure_output*.txt` 這個 glob 的涵蓋範圍內——原始輸出見
[`verifications/measure_parallel_rss_output.txt`](verifications/measure_parallel_rss_output.txt)。

這裡的吞吐量由**輸出**主導，而不是由輸入位元組主導：每一筆都命中，而每一次命中都是寫出的一行。
那正是為什麼這張表的 MiB/s 與上一節的 `parallel` 那一列，在同一台主機、同一個執行檔上會差三倍
——它們量的是不同的瓶頸，而兩者都不是「csv2 的速度」。

## 什麼時候該停止使用它

csv2 不提供的東西，以及改用什麼：

| 不提供 | 改用什麼 |
|---|---|
| 欄位投影（`-cols`） | `csv2 -r --json -i f.csv \| jq -r 'select(.record) \| .fields.license'`。`select(.record)` 不是可省的：少了它，兩行 meta 會以 `null` 的形式混進你的欄位清單。或逐格 `-get`，迴圈的上界用 `csv2 -count -i f.csv`。兩條路都經過 `--json`，而 `--json` 會**拒絕**一個含非 UTF-8 位元組的檔案——那種檔案 `-get` 讀得好好的 |
| 快速搜尋純文字 log | 如果只要行，用 `rg` 或 ugrep。在 212 MB、2,000,000 行的 `sample_data` log 上（M4，2026-12-10），`-contains status=500` 花 0.33 秒，`rg -F` 0.03 秒，macOS 內建的 `/usr/bin/grep -F` 0.9 秒；`--regex 'status=500\|ERROR worker-7 '` 花 1.2 秒。在無副檔名的檔案上，一般搜尋、以及由純字面字串交替組成的 `--regex`，會略過不含該文字的行而不解析；`.csv`／`.csv2` 仍逐筆解析，因為每一筆都要驗證。取一段行也快：`csv2 --build-index -i app.log` 之後，`-mid 1999900,1999910` 花 0.02 秒，`-count` 只讀 sidecar；沒有 index 時各花 0.67 秒與 0.38 秒。CI 每次建置都在每個平台上記錄同一組比較，Windows 上包含 Select-String，另有十種 `--regex` 形狀——字元類別、區間、錨點、`\b`、`(?i)`、`.*` 與上面的交替——各自與 grep 的同一個搜尋對照，旁邊另列 ripgrep 與我們的 ugrep fork（raliclo/ugrep，以 sha256 釘住），每個工具印出的行都要與 grep 的相同（`verifications/search_speed.zsh`，見各 job 的 summary，附 runner 的 CPU、核心數、記憶體與作業系統；所有平台並列在 `speed-report` 工作）；每次發布會把那次執行的八份併進 `verifications/ci_speed_log.csv2`，日後的數字才能與同一類機器比較。（以前列在這裡的整格搜尋與不分大小寫，現在是 `--regex '^MIT$'` 與 `--regex '(?i)mit'`。） |
| 一次「不管在哪一欄」的搜尋 | `-contains` 比對的是**每一欄**裡的子字串，因此 `-contains MIT` 也會找到 `transMITter`——見下方最後一個範例。要限定範圍請用 `--search-column license`，或 `--search-row`／`--search-cell` |
| 跳過 `#` 註解行 | 沒有任何東西做得到，而且是刻意的：`#` 是資料，而 `#id` 是合法的欄名，跳過它就等於去猜哪些行是資料。那道拒絕會在任何**只有一個欄位**的行上指名那個 `#`，不論它在哪裡——但觸發條件是**欄數**，所以 `#comment,x` 在兩欄檔案裡是資料、rc=0。要逐行原樣讀取，請以沒有副檔名的名字讀它 |
| 只讀標頭 | `csv2 -head 1 --json -i f.csv \| head -1 \| jq -r '.meta.header[]'`——那行 meta 帶著 `header`；沒有任何動詞只回傳欄名。輸入是 `.lines` 時根本沒有 `header` 這個鍵 |
| 在 `.csv` 與 `.csv2` 之間轉換 | 刻意拒絕。要自己做，`.csv` → `.csv2`：`csv2 -r -t -i p.csv -o work`（**`-t` 是必要的**，少了它標頭列會被靜默丟掉），接著 `csv2 -insert 2 '套件,版本,授權' -i work --in-place`，然後**把它改名**：`mv work out.csv2`。**改名才是完成轉換的那一步**；把那個沒有副檔名的路徑讀回來，得到的是 `.lines`——而它本來就是。反方向：`csv2 -r -t -i p.csv2 -o work`、`csv2 -delete 2 -i work --in-place`、`mv work out.csv`。csv2 不會發明一列沒有人給它的標頭 |
| 安全的並行寫入，**append 對 append 除外** | 請自己把寫入者排成序列；兩個寫入者會靜默地弄丟其中一次編輯——檔案仍然是**有效的**，活下來的是「最後把暫存檔改名」的那一版，因此失去的是一次編輯，而不是一種你會注意到的損壞。兩個並行的 `-append --in-place` 是例外：兩筆紀錄都會完整落地，而「後完成的那一個」會警告自己無法更新索引 |

**編輯 Markdown 表**是支援的，它在下方的範例裡。

在 `--json` 之下，**每一則拒絕都是機器可讀的**，編輯的也一樣：一次帶著 `--json` 的編輯會印出一個
可解析的物件，`code` 是 `conflicting-options`。編輯給不了你的，是「那次編輯**自己的**錯誤」的
JSON——因為 `--json` 在編輯執行之前就被拒絕了。

## 範例

自足：這裡每一道指令都對著第一個區塊建出來的檔案執行，而每一段輸出都是這個版本實際印出來的。

```console
$ printf 'pkg,version,license\n套件,版本,授權\nzlib,1.3.1,MIT\nzstd,1.5.6,BSD\n' > pkgs.csv2
```

讀出紀錄。兩列標頭不是紀錄，因此不會被印出來：

```console
$ csv2 -r -i pkgs.csv2
zlib,1.3.1,MIT
zstd,1.5.6,BSD

$ csv2 -r -t -i pkgs.csv2
pkg,version,license
套件,版本,授權
zlib,1.3.1,MIT
zstd,1.5.6,BSD
```

一格的值，以名稱定址，前後不帶任何東西：

```console
$ csv2 -get 1:license -i pkgs.csv2
MIT
```

**定位報告是以 TAB 分隔的三個欄位：位址、欄位名稱、值。** 它不是 CSV，而那是刻意的——一個含
逗號的值會弄壞 CSV 格式的報告：

```console
$ csv2 -contains MIT -i pkgs.csv2
1:3	license	MIT
```

**`--json` 會輸出兩行 metadata，而它們都不是紀錄。** 第一行說出 csv2 認為自己在讀什麼；
最後一行帶著計數。一個「把每一行都當紀錄」的解析器，第一筆輸入就會撞上它：

```console
$ csv2 -r --json -i pkgs.csv2
{"meta":{"format":"csv2","headers":2,"fields":3,"header":["pkg","version","license"],"header_zh":["套件","版本","授權"]}}
{"record":1,"line":3,"fields":{"pkg":"zlib","version":"1.3.1","license":"MIT"}}
{"record":2,"line":4,"fields":{"pkg":"zstd","version":"1.5.6","license":"BSD"}}
{"meta":{"records":2,"matched":0}}
```

一張 Markdown 表。兩列標頭以 `<br>` 分隔、裝在同一格裡，而 `--pretty` 是依**顯示寬度**對齊的，
因此那些中日韓標題各算兩欄：

```console
$ csv2 -r -t -md --pretty -i pkgs.csv2
| pkg<br>套件 | version<br>版本 | license<br>授權 |
|-------------|-----------------|-----------------|
| zlib        | 1.3.1           | MIT             |
| zstd        | 1.5.6           | BSD             |
```

**動手之前先看見那次編輯。** `--dry-run` 印出將要發生的改變，而且不寫入任何東西：

```console
$ csv2 -update 1:version '1.3.2' --dry-run -i pkgs.csv2 --in-place
update 1:version: "1.3.1" -> "1.3.2"

$ csv2 -update 1:version '1.3.2' --backup -i pkgs.csv2 --in-place
$ csv2 -r -i pkgs.csv2
zlib,1.3.2,MIT
zstd,1.5.6,BSD
$ ls pkgs.csv2*
pkgs.csv2	pkgs.csv2.bak
```

**以「內容」定位的編輯，在命中不唯一時會拒絕**，而且會列出它找到的每一個位址，不會替你挑一個：

```console
$ printf 'k,v\n甲,乙\na,x\nb,x\n' > dup.csv2
$ csv2 -update-where x Z -i dup.csv2 --in-place
csv2: -update-where "x": more than one data cell matches (1:2, 2:2); refusing an ambiguous update
csv2：-update-where「x」：有多個資料儲存格符合（1:2, 2:2）；拒絕這個有歧義的更新
```

**在 `--json` 之下，拒絕是程式讀得懂的**——stderr 上的一行，帶一個穩定的 `code`。結束狀態
仍然是 1：

```console
$ csv2 --json -i nosuch.csv
{"error":{"code":"not-found","message":"cannot open input file: nosuch.csv","message_zh":"無法開啟輸入檔：nosuch.csv"}}
```

**還有一個值得看一次的陷阱：** `-contains` 是「跨每一欄」的子字串搜尋，因此它也會在另一個值
的內部找到那個字：

```console
$ printf 'pkg,license\n套件,授權\nzlib,MIT\ntransMITter,BSD\n' > lic.csv2
$ csv2 -contains MIT -i lic.csv2
1:2	license	MIT
2:1	pkg	transMITter
```

## 授權

MIT。見 [LICENSE](LICENSE)。

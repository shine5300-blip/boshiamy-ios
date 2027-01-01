# 無蝦米鍵盤（iPhone / iPad 免費版）安裝說明

## 這是什麼

這是一個**像原生輸入法一樣的 iOS 第三方鍵盤**，不是網頁，也不用打完再複製貼上。

裝好並啟用之後，在 LINE、訊息、備忘錄、瀏覽器……任何 App 的輸入框裡，
按鍵盤上的地球圖示 🌐 切換到「無蝦米」，就可以直接打嘸蝦米：
打的碼會顯示在鍵盤上方，候選字也出現在鍵盤上方，點候選字（或按空白鍵選第一個字），
字就直接進到輸入框裡，跟用注音、倉頡的感覺一樣。

主 App 裡有一個試打框，那**只是測試鍵盤有沒有裝好用的**，平常打字不用打開它。

全程免費：不用買 App、不用付 Apple 開發者年費、不用 Mac。
妳只需要：一台 Windows 電腦、iPhone（和 iPad）、一個免費的 GitHub 帳號、妳自己的 Apple ID。

## 免費路線全貌（先看懂，再動手）

因為 iOS 的 App 必須用 Mac 編譯，而妳沒有 Mac，所以分三段，每段都免費：

1. **GitHub 雲端編譯**：把這個專案放到 GitHub（免費），GitHub 會借妳一台雲端 Mac，
   自動把程式編譯成安裝檔 `BoshiamyKeyboard.ipa`。
2. **Windows + AltStore 安裝**：在 Windows 裝 AltServer，它用妳自己的免費 Apple ID
   把安裝檔簽名後裝進 iPhone / iPad。
3. **手機設定啟用鍵盤**：到 iPhone 設定裡把「無蝦米」加進鍵盤清單，就能用了。

唯一代價：免費 Apple ID 的簽名 **7 天到期**。只要 Windows 電腦開著 AltServer、
手機跟電腦連同一個 WiFi，AltStore 會自動在背景續簽，妳不用做任何事。
萬一過期打不開，把手機接回電腦按一次重新整理就好，設定不會消失。

另外，免費 Apple ID 同一台裝置最多同時裝 3 個這種側載 App（這個鍵盤算 1 個）。

---

## 第一段：用 GitHub 雲端編譯出安裝檔

### 1. 註冊 GitHub（已有帳號跳過）

到 https://github.com 點右上角「Sign up」，用 email 註冊免費帳號。
（密碼自己保管，不要給任何人。）

### 2. 建立一個新的專案倉庫

1. 登入後點右上角「+」→「New repository」。
2. Repository name 填 `boshiamy-keyboard`（或隨便一個英文名字）。
3. 選 **Public**（公開）。公開倉庫的雲端編譯完全免費、不限分鐘數；
   這個專案裡沒有妳的個人資料，公開沒關係。
4. 其他都不用勾，點綠色「Create repository」。

### 3. 上傳專案檔案

1. 先在 Windows 把收到的 `無蝦米鍵盤_iOS免費版.zip` 解壓縮，得到一個資料夾。
2. 回到剛建好的倉庫頁面，點「uploading an existing file」連結
   （或「Add file」→「Upload files」）。
3. 把解壓出來的**資料夾裡面的全部檔案和資料夾**拖進上傳區
   （拖裡面的東西，不要拖最外層資料夾本身）。
4. 等上傳完成，點綠色「Commit changes」。

> 小提醒：`.github` 這個資料夾是隱藏的，拖曳上傳時有可能沒被帶進去。
> 上傳完看一下倉庫裡有沒有 `.github` 資料夾；如果沒有，照下面「補上編譯指令檔」做。

#### 補上編譯指令檔（只有缺 .github 時才需要）

1. 在倉庫頁點「Add file」→「Create new file」。
2. 檔名欄位輸入 `.github/workflows/build-ipa.yml`
   （打 `/` 時 GitHub 會自動變成資料夾，照打就好）。
3. 在 Windows 用記事本打開專案裡的 `.github\workflows\build-ipa.yml`，
   全選複製，貼到 GitHub 的編輯區。
4. 點綠色「Commit changes」。

### 4. 執行雲端編譯

1. 點倉庫上方「Actions」分頁。
2. 如果出現綠色按鈕「I understand my workflows, enable them」，點它啟用。
3. 左邊點「Build IPA (free cloud Mac)」。
4. 點右邊「Run workflow」→ 再點綠色「Run workflow」。
5. 等大約 5～10 分鐘，出現綠色勾勾 ✅ 就是編譯成功。
   （第一次編譯也是驗證程式能不能過；如果出現紅色 ❌，
   點進去把錯誤畫面截圖給小波看，不要自己亂改。**截圖前確認畫面裡沒有密碼。**）

### 5. 下載安裝檔

1. 點進剛剛那次成功的執行紀錄，拉到最下面「Artifacts」區。
2. 點 `BoshiamyKeyboard-ipa` 下載，會得到一個 zip。
3. 解壓縮，裡面就是 `BoshiamyKeyboard.ipa`，這就是要裝進手機的安裝檔。

> 也可以直接在 iPhone 的 Safari 登入 GitHub 下載這個 zip，
> 在「檔案」App 裡解壓，之後用 AltStore 選這個 .ipa 安裝，省去傳檔步驟。

---

## 第二段：Windows + AltStore 把鍵盤裝進手機

### 1. 先裝 Apple 官網版 iTunes 和 iCloud（重要）

AltServer 需要這兩個元件，而且**必須是 Apple 官網下載的版本，
不要用微軟商店（Microsoft Store）版**，商店版缺 WiFi 同步元件，會找不到手機。

1. 到 Apple 官網下載 iTunes for Windows 和 iCloud for Windows，安裝好。
2. 如果電腦裡已經有微軟商店版的 iTunes / iCloud，先移除，再裝官網版。
3. 裝完重新開機一次。

### 2. 下載並執行 AltServer

1. 到官方網站 https://altstore.io 下載 Windows 版 AltServer。
   **只從 altstore.io 下載，不要從其他網站拿**，來路不明的版本可能有問題。
2. 解壓縮後執行 AltServer。右下角系統匣會出現一個菱形圖示。
   建議對它按右鍵，設定開機自動啟動，之後續簽才會自動。

### 3. 把 AltStore 裝進 iPhone

1. 用傳輸線把 iPhone 接上 Windows，手機解鎖，跳出「信任這台電腦」點「信任」。
2. 點右下角 AltServer 圖示 →「Install AltStore」→ 選妳的 iPhone。
3. 輸入妳的 Apple ID 和密碼。
   **這組密碼只輸入在 AltServer 這個官方程式裡，不要告訴任何人，包括小波。**
   它只用來向 Apple 申請免費簽名，不會經過第三方伺服器。
4. 等一下，iPhone 主畫面會出現 AltStore App。

### 4. 信任簽名 + 開啟開發者模式（只要做一次）

1. iPhone「設定」→「一般」→「VPN 與裝置管理」→ 點妳的 Apple ID →「信任」。
2. iOS 16 以上再做：設定」→「隱私權與安全性」→「開發者模式」→ 打開，
   手機會要求重新開機，照做。

### 5. 用 AltStore 安裝無蝦米鍵盤

方法 A（電腦端）：點右下角 AltServer 圖示，如果有「Sideload .ipa」選項，
點它，選剛下載的 `BoshiamyKeyboard.ipa`，等它裝完。

方法 B（手機端）：把 `BoshiamyKeyboard.ipa` 放到 iPhone 的「檔案」App 裡
（用 iCloud 雲碟同步、或在手機 Safari 從 GitHub 下載解壓都可以），
打開 AltStore → 下方「My Apps」→ 右上角「+」→ 選 `BoshiamyKeyboard.ipa`。
過程中如果問 Apple ID 密碼，一樣只輸入在 AltStore 裡。

裝好後主畫面會出現「無蝦米鍵盤」App。

### 6. iPad 也裝一次

iPad 重複第 3～5 步（接線裝 AltStore → 信任 → 安裝同一個 .ipa），
用同一個 Apple ID 就好。之後 iPhone、iPad 都能打無蝦米。

---

## 第三段：在手機設定啟用鍵盤（只要做一次）

1. iPhone「設定」→「一般」→「鍵盤」→「鍵盤」→「新增鍵盤…」。
2. 選「無蝦米」。
3. **不需要**開啟「允許完整取用」，保持關閉就好。
   這個鍵盤完全離線運作，打的字不會傳到任何地方，這是刻意設計的隱私保護。
4. 到任何輸入框，長按地球圖示 🌐，選「無蝦米」，開始打字。
   之後按地球圖示就能在鍵盤之間切換。

iPad 同樣到設定裡新增一次。

---

## 打字方式

- 字母鍵打嘸蝦米的碼，碼顯示在鍵盤左上方，候選字在上方一排，可左右滑動。
- **空白鍵**選第一個候選字；也可以直接點候選字。
- 組字滿 4 碼、又有字，再按字母會先把字上出去、自動開始下一個字，不用按空白。
  如果 4 碼還沒有字，會繼續組到 5 碼。
- `, . ' ` 在字母最下面一排，`[ ]` 在最下面一排，點了會進組字（嘸蝦米用得到的鍵都在）。
- 「符」是符號頁：數字和，。、？！：；「」『』（）…— 等標點。
  組字中點標點，會先把字上出去再上標點。
- 「英」切換英文打字，英文模式按 ⇧ 切大小寫，再按「中」回無蝦米。
- 刪除鍵 ⌫：組字中先刪碼，沒組字時刪前一個字；長按連續刪。
- Enter ⏎：組字中按會把打的碼原樣上字（想打英文碼時用），沒組字時是換行。
- 地球圖示 🌐：切換到下一個鍵盤。

## 7 天續簽（自動，不用管它）

免費簽名 7 天到期，自動續簽需要三個條件同時成立：

1. Windows 電腦開著，AltServer 在執行（建議設開機自動啟動）。
2. 手機跟電腦連同一個 WiFi。
3. iPhone「設定」→「一般」→「背景 App 重新整理」有開給 AltStore。

平常在家電腦開著、手機連家裡 WiFi，就會自己續好。
如果鍵盤突然打不開（多半是過期），把手機接回電腦，
打開 AltStore →「My Apps」→「Refresh All」，等它跑完就恢復，設定不會不見。

## 安全提醒

- Apple ID 密碼**只**輸入在 altstore.io 下載的 AltServer / AltStore 裡，
  不要給任何人，包括小波，也不要在任何網頁輸入。
- AltStore 只從官方站 https://altstore.io 下載。
- GitHub 密碼同樣自己保管；倉庫公開沒關係，裡面沒有個人資料。
- 這個鍵盤不需要「完整取用」權限，任何要妳開啟完整取用的說法都不是這個程式需要的。

## 已知限制（蘋果系統的限制，不是程式壞掉）

- **密碼欄位**：輸入密碼時，iOS 會自動切回內建鍵盤，所有第三方鍵盤都一樣。
- **外接實體鍵盤**：iPad / iPhone 接藍牙鍵盤時，iOS 不支援第三方鍵盤，
  打出來會是英文字母；要用無蝦米請用螢幕上的鍵盤。
- 部分 App（例如銀行 App）可能禁止第三方鍵盤，會自動用內建鍵盤。

## 常見卡關排查

- **GitHub Actions 沒有「Build IPA」**：`.github` 資料夾沒上傳成功，
  照第一段「補上編譯指令檔」手動建一次。
- **編譯紅色 ❌**：點進去截圖錯誤訊息給小波（截圖不要含密碼），不要自己改程式。
- **AltServer 找不到 iPhone**：多半是 iTunes / iCloud 裝到微軟商店版。
  移除後改裝 Apple 官網版，重新開機；傳輸線接著、手機解鎖並點「信任」。
- **AltStore 打不開、閃退**：還沒信任簽名或沒開開發者模式，照第二段第 4 步做。
- **安裝 .ipa 失敗，說 App 數量上限**：免費 Apple ID 最多 3 個側載 App，
  先移除用不到的側載 App 再裝。
- **鍵盤清單裡找不到「無蝦米」**：先確認主畫面有「無蝦米鍵盤」App 且能打開，
  再到設定新增鍵盤；如果 App 打不開，是簽名過期，先 Refresh All。
- **7 天後打不開**：簽名到期，電腦開 AltServer、手機同 WiFi，
  AltStore 裡按「Refresh All」。
- **候選字跟官方版偶有不同**：字根表用的是公開授權的社群版（見下），
  少數冷門字或簡速碼可能跟官方字庫略有差異。

## 字根表來源與授權

鍵盤內建的字根表 `boshiamy.txt` 來自開源專案
[fcitx5-table-extra](https://github.com/fcitx/fcitx5-table-extra)，
該專案聲明其資料檔為 public domain（嘸蝦米的相關專利已過期），
所以可以合法免費內建，不需要購買官方字庫授權。
本專案程式碼是為個人使用撰寫，可自由修改。

## 附帶一提：有 Mac 的話

如果之後有 Mac，也可以把專案用 XcodeGen 產生 Xcode 專案後直接用 Xcode
裝到手機，不需要 GitHub 和 AltStore；但免費 Apple ID 一樣是 7 天簽名。
專案裡的 Bundle ID 是 `com.example.boshiamy`，用 AltStore 安裝時它會自動改簽，
不用自己改。

<p align="center">
  <img src="assets/brand/logo.png" width="120" alt="PineCone 標誌：倉鼠抱著一顆松果">
</p>

<h1 align="center">PineCone</h1>

<p align="center">
  記一次，全部入帳——把記帳、飲食、運動、健康放進同一本帳的 Flutter App
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-F4A340" alt="MIT License"></a>
  <img src="https://img.shields.io/badge/Flutter-3.41%2B-02569B?logo=flutter" alt="Flutter 3.41+">
  <img src="https://img.shields.io/badge/platform-Android%20%7C%20iOS-8B5A3C" alt="Android | iOS">
  <img src="https://img.shields.io/badge/i18n-繁中%20%7C%20English%20%7C%20한국어%20%7C%20日本語-2F7A4C" alt="繁體中文、English、한국어、日本語">
</p>

<p align="center">
  <b>繁體中文</b> · <a href="README.en.md">English</a>
</p>

---

## 為什麼做 PineCone

記帳要一個 App、記飲食要一個、記運動又要一個。可是生活裡很多東西本來就是「收入／支出」：錢、熱量、蛋白質、水、運動時間、睡眠。

PineCone 把每種資源當成一個**帳戶**，每件事當成一個**事件**，一個事件可以同時產生多筆**分錄**：

> 午餐吃牛肉麵 → 金錢 −150、熱量 +650 kcal、蛋白質 +30 g

只要記一次，記帳、飲食和健康數據就都有了，還能做跨帳戶分析，例如「運動的日子花比較多還是比較少」。

## 功能

| | |
|---|---|
| ⚡ **一句話記帳** | 打「牛肉麵150 #午餐」「跑步 40分鐘」，自動拆成多筆分錄、帶入標籤 |
| 🧾 **記一筆** | 支出／收入／飲食／運動／健康分頁、可運算的數字鍵盤、順便記熱量等附加分錄、補記日期、多張圖片與拍照 |
| 🏷️ **標籤與性質** | 可自訂的標籤取代分類；支出分成**必要／非必要／可降低**，一眼看出能省在哪 |
| 📅 **流水** | 列表、河道時間軸、日曆三種檢視；依帳戶、標籤、性質篩選 |
| 📊 **報表** | 各帳戶每日長條圖、體重等趨勢、依標籤／性質的圓餅圖、生活關聯圖（知識圖譜）、運動日交叉分析 |
| 🏠 **可配置首頁** | 拖曳排序、隱藏不需要的區塊 |
| 🎨 **主題** | 松果淺色／深色（跟隨系統），另有薄荷色系 |
| 🌏 **多國語言** | 繁體中文、English、한국어、日本語，可跟隨系統 |
| ✋ **單手模式** | 欄位與鍵盤靠向慣用手，支援左右手 |
| 📤 **匯入匯出** | CSV 匯出入；可匯入隨手記、CWMoney 等其他 App 的 CSV（自動欄位對應）；可直接匯入隨手記備份 .kbf（免 VIP）；JSON 完整備份 |
| 🔒 **資料在你手上** | 不需註冊，資料只存在裝置上 |

## 快速開始

需要 Flutter 3.41 以上（建議用 [fvm](https://fvm.app/) 管理版本）。專案路徑請只用英文與數字，Windows 上的中文路徑會讓分析工具與建置失敗。

```bash
git clone https://github.com/<帳號>/pinecone.git
cd pinecone

# Windows 一鍵建置（自動建立 android/、圖示、處理跨磁碟快取）：.\build.cmd → dist\
# 第一次：建立 Android 平台資料夾（repo 只收錄跨平台程式碼）
# Windows：powershell -ExecutionPolicy Bypass -File tool\setup_android.ps1（沒用 fvm 加 -NoFvm）
# 其他系統：
flutter create . --org com.kikulu --project-name pinecone --platforms android
git checkout -- pubspec.yaml analysis_options.yaml README.md test/widget_test.dart
flutter pub get
dart run flutter_launcher_icons                      # 一定要在 flutter create 之後

flutter analyze
flutter test
flutter run
```

Android 的 applicationId 為 `com.kikulu.pinecone`。重建平台資料夾的完整步驟見 [開發指南](docs/05-開發指南.md)。

## 多國語言

介面文字集中在 [`tool/l10n_strings.py`](tool/l10n_strings.py)，每一列是 `(key, 參數, 繁中, English, 한국어, 日本語)`。修改後執行：

```bash
python3 tool/gen_l10n.py   # 產生 lib/l10n/strings.dart
```

程式裡用 `tr.key` 取字串。每種語言都必須提供所有字串，漏掉會直接編譯失敗。歡迎協助改進翻譯，或新增語言（在產生器的 `LANGS` 加一欄，並在 `AppLanguage` 加一個選項）。

## 專案結構

```
lib/
  main.dart        進入點：載入偏好設定與資料
  app.dart         MaterialApp、主題、語言、全域狀態注入
  l10n/            多國語言（strings.dart 由 tool/gen_l10n.py 產生）
  theme/           色票與主題
  models/          帳戶、事件、分錄、標籤、範本、記一筆分頁
  data/            預設資料、本機儲存、圖片檔案
  logic/           純邏輯：日期、加總、算式、一句話解析、CSV、報表分析
  state/           LedgerStore（資料）、UiPrefs（裝置偏好）
  ui/              各頁面與共用元件
test/              單元測試與 widget 測試
tool/              建置腳本、字串產生器、語法檢查、隨手記轉換（一覽見 docs/05）
docs/              產品、資料模型、架構、UI 規格、開發與上架文件
store/             Google Play 商店文案（四語）、圖示與主題圖片
```

## 文件

- [產品概念](docs/01-產品概念.md) · [資料模型](docs/02-資料模型.md) · [架構](docs/03-架構.md) · [UI 規格](docs/04-UI規格.md)
- [開發指南](docs/05-開發指南.md) · [路線圖](docs/06-路線圖.md) · [重建與接續開發提示詞](docs/09-建置提示詞.md)
- [GitHub 發佈](docs/07-GitHub發佈.md) · [Google Play 上架](docs/08-GooglePlay上架.md) · [上架審核資料](docs/10-上架審核資料.md) · [隱私權政策](docs/privacy-policy.md)
- [CHANGELOG](CHANGELOG.md) · [參與開發](CONTRIBUTING.md)

## 參與開發

歡迎 Issue 與 Pull Request。開始前請先讀 [CONTRIBUTING.md](CONTRIBUTING.md)：

- Commit 採 [Conventional Commits](https://www.conventionalcommits.org/zh-hant/v1.0.0/)
- `lib/logic/` 的新邏輯請附單元測試
- 畫面變動請同步更新 `docs/04-UI規格.md` 與 `CHANGELOG.md`
- 新增或修改介面文字請改 `tool/l10n_strings.py`，四種語言都要填

## 授權與免責

本專案以 [MIT 授權](LICENSE) 釋出。使用的開源項目與授權見 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。

PineCone 的內容僅供個人紀錄參考，不構成醫療、營養、財務或法律建議。App 首次開啟時會顯示完整的免責聲明。

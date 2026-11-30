# 接手說明（給新對話的 AI 助手）

最後更新：2026-11-30。目前版本 **v0.4.0**（`pubspec.yaml` 0.4.0+4，git tag `v0.4.0`；之前 `v0.3.0`、`v0.2.0`、`v0.1.0`）。下一版 v0.5.0，進度見 docs/06。這份檔案讓新的對話能接著開發，不必重看舊對話。

## 1. 專案是什麼

**PineCone**（套件 `pinecone`、applicationId `com.kikulu.pinecone`，舊名「生活總帳」／life_ledger）：用「收支」概念把記帳、飲食、運動、喝水、睡眠合在一個 App。

- 每種資源是一個**帳戶**（金錢、熱量、蛋白質、運動、喝水…），有流入／流出與目標
- 每件事是一個**事件**（LedgerEvent），可拆成多筆**分錄**（LedgerLine）
  例：牛肉麵 → 金錢 −150、熱量 +650
- 事件有標籤、性質（必要／非必要／可降低）、多張圖片
- 詳見 `docs/01-產品概念.md`、`docs/02-資料模型.md`、`docs/03-架構.md`

## 2. 技術與結構

- Flutter 3.47.9（使用者以 **fvm** 管理，指令都用 `fvm flutter …`），Dart 3.13；最低 Flutter 3.41
- 狀態：ChangeNotifier + InheritedNotifier（`LedgerScope`、`UiPrefsScope`、`NavScope`）
- 儲存：shared_preferences（JSON），圖片存 app 文件夾
- 套件：shared_preferences、flutter_localizations、path_provider、image_picker、file_picker、share_plus
- 圖表全部自繪（CustomPainter）：長條、折線、環狀圓餅、生活關聯圖

```
lib/
  models/   models.dart（Account、LedgerEvent、LedgerLine、Need、TagDef…）、record_tab.dart
  logic/    純 Dart，必須有單元測試：dates、ledger_math、expression、quick_parser、insights、csv、csv_io
  data/     defaults、ledger_repository、photo_store
  state/    ledger_store.dart、ui_prefs.dart（單手、首頁區塊、免責聲明、主題）
  l10n/     l10n.dart（AppLanguage、L10n、tr）、strings.dart（產生檔）
  theme/    app_theme.dart（Palette 色票、AppTheme 主題列舉、buildTheme）
  ui/       shell、home、record、flow、report、settings、startup、common
test/       logic、quick_parser、store、insights、csv、widget_smoke
docs/       01–10 規格與流程（10 為上架審核資料）、privacy-policy（中、英）
store/      listing/ 四語商店文案、graphics/ 圖示與主題圖片
tool/       build_apk.ps1、setup_android.ps1、gen_l10n.py、dartcheck.py、kbf2csv.py…（一覽見 docs/05「專案腳本一覽」）
build.cmd   Windows 一鍵建置（呼叫 tool/build_apk.ps1）
```

## 3. 已完成功能（摘要，完整見 CHANGELOG.md）

- 記一筆（隨手記風格）：分頁 支出／收入／飲食／運動／健康、計算機鍵盤、標籤、性質、時間、圖片、備註；可取消（有未存變更會確認）
- 一句話記帳：記一筆標題列切換「快速｜詳細」，快速模式輸入「牛肉麵150 #午餐」「咖啡 85 #可降低」自動拆分錄並即時預覽；記住上次的模式，長按底部 ＋ 直接進快速模式（首頁已不放輸入卡片）
- 首頁區塊可配置（排序、隱藏）；流水固定上方區塊，列表／河道時間軸／日曆三種模式，性質與標籤篩選
- 報表：長條、折線、圓餅（支出／支出性質／熱量／運動時間）、生活關聯圖
- 設定多層頁面：**主題**、單手模式、首頁區塊、帳戶與目標、身體指標、標籤、範本、備份匯入匯出、關於、免責聲明、授權
- CSV 匯出／匯入（原生 16 欄格式，最後一欄地點）、其他 App（隨手記、CWMoney…）通用 CSV 匯入（自動欄位對應＋預覽）、JSON 備份
- 啟動載入頁、首次免責聲明、MIT 授權
- **多國語言**：繁中／English／한국어／日本語，設定 › 語言；文字在 `tool/l10n_strings.py`，`python3 tool/gen_l10n.py` 產生 `lib/l10n/strings.dart`，程式用 `tr.key`；**新文字不可寫死**
- **主題**：預設「跟隨系統」→ 松果淺色／深色；另有薄荷淺色／深色。蜂蜜橘底上一律用 `p.onAccent`，不要用白字
- GitHub Actions、Google Play 上架文件
- 上架截圖：`integration_test/screenshots_test.dart`＋`test_driver/integration_test.dart` 擷取，`tool/frame_screenshots.py` 加標語輸出 1080×1920（步驟見 docs/10）
- 地點／來源：事件與範本的 `place`（JSON `pl`）；記一筆支出叫「地點」、收入叫「來源」，列出最近用過的；一句話 `@地點`；流水顯示 📍；報表圓餅「支出地點」；CSV 最後一欄「地點」
- 隨手記 .kbf 匯入：App 內（`lib/logic/zip_reader.dart`、`sqlite_reader.dart`、`kbf_import.dart`，純 Dart、無新套件）與電腦版 `tool/kbf2csv.py`，規則見 docs/02「隨手記備份」
- 內建名稱隨語言切換：`lib/data/localize_builtins.dart`，切換語言、讀取、還原時把內建標籤、範本、帳戶、指標名稱換成目前語言（自建或改過的不動、幣別單位不換）
- 標籤選擇器（`lib/ui/common/tag_selector.dart`，記一筆與編輯紀錄共用）：已選置頂、常用排名、逐字建議、全部收合
- 常用地點（`PlaceDef`，設定 › 常用地點）：排序、預設標籤、帶入；流水日／週／月／年範圍（`FlowRange`），首頁收支概覽可點進
- 「按 ＋ 開啟」：上次模式／快速／詳細／每次詢問（`UiPrefs.recordEntry`）
- 新對話用的提示詞：`docs/09-建置提示詞.md`（A 接續開發、B 從零重建、C 除錯、D 發版）

## 4. 交付與工作流程（重要）

- AI 的沙箱**無法執行 Flutter**；改完用 `python3 tool/dartcheck.py <檔案…>` 檢查括號與字串，再請使用者在 Windows 跑 `fvm flutter analyze` 與 `fvm flutter test`
- 變更以 **git bundle** 交付（patch 常套用失敗）。使用者合併方式：
  ```
  git fetch .\life_ledger-updates.bundle main:update-main -f
  git merge update-main
  fvm flutter analyze
  fvm flutter test
  ```
- 新對話開始時：使用者會附上 `life_ledger-updates.bundle`，用 `git clone life_ledger-updates.bundle pinecone` 取得完整歷史，在 `main` 上繼續 commit，再 `git bundle create life_ledger-updates.bundle HEAD main --tags` 交回
- Commit：Conventional Commits，繁體中文描述，作者 `kikulu <kikulu@gmail.com>`
- 發版：改 `pubspec.yaml` 的 version 與 `lib/legal.dart` 的 appVersion，CHANGELOG 把 [Unreleased] 改成版本與日期，commit `chore(release): vX.Y.Z` 後打 annotated tag；bundle 要帶 tag（`git bundle create … HEAD main --tags`）
- 新增套件：同步更新 `THIRD_PARTY_NOTICES.md` 與 `lib/legal.dart` 的 `openSourceComponents`
- 畫面變動同步更新 `docs/04-UI規格.md` 與 `CHANGELOG.md`；新邏輯附測試；新介面文字加到 `tool/l10n_strings.py`（四語）
- 使用者回報錯誤會貼截圖或 `test_log.txt`

### 曾踩過的坑

- repo 不含 `android/`：clone 或解壓後建置會報「deprecated Android v1 embedding」或「failed to read …android\app\build.gradle」（先跑了 flutter_launcher_icons，只產生圖示資料夾）。用 `tool\setup_android.ps1` 一次處理，建議之後把 android 提交進 git
- Scaffold 給 body 的寬度是鬆的：滿版背景的 Container 要指定 `width: double.infinity`（載入頁曾只有文字寬）

- ListTile 放在有底色的 DecoratedBox 裡會報錯 → 外層用 `Material`（AppCard 已改）
- `onReorder` 已棄用 → `onReorderItem`；`DropdownButtonFormField.value` → `initialValue`
- 正規表示式 `\p{…}` 不支援 → 用 rune 判斷
- 可選群組前的 `\s*` 會吃掉空白、讓可選群組失效（parseDateTime 的時間曾被略過）
- 疊在 Stack 上的按鈕可能點不到 → 用 Row
- 迭代中修改集合 → 先 `List.of(...)`
- 中文路徑會讓 analysis server 當掉；Android 需 `kotlin.incremental=false`（跨磁碟）

## 5. 品牌與研究（線上文件）

- 品牌提案（名稱 5 組、Logo 3 方向、色票、首頁示意）（連結不放在 repo 內，由專案擁有者另行保存）
  已定案：名稱 **PineCone**；標誌為倉鼠抱松果（`assets/brand/logo.svg`、`assets/icon/*.svg`，PNG 由 SVG 轉出）。**尚未做商標檢索**
- 記帳 App 市場與競品分析（連結不放在 repo 內，由專案擁有者另行保存）
  結論：台灣記帳 App 都只記錢；跨生活領域＋自動輸入是空位。建議追平：雲端發票匯入、桌面 Widget、連續記帳天數

## 6. 目前狀態與下一步

**待使用者在本機驗證**（v0.4.0 已打 tag，但 v0.3.0 之後的 commit 都只通過 `tool/dartcheck.py`，尚未跑過 analyze／test；有問題就修正後發 v0.4.1）：
- `fvm flutter analyze`、`fvm flutter test`，特別是 `test/kbf_import_test.dart`（純 Dart SQLite 解析第一次實際執行）
- 實機「設定 → 資料 → 匯入隨手記備份」匯入實際備份，應為 16,337 筆（與 `tool/kbf2csv.py` 報告相同）；也要試一個數百 MB（含照片）的備份，確認不再閃退，並開「一併匯入照片」看進度、停止與流水縮圖
- 新的標籤選擇器（記一筆、編輯紀錄）、常用地點、按 ＋ 開啟模式：實機確認標籤多時畫面是否清爽
- 建置一律用 `.\build.cmd`（自動處理 android/、圖示、跨磁碟快取，成品在 `dist\`）；成功後把 android/ 提交 git

**下一步**（完整清單見 docs/06）：
1. 依驗證結果修正（必要時發 v0.4.1）
2. 上架：截圖（docs/10）、封閉測試
3. 流水依地點篩選、地點 GPS（選用）
4. 隨手記匯入補強：多帳本
5. 連續記帳天數與每日提醒、雲端發票匯入、桌面小工具

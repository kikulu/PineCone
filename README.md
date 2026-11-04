# 生活總帳 Life Ledger

把記帳、飲食、運動、喝水、睡眠等生活紀錄放進**同一本帳**的 Flutter App。

核心想法：生活中很多東西都是「收入／支出」——錢、熱量、蛋白質、水、運動時間、睡眠。
把每種資源當成一個**帳戶**，把每件事當成一個**事件**，一個事件可以同時產生多筆**分錄**：

> 午餐吃牛肉麵 → 金錢 −150 元、熱量 +650 kcal、蛋白質 +30 g

只要記一次，記帳、飲食和健康數據就都有了，還能做跨帳戶分析（例如「運動日的花費和睡眠」）。

## 功能（v0.1.0）

| 區塊 | 內容 |
|---|---|
| 首頁 | 本月支出／收入／預算餘額主卡、記一筆、一句話記帳、生活帳戶進度圓環、今天／本週／本月／本年收支、身體狀態快照、今日流水 |
| 記一筆 | 支出／收入／飲食／運動／健康分頁、常用範本、可多選且可自訂的標籤、可加減運算的數字鍵盤、附加分錄（如支出順便記熱量）、補記日期 |
| 流水 | 月份收支、列表／日曆切換、帳戶與標籤篩選、日曆補記某一天 |
| 報表 | 本月支出標籤排行、運動日 vs 非運動日交叉分析、各帳戶每日長條圖、體重等指標趨勢 |
| 設定 | 單手模式（左右手）、帳戶與目標、身體指標、標籤、範本、JSON 匯出／匯入 |
| 操作 | 單手模式、左右滑動切換分頁／月份 |

## 快速開始

需要 Flutter 3.41 以上。專案路徑請只用英文與數字，Windows 上中文路徑會讓分析工具與建置失敗。

```bash
git clone <此 repo> life_ledger
cd life_ledger

# 第一次：產生 Android / iOS 平台資料夾（repo 只收錄跨平台程式碼）
flutter create . --org com.lifeledger --project-name life_ledger --platforms android,ios

flutter pub get
flutter analyze
flutter test
flutter run
```

> `flutter create .` 會另外產生範例測試 `test/widget_test.dart`（引用不存在的 `MyApp`），請直接刪除。
> `flutter create .` 不會覆蓋已存在的 `lib/`、`test/`、`pubspec.yaml`，只會補上平台資料夾。
> 如果它改動了 `pubspec.yaml` 或 `analysis_options.yaml`，用 `git checkout -- pubspec.yaml analysis_options.yaml` 還原即可。

## 專案結構

```
lib/
  main.dart              進入點：載入資料、偏好設定
  app.dart               MaterialApp、主題、全域狀態注入
  theme/                 色系與元件主題（輕量明快：薄荷綠＋天空藍）
  models/                資料模型（帳戶、事件、分錄、標籤、範本…）與記一筆分頁設定
  data/                  預設資料、儲存庫（目前為本機 SharedPreferences）
  logic/                 純邏輯：日期區間、收支加總、算式計算、一句話解析
  state/                 LedgerStore（資料）、UiPrefs（單手模式等裝置偏好）
  ui/                    各頁面與共用元件
test/                    單元測試（純邏輯與模型序列化）
docs/                    產品、資料模型、架構、UI 規格、開發指南、路線圖
```

## 文件

- [01 產品概念](docs/01-產品概念.md)
- [02 資料模型](docs/02-資料模型.md)
- [03 架構](docs/03-架構.md)
- [04 UI 規格](docs/04-UI規格.md)
- [05 開發指南（含 Git 流程）](docs/05-開發指南.md)
- [06 路線圖](docs/06-路線圖.md)
- [07 GitHub 發佈](docs/07-GitHub發佈.md)
- [08 Google Play 上架](docs/08-GooglePlay上架.md)（附 [商店文案](docs/store-listing-zh-TW.md)、[隱私權政策](docs/privacy-policy.md)）
- [09 各階段建置提示詞](docs/09-建置提示詞.md)
- [參與開發](CONTRIBUTING.md)
- [CHANGELOG](CHANGELOG.md)

## 與網頁原型的關係

本專案由網頁原型移植而來。兩者使用**相同的 JSON 格式**，在網頁原型「設定 › 匯出」複製的 JSON，可以在 App「設定 › 匯入」貼上沿用。

## 授權

本專案以 [MIT 授權](LICENSE) 釋出。App 內「設定 › 關於」可查看授權全文、中文摘要與第三方套件授權。

使用前請閱讀 App 首次開啟時顯示的免責聲明：本 App 的內容僅供參考，不構成醫療、營養、財務或法律建議。

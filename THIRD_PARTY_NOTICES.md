# 第三方開源項目聲明（Third-Party Notices）

PineCone 本身以 [MIT 授權](LICENSE) 釋出，並使用下列開源項目。各項目的著作權歸原作者所有，依其授權條款使用。

PineCone is released under the [MIT License](LICENSE) and uses the open source components below. Each component remains the property of its authors and is used under its own license.

## 隨 App 發佈的項目（Distributed with the app）

| 項目 | 用途 | 授權 | 來源 |
| --- | --- | --- | --- |
| Flutter（framework、engine） | App 框架 | BSD-3-Clause | https://github.com/flutter/flutter |
| Dart SDK | 程式語言與執行環境 | BSD-3-Clause | https://github.com/dart-lang/sdk |
| flutter_localizations | 介面元件的多國語言 | BSD-3-Clause | https://github.com/flutter/flutter |
| shared_preferences | 本機儲存資料與設定 | BSD-3-Clause | https://github.com/flutter/packages |
| path_provider | 取得 App 資料夾（存放圖片） | BSD-3-Clause | https://github.com/flutter/packages |
| image_picker | 拍照、從相簿選取圖片 | BSD-3-Clause | https://github.com/flutter/packages |
| file_picker | 選取與儲存 CSV 檔案 | MIT | https://github.com/miguelpruivo/flutter_file_picker |
| share_plus | 分享匯出的 CSV | BSD-3-Clause | https://github.com/fluttercommunity/plus_plugins |
| Material Icons | 介面圖示 | Apache-2.0 | https://github.com/google/material-design-icons |

上表只列出直接使用的項目。這些套件還會引用其他套件（間接相依），它們的完整授權條文由 Flutter 在建置時自動收錄，可在 App 內「設定 › 關於 › 授權條款 › 第三方開放原始碼套件授權」查看全部清單與條文。

The table lists direct dependencies only. Licenses of all packages, including transitive dependencies, are collected by Flutter at build time and shown in the app under Settings › About › License › Open source licenses.

要列出目前確切的版本與間接相依，可在專案資料夾執行：

```bash
fvm flutter pub deps --style=compact
```

## 只在開發時使用、不隨 App 發佈的工具（Development only）

| 項目 | 用途 | 授權 | 來源 |
| --- | --- | --- | --- |
| flutter_test | 單元與畫面測試 | BSD-3-Clause | https://github.com/flutter/flutter |
| flutter_lints | 程式碼規範檢查 | BSD-3-Clause | https://github.com/flutter/packages |
| flutter_launcher_icons | 產生 App 圖示 | MIT | https://github.com/fluttercommunity/flutter_launcher_icons |

## 商店素材（Store assets）

- `store/graphics/` 的主題圖片使用 Noto Sans CJK 字型排版，字型以 SIL Open Font License 1.1 授權（https://github.com/notofonts/noto-cjk）。圖片內只含排版後的文字，未內嵌或散布字型檔。
- App 標誌（倉鼠抱松果）為本專案原創，與程式碼一同以 MIT 授權釋出。
- 標籤圖示庫使用 Unicode 表情符號，由使用者裝置的系統字型顯示，App 未內含表情符號字型。

## 更新本文件

新增或移除套件時，請同步更新本文件與 `lib/legal.dart` 的 `openSourceComponents`（App 內「授權條款」頁的清單）。

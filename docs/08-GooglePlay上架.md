# 08 Google Play 上架

從開發者帳號、簽署、建置，到封閉測試與正式上架的完整步驟。規定截至 2026 年 11 月，送審前請再到 Play Console 確認。

## 時程概覽

| 階段 | 時間 | 說明 |
| --- | --- | --- |
| 開發者帳號註冊與驗證 | 數天 | 個人帳號需身分驗證；機構帳號需 D-U-N-S 編號 |
| 準備素材與表單 | 1–3 天 | 商店文案、圖片、隱私權政策、各項聲明 |
| 內部測試 | 1 天起 | 自己與團隊先裝，不計入正式上架門檻 |
| 封閉測試 | 至少 14 天 | 2023/11/13 後註冊的個人帳號：至少 12 位測試者連續 14 天 |
| 申請正式版存取權與審查 | 約 1 週 | 通過後才能發佈到正式版 |

## 1. 開發者帳號

- 到 [Google Play Console](https://play.google.com/console) 註冊，一次性註冊費。
- **個人帳號**：2023 年 11 月 13 日之後建立的，每個新 App 都要先完成封閉測試（第 7 節）才能申請上架正式版。
- **機構帳號**：需要公司登記與 D-U-N-S 編號，可免除封閉測試門檻。

## 2. App 身分

| 項目 | 本專案 | 說明 |
| --- | --- | --- |
| applicationId | `com.kikulu.pinecone` | `flutter create --org com.kikulu` 產生，上架後**不可更改**。要換請在第一次上傳前改 `android/app/build.gradle.kts` 的 `applicationId` |
| 顯示名稱 | PineCone | `android/app/src/main/AndroidManifest.xml` 的 `android:label` |
| 版本 | `pubspec.yaml` 的 `version: 0.2.0+2` | `+` 前為 versionName，後為 versionCode，每次上傳必須遞增 |
| 圖示 | 倉鼠抱松果（`assets/icon/`） | `fvm dart run flutter_launcher_icons` 產生各尺寸與 Android 自適應圖示 |

## 3. 目標 API 等級

自 2026 年 8 月 31 日起，新 App 與更新必須以 **Android 16（API 36）** 以上為目標（[來源](https://developer.android.com/google/play/requirements/target-sdk)）。

檢查 `android/app/build.gradle.kts`：

```kotlin
defaultConfig {
    targetSdk = flutter.targetSdkVersion   // Flutter 3.47 預設值，建置後確認為 36 以上
}
```

確認方式：`flutter build appbundle` 後，在 Play Console 上傳時會顯示目標 API；或用 Android Studio 的 APK Analyzer 開啟 `.aab`。

## 4. 簽署金鑰

Play 使用「Play App Signing」：你保管**上傳金鑰**，Google 保管實際的 App 簽署金鑰。

### 4.1 產生上傳金鑰（只做一次，妥善備份）

```powershell
keytool -genkey -v -keystore $env:USERPROFILE\upload-keystore.jks `
  -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

`keytool` 在 Android Studio 內附的 JDK：`<Android Studio>\jbr\bin\keytool.exe`。

把 `.jks` 與兩組密碼備份到密碼管理器；遺失上傳金鑰需要向 Google 申請重設。

### 4.2 `android/key.properties`（不進 git）

```properties
storePassword=<金鑰庫密碼>
keyPassword=<金鑰密碼>
keyAlias=upload
storeFile=C:/Users/<你>/upload-keystore.jks
```

### 4.3 `android/app/build.gradle.kts` 加入簽署設定

```kotlin
import java.util.Properties
import java.io.FileInputStream

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    // ...
    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String?
            keyPassword = keystoreProperties["keyPassword"] as String?
            storeFile = keystoreProperties["storeFile"]?.let { file(it) }
            storePassword = keystoreProperties["storePassword"] as String?
        }
    }
    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
        }
    }
}
```

## 5. 建置

```powershell
fvm flutter test
fvm flutter build appbundle --release
# 產出：build\app\outputs\bundle\release\app-release.aab
```

也可以推送 `v*` 標籤，由 GitHub Actions 建置（見 [07 GitHub 發佈](07-GitHub發佈.md)）。

先用 `fvm flutter build apk --release` 產生 APK，裝在實機上把主要流程走一次：記一筆、取消、日曆補記、匯出匯入、單手模式。

## 6. Play Console 設定

建立 App 後，「設定 App」清單需逐項完成：

| 項目 | 本 App 的填法 |
| --- | --- |
| 隱私權政策 | 填公開網址，內容見 [privacy-policy.md](privacy-policy.md) |
| App 存取權 | 所有功能不需登入即可使用 |
| 廣告 | 不含廣告 |
| 內容分級 | 填問卷；無暴力、賭博、使用者互動內容，預期為普遍級 |
| 目標對象 | 建議 18 歲以上（含財務與健康資料，避免兒童相關規範） |
| 資料安全性 | 目前版本資料（含照片）只存在裝置上、不傳送：選「不收集、不分享使用者資料」；v0.3 加入雲端同步後必須更新 |
| 健康應用程式聲明 | 有飲食、運動、睡眠紀錄，依實際功能勾選健身與營養相關類別 |
| 金融功能聲明 | 屬於個人記帳／預算追蹤，不涉及付款、借貸、投資交易 |
| 新聞、政府、COVID 等聲明 | 皆否 |

**商店資訊與各表單的填法**：見 [10 上架審核資料](10-上架審核資料.md)；四種語言文案在 [`store/listing/`](../store/listing/)，圖示與主題圖片在 [`store/graphics/`](../store/graphics/)。

## 7. 測試軌道

1. **內部測試**：最多 100 人，上傳後幾分鐘即可安裝。用來確認安裝、升級、資料保留。
2. **封閉測試**（個人帳號必經）：
   - 至少 **12 位**測試者，選擇加入後**連續 14 天**保持加入
   - 只計算封閉測試軌道的測試者，內部測試不算
   - 測試者需要實際使用，2026 年起審查會檢查使用情形
   - 建議招募 15–20 人，避免有人中途退出
   - 可用 Google 群組或電子郵件名單管理測試者
3. **申請正式版存取權**：填寫測試心得（招募方式、收到的回饋、做了哪些修正）。
4. **正式版**：可先分階段推出（例如 10% → 50% → 100%）。

封閉測試期間正好對應 [ROADMAP](06-路線圖.md) 的 v0.2 封測，可同時收集第 7 天留存與「記一筆」耗時等指標。

## 8. 上架前檢查清單

- [ ] `flutter analyze` 無錯誤、`flutter test` 全數通過
- [ ] applicationId 確定（上架後不能改）
- [ ] versionCode 大於上一版
- [ ] 目標 API 36 以上
- [ ] 正式簽署、`key.properties` 與 `.jks` 未進 git
- [ ] App 圖示、啟動畫面已替換 Flutter 預設圖
- [ ] 實機測試：記一筆、取消、補記、匯出匯入、深色模式、單手模式
- [ ] 隱私權政策網址可公開存取
- [ ] 資料安全性表單與實際行為一致（另外確認 `AndroidManifest.xml` 的 `android:allowBackup`：預設會把 App 資料備份到使用者的 Google 帳戶，決定要保留或關閉，並與隱私權政策說法一致）
- [ ] 商店截圖為最新版畫面

## 來源

- [目標 API 等級規定（Android Developers）](https://developer.android.com/google/play/requirements/target-sdk)
- [新個人開發者帳號的測試規定（Play Console 說明）](https://support.google.com/googleplay/android-developer/answer/14151465)
- [Flutter 官方：建置與發佈 Android App](https://docs.flutter.dev/deployment/android)

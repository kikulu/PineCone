# 07 GitHub 發佈

把專案放上 GitHub，讓 CI 自動檢查每次提交，推送版本標籤時自動產生可上傳 Google Play 的 App Bundle。

## 1. 建立 repo 並推送

```powershell
# 在 GitHub 建立空的 repo（不要勾選 README、.gitignore、License）
git remote add origin https://github.com/<帳號>/life_ledger.git
git push -u origin main
git push origin develop
git push origin --tags
```

建議設為 **Private**，上架前再決定是否公開。

## 2. 提交平台資料夾

`flutter create` 產生的 `android/`、`ios/`、`windows/` 要一併提交，CI 與發佈流程才建置得了：

```powershell
git add android ios windows
git commit -m "chore: 加入平台專案"
git push
```

`.gitignore` 已排除 `key.properties`、`*.jks` 等簽署檔案，**金鑰絕不能進 git**。

## 3. 已附的 GitHub 設定

| 檔案 | 用途 |
| --- | --- |
| `.github/workflows/ci.yml` | push 到 main／develop 與每個 PR：`flutter analyze`、`flutter test` |
| `.github/workflows/release-android.yml` | 推送 `v*` 標籤：測試 → 建置已簽署的 `.aab` → 建立 GitHub Release 並附檔 |
| `.github/ISSUE_TEMPLATE/` | 錯誤回報、功能建議範本 |
| `.github/PULL_REQUEST_TEMPLATE.md` | PR 檢查清單 |
| `CONTRIBUTING.md` | 分支、commit、測試規則 |

CI 使用的 Flutter 版本寫在兩個 workflow 的 `flutter-version`，升級 Flutter 時一起改。

## 4. 設定發佈用的 Secrets

先依 [08 Google Play 上架](08-GooglePlay上架.md) 第 3 節產生上傳金鑰 `upload-keystore.jks`，再把它轉成 base64：

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("upload-keystore.jks")) | Set-Clipboard
```

到 repo 的 **Settings › Secrets and variables › Actions › New repository secret** 新增：

| 名稱 | 內容 |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | 剛剛複製的 base64 字串 |
| `ANDROID_KEYSTORE_PASSWORD` | 金鑰庫密碼 |
| `ANDROID_KEY_ALIAS` | 金鑰別名（例如 `upload`） |
| `ANDROID_KEY_PASSWORD` | 金鑰密碼 |

## 5. 發佈一個版本

```powershell
# 1. 更新 pubspec.yaml 的 version，例如 0.2.0+2（+ 後面是 Android versionCode，每次上傳都要比上次大）
# 2. 在 CHANGELOG.md 把 [Unreleased] 改成 [0.2.0] - 日期
git commit -am "chore(release): v0.2.0"
git tag -a v0.2.0 -m "v0.2.0"
git push origin main --tags
```

Actions 跑完後，在 **Releases** 頁面下載 `app-release.aab`，上傳到 Play Console。

## 6. 分支保護（建議）

**Settings › Branches › Add rule**，對 `main`：
- 要求 PR 才能合併
- 要求 CI（`test`）通過

## 7. 隱私權政策網址

Google Play 要求公開的隱私權政策網址。可以用 GitHub Pages 發佈 [privacy-policy.md](privacy-policy.md)：

1. **Settings › Pages**，Source 選 `main` 分支的 `/docs` 資料夾
2. 網址會是 `https://<帳號>.github.io/life_ledger/privacy-policy`

如果 repo 是 Private，GitHub Pages 需要付費方案；也可以另開一個公開 repo 只放隱私權政策。

## 8. 授權條款

本專案採 **MIT 授權**，全文在根目錄 `LICENSE`，App 內「設定 › 關於 › 授權條款」也可查看。GitHub 會自動辨識並在 repo 首頁顯示「MIT license」。

修改著作權人名稱時，請同時更新 `LICENSE` 與 `lib/legal.dart` 的 `mitLicense`。

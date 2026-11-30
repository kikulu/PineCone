# PineCone：建立（或修復）Android 平台資料夾，可重複執行。
# repo 不含 android/，clone 或解壓後先執行一次：
#   powershell -ExecutionPolicy Bypass -File tool\setup_android.ps1
# 沒有用 fvm 時加 -NoFvm。
param([switch]$NoFvm)

$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)

function Run([string]$exe, [string[]]$argv) {
    Write-Host "> $exe $($argv -join ' ')" -ForegroundColor DarkGray
    & $exe @argv
    if ($LASTEXITCODE -ne 0) { throw "指令失敗（$LASTEXITCODE）：$exe $($argv -join ' ')" }
}
function Flutter([string[]]$argv) { if ($NoFvm) { Run 'flutter' $argv } else { Run 'fvm' (@('flutter') + $argv) } }
function Dart([string[]]$argv) { if ($NoFvm) { Run 'dart' $argv } else { Run 'fvm' (@('dart') + $argv) } }

# 1. android/ 不完整（例如先跑了 flutter_launcher_icons，只產生圖示資料夾）就整個重建
if (-not (Test-Path 'android/app/build.gradle.kts') -and -not (Test-Path 'android/app/build.gradle')) {
    if (Test-Path 'android') {
        Write-Host 'android/ 不完整，刪除後重建' -ForegroundColor Yellow
        Remove-Item -Recurse -Force 'android'
    }
    Flutter @('create', '.', '--org', 'com.kikulu', '--project-name', 'pinecone', '--platforms', 'android')
    if (-not (Test-Path 'android/app/build.gradle.kts') -and -not (Test-Path 'android/app/build.gradle')) {
        throw 'flutter create 沒有產生 android/app/build.gradle.kts，請把上面的輸出回報'
    }
} else {
    Write-Host 'android/ 已存在，只補設定' -ForegroundColor Green
}

# 2. 還原被 flutter create 改動的檔案（test/widget_test.dart 是專案自己的測試，flutter create 不會覆寫）
if (Test-Path '.git') {
    try { git checkout -- pubspec.yaml analysis_options.yaml README.md test/widget_test.dart } catch { Write-Warning "還原檔案失敗：$_" }
}

# 3. 專案與 pub 快取在不同磁碟時 Kotlin 增量編譯會失敗
$gp = 'android/gradle.properties'
if (-not (Select-String -Path $gp -Pattern '^kotlin.incremental=' -Quiet)) {
    Add-Content -Path $gp -Value "`nkotlin.incremental=false"
}

# 專案與 pub 快取在不同磁碟時，Kotlin 有時仍會印出 "Could not close incremental caches / different roots"。
# 最穩的解法是把 pub 快取放到和專案同一個磁碟。
$pubCache = if ($env:PUB_CACHE) { $env:PUB_CACHE } else { Join-Path $env:LOCALAPPDATA 'Pub\Cache' }
$projDrive = [IO.Path]::GetPathRoot((Get-Location).Path)
$pubDrive = [IO.Path]::GetPathRoot($pubCache)
if ($projDrive -and $pubDrive -and ($projDrive.ToUpper() -ne $pubDrive.ToUpper())) {
    Write-Warning "專案在 $projDrive、pub 快取在 $pubDrive（$pubCache）。若建置出現 'different roots' 錯誤，執行："
    Write-Host "  setx PUB_CACHE `"$($projDrive)pub-cache`"   # 之後重開終端機" -ForegroundColor Yellow
    Write-Host '  fvm flutter clean; fvm flutter pub get' -ForegroundColor Yellow
}

# 4. App 名稱
$mf = 'android/app/src/main/AndroidManifest.xml'
$xml = Get-Content -Raw -Encoding UTF8 $mf
if ($xml -match 'android:label="pinecone"') {
    [IO.File]::WriteAllText((Resolve-Path $mf), ($xml -replace 'android:label="pinecone"', 'android:label="PineCone"'))
}

# 5. 套件與 App 圖示
Flutter @('pub', 'get')
Dart @('run', 'flutter_launcher_icons')

# 5b. 確認 App 圖示真的產生了（沒產生時手機上會是 Flutter 預設圖示）
$res = 'android/app/src/main/res'
$adaptive = Join-Path $res 'mipmap-anydpi-v26/ic_launcher.xml'
$fg = Get-ChildItem -Path $res -Recurse -Filter 'ic_launcher_foreground.png' -ErrorAction SilentlyContinue
if (-not (Test-Path $adaptive) -or -not $fg) {
    Write-Warning 'App 圖示沒有產生（找不到自適應圖示）。請確認上面 flutter_launcher_icons 沒有錯誤，再執行一次：'
    Write-Host '  fvm dart run flutter_launcher_icons' -ForegroundColor Yellow
} else {
    Write-Host 'App 圖示已產生。手機上若仍是舊圖示：先解除安裝 App 再安裝新的 APK（桌面會快取圖示）' -ForegroundColor Green
}

# 6. 檢查
$gradle = Get-Content -Raw (Get-ChildItem 'android/app/build.gradle*' | Select-Object -First 1)
if ($gradle -notmatch 'com\.kikulu\.pinecone') { Write-Warning 'build.gradle 裡找不到 com.kikulu.pinecone，請檢查 namespace 與 applicationId' }
if (-not (Test-Path 'android/key.properties')) {
    Write-Host '提醒：上架用的簽署要放 android/key.properties 與 .jks，並在 build.gradle.kts 加 signingConfigs（docs/08 第 4.3 節）' -ForegroundColor Yellow
}
Write-Host ''
Write-Host '完成。建置：fvm flutter build apk --release --target-platform android-arm64' -ForegroundColor Green
Write-Host '建議把 android/ 提交進 git：git add android; git commit -m "chore: 加入 Android 平台專案"' -ForegroundColor Green

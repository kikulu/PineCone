# PineCone：一鍵建置 Android 安裝檔，不需要任何確認，可重複執行。
#
#   build.cmd                  建置 arm64 的 release APK（一般手機）
#   build.cmd -Aab             建置上架用的 .aab
#   build.cmd -Clean           先清除建置快取（遇到奇怪的編譯錯誤時）
#   build.cmd -Install         建置後用 adb 安裝到接著 USB 的手機（覆蓋安裝，資料保留）
#   build.cmd -NoFvm           沒有用 fvm 時
#
# 會自動做的事：
#   1. 套件快取和專案不在同一個磁碟時，這次執行改用專案磁碟的 pub-cache（避開 Kotlin「different roots」錯誤）
#   2. android/ 不存在或不完整 → 執行 tool\setup_android.ps1 重建（含 App 名稱、圖示）
#   3. 下載套件；App 圖示沒產生過就產生
#   4. 建置，成品複製到 dist\PineCone-<版本>-arm64.apk（或 .aab）
param([switch]$Aab, [switch]$Clean, [switch]$Install, [switch]$NoFvm)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root
$started = Get-Date

function Step([string]$text) { Write-Host ''; Write-Host "== $text" -ForegroundColor Cyan }
function Run([string]$exe, [string[]]$argv) {
    Write-Host "> $exe $($argv -join ' ')" -ForegroundColor DarkGray
    & $exe @argv
    if ($LASTEXITCODE -ne 0) { throw "指令失敗（$LASTEXITCODE）：$exe $($argv -join ' ')" }
}
function Flutter([string[]]$argv) { if ($NoFvm) { Run 'flutter' $argv } else { Run 'fvm' (@('flutter') + $argv) } }
function Dart([string[]]$argv) { if ($NoFvm) { Run 'dart' $argv } else { Run 'fvm' (@('dart') + $argv) } }

try {
    # 1. 套件快取放到專案所在的磁碟（只影響這次執行，不改系統設定）
    Step '套件快取'
    $pubCache = if ($env:PUB_CACHE) { $env:PUB_CACHE } else { Join-Path $env:LOCALAPPDATA 'Pub\Cache' }
    $projDrive = [IO.Path]::GetPathRoot($root).ToUpper()
    if ([IO.Path]::GetPathRoot($pubCache).ToUpper() -ne $projDrive) {
        $env:PUB_CACHE = Join-Path $projDrive 'pub-cache'
        Write-Host "專案在 $projDrive，這次改用 $env:PUB_CACHE（原本 $pubCache）"
        Write-Host "想永久使用：setx PUB_CACHE `"$env:PUB_CACHE`"，再重開 VS Code" -ForegroundColor DarkGray
    } else {
        Write-Host "使用 $pubCache"
    }

    # 2. Android 平台資料夾
    Step 'Android 專案'
    $gradleFile = @('android/app/build.gradle.kts', 'android/app/build.gradle') | Where-Object { Test-Path $_ } | Select-Object -First 1
    $iconsOk = (Test-Path 'android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml') -and
               [bool](Get-ChildItem 'android/app/src/main/res' -Recurse -Filter 'ic_launcher_foreground.png' -ErrorAction SilentlyContinue)
    if (-not $gradleFile) {
        Write-Host 'android/ 不存在或不完整，執行 tool\setup_android.ps1'
        & (Join-Path $PSScriptRoot 'setup_android.ps1') -NoFvm:$NoFvm
    } else {
        Write-Host 'android/ 已存在'
        # 3. 套件與圖示
        Step '套件與 App 圖示'
        Flutter @('pub', 'get')
        if (-not $iconsOk) { Dart @('run', 'flutter_launcher_icons') } else { Write-Host 'App 圖示已存在' }
    }

    # 清除快取（選用）
    if ($Clean) {
        Step '清除建置快取'
        if (Test-Path 'android/gradlew.bat') {
            Push-Location android
            try { & .\gradlew.bat --stop | Out-Host } finally { Pop-Location }
        }
        Flutter @('clean')
        Flutter @('pub', 'get')
    }

    # 4. 建置
    $version = ((Select-String -Path 'pubspec.yaml' -Pattern '^version:\s*(\S+)').Matches[0].Groups[1].Value) -replace '\+.*$', ''
    New-Item -ItemType Directory -Force -Path 'dist' | Out-Null
    if ($Aab) {
        Step "建置 .aab（v$version）"
        Flutter @('build', 'appbundle', '--release')
        $src = 'build/app/outputs/bundle/release/app-release.aab'
        $dst = "dist/PineCone-$version.aab"
    } else {
        Step "建置 APK（v$version，arm64）"
        Flutter @('build', 'apk', '--release', '--target-platform', 'android-arm64')
        $src = 'build/app/outputs/flutter-apk/app-release.apk'
        $dst = "dist/PineCone-$version-arm64.apk"
    }
    if (-not (Test-Path $src)) { throw "建置完成但找不到成品：$src" }
    Copy-Item $src $dst -Force
    $mb = [math]::Round((Get-Item $dst).Length / 1MB, 1)

    # 安裝（選用）
    if ($Install -and -not $Aab) {
        Step '安裝到手機'
        $adb = Get-Command adb -ErrorAction SilentlyContinue
        if (-not $adb -and $env:LOCALAPPDATA) {
            $guess = Join-Path $env:LOCALAPPDATA 'Android\Sdk\platform-tools\adb.exe'
            if (Test-Path $guess) { $adb = Get-Item $guess }
        }
        if (-not $adb) {
            Write-Warning '找不到 adb：請把 APK 傳到手機手動安裝'
        } else {
            $adbPath = if ($adb.Source) { $adb.Source } else { $adb.FullName }
            $out = & $adbPath install -r $dst 2>&1 | Out-String
            Write-Host $out
            if ($out -match 'INSTALL_FAILED_UPDATE_INCOMPATIBLE') {
                Write-Warning '手機上的版本簽章不同，無法覆蓋。請在手機上先解除安裝 PineCone（會刪除 App 內資料，先在 App 裡匯出備份），再執行一次。'
            } elseif ($out -notmatch 'Success') {
                Write-Warning '安裝沒有成功：確認手機已接上 USB 並允許 USB 偵錯（adb devices 看得到裝置）'
            }
        }
    }

    $secs = [int]((Get-Date) - $started).TotalSeconds
    Write-Host ''
    Write-Host "完成（$secs 秒）：$dst（$mb MB）" -ForegroundColor Green
    if (-not $Aab) { Write-Host '手機上圖示沒更新時：先解除安裝舊版再安裝（桌面會快取圖示）' -ForegroundColor DarkGray }
    exit 0
} catch {
    Write-Host ''
    Write-Host "失敗：$_" -ForegroundColor Red
    Write-Host '常見處理：build.cmd -Clean 再試一次；仍失敗請把上面的錯誤貼給開發者。' -ForegroundColor Yellow
    exit 1
}

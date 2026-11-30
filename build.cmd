@echo off
rem PineCone one-click build: build.cmd [-Aab] [-Clean] [-Install] [-NoFvm]  (see tool\build_apk.ps1)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tool\build_apk.ps1" %*
exit /b %ERRORLEVEL%

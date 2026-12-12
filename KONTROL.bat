@echo off
setlocal
cd /d "%~dp0"
echo Hector Futbol proje kontrolu
echo Proje: %CD%
if not exist "HectorFutbol.csproj" echo [YOK] HectorFutbol.csproj
if not exist "Installer\HectorFutbol.iss" echo [YOK] Installer\HectorFutbol.iss
if not exist "InstallWebView2.ps1" echo [YOK] InstallWebView2.ps1
if exist "publish\HectorFutbol.exe" (echo [VAR] publish\HectorFutbol.exe) else (echo [BILGI] publish\HectorFutbol.exe henuz yok - build_windows.bat calistirin)
pause

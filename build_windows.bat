@echo off
setlocal EnableExtensions
cd /d "%~dp0"

title Hector Futbol - Derle ve Setup Olustur
set "PROJECT=%~dp0HectorFutbol.csproj"
set "PUBLISH=%~dp0publish"
set "ISS=%~dp0Installer\HectorFutbol.iss"
set "SETUP_OUT=%~dp0Installer\Output"

echo.
echo  ==============================================
echo       HECTOR FUTBOL - OTOMATIK KURULUM
echo  ==============================================
echo.

if not exist "%PROJECT%" (
  echo [HATA] HectorFutbol.csproj bulunamadi.
  echo Bu BAT dosyasi proje klasorunun icinde olmali.
  goto :fail
)

where dotnet >nul 2>nul
if errorlevel 1 (
  echo [HATA] .NET SDK bulunamadi.
  echo .NET 8 SDK kurun: https://dotnet.microsoft.com/download/dotnet/8.0
  goto :fail
)

dotnet --list-sdks | findstr /b "8." >nul
if errorlevel 1 (
  echo [HATA] .NET 8 SDK bulunamadi. Sadece Runtime yeterli degil.
  echo .NET 8 SDK kurun: https://dotnet.microsoft.com/download/dotnet/8.0
  goto :fail
)

echo [0/4] API anahtari kontrol ediliyor...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0GenerateSecret.ps1" -Root "%~dp0."
if errorlevel 1 goto :fail

echo [1/4] NuGet paketleri geri yukleniyor...
dotnet restore "%PROJECT%"
if errorlevel 1 goto :fail

echo.
echo [2/4] Windows x64 uygulamasi publish ediliyor...
if exist "%PUBLISH%" rmdir /s /q "%PUBLISH%"
dotnet publish "%PROJECT%" -c Release -r win-x64 --self-contained true -p:PublishSingleFile=false -o "%PUBLISH%"
if errorlevel 1 goto :fail

if not exist "%PUBLISH%\HectorFutbol.exe" (
  echo [HATA] Publish islemi bitti ama HectorFutbol.exe olusmadi.
  echo Publish klasoru: "%PUBLISH%"
  goto :fail
)

echo.
echo [3/4] Publish dosyalari kontrol edildi:
echo "%PUBLISH%\HectorFutbol.exe"
dir "%PUBLISH%\HectorFutbol.exe"

if not exist "%ISS%" (
  echo [HATA] Inno Setup betigi bulunamadi: "%ISS%"
  goto :fail
)

echo.
echo [4/4] Inno Setup Compiler araniyor...
set "ISCC="
for /f "delims=" %%I in ('where ISCC.exe 2^>nul') do set "ISCC=%%I"
if not defined ISCC if exist "%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe" set "ISCC=%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe"
if not defined ISCC if exist "%ProgramFiles%\Inno Setup 6\ISCC.exe" set "ISCC=%ProgramFiles%\Inno Setup 6\ISCC.exe"
if not defined ISCC if exist "%ProgramFiles(x86)%\Inno Setup 7\ISCC.exe" set "ISCC=%ProgramFiles(x86)%\Inno Setup 7\ISCC.exe"
if not defined ISCC if exist "%ProgramFiles%\Inno Setup 7\ISCC.exe" set "ISCC=%ProgramFiles%\Inno Setup 7\ISCC.exe"

if not defined ISCC (
  echo [UYARI] Inno Setup Compiler bulunamadi.
  echo Derleme basarili. Simdi su dosyayi Inno Setup ile acip Compile yapin:
  echo "%ISS%"
  start "" "%ISS%"
  goto :success_no_setup
)

if not exist "%SETUP_OUT%" mkdir "%SETUP_OUT%"
"%ISCC%" "%ISS%"
if errorlevel 1 goto :fail

if not exist "%SETUP_OUT%\HectorFutbol_Setup.exe" (
  echo [HATA] Inno Setup tamamlandi ancak Setup.exe beklenen yerde yok.
  goto :fail
)

echo.
echo  ==============================================
echo   BASARILI! SETUP HAZIR:
echo   "%SETUP_OUT%\HectorFutbol_Setup.exe"
echo  ==============================================
pause
exit /b 0

:success_no_setup
echo.
echo [TAMAM] Uygulama publish edildi. Inno Setup ile Compile yapmaniz gerekiyor.
pause
exit /b 0

:fail
echo.
echo [BASARISIZ] Yukaridaki hata mesajini kontrol edin.
echo Publish klasoru: "%PUBLISH%"
pause
exit /b 1

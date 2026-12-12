#define MyAppName "Hector Futbol"
#define MyAppVersion "1.2.1"
#define MyAppPublisher "Hector Futbol"
#define MyAppExeName "HectorFutbol.exe"
#define PublishDir AddBackslash(SourcePath) + "..\publish"

[Setup]
AppId={{B82A2C5F-6F2E-4E92-AF22-2D17B6E36F81}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={autopf}\Hector Futbol
DefaultGroupName={#MyAppName}
OutputDir=Output
OutputBaseFilename=HectorFutbol_Setup
ArchitecturesAllowed=x64
ArchitecturesInstallIn64BitMode=x64
PrivilegesRequired=admin
DisableProgramGroupPage=yes
UninstallDisplayIcon={app}\{#MyAppExeName}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
SetupLogging=yes

[Languages]
Name: "turkish"; MessagesFile: "compiler:Languages\Turkish.isl"

[Tasks]
Name: "desktopicon"; Description: "Masaüstüne kısayol oluştur"; GroupDescription: "Ek görevler:"; Flags: checkedonce

[Files]
Source: "{#PublishDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#SourcePath}\..\InstallWebView2.ps1"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\Hector Futbol"; Filename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"
Name: "{autodesktop}\Hector Futbol"; Filename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"; Tasks: desktopicon

[Run]
Filename: "powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\InstallWebView2.ps1"""; StatusMsg: "Microsoft WebView2 bileşeni hazırlanıyor..."; Flags: runhidden waituntilterminated; Check: NeedsWebView2
Filename: "{app}\{#MyAppExeName}"; Description: "Hector Futbol'u başlat"; Flags: nowait postinstall skipifsilent

[Code]
function WebView2Version(Root: Integer; const SubKey: String): Boolean;
var
  V: String;
begin
  Result := RegQueryStringValue(Root, SubKey, 'pv', V) and (V <> '') and (V <> '0.0.0.0');
end;

function NeedsWebView2: Boolean;
begin
  Result := not (
    WebView2Version(HKLM32, 'SOFTWARE\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}') or
    WebView2Version(HKCU, 'Software\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}'));
end;

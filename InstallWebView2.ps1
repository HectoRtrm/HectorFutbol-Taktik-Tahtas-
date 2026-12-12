$ErrorActionPreference = "Stop"
$installer = Join-Path $env:TEMP "Hector-WebView2-Evergreen.exe"
try {
    # Microsoft official Evergreen Bootstrapper. Safe to run when runtime is already installed.
    Invoke-WebRequest -Uri "https://go.microsoft.com/fwlink/p/?LinkId=2124703" -OutFile $installer -UseBasicParsing
    $p = Start-Process -FilePath $installer -ArgumentList "/silent", "/install" -Wait -PassThru
    if ($p.ExitCode -ne 0 -and $p.ExitCode -ne 3010) {
        throw "WebView2 Runtime kurulum kodu: $($p.ExitCode)"
    }
} finally {
    if (Test-Path $installer) { Remove-Item $installer -Force }
}

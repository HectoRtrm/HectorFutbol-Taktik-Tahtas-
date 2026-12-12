# api_key.txt içindeki anahtarı okuyup Secret.g.cs üretir (düz metin olarak gömülmez).
param([string]$Root = $PSScriptRoot)
$keyFile = Join-Path $Root "api_key.txt"
$out = Join-Path $Root "Secret.g.cs"

if (-not (Test-Path $keyFile)) {
    if (Test-Path $out) { Remove-Item $out -Force }
    Write-Host "[BILGI] api_key.txt yok, anahtar gomulmedi."
    exit 0
}

$key = (Get-Content $keyFile -Raw).Trim()
if ([string]::IsNullOrWhiteSpace($key)) { Write-Host "[HATA] api_key.txt bos."; exit 1 }

$plain = [System.Text.Encoding]::UTF8.GetBytes($key)
$mask  = New-Object byte[] 32
[System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($mask)
$enc = New-Object byte[] $plain.Length
for ($i = 0; $i -lt $plain.Length; $i++) { $enc[$i] = $plain[$i] -bxor $mask[$i % $mask.Length] }

function ToArr($b) { ($b | ForEach-Object { "0x{0:X2}" -f $_ }) -join "," }

$cs = @"
// Otomatik uretildi. GitHub'a GONDERME.
namespace HectorFutbol;
internal static class SecretStore
{
    private static readonly byte[] A = { $(ToArr $enc) };
    private static readonly byte[] B = { $(ToArr $mask) };
    public static string Get()
    {
        var r = new byte[A.Length];
        for (int i = 0; i < A.Length; i++) r[i] = (byte)(A[i] ^ B[i % B.Length]);
        return System.Text.Encoding.UTF8.GetString(r);
    }
}
"@
Set-Content -Path $out -Value $cs -Encoding UTF8
Write-Host "[OK] Anahtar uygulamaya gomulecek (Secret.g.cs)."

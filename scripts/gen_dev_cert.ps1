# 生成本地自签代码签名证书（用于 MSIX 侧载测试 / 本地分发）。
# 产出：build/certs/kedao_dev.pfx（含私钥，已 gitignore）、build/certs/kedao_dev.cer（公钥）。
# 用法：powershell -NoProfile -ExecutionPolicy Bypass -File scripts\gen_dev_cert.ps1
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$certDir = Join-Path $root 'build\certs'
New-Item -ItemType Directory -Force -Path $certDir | Out-Null
$pwdFile = Join-Path $certDir 'password.txt'
if (-not (Test-Path $pwdFile)) {
    $chars = 'abcdefghijkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789'
    $plain = -join (1..20 | ForEach-Object { $chars[(Get-Random -Maximum $chars.Length)] })
    Set-Content -Path $pwdFile -Value $plain -Encoding ascii
}
$plain = (Get-Content $pwdFile -Raw).Trim()

$subject = 'CN=Kedao Dev'
$cert = Get-ChildItem Cert:\CurrentUser\My -CodeSigningCert |
    Where-Object { $_.Subject -eq $subject } | Select-Object -First 1
if (-not $cert) {
    $cert = New-SelfSignedCertificate -Type CodeSigningCert -Subject $subject `
        -FriendlyName 'Kedao Dev (MSIX self-signed)' -KeyAlgorithm RSA -KeyLength 2048 `
        -HashAlgorithm SHA256 -KeyUsage DigitalSignature -KeyExportPolicy Exportable `
        -NotAfter (Get-Date).AddYears(3) -CertStoreLocation Cert:\CurrentUser\My
    Write-Output "created new certificate"
} else {
    Write-Output "reusing existing certificate"
}

$sec = ConvertTo-SecureString -String $plain -AsPlainText -Force
Export-PfxCertificate -Cert $cert -FilePath (Join-Path $certDir 'kedao_dev.pfx') -Password $sec | Out-Null
Export-Certificate -Cert $cert -FilePath (Join-Path $certDir 'kedao_dev.cer') | Out-Null

Write-Output ("THUMB=" + $cert.Thumbprint)
Write-Output ("SUBJECT=" + $cert.Subject)
Write-Output ("NOTBEFORE=" + $cert.NotBefore.ToString('yyyy-MM-dd'))
Write-Output ("NOTAFTER=" + $cert.NotAfter.ToString('yyyy-MM-dd'))

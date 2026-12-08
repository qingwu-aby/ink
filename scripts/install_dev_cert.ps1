# 把自签代码签名证书装进「本机」受信任存储（MSIX 侧载校验用的是机器级存储，
# 当前用户存储不生效，会报 0x800B0109）。需要管理员权限，UAC 会弹框。
# 用法：右键「以管理员身份运行 PowerShell」后执行
#   powershell -NoProfile -ExecutionPolicy Bypass -File scripts\install_dev_cert.ps1
param(
    [string]$Cer = "$PSScriptRoot\..\build\certs\kedao_dev.cer",
    [string]$Msix = "$PSScriptRoot\..\build\windows\x64\runner\Release\kedao.msix"
)
$ErrorActionPreference = 'Stop'
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) { throw '需要管理员权限：请以管理员身份运行 PowerShell 再执行本脚本。' }
if (-not (Test-Path $Cer)) { throw "找不到证书：$Cer（先跑 scripts\gen_dev_cert.ps1）" }

$cer = (Resolve-Path $Cer).Path
certutil -addstore root $cer | Out-Null
certutil -addstore TrustedPeople $cer | Out-Null
Write-Output "证书已装入 本机\受信任的根证书颁发机构 与 本机\受信任人：$cer"

if (Test-Path $Msix) {
    $msix = (Resolve-Path $Msix).Path
    Write-Output "开始安装 MSIX：$msix"
    Add-AppxPackage -Path $msix -ForceApplicationShutdown
    Get-AppxPackage -Name 'com.kedao.mopu' | Select-Object Name, Version, PackageFullName, InstallLocation | Format-List
    Write-Output '安装完成。'
} else {
    Write-Output "（未找到 MSIX：$Msix，只装了证书）"
}

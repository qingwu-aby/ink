# 在本机调试运行 Windows 桌面版
#
# 用法（PowerShell）：
#   powershell -ExecutionPolicy Bypass -File scripts\run_windows.ps1
#   额外参数直接透传： ... -File scripts\run_windows.ps1 --release
#   -NoMirror：直连 pub.dev，不走国内镜像

param(
  [string]$Flutter = $env:FLUTTER_ROOT,
  [switch]$NoMirror,
  [Parameter(ValueFromRemainingArguments = $true)]
  [string[]]$Extra
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

# Flutter 位置：优先 -Flutter 参数 / FLUTTER_ROOT，其次 PATH 里的 flutter
if (-not $Flutter) {
  $cmd = Get-Command flutter -ErrorAction SilentlyContinue
  if ($cmd) {
    $Flutter = Split-Path -Parent (Split-Path -Parent $cmd.Source)
  }
}
if (-not $Flutter -or -not (Test-Path (Join-Path $Flutter "bin\flutter.bat"))) {
  throw "找不到 Flutter：$Flutter。用 -Flutter 指定 SDK 目录，或把 flutter 加进 PATH。"
}
$env:Path = "$Flutter\bin;$env:Path"
# 国内网络默认走镜像；能直连 pub.dev 的传 -NoMirror 跳过。
if (-not $NoMirror) {
  $env:PUB_HOSTED_URL = "https://pub.flutter-io.cn"
  $env:FLUTTER_STORAGE_BASE_URL = "https://storage.flutter-io.cn"
}

& flutter run -d windows @Extra

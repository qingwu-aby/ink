# 构建 Windows 桌面版（Release + MSIX）
#
# 用法（PowerShell）：
#   powershell -ExecutionPolicy Bypass -File scripts\build_windows.ps1
#   powershell -ExecutionPolicy Bypass -File scripts\build_windows.ps1 -SkipMsix
#   powershell -ExecutionPolicy Bypass -File scripts\build_windows.ps1 -Flutter "C:\flutter"
#   powershell -ExecutionPolicy Bypass -File scripts\build_windows.ps1 -NoMirror   # 直连 pub.dev，不走国内镜像
#
# 前置：Visual Studio 2022 且勾选「使用 C++ 的桌面开发」工作负载。

param(
  [string]$Flutter = $env:FLUTTER_ROOT,
  [switch]$SkipMsix,
  [switch]$NoMirror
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

# 国内网络默认走镜像；能直连 pub.dev 的传 -NoMirror 跳过，或自行删掉这两行。
if (-not $NoMirror) {
  $env:PUB_HOSTED_URL = "https://pub.flutter-io.cn"
  $env:FLUTTER_STORAGE_BASE_URL = "https://storage.flutter-io.cn"
}

& flutter --version
& flutter pub get
& flutter build windows --release
if ($LASTEXITCODE -ne 0) { throw "flutter build windows 失败" }

$release = Join-Path $root "build\windows\x64\runner\Release"
Write-Host ""
Write-Host "桌面二进制：$release\kedao.exe"

if (-not $SkipMsix) {
  & (Join-Path $Flutter "bin\cache\dart-sdk\bin\dart.exe") run msix:create
  if ($LASTEXITCODE -ne 0) {
    Write-Warning "MSIX 打包失败。常见原因："
    Write-Warning "  1) 未配置 publisher/证书 —— 见 docs/WINDOWS.md 的「本地安装」一节"
    Write-Warning "  2) 上一次构建的进程还在运行，先关掉 kedao.exe"
    exit $LASTEXITCODE
  }
  Write-Host "MSIX：build\windows\x64\runner\Release\kedao.msix（未签名，供商店上传；本地试装见 docs\WINDOWS.md）"
}

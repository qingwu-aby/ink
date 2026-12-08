# 用目录联接（junction）替代插件符号链接。
#
# 背景：Flutter 在 Windows 上构建带插件的应用时，会把每个插件链接到
# windows/flutter/ephemeral/.plugin_symlinks/<插件名>。创建符号链接需要
# 「开发者模式」或管理员权限；普通用户/CI 上会直接报
#   Building with plugins requires symlink support.
# 目录联接（mklink /J）不需要任何特权，Flutter 的工具链把它识别为链接并沿用，
# 因此可以用它兜底。
#
# 用法：
#   powershell -ExecutionPolicy Bypass -File scripts\fix_plugin_junctions.ps1
# 说明：每次新增/升级插件后需要重跑一次；有开发者模式时不需要这个脚本。

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$deps = Join-Path $root ".flutter-plugins-dependencies"
if (-not (Test-Path $deps)) {
  throw "找不到 .flutter-plugins-dependencies，先跑 flutter pub get"
}

$json = Get-Content $deps -Raw -Encoding UTF8 | ConvertFrom-Json
$plugins = @($json.plugins.windows)
if ($plugins.Count -eq 0) {
  Write-Host "没有 Windows 插件，无需处理。"
  exit 0
}

$dir = Join-Path $root "windows\flutter\ephemeral\.plugin_symlinks"
New-Item -ItemType Directory -Force -Path $dir | Out-Null

foreach ($p in $plugins) {
  $name = $p.name
  $target = [System.IO.Path]::GetFullPath($p.path)
  $link = Join-Path $dir $name

  if (Test-Path $link) {
    $item = Get-Item $link -Force
    $current = $null
    if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
      $current = $item.Target
      if ($current -is [array]) { $current = $current[0] }
    }
    if ($current -and ([System.IO.Path]::GetFullPath($current)) -eq $target) {
      Write-Host "  = $name"
      continue
    }
    # 删掉旧链接/旧目录。junction 用 rmdir 删，不碰目标内容。
    cmd /c rmdir "$link" 2>$null | Out-Null
    if (Test-Path $link) { Remove-Item $link -Recurse -Force }
  }

  cmd /c mklink /J "$link" "$target" | Out-Null
  if (-not (Test-Path $link)) { throw "创建 junction 失败：$name -> $target" }
  Write-Host "  + $name"
}

Write-Host "完成：$($plugins.Count) 个 Windows 插件已用 junction 就位。"
Write-Host "接下来可以 flutter build windows / flutter run -d windows。"

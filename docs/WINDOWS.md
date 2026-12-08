# Windows 桌面版：构建、打包与商店上架

这个仓库最初是 Flutter 移动端应用，`windows/` 是补齐出来的原生桌面壳。本文写清楚
**它做了什么、怎么构建、怎么打成 MSIX、以及上架 Microsoft Store 需要哪些材料**。

## 1. 桌面版做了什么

| 方面 | 行为 |
| --- | --- |
| 窗口 | 标题「可道 · 长篇小说工作台」；首屏 1360×900，按工作区居中（避开任务栏）；最小 1024×680（随 DPI 缩放） |
| 单实例 | 命名互斥量 `Local\KedaoMopu.SingleInstance`；重复启动会唤起已有窗口，不会开第二个进程抢 SQLite |
| 标题栏主题 | `DwmSetWindowAttribute(DWMWA_USE_IMMERSIVE_DARK_MODE)` 跟随系统深浅色；`WM_SETTINGCHANGE` 时实时刷新 |
| 字体 | 界面 Segoe UI（回退 Microsoft YaHei UI）；正文宋体（SimSun） |
| 快捷键 | `Ctrl+1..5` 切标签页、`Ctrl+F` 检索正文（macOS 自动换成 Cmd） |
| 滚动 | 桌面端去掉 Material 的 overscroll 光晕 |
| 数据 | `%APPDATA%\Kedao\Mopu\mopu.sqlite`（`lib/data/db/database_location.dart` 显式指向应用支持目录，并自动建目录；移动端仍用文档目录，老书不丢）。受限环境可用环境变量 `KEDAO_DATA_DIR` 覆盖 |

这些改动都落在 `windows/runner/`（C++，无额外 Dart 依赖）和
`lib/core/input/app_shortcuts.dart`、`lib/core/theme/`、`lib/app.dart`。

> 版本资源在 `windows/runner/Runner.rc`：`ProductName=Mopu`、`CompanyName=Kedao`。
> **改了这两个值，数据目录也会跟着变**——老用户的书会"消失"在旧目录里，升级时需要注意。

## 2. 环境要求

- Windows 10 1809+ / Windows 11
- **Visual Studio 2022**，安装时勾选 **「使用 C++ 的桌面开发」** 与 **「C++ ATL for v143」**
  （前者编译 runner 与大多数插件；ATL 是 `flutter_secure_storage_windows` 需要的，缺了会报
  `atlstr.h` 找不到。不需要 UWP/WinUI 模板）。
  只有 VS Build Tools 也行，但需要 `Microsoft.VisualStudio.Workload.VCTools` 与 ATL 组件：
  ```powershell
  winget install --id Microsoft.VisualStudio.2022.BuildTools --override `
    "--quiet --wait --norestart --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended `
     --add Microsoft.VisualStudio.Component.VC.ATL --add Microsoft.VisualStudio.Component.VC.ATLMFC"
  ```
- Flutter 3.50.2 stable（Dart 3.14.2）。版本记录在 `.metadata`，别用更老的 SDK 打开这个工程。
- 运行期依赖 **VC++ 2015-2022 运行库**（`vcruntime140.dll` 等）。开发机装了 VS 就有；
  分发给普通用户时要么让安装包带上 VC++ Redistributable，要么在 MSIX 里声明对应依赖包。

检查：

```powershell
flutter doctor -v      # 看 Visual Studio 那一行是否 OK（不是"Visual Studio - develop Windows apps"就说明工作负载没装）
```

## 3. 构建与运行

```powershell
# 仓库自带脚本（内部会拼好 PATH 和国内镜像，可改 -Flutter 指向你的 SDK）
powershell -ExecutionPolicy Bypass -File scripts\run_windows.ps1
powershell -ExecutionPolicy Bypass -File scripts\build_windows.ps1            # Release + MSIX
powershell -ExecutionPolicy Bypass -File scripts\build_windows.ps1 -SkipMsix  # 只要 exe
```

手动等价命令：

```powershell
flutter pub get
dart run build_runner build --delete-conflicting-outputs
# 若没有开「开发者模式」，先跑一次（普通用户无法创建符号链接）：
powershell -ExecutionPolicy Bypass -File scripts\fix_plugin_junctions.ps1
flutter build windows --release
# 产物：build\windows\x64\runner\Release\kedao.exe（整个 Release 目录要一起分发）
```

自测顺序建议：`flutter analyze --no-fatal-infos` → `flutter test` → 运行 exe 手动点一遍
书架 / 概览 / 图谱 / 正文 / 校对 / 备份。

> 实测记录（2026-12-08，Flutter 3.50.2 / Dart 3.14.2）：整套流程可跑通，
> `flutter analyze` 0 issue、`flutter test` 227 个用例全绿、release 构建约 55s、
> `kedao.msix` 约 21MB。首次构建需要联网（`flutter pub get` 会拉插件原生代码）。

## 4. MSIX 打包

`pubspec.yaml` 里已有 `msix` 依赖与 `msix_config`：

```yaml
msix_config:
  display_name: 可道 · 长篇小说工作台
  publisher_display_name: Kedao
  identity_name: com.kedao.mopu
  msix_version: 1.1.0.0
  logo_path: assets/icon/app_icon.png
  capabilities: internetClient
```

打包：

```powershell
dart run msix:create
# 产物：build\windows\x64\runner\Release\kedao.msix（未签名，21MB 左右）
```

默认产出的 MSIX **是未签名的**——这正是提交商店需要的形态（商店会用微软证书重签）。
如果只是本机/同事试装，见下面「本地安装（自签证书）」。

### 4.1 本地安装（自签证书，已实测通过）

资源库自带两条脚本，覆盖「生成证书 → 装进本机信任 → 签名 + 安装」：

```powershell
# 1) 生成自签代码签名证书（当前用户证书库，有效期 3 年）
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\gen_dev_cert.ps1
#    产出 build\certs\kedao_dev.pfx（含私钥，已 gitignore）
#         build\certs\kedao_dev.cer（公钥，可分发）
#         build\certs\password.txt（pfx 口令，已 gitignore）

# 2) 用该证书打包并签名（publisher 必须与证书 Subject 一致，目前是 CN=Kedao Dev）
dart run msix:create --certificate-path build\certs\kedao_dev.pfx `
                     --certificate-password (Get-Content build\certs\password.txt)

# 3) 把公钥证书装进「本机」信任存储，并安装 MSIX（需管理员，会弹 UAC）
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\install_dev_cert.ps1
```

关键点（踩过的坑）：

- **证书必须装进机器级存储**（`LocalMachine\Root` + `LocalMachine\TrustedPeople`）。
  只装 `CurrentUser` 会报 `0x800B0109 已处理证书链，但是在不受信任提供程序信任的根证书中终止`
  ——MSIX 的签名校验只看机器级证书链。
- 清单里的 `Publisher` 必须与证书 Subject **逐字符一致**，否则报 `0x800B0109` / `0x80073CFF`。
  仓库里 `msix_config.publisher` 固定为 `CN=Kedao Dev`，与脚本生成的证书匹配。
- 上架商店时必须把 publisher 换成 Partner Center 预留值（见 §5.1），
  可临时用 `dart run msix:create --publisher "CN=你的发布者, O=公司, ..."` 覆盖，不要改仓库默认值。
- 自签证书只对装了它的机器有效，**别拿去分发给别人**；对外分发仍应使用 OV/EV 证书或商店包。

### 4.2 正式分发

把证书换成你自己的代码签名证书（EV / OV 均可）：

```yaml
msix_config:
  certificate_path: build\certs\kedao.pfx
  certificate_password: ${CERT_PASSWORD}   # 用环境变量注入，别提交密码
```

或者直接用 `signtool` 对 `kedao.msix` 做 SHA256 签名 + 时间戳：

```powershell
signtool sign /fd SHA256 /a /f build\certs\kedao.pfx /p $env:CERT_PASSWORD `
  /tr http://timestamp.digicert.com /td SHA256 build\windows\x64\runner\Release\kedao.msix
```

## 5. Microsoft Store 上架检查单

### 5.1 账号与名称

1. 注册 [Partner Center](https://partner.microsoft.com/dashboard) 开发者账号（个人账号一次性费用）。
2. 在「应用和游戏 → 新建产品 → 保留名称」里占住 **可道** / `Kedao`。
3. 从 Partner Center 抄三个值，替换 `pubspec.yaml` 的 `msix_config`：

| Partner Center 字段 | pubspec 键 |
| --- | --- |
| Package/Identity/Name（如 `12345Kedao.Mopu`） | `identity_name` |
| Package/Identity/Publisher（`CN=...`） | `publisher`（新增该键） |
| Package/Properties/PublisherDisplayName | `publisher_display_name` |

> identity、publisher 与提交的 MSIX 不一致时，商店会直接拒收（0x80073CF3 之类）。

### 5.2 包与版本

- `msix_version` 用四段式 `1.1.0.0`，**每次提交必须比上一版大**（只允许最后一段或前几段递增）。
- 架构：默认 x64；需要 ARM 设备可再打一份 arm64（`msix_config: architecture` 或命令行 `--architecture`）。
- 商店包与本地测试包可以并存，但要保证 `identity_name` 一致，否则是两个应用。

### 5.3 必备素材与合规

- **图标**：`assets/icon/app_icon.png`（1024，透明底，四周留白）。商店列表还要 300×300 PNG 等素材，在 Partner Center 上传。
- **隐私策略 URL**：必须。应用会把用户配置的模型请求发到用户自己的服务地址、把同步快照推到用户自己的
  GitHub 私有仓库；除此之外不收集数据。隐私策略里要照实写。
- **年龄分级**：提交 IARC 问卷（写作类应用通常 3+ / 12+，取决于是否允许导入任意文本）。
- **能力申报**：只申 `internetClient`。不要申 `broadFileSystemAccess`（用不到，也会被重点审查）。
- **权限与数据**：不要求管理员权限。便携版数据写在 `%APPDATA%\Kedao\Mopu\`；MSIX 安装版由系统重定向到
  包容器 `%LOCALAPPDATA%\Packages\com.kedao.mopu_<hash>\LocalCache\Roaming\Kedao\Mopu\`，
  **卸载应用会连同数据一起删除**——商店描述与首次启动提示里要提醒用户先「设置 → 备份」导出 `.kedaobackup`。
- **支持与联系**：支持链接、邮箱。
- **截图与描述**：至少 1 张 1366×768 以上截图；分类选「书籍与参考 / 生产力」。

### 5.4 提交前自检

```powershell
# Windows App Certification Kit（随 Windows SDK 安装）
appcert.exe reset
appcert.exe test -appxpackagepath "build\windows\x64\runner\Release\kedao_1.1.0.0_x64.msix" -reportoutputpath "build\wack.xml"
```

WACK 全绿再提交。常见失败项：清单里声明了未使用的能力、包内缺少图标尺寸、
应用启动超过 5 秒（首次启动建库/铺示例数据要留意）。

## 6. 已知限制（桌面版）

- 真机验证范围：release 包能启动、窗口正常渲染（截图比对过标签页与「GitHub 同步」页）、首次启动自动建库并落在 `%APPDATA%\Kedao\Mopu\`；MSIX 已用自签证书签出并**在本机实测安装 + 启动成功**（`com.kedao.mopu_1.1.0.0_x64`，数据落在包容器 `LocalCache\Roaming\Kedao\Mopu\`）；**没有**做的是长时间压力测试、多显示器/低 DPI 组合、ARM64 包、以及 Store 提审（WACK 未跑）。
- MSIX 版卸载会删掉包容器内的书稿数据（Windows 包模型行为），升级/重装不受影响；重要稿件请先「设置 → 备份」。
- 没有 Windows 原生菜单栏 / 托盘 / 开机自启 / 窗口位置记忆；导航用应用内的标签与抽屉。
- 不做多窗口（同一本书只能开一个窗口）。
- 中文输入法候选框位置依赖 Flutter 引擎的 IME 实现，长文本输入建议在真机上确认一遍。

## 7. 故障排查

| 现象 | 处理 |
| --- | --- |
| `flutter doctor` 里 Visual Studio 报 "develop Windows apps" 缺失 | 用 VS Installer 勾「使用 C++ 的桌面开发」，或按第 2 节的 winget 命令装 Build Tools |
| CMake 找不到 `cl.exe` / `rc.exe` | 同上；VS 装完要重开终端让 PATH 生效 |
| `Runner.rc` 编译报中文乱码 | 文件必须是 **UTF-8 无 BOM**，且保留 `#pragma code_page(65001)` |
| `msix:create` 报证书错误 / 交互提问装证书时卡住 | 自动化环境没有 stdin：显式传 `--certificate-path` + `--certificate-password` 即可跳过交互；交互终端可用 `--install-certificate`（需管理员） |
| 安装 MSIX 报 `0x800B0109`（已处理证书链，但在不受信任的根证书中终止） | 证书只装进了 `CurrentUser`。MSIX 校验走机器级证书链：用**管理员**跑 `scripts\install_dev_cert.ps1`（或 `certutil -addstore root/TrustedPeople`）把 `.cer` 装进 `LocalMachine\Root` + `LocalMachine\TrustedPeople` |
| MSIX 装好但打不开 / 找不到应用 | 确认 `publisher`（清单 `Identity Publisher`）与证书 Subject 完全一致；`Get-AppxPackage com.kedao.mopu` 看是否装成功 |
| `Building with plugins requires symlink support` | Windows 默认不允许普通用户建符号链接。要么「设置 → 隐私和安全性 → 开发者选项」打开开发者模式，要么跑一次 `scripts\fix_plugin_junctions.ps1`（用目录联接替代，无需任何权限，每次增删插件后重跑） |
| 安装 MSIX 报 `0x80073CF3` | 依赖包缺失（如 VCLibs）或 publisher 与清单不符；先装 VC++ 运行库再试 |
| 启动后白屏 / 日志报 `SqliteException(14) ... unable to open database file` | 库文件所在目录没建出来。本仓库已用 `DatabaseLocation.directory()` 兜底建目录；若自行改过数据路径，确认父目录存在且可写（注意别落进只读目录或中文权限异常目录） |
| 想确认数据落在哪 | 启动后看 `%APPDATA%\Kedao\Mopu\mopu.sqlite`；日志里 `DemoSeed` 失败时会打印「数据库位置：…」 |
| 日志报 `PathAccessException ... Creation failed ... errno = 5`（连 `%TEMP%` 都建不出来） | 不是路径拼错，是进程被安全软件/受限令牌拦住了「写用户目录」。本机实测：华为电脑管家的勒索防护会拦**未签名**程序写 `%APPDATA%`/`%LOCALAPPDATA%`（同样的 exe 写项目盘可写）。验证或自用时可 `set KEDAO_DATA_DIR=D:\KedaoData` 再启动（代码据此切换库位置）；正式分发请用签名的 MSIX |
| 重复启动没有唤起旧窗口 | 检查是否被任务管理器强杀（互斥量随进程释放）；标题被改过也会让 `FindWindow` 找不到 |

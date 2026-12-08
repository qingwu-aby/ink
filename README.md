# 可道 Kedao

> 正文与图谱，互为注脚。

面向**长篇**小说作者的本地优先写作工作台：建图 → 写作 → 校对。
不是"AI 帮你写"，而是**帮你在写到四十万字时还记得住**。

Flutter · Dart · 单机离线 · iOS / Android / macOS

- 1.1 新增了什么：**场景板 / 情节线矩阵 / 事件时间线 / 伏笔管理 / 章节重排与历史版本 /
  写作统计 / 实体×章节出场热力 / Word 与 EPUB 导出 / 整库备份恢复 / AI 候选确认与审校落库 / 规则扩到 12 条** →
  [docs/NEW_FEATURES.md](docs/NEW_FEATURES.md)
- 同类工具与开源方案的调研底稿 → [docs/research/longform-writing-tools.md](docs/research/longform-writing-tools.md)

---

## 它和市面上的工具有什么不同

长篇作者真正会卡住的是三个问题：

1. 这两个人**现在**是什么关系？
2. 这个设定我**前面写过没**？
3. 这条线 / 这个伏笔**收了没**？

| 产品 | 图谱能力 | 短板 |
| --- | --- | --- |
| Novelcrafter Codex | 卡片 + Relations | 关系只用于拼 AI 上下文，不是给作者看的语义图谱；Web |
| World Anvil / Campfire | 世界观最全 | 重型桌面 Web，移动端不可用 |
| 墨者 / 彩云小梦 | 基本没有 | 编辑器为主，人物关系靠卷管理 |
| writeGOD | Neo4j + D3 力导向 | 需部署服务，纯 Web |
| graphify-novel / narra | AI 自动抽取 | CLI / MCP，没有图形界面 |

**空位**：移动端 + 本地优先 + 图谱是一等公民。

## 核心闭环

```
       ┌────────────────────────────────────────────┐
       │                                            │
   ┌───▼────┐   提及/建边    ┌──────────┐   规则扫描  ┌──────┐
   │  图谱  │ ─────────────► │  正文    │ ─────────► │ 校对 │
   │  档案   │ ◄───────────── │  编辑器  │            │ 报告 │
   └────────┘   高亮/抽屉    └──────────┘            └──────┘
```

两个关键设计：

- **关系带时间维度**：`Relation` 有 `validFrom / validTo` 章节区间。"第 12 章反目"
  不是改写关系，而是旧关系失效、新关系生效 —— 这是长篇最常出错的地方。
- **正文与图谱双向绑定**：写正文时，已建档的名字会按类型染色，点一下就能看档案；
  保存时自动重建提及索引，图谱上的"出现次数"永远和正文一致。

## 功能

| 模块 | 内容 |
| --- | --- |
| 实体档案 | 人物 / 地点 / 物品 / 势力 / 事件 / 设定；别名、重要度、在世/已故、退场章、**数值事实**（年龄 / 修为…，可查可校验） |
| 关系 | 14 种关系类型、有向性、亲疏 1–5、生效章节区间、备注 |
| 图谱 | Barnes-Hut 力导向、类型筛选、焦点 1–2 跳淡出、拖动钉住、适应窗口、**多选批量建边** |
| 关系演化 | 按章节展开的甘特时间带：一段关系从第几章活到第几章，伏笔单独一条轨 |
| **场景板** | 把一章拆成场景卡，Goal / Conflict / Outcome 三格 + 视点、备注、草稿→打磨→完成；按章分组的看板 |
| **情节线矩阵** | 行=情节线、列=章节、格=节拍；一眼看出哪条线断了、哪章线挤在一起 |
| **事件时间线** | 按章分组的故事事件，带参与者与章内顺序，可拖动排序；1.0 里的事件表从死代码变成真功能 |
| **伏笔管理** | 记录埋设章 / 构想 / 回收章，open–resolved–abandoned 三态；逾期提醒，放弃的不再报警 |
| 导出 | 整书 TXT / Markdown / **Word(.docx)** / **EPUB 3**、实体 / 关系 / 伏笔三张 CSV、图谱 PNG（2800×2000） |
| **章节管理** | 拖拽重排章节、每章标签、作者备注、**历史版本**（自动 10 分钟一次 + 手动快照，可对比可恢复） |
| **写作统计** | 今日净增、连续天数、日更目标、30 天柱状图、12 周热力图、4 周 / 3 月汇总 |
| **出场热力** | 实体 × 章节 的提及次数矩阵，四档色阶；看主角是否掉线、群像挤在哪几章、谁在设定里却没登场 |
| **备份与恢复** | 整库导出为 zip（sqlite + manifest），导入在下次启动前替换并自动留 `.bak` |
| 章节快照 | 把时间拨到第 N 章，看那一刻的世界；列出本章登场 / 关系开始 / 关系结束 / 退场 |
| 三端同步 | 数据仍然只存本地 SQLite，靠你自己的 GitHub 私有仓库搬运 JSON 快照（格式 v2，含全部新表）；删除也同步（带墓碑），每天自动一次或手动触发 |
| 回收站 | 删掉的作品留 30 天，书架长按即可删除、可撤销；彻底删除才写墓碑、才跨设备消失 |
| 正文检索 | 按情节搜段落（不是按章），FTS5 trigram 可用时走全文索引、不可用时明确降级；结果带章节与跳转位置，每条自带「线索」：这一段里出现了谁、他们当时是什么关系 |
| 写作提示 | 从图谱里找「还没写的」：有关系没同场、重要角色缺席太久、档案没进正文、同场多次却没连线 |
| 编辑器 | 别名词典高亮（含中文输入法组字处理）、本章涉及、字数统计、专注模式、自动版本 |
| 校对 | **12 条规则**（7 条确定性 + 伏笔倒挂 + 事件参与者 + 数值事实倒退 + AI 审校 + 文风命中）+ 健康度评分，每条都能跳到对应章节 |
| 导入 | txt / md 按章节标题自动切分，预览后再写库 |
| AI（可选，默认关） | 读旧稿抽实体与关系（落到**候选表**逐条确认）、本章一致性审校（**结论落库可累积**）、文风画像（纯本地统计） |


## 标志

一枚朱砂「可道」圆印：中山王篆两字斜落（可上左、道下右），收在圆心，红底铺满、没有外圈。
应用内是同一枚圆印（透明底），Android 用自适应图标（前景为红圆、底板同色），
iOS / macOS 是铺满的红底方图，交给系统裁形。`.logo/build_logo.py` 一键重出全套。

> 篆书用的是 [敬峰中山王篆](https://github.com/SuperMate-Ai/JFZSKSealScript)（OFL-1.1，2700 余字）。
> 笔画细，只在 1024 母版上做了一道 8px 的等距膨胀，让它在小尺寸站得住，字本身不改。

## AI 助手（可选）

不开启也完全可用。开启后只有两个地方会联网，且都是你点了才发：

- **导入旧稿**：勾「导入后让 AI 抽取人物与关系」，抽取结果先进 **AI 抽取候选** 页，逐条确认才入库
- **编辑器 ⋮ → AI 审校本章**：拿这一章和你建的图谱比对，结论按章存进 **一致性报告**，
  在校对页的「AI 审校」里逐条「标已修 / 忽略 / 跳章」，可累积、可回看

文风画像（超长句 / 逗号长串 / 对话占比）完全在本地算，不联网。

配置在 **设置 → AI 助手**，预置了三个服务商：

| 预置 | Base URL | 默认模型 | 说明 |
|---|---|---|---|
| DeepSeek | `https://api.deepseek.com/v1` | `deepseek-chat` | 便宜、听话，适合抽取 |
| OpenAI | `https://api.openai.com/v1` | `gpt-4o-mini` | |
| **OpenCode Go** | `https://opencode.ai/inference/go/openai/v1` | `glm-5.3` | **只填 Key**，Go 订阅专属网关，自动带 `x-opencode-session` |
| **OpenCode 按量付费** | `https://opencode.ai/inference/openai/v1` | `glm-5.3` | 余额计费入口，Go 订阅不覆盖这个网关 |

选 OpenCode Go 后，模型是一排可点的 chip（`glm-5.3` / `kimi-k3` / `minimax-m3` / `deepseek-v4.1-flash` …）；
点「刷新列表」会打 `https://opencode.ai/inference/v1/models`，把**全部 86 个模型**连协议族一起记下来，
之后点「全部模型」可以搜索选择，右侧标着它走哪种协议。

> ⚠️ **Go 和按量付费是两个网关**，各有一份模型清单（Go 32 个 / 通用 86 个），
> 两边互不覆盖：用 Go 的 Key 打通用网关会按量计费，余额不足就
> `402 Account.InsufficientFunds`——报错原文会写「OpenCode Go covers only requests to
> the OpenCode Go provider」。Go 网关还要求每次请求带 `x-opencode-session`，App 会自动生成并复用。

网关其实有四套协议，每个模型只认其中一种，我们四种都实现了：

| 协议族 | 端点 | 代表模型 |
|---|---|---|
| `chat-completions` | `/inference/openai/v1/chat/completions` | GLM / Kimi / MiniMax |
| `responses` | `/inference/openai/v1/responses` | GPT 系列 |
| `messages` | `/inference/anthropic/v1/messages` | Claude / Qwen 系列 |
| `generate-content` | `/inference/google/v1beta/models/<model>:generateContent` | Gemini 系列 |

选完模型后，客户端按目录里记的协议族自动挑端点，你不需要关心；目录里没有的 ID（手填的）按 chat 处理。

API Key 存在系统钥匙串（取不到时退到本地库），除你主动触发的请求外不会外发。

## 打包发布

```bash
flutter build appbundle --release        # Google Play 用
flutter build apk --release --split-per-abi   # 直接分发用（arm64 约 26MB）
```

签名读 `android/key.properties`（与 `android/app/kedao-release.jks` 一起，**都在 .gitignore 里**）。

```
storePassword=…
keyPassword=…
keyAlias=kedao
storeFile=kedao-release.jks
```

> 这两个文件丢了就没法给已上架的包做增量更新——请自己备份好，别只存在这台机器上。
> 当前的 keystore 是本地生成的（CN=Kedao），Play 上架前可按需换成自己的证书。

### Windows（桌面版 / MSIX）

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build_windows.ps1   # Release 构建 + MSIX 打包
powershell -ExecutionPolicy Bypass -File scripts\run_windows.ps1     # 本机调试运行
```

前置：Windows 10 1809+ / 11，**Visual Studio 2022 且勾选「使用 C++ 的桌面开发」**（或 VS Build Tools 的 VCTools 工作负载），Flutter 3.50+。

桌面版按 Windows 官方应用的口径做了这几件事：

- **原生窗口**：标题「可道 · 长篇小说工作台」，首屏 1360×900 并居中（避开任务栏），最小 1024×680；
  **单实例**——重复启动会唤起已有窗口，而不是开第二个进程抢同一个 SQLite 文件
- **跟随系统主题**：标题栏用 DWM immersive dark mode，系统切换深浅色时实时重绘
- **字体**：界面 Segoe UI（回退 Microsoft YaHei UI），正文宋体（SimSun），中英混排行高稳定
- **桌面交互**：`Ctrl+1..5` 切换五个标签页、`Ctrl+F` 检索正文；去掉 Material 的 overscroll 光晕
- **打包**：`pubspec.yaml` 里的 `msix_config` + `dart run msix:create` 产出 `kedao.msix`（未签名，商店会重签）；
  上架 Microsoft Store 前要把 identity / publisher 换成 Partner Center 保留的值，
  完整检查单见 [docs/WINDOWS.md](docs/WINDOWS.md)
- **数据位置**：`%APPDATA%\Kedao\Mopu\mopu.sqlite`（移动端仍是文档目录，老书不丢）；
  受限环境（安全软件拦未签名程序写用户目录、绿色版放 U 盘等）用环境变量 `KEDAO_DATA_DIR` 指定数据目录

## 界面

**书架** — 每本书的字数进度、实体与关系规模、类型构成

![书架](docs/shots/01-shelf.png)

**概览** — 健康度、规模、实体构成、最近章节、未回收伏笔

![概览](docs/shots/02-overview.png)

**图谱** — 力导向布局，颜色即类型，已故角色带斜杠，拖动可钉住节点

![图谱](docs/shots/03-graph.png)

**实体档案** — 类型、别称（正文高亮会用到）、档案、重要度、出场章节、关系

![实体档案](docs/shots/08-entity.png)

**正文编辑器** — 已建档的名字按类型染色，别名同样命中；底部是本章涉及的角色

![编辑器](docs/shots/06-editor.png)

**实体速览** — 正文里点名字即开，关系带方向与生效章节

![速览](docs/shots/07-peek.png)

**校对** — 7 条确定性规则，健康度评分，每条可跳到对应章节

![校对](docs/shots/05-lint.png)

**关系演化** — 一条色带 = 一段关系的存活区间，颜色按关系类型

![关系演化](docs/shots/12-timeline.png)

**导出** — 六种格式，走系统「另存为」，不经任何服务器

![导出](docs/shots/09-export.png)

**图谱多选** — 长按进入多选，选中心实体后一次建出 N 条关系

![多选](docs/shots/10-multiselect.png)

**章节快照** — 第 3 章：15 个实体、19 条关系，「本章变化」列出谁刚登场、哪条关系刚开始

![章节快照](docs/shots/13-snapshot.png)

同一本书拨回第 1 章：只剩 10 个实体、9 条关系——这时候裴无咎还没出现，沈砚之还没对她动心

![第 1 章快照](docs/shots/14-snapshot-1.png)

**GitHub 同步** — 填自己的私有仓库，每天自动一次，也可以随时手动点

![同步设置](docs/shots/15-sync.png)

两边都改过同一本书时，不静默覆盖，逐本让你选：

![冲突](docs/shots/23-conflict.png)

书目页左上角就是这枚印章，旁边是应用名：

![标志](docs/shots/24-logo-app.png)

书架上直接能看到上次同步的结果，不用点进设置：

![书架同步状态](docs/shots/16-shelf-sync.png)

**回收站** — 长按作品移到回收站，底部立刻给一次撤销；删掉的书在这里躺 30 天

![回收站](docs/shots/18-trash-screen.png)

**正文检索** — 段落级检索，结果按章节分组；「只看沈砚之」= 他出现过的所有段落

![检索](docs/shots/19-search.png)

每条结果下面直接挂着这一段里的出场人物和当时生效的关系数——检索不只是找字，是把结果接回图谱：

![线索](docs/shots/20-clue.png)

**写作提示** — 卡文时看的不是错误，是空档。概览上先给两条最值得动的：

![写作提示](docs/shots/21-suggest.png)

点「全部」展开四类：档案没派上用场、同场多次却没连线、关系没写出来、重要角色缺席

![提示列表](docs/shots/22-suggest-screen.png)

导出出来的图谱（2800×2000，带书名与统计）：

![导出图谱](docs/shots/graph-export.png)

## 快速开始

```bash
flutter pub get
dart run build_runner build          # 生成 Drift 代码
flutter run                          # 手机 / 模拟器 / macOS / Windows 都可以
flutter test                         # 领域层单测
```

要求 Flutter 3.50+ / Dart 3.14+。

Windows 上首次要装 VS 2022 的 C++ 桌面工作负载，之后：

```powershell
flutter run -d windows                      # 或 scripts\run_windows.ps1
flutter build windows --release             # 或 scripts\build_windows.ps1
dart run msix:create                        # 打成可安装的 MSIX
```

首次启动会自动铺一个示例项目《听雨录》：15 个实体、19 条关系、3 章正文。
其中**故意留了一处矛盾**——老周在第二章被写死，第三章又端着热酒出场——
打开「校对」就能看到 R1 规则抓到它。

## 目录结构

```
lib/
  main.dart / app.dart          启动 + 主题 + 路由装配（启动期先应用「待导入备份」）
  providers.dart                Riverpod 数据流（含 FTS 探测、日更、审校、候选）
  core/
    theme/                      墨色主题（宣纸 / 夜两套）
    widgets/                    通用组件
    router/                     go_router（全部页面路由集中在此）
    input/                      桌面快捷键（Ctrl+1..5 / Ctrl+F，随平台切 Cmd）
    utils/                      字数统计、容错 JSON
  data/db/                      Drift 表定义 + 查询（含递归 CTE 子图、12 条规则的数据源）
  domain/
    taxonomy.dart               实体类型 / 关系类型 / 状态枚举
    graph/                      四叉树力导向、连通分量
    lint/                       12 条一致性规则（含 AI 结论与文风命中）
    text/                       正文实体识别（别名词典 + 最长优先）
    import/                     txt / md 分章
    llm/                        OpenAI 兼容协议客户端 + 配置存储
    export/                     txt / md / csv / png / docx / epub 导出
    backup/                     整库 zip 备份与启动期恢复
    style/                      文风统计（纯本地）
    sync/                       快照编解码（v1/v2）+ 合并 + GitHub 客户端
    seed/                       示例项目
  features/
    library/ project/ entities/ relations/ graph/ editor/ lint/ import/ settings/
    outline/ (场景板·情节线矩阵)  timeline/ (事件·关系演化)  foreshadow/
    stats/  style/  ai/ (候选·审校)  export/  search/  snapshot/  suggest/
```

## 一致性规则

| ID | 规则 | 级别 |
| --- | --- | --- |
| R1 | 死亡后出场：已故且提及在第 `deathChapter` 章之后 | 错误 |
| R2 | 关系区间倒挂：`validFrom > validTo` | 错误 |
| R3 | 称呼冲突：两个实体共用同一个名字或别称 | 错误 |
| R4 | 关系未立先同场：首次同场早于关系生效章 | 警告 |
| R5 | 伏笔超期未收：埋了 3 章以上仍未回收（只算 open） | 警告 |
| R6 | 完全孤立：既无关系也无提及 | 提示 |
| R7 | 有出场但零关系 | 提示 |
| R8 | 伏笔回收早于埋设 | 错误 |
| R9 | 事件参与者还没建档 | 提示 |
| R10 | 数值事实倒退（年龄 / 修为按章变小） | 警告 |
| R11 | AI 审校结论（按模型给的 severity 映射级别） | 按模型 |
| R12 | 文风命中（超长句 / 逗号长串 / 对话占比过低） | 提示 |

健康度 = `100 - Σ(错误×8 + 警告×3 + 提示×1)`，下限 0。

## 三端同步是怎么做的

**数据仍然只存在本地 SQLite 里**，GitHub 仓库只是搬运通道，没有任何中转服务。

```
设备 A (SQLite) ──导出──► JSON 快照 ──Git Data API──► 私有仓库 mopu/library.json
                                                              │
设备 B (SQLite) ◄──合并──► JSON 快照 ◄──────────读────────────┘
```

- **同步单位是项目**：只有一边改过时 `updatedAt` 较新的胜出；**两边都改过同一本书时不会静默覆盖**，
  会停下来让你逐本选：用我的 / 用远端的 / 两个都留（把远端那份存成"xxx（远端副本）"）。
  靠一张 `SyncMarks` 表记住每次同步后两边的时间水位，才分得清"我改了"和"他改了"。
- **文件是人能读的 JSON**：关系用实体名字引用，不是内部 id；正文实体提及在导入时
  用正文重新扫一遍，不带脏位置过去。格式版本 `v2`：场景 / 章节版本（每章最多 5 个）/
  情节线 / 事件 / 数值事实 / 日更（最多 400 天）/ AI 候选 / 审校结论 / 伏笔状态全部进快照；
  仍能读 `v1` 旧文件（缺的字段按空处理）。日更取较大值合并、伏笔状态取"更近的改动"。
- **每次都留一个 commit**：`可道同步 2026-11-16 12:30 · 3 个项目 · dev-a1b2c3d4`，
  写崩了能直接翻 git 历史找回上一版。
- **并发安全**：写 ref 时带 `force: false`，如果别的设备刚好抢先推了，PATCH 会失败，
  客户端重新拉取合并后重试，不会覆盖别人的提交。
- **删除分两步**：
  1. **移到回收站**（软删除）：`deletedAt` 记在项目上随同步走，所有设备都进各自的回收站，30 天内可恢复；
  2. **彻底删除**（或 30 天到期自动清理）：才真正删行并写墓碑 `{syncId, deletedAt, deviceId}`。
  墓碑决定跨设备一致性——本地 `updatedAt` 早于 `deletedAt` 就删，晚于它就保留并清墓碑（编辑晚于删除 = 复活）。
  没有墓碑的话，A 删了书，B 下次同步会把它原样推回仓库，书就"复活"了。
- **触发方式**：手动点「立即同步」，或每天自动一次——不引入原生后台任务
  （WorkManager / BGTaskScheduler 三端各要一套且系统随时可能不跑），
  改成「打开 App / 回到前台时检查，满 24 小时才连网，失败隔一小时再试」。
- **状态可见**：书架标题下有一行同步状态（未配置 / 尚未同步 / 3 小时前已同步 / 上次同步失败），
  点一下直达同步页。

仓库地址和 Token 由你自己填，Token 只存本机钥匙串（拿不到钥匙串时退回本地库）。
仓库名、分支、权限（需要 repo scope）都在设置页里说明。

## 技术选择与取舍

- **Drift + SQLite**，N 跳子图用递归 CTE，不引入图数据库：十万字量级（~10³ 实体）完全够用，省掉一整个服务端。
- **自研力导向**（CustomPainter + 四叉树）：需要控制节点样式、钉住、筛淡出，第三方包改不动。
- **不做中文分词**：实体表本身就是词典，按别名最长优先扫一遍，命中率比通用分词器高，且结果完全确定。
- **不做富文本**：Markdown 语法即可，换来长文输入性能。
- **AI 是可关的实验特性**：失败不影响主流程；Key 优先存系统钥匙串，取不到才退回本地库。

## 已验证环境

- **Flutter 3.50.2（stable）/ Dart 3.14.2**（3.47 起 `package:flutter/material.dart` 开始标记弃用，
  analyze 里的 60 条 info 全是这一条，属于基线遗留，不影响构建；
  `flutter analyze --no-fatal-infos` 退出码 0）
- `flutter analyze` → **0 error / 0 warning**；`flutter test` → **221 项全过**
- 测试覆盖：分章、实体识别、力导向、字数统计、内存库读写、导出与 CSV 转义、docx 部件与 EPUB 结构、
  章节快照规则、**v1 → v7 迁移**（v1 建表脚本 + 逐级升级 + 新表断言）、同步编码/合并/墓碑/GitHub 客户端、
  **同步格式 v2 往返与日更合并**、回收站软删除与到期清理、段落切分与正文检索、段落线索、
  写作提示四条规则、场景/节拍/事件/事实的纯逻辑、文字统计（streak / 热力图 / manifest / 备份包）、
  AI 候选容错与审校落库、章节重排目标位置 / 标签解析 / 伏笔逾期 / 版本排序、
  出场热力的档位 / 行列对齐 / 孤儿提及与截断
- 同步链路有一个内置的假 GitHub 服务器测试：A 设备推送、B 设备拉取并还原整本书、
  A 删除、B 跟着删、再同步一次不产生多余 commit、并发冲突抛异常后重试；
  两边各改一次时正确报冲突且不动数据，三种处理方式各自验证过
- 以下真机记录来自 1.0（Flutter 3.50.0 时代），升级到 v7 后未重跑：
  - Android 15（API 35，arm64）模拟器：`flutter build apk --debug` 装包运行，
    书架 / 概览 / 图谱 / 实体列表 / 实体档案 / 正文 / 速览 / 校对 / 关系演化 / 导出 / 多选 逐页验证
  - 导出链路端到端验证过：TXT 落到 `/sdcard/Download/听雨录_全文.txt`（2081 字节），
    PNG 落到 `/sdcard/Download/听雨录_图谱.png`（2800×2000，245 KB）
  - v2 → v3（墓碑表）、v3 → v4（回收站字段）、v4 → v5（段落索引）、v5 → v6（同步水位）都是真机上升级过的；
    v6 → v7 只有迁移回归测试，还没有真机升级记录
  - 检索页在设备上验过：按实体筛选后，3 章共 6 段命中，分组与段数正确
  - 写作提示在设备上验过：概览给出 8 条空档，其中「沈砚之 和老周 同场 3 次，却没连线」确实属实
  - v1 → v2 迁移是在真机上跑的真升级（第一次就因为 SQLite 不允许 `ADD COLUMN ... UNIQUE` 挂了，
    现在有迁移回归测试守着）

## 已知边界

- 不做云同步 / 账号 / 协作：数据只在本机，同步只搬 GitHub 私有仓库
- `Relation` 支持区间，不做"关系演化史"的差异视图（甘特带只显示区间）
- docx / EPUB 做到"能交稿"：不做印刷级排版（页边距、分栏、脚注、图片环绕）
-  **备份导入要重启生效**：库文件被 SQLite 占用，只能在下次启动、开库之前替换
- 历史版本每章最多留 30 个、同步快照每章带 5 个、日更最多带 400 天 —— 超额部分按时间清理/省略
- 场景卡、节拍、事件都是手动登记：不会从正文里自动识别"这里发生了一个场景"
- 时间带固定铺满屏宽，章节特别多时色带会变细（暂不支持横向缩放）
- 多选只支持「中心 + 其余」的星型建边，不支持任意两两全连
- 同步按项目整体合并，不做章级/字段级 merge：两台设备同时改同一本书，只有较新的那份会留下
- 同步格式升到 v2：新快照能读 v1 旧文件，但旧版本客户端读 v2 文件会丢掉新增数据 —— 多设备请一起升级
- 一年前的墓碑不再携带：离线超过一年的设备回来，认不出那本书曾被删除
- 「复活」是允许的：删除之后又改过的项目会被保留，并清掉墓碑（编辑晚于删除即胜出）
- 自动同步依赖"打开 App"这个动作，不是真正的后台定时任务；长期不打开就不会同步
- AI 抽取质量取决于模型：结果只进候选表，界面按"逐条确认"设计，不自动入库；
  审校结论必须带章节 id 才落库，旧格式（`第N章`）会被跳过并提示

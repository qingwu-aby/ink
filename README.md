<p align="center"><img src="docs/shots/24-logo-app.png" width="76" alt="可道"></p>

<h1 align="center">可道</h1>

<p align="center"><strong>写到四十万字，人物还在手里，伏笔还没丢。</strong><br>
一份本地 SQLite、一套 Flutter 代码，同时交付 Windows 桌面版与 Android 版。<br>
写正文时顺手把人与人的关系记下来，回头校对时让机器提醒你哪里前后不一致。</p>

![Windows](https://img.shields.io/badge/Windows-10%2F11-0078D4) ![Android](https://img.shields.io/badge/Android-8.0%2B-3DDC84) ![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B) ![SQLite](https://img.shields.io/badge/SQLite-Drift-003B57) ![Version](https://img.shields.io/badge/version-1.6.0%2B6-9C6B4F) ![Tests](https://img.shields.io/badge/tests-378%20passing-2E7D32)

---

| Windows 桌面版 | Android 版 |
| :---: | :---: |
| <img src="docs/shots/win-03-overview.png" width="600"> | <img src="docs/shots/android-01-shelf.png" width="200"> |
| 概览：健康度、规模、最近章节与未回收伏笔 | 书架：字数进度、实体与关系规模、类型构成 |

---

## 它解决什么

长篇写到中期，真正难的不是「今天写什么」，而是三件事：

| 问题 | 普通笔记 / 文档 | 可道 |
| --- | --- | --- |
| **记不住** | 翻回三十章前找一句台词 | 名字高亮、点开即档案、检索结果挂回出场人物 |
| **前后打架** | 记得「他好像没死」，翻半天也确认不了 | 18 条规则按图谱逐条查，出问题直接跳到那一章 |
| **关系失真** | 知道「他俩后来反目」，说不出从哪一章开始 | 关系带生效区间，任意章节可回放当时的图谱 |

数据只在本机：一个 `mopu.sqlite` 文件，离线可用、能备份、能搬走。
同步 Token 与 AI Key 也写在同一份库里（不随同步文件上传），所以覆盖安装、更新、
从本机备份还原之后都还在。

---

## 功能总览

### 一、建图：先把「谁是谁」立住

| 能力 | 说明 |
| --- | --- |
| **实体档案** | 人物 / 地点 / 物品 / 势力 / 事件 / 设定六类；别称、档案、重要度、生死状态、随章变化的数值事实（年龄、修为…） |
| **关系** | 14 种有向关系，带 1–5 的亲近度和「从第几章到第几章」的生效区间 |
| **事件与伏笔** | 事件按章序排，伏笔记录埋设章与回收章，超期未收会被点名 |
| **图谱** | 自研力导向布局，颜色即类型，已故角色带斜杠，节点可钉住、可按类型筛淡出 |
| **多选连线** | 长按进入多选，选中心实体后一次建出 N 条关系 |
| **AI 抽取** | 把一章正文交给模型，抽出的实体 / 关系先进候选表，逐条确认才入库（可关） |

<img src="docs/shots/win-04-graph.png" width="760">

### 二、写作：图谱不能离正文太远

| 能力 | 说明 |
| --- | --- |
| **正文编辑器** | 已建档的名字按类型染色、别称同样命中；底部列出本章涉及的角色；`Ctrl+F` 段落级检索 |
| **实体速览** | 正文里点名字就地展开一张卡：状态、档案、与其他人的关系（带方向与生效章节），不打断写作 |
| **总纲与分卷** | 一句话故事、主题、主线、结局；卷目标 / 概要 / 字数预算，章在卷内可拖拽换位 |
| **章纲** | 每章的目标、钩子、出场人物、字数预算；正文 ⇄ 大纲双向，可从章纲直接跳到写 |
| **场景板与节拍矩阵** | 场景卡按章排布，情节线矩阵看一条线跨了哪些章 |
| **大纲 / 旧稿导入** | txt / md 自动分章；Markdown 大纲解析成章纲；设定文档只进知识库，不碰正文 |

<img src="docs/shots/win-06-editor.png" width="760">

### 三、校对：只报真会让读者出戏的错

| 能力 | 说明 |
| --- | --- |
| **18 条一致性规则** | 死亡后出场、关系区间倒挂、称呼冲突、伏笔超期、数值倒退、章纲缺失……每条可跳到对应章节 |
| **健康度** | `100 − Σ(错误×8 + 警告×3 + 提示×1)`，书架、概览、校对页三处同步显示 |
| **AI 审校** | 章末交给模型读一遍文风与逻辑，结论带章节 id 落库，与本地规则同列 |
| **文风统计** | 句长、对话占比、高频词，纯本地计算 |

<img src="docs/shots/win-08-lint.png" width="760">

### 四、管理：书、版本、备份与搬运

| 能力 | 说明 |
| --- | --- |
| **书架** | 每本书的字数进度、实体与关系规模、最近同步状态 |
| **章节快照** | 切到任意一章，回放「那一刻」的图谱：谁已登场、哪条关系刚开始 |
| **关系演化** | 一条色带 = 一段关系的存活区间，颜色按关系类型 |
| **回收站** | 删除先软删，30 天内可恢复，随同步走到每台设备 |
| **导出** | TXT / Markdown / DOCX / EPUB / CSV / PNG 图谱，走系统「另存为」，不经任何服务器 |
| **正文检索** | 按段落检索，结果按章分组；每条结果下面挂着这一段的出场人物与当时生效的关系数 |
| **写作提示** | 从图谱里找「还没写的」：真档案没派上用场、同场多次却没连线、重要角色缺席太久 |
| **备份与恢复** | 整库导出为 zip（sqlite + manifest），导入在下次启动开库前替换并自动留 `.bak` |
| **三端同步** | 整库 JSON 快照推到自己的 GitHub 私有仓库，冲突逐本让你选，不静默覆盖 |

<img src="docs/shots/win-01-shelf.png" width="760">

### 五、AI 助手（可选，默认关）

不开启也完全可用。开启后只有两处会联网，且都由你主动点：

- **导入旧稿**：勾选「导入后让 AI 抽取人物与关系」，结果先进 **AI 抽取候选** 页，逐条确认才入库；
- **编辑器 ⋮ → AI 审校本章**：拿这一章和你建的图谱比对，结论按章存进一致性报告，可累积、可回看。

> md 里的 `**加粗**`、`*斜体*`、`## 标题`、`> 引用`、`[文字](链接)` 在导入时会按语法树解析掉，只留文字：正文里不会出现星号、井号和链接地址（`3*5*2` 这类乘号不受影响）。

文风画像（超长句 / 逗号长串 / 对话占比）完全在本地算，不联网。配置在 **设置 → AI 助手**：

| 预置 | Base URL | 默认模型 | 说明 |
|---|---|---|---|
| DeepSeek | `https://api.deepseek.com/v1` | `deepseek-chat` | 便宜、听话，适合抽取 |
| OpenAI | `https://api.openai.com/v1` | `gpt-4o-mini` | 通用 |
| OpenCode Go | `https://opencode.ai/inference/go/openai/v1` | `glm-5.3` | 只填 Key，订阅专属网关，自动带 `x-opencode-session` |
| OpenCode 按量付费 | `https://opencode.ai/inference/openai/v1` | `glm-5.3` | 余额计费入口，Go 订阅不覆盖 |

> Go 与按量付费是**两个网关**，各有一份模型清单（Go 32 个 / 通用 86 个），不互相覆盖：
> 拿 Go 的 Key 打通用网关会按量计费，余额不足直接 `402 Account.InsufficientFunds`。

网关有四套协议，每个模型只认其中一种，客户端按目录里记的协议族自动挑端点：

| 协议族 | 端点 | 代表模型 |
|---|---|---|
| `chat-completions` | `/inference/openai/v1/chat/completions` | GLM / Kimi / MiniMax |
| `responses` | `/inference/openai/v1/responses` | GPT 系列 |
| `messages` | `/inference/anthropic/v1/messages` | Claude / Qwen 系列 |
| `generate-content` | `/inference/google/v1beta/models/<model>:generateContent` | Gemini 系列 |

API Key 只写本机数据库（跟正文同一份 `mopu.sqlite`），不参与同步，除你主动触发的请求外不会外发。

---

## 架构流程

### 1. 写作闭环：一圈转下来，图谱厚一层

<img src="docs/writing-loop.svg" width="100%">

建图 → 写正文 → 校对 → 回填，四个动作围着**同一份本地库**转：

- **建图**：先有名字，正文才可能高亮；先有关系，校对才知道「这里该出现却没出现」。
- **写正文**：唯一输入。不要求按大纲写，也不要求先填场景卡；图谱只从你已经写下的东西里长。
- **校对**：18 条规则 + 健康度，只报会让人物、时间、因果出戏的错，不报文笔。
- **回填**：新登场的人、新建立的关系、新埋的伏笔，在保存时写回实体与关系，下一章自动可用。

### 2. 架构与数据流：一次输入如何落地

<img src="docs/architecture-flow.svg" width="100%">

| 步 | 节点 | 做什么 |
| --- | --- | --- |
| 01 | **作者输入** | 正文、大纲、图谱上的拖拽，都是同一类「领域操作」 |
| 02 | **Flutter UI** | 桌面与移动共用同一套页面，GoRouter 决定哪块区域显示什么 |
| 03 | **Riverpod** | 页面只订阅状态；写操作交给 provider，读操作订阅查询结果 |
| 04 | **Repositories** | 把动作收敛成项目 / 章节 / 实体 / 关系 / 事件 / 伏笔 / 审校 / 统计 / 同步 / 维护十组仓储方法 |
| 05 | **Drift / SQLite** | 事务写入单文件本地库；外键都指向同一个 `mopu.sqlite` |
| 06 | **派生索引** | 段落、提及、FTS5 在保存的同事务里重建，供检索与出场统计使用；查询结果再回流到界面 |

旁路（07，按需触发，不进主链）：启动期恢复导入包、导出、AI 候选、三端同步。

三条不变量：

1. **同一份库里没有第二套真相**——正文、图谱、大纲、审校结论同库同事务，不存在「导出时对不上」。
2. **图谱是正文的投影**——实体与关系可以被手工编辑，但正文保存时重新扫描提及，人物出场永远以正文为准。
3. **任何异步结果都不直接入库**——AI 抽取、AI 审校、远端快照都先进候选 / 暂存，用户确认后才写。

### 3. 数据模型：九张表撑起一本书

<img src="docs/data-model.svg" width="100%">

| 表 | 一行是什么 | 关键字段 |
| --- | --- | --- |
| `project` | 一本书 | 书名、简介、类型、目标字数、状态 |
| `chapter` | 一章 | 序号、标题、正文、章纲、标签、字数、版本号 |
| `revision` | 一章的历史快照 | 正文快照，自动 10 分钟一次或手动保存 |
| `entity` | 一个人 / 地点 / 物品… | 类型、名字、别称、重要度、生死状态、退场章 |
| `relation` | 两个实体之间的一段关系 | 双方、类型、亲近度、生效章区间 |
| `mention` | 一次「某人出现在某段」 | 实体、章、段号，由正文保存时重建 |
| `foreshadow` | 一条伏笔 | 埋设章、回收章、状态（open / resolved / abandoned） |
| `event` | 一个事件 | 所属章、参与者、顺序 |
| `lint_finding` | 一条校对结论 | 规则 id、级别、章节、是否已处理 |

---

## 界面实拍 · Windows

> 均为 `kedao.exe`（Release）实际窗口截图，不是设计稿。

| 书架 | 概览 |
| --- | --- |
| <img src="docs/shots/win-01-shelf.png" width="560"> | <img src="docs/shots/win-03-overview.png" width="560"> |
| 每本书的字数进度、实体与关系规模、类型构成 | 健康度、规模、最近章节、未回收伏笔 |

| 总纲 · 分卷 | 图谱 |
| --- | --- |
| <img src="docs/shots/win-02-outline.png" width="560"> | <img src="docs/shots/win-04-graph.png" width="560"> |
| 整本书五问：一句话故事 / 主题 / 基调 / 主线 / 结局，下接分卷 | 力导向布局，颜色即类型，已故角色带斜杠 |

| 正文编辑器 | 实体速览 |
| --- | --- |
| <img src="docs/shots/win-06-editor.png" width="560"> | <img src="docs/shots/win-07-peek.png" width="560"> |
| 已建档的名字按类型染色，别名同样命中 | 正文里点名字即开：档案要点 + 一键进档案 |

| 校对 | 实体档案 |
| --- | --- |
| <img src="docs/shots/win-08-lint.png" width="560"> | <img src="docs/shots/win-09-entity.png" width="560"> |
| 18 条规则 + 健康度，每条可跳到对应章节 | 类型、别称、档案、重要度、出场章节、关系 |

| 章节列表 |
| --- |
| <img src="docs/shots/win-05-chapters.png" width="760"> |
| 章纲：梗概、钩子、出场人物、字数预算；没写的章留虚线框 |

## 界面实拍 · Android

> 同一套页面在手机上的样子：底部六个 tab（总纲 / 概览 / 图谱 / 实体 / 正文 / 校对），由 GoRouter 按屏宽切换布局。

<p align="center">
<img src="docs/shots/android-01-shelf.png" width="176"> <img src="docs/shots/android-02-outline.png" width="176"> <img src="docs/shots/android-03-overview.png" width="176"> <img src="docs/shots/android-04-graph.png" width="176">
<br>
<img src="docs/shots/android-05-entities.png" width="176"> <img src="docs/shots/android-06-editor.png" width="176"> <img src="docs/shots/android-07-lint.png" width="176">
</p>

<br>

| 左起 | 页面 | 一句话 |
| --- | --- | --- |
| 1 | 书架 | 竖屏一列一本，字数与规模压缩成一行 |
| 2 | 总纲 | 单列滚动，分卷卡片折叠 |
| 3 | 概览 | 健康度环形 + 规模与今日进度，硬伤一键跳校对报告 |
| 4 | 图谱 | 同一位移算法，触屏单指拖动、双指缩放 |
| 5 | 实体 | 大号触控条目，点开即档案 |
| 6 | 正文 | 底部固定工具栏，染色与词条 chip 与桌面一致 |
| 7 | 校对 | 规则按级别分组，点击跳章 |

---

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

> 在无交互终端（CI / 脚本）里打包时用 `dart run msix:create --install-certificate=false`，
> 否则它会在"是否安装证书"这一步等 stdin 而报 `句柄无效`。

Android 的 Maven 仓库固定在 `android/build.gradle.kts` 里（国内镜像，避免在无法访问
`dl.google.com` / `repo.maven.apache.org` 的网络里卡住）。网络能直连 Google Maven 时，
可以自行换回 `google()` / `mavenCentral()`。

### 发布产物

| 平台 | 产物 | 说明 |
| --- | --- | --- |
| Windows | `build\windows\x64\runner\Release\kedao.exe` | 免安装直接运行，需与同目录的 DLL / `data` 一起分发 |
| Windows | `build\windows\x64\runner\Release\kedao_1.6.0.0_x64_signed-dev.msix` | 双击安装；本地开发证书签名，首次安装要在系统里信任 |
| Android | `build\app\outputs\flutter-apk\app-release.apk` | `flutter build apk --release` 产物，含 arm64-v8a / armeabi-v7a / x86_64 |

`android/key.properties` 存在时用你自己的正式签名，不存在则退回 debug 签名（可直接装、不能上架）。

首次启动会自动铺一个示例项目《听雨录》：15 个实体、19 条关系、3 章正文。
其中**故意留了一处矛盾**——老周在第二章被写死，第三章又端着热酒出场——
打开「校对」就能看到 R1 规则抓到它。

## 架构分层（代码对应关系）

| 层 | 关键入口 | 责任 |
| --- | --- | --- |
| 启动层 | `lib/main.dart` | 处理待导入备份、创建数据库、补建正文/提及索引、清理回收站，再注入 `ProviderScope` |
| 应用层 | `lib/app.dart`、`lib/core/router/app_router.dart` | Riverpod 状态、GoRouter 页面导航、主题/本地化与平台快捷键 |
| 数据访问层 | `lib/app/repositories.dart` | 把页面动作收敛成项目、卷、章节、实体、关系、事件、伏笔、审校、统计、同步与维护操作 |
| 存储层 | `lib/data/db/tables.dart`、`lib/data/db/app_database.dart` | Drift/SQLite 表结构、事务、递归子图查询、FTS/段落索引和迁移 |
| 领域层 | `lib/domain/` | 图谱布局、实体识别、18 条规则、导入导出、备份、AI 协议、文风统计与同步合并 |
| 功能层 | `lib/features/` | 书架、项目、编辑器、图谱、时间线、场景板、节拍矩阵、伏笔、校对、AI、统计、设置等页面 |

桌面端与 Android 只替换 Flutter 的平台 runner 和路径适配；业务层、数据库 schema、备份格式与同步协议保持一致，因此同一份 JSON 快照可以跨端搬运。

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
  data/db/                      Drift 表定义 + 查询（含递归 CTE 子图、18 条规则的数据源）
  domain/
    taxonomy.dart               实体类型 / 关系类型 / 状态枚举
    graph/                      四叉树力导向、连通分量
    lint/                       18 条一致性规则（含 AI 结论与文风命中）
    outline/                    章纲概要 / 总纲草稿 / 大纲文件解析（正文 ⇄ 大纲双向）
    text/                       正文实体识别（别名词典 + 最长优先）
    import/                     txt / md 分章
    lore/                       设定文档解析（实体 / 关系 / 世界观）+ 只写知识库的导入
    llm/                        OpenAI 兼容协议客户端 + 配置存储
    export/                     txt / md / csv / png / docx / epub 导出
    backup/                     整库 zip 备份与启动期恢复
    style/                      文风统计（纯本地）
    sync/                       快照编解码（v1–v4）+ 合并 + GitHub 客户端
    seed/                       示例项目
  features/
    library/ project/ entities/ relations/ graph/ editor/ lint/ settings/
    import/ (旧稿分章 · 大纲导入 · 设定导入)
    outline/ (总纲·分卷·章纲·场景板·情节线矩阵)  timeline/ (事件·关系演化)  foreshadow/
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
| R13 | 章有正文却没有章纲 | 提示 |
| R14 | 章纲缺钩子（hook 为空） | 提示 |
| R15 | 章正文超出章纲字数预算 | 警告 |
| R16 | 章纲有目标但正文还没写 | 提示 |
| R17 | 章没归卷（只在已经建了卷时才报） | 提示 |
| R18 | 卷没目标或卷下一章都没有 | 提示 |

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
  用正文重新扫一遍，不带脏位置过去。格式版本 `v4`：总纲（一句话故事 / 主题 / 主线 / 结局…）、
  卷（卷序、目标、概要、字数预算、状态）与「章属于哪一卷」都进快照；
  场景 / 章节版本（每章最多 5 个）/ 情节线 / 事件 / 数值事实 / 日更（最多 400 天）/
  AI 候选 / 审校结论 / 伏笔状态同样跟着走；仍能读 `v1`–`v3` 旧文件（缺的字段按空处理）。日更取较大值合并、伏笔状态取"更近的改动"。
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

仓库地址和 Token 由你自己填，Token 跟 API Key 一样只写本机库文件，不随同步文件上传。
仓库名、分支、权限（需要 repo scope）都在设置页里说明。

## 技术选择与取舍

- **Drift + SQLite**，N 跳子图用递归 CTE，不引入图数据库：十万字量级（~10³ 实体）完全够用，省掉一整个服务端。
- **自研力导向**（CustomPainter + 四叉树）：需要控制节点样式、钉住、筛淡出，第三方包改不动。
- **不做中文分词**：实体表本身就是词典，按别名最长优先扫一遍，命中率比通用分词器高，且结果完全确定。
- **不做富文本**：Markdown 语法即可，换来长文输入性能。
- **AI 是可关的实验特性**：失败不影响主流程；Key 与 Token 只存在本机库文件里，不随同步文件上传。

## 已验证环境

- **Flutter 3.50.2（stable）/ Dart 3.14.2**（3.47 起 `package:flutter/material.dart` 开始标记弃用，
  analyze 里的 60 条 info 全是这一条，属于基线遗留，不影响构建；
  `flutter analyze --no-fatal-infos` 退出码 0）
- `flutter analyze` → **0 error / 0 warning**；`flutter test` → **378 项全过**
- 测试覆盖：分章、实体识别、力导向、字数统计、内存库读写、导出与 CSV 转义、docx 部件与 EPUB 结构、
  章节快照规则、**v1 → v9 迁移**（v1 建表脚本 + 逐级升级 + 新表断言）、同步编码/合并/墓碑/GitHub 客户端、
  **同步格式 v1–v4 往返与日更合并**、**总纲 / 卷 / 章纲**（卷卡片区间与字数、唯一卷序换位、删卷不删章、
  卷概要回填、v3 老快照兼容、总纲草稿拼装）、回收站软删除与到期清理、段落切分与正文检索、段落线索、
  写作提示四条规则、场景/节拍/事件/事实的纯逻辑、文字统计（streak / 热力图 / manifest / 备份包）、
  AI 候选容错与审校落库、章节重排目标位置 / 标签解析 / 伏笔逾期 / 版本排序、
  出场热力的档位 / 行列对齐 / 孤儿提及与截断
- 同步链路有一个内置的假 GitHub 服务器测试：A 设备推送、B 设备拉取并还原整本书、
  A 删除、B 跟着删、再同步一次不产生多余 commit、并发冲突抛异常后重试；
  两边各改一次时正确报冲突且不动数据，三种处理方式各自验证过
- **2026-12-09 · 1.6.0+6 release 双端构建：密钥改存本机 + 改名「可道」**
  - 同步 Token / AI Key 从系统钥匙串改存本机 SQLite（跟书稿同一个 `mopu.sqlite`）：
    Android 备份还原/重装、Windows 覆盖安装之后配置都还在；旧钥匙串里的值首次启动自动迁移，
    这两项都不写进同步文件。备份 zip 会包含它们（只在本机生成），已在「设置 → 备份」里写明。
  - 应用名统一为「可道」，去掉「长篇小说工作台」后缀：窗口标题、MSIX 显示名、
    Android 应用标签一致；数据目录与包标识不变，升级不丢数据。
  - 删除项目后的提示条改为 10 秒自动消失（之前会一直停着）。
  - 产物：`kedao_1.6.0.0_x64_signed-dev.msix`（21.18 MB，CN=Kedao Dev 自签，signtool 校验通过）、
    `kedao_1.6.0.0_x64_unsigned.msix`、`kedao-1.6.0-windows-x64-portable.zip`（14.92 MB）、
    `kedao-1.6.0-android.apk`（73.72 MB，versionCode 6 / versionName 1.6.0，
    minSdk 24 / targetSdk 36，含 arm64-v8a · armeabi-v7a · x86_64）。
    Release exe 启动实测：窗口标题「可道」、主线程响应正常、首次启动自动建库（种子示例书）。
  - 已知：本机没做 MSIX 的实际安装（需要管理员把自签证书装进机器级存储），
    但签名有效性与清单 `Publisher`（CN=Kedao Dev）已逐项校验。
- **2026-12-09 · 1.5.0+5 release 双端实测**
  - **Windows**：Release 版 `kedao.exe`（最大化窗口 1573×1005）逐页点过书架 / 总纲 / 概览 / 图谱 /
    章纲 / 正文 / 速览 / 校对 / 实体档案，本文「界面实拍 · Windows」即出自该构建；
    `kedao_1.5.0.0_x64_signed-dev.msix`（20.96 MB）可正常安装。
  - **Android**：`app-release.apk`（72.7 MB，versionCode 5，minSdk 24 / targetSdk 36 / compileSdk 36，
    含 arm64-v8a · armeabi-v7a · x86_64）装到 Android API 37（x86_64）模拟器，
    书架 / 总纲 / 概览 / 图谱 / 实体 / 正文 / 校对逐页验证并截图。
- 更早的真机记录来自 1.0（Flutter 3.50.0 时代），1.5.0 上未逐条重跑：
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
- 同步格式已到 v4：新快照能读 v1–v3 旧文件（缺的字段按空处理），但旧版本客户端读 v4 文件会丢掉新增数据 —— 多设备请一起升级
- 一年前的墓碑不再携带：离线超过一年的设备回来，认不出那本书曾被删除
- 「复活」是允许的：删除之后又改过的项目会被保留，并清掉墓碑（编辑晚于删除即胜出）
- 自动同步依赖"打开 App"这个动作，不是真正的后台定时任务；长期不打开就不会同步
- AI 抽取质量取决于模型：结果只进候选表，界面按"逐条确认"设计，不自动入库；
  审校结论必须带章节 id 才落库，旧格式（`第N章`）会被跳过并提示

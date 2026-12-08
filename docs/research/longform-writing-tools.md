# 长篇小说写作工具调研（面向「可道 Kedao」）

> 证据强度：**A**=本次实抓官方页/App Store 官方描述与评论；**B**=官方页面确认但细节未展开；**C**=公开资料/常识推断，未在本次抓取中核实。
> 抓取限制：web_search 后端 402 不可用；reddit/github/baidu/sudowrite/fictionary/worldanvil 等域名在本机出口（中国移动）不可达；知乎/豆瓣/小红书搜索同样不可达。故用户痛点原话主要来自 App Store 评论 RSS（真实用户、可核验）。

---

## 一、分组速评

### A. 中文网文平台工具（强在发布/数据/激励，弱在世界观建模）

| 产品 | 定位 | 价格 | 长篇强项 | 短板 |
|---|---|---|---|---|
| **作家助手**（阅文，A，4.81/36,559 评分，v5.26.0） | 起点系官方写作+发布客户端 | 免费 | 多端同步+多重备份、全文搜索、智能纠错、风险段落提示、一键发布（定时/预审）、作品数据（订阅/追读/收藏/打赏/稿酬）、**妙笔辅助**（查设定/找伏笔/算数值/理线索/挖角色）、拼字星球、灵感便签 | 世界观/关系无图谱化建模；移动端"只是手机版放大"；连章节顺序调整都没有 |
| **番茄作家助手**（字节，A，3.45/4,109） | 番茄小说作者端 | 免费 | N 年定时发表、多端同步+实时本地保存、**AI 专利错别字检测**、码字日历打卡、每日章节读完率/流量/互动数据、稿费提现 | 无结构化管理；评分最低（体验投诉集中）；强绑定单一平台 |
| **好好码字**（宝刊，A，4.87/11,071） | 第三方全功能码字 App | 免费 | **功能最全的国产第三方**：角色信息卡（角色分组/出场章节/人物关系）、**伏笔管理（关联正文位置、跟踪状态）**、角色出场统计、章节历史（时间线式：字数变化/修改行为/删除记录）、敏感词检测、脑图、素材库、全书搜索、一键排版、离线创作、数据统计（日/周/月/年）、长图分享 | 无 graph 级关系演化；无确定性校对规则；同步冲突靠人工 |
| **小黑屋云写作**（中文在线，A，3.43/804，2024-08 后停更） | 强制码字+云同步 | 免费 | **时光机**（版本回溯）、**黑词监测**（敏感词）、免费云端多平台同步、畅销榜数据 | 已停更，产品老化 |
| **口袋写作**（A，4.77/3,304） | 极简移动码字 | 免费 | 历史版本、回收站、后台恢复自动同步、文本缩放/快速滚动 | 无任何结构化管理 |
| 墨者写作 / 壹写作 / 汤圆创作 / 纯纯写作 / Effie / 诸葛码字 / 码字精灵（C） | 码字+大纲+统计；纯纯写作主打"绝不丢稿"与极简 | 订阅/买断 | 纯纯写作的"丢稿恐惧"营销点、Effie 的纯文本沉浸、墨者写作的敏感词与统计 | 普遍缺图谱/一致性/导出排版 |

### B. 英文结构派（Scrivener / Novelcrafter / Campfire / Plottr / LivingWriter）

- **Scrivener（A）**：$23.99 iOS 买断、Mac/Win $60+；binder + Scrivenings + corkboard + 研究资料并排 + Compile（docx/PDF/Final Draft/Markdown/epub 经编译）。**长篇标杆**。致命点：iOS 版 v1.2.4 / 2023-09-29 —— 近三年未更新；同步只支持 Dropbox（"not compatible with iCloud"）；用户评论高频：丢稿、搜不到、格式按钮崩溃、corkboard 移动端不可用。
- **Novelcrafter（A）**：$4/$8/$14/$20 每月（21 天试用）。Codex（角色/地点/wiki、Custom Details、**Mentions 全文出现处**、别名、标签、颜色高亮、**Mention Timeline**、**Progressions 随时间演化**）、Series 共享 Codex、Revision History、Marker Timeline、Grid/Matrix/Outline 规划、Scene Labels、Custom POV、Exclude from AI、Split/Pin 面板；AI：BYOK、Scene 自动摘要、**AI Character extraction**、Generate from Scene Beats、Chat/Advanced Review。移动端=响应式网页。
- **Campfire（A）**：模块化（Manuscript/Characters/Timeline/Maps/Calendar/Encyclopedia/Magic/Languages/Arcs/**Relationships**/Locations/Items…）；免费档限额（25,000 词、10 角色），Standard 年付 $12/月；**print-ready 导出 PDF/EPUB**、不限协作人数、免费移动 App（模块残缺）。
- **Plottr（B）**：自称 40,000+ 作家、可视化大纲+系列圣经；Timeline（多线/多层级）/Outline/Characters/Places/Tags/Notes/Idea Board + 移动 App；月/年/终身。
- **LivingWriter（C）**：云原生、章节拖拽、模板、目标与统计、AI 助手；SaaS 订阅。

### C. 英文 AI/审校派（Sudowrite / ProWritingAid / AutoCrit / Fictionary）

- **ProWritingAid（A）**：Story Critique 含 **Chapter Critique / Plot Analysis / Character Analysis / Manuscript Analysis / Virtual Beta Reader / Marketability Analysis**；Line Editing 含 Writing Reports/Rephrase/Sparks；Planning 含 Story Canvas；移动 App 仍标 Beta。
- **Sudowrite（C）**：Story Bible + Write/Describe/Rewrite/Expand/Brainstorm + **Story Engine**（按 beat 生成整章），按 credits 计费，$19 起；短板：贵、AI 腔、长篇连贯性弱。
- **AutoCrit / Fictionary（C）**：整稿风格与结构审校（Fictionary 的 Story Arc/场景要素打分），偏"编辑视角"而非写作环境。

### D. 通用组合

- **Obsidian + Longform（C）**：本地 Markdown、纯离线、插件拼装（Dataview 做关系表、Timeline 插件）；无原生图谱-正文联动校验。
- **Notion 模板（C）**：数据库做角色/场景表，自由但慢、无离线保障、无一致性校验。
- **Grammarly（C）**：句级语法，无长篇结构能力。

---

## 二、功能矩阵（●完整 ◐部分 ○无 ?未核实）

| 产品 | 档案 | 图谱 | 时间线 | 大纲/情节板 | 场景卡 | 快照 | 检索 | 一致性 | AI抽 | AI写 | 导出epub/docx | 协作 | 云 | 移动 | 离线 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| **可道（基线）** | ● | ● | ◐(演化带) | ◐(提示) | ○ | ● | ●(段落级+图谱线索) | ●(7 规则) | ● | ○(仅审校) | ○ | ○ | ◐(GitHub 私有仓) | ● | ● |
| 作家助手 | ◐(妙笔设定) | ○ | ○ | ◐ | ○ | ○ | ● | ◐(智能纠错) | ○ | ○ | ○ | ○ | ● | ● | ◐ |
| 番茄作家助手 | ○ | ○ | ○ | ○ | ○ | ○ | ◐ | ◐(AI 错别字) | ○ | ○ | ○ | ○ | ● | ● | ◐ |
| 好好码字 | ●(角色卡) | ◐(人物关系) | ◐(章节历史) | ●(脑图/大纲) | ○ | ◐(章节历史) | ● | ◐(敏感词) | ○ | ○ | ◐(TXT/DOCX) | ○ | ● | ● | ● |
| 小黑屋 | ○ | ○ | ○ | ◐ | ○ | ●(时光机) | ◐ | ◐(黑词) | ○ | ○ | ○ | ○ | ● | ● | ◐ |
| 口袋写作 | ○ | ○ | ○ | ○ | ○ | ◐ | ◐ | ○ | ○ | ○ | ○ | ○ | ● | ● | ● |
| Scrivener | ◐ | ○ | ○ | ●(corkboard) | ● | ○(靠备份) | ● | ○ | ○ | ○ | ● | ○ | ◐(Dropbox) | ◐ | ● |
| Novelcrafter | ● | ◐(Mentions/Progressions) | ●(Mention Timeline) | ●(Grid/Matrix) | ● | ● | ● | ◐(Review) | ● | ● | ● | ●(Specialist) | ● | ●(Web) | ○ |
| Campfire | ● | ●(Relationships) | ● | ●(Corkboard) | ◐ | ○ | ◐ | ○ | ○ | ○ | ●(PDF/EPUB) | ● | ● | ◐ | ○ |
| Plottr | ● | ◐ | ● | ● | ● | ○ | ○ | ○ | ○ | ○ | ◐ | ◐ | ● | ◐ | ◐ |
| Sudowrite | ●(Bible) | ○ | ○ | ◐ | ◐ | ◐ | ◐ | ○ | ◐ | ● | ○ | ○ | ● | ○ | ○ |
| World Anvil | ● | ◐ | ●(Aeon 集成) | ◐ | ○ | ◐ | ◐ | ○ | ○ | ○ | ◐ | ● | ● | ◐ | ○ |
| Aeon Timeline | ○ | ◐ | ● | ◐ | ◐ | ○ | ○ | ●(时间冲突) | ○ | ○ | ○ | ○ | ● | ◐ | ● |
| bibisco / yWriter | ● | ◐ | ◐ | ● | ● | ◐ | ◐ | ◐ | ○ | ○ | ● | ○ | ○ | ○ | ● |
| Dabble | ◐ | ○ | ○ | ● | ◐ | ◐ | ◐ | ○ | ○ | ◐ | ● | ○ | ● | ● | ◐ |
| Fictionary / AutoCrit | ● | ○ | ◐ | ◐ | ● | ○ | ◐ | ● | ○ | ○ | ◐ | ○ | ● | ○ | ○ |
| ProWritingAid | ◐(Canvas) | ○ | ○ | ◐ | ○ | ○ | ◐ | ● | ◐ | ◐ | ◐ | ○ | ● | ◐ | ○ |
| Obsidian+Longform | ◐ | ◐(图谱视图) | ◐ | ◐ | ○ | ●(Git) | ● | ○ | ○ | ○ | ◐(插件) | ◐ | ● | ● | ● |

**读矩阵**：可道在「图谱 + 关系演化 + 确定性一致性 + 段落级检索 + 离线」五项已处第一梯队（唯一同时满足离线+图谱+校验者）；缺口集中在**导出排版、结构板视图、写作统计、整稿审校报告、行内批注**。

---

## 三、「作家助手」类中文工具的具体强项 & 可借鉴点

1. **读者数据闭环（A）**：作家助手给订阅/追读/收藏/打赏/稿酬；番茄给"每日章节读完率 + 流量变化"。→ 这是中文作者真正的刚需信号。可道不可做平台数据，但可借鉴其**粒度与呈现方式**：把"章节完读"换成 **本地章节体检**（字数、节奏、对话占比、场景切换次数、钩子位置），命名为"章节表现面板"。
2. **码字激励（A）**：拼字星球/拼字比赛、码字日历打卡、关卡、排行榜、长图分享。→ 可道可做**纯本地**的每日目标 + 连续天数 + 年度文脉图 + 可分享长图（离线生成 PNG）。
3. **发布前自检（A）**：作家助手"风险段落提示 + 预审"、小黑屋"黑词监测"、好好码字"敏感词检测"、番茄"AI 错别字检测"。→ 可道已有 7 条确定性规则，**把规则集扩成两级：排版/标点/重复词（通用）+ 敏感词库（可导入自定义词表，离线本地匹配）**，是差异化护城河（平台工具只在发布时拦，可道可在写作时提示）。
4. **伏笔/线索台账（A）**：好好码字"伏笔管理（状态 + 关联正文位置）"、作家助手"找伏笔/理线索"。→ 这正是可道图谱可自然延伸的能力：**把"伏笔"建模为一种实体类型，用已有章节有效区间表示"埋伏—回收"的跨度**，成本极低、价值极高。
5. **极简移动体验（A）**：番茄/口袋/好好码字都把"打开就写、绝不丢稿"做到位；Scrivener 与作家助手 iPad 版的口碑崩塌都源于**移动端功能阉割 + 卡顿**。→ 可道三端原生 Flutter，应把"移动端 = 全功能"当卖点（用户原话："我都不需要你创新，直接搬PC端就行"，说明期待就是功能对齐）。
6. **素材/灵感（A）**：灵感便签、写作素材库、随机取名、悬浮参考窗。→ 可道已有实体档案，可补**随机取名器 + 悬浮参考窗（写作时侧栏常驻）**，成本低。

---

## 四、长篇作者真实痛点（原话，均 App Store 评论）

**丢稿与同步（最高频、最致命）**
- Scrivener iOS："the syncing of a project across devices is absolutely terrible. It frequently screws up the project file and makes it unusable."（2026-11-14）
- "About once a month I lose edits because they fail to sync... I don't understand why we're in 2026 and this app sucks so much at syncing."（2026-09-27）
- "the official answer on the forums has been 'You have a backup, right?'"（2026-09-15）
- 作家助手："写完，返回后，突然当着我的面消失了？？？回收站也没有"（2026-06-11）

**移动端被阉割 / 卡顿**
- Scrivener："The 'mobile' versions are essentially watered down version of the desktop"；"ios27 has killed the search function"
- 作家助手："界面完全搬照手机版本...直接搬PC端就行，这点要求这么多年都办不到吗"；"在ipad上会出现可以说是经常性地卡顿"

**结构管理缺失**
- 作家助手："连调整章节顺序这么基本的功能都没有"（2026-02-19）；Scrivener 用户："corkboard is the most touted feature, but inaccessible on mobile and tablet"

**平台审核与不确定性**
- 作家助手："架空历史的小说，他能真实存在吗？"（2026-12-05）；"申请签约书，预计审核5天。结果十几天了都没动静"（2026-11-17）

**价格与买断争议**
- Scrivener："I discovered that I would have to pay an additional $60 to install it on my computer."（2026-06-12）
- Campfire 免费档限额迫使升级（25,000 词/10 角色，A）

> ⚠️ 未能覆盖 Reddit/知乎/豆瓣/小红书（网络不可达），以上为可核验的一手来源；Reddit r/writing 常见抱怨（记忆/推测 C）：Scrivener 学习曲线与 Compile 复杂、Sudowrite 成本与 AI 腔、World Anvil 卡顿与订阅墙。

---

## 五、可道「缺但竞品已验证」的能力（排序=证据强度×差距）

1. **导出/排版（epub/docx）** — Scrivener Compile、Campfire print-ready PDF/EPUB、Novelcrafter Export 全都有；可道零导出。长篇作者的终点就是交付稿。**确认缺失**。
2. **写作统计与目标激励** — 番茄码字日历、好好码字日/周/月/年统计、作家助手拼字星球；可道无统计层。低成本、高留存。
3. **伏笔/线索台账** — 好好码字（状态+正文位置）、作家助手（找伏笔）、AutoCrit（Plot Analysis）；可道图谱可零成本扩展。
4. **场景卡/结构板视图** — Plottr Timeline、Novelcrafter Grid/Matrix、Campfire Corkboard；可道只有线性章节+演化带，缺"拖拽重排 + 场景粒度"。
5. **AI 整稿/章节审校报告（打分+问题清单）** — ProWritingAid Chapter/Manuscript Critique、Virtual Beta Reader、Novelcrafter Review、AutoCrit；可道仅有"本章审校"，缺**报告化输出与跨章累计**。
6. **行内批注/待办 marker** — Scrivener 评论脚注、Novelcrafter Marker+Timeline；可道无。
7. **敏感词/风险词自检** — 作家助手、小黑屋、好好码字三家均有；可道 7 规则不含。
8. **事件时间线（非关系演化）** — Aeon/Plottr/Campfire Timeline；可道是"关系演化带"而非"事件序列"，长篇多线叙事会缺。
9. **悬浮参考窗/随机取名/灵感便签** — 作家助手、好好码字；小成本提升写中体验。
10. **协作** — Campfire/Novelcrafter 有；**对可道是反向价值**（离线单机是卖点，不建议做）。

---

## 六、建议补的 Top 5（含理由）

| # | 能力 | 理由（竞品验证 + 可道契合度） |
|---|---|---|
| 1 | **导出排版：docx + epub（含章节标题样式/目录/自定义模板）** | 唯一"完全没有"却"所有竞品都有"的硬缺口；Scrivener 靠 Compile 建立 20 年护城河、Campfire 以 print-ready 导出为付费理由。可道已有章节结构与实体，导出是纯增量工程，且离线可完成（不依赖云）。 |
| 2 | **伏笔/线索台账（实体类型 + 埋伏章→回收章区间 + 未回收提醒）** | 中文网文作者刚需（作家助手"找伏笔"、好好码字"伏笔管理"），英文侧对应 AutoCrit 的 Plot Analysis。可道已有"带章节有效区间的关系"，把伏笔建成 `Promise` 实体即可复用图谱、时间带与 7 规则引擎，边际成本最低、差异化最大。 |
| 3 | **章节体检 + 写作统计面板（本地）** | 中文平台把"数据"当核心留存手段（番茄完读率、好好码字多维统计、拼字激励），但都需要平台；可道可做**纯本地版**：字数/对话比/场景切换/句长分布 + 每日目标 + 连续天数 + 年度热力图。零网络、零成本，直接补上留存层。 |
| 4 | **AI 审校报告化（章节评分卡 + 跨章累积问题清单 + 一键定位）** | ProWritingAid 的 Chapter/Manuscript Critique + Virtual Beta Reader 与 Novelcrafter Review 已验证付费价值；可道已有"本章审校"，只差把输出变成**可追踪、可勾选、可跳转正文**的报告。让现有 AI 投资翻倍。 |
| 5 | **结构板视图（场景卡 + 拖拽重排，与图谱/时间带联动）** | Plottr（可视化大纲）、Novelcrafter（Grid/Matrix）、Scrivener（corkboard）三家核心卖点，且用户抱怨集中在"移动端没有 corkboard"。可道做"场景卡 ↔ 实体 ↔ 章节区间"三向联动是竞品都没有的形态，能把现有图谱优势转成可见的规划体验。 |

**不推荐补**：协作/评论（与离线单机定位冲突）、云端同步扩到第三方（可道 GitHub 私有仓已够，且 Scrivener 的 Dropbox 灾难证明"同步即风险源"）、社区/排行榜（需服务端，破坏本地优先）。

**可道应放大的既有优势（写进产品叙事）**：① 真离线 + 无平台锁定（对照 Scrivener/Dropbox 丢稿、World Anvil/Novelcrafter 在线依赖、作家助手审核不确定性）；② 关系随章节演化（全场唯一，Novelcrafter 的 Progressions/Mention Timeline 最接近但仍非"带有效区间的图关系"）；③ 确定性 7 规则（比 LLM 审校稳定、可解释、可离线）；④ 段落级检索携带图谱线索（竞品只有全文搜索）。

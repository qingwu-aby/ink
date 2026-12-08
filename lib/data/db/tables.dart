import 'package:drift/drift.dart';

@DataClassName('Project')
class Projects extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// 跨设备稳定标识：同步时用它认「同一个项目」，本地自增 id 不参与同步
  TextColumn get syncId => text().nullable().unique()();
  TextColumn get title => text().withLength(min: 1, max: 120)();
  TextColumn get genre => text().withDefault(const Constant(''))();
  TextColumn get synopsis => text().withDefault(const Constant(''))();
  IntColumn get wordGoal => integer().withDefault(const Constant(0))();

  /// 每日码字目标（字），0 = 不设目标
  IntColumn get dailyGoal => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  /// 回收站标记：非空 = 已删除但还能恢复（30 天后自动清理）
  DateTimeColumn get deletedAt => dateTime().nullable()();
}

@DataClassName('Chapter')
class Chapters extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get projectId =>
      integer().references(Projects, #id, onDelete: KeyAction.cascade)();
  IntColumn get index => integer()();
  TextColumn get title => text().withDefault(const Constant(''))();
  TextColumn get body => text().withDefault(const Constant(''))();
  TextColumn get status => text().withDefault(const Constant('draft'))();
  IntColumn get wordCount => integer().withDefault(const Constant(0))();
  TextColumn get note => text().withDefault(const Constant(''))();

  /// 归在哪一卷（总纲里的卷）。空 = 还没分卷。
  ///
  /// 不加外键：卷只是「更粗的分组」，删卷时把这一列清空就行，
  /// 让章节因为删卷而连带消失（或反过来挡住删卷）都不合适。
  IntColumn get volumeId => integer().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('Entity')
class Entities extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get projectId =>
      integer().references(Projects, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => text().withDefault(const Constant('character'))();
  TextColumn get name => text().withLength(min: 1, max: 60)();
  /// JSON 数组字符串，如 ["小沈","砚之"]
  TextColumn get aliases => text().withDefault(const Constant('[]'))();
  TextColumn get summary => text().withDefault(const Constant(''))();
  IntColumn get importance => integer().withDefault(const Constant(3))();
  TextColumn get status => text().withDefault(const Constant('alive'))();
  /// 该角色在哪一章退场（用于死亡后出场校验）
  IntColumn get deathChapter => integer().nullable()();
  TextColumn get tags => text().withDefault(const Constant('[]'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('Relation')
class Relations extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get projectId =>
      integer().references(Projects, #id, onDelete: KeyAction.cascade)();
  IntColumn get fromId =>
      integer().references(Entities, #id, onDelete: KeyAction.cascade)();
  IntColumn get toId =>
      integer().references(Entities, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => text().withDefault(const Constant('other'))();
  IntColumn get strength => integer().withDefault(const Constant(3))();
  TextColumn get note => text().withDefault(const Constant(''))();
  /// 关系生效的章节区间（含首尾）；validTo 为空表示"至今"
  IntColumn get validFrom => integer().withDefault(const Constant(1))();
  IntColumn get validTo => integer().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('Mention')
class Mentions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get chapterId =>
      integer().references(Chapters, #id, onDelete: KeyAction.cascade)();
  IntColumn get entityId =>
      integer().references(Entities, #id, onDelete: KeyAction.cascade)();
  IntColumn get start => integer()();
  IntColumn get end => integer()();
  TextColumn get surface => text().withDefault(const Constant(''))();
}

/// 段落索引：正文按段落切开存一份，用来做全文检索和"某角色出现过的所有段落"。
///
/// 不引入 FTS5：段落是最小检索单位，`LIKE` 扫几十万字的段落表在手机上仍是毫秒级，
/// 而中文分词器对自造名字的召回率远不如"实体词典 + 原文扫描"。
@DataClassName('Paragraph')
class Paragraphs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get chapterId =>
      integer().references(Chapters, #id, onDelete: KeyAction.cascade)();
  IntColumn get projectId =>
      integer().references(Projects, #id, onDelete: KeyAction.cascade)();

  /// 章内段落序号（从 0 开始）
  IntColumn get index => integer()();

  /// 在章节正文中的字符区间，用来回跳和高亮
  IntColumn get start => integer()();
  IntColumn get end => integer()();

  /// 段落文本。不能叫 text —— 那是 drift Table 上的方法名，会冲突
  TextColumn get content => text()();
}

/// 故事内的「发生了什么事」：时间线 / 时代背景 / 正传事件。
///
/// 和正文里提到的「提及」不同：事件是作者显式记录的一条客观事实，
/// 可以被多个章节引用，也可以只属于回忆（前史）。
@DataClassName('StoryEvent')
class Events extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get projectId =>
      integer().references(Projects, #id, onDelete: KeyAction.cascade)();
  IntColumn get chapterId => integer().nullable()();
  TextColumn get title => text()();
  TextColumn get detail => text().withDefault(const Constant(''))();

  /// 参与实体名（JSON 数组，和实体表用名字对齐，同步时不必换 id）
  TextColumn get participants => text().withDefault(const Constant('[]'))();

  /// 故事内时间文本，如「建元七年冬」；排序仍用 order
  TextColumn get whenText => text().withDefault(const Constant(''))();

  /// plot = 正传事件，backstory = 前史，world = 时代背景
  TextColumn get kind => text().withDefault(const Constant('plot'))();
  IntColumn get order => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

@DataClassName('Foreshadow')
class Foreshadows extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get projectId =>
      integer().references(Projects, #id, onDelete: KeyAction.cascade)();
  TextColumn get hook => text()();
  IntColumn get plantedChapter => integer().withDefault(const Constant(1))();
  IntColumn get resolvedChapter => integer().nullable()();

  /// open = 还悬着，resolved = 已回收，abandoned = 放弃这条线（不再提醒）
  TextColumn get status => text().withDefault(const Constant('open'))();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

/// 场景卡：比「一章」更细的写作单位。
///
/// 网文/长篇小说里一章常常由 2-5 个场景组成，作者按场景推进（目标 → 冲突 → 结果），
/// 场景卡用来在动笔前把节拍排好，写正文时按场景引用。
@DataClassName('Scene')
class Scenes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get projectId =>
      integer().references(Projects, #id, onDelete: KeyAction.cascade)();
  IntColumn get chapterId =>
      integer().references(Chapters, #id, onDelete: KeyAction.cascade)();

  /// 本章内的场景序号（从 0 开始）
  IntColumn get index => integer()();
  TextColumn get title => text().withDefault(const Constant(''))();

  /// 场景三要素：目标 / 冲突 / 结果。没填也能用，只是提醒牌
  TextColumn get goal => text().withDefault(const Constant(''))();
  TextColumn get conflict => text().withDefault(const Constant(''))();
  TextColumn get outcome => text().withDefault(const Constant(''))();

  /// 视角人物名（留给以后做 POV 统计）
  TextColumn get pov => text().withDefault(const Constant(''))();

  /// planned = 待写，written = 正文已覆盖，done = 定稿
  TextColumn get status => text().withDefault(const Constant('planned'))();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

/// 章节历史版本：每次手动保存/大改留一份，写崩了能退回去。
@DataClassName('ChapterVersion')
class ChapterVersions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get projectId =>
      integer().references(Projects, #id, onDelete: KeyAction.cascade)();
  IntColumn get chapterId =>
      integer().references(Chapters, #id, onDelete: KeyAction.cascade)();
  TextColumn get body => text()();
  IntColumn get wordCount => integer().withDefault(const Constant(0))();

  /// manual = 用户手动存点，auto = 自动快照（定时/改动阈值触发）
  TextColumn get source => text().withDefault(const Constant('manual'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// 一次 AI 审校的结论落库，跨章累积、可勾掉。
@DataClassName('ReviewIssue')
class ReviewIssues extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get projectId =>
      integer().references(Projects, #id, onDelete: KeyAction.cascade)();
  IntColumn get chapterId =>
      integer().references(Chapters, #id, onDelete: KeyAction.cascade)();

  /// 规则名 / 检查项标题
  TextColumn get title => text()();
  TextColumn get detail => text().withDefault(const Constant(''))();

  /// error / warning / hint，和 LintLevel 对齐
  TextColumn get severity => text().withDefault(const Constant('warning'))();

  /// open = 待处理，fixed = 已修，ignored = 不理
  TextColumn get status => text().withDefault(const Constant('open'))();

  /// 去重指纹：同一章同一处问题重复审校时更新而不是再插一条
  TextColumn get fingerprint => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

/// AI 从正文里抽出来的实体/关系，先落成待确认候选，作者点了才进档案。
@DataClassName('ExtractionCandidate')
class ExtractionCandidates extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get projectId =>
      integer().references(Projects, #id, onDelete: KeyAction.cascade)();
  IntColumn get chapterId =>
      integer().references(Chapters, #id, onDelete: KeyAction.cascade)();

  /// entity / relation
  TextColumn get kind => text()();
  TextColumn get payload => text()();

  /// pending / accepted / rejected
  TextColumn get status => text().withDefault(const Constant('pending'))();

  /// 证据原文（AI 给出的那半句）
  TextColumn get evidence => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// 每日净增字数：写码字热力图和日/周/月统计用。
@DataClassName('DailyWord')
class DailyWords extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get projectId =>
      integer().references(Projects, #id, onDelete: KeyAction.cascade)();

  /// 天，格式 yyyy-MM-dd（本地时区）
  TextColumn get day => text()();

  /// 当天净增字数（新增为正，删减为负）
  IntColumn get words => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {projectId, day},
      ];
}

/// 情节线：主线 / 感情线 / 复仇线……
@DataClassName('Plotline')
class Plotlines extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get projectId =>
      integer().references(Projects, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  TextColumn get color => text().withDefault(const Constant(''))();
  IntColumn get sort => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

/// 情节线上的一个节拍，挂在某一章上：矩阵的一格。
@DataClassName('PlotlineBeat')
class PlotlineBeats extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get plotlineId =>
      integer().references(Plotlines, #id, onDelete: KeyAction.cascade)();
  IntColumn get projectId =>
      integer().references(Projects, #id, onDelete: KeyAction.cascade)();
  IntColumn get chapterId =>
      integer().references(Chapters, #id, onDelete: KeyAction.cascade)();
  TextColumn get label => text().withDefault(const Constant(''))();

  /// beat = 推进，twist = 反转，reveal = 揭露，resolved = 收束
  TextColumn get kind => text().withDefault(const Constant('beat'))();
  IntColumn get sort => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

/// 实体设定里的数值事实：等级、年龄、悬赏金、兵力……
///
/// 存成 key + 数值 + 生效章节，就能做「等级不可回退」这类确定性校验。
@DataClassName('EntityFact')
class EntityFacts extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get projectId =>
      integer().references(Projects, #id, onDelete: KeyAction.cascade)();
  IntColumn get entityId =>
      integer().references(Entities, #id, onDelete: KeyAction.cascade)();

  /// 事实名，如「修为等级」「年龄」「悬赏金」
  TextColumn get factKey => text()();
  TextColumn get valueText => text().withDefault(const Constant(''))();

  /// 可比较的数值（没有数值的事实留空，只做展示）
  RealColumn get numericValue => real().nullable()();

  /// 该取值从第几章开始生效
  IntColumn get sinceChapter => integer().withDefault(const Constant(1))();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

/// 章纲：一章一张的「写之前先想清楚」卡片。
///
/// 和场景卡（Scenes）的分工：场景卡是「本章内部怎么推进」，章纲是「本章在全书里
/// 承担什么」——目标、冲突、章末钩子、要兑现/回收的伏笔、字数预算，以及写完后的
/// 一行概要。章纲只和数据强相关的东西落库，正文还是写在 Chapters.body 里。
@DataClassName('ChapterOutline')
class ChapterOutlines extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get projectId =>
      integer().references(Projects, #id, onDelete: KeyAction.cascade)();
  IntColumn get chapterId =>
      integer().references(Chapters, #id, onDelete: KeyAction.cascade)();

  /// 本章目标：读者合上这章时应该知道/看到什么
  TextColumn get goal => text().withDefault(const Constant(''))();

  /// 核心冲突：谁挡着谁，为什么这章必须发生
  TextColumn get conflict => text().withDefault(const Constant(''))();

  /// 章末钩子：断章处留的悬念
  TextColumn get hook => text().withDefault(const Constant(''))();

  /// 兑现/回收：本章埋下或收掉的伏笔
  TextColumn get payoff => text().withDefault(const Constant(''))();

  /// 视角人物（多线叙事时用来防串线）
  TextColumn get pov => text().withDefault(const Constant(''))();

  /// 字数预算，0 = 不定
  IntColumn get wordBudget => integer().withDefault(const Constant(0))();

  /// 一行概要：可以是作者手写，也可以从正文确定性回填（不调 AI）
  TextColumn get summary => text().withDefault(const Constant(''))();

  /// 自由笔记：原文大纲里没归类的句子放这里，导入时不丢信息
  TextColumn get note => text().withDefault(const Constant(''))();

  /// manual = 手写，import = 文档导入，digest = 从正文回填
  TextColumn get source => text().withDefault(const Constant('manual'))();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {chapterId},
      ];
}

/// 全书总纲：一本书一份，压着整本书的「一句话故事 + 主题 + 主线 + 结局」。
///
/// 它是这一堆表的总入口：卷（Volumes）从它分下来，章（Chapters）挂在卷下，
/// 章纲（ChapterOutlines）再往下落。写作时从上往下看，写完从下往上回填。
@DataClassName('BookPlan')
class BookPlans extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get projectId =>
      integer().references(Projects, #id, onDelete: KeyAction.cascade)();

  /// 一句话故事：这本书到底讲什么（卖给编辑的那句）
  TextColumn get logline => text().withDefault(const Constant(''))();

  /// 主题：想说的道理，读者合上书之后剩下的那句
  TextColumn get theme => text().withDefault(const Constant(''))();

  /// 设定底色：世界观/时代/规则里最容易写崩的那一条
  TextColumn get premise => text().withDefault(const Constant(''))();

  /// 主线：主角从哪儿走到哪儿，中间最大的那根弦
  TextColumn get mainArc => text().withDefault(const Constant(''))();

  /// 结局：终点是什么，用来判断每一章是不是在往那儿走
  TextColumn get ending => text().withDefault(const Constant(''))();

  /// 基调：爽、虐、悬、暖……给全书定个口味
  TextColumn get tone => text().withDefault(const Constant(''))();

  /// 其他约束：篇幅、读者、参考书、忌讳
  TextColumn get notes => text().withDefault(const Constant(''))();

  /// manual = 作者手写；digest = 从正文/卷概要汇总生成
  TextColumn get source => text().withDefault(const Constant('manual'))();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {projectId},
      ];
}

/// 卷：总纲和章节之间的一层。
///
/// 网文一本几百章，直接铺平看不出版块；卷让「第一卷：入门」这一层先立起来，
/// 每卷有自己的目标、概要和字数预算。章节通过 `Chapters.volumeId` 归到卷下。
@DataClassName('Volume')
class Volumes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get projectId =>
      integer().references(Projects, #id, onDelete: KeyAction.cascade)();

  /// 卷序（从 1 开始）
  IntColumn get index => integer()();
  TextColumn get title => text().withDefault(const Constant(''))();

  /// 这一卷要完成什么（主角从 A 到 B、拿到什么、失去什么）
  TextColumn get goal => text().withDefault(const Constant(''))();

  /// 卷概要：可以是手写，也可以从本卷各章概要汇总回填
  TextColumn get summary => text().withDefault(const Constant(''))();

  /// planned = 只排了，writing = 在写，done = 写完
  TextColumn get status => text().withDefault(const Constant('planned'))();

  /// 本卷字数预算，0 = 不定
  IntColumn get wordBudget => integer().withDefault(const Constant(0))();

  /// 预期章数区间（0 = 没定）。网文一卷通常 25–30 章，写偏了能一眼看出来。
  IntColumn get expectedChaptersMin => integer().withDefault(const Constant(0))();
  IntColumn get expectedChaptersMax => integer().withDefault(const Constant(0))();

  /// 境界跃迁，例：蕴灵 → 铭印。自由文本，不建枚举（每个作者的体系都不一样）。
  TextColumn get realmSpan => text().withDefault(const Constant(''))();

  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {projectId, index},
      ];
}

/// 已删除项目的墓碑。
///
/// 不同步删除会出两种事故：A 删了 B 还留着，然后 B 又把它推回仓库（复活）；
/// 或者两边各自留一份幽灵。墓碑就是"这个 syncId 在某个时刻被删了"的公开告示，
/// 谁的更新时间早于这个时刻，就跟着删。
@DataClassName('ProjectTombstone')
class ProjectTombstones extends Table {
  TextColumn get syncId => text()();
  TextColumn get title => text().withDefault(const Constant(''))();

  /// 哪台设备删的，翻仓库历史时能对上人（设备）
  TextColumn get deviceId => text().withDefault(const Constant(''))();
  DateTimeColumn get deletedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {syncId};
}

/// 上次同步时，每个项目在本地/远端的 updatedAt 水位。
///
/// 没有它就分不清"我改了"和"他改了"：只能比谁的时间更新（LWW），
/// 而两边都改过时，较新的那份会静默吃掉另一份。
@DataClassName('SyncMark')
class SyncMarks extends Table {
  TextColumn get syncId => text()();
  DateTimeColumn get localUpdatedAt => dateTime()();
  DateTimeColumn get remoteUpdatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {syncId};
}

@DataClassName('AppSetting')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {key};
}

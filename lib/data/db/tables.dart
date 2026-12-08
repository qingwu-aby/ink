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

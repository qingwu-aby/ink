import 'dart:convert';

/// 同步文件的格式版本。改结构时 +1，读的时候能识别旧文件。
///
/// v1 → v2：新增结构化写作数据（场景卡、情节线节拍、事件、数值事实、
/// 章节历史版本、AI 审校结果、每日字数）。所有新字段都是可选的，
/// 所以 v1 的旧文件仍然能被 v2 读出（缺的字段按默认值补齐）。
const int kLibraryFormatVersion = 4;

/// 一份完整的书库快照。这也是写进 GitHub 那个 JSON 文件的内容。
class LibraryBundle {
  const LibraryBundle({
    required this.projects,
    required this.deviceId,
    required this.exportedAt,
    this.tombstones = const [],
    this.version = kLibraryFormatVersion,
  });

  final int version;
  final String deviceId;
  final DateTime exportedAt;
  final List<ProjectBundle> projects;

  /// 已删除项目的墓碑：别的设备据此把本地同名项目也删掉
  final List<TombstoneBundle> tombstones;

  bool get isEmpty => projects.isEmpty;

  Map<String, dynamic> toJson() => {
        'format': 'mopu.library',
        'version': version,
        'deviceId': deviceId,
        'exportedAt': exportedAt.toUtc().toIso8601String(),
        'projects': [for (final project in projects) project.toJson()],
        if (tombstones.isNotEmpty)
          'tombstones': [for (final tombstone in tombstones) tombstone.toJson()],
      };

  String encode({bool pretty = true}) =>
      pretty ? const JsonEncoder.withIndent('  ').convert(toJson()) : jsonEncode(toJson());

  /// 只覆盖内容、不含导出时间的哈希：用来判断「要不要推」。
  String get contentHash => _stableHash(jsonEncode({
        'projects': [for (final project in projects) project.toJson()],
        'tombstones': [for (final tombstone in tombstones) tombstone.toJson()],
      }));

  static LibraryBundle fromJson(Map<String, dynamic> json) {
    final rawProjects = json['projects'];
    return LibraryBundle(
      // 没有 version 字段的历史文件按 v1 处理；不能把缺失字段误判为
      // 当前格式，否则导入旧快照时会把本地新增结构（如书级总纲）当成删除。
      version: _int(json['version'], 1),
      deviceId: '${json['deviceId'] ?? ''}',
      exportedAt: DateTime.tryParse('${json['exportedAt'] ?? ''}') ?? DateTime.now().toUtc(),
      projects: [
        if (rawProjects is List)
          for (final raw in rawProjects)
            if (raw is Map) ProjectBundle.fromJson(raw.cast<String, dynamic>()),
      ],
      tombstones: [
        if (json['tombstones'] is List)
          for (final raw in _list(json['tombstones']))
            if (raw is Map) TombstoneBundle.fromJson(raw.cast<String, dynamic>()),
      ],
    );
  }

  static LibraryBundle decode(String text) {
    final decoded = jsonDecode(text);
    if (decoded is! Map) throw const FormatException('同步文件不是 JSON 对象');
    final map = decoded.cast<String, dynamic>();
    if (map['format'] != 'mopu.library') {
      throw const FormatException('这不是可道的同步文件');
    }
    final version = _int(map['version'], 1);
    if (version > kLibraryFormatVersion) {
      throw FormatException('同步文件版本 $version 比当前 App 新，请先升级');
    }
    return LibraryBundle.fromJson(map);
  }
}

class ProjectBundle {
  const ProjectBundle({
    required this.syncId,
    required this.title,
    required this.genre,
    required this.synopsis,
    required this.wordGoal,
    required this.updatedAt,
    required this.chapters,
    this.deletedAt,
    required this.entities,
    required this.relations,
    required this.foreshadows,
    this.dailyGoal = 0,
    this.events = const [],
    this.plotlines = const [],
    this.dailyWords = const [],
    this.volumes = const [],
    this.bookPlan,
  });

  final String syncId;
  final String title;
  final String genre;
  final String synopsis;
  final int wordGoal;
  final DateTime updatedAt;

  /// 非空 = 在回收站里（同步过去，别的设备也进回收站）
  final DateTime? deletedAt;
  final List<ChapterBundle> chapters;
  final List<EntityBundle> entities;
  final List<RelationBundle> relations;
  final List<ForeshadowBundle> foreshadows;

  /// 每日字数目标（0 = 未设置）
  final int dailyGoal;

  /// 事件时间线（章内事件按 chapterIndex 归位）
  final List<EventBundle> events;

  /// 情节线 + 每条线上的节拍
  final List<PlotlineBundle> plotlines;

  /// 码字日历：只有最近若干天有意义，导入时按「取较大值」合并
  final List<DailyWordBundle> dailyWords;

  /// 卷：按 index 归位，章通过 [ChapterBundle.volume] 挂到卷上
  final List<VolumeBundle> volumes;

  /// 全书总纲：一本书一份
  final BookPlanBundle? bookPlan;

  Map<String, dynamic> toJson() => {
        'syncId': syncId,
        'title': title,
        'genre': genre,
        'synopsis': synopsis,
        'wordGoal': wordGoal,
        if (dailyGoal > 0) 'dailyGoal': dailyGoal,
        'updatedAt': updatedAt.toUtc().toIso8601String(),
        if (deletedAt != null) 'deletedAt': deletedAt!.toUtc().toIso8601String(),
        'chapters': [for (final chapter in chapters) chapter.toJson()],
        'entities': [for (final entity in entities) entity.toJson()],
        'relations': [for (final relation in relations) relation.toJson()],
        'foreshadows': [for (final item in foreshadows) item.toJson()],
        if (events.isNotEmpty) 'events': [for (final item in events) item.toJson()],
        if (plotlines.isNotEmpty) 'plotlines': [for (final item in plotlines) item.toJson()],
        if (dailyWords.isNotEmpty) 'dailyWords': [for (final item in dailyWords) item.toJson()],
        if (volumes.isNotEmpty) 'volumes': [for (final item in volumes) item.toJson()],
        if (bookPlan != null) 'bookPlan': bookPlan!.toJson(),
      };

  static ProjectBundle fromJson(Map<String, dynamic> json) => ProjectBundle(
        syncId: '${json['syncId'] ?? ''}',
        title: '${json['title'] ?? '未命名'}',
        genre: '${json['genre'] ?? ''}',
        synopsis: '${json['synopsis'] ?? ''}',
        wordGoal: _int(json['wordGoal'], 0),
        dailyGoal: _int(json['dailyGoal'], 0),
        updatedAt: DateTime.tryParse('${json['updatedAt'] ?? ''}') ?? DateTime.fromMillisecondsSinceEpoch(0),
        deletedAt: json['deletedAt'] == null ? null : DateTime.tryParse('${json['deletedAt']}'),
        chapters: [
          for (final raw in _list(json['chapters']))
            if (raw is Map) ChapterBundle.fromJson(raw.cast<String, dynamic>()),
        ],
        entities: [
          for (final raw in _list(json['entities']))
            if (raw is Map) EntityBundle.fromJson(raw.cast<String, dynamic>()),
        ],
        relations: [
          for (final raw in _list(json['relations']))
            if (raw is Map) RelationBundle.fromJson(raw.cast<String, dynamic>()),
        ],
        foreshadows: [
          for (final raw in _list(json['foreshadows']))
            if (raw is Map) ForeshadowBundle.fromJson(raw.cast<String, dynamic>()),
        ],
        events: [
          for (final raw in _list(json['events']))
            if (raw is Map) EventBundle.fromJson(raw.cast<String, dynamic>()),
        ],
        plotlines: [
          for (final raw in _list(json['plotlines']))
            if (raw is Map) PlotlineBundle.fromJson(raw.cast<String, dynamic>()),
        ],
        dailyWords: [
          for (final raw in _list(json['dailyWords']))
            if (raw is Map) DailyWordBundle.fromJson(raw.cast<String, dynamic>()),
        ],
        volumes: [
          for (final raw in _list(json['volumes']))
            if (raw is Map) VolumeBundle.fromJson(raw.cast<String, dynamic>()),
        ],
        bookPlan: json['bookPlan'] is Map
            ? BookPlanBundle.fromJson((json['bookPlan'] as Map).cast<String, dynamic>())
            : null,
      );
}

/// 卷的同步形态，`index` 是唯一身份（章用同样的序号挂上来）。
class VolumeBundle {
  const VolumeBundle({
    required this.index,
    this.title = '',
    this.goal = '',
    this.summary = '',
    this.status = 'planned',
    this.wordBudget = 0,
    this.expectedChaptersMin = 0,
    this.expectedChaptersMax = 0,
    this.realmSpan = '',
  });

  final int index;
  final String title;
  final String goal;
  final String summary;
  final String status;
  final int wordBudget;

  /// 预期章数区间（0 = 没定）；老快照没有这两个键，读出来是 0。
  final int expectedChaptersMin;
  final int expectedChaptersMax;

  /// 境界跃迁，例：蕴灵 → 铭印
  final String realmSpan;

  Map<String, dynamic> toJson() => {
        'index': index,
        if (title.isNotEmpty) 'title': title,
        if (goal.isNotEmpty) 'goal': goal,
        if (summary.isNotEmpty) 'summary': summary,
        if (status.isNotEmpty) 'status': status,
        if (wordBudget > 0) 'wordBudget': wordBudget,
        if (expectedChaptersMin > 0) 'expectedChaptersMin': expectedChaptersMin,
        if (expectedChaptersMax > 0) 'expectedChaptersMax': expectedChaptersMax,
        if (realmSpan.isNotEmpty) 'realmSpan': realmSpan,
      };

  static VolumeBundle fromJson(Map<String, dynamic> json) => VolumeBundle(
        index: _int(json['index'], 1),
        title: '${json['title'] ?? ''}',
        goal: '${json['goal'] ?? ''}',
        summary: '${json['summary'] ?? ''}',
        status: '${json['status'] ?? 'planned'}',
        wordBudget: _int(json['wordBudget'], 0),
        expectedChaptersMin: _int(json['expectedChaptersMin'], 0),
        expectedChaptersMax: _int(json['expectedChaptersMax'], 0),
        realmSpan: '${json['realmSpan'] ?? ''}',
      );
}

/// 全书总纲的同步形态。
class BookPlanBundle {
  const BookPlanBundle({
    this.logline = '',
    this.theme = '',
    this.premise = '',
    this.mainArc = '',
    this.ending = '',
    this.tone = '',
    this.notes = '',
    this.source = 'manual',
  });

  final String logline;
  final String theme;
  final String premise;
  final String mainArc;
  final String ending;
  final String tone;
  final String notes;
  final String source;

  bool get isEmpty =>
      logline.isEmpty &&
      theme.isEmpty &&
      premise.isEmpty &&
      mainArc.isEmpty &&
      ending.isEmpty &&
      tone.isEmpty &&
      notes.isEmpty;

  Map<String, dynamic> toJson() => {
        if (logline.isNotEmpty) 'logline': logline,
        if (theme.isNotEmpty) 'theme': theme,
        if (premise.isNotEmpty) 'premise': premise,
        if (mainArc.isNotEmpty) 'mainArc': mainArc,
        if (ending.isNotEmpty) 'ending': ending,
        if (tone.isNotEmpty) 'tone': tone,
        if (notes.isNotEmpty) 'notes': notes,
        if (source.isNotEmpty) 'source': source,
      };

  static BookPlanBundle fromJson(Map<String, dynamic> json) => BookPlanBundle(
        logline: '${json['logline'] ?? ''}',
        theme: '${json['theme'] ?? ''}',
        premise: '${json['premise'] ?? ''}',
        mainArc: '${json['mainArc'] ?? ''}',
        ending: '${json['ending'] ?? ''}',
        tone: '${json['tone'] ?? ''}',
        notes: '${json['notes'] ?? ''}',
        source: '${json['source'] ?? 'manual'}',
      );
}

class TombstoneBundle {
  const TombstoneBundle({
    required this.syncId,
    required this.title,
    required this.deletedAt,
    this.deviceId = '',
  });

  final String syncId;
  final String title;
  final String deviceId;
  final DateTime deletedAt;

  Map<String, dynamic> toJson() => {
        'syncId': syncId,
        'title': title,
        if (deviceId.isNotEmpty) 'deviceId': deviceId,
        'deletedAt': deletedAt.toUtc().toIso8601String(),
      };

  static TombstoneBundle fromJson(Map<String, dynamic> json) => TombstoneBundle(
        syncId: '${json['syncId'] ?? ''}',
        title: '${json['title'] ?? ''}',
        deviceId: '${json['deviceId'] ?? ''}',
        deletedAt: DateTime.tryParse('${json['deletedAt'] ?? ''}') ?? DateTime.fromMillisecondsSinceEpoch(0),
      );
}

class ChapterBundle {
  const ChapterBundle({
    required this.index,
    required this.title,
    required this.body,
    required this.status,
    required this.note,
    this.scenes = const [],
    this.versions = const [],
    this.reviewIssues = const [],
    this.outline,
    this.volume,
  });

  final int index;
  final String title;
  final String body;
  final String status;
  final String note;

  /// 场景卡：挂在章下，所以用章节序号（index）而不是本地 id 标识归属
  final List<SceneBundle> scenes;

  /// 最近的历史版本（只带最新的几条，避免同步文件无限膨胀）
  final List<VersionBundle> versions;

  /// AI 审校结果（含已勾掉的状态，这样换个设备也记得处理过）
  final List<ReviewIssueBundle> reviewIssues;

  /// 章纲：目标 / 冲突 / 钩子 / 爽点 / 视角 / 字数预算 / 概要
  final OutlineBundle? outline;

  /// 所属卷的序号（null = 未分卷）
  final int? volume;

  Map<String, dynamic> toJson() => {
        'index': index,
        'title': title,
        'status': status,
        'note': note,
        'body': body,
        if (volume != null) 'volume': volume,
        if (scenes.isNotEmpty) 'scenes': [for (final item in scenes) item.toJson()],
        if (versions.isNotEmpty) 'versions': [for (final item in versions) item.toJson()],
        if (reviewIssues.isNotEmpty)
          'reviewIssues': [for (final item in reviewIssues) item.toJson()],
        if (outline != null) 'outline': outline!.toJson(),
      };

  static ChapterBundle fromJson(Map<String, dynamic> json) {
    final volume = json['volume'] == null ? 0 : _int(json['volume'], 0);
    return ChapterBundle(
        index: _int(json['index'], 1),
        title: '${json['title'] ?? ''}',
        body: '${json['body'] ?? ''}',
        status: '${json['status'] ?? 'draft'}',
        note: '${json['note'] ?? ''}',
        volume: volume > 0 ? volume : null,
        scenes: [
          for (final raw in _list(json['scenes']))
            if (raw is Map) SceneBundle.fromJson(raw.cast<String, dynamic>()),
        ],
        versions: [
          for (final raw in _list(json['versions']))
            if (raw is Map) VersionBundle.fromJson(raw.cast<String, dynamic>()),
        ],
        reviewIssues: [
          for (final raw in _list(json['reviewIssues']))
            if (raw is Map) ReviewIssueBundle.fromJson(raw.cast<String, dynamic>()),
        ],
        outline: json['outline'] is Map
            ? OutlineBundle.fromJson((json['outline'] as Map).cast<String, dynamic>())
            : null,
      );
  }
}

/// 章纲的同步形态。字段全用字符串/整数，空项不落盘。
class OutlineBundle {
  const OutlineBundle({
    this.goal = '',
    this.conflict = '',
    this.hook = '',
    this.payoff = '',
    this.pov = '',
    this.wordBudget = 0,
    this.summary = '',
    this.note = '',
    this.source = 'manual',
  });

  final String goal;
  final String conflict;
  final String hook;
  final String payoff;
  final String pov;
  final int wordBudget;
  final String summary;
  final String note;
  final String source;

  bool get isEmpty =>
      goal.isEmpty &&
      conflict.isEmpty &&
      hook.isEmpty &&
      payoff.isEmpty &&
      pov.isEmpty &&
      summary.isEmpty &&
      note.isEmpty &&
      wordBudget == 0;

  Map<String, dynamic> toJson() => {
        if (goal.isNotEmpty) 'goal': goal,
        if (conflict.isNotEmpty) 'conflict': conflict,
        if (hook.isNotEmpty) 'hook': hook,
        if (payoff.isNotEmpty) 'payoff': payoff,
        if (pov.isNotEmpty) 'pov': pov,
        if (wordBudget > 0) 'wordBudget': wordBudget,
        if (summary.isNotEmpty) 'summary': summary,
        if (note.isNotEmpty) 'note': note,
        if (source.isNotEmpty) 'source': source,
      };

  static OutlineBundle fromJson(Map<String, dynamic> json) => OutlineBundle(
        goal: '${json['goal'] ?? ''}',
        conflict: '${json['conflict'] ?? ''}',
        hook: '${json['hook'] ?? ''}',
        payoff: '${json['payoff'] ?? ''}',
        pov: '${json['pov'] ?? ''}',
        wordBudget: _int(json['wordBudget'], 0),
        summary: '${json['summary'] ?? ''}',
        note: '${json['note'] ?? ''}',
        source: '${json['source'] ?? 'manual'}',
      );
}

class SceneBundle {
  const SceneBundle({
    required this.title,
    this.goal = '',
    this.conflict = '',
    this.outcome = '',
    this.pov = '',
    this.status = 'planned',
    this.note = '',
    this.sort = 0,
  });

  final String title;
  final String goal;
  final String conflict;
  final String outcome;
  final String pov;
  final String status;
  final String note;
  final int sort;

  Map<String, dynamic> toJson() => {
        'title': title,
        if (goal.isNotEmpty) 'goal': goal,
        if (conflict.isNotEmpty) 'conflict': conflict,
        if (outcome.isNotEmpty) 'outcome': outcome,
        if (pov.isNotEmpty) 'pov': pov,
        'status': status,
        if (note.isNotEmpty) 'note': note,
        'sort': sort,
      };

  static SceneBundle fromJson(Map<String, dynamic> json) => SceneBundle(
        title: '${json['title'] ?? '未命名场景'}',
        goal: '${json['goal'] ?? ''}',
        conflict: '${json['conflict'] ?? ''}',
        outcome: '${json['outcome'] ?? ''}',
        pov: '${json['pov'] ?? ''}',
        status: '${json['status'] ?? 'planned'}',
        note: '${json['note'] ?? ''}',
        sort: _int(json['sort'], 0),
      );
}

class VersionBundle {
  const VersionBundle({
    required this.body,
    required this.wordCount,
    required this.source,
    required this.createdAt,
  });

  final String body;
  final int wordCount;
  final String source;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'body': body,
        'wordCount': wordCount,
        'source': source,
        'createdAt': createdAt.toUtc().toIso8601String(),
      };

  static VersionBundle fromJson(Map<String, dynamic> json) => VersionBundle(
        body: '${json['body'] ?? ''}',
        wordCount: _int(json['wordCount'], 0),
        source: '${json['source'] ?? 'manual'}',
        createdAt: DateTime.tryParse('${json['createdAt'] ?? ''}') ??
            DateTime.fromMillisecondsSinceEpoch(0),
      );
}

class ReviewIssueBundle {
  const ReviewIssueBundle({
    required this.title,
    this.detail = '',
    this.severity = 'warning',
    this.status = 'open',
    this.fingerprint = '',
    this.createdAt,
  });

  final String title;
  final String detail;
  final String severity;
  final String status;
  final String fingerprint;
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => {
        'title': title,
        if (detail.isNotEmpty) 'detail': detail,
        'severity': severity,
        'status': status,
        if (fingerprint.isNotEmpty) 'fingerprint': fingerprint,
        if (createdAt != null) 'createdAt': createdAt!.toUtc().toIso8601String(),
      };

  static ReviewIssueBundle fromJson(Map<String, dynamic> json) => ReviewIssueBundle(
        title: '${json['title'] ?? ''}',
        detail: '${json['detail'] ?? ''}',
        severity: '${json['severity'] ?? 'warning'}',
        status: '${json['status'] ?? 'open'}',
        fingerprint: '${json['fingerprint'] ?? ''}',
        createdAt: DateTime.tryParse('${json['createdAt'] ?? ''}'),
      );
}

class EntityBundle {
  const EntityBundle({
    required this.name,
    required this.kind,
    required this.aliases,
    required this.summary,
    required this.importance,
    required this.status,
    required this.deathChapter,
    this.tags = const [],
    this.facts = const [],
  });

  final String name;
  final String kind;
  final List<String> aliases;
  final String summary;
  final int importance;
  final String status;
  final int? deathChapter;
  final List<String> tags;
  final List<FactBundle> facts;

  Map<String, dynamic> toJson() => {
        'name': name,
        'kind': kind,
        if (aliases.isNotEmpty) 'aliases': aliases,
        if (summary.isNotEmpty) 'summary': summary,
        'importance': importance,
        'status': status,
        if (deathChapter != null) 'deathChapter': deathChapter,
        if (tags.isNotEmpty) 'tags': tags,
        if (facts.isNotEmpty) 'facts': [for (final item in facts) item.toJson()],
      };

  static EntityBundle fromJson(Map<String, dynamic> json) => EntityBundle(
        name: '${json['name'] ?? ''}',
        kind: '${json['kind'] ?? 'character'}',
        aliases: [
          for (final alias in _list(json['aliases'])) '$alias'.trim(),
        ].where((e) => e.isNotEmpty).toList(),
        summary: '${json['summary'] ?? ''}',
        importance: _int(json['importance'], 3),
        status: '${json['status'] ?? 'alive'}',
        deathChapter: json['deathChapter'] == null ? null : _int(json['deathChapter'], 0),
        tags: [
          for (final tag in _list(json['tags'])) '$tag'.trim(),
        ].where((e) => e.isNotEmpty).toList(),
        facts: [
          for (final raw in _list(json['facts']))
            if (raw is Map) FactBundle.fromJson(raw.cast<String, dynamic>()),
        ],
      );
}

class FactBundle {
  const FactBundle({
    required this.factKey,
    this.valueText = '',
    this.numericValue,
    this.sinceChapter = 1,
    this.note = '',
  });

  final String factKey;
  final String valueText;
  final double? numericValue;
  final int sinceChapter;
  final String note;

  Map<String, dynamic> toJson() => {
        'factKey': factKey,
        if (valueText.isNotEmpty) 'valueText': valueText,
        if (numericValue != null) 'numericValue': numericValue,
        'sinceChapter': sinceChapter,
        if (note.isNotEmpty) 'note': note,
      };

  static FactBundle fromJson(Map<String, dynamic> json) => FactBundle(
        factKey: '${json['factKey'] ?? ''}',
        valueText: '${json['valueText'] ?? ''}',
        numericValue: json['numericValue'] == null
            ? null
            : double.tryParse('${json['numericValue']}'),
        sinceChapter: _int(json['sinceChapter'], 1),
        note: '${json['note'] ?? ''}',
      );
}

class RelationBundle {
  const RelationBundle({
    required this.from,
    required this.to,
    required this.kind,
    required this.strength,
    required this.note,
    required this.validFrom,
    required this.validTo,
  });

  /// 用名字而不是本地 id 引用实体：仓库里的文件才是人能读的
  final String from;
  final String to;
  final String kind;
  final int strength;
  final String note;
  final int validFrom;
  final int? validTo;

  Map<String, dynamic> toJson() => {
        'from': from,
        'to': to,
        'kind': kind,
        'strength': strength,
        if (note.isNotEmpty) 'note': note,
        'validFrom': validFrom,
        if (validTo != null) 'validTo': validTo,
      };

  static RelationBundle fromJson(Map<String, dynamic> json) => RelationBundle(
        from: '${json['from'] ?? ''}',
        to: '${json['to'] ?? ''}',
        kind: '${json['kind'] ?? 'other'}',
        strength: _int(json['strength'], 3),
        note: '${json['note'] ?? ''}',
        validFrom: _int(json['validFrom'], 1),
        validTo: json['validTo'] == null ? null : _int(json['validTo'], 0),
      );
}

class EventBundle {
  const EventBundle({
    required this.title,
    this.chapterIndex,
    this.detail = '',
    this.participants = const [],
    this.whenText = '',
    this.kind = 'plot',
    this.order = 0,
  });

  final String title;

  /// 所属章节序号；null = 前史 / 设定类事件，不挂在具体章上
  final int? chapterIndex;
  final String detail;
  final List<String> participants;
  final String whenText;
  final String kind;
  final int order;

  Map<String, dynamic> toJson() => {
        'title': title,
        if (chapterIndex != null) 'chapterIndex': chapterIndex,
        if (detail.isNotEmpty) 'detail': detail,
        if (participants.isNotEmpty) 'participants': participants,
        if (whenText.isNotEmpty) 'whenText': whenText,
        'kind': kind,
        'order': order,
      };

  static EventBundle fromJson(Map<String, dynamic> json) => EventBundle(
        title: '${json['title'] ?? ''}',
        chapterIndex: json['chapterIndex'] == null ? null : _int(json['chapterIndex'], 0),
        detail: '${json['detail'] ?? ''}',
        participants: [
          for (final item in _list(json['participants'])) '$item'.trim(),
        ].where((e) => e.isNotEmpty).toList(),
        whenText: '${json['whenText'] ?? ''}',
        kind: '${json['kind'] ?? 'plot'}',
        order: _int(json['order'], 0),
      );
}

class PlotlineBundle {
  const PlotlineBundle({
    required this.title,
    this.color = '',
    this.sort = 0,
    this.beats = const [],
  });

  final String title;
  final String color;
  final int sort;
  final List<BeatBundle> beats;

  Map<String, dynamic> toJson() => {
        'title': title,
        if (color.isNotEmpty) 'color': color,
        'sort': sort,
        if (beats.isNotEmpty) 'beats': [for (final item in beats) item.toJson()],
      };

  static PlotlineBundle fromJson(Map<String, dynamic> json) => PlotlineBundle(
        title: '${json['title'] ?? '主线'}',
        color: '${json['color'] ?? ''}',
        sort: _int(json['sort'], 0),
        beats: [
          for (final raw in _list(json['beats']))
            if (raw is Map) BeatBundle.fromJson(raw.cast<String, dynamic>()),
        ],
      );
}

class BeatBundle {
  const BeatBundle({
    required this.chapterIndex,
    this.label = '',
    this.kind = 'beat',
    this.sort = 0,
  });

  final int chapterIndex;
  final String label;
  final String kind;
  final int sort;

  Map<String, dynamic> toJson() => {
        'chapterIndex': chapterIndex,
        if (label.isNotEmpty) 'label': label,
        'kind': kind,
        'sort': sort,
      };

  static BeatBundle fromJson(Map<String, dynamic> json) => BeatBundle(
        chapterIndex: _int(json['chapterIndex'], 0),
        label: '${json['label'] ?? ''}',
        kind: '${json['kind'] ?? 'beat'}',
        sort: _int(json['sort'], 0),
      );
}

class DailyWordBundle {
  const DailyWordBundle({required this.day, required this.words});

  /// 'yyyy-MM-dd'
  final String day;
  final int words;

  Map<String, dynamic> toJson() => {'day': day, 'words': words};

  static DailyWordBundle fromJson(Map<String, dynamic> json) => DailyWordBundle(
        day: '${json['day'] ?? ''}',
        words: _int(json['words'], 0),
      );
}

class ForeshadowBundle {
  const ForeshadowBundle({
    required this.hook,
    required this.plantedChapter,
    required this.resolvedChapter,
    required this.note,
    this.status = 'open',
  });

  final String hook;
  final int plantedChapter;
  final int? resolvedChapter;
  final String note;
  final String status;

  Map<String, dynamic> toJson() => {
        'hook': hook,
        'plantedChapter': plantedChapter,
        if (resolvedChapter != null) 'resolvedChapter': resolvedChapter,
        if (note.isNotEmpty) 'note': note,
        if (status != 'open') 'status': status,
      };

  static ForeshadowBundle fromJson(Map<String, dynamic> json) => ForeshadowBundle(
        hook: '${json['hook'] ?? ''}',
        plantedChapter: _int(json['plantedChapter'], 1),
        resolvedChapter: json['resolvedChapter'] == null ? null : _int(json['resolvedChapter'], 0),
        note: '${json['note'] ?? ''}',
        status: '${json['status'] ?? 'open'}',
      );
}

// ───────────────────────────── 工具 ─────────────────────────────

int _int(Object? value, int fallback) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse('$value') ?? fallback;
}

List<Object?> _list(Object? value) => value is List ? value : const [];

String _stableHash(String text) {
  // FNV-1a 32 位，够用来判断内容有没有变
  var hash = 0x811c9dc5;
  for (final unit in utf8.encode(text)) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash.toRadixString(16).padLeft(8, '0');
}

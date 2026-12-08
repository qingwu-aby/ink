import '../../core/utils/text_utils.dart';
import '../../data/db/app_database.dart';
import 'book_outline_parser.dart';
import 'outline_import.dart';
import 'outline_parser.dart';

/// 「占位章节」开关存在 settings 里，默认关。
///
/// 书级总纲通常没有「第 N 章」，直接导不会生成章节；打开开关后，
/// 按每卷的预期章数区间中点建空章，先把卷的骨架立起来，再慢慢填。
const String kPlaceholderChaptersSetting = 'import.placeholderChapters';

/// 读「占位章节」开关（没存过 = 关）。
Future<bool> readPlaceholderChaptersSetting(AppDatabase db) async =>
    (await db.getSetting(kPlaceholderChaptersSetting)) == 'true';

/// 写「占位章节」开关。
Future<void> writePlaceholderChaptersSetting(AppDatabase db, bool enabled) =>
    db.setSetting(kPlaceholderChaptersSetting, enabled ? 'true' : 'false');

/// 预览里的一卷：新卷还是补空。
class VolumeImportRow {
  const VolumeImportRow({required this.draft, this.existing});

  final VolumeOutlineDraft draft;
  final Volume? existing;

  bool get matchesExisting => existing != null;

  String get title => draft.title.trim().isEmpty ? '第 ${draft.index} 卷' : draft.title;

  /// 会补进已有卷的字段（给预览用）
  List<String> get fills {
    final row = existing;
    if (row == null) return const ['新建'];
    final fills = <String>[];
    if (row.title.trim().isEmpty && draft.title.trim().isNotEmpty) fills.add('标题');
    if (row.goal.trim().isEmpty && draft.goal.trim().isNotEmpty) fills.add('目标');
    if (row.summary.trim().isEmpty && draft.summary.trim().isNotEmpty) fills.add('概要');
    if (row.expectedChaptersMin == 0 &&
        row.expectedChaptersMax == 0 &&
        draft.hasExpectedChapters) {
      fills.add('章数区间');
    }
    if (row.realmSpan.trim().isEmpty && draft.realmSpan.trim().isNotEmpty) {
      fills.add('境界跃迁');
    }
    return fills;
  }
}

/// 预览里的一条实体：新实体还是补空。
class EntityImportRow {
  const EntityImportRow({required this.draft, this.existing});

  final EntityOutlineDraft draft;
  final Entity? existing;

  bool get matchesExisting => existing != null;
  String get name => draft.name;

  List<String> get fills {
    final row = existing;
    if (row == null) return const ['新建'];
    final fills = <String>[];
    if (row.summary.trim().isEmpty && draft.summary.trim().isNotEmpty) fills.add('描述');
    if (draft.aliases.isNotEmpty) {
      final current = parseStringList(row.aliases).toSet();
      if (draft.aliases.any((alias) => !current.contains(alias))) fills.add('别名');
    }
    return fills;
  }
}

/// 导入前的对齐结果：哪些卷/实体是新的，哪些只是补空。
class BookOutlineImportPlan {
  const BookOutlineImportPlan({
    required this.result,
    this.volumeRows = const [],
    this.entityRows = const [],
    this.chapters = const [],
  });

  final BookOutlineParseResult result;
  final List<VolumeImportRow> volumeRows;
  final List<EntityImportRow> entityRows;

  /// 文档里真的写了「第 N 章」时才有
  final List<OutlineChapterDraft> chapters;

  bool get isEmpty =>
      volumeRows.isEmpty &&
      entityRows.isEmpty &&
      chapters.isEmpty &&
      result.plan.isEmpty;

  int get newVolumes => volumeRows.where((row) => !row.matchesExisting).length;
  int get matchedVolumes => volumeRows.length - newVolumes;
  int get newEntities => entityRows.where((row) => !row.matchesExisting).length;
  int get matchedEntities => entityRows.length - newEntities;

  /// 打开占位章开关时会建多少章
  int get placeholderChapters => result.placeholderChapterTotal;
}

/// 落库结果。
class BookOutlineImportOutcome {
  const BookOutlineImportOutcome({
    this.wrotePlan = false,
    this.createdVolumes = 0,
    this.filledVolumes = 0,
    this.createdEntities = 0,
    this.filledEntities = 0,
    this.createdChapters = 0,
    this.writtenOutlines = 0,
    this.createdPlaceholders = 0,
    this.skipped = 0,
    this.warnings = const [],
  });

  final bool wrotePlan;
  final int createdVolumes;
  final int filledVolumes;
  final int createdEntities;
  final int filledEntities;

  /// 真章（文档里有「第 N 章」）新建/更新的章纲数
  final int createdChapters;
  final int writtenOutlines;

  /// 占位章（空章）数量
  final int createdPlaceholders;
  final int skipped;
  final List<String> warnings;

  bool get isEmpty =>
      !wrotePlan &&
      createdVolumes == 0 &&
      filledVolumes == 0 &&
      createdEntities == 0 &&
      filledEntities == 0 &&
      createdChapters == 0 &&
      writtenOutlines == 0 &&
      createdPlaceholders == 0;

  String get summary {
    final parts = <String>[
      if (wrotePlan) '总纲已写入',
      if (createdVolumes > 0) '新建 $createdVolumes 卷',
      if (filledVolumes > 0) '补全 $filledVolumes 卷',
      if (createdEntities > 0) '新建 $createdEntities 个实体',
      if (filledEntities > 0) '补全 $filledEntities 个实体',
      if (createdChapters > 0) '新建 $createdChapters 章',
      if (writtenOutlines > 0) '写入 $writtenOutlines 份章纲',
      if (createdPlaceholders > 0) '建了 $createdPlaceholders 个占位章',
      if (skipped > 0) '跳过 $skipped 项',
    ];
    return parts.isEmpty ? '没有可导入的内容' : parts.join('，');
  }
}

/// 把解析结果和库里现有数据对齐，得到导入预览。
Future<BookOutlineImportPlan> planBookOutlineImport(
  AppDatabase db, {
  required int projectId,
  required BookOutlineParseResult result,
  bool importEntities = true,
}) async {
  final volumes = await db.volumesOf(projectId);
  final volumeByIndex = {for (final volume in volumes) volume.index: volume};
  final volumeRows = [
    for (final draft in result.volumes)
      VolumeImportRow(draft: draft, existing: volumeByIndex[draft.index]),
  ];

  final entityRows = <EntityImportRow>[];
  if (importEntities && result.entities.isNotEmpty) {
    final existing = await db.entitiesOf(projectId);
    final byName = {for (final entity in existing) _norm(entity.name): entity};
    for (final draft in result.entities) {
      entityRows.add(EntityImportRow(
        draft: draft,
        existing: byName[_norm(draft.name)],
      ));
    }
  }

  return BookOutlineImportPlan(
    result: result,
    volumeRows: volumeRows,
    entityRows: entityRows,
    chapters: result.chapters,
  );
}

/// 真正写库：总纲、卷、实体，最后（可选）章。
///
/// 语义和章纲导入一致：默认「只补空」，[mode] 选 overwrite 时才覆盖已有内容。
/// 章分两种：文档里写了「第 N 章」→ 走章纲导入；没写且用户打开了占位开关 →
/// 按卷的预期章数区间中点建空章（默认关，见 [kPlaceholderChaptersSetting]）。
Future<BookOutlineImportOutcome> applyBookOutlineImport(
  AppDatabase db, {
  required int projectId,
  required BookOutlineImportPlan plan,
  OutlineFillMode mode = OutlineFillMode.skipExisting,
  bool importEntities = true,
  bool createPlaceholderChapters = false,
}) async {
  final overwrite = mode == OutlineFillMode.overwrite;
  final warnings = <String>[];

  var wrotePlan = false;
  var createdVolumes = 0;
  var filledVolumes = 0;
  var createdEntities = 0;
  var filledEntities = 0;
  var skipped = 0;

  // ---- 1. 总纲：只补空（overwrite 时覆盖） ----
  final draft = plan.result.plan;
  if (!draft.isEmpty) {
    final existing = await db.bookPlanOf(projectId);
    String pick(String incoming, String? current) {
      if (incoming.trim().isEmpty) return current ?? '';
      if (overwrite) return incoming;
      return (current == null || current.trim().isEmpty) ? incoming : current;
    }

    final logline = pick(draft.logline, existing?.logline);
    final theme = pick(draft.theme, existing?.theme);
    final premise = pick(draft.premise, existing?.premise);
    final mainArc = pick(draft.mainArc, existing?.mainArc);
    final ending = pick(draft.ending, existing?.ending);
    final tone = pick(draft.tone, existing?.tone);
    final notes = pick(draft.notes, existing?.notes);
    final changed = existing == null ||
        overwrite ||
        logline != existing.logline ||
        theme != existing.theme ||
        premise != existing.premise ||
        mainArc != existing.mainArc ||
        ending != existing.ending ||
        tone != existing.tone ||
        notes != existing.notes;
    if (changed) {
      await db.saveBookPlan(
        projectId: projectId,
        logline: logline,
        theme: theme,
        premise: premise,
        mainArc: mainArc,
        ending: ending,
        tone: tone,
        notes: notes,
        source: 'import',
      );
      wrotePlan = true;
    }
  }

  // ---- 2. 卷 ----
  final volumeIdByIndex = <int, int>{};
  for (final row in plan.volumeRows) {
    final draftVolume = row.draft;
    final existing = row.existing;
    if (existing == null) {
      final id = await db.createVolume(
        projectId: projectId,
        title: draftVolume.title,
        goal: draftVolume.goal,
        summary: draftVolume.summary,
        expectedChaptersMin: draftVolume.expectedChaptersMin,
        expectedChaptersMax: draftVolume.expectedChaptersMax,
        realmSpan: draftVolume.realmSpan,
      );
      volumeIdByIndex[draftVolume.index] = id;
      createdVolumes++;
      continue;
    }

    volumeIdByIndex[draftVolume.index] = existing.id;
    final title = _pick(draftVolume.title, existing.title, overwrite);
    final goal = _pick(draftVolume.goal, existing.goal, overwrite);
    final summary = _pick(draftVolume.summary, existing.summary, overwrite);
    final realmSpan = _pick(draftVolume.realmSpan, existing.realmSpan, overwrite);
    final min = _pickInt(draftVolume.expectedChaptersMin, existing.expectedChaptersMin, overwrite);
    final max = _pickInt(draftVolume.expectedChaptersMax, existing.expectedChaptersMax, overwrite);
    if (title != existing.title ||
        goal != existing.goal ||
        summary != existing.summary ||
        realmSpan != existing.realmSpan ||
        min != existing.expectedChaptersMin ||
        max != existing.expectedChaptersMax) {
      await db.updateVolume(existing.copyWith(
        title: title,
        goal: goal,
        summary: summary,
        realmSpan: realmSpan,
        expectedChaptersMin: min,
        expectedChaptersMax: max,
      ));
      filledVolumes++;
    }
  }

  // ---- 3. 实体 ----
  if (importEntities && plan.entityRows.isNotEmpty) {
    for (final row in plan.entityRows) {
      final draftEntity = row.draft;
      final existing = row.existing;
      if (existing == null) {
        await db.createEntity(
          projectId: projectId,
          name: draftEntity.name,
          kind: draftEntity.kind,
          aliases: draftEntity.aliases,
          summary: draftEntity.summary,
          importance: draftEntity.importance,
        );
        createdEntities++;
        continue;
      }

      final aliases = parseStringList(existing.aliases).toSet()
        ..addAll(draftEntity.aliases);
      final summary = _pick(draftEntity.summary, existing.summary, overwrite);
      final importance = overwrite
          ? draftEntity.importance
          : (draftEntity.importance > existing.importance
              ? draftEntity.importance
              : existing.importance);
      final kind = overwrite ||
              (existing.kind == 'concept' && draftEntity.kind != 'concept')
          ? draftEntity.kind
          : existing.kind;
      if (summary != existing.summary ||
          importance != existing.importance ||
          kind != existing.kind ||
          encodeStringList(aliases) != existing.aliases) {
        await db.updateEntity(existing.copyWith(
          kind: kind,
          aliases: encodeStringList(aliases),
          summary: summary,
          importance: importance,
        ));
        filledEntities++;
      }
    }
  }

  // ---- 4. 章 ----
  var createdChapters = 0;
  var writtenOutlines = 0;
  var createdPlaceholders = 0;

  if (plan.chapters.isNotEmpty) {
    final existingChapters = await db.chaptersOf(projectId);
    final chapterPlan = planOutlineImport(
      chapters: existingChapters,
      parsed: OutlineParseResult(chapters: plan.chapters),
    );
    final outcome = await applyOutlineImport(
      db,
      projectId: projectId,
      plan: chapterPlan,
      mode: mode,
      createMissingChapters: true,
    );
    createdChapters = outcome.createdChapters;
    writtenOutlines = outcome.writtenOutlines;
    skipped += outcome.skipped;
    warnings.addAll(outcome.warnings);
  } else if (createPlaceholderChapters) {
    // 幂等：已经有章的卷不再塞占位章（重导一次不会把书撑大一倍）。
    final occupiedVolumes = {
      for (final chapter in await db.chaptersOf(projectId))
        if (chapter.volumeId != null) chapter.volumeId!,
    };
    for (final row in plan.volumeRows) {
      final count = row.draft.placeholderCount;
      if (count <= 0) continue;
      final volumeId = volumeIdByIndex[row.draft.index];
      if (volumeId != null && occupiedVolumes.contains(volumeId)) continue;
      for (var i = 0; i < count; i++) {
        await db.createChapter(
          projectId: projectId,
          title: '',
          volumeId: volumeId,
        );
        createdPlaceholders++;
      }
    }
    if (createdPlaceholders > 0) {
      warnings.add('已按卷的预期章数区间中点建占位章，可在章纲页逐章补标题与目标');
    }
  }

  return BookOutlineImportOutcome(
    wrotePlan: wrotePlan,
    createdVolumes: createdVolumes,
    filledVolumes: filledVolumes,
    createdEntities: createdEntities,
    filledEntities: filledEntities,
    createdChapters: createdChapters,
    writtenOutlines: writtenOutlines,
    createdPlaceholders: createdPlaceholders,
    skipped: skipped,
    warnings: warnings,
  );
}

String _pick(String incoming, String current, bool overwrite) {
  if (incoming.trim().isEmpty) return current;
  if (overwrite) return incoming;
  return current.trim().isEmpty ? incoming : current;
}

int _pickInt(int incoming, int current, bool overwrite) {
  if (incoming <= 0) return current;
  if (overwrite) return incoming;
  return current > 0 ? current : incoming;
}

String _norm(String name) =>
    name.toLowerCase().replaceAll(RegExp(r'\s+'), '').trim();

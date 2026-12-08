import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/utils/text_utils.dart';
import '../../data/db/app_database.dart';
import '../text/entity_matcher.dart';
import 'library_codec.dart';

/// 导入结果，用来在界面上说清楚"到底同步了什么"。
class ImportOutcome {
  const ImportOutcome({
    required this.created,
    required this.updated,
    required this.removed,
    required this.skipped,
    required this.notes,
  });

  final List<String> created;
  final List<String> updated;

  /// 因为别人删了，本地跟着删掉的
  final List<String> removed;
  final List<String> skipped;
  final List<String> notes;

  static const empty =
      ImportOutcome(created: [], updated: [], removed: [], skipped: [], notes: []);

  bool get changed => created.isNotEmpty || updated.isNotEmpty || removed.isNotEmpty;
}

/// 每章最多同步多少个历史版本。
///
/// 版本是"后悔药"，不是主数据：同步太多会让 JSON 文件无限膨胀，
/// 而真正需要跨设备恢复的通常只是最近几次改动。
const int kSyncVersionsPerChapter = 5;

/// 码字日历只同步最近多少天：再久远的日更记录对写作没意义了。
const int kSyncDailyWordDays = 400;

/// 把本地书库导出成一份可同步的快照。
Future<LibraryBundle> exportLibrary(
  AppDatabase db, {
  required String deviceId,
  DateTime? now,
}) async {
  await db.ensureSyncIds();
  final projects = await db.allProjects();
  final bundles = <ProjectBundle>[];
  final stamp = now ?? DateTime.now();

  // 一年前的删除记录不再携带：再久的设备离线回来，也认不出那本书了
  final cutoff = stamp.toUtc().subtract(const Duration(days: 365));
  final tombstones = [
    for (final tombstone in await db.allTombstones())
      if (tombstone.deletedAt.toUtc().isAfter(cutoff))
        TombstoneBundle(
          syncId: tombstone.syncId,
          title: tombstone.title,
          deviceId: tombstone.deviceId,
          deletedAt: tombstone.deletedAt,
        ),
  ];

  for (final project in projects) {
    final entities = await db.entitiesOf(project.id);
    final relations = await db.relationsOf(project.id);
    final chapters = await db.chaptersOf(project.id);
    final foreshadows = await db.foreshadowsOf(project.id);
    final volumes = await db.volumesOf(project.id);
    final bookPlan = await db.bookPlanOf(project.id);

    // 卷的本地 id 只在当前设备有效，同步时换成「卷序」
    final volumeIndexById = {for (final volume in volumes) volume.id: volume.index};
    final byId = {for (final entity in entities) entity.id: entity};

    // 审校结果按章分组，避免每章再查一次全表
    final reviewByChapter = <int, List<ReviewIssue>>{};
    for (final issue in await db.reviewIssuesOf(project.id)) {
      reviewByChapter.putIfAbsent(issue.chapterId, () => []).add(issue);
    }

    final chapterBundles = <ChapterBundle>[];
    final outlinesByChapter = <int, ChapterOutline>{};
    for (final outline in await db.outlinesOf(project.id)) {
      outlinesByChapter[outline.chapterId] = outline;
    }
    for (final chapter in chapters) {
      final scenes = await db.scenesOfChapter(chapter.id);
      final versions = await db.versionsOf(chapter.id);
      final outline = outlinesByChapter[chapter.id];
      chapterBundles.add(ChapterBundle(
        index: chapter.index,
        title: chapter.title,
        body: chapter.body,
        status: chapter.status,
        note: chapter.note,
        volume: chapter.volumeId == null ? null : volumeIndexById[chapter.volumeId],
        outline: outline == null
            ? null
            : OutlineBundle(
                goal: outline.goal,
                conflict: outline.conflict,
                hook: outline.hook,
                payoff: outline.payoff,
                pov: outline.pov,
                wordBudget: outline.wordBudget,
                summary: outline.summary,
                note: outline.note,
                source: outline.source,
              ),
        scenes: [
          for (final scene in scenes)
            SceneBundle(
              title: scene.title,
              goal: scene.goal,
              conflict: scene.conflict,
              outcome: scene.outcome,
              pov: scene.pov,
              status: scene.status,
              note: scene.note,
              sort: scene.index,
            ),
        ],
        versions: [
          for (final version in versions.take(kSyncVersionsPerChapter))
            VersionBundle(
              body: version.body,
              wordCount: version.wordCount,
              source: version.source,
              createdAt: version.createdAt,
            ),
        ],
        reviewIssues: [
          for (final issue in reviewByChapter[chapter.id] ?? const <ReviewIssue>[])
            ReviewIssueBundle(
              title: issue.title,
              detail: issue.detail,
              severity: issue.severity,
              status: issue.status,
              fingerprint: issue.fingerprint,
              createdAt: issue.createdAt,
            ),
        ],
      ));
    }

    final plotlines = await db.plotlinesOf(project.id);
    final beats = await db.beatsOf(project.id);
    final chapterIdToIndex = {for (final chapter in chapters) chapter.id: chapter.index};

    bundles.add(ProjectBundle(
      syncId: project.syncId ?? '',
      title: project.title,
      genre: project.genre,
      synopsis: project.synopsis,
      wordGoal: project.wordGoal,
      dailyGoal: project.dailyGoal,
      updatedAt: project.updatedAt,
      chapters: chapterBundles,
      entities: [
        for (final entity in entities)
          EntityBundle(
            name: entity.name,
            kind: entity.kind,
            aliases: parseStringList(entity.aliases),
            summary: entity.summary,
            importance: entity.importance,
            status: entity.status,
            deathChapter: entity.deathChapter,
            tags: parseStringList(entity.tags),
            facts: [
              for (final fact in await db.factsOfEntity(entity.id))
                FactBundle(
                  factKey: fact.factKey,
                  valueText: fact.valueText,
                  numericValue: fact.numericValue,
                  sinceChapter: fact.sinceChapter,
                  note: fact.note,
                ),
            ],
          ),
      ],
      relations: [
        for (final relation in relations)
          if (byId[relation.fromId] != null && byId[relation.toId] != null)
            RelationBundle(
              from: byId[relation.fromId]!.name,
              to: byId[relation.toId]!.name,
              kind: relation.kind,
              strength: relation.strength,
              note: relation.note,
              validFrom: relation.validFrom,
              validTo: relation.validTo,
            ),
      ],
      deletedAt: project.deletedAt,
      foreshadows: [
        for (final item in foreshadows)
          ForeshadowBundle(
            hook: item.hook,
            plantedChapter: item.plantedChapter,
            resolvedChapter: item.resolvedChapter,
            note: item.note,
            status: item.status,
          ),
      ],
      events: [
        for (final event in await db.eventsOf(project.id))
          EventBundle(
            title: event.title,
            chapterIndex: event.chapterId == null ? null : chapterIdToIndex[event.chapterId],
            detail: event.detail,
            participants: parseStringList(event.participants),
            whenText: event.whenText,
            kind: event.kind,
            order: event.order,
          ),
      ],
      plotlines: [
        for (final line in plotlines)
          PlotlineBundle(
            title: line.title,
            color: line.color,
            sort: line.sort,
            beats: [
              for (final beat in beats)
                if (beat.plotlineId == line.id && chapterIdToIndex[beat.chapterId] != null)
                  BeatBundle(
                    chapterIndex: chapterIdToIndex[beat.chapterId]!,
                    label: beat.label,
                    kind: beat.kind,
                    sort: beat.sort,
                  ),
            ],
          ),
      ],
      dailyWords: [
        for (final row in await db.dailyWordsOf(
          project.id,
          fromDay: _dayKey(stamp.subtract(const Duration(days: kSyncDailyWordDays))),
        ))
          DailyWordBundle(day: row.day, words: row.words),
      ],
      volumes: [
        for (final volume in volumes)
          VolumeBundle(
            index: volume.index,
            title: volume.title,
            goal: volume.goal,
            summary: volume.summary,
            status: volume.status,
            wordBudget: volume.wordBudget,
            expectedChaptersMin: volume.expectedChaptersMin,
            expectedChaptersMax: volume.expectedChaptersMax,
            realmSpan: volume.realmSpan,
          ),
      ],
      bookPlan: _planBundle(bookPlan),
    ));
  }

  return LibraryBundle(
    projects: bundles,
    tombstones: tombstones,
    deviceId: deviceId,
    exportedAt: stamp.toUtc(),
  );
}

/// 总纲全空时不落盘：老版本快照里没有这个键，导回来也不该冒出一个空总纲。
BookPlanBundle? _planBundle(BookPlan? plan) {
  if (plan == null) return null;
  final bundle = BookPlanBundle(
    logline: plan.logline,
    theme: plan.theme,
    premise: plan.premise,
    mainArc: plan.mainArc,
    ending: plan.ending,
    tone: plan.tone,
    notes: plan.notes,
    source: plan.source,
  );
  return bundle.isEmpty ? null : bundle;
}

/// 把远端快照并入本地：新项目直接建，旧项目按 updatedAt 比谁新。
/// 项目是同步的原子单位——这样合并规则简单到能一眼说清，也不会半本书半本地。
Future<ImportOutcome> importLibrary(AppDatabase db, LibraryBundle bundle) async {
  final created = <String>[];
  final updated = <String>[];
  final removed = <String>[];
  final skipped = <String>[];
  final notes = <String>[];

  // 第一步：把远端墓碑并进来（同一 syncId 取更晚的那个）
  for (final tombstone in bundle.tombstones) {
    if (tombstone.syncId.isEmpty) continue;
    await db.recordTombstone(
      syncId: tombstone.syncId,
      title: tombstone.title,
      deletedAt: tombstone.deletedAt,
    );
  }
  final tombstones = {for (final t in await db.allTombstones()) t.syncId: t};

  // 第二步：本地有、但别人删得比我改得晚 → 跟着删。
  // 反过来：我改得比删除晚 → 说明删除之后我还动过，保留，并清掉墓碑（复活）。
  for (final project in await db.allProjects()) {
    final syncId = project.syncId;
    if (syncId == null || syncId.isEmpty) continue;
    final tombstone = tombstones[syncId];
    if (tombstone == null) continue;
    if (project.updatedAt.isAfter(tombstone.deletedAt)) {
      await db.removeTombstone(syncId);
      tombstones.remove(syncId);
      notes.add('${project.title} 在删除之后又被改过，保留');
      continue;
    }
    await db.deleteProjectRow(project.id);
    removed.add(project.title);
  }

  // 第三步：合并远端项目；比墓碑旧的不再复活
  for (final remote in bundle.projects) {
    if (remote.syncId.isEmpty) {
      notes.add('跳过一个没有 syncId 的项目：${remote.title}');
      continue;
    }
    final tombstone = tombstones[remote.syncId];
    if (tombstone != null) {
      if (!remote.updatedAt.isAfter(tombstone.deletedAt)) {
        skipped.add(remote.title);
        continue;
      }
      // 远端比墓碑新：复活
      await db.removeTombstone(remote.syncId);
      tombstones.remove(remote.syncId);
    }

    final local = await db.projectBySyncId(remote.syncId);
    if (local == null) {
      await _insertProject(db, remote);
      created.add(remote.title);
      continue;
    }
    if (remote.updatedAt.isAfter(local.updatedAt)) {
      await _overwriteProject(
        db,
        local.id,
        remote,
        clearMissingBookPlan: bundle.version >= 4,
      );
      updated.add(remote.title);
    } else {
      skipped.add(remote.title);
    }
  }

  return ImportOutcome(
    created: created,
    updated: updated,
    removed: removed,
    skipped: skipped,
    notes: notes,
  );
}

/// 冲突时选「用远端的」：不管时间戳，直接用远端覆盖本地。
Future<void> forcePullProject(
  AppDatabase db,
  ProjectBundle bundle, {
  bool clearMissingBookPlan = true,
}) async {
  final local = await db.projectBySyncId(bundle.syncId);
  if (local == null) {
    await _insertProject(db, bundle);
    return;
  }
  await _overwriteProject(
    db,
    local.id,
    bundle,
    clearMissingBookPlan: clearMissingBookPlan,
  );
}

/// 冲突时选「两个都留」：把远端那份存成一本新书，换一个 syncId。
Future<int> importProjectCopy(
  AppDatabase db,
  ProjectBundle bundle, {
  required String syncId,
  required String title,
}) {
  return _insertProject(
    db,
    ProjectBundle(
      syncId: syncId,
      title: title,
      genre: bundle.genre,
      synopsis: bundle.synopsis,
      wordGoal: bundle.wordGoal,
      dailyGoal: bundle.dailyGoal,
      updatedAt: bundle.updatedAt,
      deletedAt: bundle.deletedAt,
      chapters: bundle.chapters,
      entities: bundle.entities,
      relations: bundle.relations,
      foreshadows: bundle.foreshadows,
      events: bundle.events,
      plotlines: bundle.plotlines,
      dailyWords: bundle.dailyWords,
      // 卷结构与总纲必须一起带过来：漏了这两个，副本会变成「章都在、
      // 但卷没了、总纲空白」的半本书，而用户以为副本是完整的。
      volumes: bundle.volumes,
      bookPlan: bundle.bookPlan,
    ),
  );
}

Future<int> _insertProject(AppDatabase db, ProjectBundle bundle) async {
  return db.transaction(() async {
    final projectId = await db.into(db.projects).insert(
          ProjectsCompanion.insert(
            syncId: Value(bundle.syncId),
            title: bundle.title,
            genre: Value(bundle.genre),
            synopsis: Value(bundle.synopsis),
            wordGoal: Value(bundle.wordGoal),
            dailyGoal: Value(bundle.dailyGoal),
            createdAt: Value(bundle.updatedAt),
            updatedAt: Value(bundle.updatedAt),
            deletedAt: Value(bundle.deletedAt),
          ),
        );
    await _writeChildren(db, projectId, bundle);
    return projectId;
  });
}

Future<void> _overwriteProject(
  AppDatabase db,
  int projectId,
  ProjectBundle bundle, {
  required bool clearMissingBookPlan,
}) async {
  await db.transaction(() async {
    // 远端快照只带最近 kSyncVersionsPerChapter 条历史版本；先把本地多出来的
    // 按章节序号留住，覆盖完成后再并回去，避免「用远端覆盖」丢掉几十条历史。
    final preserved = await _localVersionsByChapterIndex(db, projectId);
    await (db.update(db.projects)..where((t) => t.id.equals(projectId))).write(
      ProjectsCompanion(
        title: Value(bundle.title),
        genre: Value(bundle.genre),
        synopsis: Value(bundle.synopsis),
        wordGoal: Value(bundle.wordGoal),
        dailyGoal: Value(bundle.dailyGoal),
        updatedAt: Value(bundle.updatedAt),
        deletedAt: Value(bundle.deletedAt),
      ),
    );
    // FTS 是外部内容表，不会跟着 chapters 的级联删除走，必须先清；
    // 否则覆盖后索引里还留着旧章节的段落 id，检索会命中已删内容。
    await db.deleteFtsForProject(projectId);
    // 先清空子表再重建，避免 id 对不上导致的错位。
    // scenes / beats / versions / reviewIssues 都挂在 chapters 上并有级联删除，
    // 所以删章就够了；这里显式删一遍让意图更清楚，也防外键级联被关掉。
    await (db.delete(db.chapters)..where((t) => t.projectId.equals(projectId))).go();
    await (db.delete(db.entities)..where((t) => t.projectId.equals(projectId))).go();
    await (db.delete(db.foreshadows)..where((t) => t.projectId.equals(projectId))).go();
    await (db.delete(db.plotlines)..where((t) => t.projectId.equals(projectId))).go();
    await (db.delete(db.events)..where((t) => t.projectId.equals(projectId))).go();
    // 码字日历不删：下面的 setDailyWord 按「两边取大」合并，删掉会把本地
    // 独有的天数抹掉（远端快照只带最近 400 天）。
    await _writeChildren(
      db,
      projectId,
      bundle,
      clearMissingBookPlan: clearMissingBookPlan,
    );
    await _restorePreservedVersions(db, projectId, preserved);
    // 时间戳必须保持远端快照里的值：saveBookPlan 会顺带抬 updatedAt，
    // 不还原的话下一次同步会把这次「拉取」误判成本地改动，引发假冲突。
    await (db.update(db.projects)..where((t) => t.id.equals(projectId))).write(
      ProjectsCompanion(updatedAt: Value(bundle.updatedAt)),
    );
  });
}

typedef _PreservedVersion = ({String body, int wordCount, String source, DateTime createdAt});

Future<Map<int, List<_PreservedVersion>>> _localVersionsByChapterIndex(
  AppDatabase db,
  int projectId,
) async {
  final chapters = await db.chaptersOf(projectId);
  final indexById = {for (final chapter in chapters) chapter.id: chapter.index};
  final rows = await (db.select(db.chapterVersions)
        ..where((t) => t.projectId.equals(projectId)))
      .get();
  final result = <int, List<_PreservedVersion>>{};
  for (final row in rows) {
    final index = indexById[row.chapterId];
    if (index == null) continue;
    result.putIfAbsent(index, () => []).add(
          (
            body: row.body,
            wordCount: row.wordCount,
            source: row.source,
            createdAt: row.createdAt,
          ),
        );
  }
  return result;
}

Future<void> _restorePreservedVersions(
  AppDatabase db,
  int projectId,
  Map<int, List<_PreservedVersion>> preserved,
) async {
  if (preserved.isEmpty) return;
  final chapters = await db.chaptersOf(projectId);
  final indexToId = {for (final chapter in chapters) chapter.index: chapter.id};
  for (final entry in preserved.entries) {
    final chapterId = indexToId[entry.key];
    if (chapterId == null) continue;
    final existing = await (db.select(db.chapterVersions)
          ..where((t) => t.chapterId.equals(chapterId)))
        .get();
    final seen = {
      for (final row in existing)
        '${row.createdAt.millisecondsSinceEpoch}:${row.body.hashCode}',
    };
    for (final version in entry.value) {
      final key = '${version.createdAt.millisecondsSinceEpoch}:${version.body.hashCode}';
      if (seen.contains(key)) continue;
      await db.into(db.chapterVersions).insert(
            ChapterVersionsCompanion.insert(
              projectId: projectId,
              chapterId: chapterId,
              body: version.body,
              wordCount: Value(version.wordCount),
              source: Value(version.source),
              createdAt: Value(version.createdAt),
            ),
          );
    }
    // 合并后只留最近的 30 条，避免长期同步把版本表撑大。
    final merged = await (db.select(db.chapterVersions)
          ..where((t) => t.chapterId.equals(chapterId))
          ..orderBy([
            (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
          ]))
        .get();
    for (final row in merged.skip(30)) {
      await (db.delete(db.chapterVersions)..where((t) => t.id.equals(row.id))).go();
    }
  }
}

Future<void> _writeChildren(
  AppDatabase db,
  int projectId,
  ProjectBundle bundle, {
  bool clearMissingBookPlan = true,
}) async {
  final stamp = bundle.updatedAt;

  // 卷先落地：章要靠「卷序」找到自己的卷，所以下面用 index → 本地 id 的映射
  final volumeIndexToId = <int, int>{};
  await (db.delete(db.volumes)..where((t) => t.projectId.equals(projectId))).go();
  for (final volume in bundle.volumes) {
    if (volume.index <= 0) continue;
    final id = await db.into(db.volumes).insert(
          VolumesCompanion.insert(
            projectId: projectId,
            index: volume.index,
            title: Value(volume.title),
            goal: Value(volume.goal),
            summary: Value(volume.summary),
            status: Value(volume.status),
            wordBudget: Value(volume.wordBudget),
            expectedChaptersMin: Value(volume.expectedChaptersMin),
            expectedChaptersMax: Value(volume.expectedChaptersMax),
            realmSpan: Value(volume.realmSpan),
            updatedAt: Value(stamp),
          ),
        );
    volumeIndexToId[volume.index] = id;
  }
  final plan = bundle.bookPlan;
  if (plan != null && !plan.isEmpty) {
    await db.saveBookPlan(
      projectId: projectId,
      logline: plan.logline,
      theme: plan.theme,
      premise: plan.premise,
      mainArc: plan.mainArc,
      ending: plan.ending,
      tone: plan.tone,
      notes: plan.notes,
      source: 'sync',
      // 还原时项目 updatedAt 用快照里的值，不能被这里抬成本机当前时间。
      touchProjectAfter: false,
    );
  } else if (clearMissingBookPlan) {
    // 当前格式中省略 bookPlan 明确表示总纲为空；覆盖时不能把本地旧总纲
    // 留成幽灵数据，否则两端导出永远无法收敛到同一份快照。
    await db.deleteBookPlan(projectId);
  }

  final nameToId = <String, int>{};
  for (final entity in bundle.entities) {
    final name = entity.name.trim();
    if (name.isEmpty) continue;
    final id = await db.into(db.entities).insert(
          EntitiesCompanion.insert(
            projectId: projectId,
            name: name,
            kind: Value(entity.kind),
            aliases: Value(jsonEncode(entity.aliases)),
            summary: Value(entity.summary),
            importance: Value(entity.importance),
            status: Value(entity.status),
            deathChapter: Value(entity.deathChapter),
            tags: Value(jsonEncode(entity.tags)),
            updatedAt: Value(stamp),
          ),
        );
    nameToId[name] = id;

    for (final fact in entity.facts) {
      if (fact.factKey.trim().isEmpty) continue;
      await db.into(db.entityFacts).insert(
            EntityFactsCompanion.insert(
              projectId: projectId,
              entityId: id,
              factKey: fact.factKey,
              valueText: Value(fact.valueText),
              numericValue: Value(fact.numericValue),
              sinceChapter: Value(fact.sinceChapter),
              note: Value(fact.note),
              updatedAt: Value(stamp),
            ),
          );
    }
  }

  for (final relation in bundle.relations) {
    final fromId = nameToId[relation.from];
    final toId = nameToId[relation.to];
    // 名字对不上就跳过：不猜、不建半个关系
    if (fromId == null || toId == null || fromId == toId) continue;
    await db.into(db.relations).insert(
          RelationsCompanion.insert(
            projectId: projectId,
            fromId: fromId,
            toId: toId,
            kind: Value(relation.kind),
            strength: Value(relation.strength),
            note: Value(relation.note),
            validFrom: Value(relation.validFrom),
            validTo: Value(relation.validTo),
            updatedAt: Value(stamp),
          ),
        );
  }

  for (final item in bundle.foreshadows) {
    if (item.hook.trim().isEmpty) continue;
    await db.into(db.foreshadows).insert(
          ForeshadowsCompanion.insert(
            projectId: projectId,
            hook: item.hook,
            plantedChapter: Value(item.plantedChapter),
            resolvedChapter: Value(item.resolvedChapter),
            note: Value(item.note),
            status: Value(item.status),
            updatedAt: Value(stamp),
          ),
        );
  }

  // 正文实体用正文重新索引，不依赖同步过来的位置数据
  final entities = await db.entitiesOf(projectId);
  final matcher = entities.isEmpty ? null : EntityMatcher(entities);

  final indexToChapterId = <int, int>{};
  for (final chapter in bundle.chapters) {
    final chapterId = await db.into(db.chapters).insert(
          ChaptersCompanion.insert(
            projectId: projectId,
            index: chapter.index,
            title: Value(chapter.title),
            body: Value(chapter.body),
            status: Value(chapter.status),
            wordCount: Value(countWords(chapter.body)),
            note: Value(chapter.note),
            volumeId: Value(volumeIndexToId[chapter.volume]),
            updatedAt: Value(stamp),
          ),
        );
    indexToChapterId[chapter.index] = chapterId;
    if (matcher != null) {
      await db.replaceMentions(chapterId, matcher.scan(chapter.body));
    }
    await db.reindexParagraphs(
      chapterId: chapterId,
      projectId: projectId,
      body: chapter.body,
    );

    for (final (i, scene) in chapter.scenes.indexed) {
      await db.into(db.scenes).insert(
            ScenesCompanion.insert(
              projectId: projectId,
              chapterId: chapterId,
              index: i,
              title: Value(scene.title),
              goal: Value(scene.goal),
              conflict: Value(scene.conflict),
              outcome: Value(scene.outcome),
              pov: Value(scene.pov),
              status: Value(scene.status),
              note: Value(scene.note),
              updatedAt: Value(stamp),
            ),
          );
    }

    for (final version in chapter.versions) {
      await db.into(db.chapterVersions).insert(
            ChapterVersionsCompanion.insert(
              projectId: projectId,
              chapterId: chapterId,
              body: version.body,
              wordCount: Value(version.wordCount),
              source: Value(version.source),
              createdAt: Value(version.createdAt),
            ),
          );
    }

    for (final issue in chapter.reviewIssues) {
      if (issue.title.trim().isEmpty) continue;
      await db.into(db.reviewIssues).insert(
            ReviewIssuesCompanion.insert(
              projectId: projectId,
              chapterId: chapterId,
              title: issue.title,
              detail: Value(issue.detail),
              severity: Value(issue.severity),
              status: Value(issue.status),
              fingerprint: Value(issue.fingerprint),
              createdAt: Value(issue.createdAt ?? stamp),
              updatedAt: Value(stamp),
            ),
          );
    }
    final outline = chapter.outline;
    if (outline != null && !outline.isEmpty) {
      await db.into(db.chapterOutlines).insert(
            ChapterOutlinesCompanion.insert(
              projectId: projectId,
              chapterId: chapterId,
              goal: Value(outline.goal),
              conflict: Value(outline.conflict),
              hook: Value(outline.hook),
              payoff: Value(outline.payoff),
              pov: Value(outline.pov),
              wordBudget: Value(outline.wordBudget),
              summary: Value(outline.summary),
              note: Value(outline.note),
              source: Value(outline.source),
              updatedAt: Value(stamp),
            ),
          );
    }
  }

  // 情节线：先建线，再按章节序号把节拍挂到对应章上
  for (final line in bundle.plotlines) {
    if (line.title.trim().isEmpty) continue;
    final plotlineId = await db.into(db.plotlines).insert(
          PlotlinesCompanion.insert(
            projectId: projectId,
            title: line.title,
            color: Value(line.color),
            sort: Value(line.sort),
            updatedAt: Value(stamp),
          ),
        );
    for (final beat in line.beats) {
      final chapterId = indexToChapterId[beat.chapterIndex];
      // 章节对不上就丢弃这条节拍：宁可少一格，也不要挂错章
      if (chapterId == null) continue;
      await db.into(db.plotlineBeats).insert(
            PlotlineBeatsCompanion.insert(
              plotlineId: plotlineId,
              projectId: projectId,
              chapterId: chapterId,
              label: Value(beat.label),
              kind: Value(beat.kind),
              sort: Value(beat.sort),
              updatedAt: Value(stamp),
            ),
          );
    }
  }

  // 事件：chapterIndex 为空的是前史/设定事件
  for (final event in bundle.events) {
    if (event.title.trim().isEmpty) continue;
    final chapterId = event.chapterIndex == null ? null : indexToChapterId[event.chapterIndex];
    await db.into(db.events).insert(
          EventsCompanion.insert(
            projectId: projectId,
            chapterId: Value(chapterId),
            title: event.title,
            detail: Value(event.detail),
            participants: Value(jsonEncode(event.participants)),
            whenText: Value(event.whenText),
            kind: Value(event.kind),
            order: Value(event.order),
            updatedAt: Value(stamp),
          ),
        );
  }

  // 码字日历：同一天取两边较大的为净增（避免两台设备各写一半导致翻倍/丢失）
  for (final row in bundle.dailyWords) {
    if (row.day.isEmpty) continue;
    await db.setDailyWord(projectId, row.day, row.words);
  }
}

String _dayKey(DateTime time) =>
    '${time.year.toString().padLeft(4, '0')}-'
    '${time.month.toString().padLeft(2, '0')}-'
    '${time.day.toString().padLeft(2, '0')}';

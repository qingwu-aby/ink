import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kedao/data/db/app_database.dart';
import 'package:kedao/domain/outline/book_digest.dart';
import 'package:kedao/domain/sync/library_codec.dart';
import 'package:kedao/domain/sync/library_io.dart';

/// 总纲 / 卷 的回归测试。
///
/// 这一层要守两件事：
/// 1. 结构只此一份——总纲、卷、章节归属都从库里算，不靠前端拼；
/// 2. 跨设备不丢——卷序和「章属于哪一卷」必须跟着快照走，而不是同步完
///    一堆散章让作者自己重新归档。
void main() {
  AppDatabase open() => AppDatabase.forTesting(NativeDatabase.memory());

  Future<(int, List<int>)> seed(AppDatabase db) async {
    final projectId = await db.createProject(title: '长夜行', genre: '仙侠');
    final ids = <int>[];
    for (var i = 1; i <= 4; i++) {
      ids.add(await db.createChapter(
        projectId: projectId,
        title: '第 $i 章',
        body: List.filled(i * 10, '雨').join(),
      ));
    }
    return (projectId, ids);
  }

  test('总纲与卷落库：卷卡片带区间、字数、成稿数', () async {
    final db = open();
    addTearDown(db.close);
    final (projectId, chapters) = await seed(db);

    await db.saveBookPlan(
      projectId: projectId,
      logline: '一个捕快在雨夜里追自己的影子。',
      mainArc: '追凶 → 认罪 → 自囚',
      ending: '他把刀还给了雨。',
    );
    final first = await db.createVolume(
      projectId: projectId,
      title: '第一卷 雨夜',
      goal: '立住主角与规矩',
      wordBudget: 80000,
    );
    final second = await db.createVolume(
      projectId: projectId,
      title: '第二卷 旧案',
    );
    await db.assignChaptersToVolume(
      projectId: projectId,
      chapterIds: [chapters[0], chapters[1]],
      volumeId: first,
    );
    await db.assignChaptersToVolume(
      projectId: projectId,
      chapterIds: [chapters[2], chapters[3]],
      volumeId: second,
    );

    final plan = await db.bookPlanOf(projectId);
    expect(plan, isNotNull);
    expect(plan!.logline, contains('捕快'));
    expect(plan.mainArc, contains('认罪'));

    final cards = await db.volumeCardsOf(projectId);
    expect(cards, hasLength(2));
    expect(cards.first.index, 1);
    expect(cards.first.title, '第一卷 雨夜');
    expect(cards.first.chapterCount, 2);
    expect(cards.first.writtenCount, 2);
    expect(cards.first.firstChapter, 1);
    expect(cards.first.lastChapter, 2);
    expect(cards.first.wordCount, 30, reason: '10 + 20 个字');

    // 再建一卷：卷序接在最后
    final third = await db.createVolume(projectId: projectId, title: '第三卷');
    expect((await db.volumesOf(projectId)).last.index, 3);
    await db.reorderVolumes(projectId, [third, first, second]);
    final reordered = await db.volumesOf(projectId);
    expect(reordered.map((v) => v.id), [third, first, second]);
    expect(reordered.map((v) => v.index), [1, 2, 3]);
  });

  test('删卷不删章：卷里的章回到未分卷', () async {
    final db = open();
    addTearDown(db.close);
    final (projectId, chapters) = await seed(db);
    final volumeId = await db.createVolume(projectId: projectId, title: '卷一');
    await db.assignChaptersToVolume(
      projectId: projectId,
      chapterIds: chapters,
      volumeId: volumeId,
    );

    await db.deleteVolume(volumeId);
    expect(await db.volumesOf(projectId), isEmpty);
    final after = await db.chaptersOf(projectId);
    expect(after, hasLength(4), reason: '正文一章都不能丢');
    expect(after.every((c) => c.volumeId == null), isTrue);
  });

  test('回填卷概要：只汇总本卷章纲概要，不覆盖手写稿、不碰空卷', () async {
    final db = open();
    addTearDown(db.close);
    final (projectId, chapters) = await seed(db);
    final first = await db.createVolume(
      projectId: projectId,
      title: '卷一',
      summary: '作者手写的卷概要',
    );
    final second = await db.createVolume(projectId: projectId, title: '卷二');
    await db.assignChaptersToVolume(
      projectId: projectId,
      chapterIds: [chapters[0], chapters[1]],
      volumeId: first,
    );
    await db.assignChaptersToVolume(
      projectId: projectId,
      chapterIds: [chapters[2]],
      volumeId: second,
    );
    await db.saveOutline(
      projectId: projectId,
      chapterId: chapters[0],
      summary: '捕快在雨夜接到一桩旧案。',
    );
    await db.saveOutline(
      projectId: projectId,
      chapterId: chapters[1],
      summary: '他认出了卷宗上的字迹。',
    );

    final written = await db.backfillVolumeSummaries(projectId);
    expect(written, 0, reason: '卷一有手写稿不动，卷二没有章纲不写');
    final volumes = await db.volumesOf(projectId);
    final one = volumes.firstWhere((v) => v.id == first);
    expect(one.summary, '作者手写的卷概要');

    // 强制覆盖时才重写卷一
    final forced = await db.backfillVolumeSummaries(projectId, onlyEmpty: false);
    expect(forced, 1);
    final refreshed = (await db.volumesOf(projectId))
        .firstWhere((v) => v.id == first);
    expect(refreshed.summary, contains('旧案'));
    expect(refreshed.summary, contains('字迹'));
  });

  test('快照 v4：卷序与总纲跟着走，导回来章能对回原卷', () async {
    final source = open();
    addTearDown(source.close);
    final (projectId, chapters) = await seed(source);
    await source.saveBookPlan(
      projectId: projectId,
      logline: '雨夜追凶。',
      premise: '规矩坏了，人还在。',
    );
    final first = await source.createVolume(
      projectId: projectId,
      title: '卷一 雨夜',
      goal: '立规矩',
      wordBudget: 60000,
      summary: '雨夜旧案重启。',
    );
    final second = await source.createVolume(
      projectId: projectId,
      title: '卷二 旧案',
    );
    await source.updateVolume(
      (await source.volumesOf(projectId))
          .firstWhere((v) => v.id == second)
          .copyWith(status: 'writing'),
    );
    await source.assignChaptersToVolume(
      projectId: projectId,
      chapterIds: [chapters[0], chapters[1]],
      volumeId: first,
    );
    await source.assignChaptersToVolume(
      projectId: projectId,
      chapterIds: [chapters[2]],
      volumeId: second,
    );

    final bundle = await exportLibrary(source, deviceId: 'dev-a');
    expect(bundle.version, kLibraryFormatVersion);
    final project = bundle.projects.single;
    expect(project.volumes, hasLength(2));
    expect(project.volumes.first.title, '卷一 雨夜');
    expect(project.volumes.first.wordBudget, 60000);
    expect(project.volumes[1].status, 'writing');
    expect(project.bookPlan, isNotNull);
    expect(project.bookPlan!.logline, '雨夜追凶。');
    expect(
      {for (final c in project.chapters) c.index: c.volume},
      {1: 1, 2: 1, 3: 2, 4: null},
      reason: '没归卷的章不写 volume，别默认塞进第一卷',
    );

    final target = open();
    addTearDown(target.close);
    await importLibrary(target, bundle);
    final imported = (await target.allProjects()).single;
    final volumes = await target.volumesOf(imported.id);
    expect(volumes.map((v) => v.title), ['卷一 雨夜', '卷二 旧案']);
    expect(volumes.first.wordBudget, 60000);
    final plan = await target.bookPlanOf(imported.id);
    expect(plan!.premise, '规矩坏了，人还在。');

    final importedChapters = await target.chaptersOf(imported.id);
    final byIndex = {for (final c in importedChapters) c.index: c};
    expect(byIndex[1]!.volumeId, volumes.first.id);
    expect(byIndex[2]!.volumeId, volumes.first.id);
    expect(byIndex[3]!.volumeId, volumes[1].id);
    expect(byIndex[4]!.volumeId, isNull);

    // 再导出一次：卷与归属只此一份，不该越导越多
    final again = await exportLibrary(target, deviceId: 'dev-b');
    expect(again.projects.single.volumes, hasLength(2));
  });

  test('老快照（v3，没有 volumes/bookPlan）照样能读、能落库', () async {
    final source = open();
    addTearDown(source.close);
    await seed(source);
    final bundle = await exportLibrary(source, deviceId: 'dev-a');

    // 手搓一份 v3 的 JSON：抹掉新字段、版本号退回去
    final json = bundle.toJson();
    json['version'] = 3;
    final projectJson = (json['projects'] as List).single as Map<String, dynamic>;
    projectJson.remove('volumes');
    projectJson.remove('bookPlan');
    for (final chapter in projectJson['chapters'] as List) {
      (chapter as Map<String, dynamic>).remove('volume');
    }
    final legacy = LibraryBundle.fromJson(json);
    expect(legacy.version, 3);
    expect(legacy.projects.single.volumes, isEmpty);
    expect(legacy.projects.single.bookPlan, isNull);
    expect(legacy.projects.single.chapters.every((c) => c.volume == null), isTrue);

    final target = open();
    addTearDown(target.close);
    final outcome = await importLibrary(target, legacy);
    expect(outcome.created, hasLength(1));
    final imported = (await target.allProjects()).single;
    expect(await target.volumesOf(imported.id), isEmpty);
    expect(await target.bookPlanOf(imported.id), isNull);
    expect(await target.chaptersOf(imported.id), hasLength(4));
  });

  test('草稿把总纲/卷/章串起来：三层各自有内容', () async {
    final db = open();
    addTearDown(db.close);
    final (projectId, chapters) = await seed(db);
    await db.saveBookPlan(
      projectId: projectId,
      logline: '雨夜追凶。',
      mainArc: '追凶 → 认罪',
    );
    final volumeId = await db.createVolume(
      projectId: projectId,
      title: '卷一 雨夜',
      goal: '立规矩',
      wordBudget: 1000,
    );
    await db.assignChaptersToVolume(
      projectId: projectId,
      chapterIds: chapters,
      volumeId: volumeId,
    );
    await db.saveOutline(
      projectId: projectId,
      chapterId: chapters[0],
      goal: '接到旧案',
      summary: '捕快在雨夜接到旧案。',
    );

    final plan = await db.bookPlanOf(projectId);
    final volumes = await db.volumeCardsOf(projectId);
    final allChapters = await db.chaptersOf(projectId);
    final text = BookDigest.draft(
      projectTitle: '长夜行',
      plan: plan,
      volumes: volumes,
      chapters: await db.outlineCardsOf(projectId),
      volumeOfChapter: {for (final c in allChapters) c.id: c.volumeId},
      mainCast: const [],
      entityCount: 0,
      relationCount: 0,
      openForeshadows: 0,
      wordCount: allChapters.fold(0, (sum, c) => sum + c.wordCount),
    );

    expect(text, contains('长夜行'));
    expect(text, contains('雨夜追凶'));
    expect(text, contains('卷一 雨夜'));
    expect(text, contains('立规矩'));
    expect(text, contains('第 1 章'));
    expect(text, contains('接到旧案'));
  });
}

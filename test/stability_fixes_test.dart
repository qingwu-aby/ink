import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kedao/data/db/app_database.dart';
import 'package:kedao/domain/outline/book_outline_import.dart';
import 'package:kedao/domain/outline/book_outline_parser.dart';
import 'package:kedao/domain/sync/library_codec.dart';
import 'package:kedao/domain/sync/library_io.dart';
import 'package:kedao/domain/text/mention_backfill.dart';

AppDatabase _open() => AppDatabase.forTesting(NativeDatabase.memory());

void main() {
  group('P0 稳定性回归：保存与导入', () {
    test('只改正文也会抬项目时间戳（同步不会静默覆盖）', () async {
      final db = _open();
      addTearDown(db.close);
      final projectId = await db.createProject(title: '书');
      final before = (await db.getProject(projectId))!.updatedAt;
      final chapterId = await db.createChapter(projectId: projectId, title: '第一章');
      // drift 默认按「秒」存 DateTime，跨过一秒再保存才能看出时间戳变化
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      await db.saveChapterBody(chapterId, '新正文');
      final after = (await db.getProject(projectId))!.updatedAt;
      expect(after.isAfter(before), isTrue, reason: '正文保存必须 touchProject');
    });

    test('saveChapterContent 同一事务写正文、提及与段落索引', () async {
      final db = _open();
      addTearDown(db.close);
      final projectId = await db.createProject(title: '书');
      final entityId = await db.createEntity(projectId: projectId, name: '顾识');
      final chapterId = await db.createChapter(projectId: projectId, title: '第一章');
      await db.saveChapterContent(
        chapterId: chapterId,
        projectId: projectId,
        body: '顾识走进矿区。',
        mentions: [
          MentionSpan(entityId: entityId, start: 0, end: 2, surface: '顾识'),
        ],
      );
      final mentions = await db.mentionsOfChapter(chapterId);
      expect(mentions, hasLength(1));
      expect(mentions.single.entityId, entityId);
      expect(await db.chaptersWithoutMentions(), isEmpty);
    });

    test('saveChapterContent 拒绝跨项目章节 ID', () async {
      final db = _open();
      addTearDown(db.close);
      final ownerProjectId = await db.createProject(title: '所属书');
      final otherProjectId = await db.createProject(title: '另一部书');
      final chapterId = await db.createChapter(projectId: ownerProjectId, title: '第一章');

      await expectLater(
        db.saveChapterContent(
          chapterId: chapterId,
          projectId: otherProjectId,
          body: '不应写入',
        ),
        throwsA(isA<StateError>()),
      );
      expect((await db.getChapter(chapterId))!.body, isEmpty);
    });

    test('提及补建游标越过无命中章节，不会阻塞后续章节', () async {
      final db = _open();
      addTearDown(db.close);
      final projectId = await db.createProject(title: '书');
      final entityId = await db.createEntity(projectId: projectId, name: '顾识');
      await db.createChapter(projectId: projectId, title: '空章', body: '没有命中');
      final matchingChapterId = await db.createChapter(
        projectId: projectId,
        title: '命中章',
        body: '顾识出现了。',
      );

      expect(await backfillMentions(db, limit: 1), 0);
      expect(await backfillMentions(db, limit: 1), 1);
      expect((await db.mentionsOfChapter(matchingChapterId)).single.entityId, entityId);
    });

    test('冲突副本（importProjectCopy）带上卷结构与总纲', () async {
      final db = _open();
      addTearDown(db.close);
      final projectId = await db.createProject(title: '原书');
      await db.createVolume(
        projectId: projectId,
        title: '沉渊暗渡',
        expectedChaptersMin: 25,
        expectedChaptersMax: 30,
        realmSpan: '蕴灵 → 铭印',
      );
      await db.saveBookPlan(projectId: projectId, logline: '底层杂役一步步撬动天条。');
      await db.createChapter(projectId: projectId, title: '第一章');

      final library = await exportLibrary(db, deviceId: 'test-device');
      final copyId = await importProjectCopy(
        db,
        library.projects.single,
        syncId: 'copy-sync-id',
        title: '原书（本地副本）',
      );

      final volumes = await db.volumesOf(copyId);
      expect(volumes, hasLength(1));
      expect(volumes.single.title, '沉渊暗渡');
      expect(volumes.single.expectedChaptersMax, 30);
      expect(volumes.single.realmSpan, '蕴灵 → 铭印');
      expect((await db.bookPlanOf(copyId))?.logline, '底层杂役一步步撬动天条。');
      expect(await db.chaptersOf(copyId), hasLength(1));
    });

    test('v4 快照显式删除总纲后，覆盖会清掉本地旧总纲', () async {
      final db = _open();
      addTearDown(db.close);
      final projectId = await db.createProject(title: '书');
      await db.saveBookPlan(projectId: projectId, logline: '旧总纲');

      final exported = await exportLibrary(db, deviceId: 'test-device');
      final json = exported.toJson();
      final projectJson = (json['projects'] as List).single as Map<String, dynamic>;
      projectJson.remove('bookPlan');
      projectJson['updatedAt'] = DateTime.now()
          .add(const Duration(minutes: 10))
          .toUtc()
          .toIso8601String();
      await importLibrary(db, LibraryBundle.fromJson(json));

      expect(await db.bookPlanOf(projectId), isNull);
    });

    test('删书（purgeProject）写墓碑并清掉项目行', () async {
      final db = _open();
      addTearDown(db.close);
      final projectId = await db.createProject(title: '要删的书');
      await db.createChapter(projectId: projectId, title: '第一章');
      await db.purgeProject(projectId);
      expect(await db.getProject(projectId), isNull);
      expect(await db.allTombstones(), isNotEmpty);
    });
  });

  group('书级总纲导入：幂等与区间', () {
    const doc = '''
模块一：浩瀚天地
● 长生天（天条）：灵石是长生天呼吸的具象化。
卷一：《沉渊暗渡》（约3—4章 | 蕴灵 → 铭印）
● 舞台与风土：沉渊矿带。
● 核心冲突与失控链：内供母液失窃。
● 破局与大爽点：借巡签处做局杀巡检使。
卷二：《内供暗局》（约2—3章 | 铭印 → 筑序）
● 舞台与风土：浮萍船城鬼市。
● 核心冲突与失控链：黑市把柄反噬。
''';

    test('重导幂等：卷/实体不翻倍，占位章不再灌回', () async {
      final db = _open();
      addTearDown(db.close);
      final projectId = await db.createProject(title: '书');
      final parsed = BookOutlineParser.parse(doc);

      final first = await applyBookOutlineImport(
        db,
        projectId: projectId,
        plan: await planBookOutlineImport(db, projectId: projectId, result: parsed),
        createPlaceholderChapters: true,
      );
      expect(first.createdVolumes, 2);
      expect(first.createdPlaceholders, 7); // (3+4)/2≈4 + (2+3)/2≈3，四舍五入
      final chapters = await db.chaptersOf(projectId);
      expect(chapters, hasLength(7));
      expect((await db.volumesOf(projectId)), hasLength(2));

      // 用户把铺出来的占位章全删了再重导总纲：不能再灌一遍空章
      for (final chapter in chapters) {
        await db.deleteChapter(chapter.id);
      }
      final second = await applyBookOutlineImport(
        db,
        projectId: projectId,
        plan: await planBookOutlineImport(db, projectId: projectId, result: parsed),
        createPlaceholderChapters: true,
      );
      expect(second.createdVolumes, 0);
      expect(second.createdEntities, 0);
      expect(second.createdPlaceholders, 0);
      expect(await db.chaptersOf(projectId), isEmpty);
      expect(await db.volumesOf(projectId), hasLength(2));
    });

    test('卷区间写反时按小—大归一', () {
      final parsed = BookOutlineParser.parse(
        '卷一：《测试卷》（约50—30章 | 蕴灵 → 铭印）\n● 舞台与风土：矿区。',
      );
      final volume = parsed.volumes.single;
      expect(volume.expectedChaptersMin, 30);
      expect(volume.expectedChaptersMax, 50);
    });
  });
}

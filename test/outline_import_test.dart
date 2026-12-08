import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kedao/data/db/app_database.dart';
import 'package:kedao/domain/lint/lint_engine.dart';
import 'package:kedao/domain/outline/chapter_digest.dart';
import 'package:kedao/domain/outline/outline_import.dart';
import 'package:kedao/domain/outline/outline_parser.dart';
import 'package:kedao/domain/sync/library_codec.dart';
import 'package:kedao/domain/sync/library_io.dart';

// 章纲这条链最容易出现的 bug 是「看起来导入成功了，但内容串了章 / 串了列」，
// 所以这里把解析、对齐、写库、同步、体检五段分别钉死。

Chapter chapterOf(int id, {int index = 1, String title = ''}) => Chapter(
      id: id,
      projectId: 1,
      index: index,
      title: title,
      body: '',
      status: 'draft',
      wordCount: 0,
      note: '',
      updatedAt: DateTime(2026, 1, 1),
    );

void main() {
  group('OutlineParser', () {
    test('中文章标题 + 字段行', () {
      final parsed = OutlineParser.parse('''
第1章 雨夜
目标：拿到钥匙
冲突：保安不放行
钩子：钥匙是假的
字数：2500

第2章 后巷
冲突：被人跟踪
''');
      expect(parsed.chapters.length, 2);
      expect(parsed.chapters[0].number, 1);
      expect(parsed.chapters[0].goal, '拿到钥匙');
      expect(parsed.chapters[0].conflict, '保安不放行');
      expect(parsed.chapters[0].hook, '钥匙是假的');
      expect(parsed.chapters[0].wordBudget, 2500);
      expect(parsed.chapters[1].goal, isEmpty);
      expect(parsed.chapters[1].conflict, '被人跟踪');
      expect(parsed.chapters[1].hasContent, isTrue);
    });

    test('没有表头的表格按默认列序读', () {
      final parsed = OutlineParser.parse('''
| 1 | 雨夜 | 拿到钥匙 | 保安不放行 | 钥匙是假的 |
| 2 | 后巷 | 脱身 | 被跟踪 | 巷口有人叫名字 |
''');
      expect(parsed.chapters.length, 2);
      expect(parsed.chapters[0].number, 1);
      expect(parsed.chapters[0].title, '雨夜');
      expect(parsed.chapters[0].goal, '拿到钥匙');
      expect(parsed.chapters[1].hook, '巷口有人叫名字');
    });

    test('有表头的表格按列名对齐，列顺序随意', () {
      final parsed = OutlineParser.parse('''
| 冲突 | 章 | 钩子 |
| --- | --- | --- |
| 被跟踪 | 3 | 有人喊他 |
''');
      expect(parsed.chapters.single.number, 3);
      expect(parsed.chapters.single.conflict, '被跟踪');
      expect(parsed.chapters.single.hook, '有人喊他');
      expect(parsed.chapters.single.goal, isEmpty);
    });

    test('空文本不算错', () {
      final parsed = OutlineParser.parse('   \n\n');
      expect(parsed.isEmpty, isTrue);
    });
  });

  group('ChapterDigest', () {
    test('短正文原样返回，长正文取首末句', () {
      expect(ChapterDigest.summarize('他推开门。'), '他推开门。');
      final long = '${'开头交代这一章要干什么。'}${'中间过程。' * 20}'
          '最后落在钩子上，他看见了不该看见的人。';
      final summary = ChapterDigest.summarize(long);
      expect(summary.length, lessThanOrEqualTo(ChapterDigest.defaultMaxChars));
      expect(summary.contains('开头交代'), isTrue);
      expect(summary.contains('不该看见的人'), isTrue);
    });

    test('抹平 markdown 噪音', () {
      expect(ChapterDigest.plainText('## 标题\n\n**他**说：\n> 走'), '标题 他说： 走');
    });
  });

  group('导入对齐与写库', () {
    test('按章号对上已有章节，落库后再读回来', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final pid = await db.createProject(title: '书');
      final cid = await db.createChapter(projectId: pid, title: '雨夜');

      final parsed = OutlineParser.parse('''
第1章 雨夜
目标：拿到钥匙
钩子：钥匙是假的

第2章 后巷
目标：脱身
''');
      final chapters = await db.chaptersOf(pid);
      final plan = planOutlineImport(chapters: chapters, parsed: parsed);
      expect(plan.matched, 1);
      expect(plan.newChapters, 1);

      final outcome = await applyOutlineImport(db, projectId: pid, plan: plan);
      expect(outcome.createdChapters, 1);
      expect(outcome.writtenOutlines, 2);

      final saved = await db.outlineOf(cid);
      expect(saved?.goal, '拿到钥匙');
      expect(saved?.source, 'import');

      final all = await db.outlinesOf(pid);
      expect(all.length, 2);
      expect((await db.chaptersOf(pid)).length, 2);
    });

    test('skipExisting 不覆盖已有内容，overwrite 覆盖', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final pid = await db.createProject(title: '书');
      final cid = await db.createChapter(projectId: pid, title: '雨夜');
      await db.saveOutline(projectId: pid, chapterId: cid, goal: '原来的目标');

      final parsed = OutlineParser.parse('第1章 雨夜\n目标：新的目标\n');
      final plan = planOutlineImport(
        chapters: await db.chaptersOf(pid),
        parsed: parsed,
      );

      await applyOutlineImport(
        db,
        projectId: pid,
        plan: plan,
        mode: OutlineFillMode.skipExisting,
      );
      expect((await db.outlineOf(cid))?.goal, '原来的目标');

      await applyOutlineImport(
        db,
        projectId: pid,
        plan: plan,
        mode: OutlineFillMode.overwrite,
      );
      expect((await db.outlineOf(cid))?.goal, '新的目标');
    });

    test('不新建章节时，对不上的条目被跳过', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final pid = await db.createProject(title: '书');
      await db.createChapter(projectId: pid, title: '雨夜');

      final parsed = OutlineParser.parse('第9章 不存在\n目标：x\n');
      final plan = planOutlineImport(
        chapters: await db.chaptersOf(pid),
        parsed: parsed,
      );
      final outcome = await applyOutlineImport(
        db,
        projectId: pid,
        plan: plan,
        createMissingChapters: false,
      );
      expect(outcome.createdChapters, 0);
      expect(outcome.writtenOutlines, 0);
      expect((await db.chaptersOf(pid)).length, 1);
    });
  });

  group('DB 辅助', () {
    test('回填概要与分配预算', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final pid = await db.createProject(title: '书', wordGoal: 6000);
      final a = await db.createChapter(projectId: pid, title: '一');
      final b = await db.createChapter(projectId: pid, title: '二');
      await db.saveChapterBody(a, '开头。${'中间。' * 60}结尾的钩子。');

      expect(await db.backfillSummaries(pid), greaterThan(0));
      expect((await db.outlineOf(a))?.summary, isNotEmpty);

      final filled = await db.distributeWordBudget(pid);
      expect(filled, greaterThan(0));
      expect((await db.outlineOf(a))!.wordBudget, greaterThan(0));
      expect((await db.outlineOf(b))!.wordBudget, greaterThan(0));
    });

    test('章纲卡片带出章节的字数与预算进度', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final pid = await db.createProject(title: '书');
      final cid = await db.createChapter(projectId: pid, title: '一');
      await db.saveChapterBody(cid, '字' * 2000);
      await db.saveOutline(
        projectId: pid,
        chapterId: cid,
        goal: 'g',
        wordBudget: 1000,
      );

      final card = (await db.outlineCardsOf(pid)).single;
      expect(card.wordCount, 2000);
      expect(card.overBudget, isTrue);
      expect(card.budgetProgress, closeTo(2.0, 0.001));
      expect(card.hasContent, isTrue);
    });
  });

  group('体检规则', () {
    LintReport run(List<ChapterOutlineCard> cards) => LintEngine.analyse(
          chapters: const [],
          entities: const [],
          relations: const [],
          mentions: const [],
          foreshadows: const [],
          outlines: cards,
        );

    test('R13 有正文没章纲', () {
      final report = run([
        ChapterOutlineCard(
          chapterId: 1,
          index: 1,
          title: '一',
          status: 'draft',
          wordCount: 1200,
        ),
      ]);
      expect(report.findings.map((f) => f.rule), contains('R13'));
    });

    test('R14 章纲缺钩子', () {
      final report = run([
        ChapterOutlineCard(
          chapterId: 1,
          index: 1,
          title: '一',
          status: 'draft',
          wordCount: 100,
          goal: '要有目标',
        ),
      ]);
      expect(report.findings.map((f) => f.rule), contains('R14'));
    });

    test('R15 超预算、R16 完成但字数不足', () {
      final report = run([
        ChapterOutlineCard(
          chapterId: 1,
          index: 1,
          title: '超',
          status: 'draft',
          wordCount: 5000,
          wordBudget: 2000,
          hook: 'h',
        ),
        ChapterOutlineCard(
          chapterId: 2,
          index: 2,
          title: '短',
          status: 'done',
          wordCount: 300,
          wordBudget: 2000,
          hook: 'h',
        ),
      ]);
      final rules = report.findings.map((f) => f.rule).toList();
      expect(rules, contains('R15'));
      expect(rules, contains('R16'));
    });

    test('章纲齐全时不报任何章纲问题', () {
      final report = run([
        ChapterOutlineCard(
          chapterId: 1,
          index: 1,
          title: '一',
          status: 'draft',
          wordCount: 1900,
          wordBudget: 2000,
          goal: 'g',
          hook: 'h',
        ),
      ]);
      expect(
        report.findings.where((f) => ['R13', 'R14', 'R15', 'R16'].contains(f.rule)),
        isEmpty,
      );
    });
  });

  group('同步', () {
    test('章纲随项目导出并导入', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final pid = await db.createProject(title: '书');
      final cid = await db.createChapter(projectId: pid, title: '雨夜');
      await db.saveOutline(
        projectId: pid,
        chapterId: cid,
        goal: '拿钥匙',
        hook: '钥匙是假的',
        wordBudget: 1800,
        summary: '概要',
        source: 'import',
      );

      final bundle = await exportLibrary(
        db,
        deviceId: 'dev-a',
        now: DateTime(2026, 1, 1),
      );
      final json = bundle.toJson();
      final decoded = LibraryBundle.fromJson(json);
      expect(decoded.version, kLibraryFormatVersion);

      final outline = decoded.projects.single.chapters.single.outline;
      expect(outline, isNotNull);
      expect(outline!.goal, '拿钥匙');
      expect(outline.hook, '钥匙是假的');
      expect(outline.wordBudget, 1800);
      expect(outline.source, 'import');

      final fresh = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(fresh.close);
      await importLibrary(fresh, decoded);
      final importedProject = (await fresh.allProjects()).single;
      final importedChapter = (await fresh.chaptersOf(importedProject.id)).single;
      final restored = await fresh.outlineOf(importedChapter.id);
      expect(restored?.goal, '拿钥匙');
      expect(restored?.wordBudget, 1800);
    });

    test('没有章纲的章节不会写出空 outline 字段', () {
      const bundle = ChapterBundle(
        index: 1,
        title: 't',
        body: 'b',
        status: 'draft',
        note: '',
      );
      expect(bundle.toJson().containsKey('outline'), isFalse);
    });
  });
}

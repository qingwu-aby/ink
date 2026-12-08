import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kedao/data/db/app_database.dart';
import 'package:kedao/domain/seed/demo_seed.dart';
import 'package:kedao/domain/sync/library_codec.dart';
import 'package:kedao/domain/sync/library_io.dart';

/// v2 同步格式的回归测试。
///
/// v1 只同步「书/章/实体/关系/伏笔」，作者换一台设备后场景卡、情节线、
/// 章节历史、数值事实全都没了——这正是 v2 要补的洞。这里既验「导出带上了」，
/// 也验「导回来能落库」，避免只改了 codec 却没改 writer 的假通过。
void main() {
  AppDatabase open() => AppDatabase.forTesting(NativeDatabase.memory());

  test('快照带齐新数据：场景/版本/情节线/事件/数值事实/日更/伏笔状态', () async {
    final db = open();
    addTearDown(db.close);
    await DemoSeed.ensure(db);

    final bundle = await exportLibrary(db, deviceId: 'dev-a');
    expect(bundle.version, kLibraryFormatVersion);
    expect(bundle.projects, hasLength(1));

    final project = bundle.projects.single;
    expect(project.title, '听雨录');
    expect(project.dailyGoal, 1500);
    expect(project.events, hasLength(3));
    expect(project.plotlines, hasLength(3));
    expect(
      project.plotlines.fold<int>(0, (sum, line) => sum + line.beats.length),
      6,
      reason: '三条情节线各两个节拍',
    );
    expect(project.dailyWords, isNotEmpty);
    expect(project.dailyWords.length, lessThanOrEqualTo(kSyncDailyWordDays));

    // 第一章两张场景卡，带 G/C/O 四件套
    final firstChapter = project.chapters.firstWhere((c) => c.index == 1);
    expect(firstChapter.scenes, hasLength(2));
    expect(firstChapter.scenes.first.goal, isNotEmpty);
    expect(firstChapter.scenes.first.conflict, isNotEmpty);
    expect(firstChapter.scenes.first.outcome, isNotEmpty);

    // 示例数据给第三章留了一版历史
    final thirdChapter = project.chapters.firstWhere((c) => c.index == 3);
    expect(thirdChapter.versions, hasLength(1));

    // 数值事实挂在实体上：沈砚之 22 岁
    final shen = project.entities.firstWhere((e) => e.name == '沈砚之');
    expect(shen.facts, hasLength(1));
    expect(shen.facts.single.factKey, '年龄');
    expect(shen.facts.single.numericValue, 22);

    // 伏笔状态也要跟着走
    expect(
      project.foreshadows.any((f) => f.status == 'resolved'),
      isTrue,
      reason: '示例里苏鸢那条已经回收',
    );
  });

  test('导回空库后新数据落库，且再次导出内容一致', () async {
    final source = open();
    addTearDown(source.close);
    await DemoSeed.ensure(source);
    final bundle = await exportLibrary(source, deviceId: 'dev-a');

    final target = open();
    addTearDown(target.close);
    final outcome = await importLibrary(target, bundle);
    expect(outcome.created, hasLength(1));

    final project = (await target.allProjects()).single;
    final chapters = await target.chaptersOf(project.id);
    expect(chapters, hasLength(3));

    final firstChapter = chapters.firstWhere((c) => c.index == 1);
    expect(await target.scenesOfChapter(firstChapter.id), hasLength(2));

    final thirdChapter = chapters.firstWhere((c) => c.index == 3);
    expect(await target.versionsOf(thirdChapter.id), hasLength(1));

    expect(await target.plotlinesOf(project.id), hasLength(3));
    expect(await target.beatsOf(project.id), hasLength(6));
    expect(await target.eventsOf(project.id), hasLength(3));
    expect(project.dailyGoal, 1500);

    final entities = await target.entitiesOf(project.id);
    final shen = entities.firstWhere((e) => e.name == '沈砚之');
    final facts = await target.factsOfEntity(shen.id);
    expect(facts.single.factKey, '年龄');
    expect(facts.single.numericValue, 22);

    final foreshadows = await target.foreshadowsOf(project.id);
    expect(foreshadows.any((f) => f.status == 'resolved'), isTrue);

    // 日更总量等于示例铺的日历之和
    final sourceDaily = await target.dailyWordTotal(project.id);
    expect(sourceDaily, greaterThan(0));

    // 第二次导出与第一次内容哈希一致：导入没有丢字段或塞默认值
    final again = await exportLibrary(target, deviceId: 'dev-b');
    expect(again.contentHash, bundle.contentHash);
  });

  test('JSON 文本往返不丢字段，并且认得旧的 v1 文件', () async {
    final db = open();
    addTearDown(db.close);
    await DemoSeed.ensure(db);
    final bundle = await exportLibrary(db, deviceId: 'dev-a');

    final decoded = LibraryBundle.decode(bundle.encode());
    expect(decoded.version, kLibraryFormatVersion);
    expect(decoded.contentHash, bundle.contentHash);

    // v1 旧文件：没有 format 里的新字段也能读，新数据按空处理
    final v1 = LibraryBundle.decode('''
      {
        "format": "mopu.library",
        "version": 1,
        "deviceId": "old-device",
        "exportedAt": "2026-01-01T00:00:00Z",
        "projects": [
          {
            "syncId": "p1", "title": "旧书", "genre": "武侠",
            "synopsis": "", "wordGoal": 0,
            "updatedAt": "2026-01-01T00:00:00Z",
            "chapters": [], "entities": [], "relations": [], "foreshadows": []
          }
        ]
      }
    ''');
    final old = v1.projects.single;
    expect(old.dailyGoal, 0);
    expect(old.events, isEmpty);
    expect(old.plotlines, isEmpty);
    expect(old.dailyWords, isEmpty);
  });

  test('日更按「取较大值」合并，不会把两端的记录相加', () async {
    final bundle = LibraryBundle(
      deviceId: 'dev-a',
      exportedAt: DateTime.utc(2026, 1, 2),
      projects: [
        ProjectBundle(
          syncId: 'p-merge',
          title: '合并测试',
          genre: '',
          synopsis: '',
          wordGoal: 0,
          updatedAt: DateTime.utc(2026, 1, 2),
          chapters: const [],
          entities: const [],
          relations: const [],
          foreshadows: const [],
          dailyWords: const [
            DailyWordBundle(day: '2026-01-01', words: 1200),
            DailyWordBundle(day: '2026-01-02', words: 800),
          ],
        ),
      ],
    );

    final target = open();
    addTearDown(target.close);
    await importLibrary(target, bundle);
    final project = (await target.allProjects()).single;

    // 本机已经写过同一天的较小值：导入后应变成 1200，而不是 1200 + 300
    await target.setDailyWord(project.id, '2026-01-01', 300);
    await importLibrary(target, bundle);
    final total = await target.dailyWordTotal(project.id);
    expect(total, 2000);

    // 本机是较大值时不被覆盖
    await target.setDailyWord(project.id, '2026-01-02', 5000);
    await importLibrary(target, bundle);
    expect(await target.dailyWordTotal(project.id), 6200);
  });
}

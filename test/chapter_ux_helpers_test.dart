import 'package:flutter_test/flutter_test.dart';
import 'package:kedao/data/db/app_database.dart';
import 'package:kedao/features/editor/chapter_ux_helpers.dart';

Chapter _chapter(int id, int index) => Chapter(
      id: id,
      projectId: 1,
      index: index,
      title: '第 $index 章',
      body: '',
      status: 'draft',
      wordCount: 0,
      note: '',
      updatedAt: DateTime(2026, 1, 1),
    );

Foreshadow _foreshadow({
  int planted = 1,
  int? resolved,
  String status = 'open',
  String hook = '那把断刀',
  String note = '',
}) =>
    Foreshadow(
      id: 1,
      projectId: 1,
      hook: hook,
      plantedChapter: planted,
      resolvedChapter: resolved,
      status: status,
      note: note,
    );

ChapterVersion _version(int id, DateTime createdAt) => ChapterVersion(
      id: id,
      projectId: 1,
      chapterId: 7,
      body: 'body',
      wordCount: 4,
      source: 'manual',
      createdAt: createdAt,
    );

void main() {
  group('标签：文本 ↔ JSON 数组', () {
    test('接受 JSON 数组', () {
      expect(parseTagText('["主角","反派"]'), ['主角', '反派']);
    });

    test('接受中文/英文逗号和顿号、分号、换行', () {
      expect(parseTagText('主角，暗线、旧友;反派\n城府深'), ['主角', '暗线', '旧友', '反派', '城府深']);
    });

    test('去空白、去重、保序', () {
      expect(parseTagText('  主角 , 主角, 暗线 '), ['主角', '暗线']);
    });

    test('空串与空白得到空列表', () {
      expect(parseTagText(''), isEmpty);
      expect(parseTagText('   '), isEmpty);
    });

    test('编码成 JSON 数组并且能还原', () {
      const tags = ['主角', '暗线'];
      final encoded = encodeTagText(tags);
      expect(encoded, '["主角","暗线"]');
      expect(parseTagText(encoded), tags);
    });

    test('编码时去重', () {
      expect(parseTagText(encodeTagText(['a', 'a', 'b'])), ['a', 'b']);
    });

    test('编辑框文本用中文逗号连接', () {
      expect(tagsToEditorText('["主角","暗线"]'), '主角，暗线');
      expect(tagsToEditorText(''), '');
    });
  });

  group('拖拽重排目标 index', () {
    test('往下拖要减一（ReorderableListView 的语义）', () {
      expect(reorderTargetIndex(0, 3), 2);
      expect(reorderTargetIndex(1, 4), 3);
    });

    test('往上拖不变', () {
      expect(reorderTargetIndex(3, 1), 1);
      expect(reorderTargetIndex(2, 2), 2);
    });

    test('applyReorder 把第 0 项放到第 3 项之后', () {
      expect(applyReorder(['a', 'b', 'c', 'd'], 0, 3), ['b', 'c', 'a', 'd']);
    });

    test('applyReorder 往前提', () {
      expect(applyReorder(['a', 'b', 'c', 'd'], 3, 1), ['a', 'd', 'b', 'c']);
    });

    test('reorderChapterIds 与 applyReorder 一致', () {
      expect(reorderChapterIds([10, 11, 12, 13], 1, 3), [10, 12, 11, 13]);
    });

    test('越界的位置被夹住/原样返回，不会崩', () {
      // newIndex 越界时夹到末尾
      expect(reorderChapterIds([10, 11], 0, 9), [11, 10]);
      // oldIndex 越界时原样返回
      expect(reorderChapterIds([10, 11], 5, 1), [10, 11]);
      expect(reorderChapterIds([], 0, 1), isEmpty);
    });
  });

  group('伏笔逾期判断', () {
    test('未回收且距最新章 ≥3 章才算逾期', () {
      expect(
          foreshadowOverdueChapters(
              plantedChapter: 1, resolvedChapter: null, latestChapter: 4),
          3);
      expect(
          foreshadowOverdueChapters(
              plantedChapter: 1, resolvedChapter: null, latestChapter: 3),
          null);
      expect(
          foreshadowOverdueChapters(
              plantedChapter: 1, resolvedChapter: null, latestChapter: 2),
          null);
    });

    test('已回收就不提醒', () {
      expect(
          foreshadowOverdueChapters(
              plantedChapter: 1, resolvedChapter: 9, latestChapter: 9),
          null);
      expect(
          isForeshadowOverdue(
              plantedChapter: 1, resolvedChapter: 9, latestChapter: 9),
          isFalse);
    });

    test('没有章节（latest=0）时不提醒', () {
      expect(
          foreshadowOverdueChapters(
              plantedChapter: 1, resolvedChapter: null, latestChapter: 0),
          null);
    });

    test('阈值可调', () {
      // threshold=2 时，走过 2 章就开始提醒；只走过 1 章还不算
      expect(
        foreshadowOverdueChapters(
          plantedChapter: 2,
          resolvedChapter: null,
          latestChapter: 4,
          threshold: 2,
        ),
        2,
      );
      expect(
        foreshadowOverdueChapters(
          plantedChapter: 2,
          resolvedChapter: null,
          latestChapter: 3,
          threshold: 2,
        ),
        isNull,
      );
    });

    test('埋设章比最新章还靠后（数据错位）不报逾期', () {
      expect(
          foreshadowOverdueChapters(
              plantedChapter: 5, resolvedChapter: null, latestChapter: 3),
          null);
    });
  });

  group('伏笔状态与筛选', () {
    test('resolvedChapter 或 status=resolved 都算回收', () {
      expect(isForeshadowResolved(_foreshadow(resolved: 8)), isTrue);
      expect(isForeshadowResolved(_foreshadow(status: 'resolved')), isTrue);
      expect(isForeshadowResolved(_foreshadow()), isFalse);
    });

    test('废弃优先于回收判定', () {
      final abandoned = _foreshadow(status: 'abandoned', resolved: 9);
      expect(foreshadowMatchesFilter(abandoned, ForeshadowFilter.abandoned),
          isTrue);
      expect(foreshadowMatchesFilter(abandoned, ForeshadowFilter.resolved),
          isFalse);
      expect(
          foreshadowMatchesFilter(abandoned, ForeshadowFilter.open), isFalse);
    });

    test('全部总是匹配', () {
      expect(
          foreshadowMatchesFilter(_foreshadow(), ForeshadowFilter.all), isTrue);
      expect(
          foreshadowMatchesFilter(
              _foreshadow(status: 'abandoned'), ForeshadowFilter.all),
          isTrue);
    });

    test('搜索大小写不敏感，匹配 hook 与 note', () {
      final f = _foreshadow(hook: 'Old Sword', note: '在第 3 章提过');
      expect(foreshadowMatchesQuery(f, 'sword'), isTrue);
      expect(foreshadowMatchesQuery(f, '第 3 章'), isTrue);
      expect(foreshadowMatchesQuery(f, '怎么都搜不到'), isFalse);
      expect(foreshadowMatchesQuery(f, ''), isTrue);
    });
  });

  group('排序', () {
    test('版本按时间倒序，同时间按 id 倒序', () {
      final t = DateTime(2026, 5, 1, 12);
      final sorted = sortVersionsNewestFirst([
        _version(1, t),
        _version(3, t.add(const Duration(minutes: 1))),
        _version(2, t),
      ]);
      expect(sorted.map((v) => v.id), [3, 2, 1]);
    });

    test('章节按 index 升序，index 相同按 id', () {
      final sorted =
          sortChaptersByIndex([_chapter(9, 2), _chapter(3, 1), _chapter(2, 2)]);
      expect(sorted.map((c) => c.id), [3, 2, 9]);
    });

    test('章节序号映射到下拉选项，缺失回退 0', () {
      expect(chapterIndexFor(2, [1, 2, 3]), 2);
      expect(chapterIndexFor(99, [1, 2, 3]), 0);
    });
  });

  group('展示文案', () {
    test('版本来源', () {
      expect(versionSourceLabel('manual'), '手动');
      expect(versionSourceLabel('auto'), '自动');
      expect(versionSourceLabel('whatever'), 'whatever');
    });

    test('章节标签', () {
      expect(chapterLabel(3), '第 3 章');
      expect(chapterLabel(0), '第 ? 章');
    });

    test('今天/今年/更早的时间戳', () {
      final now = DateTime(2026, 5, 1, 18, 30);
      expect(versionStamp(now, now: now), '今天 18:30');
      expect(versionStamp(DateTime(2026, 4, 2, 9, 5), now: now), '04-02 09:05');
      expect(versionStamp(DateTime(2025, 12, 31, 9, 5), now: now),
          '2025-12-31 09:05');
    });
  });
}

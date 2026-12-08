import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kedao/domain/text/draft_journal.dart';

// 崩溃恢复草稿：写盘/读回/清理都要稳，坏文件也不能把编辑器带崩。
void main() {
  late Directory root;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('kedao_journal_');
  });

  tearDown(() async {
    if (await root.exists()) await root.delete(recursive: true);
  });

  test('写入后能原样读回', () async {
    final journal = DraftJournal(Directory('${root.path}/drafts'));
    final savedAt = DateTime(2026, 1, 2, 3, 4);
    await journal.write(
      chapterId: 7,
      projectId: 3,
      body: '第一段\n\n第二段',
      now: savedAt,
    );

    final entry = await journal.read(7);
    expect(entry, isNotNull);
    expect(entry!.chapterId, 7);
    expect(entry.projectId, 3);
    expect(entry.body, '第一段\n\n第二段');
    expect(entry.savedAt, savedAt);
  });

  test('每章一个文件，互不覆盖', () async {
    final journal = DraftJournal(Directory('${root.path}/drafts'));
    await journal.write(chapterId: 1, projectId: 1, body: '甲');
    await journal.write(chapterId: 2, projectId: 1, body: '乙');

    expect((await journal.read(1))!.body, '甲');
    expect((await journal.read(2))!.body, '乙');
  });

  test('同一章再写一次会覆盖成最新', () async {
    final journal = DraftJournal(Directory('${root.path}/drafts'));
    await journal.write(
      chapterId: 1,
      projectId: 1,
      body: '旧',
      now: DateTime(2026, 1, 1),
    );
    await journal.write(
      chapterId: 1,
      projectId: 1,
      body: '新',
      now: DateTime(2026, 1, 2),
    );

    final entry = await journal.read(1);
    expect(entry!.body, '新');
    expect(entry.savedAt, DateTime(2026, 1, 2));
    // 不留 .tmp 垃圾
    final leftovers = Directory('${root.path}/drafts')
        .listSync()
        .where((e) => e.path.endsWith('.tmp'));
    expect(leftovers, isEmpty);
  });

  test('清理之后读不到；本来就没有也读不到', () async {
    final journal = DraftJournal(Directory('${root.path}/drafts'));
    await journal.write(chapterId: 5, projectId: 1, body: '内容');
    await journal.clear(5);
    expect(await journal.read(5), isNull);
    // 再清一次不报错
    await journal.clear(5);
    expect(await journal.read(999), isNull);
  });

  test('坏 JSON / 缺字段当作没有草稿，而不是抛错', () async {
    final dir = Directory('${root.path}/drafts');
    await dir.create(recursive: true);
    final journal = DraftJournal(dir);

    await File('${dir.path}/draft_1.json').writeAsString('这不是 JSON');
    expect(await journal.read(1), isNull);

    await File('${dir.path}/draft_2.json').writeAsString('{"chapterId": 2}');
    expect(await journal.read(2), isNull);

    await File('${dir.path}/draft_3.json')
        .writeAsString('{"chapterId": 3, "body": "正文", "savedAt": "不是时间"}');
    expect(await journal.read(3), isNull);
  });

  test('缺 projectId 的旧格式也能读，按 0 兜底', () async {
    final dir = Directory('${root.path}/drafts');
    await dir.create(recursive: true);
    await File('${dir.path}/draft_4.json').writeAsString(
      '{"chapterId": 4, "body": "正文", "savedAt": "2026-01-02T03:04:05Z"}',
    );
    final journal = DraftJournal(dir);
    final entry = await journal.read(4);
    expect(entry!.projectId, 0);
    expect(entry.body, '正文');
  });
}

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

/// 一条写作日志：某一章在某个时刻的正文全文。
///
/// 它不是历史版本（历史版本在数据库里、按需存），而是"崩溃恢复"用的
/// 临时现场：编辑器打字时每隔几秒写一次，数据库保存成功后立刻删掉。
class DraftJournalEntry {
  const DraftJournalEntry({
    required this.chapterId,
    required this.projectId,
    required this.body,
    required this.savedAt,
  });

  final int chapterId;
  final int projectId;
  final String body;
  final DateTime savedAt;

  Map<String, Object?> toJson() => {
        'chapterId': chapterId,
        'projectId': projectId,
        'body': body,
        'savedAt': savedAt.toUtc().toIso8601String(),
      };

  /// 解析失败返回 null，绝不让一条坏日志把编辑器搞崩。
  static DraftJournalEntry? fromJson(Map<String, Object?> json) {
    final chapterId = json['chapterId'];
    final body = json['body'];
    final savedAt = DateTime.tryParse(json['savedAt'] as String? ?? '');
    if (chapterId is! int || body is! String || savedAt == null) return null;
    final projectId = json['projectId'];
    return DraftJournalEntry(
      chapterId: chapterId,
      projectId: projectId is int ? projectId : 0,
      body: body,
      savedAt: savedAt.toLocal(),
    );
  }
}

/// 磁盘上的"未落库正文"日志。
///
/// 目录里一章一个文件（`draft_<chapterId>.json`），写的时候先写 `.tmp`
/// 再改名，避免进程正好死在半截写出一个坏 JSON。
class DraftJournal {
  DraftJournal(this.directory);

  final Directory directory;

  /// 写/删串行化，避免同一章的两次写交错。
  Future<void> _chain = Future<void>.value();

  String _pathFor(int chapterId) =>
      p.join(directory.path, 'draft_$chapterId.json');

  Future<T> _serialize<T>(Future<T> Function() action) {
    final result = _chain.then((_) => action());
    _chain = result.then<void>((_) {}, onError: (Object _, StackTrace __) {});
    return result;
  }

  Future<void> write({
    required int chapterId,
    required int projectId,
    required String body,
    DateTime? now,
  }) {
    final entry = DraftJournalEntry(
      chapterId: chapterId,
      projectId: projectId,
      body: body,
      savedAt: now ?? DateTime.now(),
    );
    return _serialize(() async {
      await directory.create(recursive: true);
      final target = File(_pathFor(chapterId));
      final temp = File('${target.path}.tmp');
      await temp.writeAsString(jsonEncode(entry.toJson()), flush: true);
      if (await target.exists()) await target.delete();
      await temp.rename(target.path);
    });
  }

  Future<DraftJournalEntry?> read(int chapterId) {
    return _serialize(() async {
      final file = File(_pathFor(chapterId));
      if (!await file.exists()) return null;
      try {
        final decoded = jsonDecode(await file.readAsString());
        if (decoded is! Map<String, Object?>) return null;
        return DraftJournalEntry.fromJson(decoded);
      } on FormatException {
        return null;
      }
    });
  }

  Future<void> clear(int chapterId) {
    return _serialize(() async {
      final file = File(_pathFor(chapterId));
      if (await file.exists()) await file.delete();
      final temp = File('${file.path}.tmp');
      if (await temp.exists()) await temp.delete();
    });
  }
}

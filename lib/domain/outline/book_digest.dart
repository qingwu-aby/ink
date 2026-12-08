import '../../data/db/app_database.dart';

/// 把「总纲 → 卷 → 章」这一棵树排成一份人能读的大纲草稿。
///
/// 这里只做确定性的拼装：摘要来自作者自己写的总纲字段、卷概要、章概要
/// （章概要可能来自 [ChapterDigest] 的正文回填），不调 AI、不联网。
/// 所以「大纲最后是正文的总结」这件事是可复现的——同一份正文生成同一份草稿。
abstract final class BookDigest {
  /// 卷概要最多取多少字
  static const int volumeSummaryMaxChars = 260;

  /// 章概要后面接的省略号宽度（中文用「；」连接，不需要额外标点）
  static const String joiner = '；';

  /// 把若干章概要压成一段卷概要：按顺序拼、去重、超长截断。
  static String joinSummaries(List<String> summaries, {int maxChars = volumeSummaryMaxChars}) {
    final seen = <String>{};
    final parts = <String>[];
    for (final raw in summaries) {
      final text = raw.trim();
      if (text.isEmpty || !seen.add(text)) continue;
      parts.add(text);
    }
    if (parts.isEmpty) return '';
    final joined = parts.join(joiner);
    if (joined.length <= maxChars) return joined;

    // 超长时按「先塞整句、塞不下就截断最后一句」的方式收尾
    final buffer = StringBuffer();
    for (final part in parts) {
      final next = buffer.isEmpty ? part : '$buffer$joiner$part';
      if (next.length > maxChars) break;
      buffer.write(buffer.isEmpty ? part : '$joiner$part');
    }
    if (buffer.isEmpty) return '${parts.first.substring(0, 1)}…';
    final head = buffer.toString();
    return head.length >= maxChars ? '${head.substring(0, maxChars)}…' : '$head…';
  }

  /// 生成「全书总纲草稿」的 Markdown。
  ///
  /// - [plan] 为空时，各栏位显示「未填」，提醒作者这块还空着；
  /// - 章按 [volumeOfChapter] 归到卷下，没有卷的章单独放在最后一节；
  /// - [mainCast] 按重要度挑出来的人物，附一句话设定，方便检查「总纲里有没有他」。
  static String draft({
    required String projectTitle,
    BookPlan? plan,
    required List<VolumeCard> volumes,
    required List<ChapterOutlineCard> chapters,
    required Map<int, int?> volumeOfChapter,
    List<Entity> mainCast = const [],
    int entityCount = 0,
    int relationCount = 0,
    int openForeshadows = 0,
    int wordCount = 0,
    DateTime? now,
  }) {
    final generatedAt = now ?? DateTime.now();
    final buffer = StringBuffer()
      ..writeln('# 《$projectTitle》总纲草稿')
      ..writeln()
      ..writeln('> 由可道自动拼装：字段来自总纲 / 卷 / 章纲，章概要可来自正文回填。'
          '生成于 ${_stamp(generatedAt)}。')
      ..writeln()
      ..writeln('## 一、一句话故事')
      ..writeln()
      ..writeln(_orEmpty(plan?.logline))
      ..writeln()
      ..writeln('## 二、主题与基调')
      ..writeln()
      ..writeln('- 主题：${_orEmpty(plan?.theme)}')
      ..writeln('- 基调：${_orEmpty(plan?.tone)}')
      ..writeln('- 设定底色：${_orEmpty(plan?.premise)}')
      ..writeln()
      ..writeln('## 三、主线与结局')
      ..writeln()
      ..writeln('- 主线：${_orEmpty(plan?.mainArc)}')
      ..writeln('- 结局：${_orEmpty(plan?.ending)}')
      ..writeln()
      ..writeln('## 四、分卷')
      ..writeln();

    final byVolume = <int?, List<ChapterOutlineCard>>{};
    for (final card in chapters) {
      byVolume.putIfAbsent(volumeOfChapter[card.chapterId], () => []).add(card);
    }

    if (volumes.isEmpty) {
      buffer
        ..writeln('（还没分卷——先在总纲里建卷，再把章节归进去）')
        ..writeln();
    }

    for (final volume in volumes) {
      final cards = byVolume[volume.id] ?? const <ChapterOutlineCard>[];
      final range = cards.isEmpty
          ? '还没有章'
          : '第 ${cards.first.index}–${cards.last.index} 章，共 ${cards.length} 章';
      buffer
        ..writeln('### 第 ${volume.index} 卷 · ${volume.displayTitle}')
        ..writeln()
        ..writeln('- 进度：$range，${_words(volume.wordCount)}'
            '${volume.wordBudget > 0 ? ' / 预算 ${_words(volume.wordBudget)}' : ''}')
        ..writeln('- 本卷目标：${_orEmpty(volume.goal)}')
        ..writeln('- 卷概要：${_orEmpty(volume.summary)}')
        ..writeln();
      for (final card in cards) {
        final title = card.title.trim().isEmpty ? '第 ${card.index} 章' : card.title.trim();
        final line = card.summary.trim().isNotEmpty
            ? card.summary.trim()
            : card.goal.trim().isNotEmpty
                ? card.goal.trim()
                : '（还没有概要）';
        buffer.writeln('- 第 ${card.index} 章 $title：$line');
      }
      buffer.writeln();
    }

    final orphans = byVolume[null] ?? const <ChapterOutlineCard>[];
    if (orphans.isNotEmpty) {
      buffer
        ..writeln('### 未分卷（${orphans.length} 章）')
        ..writeln();
      for (final card in orphans) {
        final title = card.title.trim().isEmpty ? '第 ${card.index} 章' : card.title.trim();
        final line = card.summary.trim().isNotEmpty ? card.summary.trim() : '（还没有概要）';
        buffer.writeln('- 第 ${card.index} 章 $title：$line');
      }
      buffer.writeln();
    }

    buffer
      ..writeln('## 五、主要人物')
      ..writeln();
    if (mainCast.isEmpty) {
      buffer
        ..writeln('（还没有人物设定——去图谱里加，或者从正文抽取候选）')
        ..writeln();
    } else {
      for (final entity in mainCast) {
        final summary = entity.summary.trim();
        buffer.writeln('- ${entity.name}（重要度 ${entity.importance}）'
            '${summary.isEmpty ? '' : '：$summary'}');
      }
      buffer.writeln();
    }

    buffer
      ..writeln('## 六、全书体量')
      ..writeln()
      ..writeln('| 项目 | 数量 |')
      ..writeln('| --- | --- |')
      ..writeln('| 卷 | ${volumes.length} |')
      ..writeln('| 章 | ${chapters.length} |')
      ..writeln('| 正文 | ${_words(wordCount)} |')
      ..writeln('| 实体 | $entityCount |')
      ..writeln('| 关系 | $relationCount |')
      ..writeln('| 未回收伏笔 | $openForeshadows |');

    final notes = plan?.notes.trim() ?? '';
    if (notes.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('## 七、备注')
        ..writeln()
        ..writeln(notes);
    }
    return buffer.toString().trimRight();
  }

  static String _orEmpty(String? text) {
    final value = text?.trim() ?? '';
    return value.isEmpty ? '（未填）' : value;
  }

  static String _words(int count) => count >= 10000
      ? '${(count / 10000).toStringAsFixed(1)} 万字'
      : '$count 字';

  static String _stamp(DateTime time) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${time.year}-${two(time.month)}-${two(time.day)} '
        '${two(time.hour)}:${two(time.minute)}';
  }
}

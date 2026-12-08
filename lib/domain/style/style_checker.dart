/// 文风检查：能一眼数清、能自己改掉的东西。
///
/// 这里刻意不做「好文笔」判断，只统计**可数**的坏习惯：过滤词、高频副词、
/// 陈词滥调、被动句、逗号长句。作者看到数字，自己决定改不改。
library;

/// 一条文风命中：某个规则下，某个词出现了多少次。
class StyleHit {
  const StyleHit({
    required this.rule,
    required this.label,
    required this.phrase,
    required this.count,
    this.sample = '',
  });

  /// 规则 id：filter / adverb / cliche / passive / longSentence
  final String rule;

  /// 规则中文名，直接显示给作者。
  final String label;

  /// 命中的具体词或片段。
  final String phrase;

  /// 出现次数。
  final int count;

  /// 首次出现的上下文（截断到 40 字以内），方便定位。
  final String sample;
}

/// 整篇的文风体检结果。
class StyleReport {
  const StyleReport({
    required this.hits,
    required this.totalWords,
    required this.dialogueChars,
    required this.commaHeavySentences,
    required this.longSentences,
  });

  final List<StyleHit> hits;
  final int totalWords;

  /// 引号内文字的字数，用来估对话占比。
  final int dialogueChars;

  /// 逗号超过 4 个的句子数。
  final int commaHeavySentences;

  /// 超过 60 字的句子数。
  final int longSentences;

  /// 对话占比（0~1）。
  double get dialogueRatio =>
      totalWords == 0 ? 0 : dialogueChars / totalWords;

  /// 按次数从多到少排好的命中列表。
  List<StyleHit> get ranked {
    final list = [...hits]..sort((a, b) => b.count.compareTo(a.count));
    return list;
  }

  static const empty = StyleReport(
    hits: [],
    totalWords: 0,
    dialogueChars: 0,
    commaHeavySentences: 0,
    longSentences: 0,
  );
}

/// 文风检查器。输入正文纯文本，输出可数的命中项。
class StyleChecker {
  /// 过滤词：叙述里多余的心理动词与感知动词，直接删掉句子更紧。
  static const filterWords = <String>[
    '感觉到',
    '感觉',
    '觉得',
    '看到',
    '看见',
    '听到',
    '听见',
    '意识到',
    '注意到',
    '发现',
    '似乎',
    '仿佛',
    '好像',
    '知道',
    '明白',
    '其实',
    '显然',
    '当然',
  ];

  /// 高频副词：多数情况下可以直接删。
  static const adverbWords = <String>[
    '非常',
    '十分',
    '极其',
    '异常',
    '格外',
    '特别',
    '立刻',
    '马上',
    '顿时',
    '忽然',
    '突然',
    '缓缓',
    '慢慢',
    '轻轻',
    '微微',
    '死死',
    '狠狠',
    '猛地',
    '依然',
    '依旧',
    '仍然',
    '甚至',
  ];

  /// 陈词滥调：写进去不会错，但也不会好看。
  static const cliches = <String>[
    '心中一凛',
    '心中一惊',
    '心头一震',
    '嘴角勾起',
    '嘴角微微',
    '眼底闪过',
    '眼中闪过',
    '深吸一口气',
    '倒吸一口凉气',
    '不由自主',
    '不自觉地',
    '下意识',
    '瞬间明白',
    '恍然大悟',
    '胜过千言万语',
    '空气仿佛凝固',
    '时间仿佛静止',
    '如遭雷击',
    '五味杂陈',
    '莫可名状',
  ];

  /// 被动句标记。
  static const passiveMarkers = <String>['被', '受到', '遭到', '得以', '为…所'];

  /// 扫描正文。[texts] 每项是一章（或一段）纯文本。
  static StyleReport check(List<String> texts) {
    final joined = texts.join('\n');
    final totalWords = _countCjk(joined);
    final hits = <StyleHit>[];

    void collect(String rule, String label, List<String> words) {
      for (final word in words) {
        var count = 0;
        var sample = '';
        var from = 0;
        while (true) {
          final at = joined.indexOf(word, from);
          if (at < 0) break;
          count++;
          if (sample.isEmpty) sample = _context(joined, at, word.length);
          from = at + word.length;
        }
        if (count == 0) continue;
        hits.add(StyleHit(
          rule: rule,
          label: label,
          phrase: word,
          count: count,
          sample: sample,
        ));
      }
    }

    collect('filter', '过滤词', filterWords);
    collect('adverb', '高频副词', adverbWords);
    collect('cliche', '陈词滥调', cliches);

    // 段落首字就是副词，几乎总是可以删。
    var adverbOpen = 0;
    var adverbOpenSample = '';
    for (final raw in joined.split(RegExp(r'[\n\r]+'))) {
      final line = raw.trim();
      if (line.isEmpty) continue;
      for (final word in const ['突然', '忽然', '顿时', '缓缓', '慢慢', '立刻', '马上']) {
        if (line.startsWith(word)) {
          adverbOpen++;
          adverbOpenSample = line.length > 32 ? '${line.substring(0, 32)}…' : line;
          break;
        }
      }
    }
    if (adverbOpen > 0) {
      hits.add(StyleHit(
        rule: 'adverbOpen',
        label: '段首副词',
        phrase: '段首直接用「突然/缓缓/顿时」',
        count: adverbOpen,
        sample: adverbOpenSample,
      ));
    }

    final sentences = _splitSentences(joined);
    var longSentences = 0;
    var commaHeavy = 0;
    var longSample = '';
    for (final sentence in sentences) {
      final length = _countCjk(sentence);
      if (length > 60) {
        longSentences++;
        if (longSample.isEmpty) {
          longSample = sentence.length > 40 ? '${sentence.substring(0, 40)}…' : sentence;
        }
      }
      final commas = sentence.split(RegExp(r'[，,]')).length - 1;
      if (commas > 4) commaHeavy++;
    }
    if (longSentences > 0) {
      hits.add(StyleHit(
        rule: 'longSentence',
        label: '超长句',
        phrase: '单句超过 60 字',
        count: longSentences,
        sample: longSample,
      ));
    }
    if (commaHeavy > 0) {
      hits.add(StyleHit(
        rule: 'commaHeavy',
        label: '逗号长串',
        phrase: '一句里逗号超过 4 个',
        count: commaHeavy,
        sample: '',
      ));
    }

    // 被动句：粗略按「被」字出现次数统计。
    final passiveCount = '被'.allMatches(joined).length;
    if (passiveCount > 0) {
      hits.add(StyleHit(
        rule: 'passive',
        label: '被动句',
        phrase: '「被」字句',
        count: passiveCount,
        sample: _context(joined, joined.indexOf('被'), 1),
      ));
    }

    final dialogueChars = _dialogueChars(joined);

    return StyleReport(
      hits: hits,
      totalWords: totalWords,
      dialogueChars: dialogueChars,
      commaHeavySentences: commaHeavy,
      longSentences: longSentences,
    );
  }

  static int _countCjk(String text) =>
      RegExp(r'[\u4e00-\u9fa5]|[A-Za-z0-9]').allMatches(text).length;

  static int _dialogueChars(String text) {
    var total = 0;
    final pattern = RegExp(r'[“"「]([^”"」]*)[”"」]');
    for (final match in pattern.allMatches(text)) {
      total += _countCjk(match.group(1) ?? '');
    }
    return total;
  }

  static List<String> _splitSentences(String text) => text
      .split(RegExp(r'[。！？!?\n\r]+'))
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  static String _context(String text, int at, int length) {
    if (at < 0) return '';
    final start = at - 6 < 0 ? 0 : at - 6;
    final end = at + length + 6 > text.length ? text.length : at + length + 6;
    return text
        .substring(start, end)
        .replaceAll(RegExp(r'[\n\r]'), ' ')
        .trim();
  }
}

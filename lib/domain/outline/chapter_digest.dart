/// 从正文挤出一行章纲概要。
///
/// 刻意保持「确定性」：同样的正文永远得到同样的概要，不联网、不调模型。
/// 作者想改就直接改 [ChapterOutlines.summary]，自动回填只负责把空白补上。
abstract final class ChapterDigest {
  /// 概要最多取多少字（含省略号）
  static const int defaultMaxChars = 60;

  /// 中文句末标点 + 英文句号，按它们切句（保留标点）
  static final RegExp _sentenceEnd = RegExp(r'[。！？!?…]+');

  /// 把 Markdown / 排版噪音抹平成可读的一行：去掉标题井号、强调符号、
  /// 引用符号，把连续空白压成一个空格。
  static String plainText(String body) {
    var text = body.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    text = text.replaceAll(RegExp(r'^\s{0,3}#{1,6}\s*', multiLine: true), '');
    text = text.replaceAll(RegExp(r'^\s{0,3}>\s?', multiLine: true), '');
    text = text.replaceAll(RegExp(r'[*_`~]+'), '');
    text = text.replaceAll(RegExp(r'\s+'), ' ');
    return text.trim();
  }

  /// 正文 → 概要。
  ///
  /// 规则：首句为主；如果首句之后还有余量，再接末句，中间用「…」隔开——
  /// 首句通常交代「这章要干什么」，末句通常落在钩子上，两句话概括一章。
  static String summarize(String body, {int maxChars = defaultMaxChars}) {
    final plain = plainText(body);
    if (plain.isEmpty) return '';
    if (plain.length <= maxChars) return plain;

    final sentences = _sentences(plain);
    if (sentences.isEmpty) return _clip(plain, maxChars);

    final head = _clip(sentences.first, maxChars);
    if (sentences.length < 2) return head;

    final tail = sentences.last;
    if (tail == sentences.first) return head;

    final room = maxChars - head.length - 3; // 中间的 " … " 占 3 个字
    if (room < 10) return head;
    return '$head … ${_clip(tail, room)}';
  }

  /// 首句（给「本章开场」这类提示用）
  static String firstSentence(String body) {
    final plain = plainText(body);
    if (plain.isEmpty) return '';
    final sentences = _sentences(plain);
    return sentences.isEmpty ? plain : sentences.first;
  }

  /// 末句（多半是章末钩子）
  static String lastSentence(String body) {
    final plain = plainText(body);
    if (plain.isEmpty) return '';
    final sentences = _sentences(plain);
    return sentences.isEmpty ? plain : sentences.last;
  }

  static List<String> _sentences(String plain) {
    final result = <String>[];
    var start = 0;
    for (final match in _sentenceEnd.allMatches(plain)) {
      final piece = plain.substring(start, match.end).trim();
      if (piece.isNotEmpty) result.add(piece);
      start = match.end;
    }
    final rest = plain.substring(start).trim();
    if (rest.isNotEmpty) result.add(rest);
    return result;
  }

  /// 截断到 [max] 个字；尽量断在标点上，断不了就硬切加省略号。
  static String _clip(String text, int max) {
    if (text.length <= max) return text;
    var cut = text.substring(0, max);
    final lastEnd = cut.lastIndexOf(RegExp(r'[。！？!?…，,、；;]'));
    if (lastEnd >= max ~/ 2) {
      cut = cut.substring(0, lastEnd + 1);
      return cut;
    }
    return '$cut…';
  }
}

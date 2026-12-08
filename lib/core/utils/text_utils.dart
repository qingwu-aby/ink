import 'dart:convert';

/// 中英混排字数：汉字按字计，拉丁单词按词计。
int countWords(String text) {
  if (text.isEmpty) return 0;
  final cjk = RegExp(r'[\u3400-\u4dbf\u4e00-\u9fff\uf900-\ufaff]').allMatches(text).length;
  final latin = RegExp(r"[A-Za-z0-9][A-Za-z0-9'\-]*").allMatches(text).length;
  return cjk + latin;
}

String excerpt(String text, {int max = 60}) {
  final flat = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (flat.length <= max) return flat;
  return '${flat.substring(0, max)}…';
}

List<String> parseStringList(String raw, {bool splitSpaces = false}) {
  final text = raw.trim();
  if (text.isEmpty) return const [];
  if (text.startsWith('[')) {
    try {
      final decoded = jsonDecode(text);
      if (decoded is List) {
        return decoded
            .map((e) => '$e'.trim())
            .where((e) => e.isNotEmpty)
            .toSet()
            .toList();
      }
    } on FormatException {
      // 落到下面的分隔符解析
    }
  }
  final delimiter = splitSpaces
      ? RegExp(r'[,，、/|;；\s]+')
      : RegExp(r'[,，、/;；\n]');
  return text
      .split(delimiter)
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toSet()
      .toList();
}

String encodeStringList(Iterable<String> values) =>
    jsonEncode(values.map((e) => e.trim()).where((e) => e.isNotEmpty).toSet().toList());

/// 把若干段文字压成一段：按顺序拼、去重、超长时先塞整句再截断。
///
/// 卷概要、章概要、总纲草稿都用它，保证「同一份输入得到同一份摘要」。
String compactSummaries(
  List<String> summaries, {
  int maxChars = 260,
  String joiner = '；',
}) {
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

/// 把编辑框里的一行别名解析出来：支持中英文逗号、顿号、斜杠、空格分隔。
List<String> splitAliases(String raw) => raw
    .split(RegExp(r'[,，、/;；\s]+'))
    .map((e) => e.trim())
    .where((e) => e.isNotEmpty)
    .toList();

/// 中文数字 → 阿拉伯数字（用于章节序号解析，覆盖到 99）。
int? chineseToInt(String raw) {
  const digits = {
    '零': 0, '〇': 0, '一': 1, '二': 2, '两': 2, '三': 3, '四': 4,
    '五': 5, '六': 6, '七': 7, '八': 8, '九': 9,
  };
  const units = {'十': 10, '百': 100, '千': 1000};

  var total = 0;
  var current = 0;
  for (final ch in raw.split('')) {
    if (digits.containsKey(ch)) {
      current = digits[ch]!;
    } else if (units.containsKey(ch)) {
      final unit = units[ch]!;
      total += (current == 0 ? 1 : current) * unit;
      current = 0;
    } else {
      return null;
    }
  }
  final value = total + current;
  return value == 0 && !raw.contains('零') ? null : value;
}

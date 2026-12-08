import 'package:flutter/services.dart';

/// 中文写作的输入辅助：成对符号自动补全、排版清理、段落跳转。
///
/// 这些全是纯字符串 / 偏移运算，放在 domain 里而不是编辑器 widget 里：
/// 可以单独测，导出前批量修正、章节迁移也能复用同一套规则。

/// 自动补全的成对符号：键是「开」，值是「闭」。
const Map<String, String> kAutoPairs = {
  '“': '”',
  '‘': '’',
  '「': '」',
  '『': '』',
  '（': '）',
  '《': '》',
  '【': '】',
  '(': ')',
  '[': ']',
};

/// 半角 → 全角标点。只在中日韩字符旁边换，`3:2`、`TODO:` 这类不动。
const Map<String, String> kHalfWidthPunctuation = {
  ',': '，',
  ';': '；',
  ':': '：',
  '?': '？',
  '!': '！',
};

final RegExp _cjk = RegExp(r'[\u3400-\u4dbf\u4e00-\u9fff\uf900-\ufaff]');

/// 成对符号自动补全的输入格式化器。
///
/// 只在「单个字符插入 + 光标折叠」时补闭符号；输入法组字期间完全不碰，
/// 粘贴（长度跳变）也不碰。已有选区时不补：那时用户的预期是替换。
class AutoPairFormatter extends TextInputFormatter {
  AutoPairFormatter({this.enabled = true});

  bool enabled;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (!enabled) return newValue;
    if (newValue.composing.isValid && !newValue.composing.isCollapsed) {
      return newValue;
    }
    if (!oldValue.selection.isCollapsed) return newValue;

    final insertion = _singleInsertion(oldValue.text, newValue.text);
    if (insertion == null) return newValue;
    if (insertion.index != oldValue.selection.baseOffset) return newValue;

    final closer = kAutoPairs[insertion.char];
    if (closer == null) return newValue;

    return TextEditingValue(
      text: newValue.text.replaceRange(
        insertion.index + 1,
        insertion.index + 1,
        closer,
      ),
      selection: TextSelection.collapsed(offset: insertion.index + 1),
    );
  }

  /// 新旧文本只差「一个新插入的字符」时，返回它插在哪、是什么。
  static ({int index, String char})? _singleInsertion(
    String oldText,
    String newText,
  ) {
    if (newText.length != oldText.length + 1) return null;
    var prefix = 0;
    final shorter = oldText.length;
    while (prefix < shorter && oldText[prefix] == newText[prefix]) {
      prefix++;
    }
    // 插入之后的部分必须完全一致，否则不是纯插入（可能是替换）。
    if (oldText.substring(prefix) != newText.substring(prefix + 1)) {
      return null;
    }
    return (index: prefix, char: newText[prefix]);
  }
}

/// 一键排版的结果。`details` 是给作者看的人话，按类目汇总。
class LayoutCleanResult {
  const LayoutCleanResult({
    required this.text,
    required this.details,
    required this.changes,
  });

  final String text;
  final List<String> details;
  final int changes;

  bool get changed => changes > 0;
}

/// 排版清理：多余空行、行尾空白、中文旁边的半角标点、省略号与破折号。
///
/// 刻意不做「段首缩进」——网文普遍不缩进、段间空行，缩进是印刷稿的规矩，
/// 不该在正文里替作者决定。
LayoutCleanResult cleanLayout(String raw) {
  if (raw.isEmpty) {
    return const LayoutCleanResult(text: '', details: [], changes: 0);
  }

  var text = raw.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  final details = <String>[];
  var changes = 0;

  // 1) 行尾空白
  final trimmed = text
      .split('\n')
      .map((line) => line.replaceFirst(RegExp(r'[ \t\u3000]+$'), ''))
      .join('\n');
  if (trimmed != text) {
    final diff = _countCharDiff(text, trimmed);
    changes += diff;
    details.add('行尾多余空白 $diff 处');
    text = trimmed;
  }

  // 2) 三个以上连续换行压成一个空行
  final collapsed = text.replaceAll(RegExp(r'\n{3,}'), '\n\n');
  if (collapsed != text) {
    final diff = _countCharDiff(text, collapsed);
    changes += diff;
    details.add('多余空行 ${_blankLineGaps(text)} 处');
    text = collapsed;
  }

  // 3) 中文旁边的半角标点 → 全角
  var punctuation = 0;
  final buffer = StringBuffer();
  final chars = text.split('');
  for (var i = 0; i < chars.length; i++) {
    final ch = chars[i];
    final full = kHalfWidthPunctuation[ch];
    if (full != null && _nearCjk(chars, i)) {
      buffer.write(full);
      punctuation++;
    } else {
      buffer.write(ch);
    }
  }
  if (punctuation > 0) {
    changes += punctuation;
    details.add('半角标点 $punctuation 处');
    text = buffer.toString();
  }

  // 4) 省略号 / 破折号：只在中文语境里换，代码和英文里的 `...`、`--` 不动
  final ellipsis = _replaceOutsideLatin(text, RegExp(r'\.\.\.+'), '……');
  if (ellipsis.count > 0) {
    changes += ellipsis.count;
    details.add('省略号 ${ellipsis.count} 处');
    text = ellipsis.text;
  }
  final dash = _replaceOutsideLatin(text, RegExp(r'--+'), '——');
  if (dash.count > 0) {
    changes += dash.count;
    details.add('破折号 ${dash.count} 处');
    text = dash.text;
  }

  return LayoutCleanResult(text: text, details: details, changes: changes);
}

bool _nearCjk(List<String> chars, int index) {
  final prev = index > 0 ? chars[index - 1] : '';
  final next = index + 1 < chars.length ? chars[index + 1] : '';
  return _cjk.hasMatch(prev) || _cjk.hasMatch(next);
}

({String text, int count}) _replaceOutsideLatin(
  String text,
  RegExp pattern,
  String replacement,
) {
  var count = 0;
  final result = text.replaceAllMapped(pattern, (match) {
    final start = match.start;
    final before = start > 0 ? text[start - 1] : '';
    final after = match.end < text.length ? text[match.end] : '';
    // 紧贴拉丁字母 / 数字的，多半是英文里的省略号或命令行参数，不碰。
    if (RegExp(r'[A-Za-z0-9]').hasMatch(before) ||
        RegExp(r'[A-Za-z0-9]').hasMatch(after)) {
      return match.group(0)!;
    }
    count++;
    return replacement;
  });
  return (text: result, count: count);
}

int _countCharDiff(String before, String after) {
  final delta = before.length - after.length;
  return delta < 0 ? -delta : delta;
}

int _blankLineGaps(String text) => RegExp(r'\n{3,}').allMatches(text).length;

/// 光标所在段落的 [start, end) 区间；纯空白段（空行）也算一段。
({int start, int end}) paragraphBoundsAt(String text, int offset) {
  if (text.isEmpty) return (start: 0, end: 0);
  final safe = offset.clamp(0, text.length);
  var start = safe;
  while (start > 0 && text[start - 1] != '\n') {
    start--;
  }
  var end = safe;
  while (end < text.length && text[end] != '\n') {
    end++;
  }
  return (start: start, end: end);
}

/// 下一个非空段落的起点；已经到底就返回文本长度。
int nextParagraphOffset(String text, int offset) {
  if (text.isEmpty) return 0;
  var index = offset.clamp(0, text.length);
  // 先走到当前段末尾，再跳过空行
  while (index < text.length && text[index] != '\n') {
    index++;
  }
  while (index < text.length &&
      (text[index] == '\n' || text[index] == ' ' || text[index] == '\u3000')) {
    index++;
  }
  return index;
}

/// 上一个非空段落的起点；已经到顶就返回 0。
int previousParagraphOffset(String text, int offset) {
  if (text.isEmpty) return 0;
  var index = offset.clamp(0, text.length);
  // 退到本段开头之前
  if (index > 0) index--;
  while (index > 0 && (text[index] == '\n' || text[index] == ' ')) {
    index--;
  }
  // 再退到上一个非空段的起点
  while (index > 0 && text[index - 1] != '\n') {
    index--;
  }
  return index;
}

/// 阅读视图的分段：空行断段，段内的软换行保留成一行。
///
/// 手写稿的空行经常带空格，所以按「两个以上换行 + 中间空白」切，切完再 trim。
List<String> readerParagraphs(String body) {
  final normalized = body.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  return normalized
      .split(RegExp(r'\n[ \t\u3000]*\n+'))
      .map((paragraph) => paragraph.trim())
      .where((paragraph) => paragraph.isNotEmpty)
      .toList();
}

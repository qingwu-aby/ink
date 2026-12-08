/// 章/卷标题的共用正则与解析入口。
///
/// 大纲导入有两条路径：逐章文本（`outline_parser.dart`）和书级总纲
/// （`book_outline_parser.dart`）。两边此前各写各的正则，改一处容易漏另一处。
/// 语义完全一致的部分收在这里，只保留「确实不同」的差异正则。
library;

import 'text_utils.dart';

/// `第一章 标题` / `第12章：标题`。
final RegExp chapterHeadingPattern = RegExp(
  r'^第\s*([0-9零〇一二两三四五六七八九十百千]{1,6})\s*[章节回]'
  r'(?:[\s　:：、.．\-—]+(.*))?$',
);

/// `第一卷` / `卷二` / `上部` 之类的卷标题行。
final RegExp volumeHeadingPattern = RegExp(
  r'^(?:第\s*[0-9零〇一二两三四五六七八九十百千]{1,6}\s*[卷部篇]'
  r'|卷[一二三四五六七八九十]|上部|中部|下部|上卷|中卷|下卷)',
);

/// 书级总纲里的「卷一：《沉渊暗渡》」式卷标题（冒号可省）。
final RegExp cnVolumeHeadingPattern = RegExp(
  r'^卷\s*([一二三四五六七八九十百零〇\d]+)\s*[：:]',
);

/// 书级总纲里卷表的行首「卷一」「卷二」。
final RegExp cnVolumeTableRowPattern = RegExp(
  r'^卷\s*([一二三四五六七八九十百零〇\d]+)\s',
);

/// 「一境：蕴灵」式的境界小标题。
final RegExp cnRealmHeadingPattern = RegExp(r'^[一二三四五六七八九十]+境\s*[：:]');

/// 只判断「像第 N 卷/章」的行首探针。
final RegExp cnVolumeOrChapterProbePattern = RegExp(
  r'^第[一二三四五六七八九十百零〇\d]+[卷章节]',
);

/// 「序章 / 楔子 / 尾声」等特殊章节标题。
final RegExp specialChapterPattern = RegExp(
  r'^(序章|序言|序|楔子|引子|终章|尾声|后记|番外|外传)'
  r'(?:[\s　:：、.．\-—]+(.*))?$',
);

/// `12. 标题` 式的编号小节（不是章节标题，文件里这两处语义不同所以没合并）。
final RegExp numberedItemPattern = RegExp(r'^([0-9]{1,4})[.、．)）]\s+(.{1,60})$');

/// 章节号文本 → 数字：先按阿拉伯数字，再按中文数字。
int? chapterNumberFromText(String raw) {
  final text = raw.trim();
  if (text.isEmpty) return null;
  return int.tryParse(text) ?? chineseToInt(text);
}

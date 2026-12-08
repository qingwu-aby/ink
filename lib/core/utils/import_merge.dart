/// 导入合并的公共语义。
///
/// 项目里有三条导入链路：章级章纲（outline_import）、书级总纲
/// （book_outline_import）、设定（lore_import）。同一份文档从不同入口
/// 导进来，字段该不该覆盖、名字怎么对齐，必须是同一套规则，否则会出现
/// 「章纲导入只补空、设定导入却覆盖」这类不可预测的差异。
library;

/// 名字归一化：去空白、忽略大小写。
///
/// 用来判断「顾识」「顾 识」「gushi」是否指同一条实体/同一个卷。
String normalizeImportName(String name) =>
    name.toLowerCase().replaceAll(RegExp(r'\s+'), '').trim();

/// 合并单个文本字段。
///
/// - [incoming] 为空：保留现有值，永远不拿空串覆盖已有内容；
/// - [overwrite] 为 true：用导入值覆盖；
/// - 否则只在现有值为空时写入（「只补空」的默认语义）。
String mergeImportText(
  String incoming,
  String current, {
  required bool overwrite,
}) {
  if (incoming.trim().isEmpty) return current;
  if (overwrite) return incoming;
  return current.trim().isEmpty ? incoming : current;
}

/// 合并单个整数字段（<=0 视为「没填」，与文本字段的「空」同义）。
int mergeImportInt(int incoming, int current, {required bool overwrite}) {
  if (incoming <= 0) return current;
  if (overwrite) return incoming;
  return current > 0 ? current : incoming;
}

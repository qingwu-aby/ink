import 'package:markdown/markdown.dart' as md;

/// 把 Markdown 的排版记号抹平成纯文本。
///
/// 正文编辑器是纯文本的：导入 `.md` 时若原样保留 `**加粗**`、`## 标题`、
/// `> 引用`，星号和井号就会当成正文显示。这里不自己写正则，而是用
/// `package:markdown` 真正解析一遍语法树，再把块级/行内节点还原成文字：
///
/// - 标题、引用、强调、删除线、行内代码、链接、图片只留文字；
/// - 代码围栏保留内容、去掉围栏本身；
/// - 分隔线、空白段落丢掉；
/// - 解析器认不出的星号（如 `3*5*2`）本来就是普通文字，原样保留。
abstract final class MarkdownText {
  static final _document = md.Document(extensionSet: md.ExtensionSet.gitHubWeb);

  /// 行内 `__粗__` 统一成 `**粗**`；`_斜_` 两侧必须是空白/标点/汉字，
  /// 免得把 `file_name_x` 这类标识符拆了。
  static const _edge = r'[\s\u3000\u3400-\u4dbf\u4e00-\u9fff，。！？；：、'
      r',.!?;:（）()\[\]{}「」『』“”"‘’·…—]';
  static final _strongUnderscore = RegExp(r'__([^\s_][^_\n]*?)__');
  static final _emUnderscore =
      RegExp('(^|$_edge)' r'_([^\s_][^_\n]*?)_' '(?=\$|$_edge)');
  static final _times = RegExp(r'(\d)\*(\d)');

  /// 预处理：把第三方解析器容易认错的两类写法先规整掉。
  static String _prepare(String text) {
    var out = text.replaceAllMapped(
        _strongUnderscore, (m) => '**${m[1]}**');
    out = out.replaceAllMapped(
        _emUnderscore, (m) => '${m[1]}*${m[2]}*');
    // `3*5*2` 里的星号是乘号，不是强调：转义掉，避免被解析成「斜体 5」。
    for (var i = 0; i < 3; i++) {
      out = out.replaceAllMapped(_times, (m) => '${m[1]}\\*${m[2]}');
    }
    return out;
  }

  /// 输入 Markdown，输出可直接放进正文的纯文本（保留段落换行）。
  static String toPlain(String raw) {
    final text = raw.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    if (text.trim().isEmpty) return '';

    final nodes = _document.parse(_prepare(text));
    final buffer = StringBuffer();
    _writeBlocks(nodes, buffer);

    return buffer
        .toString()
        .replaceAll(RegExp(r'[ \t]+\n'), '\n')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }

  // ───────────────────────────── 块级 ─────────────────────────────

  static void _writeBlocks(List<md.Node> nodes, StringBuffer out) {
    for (final node in nodes) {
      if (node is! md.Element) {
        _writeInlineText(node, out);
        continue;
      }
      switch (node.tag) {
        case 'h1' || 'h2' || 'h3' || 'h4' || 'h5' || 'h6':
          _writeInline(node.children ?? const [], out);
          out.write('\n\n');
        case 'p':
          _writeInline(node.children ?? const [], out);
          out.write('\n\n');
        case 'blockquote':
          _writeBlocks(node.children ?? const [], out);
        case 'ul' || 'ol':
          for (final li in node.children ?? const <md.Node>[]) {
            if (li is! md.Element) continue;
            out.write('- ');
            _writeInline(li.children ?? const [], out);
            out.write('\n');
          }
          out.write('\n');
        case 'pre':
          final code = node.textContent;
          out.write(code.replaceFirst(RegExp(r'\n$'), ''));
          out.write('\n\n');
        case 'table':
          _writeTable(node, out);
        case 'hr':
          out.write('\n');
        default:
          _writeBlocks(node.children ?? const [], out);
      }
    }
  }

  static void _writeTable(md.Element table, StringBuffer out) {
    final rows = <List<String>>[];
    void collect(md.Node node) {
      if (node is! md.Element) return;
      if (node.tag == 'tr') {
        rows.add([
          for (final cell in node.children ?? const <md.Node>[])
            cell is md.Element ? cell.textContent.trim() : '',
        ]);
        return;
      }
      for (final child in node.children ?? const <md.Node>[]) {
        collect(child);
      }
    }

    collect(table);
    for (final row in rows) {
      if (row.every((cell) => cell.isEmpty)) continue;
      out.write(row.join(' | '));
      out.write('\n');
    }
    out.write('\n');
  }

  // ───────────────────────────── 行内 ─────────────────────────────

  static void _writeInline(List<md.Node> nodes, StringBuffer out) {
    for (final node in nodes) {
      _writeInlineText(node, out);
    }
  }

  static void _writeInlineText(md.Node node, StringBuffer out) {
    if (node is md.Text) {
      out.write(node.text);
      return;
    }
    if (node is! md.Element) return;
    switch (node.tag) {
      case 'img':
        out.write(node.attributes['alt'] ?? '');
      case 'br':
        out.write('\n');
      case 'code':
        out.write(node.textContent);
      case 'a' || 'em' || 'strong' || 'del' || 'u':
        _writeInline(node.children ?? const [], out);
      default:
        _writeInline(node.children ?? const [], out);
    }
  }
}

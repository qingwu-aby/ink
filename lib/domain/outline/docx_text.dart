import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

/// 从 `.docx` 里抽出正文，尽量保留段落与大纲层级。
///
/// Word 文档就是一个 zip：`word/document.xml` 里是正文，
/// `w:p` 是段落、`w:tbl` 是表格、`w:t` 是文字。这里把它翻成
/// 和 Markdown 相近的纯文本（标题补 `#`、表格补 `|`），
/// 这样 [OutlineParser] / [ChapterSplitter] 的既有规则就能直接吃。
abstract final class DocxText {
  /// zip 头（`PK\x03\x04`），用来判断能不能当 docx 拆。
  static bool looksLikeDocx(Uint8List bytes) =>
      bytes.length > 4 && bytes[0] == 0x50 && bytes[1] == 0x4B;

  /// 抽出正文；不是 docx / 缺 `document.xml` 时返回 null。
  static String? extract(Uint8List bytes) {
    final archive = _open(bytes);
    if (archive == null) return null;
    final entry = archive.findFile('word/document.xml') ??
        archive.files.cast<ArchiveFile?>().firstWhere(
              (f) => f != null && f.name.replaceAll('\\', '/').endsWith('word/document.xml'),
              orElse: () => null,
            );
    if (entry == null) return null;

    final XmlDocument doc;
    try {
      doc = XmlDocument.parse(_decode(entry.content));
    } on XmlException {
      return null;
    }

    final body = _firstWhere(doc.rootElement.descendantElements, (e) => e.name.local == 'body');
    if (body == null) return null;

    final out = StringBuffer();
    _walk(body, out);
    final text = out.toString().trim();
    return text.isEmpty ? null : text;
  }

  static Archive? _open(Uint8List bytes) {
    try {
      return ZipDecoder().decodeBytes(bytes, verify: false);
    } catch (_) {
      return null;
    }
  }

  static String _decode(Uint8List bytes) {
    var text = utf8.decode(bytes, allowMalformed: true);
    if (text.isNotEmpty && text.codeUnitAt(0) == 0xFEFF) text = text.substring(1);
    return text;
  }

  static void _walk(XmlElement parent, StringBuffer out) {
    for (final child in parent.childElements) {
      switch (child.name.local) {
        case 'p':
          _writeParagraph(child, out);
        case 'tbl':
          _writeTable(child, out);
        case 'sdt':
          // 内容控件（目录、引用块）里面还是段落/表格
          _walk(child, out);
      }
    }
  }

  static void _writeParagraph(XmlElement p, StringBuffer out) {
    final text = _inlineText(p).replaceAll(RegExp(r'[ \t\u3000]+'), ' ').trim();
    if (text.isEmpty) {
      if (out.isNotEmpty) out.write('\n');
      return;
    }
    final level = _headingLevel(p);
    if (level > 0) out.write('${'#' * level} $text\n');
    out.write('$text\n');
  }

  static void _writeTable(XmlElement tbl, StringBuffer out) {
    final rows = <String>[];
    for (final tr in tbl.childElements.where((e) => e.name.local == 'tr')) {
      final cells = <String>[];
      for (final tc in tr.childElements.where((e) => e.name.local == 'tc')) {
        final parts = <String>[];
        for (final p in tc.childElements.where((e) => e.name.local == 'p')) {
          final text = _inlineText(p).replaceAll(RegExp(r'\s+'), ' ').trim();
          if (text.isNotEmpty) parts.add(text);
        }
        cells.add(parts.join(' '));
      }
      if (cells.isEmpty || cells.every((c) => c.isEmpty)) continue;
      rows.add('| ${cells.join(' | ')} |');
    }
    if (rows.isEmpty) return;
    out.write('\n');
    for (final row in rows) {
      out.write('$row\n');
    }
    out.write('\n');
  }

  /// 段落里的可见文字：`w:t` 取文本，`w:tab` 当制表符，`w:br` 当换行。
  static String _inlineText(XmlElement p) {
    final buffer = StringBuffer();
    void visit(XmlElement element) {
      for (final node in element.children) {
        if (node is XmlElement) {
          switch (node.name.local) {
            case 't':
              buffer.write(node.innerText);
            case 'tab':
              buffer.write('\t');
            case 'br' || 'cr':
              buffer.write('\n');
            case 'pPr' || 'rPr' || 'sectPr':
              break;
            default:
              visit(node);
          }
        } else if (node is XmlText) {
          // 段落直属的文字节点很少见（`w:t` 之外），保守地忽略
        }
      }
    }

    visit(p);
    return buffer.toString();
  }

  /// 标题级别：1-6，非标题返回 0。认 `Heading1` / `标题 1` / `1` 与 `w:outlineLvl`。
  static int _headingLevel(XmlElement p) {
    final pPr = p.childElements.where((e) => e.name.local == 'pPr').firstOrNull;
    if (pPr == null) return 0;

    final style = pPr.childElements.where((e) => e.name.local == 'pStyle').firstOrNull;
    final styleId = style == null ? null : _attr(style, 'val');
    if (styleId != null) {
      final match = RegExp(r'(?:heading|标题|h)[\s_-]*([1-6])', caseSensitive: false)
          .firstMatch(styleId);
      if (match != null) return int.parse(match.group(1)!);
      final digits = RegExp(r'^([1-6])$').firstMatch(styleId.trim());
      if (digits != null) return int.parse(digits.group(1)!);
    }

    final outline = pPr.childElements.where((e) => e.name.local == 'outlineLvl').firstOrNull;
    final raw = outline == null ? null : _attr(outline, 'val');
    final level = raw == null ? null : int.tryParse(raw);
    if (level != null && level >= 0 && level <= 5) return level + 1;
    return 0;
  }

  static String? _attr(XmlElement element, String name) {
    for (final attribute in element.attributes) {
      if (attribute.name.local == name) return attribute.value;
    }
    return null;
  }

  static XmlElement? _firstWhere(
    Iterable<XmlElement> elements,
    bool Function(XmlElement) test,
  ) {
    for (final element in elements) {
      if (test(element)) return element;
    }
    return null;
  }
}

extension on XmlElement {
  Iterable<XmlElement> get descendantElements =>
      descendants.whereType<XmlElement>();
}

extension<T> on Iterable<T> {
  T? get firstOrNull {
    final iterator = this.iterator;
    return iterator.moveNext() ? iterator.current : null;
  }
}

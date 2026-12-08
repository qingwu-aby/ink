import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../../data/db/app_database.dart';
import 'export_service.dart';

/// 生成最小但合法的 Word 文档（OOXML `.docx`）。
///
/// `.docx` 本质是一个 zip 包，Word 只认包里的几份 XML：`[Content_Types].xml`
/// 声明各部件类型，`_rels/.rels` 指向主文档，`word/document.xml` 是正文，
/// `word/styles.xml` 定义标题/正文样式。这里不引第三方 docx 库，是为了把
/// 中文排版的每个落点（首行缩进 2 字符、1.5 倍行距、eastAsia 字体）写清楚，
/// 也避免为了几百行 XML 去背一个生成器的行为差异。
class DocxWriter {
  DocxWriter._();

  /// 一本书 → 一个 `.docx` 的字节。
  ///
  /// 结构：扉页 → 目录页 → 每章（分页起新页，标题 Heading 1，正文 Body Text）。
  static Uint8List build({
    required Project project,
    required List<Chapter> chapters,
  }) {
    final archive = Archive();
    void addXml(String name, String content) {
      // 全部是文本部件，统一 UTF-8（XML 头里也声明了 UTF-8）。
      archive.add(ArchiveFile.bytes(name, utf8.encode(content)));
    }

    addXml('[Content_Types].xml', _contentTypes);
    addXml('_rels/.rels', _rootRels);
    addXml('word/document.xml', _document(project, chapters));
    addXml('word/styles.xml', _styles);
    // document.xml 是随手写的（没有图片/超链接），这份 rels 只是占位说明关系，
    // 但按惯例保留，部分校验器会去读它。
    addXml('word/_rels/document.xml.rels', _documentRels);
    return ZipEncoder().encodeBytes(archive);
  }

  // ───────────────────────────── 部件清单 ─────────────────────────────

  /// 内容类型声明：Word 打开文件时先读它，缺一个部件类型就报“无法打开”。
  static const String _contentTypes =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
      '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
      '<Default Extension="xml" ContentType="application/xml"/>'
      '<Override PartName="/word/document.xml" '
      'ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
      '<Override PartName="/word/styles.xml" '
      'ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>'
      '</Types>';

  static const String _rootRels =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1" '
      'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" '
      'Target="word/document.xml"/>'
      '</Relationships>';

  static const String _documentRels =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1" '
      'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" '
      'Target="styles.xml"/>'
      '</Relationships>';

  /// 样式表：Word 里“正文”“标题 1”“标题 2”“引文”的观感都在这儿定义。
  ///
  /// 关键两处：
  /// - BodyText 用 `w:firstLineChars="200"` 而不是按磅值硬编，Word 会按当前
  ///   字号折算成“2 个字符”，中西文混排时缩进才稳定；同时给 `w:firstLine`
  ///   作兜底（部分阅读器只认磅值，480 缇 ≈ 2 个 12 磅字）。
  /// - 行距用 `w:line="360" w:lineRule="auto"`（240 缇 = 单倍，360 = 1.5 倍），
  ///   与屏幕写作时的 1.5 倍观感一致。
  static const String _styles =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
      '<w:docDefaults>'
      '<w:rPrDefault><w:rPr>'
      '<w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" '
      'w:eastAsia="宋体" w:cs="Times New Roman"/>'
      '<w:sz w:val="24"/><w:szCs w:val="24"/>'
      '<w:lang w:val="en-US" w:eastAsia="zh-CN"/>'
      '</w:rPr></w:rPrDefault>'
      '<w:pPrDefault><w:pPr>'
      '<w:spacing w:line="360" w:lineRule="auto"/>'
      '</w:pPr></w:pPrDefault>'
      '</w:docDefaults>'
      '<w:style w:type="paragraph" w:default="1" w:styleId="Normal">'
      '<w:name w:val="Normal"/><w:qFormat/>'
      '</w:style>'
      '<w:style w:type="paragraph" w:styleId="BodyText">'
      '<w:name w:val="Body Text"/><w:basedOn w:val="Normal"/>'
      '<w:next w:val="BodyText"/><w:qFormat/>'
      '<w:pPr>'
      '<w:spacing w:before="0" w:after="0" w:line="360" w:lineRule="auto"/>'
      '<w:ind w:firstLine="480" w:firstLineChars="200"/>'
      '<w:jc w:val="both"/>'
      '</w:pPr>'
      '</w:style>'
      '<w:style w:type="paragraph" w:styleId="Heading1">'
      '<w:name w:val="heading 1"/><w:basedOn w:val="Normal"/>'
      '<w:next w:val="BodyText"/><w:qFormat/>'
      '<w:pPr>'
      '<w:keepNext/>'
      '<w:spacing w:before="480" w:after="360" w:line="240" w:lineRule="auto"/>'
      '<w:jc w:val="center"/>'
      '<w:outlineLvl w:val="0"/>'
      '</w:pPr>'
      '<w:rPr>'
      '<w:rFonts w:eastAsia="黑体"/>'
      '<w:b/><w:sz w:val="32"/><w:szCs w:val="32"/>'
      '</w:rPr>'
      '</w:style>'
      '<w:style w:type="paragraph" w:styleId="Heading2">'
      '<w:name w:val="heading 2"/><w:basedOn w:val="Normal"/>'
      '<w:next w:val="BodyText"/><w:qFormat/>'
      '<w:pPr>'
      '<w:keepNext/>'
      '<w:spacing w:before="240" w:after="120" w:line="240" w:lineRule="auto"/>'
      '<w:outlineLvl w:val="1"/>'
      '</w:pPr>'
      '<w:rPr>'
      '<w:rFonts w:eastAsia="黑体"/>'
      '<w:b/><w:sz w:val="28"/><w:szCs w:val="28"/>'
      '</w:rPr>'
      '</w:style>'
      '<w:style w:type="paragraph" w:styleId="Title">'
      '<w:name w:val="Title"/><w:basedOn w:val="Normal"/>'
      '<w:next w:val="Subtitle"/><w:qFormat/>'
      '<w:pPr>'
      '<w:spacing w:before="2400" w:after="240" w:line="240" w:lineRule="auto"/>'
      '<w:jc w:val="center"/>'
      '</w:pPr>'
      '<w:rPr>'
      '<w:rFonts w:eastAsia="黑体"/>'
      '<w:b/><w:sz w:val="52"/><w:szCs w:val="52"/>'
      '</w:rPr>'
      '</w:style>'
      '<w:style w:type="paragraph" w:styleId="Subtitle">'
      '<w:name w:val="Subtitle"/><w:basedOn w:val="Normal"/>'
      '<w:next w:val="BodyText"/><w:qFormat/>'
      '<w:pPr>'
      '<w:spacing w:before="0" w:after="120" w:line="300" w:lineRule="auto"/>'
      '<w:jc w:val="center"/>'
      '</w:pPr>'
      '<w:rPr>'
      '<w:rFonts w:eastAsia="楷体"/>'
      '<w:color w:val="595959"/><w:sz w:val="28"/><w:szCs w:val="28"/>'
      '</w:rPr>'
      '</w:style>'
      '<w:style w:type="paragraph" w:styleId="Quote">'
      '<w:name w:val="Quote"/><w:basedOn w:val="Normal"/>'
      '<w:next w:val="BodyText"/><w:qFormat/>'
      '<w:pPr>'
      '<w:spacing w:before="120" w:after="120" w:line="360" w:lineRule="auto"/>'
      '<w:ind w:left="720" w:right="720"/>'
      '<w:jc w:val="both"/>'
      '</w:pPr>'
      '<w:rPr>'
      '<w:rFonts w:eastAsia="楷体"/>'
      '<w:color w:val="404040"/><w:sz w:val="22"/><w:szCs w:val="22"/>'
      '</w:rPr>'
      '</w:style>'
      '</w:styles>';

  // ───────────────────────────── 正文 ─────────────────────────────

  static String _document(Project project, List<Chapter> chapters) {
    final body = StringBuffer();
    _writeCover(body, project, chapters);
    body.write(_pageBreak);
    _writeToc(body, chapters);
    if (chapters.isEmpty) {
      // 一本书都没有章节时也给一个占位章，避免导出一个只有扉页的空文档。
      body
        ..write(_pageBreak)
        ..write(_heading('正文'))
        ..write(_bodyParagraph(ExportService.emptyChapterText));
    } else {
      for (final chapter in chapters) {
        final paragraphs = ExportService.plainParagraphs(chapter.body);
        body
          ..write(_pageBreak)
          // 标题统一走 ExportService.chapterHeading，与 TXT/Markdown 导出保持
          // 同一套“第 N 章 / 楔子 / 番外”命名，避免两条导出路径标题不一致。
          ..write(_heading(ExportService.chapterHeading(chapter)));
        if (paragraphs.isEmpty) {
          body.write(_bodyParagraph(ExportService.emptyChapterText));
          continue;
        }
        for (final paragraph in paragraphs) {
          body.write(_bodyParagraph(paragraph));
        }
      }
    }
    body.write(_sectionProperties);
    return '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" '
        'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
        '<w:body>$body</w:body>'
        '</w:document>';
  }

  /// 扉页：书名、类型、字数、简介。
  static void _writeCover(
    StringBuffer body,
    Project project,
    List<Chapter> chapters,
  ) {
    body.write(_paragraph(_runs(project.title), style: 'Title'));
    final meta = <String>[
      if (project.genre.trim().isNotEmpty) '类型：${project.genre.trim()}',
      '共 ${chapters.length} 章 · ${_totalWords(chapters)} 字',
    ];
    body.write(_paragraph(_runs(meta.join('　·　')), style: 'Subtitle'));
    final synopsis = ExportService.plainParagraphs(project.synopsis);
    if (synopsis.isEmpty) {
      return;
    }
    body.write(_paragraph(_runs('简介'), style: 'Subtitle'));
    for (final paragraph in synopsis) {
      body.write(_paragraph(_runs(paragraph), style: 'Quote'));
    }
  }

  /// 目录页。
  ///
  /// Word 的目录是一个“域”（field）：`begin → instrText → separate → 结果 → end`。
  /// 这里把静态章节名直接写进“结果”里，所以即使不更新域，打开也能读到目录；
  /// 用户按 F9 更新时 Word 会按 Heading 1/2 重排并补上页码。
  static void _writeToc(StringBuffer body, List<Chapter> chapters) {
    body.write(_tocHeading);
    body.write(_tocFieldBegin);
    if (chapters.isEmpty) {
      body.write(_paragraph(_runs('（暂无章节）')));
    } else {
      for (final chapter in chapters) {
        body.write(_tocEntry(ExportService.chapterHeading(chapter)));
      }
    }
    body.write(_tocFieldEnd);
  }

  // ───────────────────────────── XML 片段 ─────────────────────────────

  static const String _pageBreak =
      '<w:p><w:r><w:br w:type="page"/></w:r></w:p>';

  static const String _tocHeading = '<w:p><w:pPr>'
      '<w:spacing w:before="240" w:after="360"/>'
      '<w:jc w:val="center"/>'
      '</w:pPr>'
      '<w:r><w:rPr><w:rFonts w:eastAsia="黑体"/><w:b/>'
      '<w:sz w:val="32"/><w:szCs w:val="32"/></w:rPr>'
      '<w:t>目录</w:t></w:r></w:p>';

  /// 域代码里是**字面**反斜杠开关，所以用 raw string；`\u` 不能被当成转义。
  static const String _tocFieldBegin = '<w:p>'
      '<w:r><w:fldChar w:fldCharType="begin"/></w:r>'
      r'<w:r><w:instrText xml:space="preserve"> TOC \o "1-2" \h \z \u </w:instrText></w:r>'
      '<w:r><w:fldChar w:fldCharType="separate"/></w:r>'
      '</w:p>';

  static const String _tocFieldEnd =
      '<w:p><w:r><w:fldChar w:fldCharType="end"/></w:r></w:p>';

  /// A4 纵向、四边 2.54cm；`w:sectPr` 必须是 body 的最后一个子元素。
  static const String _sectionProperties = '<w:sectPr>'
      '<w:pgSz w:w="11906" w:h="16838"/>'
      '<w:pgMar w:top="1440" w:right="1440" w:bottom="1440" w:left="1440" '
      'w:header="851" w:footer="992" w:gutter="0"/>'
      '<w:cols w:space="425"/>'
      '</w:sectPr>';

  static String _heading(String title) =>
      _paragraph(_runs(title), style: 'Heading1');

  static String _bodyParagraph(String text) =>
      _paragraph(_runs(text), style: 'BodyText');

  static String _tocEntry(String title) => _paragraph(
        _runs(title),
        pPr:
            '<w:spacing w:before="0" w:after="80" w:line="360" w:lineRule="auto"/>',
      );

  /// `<w:p>` 包一层 pPr + 若干 run。
  static String _paragraph(String runs, {String? style, String? pPr}) {
    final props = StringBuffer();
    if (style != null) {
      props.write('<w:pStyle w:val="$style"/>');
    }
    if (pPr != null) {
      props.write(pPr);
    }
    final pPrXml = props.isEmpty ? '' : '<w:pPr>$props</w:pPr>';
    return '<w:p>$pPrXml$runs</w:p>';
  }

  /// 一个 run；段内换行（用户只敲了一次回车）在 Word 里应表现为软换行 `w:br`，
  /// 而不是拆成新段落（拆了会多出首行缩进）。
  static String _runs(String text) {
    final buffer = StringBuffer('<w:r>');
    final lines = text.split('\n');
    for (var i = 0; i < lines.length; i++) {
      if (i > 0) {
        buffer.write('<w:br/>');
      }
      final line = lines[i];
      if (line.isEmpty) {
        continue;
      }
      // xml:space="preserve"：否则 Word 会吃掉行首/行尾空格。
      buffer.write(
          '<w:t xml:space="preserve">${ExportService.escapeXml(line)}</w:t>');
    }
    buffer.write('</w:r>');
    return buffer.toString();
  }

  static int _totalWords(List<Chapter> chapters) {
    var total = 0;
    for (final chapter in chapters) {
      total += chapter.wordCount;
    }
    return total;
  }
}

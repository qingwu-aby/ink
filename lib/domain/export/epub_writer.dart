import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../../data/db/app_database.dart';
import 'export_service.dart';

/// 生成 EPUB 3 电子书。
///
/// EPUB 本质上是一个 zip 包 + 一组约定好的 XML 文件。这里用 archive 打包、
/// 手写 XML/XHTML，而不是引电子书库，原因有二：
/// 1. 规范里几条硬要求（mimetype 必须是 zip 第一个条目且不压缩、OPF 的
///    manifest 与 spine 必须一一对应）需要显式落在代码里，方便注释和排查；
/// 2. 中文排版只需要一份 style.css，自己写比适配生成器的默认样式省事。
class EpubWriter {
  EpubWriter._();

  /// EPUB 规范要求的 mimetype 值：既是 zip 第一个条目的内容，也是阅读器识别
  /// 格式的依据。
  static const String mimetype = 'application/epub+zip';

  /// 一本书 → 一个 `.epub` 的字节。
  static Uint8List build({
    required Project project,
    required List<Chapter> chapters,
  }) {
    final uuid = _urnUuid(project.title);
    final modified = _modifiedStamp();
    final entries = <_ChapterEntry>[
      for (final chapter in chapters)
        _ChapterEntry(
          // 与 TXT/Markdown/DOCX 共用同一套章节标题规则（第 N 章 / 楔子 / 番外）。
          title: ExportService.chapterHeading(chapter),
          paragraphs: ExportService.plainParagraphs(chapter.body),
        ),
    ];
    if (entries.isEmpty) {
      // 没有任何章节时也至少给一章占位，否则 spine 为空，部分阅读器会白屏。
      entries.add(const _ChapterEntry(title: '正文', paragraphs: <String>[]));
    }

    final archive = Archive();
    void addText(String name, String content) {
      archive.add(ArchiveFile.bytes(name, utf8.encode(content)));
    }

    // 规范要求：mimetype 必须是 zip 的第一个条目，且必须“存储”（store）而不是
    // deflate 压缩。阅读器要在不完整解包的情况下按偏移量直接读这段字节来判断
    // 是不是 EPUB；一旦压缩，'application/epub+zip' 字样在字节流里就找不到了，
    // 很多阅读器会直接拒绝打开。archive 的 noCompress 会把压缩方法写成 0，
    // 并且压缩包里的头部顺序也保持“先加入先写出”。
    final mimetypeBytes = utf8.encode(mimetype);
    archive.add(ArchiveFile.noCompress(
        'mimetype', mimetypeBytes.length, mimetypeBytes));

    addText('META-INF/container.xml', _container);
    addText(
      'OEBPS/content.opf',
      _opf(project: project, uuid: uuid, modified: modified, entries: entries),
    );
    addText('OEBPS/nav.xhtml', _nav(project.title, entries));
    addText('OEBPS/toc.ncx', _ncx(project.title, uuid, entries));
    addText('OEBPS/style.css', _styleCss);
    addText('OEBPS/cover.xhtml', _cover(project, chapters));
    for (var i = 0; i < entries.length; i++) {
      addText('OEBPS/${_chapterFileName(i)}', _chapterXhtml(entries[i]));
    }
    return ZipEncoder().encodeBytes(archive);
  }

  // ───────────────────────────── 静态部件 ─────────────────────────────

  /// container.xml：告诉阅读器“OPF 清单在哪儿”，路径是相对 zip 根的完整路径。
  static const String _container = '<?xml version="1.0" encoding="UTF-8"?>'
      '<container version="1.0" xmlns="urn:oasis:names:tc:opendocument:xmlns:container">'
      '<rootfiles>'
      '<rootfile full-path="OEBPS/content.opf" '
      'media-type="application/oebps-package+xml"/>'
      '</rootfiles>'
      '</container>';

  /// 正文样式：行高 1.6、段落首行缩进 2em（中文出版排版惯例），标题居中。
  /// 字体按“宋体/思源宋体优先，最后落到系统 serif”排，不嵌字体以控制体积。
  static const String _styleCss = 'html { font-size: 100%; }\n'
      'body {\n'
      "  font-family: 'Source Han Serif SC', 'Noto Serif CJK SC', 'Songti SC', 'SimSun', serif;\n"
      '  line-height: 1.6;\n'
      '  color: #222;\n'
      '  margin: 0 5%;\n'
      '}\n'
      'h1, h2 { text-align: center; font-weight: bold; }\n'
      'h1 { font-size: 1.6em; margin: 1.4em 0 1.2em; }\n'
      'h2 { font-size: 1.2em; margin: 1.2em 0 0.8em; }\n'
      'p { margin: 0; text-indent: 2em; text-align: justify; }\n'
      'p.empty { text-indent: 0; text-align: center; color: #777; }\n'
      'p.synopsis { text-indent: 0; }\n'
      '.book-title { font-size: 2.2em; margin: 30% 0 0.6em; }\n'
      '.book-meta { text-indent: 0; text-align: center; color: #666; }\n'
      '.synopsis-title { margin-top: 2em; }\n'
      'nav ol { list-style: none; padding-left: 0; }\n'
      'nav li { margin: 0.4em 0; }\n';

  // ───────────────────────────── OPF / NCX / nav ─────────────────────────────

  /// EPUB3 的包文档（package document）：metadata + manifest + spine。
  /// manifest 里每个 id 都必须在 spine 或 nav 中被引用，反之 spine 的 idref
  /// 也必须存在于 manifest，否则校验器（epubcheck）会报错。
  static String _opf({
    required Project project,
    required String uuid,
    required String modified,
    required List<_ChapterEntry> entries,
  }) {
    final manifest = StringBuffer()
      // properties="nav" 标记导航文档，EPUB3 必须恰好有一份。
      ..write('<item id="nav" href="nav.xhtml" '
          'media-type="application/xhtml+xml" properties="nav"/>')
      // 兼容 EPUB2 阅读器的 NCX 目录，EPUB3 里不是必需，但留给老设备。
      ..write(
          '<item id="ncx" href="toc.ncx" media-type="application/x-dtbncx+xml"/>')
      ..write('<item id="style" href="style.css" media-type="text/css"/>')
      ..write(
          '<item id="cover" href="cover.xhtml" media-type="application/xhtml+xml"/>');
    final spine = StringBuffer('<itemref idref="cover"/>');
    for (var i = 0; i < entries.length; i++) {
      final id = _chapterId(i);
      manifest.write('<item id="$id" href="${_chapterFileName(i)}" '
          'media-type="application/xhtml+xml"/>');
      spine.write('<itemref idref="$id"/>');
    }
    final metadata = StringBuffer()
      ..write('<dc:identifier id="pub-id">$uuid</dc:identifier>')
      ..write('<dc:title>${ExportService.escapeXml(project.title)}</dc:title>')
      // Project 里没有作者字段，先用产品名占位，避免 dc:creator 为空触发校验警告；
      // 后续如加作者字段，这里换掉即可。
      ..write('<dc:creator>可道</dc:creator>')
      ..write('<dc:language>zh-CN</dc:language>')
      ..write('<dc:publisher>可道 Kedao</dc:publisher>');
    if (project.synopsis.trim().isNotEmpty) {
      metadata.write(
        '<dc:description>${ExportService.escapeXml(project.synopsis)}</dc:description>',
      );
    }
    // EPUB3 要求 metadata 里必须有 dcterms:modified（UTC，秒级）。
    metadata.write('<meta property="dcterms:modified">$modified</meta>');

    return '<?xml version="1.0" encoding="UTF-8"?>'
        '<package xmlns="http://www.idpf.org/2007/opf" version="3.0" '
        'unique-identifier="pub-id" xml:lang="zh-CN">'
        '<metadata xmlns:dc="http://purl.org/dc/elements/1.1/">$metadata</metadata>'
        '<manifest>$manifest</manifest>'
        '<spine toc="ncx">$spine</spine>'
        '</package>';
  }

  /// EPUB3 导航文档：`epub:type="toc"` 的 nav 是阅读器“目录”按钮读取的入口。
  static String _nav(String bookTitle, List<_ChapterEntry> entries) {
    final items = StringBuffer();
    for (var i = 0; i < entries.length; i++) {
      items.write('<li><a href="${_chapterFileName(i)}">'
          '${ExportService.escapeXml(entries[i].title)}</a></li>');
    }
    return _xhtml(
      title: '目录 - $bookTitle',
      body: '<nav epub:type="toc" id="toc"><h1>目录</h1><ol>$items</ol></nav>',
    );
  }

  /// EPUB2 时代的 NCX 目录，给不支持 nav.xhtml 的老阅读器兜底。
  static String _ncx(
    String bookTitle,
    String uuid,
    List<_ChapterEntry> entries,
  ) {
    final points = StringBuffer();
    for (var i = 0; i < entries.length; i++) {
      points.write(
        '<navPoint id="navPoint-${i + 1}" playOrder="${i + 1}">'
        '<navLabel><text>${ExportService.escapeXml(entries[i].title)}</text></navLabel>'
        '<content src="${_chapterFileName(i)}"/>'
        '</navPoint>',
      );
    }
    return '<?xml version="1.0" encoding="UTF-8"?>'
        '<!DOCTYPE ncx PUBLIC "-//NISO//DTD ncx 2005-1//EN" '
        '"http://www.daisy.org/z3986/2005/ncx-2005-1.dtd">'
        '<ncx xmlns="http://www.daisy.org/z3986/2005/ncx/" version="2005-1" '
        'xml:lang="zh-CN">'
        '<head>'
        '<meta name="dtb:uid" content="$uuid"/>'
        '<meta name="dtb:depth" content="1"/>'
        '<meta name="dtb:totalPageCount" content="0"/>'
        '<meta name="dtb:maxPageNumber" content="0"/>'
        '</head>'
        '<docTitle><text>${ExportService.escapeXml(bookTitle)}</text></docTitle>'
        '<navMap>$points</navMap>'
        '</ncx>';
  }

  // ───────────────────────────── 页面 ─────────────────────────────

  /// 扉页 + 简介页：阅读器首屏通常就是 cover.xhtml，顺带把 css cover 属性
  /// 需要的语义写在 `epub:type="cover"` 上。
  static String _cover(Project project, List<Chapter> chapters) {
    final meta = StringBuffer();
    final genre = project.genre.trim();
    if (genre.isNotEmpty) {
      meta.write('类型：${ExportService.escapeXml(genre)}　·　');
    }
    var totalWords = 0;
    for (final chapter in chapters) {
      totalWords += chapter.wordCount;
    }
    meta.write('共 ${chapters.length} 章 · $totalWords 字');

    final body = StringBuffer()
      ..write('<section epub:type="cover">')
      ..write(
          '<h1 class="book-title">${ExportService.escapeXml(project.title)}</h1>')
      ..write('<p class="book-meta">$meta</p>');
    final synopsis = ExportService.plainParagraphs(project.synopsis);
    if (synopsis.isNotEmpty) {
      body.write('<h2 class="synopsis-title">简介</h2>');
      for (final paragraph in synopsis) {
        body.write('<p class="synopsis">${_inline(paragraph)}</p>');
      }
    }
    body.write('</section>');
    return _xhtml(title: project.title, body: body.toString());
  }

  static String _chapterXhtml(_ChapterEntry entry) {
    final body = StringBuffer()
      ..write('<section epub:type="chapter">')
      ..write('<h1>${ExportService.escapeXml(entry.title)}</h1>');
    if (entry.paragraphs.isEmpty) {
      body.write(
        '<p class="empty">${ExportService.escapeXml(ExportService.emptyChapterText)}</p>',
      );
    } else {
      for (final paragraph in entry.paragraphs) {
        body.write('<p>${_inline(paragraph)}</p>');
      }
    }
    body.write('</section>');
    return _xhtml(title: entry.title, body: body.toString());
  }

  /// 段内文本 → XHTML 片段：单个换行转 `<br/>`（与 DOCX 里的 `w:br` 对应，
  /// 表达“软换行”而不是新段落），其余字符按 XML 规则转义。
  static String _inline(String text) =>
      text.split('\n').map(ExportService.escapeXml).join('<br/>');

  /// XHTML5 骨架。`xmlns:epub` 是 `epub:type` 属性的命名空间，缺了 XHTML
  /// 就不再是合法 XML。
  static String _xhtml({required String title, required String body}) =>
      '<?xml version="1.0" encoding="UTF-8"?>'
      '<!DOCTYPE html>'
      '<html xmlns="http://www.w3.org/1999/xhtml" '
      'xmlns:epub="http://www.idpf.org/2007/ops" xml:lang="zh-CN" lang="zh-CN">'
      '<head>'
      '<meta charset="utf-8"/>'
      '<title>${ExportService.escapeXml(title)}</title>'
      '<link rel="stylesheet" type="text/css" href="style.css"/>'
      '</head>'
      '<body>$body</body>'
      '</html>';

  // ───────────────────────────── 工具 ─────────────────────────────

  static String _chapterId(int index) => 'chapter-${_padded(index)}';

  static String _chapterFileName(int index) => '${_chapterId(index)}.xhtml';

  static String _padded(int index) => (index + 1).toString().padLeft(3, '0');

  /// `urn:uuid` 形式的标识符。这里不引 uuid 包，用 FNV-1a 32 位哈希从书名派生
  /// 一个稳定值：同一本书每次导出得到同一个 id（阅读器据此识别“同一本书的
  /// 新版本”），且无需额外依赖。它不保证全局唯一，但对本地导出足够。
  static String _urnUuid(String seed) {
    final first = _fnv1a(seed);
    final second = _fnv1a('$seed#2');
    return 'urn:uuid:${_hex(first, 8)}-${_hex(first >> 16, 4)}-'
        '${_hex(second, 4)}-${_hex(second >> 16, 4)}-'
        '${_hex(second, 4)}${_hex(first, 8)}';
  }

  static int _fnv1a(String text) {
    var hash = 0x811C9DC5;
    for (final codeUnit in text.codeUnits) {
      hash ^= codeUnit;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return hash;
  }

  static String _hex(int value, int width) =>
      value.toRadixString(16).padLeft(width, '0');

  /// dcterms:modified 必须是 UTC 时间，形如 `2026-12-08T02:30:00Z`（不带毫秒）。
  static String _modifiedStamp() {
    final now = DateTime.now().toUtc().toIso8601String();
    return '${now.split('.').first}Z';
  }
}

/// 一章的排版输入：已经算好的标题与切好的段落。
class _ChapterEntry {
  const _ChapterEntry({required this.title, required this.paragraphs});

  final String title;
  final List<String> paragraphs;
}

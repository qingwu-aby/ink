import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kedao/data/db/app_database.dart';
import 'package:kedao/domain/export/docx_writer.dart';
import 'package:kedao/domain/export/epub_writer.dart';
import 'package:kedao/domain/export/export_service.dart';
import 'package:xml/xml.dart';

// 这一组测试刻意不初始化 Flutter binding：DOCX/EPUB 的生成就是纯字节计算，
// 用 flutter_test 的 test/expect 跑就够，能证明“不依赖界面也能导出”。
void main() {
  group('DocxWriter', () {
    test('生成合法 OOXML 包且包含扉页、目录与章节正文', () {
      final bytes = DocxWriter.build(
        project: _project(),
        chapters: [
          _chapter(id: 1, index: 1, title: '洛水夜雨'),
          _chapter(id: 2, index: 2, title: '听雨', body: '第二场雨。'),
        ],
      );
      final archive = _unzip(bytes);
      expect(
        _names(archive),
        containsAll(<String>[
          '[Content_Types].xml',
          '_rels/.rels',
          'word/document.xml',
          'word/styles.xml',
          'word/_rels/document.xml.rels',
        ]),
      );
      // 每个 XML 部件都必须是良构 XML，否则 Word 打开时会判“文件已损坏”。
      for (final part in <String>[
        '[Content_Types].xml',
        '_rels/.rels',
        'word/document.xml',
        'word/styles.xml',
        'word/_rels/document.xml.rels',
      ]) {
        expect(
            () => XmlDocument.parse(_entryText(archive, part)), returnsNormally,
            reason: '$part 不是良构 XML');
      }

      final document = _entryText(archive, 'word/document.xml');
      expect(document, contains('听雨录'));
      expect(document, contains('武侠'));
      expect(document, contains('前朝史官之子流落洛水城。'));
      expect(document, contains('第 1 章　洛水夜雨'));
      expect(document, contains('第 2 章　听雨'));
      expect(document, contains('洛水城的雨下了三日。'));
      // 分页符 + 目录域：不更新域也能读到静态条目，按 F9 时 Word 会重排页码。
      expect(document, contains('<w:br w:type="page"/>'));
      expect(document, contains('TOC'));
    });

    test('样式表含 2 字符首行缩进、1.5 倍行距与中文 eastAsia 字体', () {
      final archive = _unzip(
        DocxWriter.build(project: _project(), chapters: [_chapter()]),
      );
      final styles = _entryText(archive, 'word/styles.xml');
      expect(styles, contains('w:firstLineChars="200"'));
      expect(styles, contains('w:line="360"'));
      expect(styles, contains('w:eastAsia="宋体"'));
      expect(styles, contains('Heading1'));
      expect(styles, contains('BodyText'));
    });

    test('特殊字符被转义、非法控制字符被剔除且文档仍良构', () {
      final bytes = DocxWriter.build(
        project:
            _project(title: '雨&<书>"引号"', synopsis: "A & B < C > D 'quote'"),
        chapters: [
          _chapter(
            index: 1,
            title: '第1章 & <特殊>',
            body: '第一段\x00带&<>\x07控制字符。\n\n第二段"引号"。',
          ),
        ],
      );
      final document = _entryText(_unzip(bytes), 'word/document.xml');
      // 原始未转义的组合绝不该出现在 XML 里，否则解析器会把 < > 当标签。
      expect(document, isNot(contains('雨&<书>')));
      expect(document, contains('雨&amp;&lt;书&gt;&quot;引号&quot;'));
      expect(document, contains('A &amp; B &lt; C &gt; D &apos;quote&apos;'));
      expect(document, contains('第一段带&amp;&lt;&gt;控制字符。'));
      expect(document.contains('\u0000'), isFalse);
      expect(document.contains('\u0007'), isFalse);
      expect(() => XmlDocument.parse(document), returnsNormally);
    });

    test('按空行切段，段内单换行转软换行 w:br', () {
      final document = _entryText(
        _unzip(
          DocxWriter.build(
            project: _project(),
            chapters: [_chapter(body: '第一行\n第二行\n\n第二段')],
          ),
        ),
        'word/document.xml',
      );
      // 两个正文段落 → 样式引用出现两次；段内换行不拆段。
      expect('<w:pStyle w:val="BodyText"/>'.allMatches(document).length, 2);
      expect(
          document, contains('第一行</w:t><w:br/><w:t xml:space="preserve">第二行'));
      expect(document, contains('第二段'));
      expect(() => XmlDocument.parse(document), returnsNormally);
    });

    test('空章节与空正文降级为占位段落，不抛异常', () {
      final emptyBook = _entryText(
        _unzip(
            DocxWriter.build(project: _project(), chapters: const <Chapter>[])),
        'word/document.xml',
      );
      expect(emptyBook, contains(ExportService.emptyChapterText));
      expect(() => XmlDocument.parse(emptyBook), returnsNormally);

      final emptyBody = _entryText(
        _unzip(
          DocxWriter.build(
            project: _project(),
            chapters: [_chapter(body: '  \n\n　\n')],
          ),
        ),
        'word/document.xml',
      );
      expect(emptyBody, contains(ExportService.emptyChapterText));
      expect(() => XmlDocument.parse(emptyBody), returnsNormally);
    });
  });

  group('EpubWriter', () {
    test('mimetype 是 zip 第一个条目且不压缩', () {
      final bytes = EpubWriter.build(
        project: _project(),
        chapters: [
          _chapter(),
          _chapter(id: 2, index: 2, title: '听雨', body: '第二场雨。')
        ],
      );
      // 直接读原始 zip 字节：阅读器就是这么在不解包的情况下识别 EPUB 的。
      // local file header：0-3 签名，8-9 压缩方法，26-27 文件名长，28-29 extra 长，
      // 30 起是文件名，文件名+extra 之后才是数据。
      expect(bytes.sublist(0, 4), <int>[0x50, 0x4B, 0x03, 0x04]);
      expect(bytes[8] | bytes[9] << 8, 0, reason: 'mimetype 必须 store 不压缩');
      final nameLength = bytes[26] | bytes[27] << 8;
      final extraLength = bytes[28] | bytes[29] << 8;
      expect(nameLength, 'mimetype'.length);
      expect(extraLength, 0);
      final dataStart = 30 + nameLength + extraLength;
      expect(
        utf8.decode(bytes.sublist(
            dataStart, dataStart + 'application/epub+zip'.length)),
        'application/epub+zip',
      );

      final archive = _unzip(bytes);
      expect(archive.files.first.name, 'mimetype');
      expect(utf8.decode(archive.files.first.content), 'application/epub+zip');
      expect(archive.files.first.compression, CompressionType.none);
    });

    test('container 指向 OPF，manifest/spine 数量与章节数一致', () {
      final chapters = [
        _chapter(id: 1, index: 1, title: '洛水夜雨'),
        _chapter(id: 2, index: 2, title: '听雨', body: '第二场雨。'),
        _chapter(id: 3, index: 3, title: '归舟'),
      ];
      final archive =
          _unzip(EpubWriter.build(project: _project(), chapters: chapters));
      expect(
        _names(archive),
        containsAll(<String>[
          'mimetype',
          'META-INF/container.xml',
          'OEBPS/content.opf',
          'OEBPS/nav.xhtml',
          'OEBPS/toc.ncx',
          'OEBPS/style.css',
          'OEBPS/cover.xhtml',
        ]),
      );

      final container =
          XmlDocument.parse(_entryText(archive, 'META-INF/container.xml'));
      final rootfile = container.findAllElements('rootfile').single;
      expect(rootfile.getAttribute('full-path'), 'OEBPS/content.opf');
      expect(
          rootfile.getAttribute('media-type'), 'application/oebps-package+xml');

      final opf = XmlDocument.parse(_entryText(archive, 'OEBPS/content.opf'));
      expect(opf.rootElement.name.local, 'package');
      expect(opf.rootElement.getAttribute('version'), '3.0');
      // 注意：findAllElements 默认按“完全限定名”匹配，dc:title 的限定名是
      // dc:title，所以必须传 namespace: '*' 才能按本地名 title 命中。
      expect(
          opf.findAllElements('title', namespace: '*').first.innerText, '听雨录');
      expect(opf.findAllElements('language', namespace: '*').single.innerText,
          'zh-CN');

      final items = opf.findAllElements('item').toList();
      // nav + ncx + css + cover，再加每章一份 xhtml。
      expect(items.length, chapters.length + 4);
      final manifestIds = <String?>{
        for (final item in items) item.getAttribute('id'),
      };
      final spineIds = <String?>[
        for (final itemref in opf.findAllElements('itemref'))
          itemref.getAttribute('idref'),
      ];
      // spine 引用的每个 id 都必须在 manifest 里存在（否则校验器报错）。
      expect(spineIds.length, chapters.length + 1);
      for (final id in spineIds) {
        expect(manifestIds, contains(id));
      }
      final hrefs = <String?>{
        for (final item in items) item.getAttribute('href'),
      };
      for (var i = 1; i <= chapters.length; i++) {
        final fileName = 'chapter-${i.toString().padLeft(3, '0')}.xhtml';
        expect(_names(archive), contains('OEBPS/$fileName'));
        expect(hrefs, contains(fileName));
      }
    });

    test('nav.xhtml 与 toc.ncx 都指向章节页', () {
      final archive = _unzip(
        EpubWriter.build(
          project: _project(),
          chapters: [
            _chapter(id: 1, index: 1, title: '洛水夜雨'),
            _chapter(id: 2, index: 2, title: '听雨', body: '第二场雨。'),
          ],
        ),
      );
      final nav = XmlDocument.parse(_entryText(archive, 'OEBPS/nav.xhtml'));
      final navElement = nav.findAllElements('nav').single;
      expect(navElement.getAttribute('id'), 'toc');
      expect(
        nav
            .findAllElements('a')
            .map((link) => link.getAttribute('href'))
            .toList(),
        <String?>['chapter-001.xhtml', 'chapter-002.xhtml'],
      );

      final ncx = XmlDocument.parse(_entryText(archive, 'OEBPS/toc.ncx'));
      expect(ncx.findAllElements('navPoint').length, 2);
      expect(
        ncx
            .findAllElements('content')
            .map((node) => node.getAttribute('src'))
            .toList(),
        <String?>['chapter-001.xhtml', 'chapter-002.xhtml'],
      );
    });

    test('每章 XHTML 良构、含标题与段落，样式表满足中文排版', () {
      final archive = _unzip(
        EpubWriter.build(
          project: _project(),
          chapters: [
            _chapter(id: 1, index: 1, title: '洛水夜雨', body: '第一段。\n\n第二段\n换行。'),
            _chapter(id: 2, index: 2, title: '听雨', body: '第二场雨。'),
          ],
        ),
      );
      for (final name in _names(archive)
          .where((name) => name.startsWith('OEBPS/chapter-'))) {
        final document = XmlDocument.parse(_entryText(archive, name));
        expect(document.rootElement.name.local, 'html',
            reason: '$name 不是 XHTML');
        expect(document.findAllElements('h1').single.innerText, isNotEmpty);
      }
      final first =
          XmlDocument.parse(_entryText(archive, 'OEBPS/chapter-001.xhtml'));
      expect(first.findAllElements('h1').single.innerText, '第 1 章　洛水夜雨');
      expect(first.findAllElements('p').length, 2);
      // 段内单换行在阅读器里是软换行（<br/>），不是新段落。
      expect(_entryText(archive, 'OEBPS/chapter-001.xhtml'), contains('<br/>'));

      final css = _entryText(archive, 'OEBPS/style.css');
      expect(css, contains('text-indent: 2em'));
      expect(css, contains('line-height: 1.6'));
      expect(css, contains('text-align: center'));
    });

    test('XHTML/OPF 转义特殊字符，空章节降级', () {
      final archive = _unzip(
        EpubWriter.build(
          project: _project(title: '雨&<书>"引号"'),
          chapters: [
            _chapter(index: 1, title: '第1章 & <特殊>', body: '雨&<>\x00控制。'),
            _chapter(id: 2, index: 2, title: '空章', body: ''),
          ],
        ),
      );
      final first = _entryText(archive, 'OEBPS/chapter-001.xhtml');
      expect(first, contains('雨&amp;&lt;&gt;控制。'));
      expect(first.contains('\u0000'), isFalse);
      expect(() => XmlDocument.parse(first), returnsNormally);
      expect(
        _entryText(archive, 'OEBPS/chapter-002.xhtml'),
        contains(ExportService.emptyChapterText),
      );

      // 书名会同时写进 OPF 与 XHTML，转义漏了整本书都打不开。
      final opf = _entryText(archive, 'OEBPS/content.opf');
      expect(opf, contains('雨&amp;&lt;书&gt;&quot;引号&quot;'));
      expect(() => XmlDocument.parse(opf), returnsNormally);
    });

    test('没有章节时也生成可打开的书（占位章进 spine）', () {
      final archive = _unzip(
          EpubWriter.build(project: _project(), chapters: const <Chapter>[]));
      expect(archive.files.first.name, 'mimetype');
      expect(
        _entryText(archive, 'OEBPS/chapter-001.xhtml'),
        contains(ExportService.emptyChapterText),
      );
      final opf = XmlDocument.parse(_entryText(archive, 'OEBPS/content.opf'));
      // cover + 占位章：spine 不能为空。
      expect(opf.findAllElements('itemref').length, 2);
    });

    test('ExportService 异步入口返回同样的字节', () async {
      final project = _project();
      final chapters = [_chapter()];
      final docx = await ExportService.bookDocx(project, chapters);
      final epub = await ExportService.bookEpub(project, chapters);
      expect(ZipDecoder().decodeBytes(docx).files.first.name,
          '[Content_Types].xml');
      expect(ZipDecoder().decodeBytes(epub).files.first.name, 'mimetype');
    });
  });
}

// ───────────────────────────── 测试夹具与工具 ─────────────────────────────

Project _project({
  String title = '听雨录',
  String genre = '武侠',
  String synopsis = '前朝史官之子流落洛水城。',
}) =>
    Project(
      id: 1,
      title: title,
      genre: genre,
      synopsis: synopsis,
      wordGoal: 100000,
      dailyGoal: 2000,
      createdAt: DateTime(2025, 1, 1),
      updatedAt: DateTime(2025, 1, 2),
    );

Chapter _chapter({
  int id = 1,
  int index = 1,
  String title = '洛水夜雨',
  String body = '洛水城的雨下了三日。',
}) =>
    Chapter(
      id: id,
      projectId: 1,
      index: index,
      title: title,
      body: body,
      status: 'draft',
      wordCount: body.length,
      note: '',
      updatedAt: DateTime(2025, 1, 2),
    );

Archive _unzip(Uint8List bytes) =>
    ZipDecoder().decodeBytes(bytes, verify: true);

ArchiveFile? _entry(Archive archive, String name) {
  for (final file in archive.files) {
    if (file.name == name) {
      return file;
    }
  }
  return null;
}

String _entryText(Archive archive, String name) {
  final file = _entry(archive, name);
  if (file == null) {
    fail('缺少部件：$name');
  }
  return utf8.decode(file.content);
}

List<String> _names(Archive archive) => <String>[
      for (final file in archive.files) file.name,
    ];

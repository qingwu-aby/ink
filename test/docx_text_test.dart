import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kedao/domain/outline/docx_text.dart';

Uint8List _docx(String documentXml) {
  final archive = Archive()
    ..add(ArchiveFile.string('word/document.xml', documentXml));
  return Uint8List.fromList(ZipEncoder().encodeBytes(archive));
}

String _wrap(String bodyXml) => '''<?xml version="1.0" encoding="UTF-8"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:body>
$bodyXml
  </w:body>
</w:document>''';

void main() {
  group('DocxText', () {
    test('按 zip 头识别 docx', () {
      expect(DocxText.looksLikeDocx(_docx(_wrap(''))), isTrue);
      expect(DocxText.looksLikeDocx(Uint8List.fromList(const [1, 2, 3, 4, 5])),
          isFalse);
      expect(DocxText.looksLikeDocx(Uint8List(0)), isFalse);
    });

    test('抽取段落文本，标题补 # 前缀', () {
      final text = DocxText.extract(_docx(_wrap('''
    <w:p>
      <w:pPr><w:pStyle w:val="Heading1"/></w:pPr>
      <w:r><w:t>第一卷</w:t></w:r>
    </w:p>
    <w:p><w:r><w:t>矿区</w:t></w:r><w:r><w:t> 的</w:t></w:r><w:r><w:t>清晨</w:t></w:r></w:p>''')));
      expect(text, isNotNull);
      expect(text, contains('# 第一卷'));
      expect(text, contains('矿区 的清晨'));
    });

    test('表格转成 markdown 行', () {
      final text = DocxText.extract(_docx(_wrap('''
    <w:tbl>
      <w:tr>
        <w:tc><w:p><w:r><w:t>境界</w:t></w:r></w:p></w:tc>
        <w:tc><w:p><w:r><w:t>战力</w:t></w:r></w:p></w:tc>
      </w:tr>
      <w:tr>
        <w:tc><w:p><w:r><w:t>蕴灵</w:t></w:r></w:p></w:tc>
        <w:tc><w:p><w:r><w:t>底层劳力</w:t></w:r></w:p></w:tc>
      </w:tr>
    </w:tbl>''')));
      expect(text, contains('| 境界 | 战力 |'));
      expect(text, contains('| 蕴灵 | 底层劳力 |'));
    });

    test('段落内制表符折叠为空格', () {
      final text = DocxText.extract(_docx(_wrap('''
    <w:p><w:r><w:t>甲</w:t></w:r><w:r><w:tab/></w:r><w:r><w:t>乙</w:t></w:r></w:p>''')));
      expect(text, contains('甲 乙'));
    });

    test('坏 zip / 缺 document.xml / 空正文返回 null', () {
      expect(DocxText.extract(Uint8List.fromList(const [1, 2, 3, 4])), isNull);
      final noDocument = Archive()..add(ArchiveFile.string('other.txt', 'x'));
      expect(
        DocxText.extract(Uint8List.fromList(ZipEncoder().encodeBytes(noDocument))),
        isNull,
      );
      expect(DocxText.extract(_docx(_wrap(''))), isNull);
    });
  });
}

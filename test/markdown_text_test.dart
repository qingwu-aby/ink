import 'package:flutter_test/flutter_test.dart';
import 'package:kedao/domain/import/chapter_splitter.dart';
import 'package:kedao/domain/import/markdown_text.dart';
import 'package:kedao/domain/lore/lore_parser.dart';
import 'package:kedao/domain/outline/outline_parser.dart';

void main() {
  group('MarkdownText.toPlain', () {
    test('去掉粗体与斜体记号，只留字', () {
      expect(MarkdownText.toPlain('**沈砚之**推门进来'), '沈砚之推门进来');
      expect(MarkdownText.toPlain('他说*别回头*，然后就走了'), '他说别回头，然后就走了');
      expect(MarkdownText.toPlain('__粗体__与_斜体_'), '粗体与斜体');
      expect(MarkdownText.toPlain('「**重点**」'), '「重点」');
    });

    test('去掉标题、引用、分隔线与列表前缀里的记号', () {
      expect(MarkdownText.toPlain('## 第一章 归途'), '第一章 归途');
      expect(MarkdownText.toPlain('# 书名'), '书名');
      expect(MarkdownText.toPlain('> 她说：别回头'), '她说：别回头');
      expect(MarkdownText.toPlain('---'), '');
      expect(MarkdownText.toPlain('***'), '');
    });

    test('链接、图片、行内代码、删除线', () {
      expect(MarkdownText.toPlain('见[旧稿](https://a.b/c)第三章'), '见旧稿第三章');
      expect(MarkdownText.toPlain('![封面](a.png)'), '封面');
      expect(MarkdownText.toPlain('输入 `mopu.sqlite` 即可'), '输入 mopu.sqlite 即可');
      expect(MarkdownText.toPlain('~~旧设定~~新设定'), '旧设定新设定');
    });

    test('代码围栏整行去掉，围栏内容原样保留', () {
      const src = '前文\n```dart\nfinal a = **b**;\n```\n后文';
      expect(MarkdownText.toPlain(src), '前文\n\nfinal a = **b**;\n\n后文');
    });

    test('不成对或不像强调的星号不动', () {
      expect(MarkdownText.toPlain('**未闭合的加粗'), '**未闭合的加粗');
      expect(MarkdownText.toPlain('3*5*2 等于 30'), '3*5*2 等于 30');
      expect(MarkdownText.toPlain('a * b'), 'a * b');
    });

    test('保留段落换行，收起多余空行', () {
      expect(MarkdownText.toPlain('第一段\n\n\n\n第二段'), '第一段\n\n第二段');
      expect(MarkdownText.toPlain('第一段\r\n第二段'), '第一段\n第二段');
    });

    test('转义星号还原成普通星号', () {
      expect(MarkdownText.toPlain(r'她写了一个 \* 号'), '她写了一个 * 号');
    });
  });

  group('ChapterSplitter 导入 md', () {
    test('切章后正文不再出现强调记号', () {
      const md = '''
## 第一章 归途

**沈砚之**推开客栈的门，说了一句*别回头*。

## 第二章 夜雨

雨下了一夜，[旧稿](https://example.com)里没写这一段。
''';
      final drafts = ChapterSplitter.split(md);
      expect(drafts.length, 2);
      expect(drafts[0].title, '第一章 归途');
      expect(drafts[0].body.contains('*'), isFalse);
      expect(drafts[0].body, contains('沈砚之推开客栈的门'));
      expect(drafts[0].body, contains('别回头'));
      expect(drafts[1].title, '第二章 夜雨');
      expect(drafts[1].body.contains('['), isFalse);
      expect(drafts[1].body, contains('旧稿'));
    });

    test('没有标题也能导入，且清掉记号', () {
      final drafts = ChapterSplitter.split('**第一段**\n\n第二段');
      expect(drafts.length, 1);
      expect(drafts.first.title, '第1章');
      expect(drafts.first.body, '第一段\n\n第二段');
    });
  });

  group('设定与大纲导入', () {
    test('设定条目名与别名不再带星号', () {
      final doc = LoreParser.parse('''
## 人物
- **沈砚之**：北镇抚司捕快
- 苏砚（别名：**阿砚**）：药铺医女
''');
      final names = doc.entries.map((e) => e.name).toList();
      expect(names, contains('沈砚之'));
      expect(names.any((name) => name.contains('*')), isFalse);
      expect(doc.entries.firstWhere((e) => e.name == '苏砚').aliases,
          contains('阿砚'));
    });

    test('大纲表格里的强调记号被抹平', () {
      final parsed = OutlineParser.parse('''
| 章 | 目标 | 冲突 |
| --- | --- | --- |
| 1 | **拿到钥匙** | 保安**不放行** |
''');
      expect(parsed.chapters, isNotEmpty);
      expect(parsed.chapters.first.goal, '拿到钥匙');
      expect(parsed.chapters.first.conflict.contains('*'), isFalse);
    });
  });
}

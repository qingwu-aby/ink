import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kedao/features/editor/smart_typing.dart';

// 编辑器体验层：自动配对、排版清理、段落跳转都是纯函数，
// 这里把它们按「作者真会遇到的输入序列」钉死，避免以后改出反人类行为。

TextEditingValue _value(String text, int offset) => TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
    );

TextEditingValue _type(
    TextInputFormatter formatter, String before, String after) {
  final offset = before.length;
  return formatter.formatEditUpdate(
    _value(before, offset),
    _value(after, offset + 1),
  );
}

void main() {
  group('AutoPairFormatter', () {
    test('中文引号自动补全，光标停在中间', () {
      final formatter = AutoPairFormatter();
      final result = _type(formatter, '他说', '他说“');
      expect(result.text, '他说“”');
      expect(result.selection.baseOffset, 3);
    });

    test('各种成对符号都补', () {
      final formatter = AutoPairFormatter();
      expect(_type(formatter, 'a', 'a（').text, 'a（）');
      expect(_type(formatter, 'a', 'a《').text, 'a《》');
      expect(_type(formatter, 'a', 'a[').text, 'a[]');
    });

    test('普通字符、闭符号不补', () {
      final formatter = AutoPairFormatter();
      expect(_type(formatter, 'ab', 'abc').text, 'abc');
      expect(_type(formatter, 'a”', 'a”x').text, 'a”x');
    });

    test('关掉后完全不干预', () {
      final formatter = AutoPairFormatter(enabled: false);
      expect(_type(formatter, 'a', 'a（').text, 'a（');
    });

    test('输入法组字期间不补（避免和候选词打架）', () {
      final formatter = AutoPairFormatter();
      final result = formatter.formatEditUpdate(
        _value('他说', 2),
        TextEditingValue(
          text: '他说（',
          selection: const TextSelection.collapsed(offset: 3),
          composing: const TextRange(start: 2, end: 3),
        ),
      );
      expect(result.text, '他说（');
    });

    test('有选区替换时不补', () {
      final formatter = AutoPairFormatter();
      final result = formatter.formatEditUpdate(
        const TextEditingValue(
          text: '旧句子',
          selection: TextSelection(baseOffset: 0, extentOffset: 3),
        ),
        const TextEditingValue(
          text: '（',
          selection: TextSelection.collapsed(offset: 1),
        ),
      );
      expect(result.text, '（');
    });

    test('粘贴多字符不补', () {
      final formatter = AutoPairFormatter();
      final result = formatter.formatEditUpdate(
        _value('', 0),
        _value('“引用”', 3),
      );
      expect(result.text, '“引用”');
    });

    test('在句子中间插入也能补', () {
      final formatter = AutoPairFormatter();
      final result = formatter.formatEditUpdate(
        _value('他说什么', 2),
        _value('他说“什么', 3),
      );
      expect(result.text, '他说“”什么');
      expect(result.selection.baseOffset, 3);
    });
  });

  group('cleanLayout', () {
    test('多余空行、行尾空白一次清掉', () {
      const raw = '第一段。   \n\n\n第二段。\n\n\n\n第三段。  ';
      final result = cleanLayout(raw);
      expect(result.text, '第一段。\n\n第二段。\n\n第三段。');
      expect(result.changed, isTrue);
      expect(result.details.join(' '), contains('空行'));
      expect(result.details.join(' '), contains('空白'));
    });

    test('中文旁边的半角标点转全角，代码里的不动', () {
      final result = cleanLayout(
        '他说,走吧!你说呢?真的:假的。\n'
        'const a = {b: 1}; f(a, b);',
      );
      expect(result.text, contains('他说，走吧！你说呢？真的：假的。'));
      // 拉丁代码行不转标点
      expect(result.text, contains('const a = {b: 1}; f(a, b);'));
    });

    test('省略号与破折号：中文语境转，英文不转', () {
      final result = cleanLayout('他等等看...然后走了----真的。\n'
          'npm install --save x');
      expect(result.text, contains('他等等看……然后走了——真的。'));
      expect(result.text, contains('npm install --save x'));
    });

    test('已经干净的文本不报改动', () {
      const raw = '他推门进来，雨声灌满了屋子。\n\n“你来了。”';
      final result = cleanLayout(raw);
      expect(result.text, raw);
      expect(result.changed, isFalse);
      expect(result.details, isEmpty);
    });

    test('空文本安全', () {
      final result = cleanLayout('');
      expect(result.text, '');
      expect(result.changed, isFalse);
    });
  });

  group('段落跳转', () {
    const text = '第一段\n\n第二段\n\n\n第三段';

    test('段落边界', () {
      final bounds = paragraphBoundsAt(text, 1);
      expect(bounds.start, 0);
      expect(bounds.end, 3);
      // 光标停在换行处，仍算上一段的末尾
      expect(paragraphBoundsAt(text, 3).start, 0);
    });

    test('下一段 / 到底', () {
      expect(nextParagraphOffset(text, 0), 5);
      expect(nextParagraphOffset(text, 5), 11);
      expect(nextParagraphOffset(text, 11), text.length);
    });

    test('上一段 / 到顶', () {
      expect(previousParagraphOffset(text, text.length), 11);
      expect(previousParagraphOffset(text, 11), 5);
      expect(previousParagraphOffset(text, 5), 0);
      expect(previousParagraphOffset(text, 0), 0);
    });
  });

  group('读者视角分段', () {
    test('空行断段，段内软换行保留', () {
      const body = '第一段第一行\n第一段第二行\n\n第二段\n\n\n第三段';
      expect(readerParagraphs(body), [
        '第一段第一行\n第一段第二行',
        '第二段',
        '第三段',
      ]);
    });

    test('只有空白的空行也算断段，段首尾空白被去掉', () {
      expect(readerParagraphs('  甲  \n \n\t\n  乙\n'), ['甲', '乙']);
    });

    test('CRLF 归一化，空正文返回空列表', () {
      expect(readerParagraphs('甲\r\n\r\n乙\r\n'), ['甲', '乙']);
      expect(readerParagraphs('   \n\n  '), isEmpty);
      expect(readerParagraphs(''), isEmpty);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:kedao/domain/style/style_checker.dart';

String _repeat(String unit, int times) => List.filled(times, unit).join();

void main() {
  group('StyleChecker', () {
    test('空文本返回空报告', () {
      final report = StyleChecker.check(const []);
      expect(report.totalWords, 0);
      expect(report.hits, isEmpty);
      expect(report.dialogueRatio, 0);
      expect(report.ranked, isEmpty);
    });

    test('统计中文字数与英文数字', () {
      expect(StyleChecker.check(const ['你好世界']).totalWords, 4);
      expect(StyleChecker.check(const ['abc 123']).totalWords, 6);
      // 多段拼接后统一统计。
      expect(StyleChecker.check(const ['你好', '世界']).totalWords, 4);
    });

    test('超长句与多逗号句进入报告', () {
      final longSentence = '${_repeat('字', 70)}。';
      final commaHeavy = '一，二，三，四，五，六，七。';
      final report = StyleChecker.check([longSentence, commaHeavy]);
      expect(report.longSentences, greaterThanOrEqualTo(1));
      expect(report.commaHeavySentences, greaterThanOrEqualTo(1));
      expect(report.hits.any((h) => h.rule == 'longSentence'), isTrue);
      expect(report.hits.any((h) => h.rule == 'commaHeavy'), isTrue);
    });

    test('短句不误报长句', () {
      final report = StyleChecker.check(const ['他推开门，走了出去。']);
      expect(report.longSentences, 0);
      expect(report.commaHeavySentences, 0);
    });

    test('引号内的对白计入对话字数', () {
      final report = StyleChecker.check(const ['他说："你好，世界。"']);
      expect(report.dialogueChars, greaterThan(0));
      expect(report.dialogueRatio, greaterThan(0));
      expect(report.dialogueRatio, lessThanOrEqualTo(1));
    });

    test('ranked 按出现次数降序', () {
      final report = StyleChecker.check([
        '${_repeat('字', 70)}。',
        '一，二，三，四，五，六，七。',
      ]);
      expect(report.hits.length, greaterThanOrEqualTo(2));
      final ranked = report.ranked;
      for (var i = 1; i < ranked.length; i++) {
        expect(ranked[i - 1].count >= ranked[i].count, isTrue);
      }
    });
  });
}

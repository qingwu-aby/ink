import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kedao/core/input/app_shortcuts.dart';

// 快捷键是「按了没反应才知道」的那种功能：绑定写错不会报错，只会让用户觉得
// 键盘操作不好使。这里把平台差异和序号对应关系钉死。
//
// 注意用 tabShortcuts() 返回的列表做断言，不要拿 SingleActivator 当 Map key
// 去查：它没有实现 ==/hashCode，按值查找永远是 null。

void main() {
  group('tabShortcuts', () {
    test('Windows/Linux 用 Ctrl，对应 0..4 五个标签页', () {
      final bindings = tabShortcuts();
      expect(bindings.length, kShortcutTabCount);
      expect(bindings.length, 5);

      const digits = [
        LogicalKeyboardKey.digit1,
        LogicalKeyboardKey.digit2,
        LogicalKeyboardKey.digit3,
        LogicalKeyboardKey.digit4,
        LogicalKeyboardKey.digit5,
      ];
      for (var i = 0; i < bindings.length; i++) {
        final binding = bindings[i];
        expect(binding.tab, i);
        expect(binding.activator.trigger, digits[i]);
        expect(binding.activator.control, isTrue);
        expect(binding.activator.meta, isFalse);
        // 不带 shift/alt，避免和编辑器的其它手势冲突。
        expect(binding.activator.shift, isFalse);
        expect(binding.activator.alt, isFalse);
      }
    });

    test('macOS 用 Cmd 而不是 Ctrl', () {
      final mac = tabShortcuts(isMac: true);
      final win = tabShortcuts();

      expect(
        mac.every((b) => b.activator.meta && !b.activator.control),
        isTrue,
        reason: 'macOS 上应该是 Cmd+数字',
      );
      expect(
        win.every((b) => b.activator.control && !b.activator.meta),
        isTrue,
        reason: 'Windows/Linux 上是 Ctrl+数字',
      );
    });

    test('转成 Map 后仍覆盖五个标签页', () {
      final map = tabShortcutMap();
      expect(map.length, 5);
      expect(map.values.toSet(), {0, 1, 2, 3, 4});
    });

    test('数字键之外没被误占用（比如 Q/W 不响应）', () {
      final keys = tabShortcuts().map((b) => b.activator.trigger).toSet();
      expect(keys.contains(LogicalKeyboardKey.keyQ), isFalse);
      expect(keys.contains(LogicalKeyboardKey.keyW), isFalse);
    });
  });

  group('searchShortcut', () {
    test('Windows 是 Ctrl+F，macOS 是 Cmd+F', () {
      final win = searchShortcut() as SingleActivator;
      expect(win.trigger, LogicalKeyboardKey.keyF);
      expect(win.control, isTrue);
      expect(win.meta, isFalse);

      final mac = searchShortcut(isMac: true) as SingleActivator;
      expect(mac.trigger, LogicalKeyboardKey.keyF);
      expect(mac.meta, isTrue);
      expect(mac.control, isFalse);
    });

    test('不带 shift/alt（否则打字时按 f 就跳页）', () {
      final win = searchShortcut() as SingleActivator;
      expect(win.shift, isFalse);
      expect(win.alt, isFalse);
    });
  });
}

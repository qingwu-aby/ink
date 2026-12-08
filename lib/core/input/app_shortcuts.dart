import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 桌面端键盘快捷键。
///
/// 这套绑定只在有「项目上下文」的页面里生效（项目外壳、正文、校对等），
/// 书架和设置页不拦截，避免 Ctrl+F 这类键在没项目时变成空操作。
/// Windows / Linux 用 Ctrl，macOS 用 Cmd —— 这也是各平台官方应用的惯例。
const int kShortcutTabCount = 5;

const List<LogicalKeyboardKey> _tabDigitKeys = [
  LogicalKeyboardKey.digit1,
  LogicalKeyboardKey.digit2,
  LogicalKeyboardKey.digit3,
  LogicalKeyboardKey.digit4,
  LogicalKeyboardKey.digit5,
];

/// 一条「标签页快捷键」绑定。
typedef TabShortcut = ({SingleActivator activator, int tab});

/// Ctrl/Cmd + 1..5 → 标签页序号。
///
/// 单独返回列表而不是直接给 Map，是因为 [SingleActivator] 没有实现
/// `==`/`hashCode`（按对象身份比较），做成 Map 之后测试里没法按值查找，
/// 也容易让人误以为两个同参数实例相等。真正挂到界面上的时候再转成 Map。
List<TabShortcut> tabShortcuts({bool isMac = false}) {
  return [
    for (var i = 0; i < kShortcutTabCount; i++)
      (
        activator: SingleActivator(
          _tabDigitKeys[i],
          control: !isMac,
          meta: isMac,
        ),
        tab: i,
      ),
  ];
}

/// 转成 [Shortcuts]/[CallbackShortcuts] 需要的 Map 形态。
Map<ShortcutActivator, int> tabShortcutMap({bool isMac = false}) => {
      for (final binding in tabShortcuts(isMac: isMac))
        binding.activator: binding.tab,
    };

/// Ctrl/Cmd + F → 检索正文。
ShortcutActivator searchShortcut({bool isMac = false}) =>
    SingleActivator(LogicalKeyboardKey.keyF, control: !isMac, meta: isMac);

/// 把快捷键挂到 ProjectShell 外层。
///
/// 用 [CallbackShortcuts] 而不是全局 `Shortcuts` + `Actions`：这里只需要
/// 「按了就做一件事」，不需要可替换的 intent。外层套一个 autofocus 的
/// [Focus]，是为了让页面初次进入时按键就能命中——否则在没有输入框聚焦时，
/// 焦点停在根 FocusScope 上，事件不会冒泡到这层。
class ProjectShortcuts extends StatelessWidget {
  const ProjectShortcuts({
    super.key,
    required this.onTab,
    required this.onSearch,
    required this.child,
  });

  final void Function(int index) onTab;
  final VoidCallback onSearch;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isMac = Theme.of(context).platform == TargetPlatform.macOS;
    final bindings = <ShortcutActivator, VoidCallback>{
      for (final binding in tabShortcuts(isMac: isMac))
        binding.activator: () => onTab(binding.tab),
      searchShortcut(isMac: isMac): onSearch,
    };
    return CallbackShortcuts(
      bindings: bindings,
      child: Focus(autofocus: true, child: child),
    );
  }
}

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// 数据库落在哪里。
///
/// 桌面端用「应用支持目录」而不是文档目录：
/// - Windows 上会落到 `%APPDATA%\Kedao\Mopu`，这是 Win32 应用的惯例位置，
///   不会把 `mopu.sqlite` 丢进用户的「文档」根目录（那样在资源管理器里很碍眼，
///   也会被一些同步/备份工具当成用户文档上传）；
/// - macOS 上落到 `~/Library/Application Support/Kedao/Mopu`；
/// - 移动端保持原来的「文档目录」不变，避免老用户升级后书稿"不见了"。
///
/// 目录一定会在打开数据库前创建好：sqlite 的 `SQLITE_CANTOPEN(14)` 十有八九
/// 就是父目录不存在引起的。文档、备份、导入都从这里拿同一个路径，
/// 不允许各自再拼一份（拼错就会「备份到的库」和「实际在用的库」不是同一个）。
///
/// 另外提供两条逃生通道，给「应用支持目录不可写」的机器用
/// （受限令牌、防勒索软件拦截未签名程序写用户目录、绿色版拷到 U 盘等）：
/// 1. 环境变量 `KEDAO_DATA_DIR` 指定的目录最高优先；
/// 2. 桌面端应用支持目录创建失败时，依次退到「文档目录」和「可执行文件旁的 data/」。
class DatabaseLocation {
  /// 数据库文件名。备份包的 manifest 也用它作为固定键。
  static const String fileName = 'mopu.sqlite';

  /// 覆盖数据目录的环境变量名（绿色版/受限环境用）。
  static const String overrideEnv = 'KEDAO_DATA_DIR';

  /// 是否为桌面平台（决定用支持目录还是文档目录）。
  static bool get isDesktop =>
      Platform.isWindows || Platform.isMacOS || Platform.isLinux;

  /// 数据库所在目录；不存在会递归创建。
  static Future<Directory> directory() async {
    final override = _overrideDirectory();
    final candidates = <Future<Directory> Function()>[
      if (override != null) () async => override,
      if (isDesktop) getApplicationSupportDirectory,
      getApplicationDocumentsDirectory,
      if (isDesktop) () async => Directory(p.join(_executableDir(), 'data')),
    ];

    Object? firstError;
    for (final candidate in candidates) {
      try {
        final dir = await candidate();
        if (!await dir.exists()) {
          await dir.create(recursive: true);
        }
        return dir;
      } catch (error) {
        firstError ??= error;
      }
    }
    throw StateError(
      '无法创建数据库目录（第一个错误：$firstError）。'
      '可以设置环境变量 $overrideEnv 指向一个可写目录，例如 $overrideEnv=D:\\KedaoData。',
    );
  }

  /// 数据库文件绝对路径（不保证文件已存在）。
  static Future<String> filePath() async =>
      p.join((await directory()).path, fileName);

  /// 数据库文件；不存在时返回的 File 仍可交给 sqlite 去创建。
  static Future<File> file() async => File(await filePath());

  static Directory? _overrideDirectory() {
    final value = Platform.environment[overrideEnv];
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    return Directory(p.normalize(value.trim()));
  }

  static String _executableDir() {
    final executable = Platform.resolvedExecutable;
    return executable.isEmpty ? Directory.current.path : p.dirname(executable);
  }
}

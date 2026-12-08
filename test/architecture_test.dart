import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// 分层与数据访问约束，守护跨层耦合（对应 docs/DESIGN.md 附录 F）。
///
/// - features 只能经聚合仓储 provider 访问数据，不直连 data 层 / 数据库类型；
/// - domain、data、app 均不得依赖 features（依赖方向只能向上）。
void main() {
  List<File> dartFiles(String dir) => Directory(dir)
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart'))
      .toList();

  String rel(File file) => file.path.replaceAll('\\', '/');

  test('features 只能经聚合仓储访问数据，不直连 data/db 与 databaseProvider', () {
    final offenders = <String>[];
    for (final file in dartFiles('lib/features')) {
      final text = file.readAsStringSync();
      if (RegExp(r"import\s+'[^']*data/(db|settings)/").hasMatch(text)) {
        offenders.add('${rel(file)}: 直接 import data 层');
      }
      if (text.contains('databaseProvider')) {
        offenders.add(
            '${rel(file)}: 直接使用 databaseProvider（应改用聚合 RepositoryProvider）');
      }
      if (text.contains('AppDatabase')) {
        offenders.add('${rel(file)}: 引用 AppDatabase 类型（features 不应直接依赖数据库类型）');
      }
      if (text.contains('WorkspaceRepository') ||
          text.contains('repositoryProvider')) {
        offenders.add(
            '${rel(file)}: 引用了已移除的 WorkspaceRepository/repositoryProvider');
      }
    }
    expect(
      offenders,
      isEmpty,
      reason: 'features 的数据访问必须走聚合仓储 provider：\n${offenders.join('\n')}',
    );
  });

  test('domain 不得依赖 features', () {
    final offenders = <String>[];
    for (final file in dartFiles('lib/domain')) {
      final text = file.readAsStringSync();
      if (RegExp(r"import\s+'[^']*features/").hasMatch(text)) {
        offenders.add(rel(file));
      }
    }
    expect(offenders, isEmpty,
        reason: 'domain 不应 import features：\n${offenders.join('\n')}');
  });

  test('data 不得依赖 features', () {
    final offenders = <String>[];
    for (final file in dartFiles('lib/data')) {
      final text = file.readAsStringSync();
      if (RegExp(r"import\s+'[^']*features/").hasMatch(text)) {
        offenders.add(rel(file));
      }
    }
    expect(offenders, isEmpty,
        reason: 'data 不应 import features：\n${offenders.join('\n')}');
  });

  test('app 不得依赖 features', () {
    final offenders = <String>[];
    for (final file in dartFiles('lib/app')) {
      final text = file.readAsStringSync();
      if (RegExp(r"import\s+'[^']*features/").hasMatch(text)) {
        offenders.add(rel(file));
      }
    }
    expect(offenders, isEmpty,
        reason: 'app 不应 import features：\n${offenders.join('\n')}');
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// 分层守卫：防止后续改动又把手伸回 data 层。
///
/// 约定见 docs/DESIGN.md 附录 F：
/// - features 只能通过 app 层（WorkspaceRepository / repositoryProvider）读写数据；
/// - domain 不反向依赖 features；
/// - data 不依赖 features。
void main() {
  List<File> dartFiles(String dir) => Directory(dir)
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart'))
      .toList();

  String rel(File file) => file.path.replaceAll('\\', '/');

  test('features 只依赖 app 层，不直接触碰 data/db 与 databaseProvider', () {
    final offenders = <String>[];
    for (final file in dartFiles('lib/features')) {
      final text = file.readAsStringSync();
      if (RegExp(r"import\s+'[^']*data/(db|settings)/").hasMatch(text)) {
        offenders.add('${rel(file)}: 直接 import data 层');
      }
      if (text.contains('databaseProvider')) {
        offenders
            .add('${rel(file)}: 直接使用 databaseProvider（应改用 repositoryProvider）');
      }
      if (text.contains('AppDatabase')) {
        offenders
            .add('${rel(file)}: 引用 AppDatabase 类型（应使用 WorkspaceRepository）');
      }
    }
    expect(
      offenders,
      isEmpty,
      reason:
          'features 层的数据访问必须走 app/WorkspaceRepository：\n${offenders.join('\n')}',
    );
  });

  test('domain 不反向依赖 features', () {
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

  test('data 不依赖 features', () {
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
}

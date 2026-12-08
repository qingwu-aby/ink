import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/palette.dart';
import '../../core/widgets/common.dart';
import '../../domain/backup/backup_service.dart';
import '../../providers.dart';

/// 备份与恢复：整库导出成 zip，导入安排到下次启动时生效。
///
/// 数据库在 App 运行期间一直被打开着，直接覆盖文件会被锁住，所以导入不在这里
/// 执行，只写一个待导入标记，由 `main()` 在打开数据库之前真正落盘。
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('备份与恢复')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
        children: [
          SectionCard(
            title: '整库备份',
            subtitle: '一个 zip 带走全部书稿、设定和码字记录',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_busy) ...[
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: LinearProgressIndicator(minHeight: 2),
                  ),
                ],
                OutlinedButton.icon(
                  onPressed: _busy ? null : _export,
                  icon: const Icon(Icons.archive_outlined, size: 18),
                  label: const Text('导出整库备份'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _import,
                  icon: const Icon(Icons.unarchive_outlined, size: 18),
                  label: const Text('导入备份'),
                ),
                const SizedBox(height: 10),
                Text(
                  '备份包里有：mopu.sqlite（数据库快照，含章节正文、段落、设定、关系、时间线、'
                  '回收站和每日码字记录）与 manifest.json（版本、导出时间、各表行数）。',
                  style: context.texts.labelSmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SectionCard(
            title: '导入怎么生效',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _bullet(context, '1', '选中备份包后，App 只记录“下次启动导入”，不动当前数据。'),
                _bullet(
                    context,
                    '2',
                    '完全退出并重新打开「可道」，启动时先校验 manifest，再把当前库备份成 '
                        'mopu.sqlite.bak-<时间戳>，然后才替换。'),
                _bullet(
                    context, '3', '导入后如果想回退，把 .bak 文件改回 mopu.sqlite 再重启即可。'),
                const SizedBox(height: 4),
                Text(
                  '备份不含 AI 密钥：那些存在系统安全存储（secure storage）里，不会写进数据库。',
                  style: context.texts.labelSmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SectionCard(
            title: '导出的文件',
            subtitle: '文件名带时间戳，多次备份不会互相覆盖',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(BackupService.backupFileName(),
                    style: context.texts.bodySmall),
                const SizedBox(height: 6),
                Text(
                  '保存位置由系统文件对话框决定；如果系统对话框不可用，备份会留在应用的本地目录，'
                  'App 会把完整路径提示给你。',
                  style: context.texts.labelSmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bullet(BuildContext context, String index, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 18,
            height: 18,
            margin: const EdgeInsets.only(top: 1, right: 8),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.sunken,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Text(
              index,
              style: context.texts.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: context.muted,
              ),
            ),
          ),
          Expanded(child: Text(text, style: context.texts.bodySmall)),
        ],
      ),
    );
  }

  Future<void> _export() async {
    final db = ref.read(databaseProvider);
    setState(() => _busy = true);
    File? exported;
    var keepTemp = false;
    try {
      final support = await BackupService.defaultSupportDirectory();
      final stamp = BackupService.timestampSuffix(DateTime.now());
      final target = File('${support.path}${Platform.pathSeparator}'
          'kedao-backup-$stamp.zip');
      exported =
          await BackupService.exportBundle(db: db, destPath: target.path);
      final bytes = await exported.readAsBytes();

      Uri? saved;
      var dialogFailed = false;
      try {
        saved = await FilePicker.saveFile(
          fileName: BackupService.backupFileName(),
          bytes: bytes,
          mimeType: 'application/zip',
          dialogTitle: '保存整库备份',
        );
      } catch (error) {
        dialogFailed = true;
        debugPrint('保存对话框不可用：$error');
      }
      if (!mounted) return;
      if (saved != null) {
        _toast('备份已保存：${saved.path}');
      } else if (dialogFailed) {
        // 系统对话框不可用时，临时文件就是用户唯一的备份，必须留着。
        keepTemp = true;
        _toast('系统保存对话框不可用，备份留在：${exported.path}');
      } else {
        _toast('已取消保存');
      }
    } on BackupException catch (error) {
      if (mounted) _toast('导出失败：${error.message}');
    } catch (error) {
      if (mounted) _toast('导出失败：$error');
    } finally {
      // 用户已经把文件存到别处（或取消了），临时文件不需要留着。
      final temp = exported;
      if (temp != null && !keepTemp) {
        try {
          if (await temp.exists()) await temp.delete();
        } catch (error) {
          debugPrint('清理临时备份失败：$error');
        }
      }
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _import() async {
    setState(() => _busy = true);
    try {
      final picked = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['zip'],
        dialogTitle: '选择备份包',
      );
      if (picked == null) return;
      final path = picked.path;
      if (path == null) {
        if (mounted) _toast('拿不到文件路径，试试先把备份保存到本地磁盘');
        return;
      }

      final support = await BackupService.defaultSupportDirectory();
      final scheduled =
          await BackupService.scheduleImportForNextLaunch(path, support);
      if (!mounted) return;
      if (!scheduled) {
        _toast('这份备份校验没通过（缺少 manifest 或 sqlite），没有安排导入');
        return;
      }
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('重启后导入'),
          content: Text(
            '已安排在下一次启动时导入：\n${picked.name}\n\n'
            '完全退出再打开「可道」后生效。导入前会把当前库备份成 mopu.sqlite.bak-<时间戳>。',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('知道了'),
            ),
          ],
        ),
      );
    } on BackupException catch (error) {
      if (mounted) _toast('导入失败：${error.message}');
    } catch (error) {
      if (mounted) _toast('导入失败：$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 4),
      ),
    );
  }
}

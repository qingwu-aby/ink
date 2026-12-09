import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../data/db/app_database.dart';

/// 只存在本机、也不会跟着同步文件跑出去的敏感配置（Token / API Key）。
///
/// 以前这两样放在系统钥匙串（Android Keystore、Windows DPAPI）。问题是钥匙串跟
/// 「这一次安装」绑得太死：安卓从系统备份还原、或者重装之后，还原出来的密文和
/// 新环境里的密钥对不上，读出来就是空 —— 用户看到的现象正是「书都还在，同步信息
/// 和 AI 配置没了」。而小说本身在 SQLite 文件里，文件留下了，所以只有这两样丢。
///
/// 现在统一写进本地 SQLite 的 settings 表：同一份库文件，跟正文同生共死，系统
/// 更新、覆盖安装、从备份还原都一起带走。代价是明文躺在应用私有目录的库文件里，
/// 所以这里不做任何「悄悄上传」的事：
///   - 同步（[exportLibrary]）只导出项目/章节/设定，不含 settings 表；
///   - 备份 zip 只在用户主动导出时生成，并且只含本机数据库文件；
///   - SQLite 文件位于应用私有目录（桌面在用户 AppData 下、手机在沙盒内），
///     操作系统层面的其它用户读不到。
///
/// 老的钥匙串数据保留一次性迁移：读到就搬进本地库，然后把旧的两份删掉。
class LocalSecretStore {
  LocalSecretStore(
    this._db, {
    required this.localKey,
    required this.legacyKeychainKey,
    required this.legacyFallbackKey,
    FlutterSecureStorage? legacyStorage,
  }) : _legacyStorage = legacyStorage ?? const FlutterSecureStorage();

  final AppDatabase _db;

  /// 本地库里的键，例如 `sync.token`。
  final String localKey;

  /// 旧版本存在系统钥匙串里的键，只用来读，不再写。
  final String legacyKeychainKey;

  /// 旧版本钥匙串不可用时的回退键，同样只用来读。
  final String legacyFallbackKey;

  final FlutterSecureStorage _legacyStorage;

  /// 读：本地库优先。库里没有才去翻旧钥匙串，翻到就顺手迁移。
  Future<String?> read() async {
    final local = await _db.getSetting(localKey);
    if (local != null && local.isNotEmpty) return local;
    return _migrateLegacy();
  }

  /// 写：只写本地库；旧的钥匙串/回退键顺手清掉，避免两处不一致。
  ///
  /// 清旧值用尽力而为的方式：钥匙串插件在某些桌面环境会抛异常，
  /// 但本地库已经写好了，不能再因为这个把配置弄丢。
  Future<void> write(String value) async {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      await _db.removeSetting(localKey);
    } else {
      await _db.setSetting(localKey, trimmed);
    }
    await _clearLegacy();
  }

  Future<String?> _migrateLegacy() async {
    String? found;
    // 旧版钥匙串不可用时，值其实是存在库里的 `.fallback` 键，先看它。
    final fallback = await _db.getSetting(legacyFallbackKey);
    if (fallback != null && fallback.isNotEmpty) {
      found = fallback;
    } else {
      try {
        final value = await _legacyStorage.read(key: legacyKeychainKey);
        if (value != null && value.isNotEmpty) found = value;
      } catch (_) {
        // 钥匙串坏了（Android 备份还原后的典型情况）就当没存过
      }
    }
    if (found == null) return null;
    await _db.setSetting(localKey, found);
    await _clearLegacy();
    return found;
  }

  Future<void> _clearLegacy() async {
    try {
      await _legacyStorage.delete(key: legacyKeychainKey);
    } catch (_) {
      // 清不掉就算了，读的时候本地库优先，不会再被它影响
    }
    await _db.removeSetting(legacyFallbackKey);
  }
}

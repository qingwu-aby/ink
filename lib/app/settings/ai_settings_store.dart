import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../data/db/app_database.dart';
import '../../domain/llm/llm_client.dart';
import 'local_secrets.dart';

/// AI 配置的持久化：全部字段都进本地 SQLite。
///
/// API Key 以前放在系统钥匙串，安卓备份还原/重装后会读不出来；现在跟其它字段
/// 一样落在库文件里，见 [LocalSecretStore] 的说明。
class AiSettingsStore {
  AiSettingsStore(this._db, {FlutterSecureStorage? storage})
      : _secrets = LocalSecretStore(
          _db,
          localKey: _kLocalKey,
          legacyKeychainKey: _kLegacyKeychainKey,
          legacyFallbackKey: '$_kLegacyKeychainKey.fallback',
          legacyStorage: storage,
        );

  final AppDatabase _db;
  final LocalSecretStore _secrets;

  static const _kEnabled = 'ai.enabled';
  static const _kProvider = 'ai.provider';
  static const _kBaseUrl = 'ai.baseUrl';
  static const _kModel = 'ai.model';

  /// 本地库里的 API Key 键；老的 `mopu_llm_api_key` 只用于一次性迁移。
  static const _kLocalKey = 'ai.apiKey';
  static const _kLegacyKeychainKey = 'mopu_llm_api_key';
  static const _kCatalog = 'ai.catalog';
  static const _kSession = 'ai.sessionId';

  Future<bool> isEnabled() async => (await _db.getSetting(_kEnabled)) == '1';

  Future<LlmConfig> load() async {
    final provider = await _db.getSetting(_kProvider) ?? 'deepseek';
    final baseUrl =
        await _db.getSetting(_kBaseUrl) ?? LlmConfig.presets[provider]!.baseUrl;
    final model = await _db.getSetting(_kModel) ??
        LlmConfig.presets[provider]!.defaultModel;
    final config = LlmConfig(
      provider: provider,
      baseUrl: baseUrl,
      model: model,
      apiKey: await readKey() ?? '',
    );
    return resolve(config);
  }

  /// 补上「这个模型走哪个协议族、打哪个地址」，以及 Go 网关要的路由头。
  Future<LlmConfig> resolve(LlmConfig config) async {
    final session = await _ensureSession();
    final catalog = await loadCatalog();
    final entry = catalog[config.model.trim()];
    if (entry == null) {
      return config.copyWith(sessionId: session);
    }
    return config.copyWith(
      modelApi: LlmApi.parse(entry['api']),
      // 目录里的地址可能属于别的网关，只在同一网关内才采用
      apiBaseUrl: _sameGateway(config.baseUrl, '${entry['baseUrl'] ?? ''}')
          ? '${entry['baseUrl'] ?? ''}'
          : '',
      sessionId: session,
    );
  }

  /// Go 网关要求每次请求带一个稳定的 x-opencode-session；装一次生成一次即可。
  Future<String> _ensureSession() async {
    final existing = await _db.getSetting(_kSession);
    if (existing != null && existing.isNotEmpty) return existing;
    final random = Random.secure();
    final id = List.generate(16, (_) => random.nextInt(256))
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    final value = 'kedao-$id';
    await _db.setSetting(_kSession, value);
    return value;
  }

  /// 判断目录里的地址和当前配置是不是同一个网关（都指向 opencode.ai 的 Go 或通用入口）。
  static bool _sameGateway(String configured, String fromCatalog) {
    if (fromCatalog.isEmpty) return false;
    bool isGo(String url) => url.contains('/inference/go/');
    return isGo(configured) == isGo(fromCatalog);
  }

  Future<Map<String, Map<String, String>>> loadCatalog() async {
    final raw = await _db.getSetting(_kCatalog);
    if (raw == null || raw.isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const {};
      final out = <String, Map<String, String>>{};
      decoded.forEach((key, value) {
        if (value is Map) {
          out['$key'] = {
            'api': '${value['api'] ?? ''}',
            'baseUrl': '${value['baseUrl'] ?? ''}',
          };
        }
      });
      return out;
    } on FormatException {
      return const {};
    }
  }

  Future<void> saveCatalog(Map<String, Map<String, String>> catalog) async {
    await _db.setSetting(_kCatalog, jsonEncode(catalog));
  }

  Future<void> save({required bool enabled, required LlmConfig config}) async {
    await _db.setSetting(_kEnabled, enabled ? '1' : '0');
    await _db.setSetting(_kProvider, config.provider);
    await _db.setSetting(_kBaseUrl, config.baseUrl);
    await _db.setSetting(_kModel, config.model);
    await writeKey(config.apiKey);
  }

  Future<String?> readKey() => _secrets.read();

  Future<void> writeKey(String key) => _secrets.write(key);
}

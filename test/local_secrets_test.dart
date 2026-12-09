import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kedao/app/settings/ai_settings_store.dart';
import 'package:kedao/app/settings/sync_settings.dart';
import 'package:kedao/data/db/app_database.dart';
import 'package:kedao/domain/llm/llm_client.dart';
import 'package:kedao/domain/sync/library_io.dart';

/// 同步 Token 与 AI API Key 必须存在本地库文件里。
///
/// 回归背景：这两样以前放在系统钥匙串，安卓从备份还原/重装之后读不出来，
/// 用户看到的就是「书还在，同步信息和 AI 配置全没了」。
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async => db.close());

  test('同步 Token 写进本地库，换一个 store 实例还能读到（模拟重启）', () async {
    await SyncSettingsStore(db).save(
      const SyncSettings(
          repository: 'o/r', branch: 'main', token: 'ghp_abc123'),
    );

    // 直接确认落库的键，不依赖读取逻辑
    expect(await db.getSetting('sync.token'), 'ghp_abc123');

    // 新建实例 = 重开 App：没有钥匙串也要读得回来
    final reloaded = await SyncSettingsStore(db).load();
    expect(reloaded.token, 'ghp_abc123');
    expect(reloaded.repository, 'o/r');
    expect(reloaded.isReady, isTrue);
  });

  test('老版本存在钥匙串不可用回退键里的 Token 会自动迁移', () async {
    await db.setSetting('mopu_sync_token.fallback', 'legacy-token');

    final token = await SyncSettingsStore(db).readToken();

    expect(token, 'legacy-token');
    expect(await db.getSetting('sync.token'), 'legacy-token');
    // 迁移完就把旧键删掉，避免两处各存一份
    expect(await db.getSetting('mopu_sync_token.fallback'), isNull);
  });

  test('清空 Token 时本地库和旧键一起清掉', () async {
    final store = SyncSettingsStore(db);
    await store.writeToken('ghp_x');
    await store.writeToken('   ');

    expect(await db.getSetting('sync.token'), isNull);
    expect(await store.readToken(), isNull);
    expect(await db.getSetting('mopu_sync_token.fallback'), isNull);
  });

  test('AI API Key 同样落在本地库，旧回退键可迁移', () async {
    final store = AiSettingsStore(db);
    await store.save(
      enabled: true,
      config: const LlmConfig(
          provider: 'deepseek', baseUrl: '', model: 'm', apiKey: 'sk-1'),
    );
    expect(await db.getSetting('ai.apiKey'), 'sk-1');
    expect(await AiSettingsStore(db).readKey(), 'sk-1');

    await db.setSetting('mopu_llm_api_key.fallback', 'sk-legacy');
    await db.removeSetting('ai.apiKey');
    expect(await AiSettingsStore(db).readKey(), 'sk-legacy');
    expect(await db.getSetting('ai.apiKey'), 'sk-legacy');
  });

  test('同步文件里不带任何密钥：正文可以上云，配置只在本地', () async {
    await SyncSettingsStore(db).save(
      const SyncSettings(
          repository: 'o/r', branch: 'main', token: 'ghp_secret'),
    );
    await AiSettingsStore(db).writeKey('sk-secret');

    final bundle = await exportLibrary(db, deviceId: 'dev1');
    final text = bundle.encode();

    expect(text.contains('ghp_secret'), isFalse);
    expect(text.contains('sk-secret'), isFalse);
    expect(text.contains('ghp_secret'.length.toString()), isFalse);
  });
}

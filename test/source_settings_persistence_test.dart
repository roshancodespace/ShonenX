import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/source_engine/adapters/anime_source_adapter.dart';
import 'package:shonenx/source_engine/adapters/base_source_adapter.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/models/source_setting.dart';
import 'package:shonenx/source_engine/providers/source_settings_provider.dart';

class _PendingAdapter extends Fake implements BaseSourceAdapter {
  final result = Completer<bool>();

  @override
  Future<bool> saveSetting(String settingId, dynamic value) => result.future;
}

class _ExtensionSource extends Fake implements fw.ExtensionSource {}

class _Session extends Fake implements fw.ExtensionSession {
  @override
  Future<List<fw.SourcePreference>> getPreferences() async => [
    fw.SourcePreference(
      key: 'text',
      title: 'Text',
      type: 'text',
      defaultValue: 'default',
    ),
    fw.SourcePreference(
      key: 'empty',
      title: 'Empty',
      type: 'text',
      defaultValue: 'default',
      value: '',
    ),
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('source settings are only changed after runtime confirmation', () async {
    SharedPreferences.setMockInitialValues({'source_setting_test_text': 'old'});
    final storage = await SharedPreferences.getInstance();
    final container = ProviderContainer.test(overrides: [
      sharedPreferencesProvider.overrideWithValue(storage),
    ]);
    final provider = sourceSettingsProvider('test');
    final notifier = container.read(provider.notifier);
    final rejected = _PendingAdapter();
    final pending = notifier.updateSetting('text', 'rejected', mediaSource: rejected);
    expect(container.read(provider)['text'], 'old');
    expect(storage.getString('source_setting_test_text'), 'old');
    expect(await notifier.updateSetting('text', 'other', mediaSource: rejected), isFalse);
    rejected.result.complete(false);
    expect(await pending, isFalse);
    expect(container.read(provider)['text'], 'old');
    expect(storage.getString('source_setting_test_text'), 'old');

    final accepted = _PendingAdapter();
    final save = notifier.updateSetting('text', 'new', mediaSource: accepted);
    accepted.result.complete(true);
    expect(await save, isTrue);
    expect(container.read(provider)['text'], 'new');
    expect(storage.getString('source_setting_test_text'), 'new');
  });

  test('runtime schema replaces stale local display values', () async {
    SharedPreferences.setMockInitialValues({'source_setting_test_text': 'old'});
    final storage = await SharedPreferences.getInstance();
    final container = ProviderContainer.test(overrides: [
      sharedPreferencesProvider.overrideWithValue(storage),
    ]);
    final provider = sourceSettingsProvider('test');
    final notifier = container.read(provider.notifier);
    const schema = [
      SourceSetting(
        id: 'text', name: 'Text', description: '', type: SettingType.text,
        defaultValue: 'runtime',
      ),
    ];
    notifier.syncSchemaDefaults(schema);
    expect(container.read(provider)['text'], 'old');
    notifier.syncSchemaDefaults(schema, runtimeAuthoritative: true);
    expect(container.read(provider)['text'], 'runtime');
  });

  test('text preferences preserve supplied defaults and explicit empty values', () async {
    final source = AnimeSourceAdapter(
      sourceInfo: const SourceInfo(
        id: 'test', name: 'Test', type: SourceType.extension,
        mediaType: MediaType.ANIME, baseUrl: 'https://example.org',
      ),
      source: _ExtensionSource(),
      session: _Session(),
    );
    final schema = await source.getSettingsSchema();
    expect(schema[0].defaultValue, 'default');
    expect(schema[1].defaultValue, '');
  });
}

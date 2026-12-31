import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/source_engine/adapters/base_source_adapter.dart';
import 'package:shonenx/source_engine/models/source_setting.dart';
import 'package:shonenx/source_engine/providers/media_source.dart';

final sourceSettingsProvider =
    NotifierProvider.family<
      SourceSettingsNotifier,
      Map<String, dynamic>,
      String
    >(SourceSettingsNotifier.new, name: 'sourceSettingsProvider');

class SourceSettingsNotifier extends Notifier<Map<String, dynamic>> {
  late final SharedPreferences _storage = ref.read(sharedPreferencesProvider);

  SourceSettingsNotifier(this.sourceId);

  final String sourceId;

  @override
  Map<String, dynamic> build() {
    return _loadSettings();
  }

  Map<String, dynamic> _loadSettings() {
    final keys = _storage.getKeys();
    final map = <String, dynamic>{};
    final prefixes = [
      if (sourceId.startsWith('inbuilt:'))
        'source_setting_${sourceId.substring(8)}_',
      'source_setting_${sourceId}_',
    ];
    for (final prefix in prefixes) {
      for (final key in keys) {
        if (key.startsWith(prefix)) {
          map[key.substring(prefix.length)] = _storage.get(key);
        }
      }
    }
    return map;
  }

  final _pending = <String>{};

  Future<bool> updateSetting(
    String settingId,
    dynamic value, {
    MediaSource? mediaSource,
  }) async {
    if (value is! String && value is! bool && value is! int &&
        value is! double && value is! List) return false;
    if (!_pending.add(settingId)) return false;

    final adapter = mediaSource is BaseSourceAdapter ? mediaSource : null;
    try {
      if (adapter != null && !await adapter.saveSetting(settingId, value)) {
        return false;
      }
      if (!ref.mounted) return false;

      final key = 'source_setting_${sourceId}_$settingId';
      var persisted = false;
      try {
        persisted = await _persist(key, value);
      } catch (_) {
        // For extension settings, the runtime is authoritative.
      }
      if (!ref.mounted || (!persisted && adapter == null)) return false;
      state = {...state, settingId: value};
      return true;
    } catch (_) {
      return false;
    } finally {
      _pending.remove(settingId);
    }
  }

  Future<bool> _persist(String key, dynamic value) {
    if (value is String) return _storage.setString(key, value);
    if (value is bool) return _storage.setBool(key, value);
    if (value is int) return _storage.setInt(key, value);
    if (value is double) return _storage.setDouble(key, value);
    if (value is List) {
      return _storage.setStringList(key, value.map((e) => e.toString()).toList());
    }
    return Future.value(false);
  }

  void syncSchemaDefaults(
    List<SourceSetting> schema, {
    bool runtimeAuthoritative = false,
  }) {
    final updated = Map<String, dynamic>.from(state);
    var changed = false;
    for (final setting in schema) {
      final value = setting.defaultValue;
      if (_pending.contains(setting.id) || value == null) continue;
      if ((!updated.containsKey(setting.id) || runtimeAuthoritative) &&
          updated[setting.id] != value) {
        updated[setting.id] = value;
        changed = true;
      }
    }
    if (changed) state = updated;
  }

  dynamic getSetting(String settingId, {dynamic defaultValue}) {
    return state[settingId] ?? defaultValue;
  }
}

import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/features/player/domain/media_kit_prefs.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/shared/utils/debounced_preference_writer.dart';

class MediaKitPrefsNotifier extends Notifier<MediaKitPrefs> {
  static const _key = 'media_kit_prefs';

  late DebouncedPreferenceWriter _writer;

  SharedPreferences get _storage => ref.read(sharedPreferencesProvider);

  @override
  MediaKitPrefs build() {
    final storage = _storage;
    _writer = DebouncedPreferenceWriter(
      storage,
      _key,
      delay: const Duration(milliseconds: 500),
    );
    ref.onDispose(_writer.flush);

    final json = storage.getString(_key);
    if (json != null) {
      try {
        return MediaKitPrefs.fromJson(json);
      } catch (_) {}
    }
    String defaultHwdec = 'auto-copy';
    try {
      if (Platform.isAndroid || Platform.isIOS) defaultHwdec = 'auto-safe';
    } catch (_) {}
    return MediaKitPrefs(hwdec: defaultHwdec);
  }

  void updatePrefs(MediaKitPrefs newPrefs) {
    if (state == newPrefs) return;
    state = newPrefs;
    _writer.schedule(newPrefs.toJson());
  }
}

final mediaKitPrefsProvider =
    NotifierProvider.autoDispose<MediaKitPrefsNotifier, MediaKitPrefs>(
      MediaKitPrefsNotifier.new,
    );

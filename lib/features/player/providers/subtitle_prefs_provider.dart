import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/shared/utils/debounced_preference_writer.dart';
import 'package:shonenx/features/player/domain/subtitle_prefs.dart';

class SubtitlePrefsNotifier extends Notifier<SubtitlePrefs> {
  static const _key = 'subtitle_prefs';
  late DebouncedPreferenceWriter _writer;

  @override
  SubtitlePrefs build() {
    final prefs = ref.read(sharedPreferencesProvider);
    _writer = DebouncedPreferenceWriter(prefs, _key);
    ref.onDispose(_writer.flush);
    final jsonStr = prefs.getString(_key);
    if (jsonStr != null) {
      try {
        return SubtitlePrefs.fromMap(jsonDecode(jsonStr));
      } catch (e) {
        // Fallback to default
      }
    }
    return const SubtitlePrefs();
  }

  void updatePrefs(SubtitlePrefs newPrefs) {
    state = newPrefs;
    _saveDb();
  }

  void _saveDb() => _writer.schedule(jsonEncode(state.toMap()));
}

final subtitlePrefsProvider =
    NotifierProvider.autoDispose<SubtitlePrefsNotifier, SubtitlePrefs>(
      SubtitlePrefsNotifier.new,
    );

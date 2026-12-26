import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/player/domain/player_layout.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';

class PlayerLayoutNotifier extends Notifier<PlayerLayout> {
  static const _key = 'player_layout';
  static const _savedKey = 'saved_player_layouts';

  @override
  PlayerLayout build() {
    final raw = ref.read(sharedPreferencesProvider).getString(_key);
    if (raw != null) {
      try {
        return PlayerLayout.decode(raw);
      } catch (_) {}
    }
    return PlayerLayout.original;
  }

  List<PlayerLayout> get saved {
    final storage = ref.read(sharedPreferencesProvider);
    final layouts = <PlayerLayout>[];
    for (final raw in storage.getStringList(_savedKey) ?? const <String>[]) {
      try {
        layouts.add(PlayerLayout.decode(raw));
      } catch (_) {}
    }
    return layouts;
  }

  Future<void> select(PlayerLayout layout, {bool save = false}) async {
    final storage = ref.read(sharedPreferencesProvider);
    final validated = PlayerLayout.fromJson(layout.toJson());
    if (save) {
      final layouts = saved.where((l) => l.name != validated.name).toList()
        ..add(validated);
      await storage.setStringList(
        _savedKey,
        layouts.map((l) => jsonEncode(l.toJson())).toList(),
      );
    }
    await storage.setString(_key, validated.encode());
    state = validated;
  }

  Future<void> delete(String name) async {
    final storage = ref.read(sharedPreferencesProvider);
    await storage.setStringList(
      _savedKey,
      saved.where((l) => l.name != name).map((l) => l.encode()).toList(),
    );
  }
}

final playerLayoutProvider =
    NotifierProvider<PlayerLayoutNotifier, PlayerLayout>(PlayerLayoutNotifier.new);

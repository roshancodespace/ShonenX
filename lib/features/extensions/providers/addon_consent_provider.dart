import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

/// Persists explicit per-addon user consent for sharing playback or library
/// activity events (`player` / `library` resources).
///
/// Defaults strictly to OFF for every addon.
class AddonConsentStore {
  static const _storageKey = 'shonenx.addon_activity_consent';

  Future<Set<String>> loadConsentedKeys() async {
    final storage = ShonenXExtensionService.instance?.framework.storage;
    if (storage == null) return const {};
    final raw = await storage.getString(_storageKey);
    if (raw == null || raw.isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.whereType<String>().toSet();
      }
    } catch (_) {}
    return const {};
  }

  Future<bool> hasConsent(fw.ExtensionSource source) async {
    final keys = await loadConsentedKeys();
    return keys.contains(source.uniqueKey);
  }

  Future<void> setConsent(fw.ExtensionSource source, bool granted) async {
    final storage = ShonenXExtensionService.instance?.framework.storage;
    if (storage == null) return;
    final keys = Set<String>.from(await loadConsentedKeys());
    if (granted) {
      keys.add(source.uniqueKey);
    } else {
      keys.remove(source.uniqueKey);
    }
    if (keys.isEmpty) {
      await storage.remove(_storageKey);
    } else {
      await storage.setString(_storageKey, jsonEncode(keys.toList()));
    }
  }
}

final addonConsentStoreProvider = Provider<AddonConsentStore>(
  (ref) => AddonConsentStore(),
);

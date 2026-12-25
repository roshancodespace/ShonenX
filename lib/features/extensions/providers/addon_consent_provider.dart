import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

/// Thin Riverpod wrapper over `ExtensionFramework`'s persisted opt-in consent
/// for sharing playback or library activity events.
class AddonConsentStore {
  Future<Set<String>> loadConsentedKeys() async =>
      await ShonenXExtensionService.instance?.framework
          .loadActivityConsentKeys() ??
      const {};

  Future<bool> hasConsent(fw.ExtensionSource source) async =>
      await ShonenXExtensionService.instance?.framework
          .hasActivityConsent(source) ??
      false;

  Future<void> setConsent(fw.ExtensionSource source, bool granted) async {
    await ShonenXExtensionService.instance?.framework
        .setActivityConsent(source, granted);
  }
}

final addonConsentStoreProvider = Provider<AddonConsentStore>(
  (ref) => AddonConsentStore(),
);

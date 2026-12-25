import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/extensions/providers/addon_consent_provider.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

/// Fire-and-forget dispatcher for Stremio `player` and `library` events.
///
/// Never sends any activity unless the user explicitly granted per-addon
/// consent via [AddonConsentStore].
class AddonActivityDispatcher {
  final AddonConsentStore _consent;

  const AddonActivityDispatcher(this._consent);

  Future<void> dispatch(fw.ActivityEvent event) async {
    final service = ShonenXExtensionService.instance;
    if (service == null) return;
    final consented = await _consent.loadConsentedKeys();
    if (consented.isEmpty) return;

    final resource = event.isPlayerEvent ? 'player' : 'library';
    final targets = service.installedSources.where((source) {
      if (!source.isEnabled) return false;
      if (!consented.contains(source.uniqueKey)) return false;
      return source.capabilities.supportsIdentity(resource, event.identity);
    });

    for (final source in targets) {
      unawaited(() async {
        final session = service.framework.openSession(source);
        try {
          await session.emitActivityEvent(event);
        } catch (_) {
          // Activity events are best-effort and must never disrupt playback.
        } finally {
          await session.dispose();
        }
      }());
    }
  }
}

final addonActivityDispatcherProvider = Provider<AddonActivityDispatcher>(
  (ref) => AddonActivityDispatcher(ref.watch(addonConsentStoreProvider)),
);

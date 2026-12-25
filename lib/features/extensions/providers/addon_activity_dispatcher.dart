import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

/// Thin wrapper delegating consent-gated `player`/`library` event dispatch to
/// `ExtensionFramework.dispatchActivityEvent`.
class AddonActivityDispatcher {
  const AddonActivityDispatcher();

  Future<void> dispatch(fw.ActivityEvent event) async {
    await ShonenXExtensionService.instance?.framework
        .dispatchActivityEvent(event);
  }
}

final addonActivityDispatcherProvider = Provider<AddonActivityDispatcher>(
  (ref) => const AddonActivityDispatcher(),
);

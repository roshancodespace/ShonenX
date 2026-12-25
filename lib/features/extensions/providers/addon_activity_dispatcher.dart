import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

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

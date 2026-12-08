import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/source_engine/framework_integration.dart';

final runtimeUpdateProvider = FutureProvider.autoDispose<String?>((ref) async {
  final service = ShonenXExtensionService.instance;
  if (service == null) return null;
  final jvm = service.framework.runtimes.find('jvm');
  if (jvm == null || !jvm.status.isReady) return null;
  return null;
});

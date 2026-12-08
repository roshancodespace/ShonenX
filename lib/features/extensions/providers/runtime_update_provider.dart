import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/source_engine/framework_integration.dart';

const String kRuntimeHostVersionKey = 'jvm_runtime_host_version';
const String _latestReleaseApi =
    'https://api.github.com/repos/roshancodespace/shonenx_extension_runtime/releases/latest';

/// Fetches the latest release tag from `shonenx_extension_runtime` if it
/// contains the bridge artifact for the current platform.
Future<String?> fetchLatestRuntimeHostTag() async {
  final expectedAsset = Platform.isAndroid
      ? 'extension_runtime_host.apk'
      : 'extension_desktop_runtime.jar';
  try {
    final res = await http
        .get(
          Uri.parse(_latestReleaseApi),
          headers: const {'Accept': 'application/vnd.github+json'},
        )
        .timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) return null;
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final tag = (data['tag_name'] as String?)?.trim();
    if (tag == null || tag.isEmpty) return null;
    final assets = data['assets'] as List<dynamic>? ?? const [];
    final hasAsset = assets.any(
      (a) => a is Map && a['name'] == expectedAsset,
    );
    return hasAsset ? tag : null;
  } catch (_) {
    return null;
  }
}

final runtimeUpdateProvider = FutureProvider.autoDispose<String?>((ref) async {
  final service = ShonenXExtensionService.instance;
  if (service == null) return null;
  final jvm = service.framework.runtimes.find('jvm');
  if (jvm == null || !jvm.status.isReady) return null;

  final latestTag = await fetchLatestRuntimeHostTag();
  if (latestTag == null) return null;

  final prefs = ref.read(sharedPreferencesProvider);
  final installedTag = prefs.getString(kRuntimeHostVersionKey);
  if (installedTag == latestTag) return null;
  return latestTag;
});

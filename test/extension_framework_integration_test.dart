import 'dart:async';
import 'dart:io';

import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/source_engine/framework_integration.dart';

class _StubTransport implements RuntimeTransport {
  @override
  Future<bool> cancel(String tokenId) async => true;

  @override
  Future<dynamic> invoke(
    String method,
    Map<String, dynamic> arguments, {
    Duration timeout = const Duration(minutes: 2),
    CancellationToken? cancellationToken,
  }) async {
    if (method == 'search') {
      return {
        'list': [
          {'title': 'Naruto', 'url': '/naruto'}
        ],
        'hasNextPage': false,
      };
    }
    return null;
  }

  @override
  Stream<dynamic> invokeStream(
    String method,
    Map<String, dynamic> arguments, {
    CancellationToken? cancellationToken,
  }) =>
      const Stream.empty();
}

class _StubRuntime extends RuntimeProvider {
  final _transport = _StubTransport();
  final _ctrl = StreamController<RuntimeStatus>.broadcast();

  @override
  String get id => 'jvm';

  @override
  String get displayName => 'Stub JVM';

  @override
  Set<HostPlatform> get supportedPlatforms => HostPlatform.values.toSet();

  @override
  RuntimeStatus get status =>
      const RuntimeStatus(runtimeId: 'jvm', state: RuntimeState.ready);

  @override
  Stream<RuntimeStatus> get statusStream => _ctrl.stream;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<void> provision({
    bool force = false,
    void Function(RuntimeProvisionProgress progress)? onProgress,
  }) async {}

  @override
  Future<RuntimeTransport> initializeRuntime() async => _transport;

  @override
  RuntimeTransport? get transport => _transport;

  @override
  Future<void> dispose() async => _ctrl.close();
}

void main() {
  test('ShonenXExtensionService integrates extension_framework via public API', () async {
    final tempDir = await Directory.systemTemp.createTemp('shonenx_fw_test_');
    try {
      final service = await ShonenXExtensionService.create(
        storageDirectory: tempDir,
        storage: MemoryExtensionStorage(),
        registerDefaultRuntimes: false,
        runtimes: [_StubRuntime()],
      );

      expect(await service.isJvmRuntimeAvailable(), isTrue);
      expect(service.framework.engines.all.map((e) => e.id), [
        'aniyomi',
        'kotatsu',
        'cloudstream',
        'sora',
        'lnreader',
        'stremio',
        'nuvio',
      ]);

      const source = ExtensionSource(
        id: 'test-src',
        engineId: 'aniyomi',
        name: 'Test Manga',
        mediaType: MediaType.manga,
        isInstalled: true,
      );
      final page = await service.searchSource(source, 'naruto');
      expect(page.items.single.title, 'Naruto');

      await service.dispose();
    } finally {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    }
  });
}


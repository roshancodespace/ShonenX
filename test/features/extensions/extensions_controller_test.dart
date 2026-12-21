import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/features/extensions/models/unified_source.dart';
import 'package:shonenx/features/extensions/providers/extensions_provider.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/source_registry.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

class _FakeEngine extends Fake implements fw.ExtensionEngine {
  final Map<String, Completer<void>> installCompleters = {};
  final Completer<void> fetchAvailableCompleter = Completer<void>();
  final List<fw.ExtensionSource> installed = [];
  final List<String> updates = [];
  final Set<String> failingUpdates = {};

  @override
  String get id => 'fake-engine';

  @override
  String get displayName => 'Fake Engine';

  @override
  String? get requiredRuntimeId => null;

  @override
  Set<fw.MediaType> get supportedMediaTypes => {fw.MediaType.manga};

  @override
  Set<fw.HostPlatform> get supportedPlatforms => fw.HostPlatform.values.toSet();

  @override
  bool get isSupportedOnCurrentPlatform => true;

  @override
  Future<void> initialize(fw.EngineContext context) async {}

  @override
  Future<List<fw.ExtensionSource>> fetchAvailable({
    fw.MediaType? mediaType,
    bool forceRefresh = false,
  }) async {
    if (!fetchAvailableCompleter.isCompleted) {
      await fetchAvailableCompleter.future;
    }
    return const [];
  }

  @override
  Future<List<fw.ExtensionSource>> fetchInstalled({
    fw.MediaType? mediaType,
  }) async => List.of(installed);

  @override
  Future<void> update(
    fw.ExtensionSource source, {
    void Function(double progress)? onProgress,
  }) async {
    updates.add(source.packageKey);
    if (failingUpdates.contains(source.packageKey)) throw StateError('Download failed');
    for (var i = 0; i < installed.length; i++) {
      if (installed[i].packageKey == source.packageKey) {
        installed[i] = installed[i].copyWith(hasUpdate: false, version: '2.0.0');
      }
    }
  }

  @override
  Future<void> install(
    fw.ExtensionSource source, {
    void Function(double progress)? onProgress,
  }) async {
    final completer = installCompleters[source.id];
    if (completer != null) {
      await completer.future;
    }
  }

  @override
  Future<void> dispose() async {}
}

UnifiedSource _makeAvailableSource(String id) {
  return UnifiedSource.fromBridgeSource(
    fw.ExtensionSource(
      id: id,
      engineId: 'fake-engine',
      name: 'Source $id',
      mediaType: fw.MediaType.manga,
      lang: 'en',
      version: '1.0.0',
      isInstalled: false,
    ),
  );
}

Future<(ShonenXExtensionService, Directory, _FakeEngine)> _createFakeService() async {
  final tempDir = await Directory.systemTemp.createTemp(
    'shonenx_ext_ctrl_test_',
  );
  final service = await ShonenXExtensionService.create(
    storageDirectory: tempDir,
    storage: fw.MemoryExtensionStorage(),
    registerDefaultRuntimes: false,
  );
  for (final id in const ['aniyomi', 'kotatsu', 'cloudstream', 'sora']) {
    service.framework.engines.unregister(id);
  }
  final fakeEngine = _FakeEngine();
  service.framework.engines.register(fakeEngine);
  return (service, tempDir, fakeEngine);
}

void main() {
  testWidgets('Update All deduplicates packages and continues after failures', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final (service, tempDir, engine) = (await tester.runAsync(_createFakeService))!;
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    fw.ExtensionSource installed(String id, String pkg) => fw.ExtensionSource(
      id: id,
      name: pkg,
      engineId: engine.id,
      mediaType: fw.MediaType.manga,
      version: '1.0.0',
      latestVersion: '2.0.0',
      isInstalled: true,
      hasUpdate: true,
      metadata: {'pkgName': pkg},
    );
    engine.installed.addAll([
      installed('s1', 'pkg1'),
      installed('s2', 'pkg1'),
      installed('s3', 'pkg2'),
    ]);
    engine.failingUpdates.add('fake-engine:pkg1');
    engine.fetchAvailableCompleter.complete();

    try {
      await tester.runAsync(() => service.refreshInstalledSources());
      late BuildContext capturedContext;
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(home: Consumer(builder: (context, ref, _) {
          capturedContext = context;
          ref.watch(extensionsControllerProvider);
          return const Scaffold(body: SizedBox.shrink());
        })),
      ));
      await container.read(extensionsControllerProvider.notifier)
          .updateAllSources(capturedContext);
      expect(engine.updates, ['fake-engine:pkg1', 'fake-engine:pkg2']);
      expect(service.installedSources.last.hasUpdate, isFalse);
      expect(container.read(extensionsControllerProvider), isEmpty);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      await tester.runAsync(() async {
        await service.dispose();
        await tempDir.delete(recursive: true);
      });
    }
  });


  testWidgets(
    'ExtensionsController survives screen close while batch installs are in flight',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final setup = await tester.runAsync(_createFakeService);
      final (service, tempDir, fakeEngine) = setup!;
      fakeEngine.fetchAvailableCompleter.complete();

      final install1 = Completer<void>();
      final install2 = Completer<void>();
      fakeEngine.installCompleters['s1'] = install1;
      fakeEngine.installCompleters['s2'] = install2;

      late ExtensionsController controller;
      late BuildContext capturedContext;
      var showScreen = true;
      late void Function(VoidCallback) setHostState;

      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );

      try {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              home: StatefulBuilder(
                builder: (context, setState) {
                  setHostState = setState;
                  if (!showScreen) {
                    return const Scaffold(body: SizedBox.shrink());
                  }
                  return Consumer(
                    builder: (context, ref, _) {
                      ref.watch(extensionsControllerProvider);
                      controller = ref.read(
                        extensionsControllerProvider.notifier,
                      );
                      capturedContext = context;
                      return const Scaffold(body: Text('Extensions'));
                    },
                  );
                },
              ),
            ),
          ),
        );

        final initialVersion = container.read(extensionCatalogVersionProvider);

        final future1 = controller.installSource(
          capturedContext,
          _makeAvailableSource('s1'),
        );
        final future2 = controller.installSource(
          capturedContext,
          _makeAvailableSource('s2'),
        );

        expect(container.read(extensionsControllerProvider), {'s1', 's2'});

        // Simulate closing the extensions screen while installs are still running.
        setHostState(() => showScreen = false);
        await tester.pumpAndSettle();

        // Provider remains mounted and tracks active installs via KeepAliveLink.
        expect(container.read(extensionsControllerProvider), {'s1', 's2'});

        install1.complete();
        await future1;
        expect(container.read(extensionsControllerProvider), {'s2'});

        install2.complete();
        await future2;

        expect(
          container.read(extensionCatalogVersionProvider),
          greaterThan(initialVersion),
        );
        expect(container.read(extensionsControllerProvider), isEmpty);

        // Allow autoDispose microtask/timer to run after KeepAliveLinks close.
        await tester.pump();
      } finally {
        container.dispose();
        await tester.runAsync(() async {
          await service.dispose();
          if (await tempDir.exists()) {
            await tempDir.delete(recursive: true);
          }
        });
      }
    },
  );

  testWidgets(
    'ExtensionsController does not throw when container is disposed mid-flight',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final setup = await tester.runAsync(_createFakeService);
      final (service, tempDir, fakeEngine) = setup!;

      final installCompleter = Completer<void>();
      fakeEngine.installCompleters['s1'] = installCompleter;

      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );

      try {
        late ExtensionsController controller;
        late BuildContext capturedContext;

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              home: Consumer(
                builder: (context, ref, _) {
                  ref.watch(extensionsControllerProvider);
                  controller = ref.read(extensionsControllerProvider.notifier);
                  capturedContext = context;
                  return const Scaffold(body: SizedBox.shrink());
                },
              ),
            ),
          ),
        );

        final installFuture = controller.installSource(
          capturedContext,
          _makeAvailableSource('s1'),
        );

        // Force-dispose the container while both background update check and install are awaiting.
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();

        fakeEngine.fetchAvailableCompleter.complete();
        installCompleter.complete();

        await expectLater(installFuture, completes);
        await tester.pump();
      } finally {
        await tester.runAsync(() async {
          await service.dispose();
          if (await tempDir.exists()) {
            await tempDir.delete(recursive: true);
          }
        });
      }
    },
  );
}

import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/foundation.dart';
import 'package:shonenx/features/player/presentation/widgets/in_app_pip_host.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/core/localization/cantonese_localizations_delegate.dart';
import 'package:shonenx/core/localization/app_translation_scope.dart';
import 'package:shonenx/shared/providers/locale_prefs_provider.dart';
import 'package:flutter_single_instance/flutter_single_instance.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/app_init.dart';
import 'package:shonenx/shared/providers/database_provider.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/shared/providers/theme_prefs_provider.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/core/router/app_launch_uri.dart';
import 'package:shonenx/core/router/app_router.dart';
import 'package:shonenx/core/router/desktop_deep_link_registrar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/network/doh/doh_resolver.dart';
import 'package:shonenx/core/network/session_manager.dart';
import 'package:shonenx/core/remote_config/ui/remote_config_listener.dart';
import 'package:shonenx/core/theme/app_theme.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/core/utils/android_exit_diagnostics.dart';
import 'package:shonenx/features/discord/providers/discord_rpc_provider.dart';
import 'package:shonenx/features/security/presentation/security_gate_wrapper.dart';
import 'package:shonenx/features/tracking/engine/sync_engine.dart';
import 'package:shonenx/features/tracking/providers/tracking_queue_provider.dart';
import 'package:shonenx/shared/widgets/app_title_bar.dart';
import 'package:shonenx/shared/widgets/global_background.dart';

final _trackingSyncLifecycleProvider = Provider<void>((ref) {
  Timer? timer;
  bool foreground = true;
  void retry() {
    if (!ref.mounted || !foreground || ref.read(trackingQueueProvider).isEmpty)
      return;
    unawaited(ref.read(syncEngineProvider).retryPending());
    // Retry only while the queue still has work; stop the timer as soon as
    // it drains instead of letting it fire every 2 minutes forever.
    if (ref.read(trackingQueueProvider).isEmpty) timer?.cancel();
  }

  void schedule() {
    timer?.cancel();
    timer = null;
    if (foreground && ref.read(trackingQueueProvider).isNotEmpty) {
      timer = Timer.periodic(const Duration(minutes: 2), (_) => retry());
    }
  }

  ref.listen(
    trackingQueueProvider.select((queue) => queue.isNotEmpty),
    (_, _) => schedule(),
  );
  final listener = AppLifecycleListener(
    onResume: () {
      foreground = true;
      retry();
      schedule();
    },
    onPause: () {
      foreground = false;
      schedule();
    },
  );
  ref.onDispose(() {
    timer?.cancel();
    listener.dispose();
  });
  Future.microtask(() {
    if (!ref.mounted) return;
    retry();
    schedule();
  });
});

final _log = AppLogger.scope('Main');
final _riverpodLog = AppLogger.scope('RiverpodObserver');

void main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  final launchUri = findAppLaunchUri(args, windows: Platform.isWindows);
  final themeUri = launchUri != null && isThemeFileUri(launchUri)
      ? Uri.base.resolveUri(launchUri)
      : null;
  final startupUri = themeUri == null ? launchUri : null;
  AppInit.pendingThemeFileUri = themeUri;

  PaintingBinding.instance.imageCache.maximumSize = 250;
  PaintingBinding.instance.imageCache.maximumSizeBytes = 50 << 20;
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    if (!await FlutterSingleInstance().isFirstInstance()) {
      await FlutterSingleInstance().focus({
        'args': themeUri == null ? args : [themeUri.toString()],
      });
      exit(0);
    }
    FlutterSingleInstance.onFocus = (metadata) {
      final arguments = metadata['args'];
      if (arguments is! List) return;
      final uri = findAppLaunchUri(
        arguments.whereType<String>(),
        windows: Platform.isWindows,
      );
      if (uri != null && isThemeFileUri(uri)) {
        AppInit.pendingThemeFileUri = uri;
      }
    };
  }

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    _log.e(
      'FlutterError: ${details.exception}',
      details.exception,
      details.stack,
    );
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    _log.e('PlatformDispatcherError: $error', error, stack);
    return true;
  };

  final log = _log.child('main');
  final sw = Stopwatch()..start();
  try {
    unawaited(AppLogger.init());

    log.i('App starting');
    log.i('Args: $args');

    final prefsFuture = SharedPreferences.getInstance();
    final init = AppInit();
    final sharedPreference =
        (await Future.wait<Object>([
              prefsFuture,
              init.init(prefsFuture: prefsFuture),
            ]))[0]
            as SharedPreferences;
    log.i('AppInit and SharedPreferences ready in ${sw.elapsedMilliseconds}ms');
    DohResolver.instance.init(sharedPreference);
    SessionManager().initWithPrefs(sharedPreference);
    if (Platform.isAndroid) {
      unawaited(logPreviousAndroidExit(sharedPreference));
    }

    runApp(
      ProviderScope(
        observers: [RiverpodLogger()],
        overrides: [
          startupUriProvider.overrideWithValue(startupUri),
          databaseProvider.overrideWith((ref) => init.isar),
          sharedPreferencesProvider.overrideWith((ref) => sharedPreference),
        ],
        child: const ShonenXApp(),
      ),
    );
    if (Platform.isLinux || Platform.isWindows) {
      unawaited(registerDesktopDeepLinks());
    }
  } catch (e, st) {
    _log.e(e.toString(), e, st);

    runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: const Color(0xFF8B0000),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Initialization Failed:\n\n$e\n\n$st',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ShonenXApp extends ConsumerWidget {
  const ShonenXApp({super.key});

  static final _log = AppLogger.scope(ShonenXApp);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final log = _log.child('build');

    // Eagerly initialize Discord RPC at app startup / hot restart
    ref.listen(discordRpcProvider, (_, __) {});
    ref.watch(_trackingSyncLifecycleProvider);

    final themePrefs = ref.watch(themePrefsProvider);
    final isExpressive = ref.watch(
      uiPrefsProvider.select(
        (u) => u.settingsStyle == SettingsStyle.expressive,
      ),
    );
    final appLocale = ref.watch(appLocaleProvider);
    log.d('Theme changed: ${themePrefs.themeMode}, Locale: $appLocale');

    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        final lightTheme = AppTheme.light(
          themePrefs,
          themePrefs.useDynamic ? lightDynamic : null,
          isExpressive: isExpressive,
        );
        final darkTheme = AppTheme.dark(
          themePrefs,
          themePrefs.useDynamic ? darkDynamic : null,
          isExpressive: isExpressive,
        );

        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'ShonenX',
          locale: appLocale,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocaleUtils.supportedLocales,
          themeMode: themePrefs.themeMode,
          theme: lightTheme,
          darkTheme: darkTheme,
          scrollBehavior: const MaterialScrollBehavior().copyWith(
            scrollbars: false,
            dragDevices: {
              PointerDeviceKind.touch,
              PointerDeviceKind.mouse,
              PointerDeviceKind.trackpad,
              PointerDeviceKind.stylus,
              PointerDeviceKind.unknown,
            },
          ),
          routerConfig: ref.watch(routerProvider),
          builder: (context, child) {
            if (child == null) return const SizedBox.shrink();

            GlobalUI.uiScaleFactor = themePrefs.uiScaleFactor;
            GlobalUI.uiRoundness = themePrefs.uiRoundness;

            final textScaledChild = Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(themePrefs.fontScaleFactor),
                ),
                child: child,
              ),
            );

            return AppTranslationScope(
              child: RemoteConfigListener(
                child: GlobalBackground(
                  child: AppWindowFrame(
                    child: SecurityGateWrapper(
                      child: InAppPipHost(child: textScaledChild),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

final class RiverpodLogger extends ProviderObserver {
  static final _log = _riverpodLog;

  @override
  void didUpdateProvider(
    ProviderObserverContext context,
    Object? previousValue,
    Object? newValue,
  ) {
    final providerName = context.provider.name ?? 'UnknownProvider';

    if (providerName != 'debug') return;

    final log = _log.child(providerName);

    log.section('State Update');
    log.i('Previous: $previousValue');
    log.i('New: $newValue');
  }
}

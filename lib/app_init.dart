import 'dart:async';
import 'dart:io';

import 'package:anymex_extension_runtime_bridge/Settings/KvStore.dart';
import 'package:anymex_extension_runtime_bridge/anymex_extension_runtime_bridge.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import 'package:isar_community/isar.dart';
import 'package:media_kit/media_kit.dart';
import 'package:path_provider/path_provider.dart';
import 'package:rhttp/rhttp.dart';
import 'package:shonenx/core/caching/cache_manager.dart';
import 'package:shonenx/core/caching/domain/cache_entry.dart';
import 'package:shonenx/core/services/notification_service.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/features/discovery/domain/media_preference.dart';
import 'package:shonenx/features/discovery/domain/media_source_preference.dart';
import 'package:shonenx/features/downloads/domain/models/download_task.dart';
import 'package:shonenx/features/extensions/providers/extension_service_provider.dart';
import 'package:shonenx/features/history/domain/models/watch_history_entry.dart';
import 'package:shonenx/features/history/domain/models/read_history_entry.dart';
import 'package:shonenx/features/history/domain/models/history_entry.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/features/library/domain/models/library_entry.dart';
import 'package:shonenx/features/notifications/domain/models/app_notification_item.dart';
import 'package:shonenx/features/notifications/domain/models/notification_subscription.dart';
import 'package:shonenx/features/tracking/domain/isar_tracker_link.dart';
import 'package:window_manager/window_manager.dart';

class AppInit {
  static bool isBridgeInitialized = false;
  static String? pendingDeepLink;

  late final ScopedLogger _log = AppLogger.scope(AppInit);

  late final CacheManager cacheManager;
  late final Isar isar;

  Future<AppInit> init() async {
    final log = _log.child('init');

    log.section('START');

    await Rhttp.init();
    log.s('Rhttp initialized');

    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      await _initWindowManager();
      log.s('Window manager initialized');
    }

    await _initVideoEngines();
    log.s('Video engines initialized');

    await _initDatabase();
    log.s('Database initialized');

    unawaited(_cleanupOldDslProviders());
    unawaited(_initNotifications());

    log.section('DONE');

    return this;
  }

  Future<void> _cleanupOldDslProviders() async {
    final log = _log.child('_cleanupOldDslProviders');
    try {
      final dir = await getApplicationDocumentsDirectory();
      final dslDir = Platform.isAndroid || Platform.isIOS || Platform.isMacOS
          ? Directory(p.join(dir.path, 'dsl_providers'))
          : Directory(p.join(dir.path, 'ShonenX', 'dsl_providers'));

      if (await dslDir.exists()) {
        await dslDir.delete(recursive: true);
        log.i('Deleted old dsl_providers directory');
      }
    } catch (e) {
      log.w('Failed to delete dsl_providers: $e');
    }
  }

  Future<void> _initWindowManager() async {
    final log = _log.child('_initWindowManager');

    try {
      await windowManager.ensureInitialized();

      bool isTilingWm = false;

      if (Platform.isLinux) {
        final env = Platform.environment;
        final desktop = env['XDG_CURRENT_DESKTOP']?.toLowerCase() ?? '';
        final session = env['DESKTOP_SESSION']?.toLowerCase() ?? '';

        isTilingWm =
            desktop.contains('hyprland') ||
            session.contains('hyprland') ||
            env.containsKey('HYPRLAND_INSTANCE_SIGNATURE') ||
            desktop.contains('niri') ||
            session.contains('niri');
      }

      final windowOptions = WindowOptions(
        center: true,

        backgroundColor: Platform.isWindows
            ? const Color(0xFF000000)
            : Colors.transparent,

        titleBarStyle: isTilingWm ? TitleBarStyle.hidden : null,

        windowButtonVisibility: Platform.isLinux && !isTilingWm,
      );

      await windowManager.waitUntilReadyToShow(windowOptions, () async {
        await windowManager.show();
        await windowManager.focus();
      });
    } catch (e, st) {
      log.e('WINDOWMANAGER INIT FAILED', e, st);
      rethrow;
    }
  }

  Future<void> _initDatabase() async {
    final log = _log.child('_initDatabase');

    try {
      final dir = await getDatabaseDirectory('ShonenX');

      isar = await Isar.open(
        [
          CacheEntrySchema,
          LibraryEntrySchema,
          MediaSourcePreferenceSchema,
          MediaPreferenceSchema,
          IsarTrackerLinkSchema,
          WatchHistoryEntrySchema,
          ReadHistoryEntrySchema,
          HistoryEntrySchema,
          DownloadTaskSchema,
          NotificationSubscriptionSchema,
          AppNotificationItemSchema,

          // Bridge
          KvEntrySchema,
        ],
        directory: dir.path,
        name: 'shonenx_db',
        maxSizeMiB: 4096,
      );

      // Perform migration from MediaSourcePreference to MediaPreference
      final hasOldPrefs =
          await isar.mediaSourcePreferences.where().findFirst() != null;
      if (hasOldPrefs) {
        final oldPrefs = await isar.mediaSourcePreferences.where().findAll();
        log.i(
          'Migrating ${oldPrefs.length} MediaSourcePreferences to MediaPreferences...',
        );

        final newPrefs = oldPrefs
            .map(
              (old) => MediaPreference()
                ..mediaTitle = old.mediaTitle
                ..preferredSourceId = old.preferredSourceId
                ..preferredSourceName = old.preferredSourceName
                ..preferredSourceType = old.preferredSourceType
                ..matchedMediaId = old.manualOverrideId
                ..matchedMediaTitle = old.manualOverrideTitle,
            )
            .toList();

        await isar.writeTxn(() async {
          await isar.mediaPreferences.putAll(newPrefs);
          await isar.mediaSourcePreferences.clear();
        });
        log.s('Migration complete');
      }

      // Perform migration from WatchHistoryEntry and ReadHistoryEntry to HistoryEntry
      final hasOldWatch =
          await isar.watchHistoryEntrys.where().findFirst() != null;
      final hasOldRead =
          await isar.readHistoryEntrys.where().findFirst() != null;
      if (hasOldWatch || hasOldRead) {
        final watchEntries = await isar.watchHistoryEntrys.where().findAll();
        final readEntries = await isar.readHistoryEntrys.where().findAll();
        log.i(
          'Migrating ${watchEntries.length} WatchHistory and ${readEntries.length} ReadHistory to HistoryEntry...',
        );

        final newHistoryEntries = <HistoryEntry>[];
        for (final entry in watchEntries) {
          newHistoryEntries.add(
            HistoryEntry()
              ..mediaType = MediaType.ANIME.id
              ..mediaId = entry.animeId
              ..mediaIdMal = entry.animeIdMal
              ..mediaTitle = entry.animeTitle
              ..cover = entry.cover
              ..banner = entry.banner
              ..thumbnailUrl = entry.thumbnailUrl
              ..itemNumber = entry.episodeNumber
              ..itemTitle = entry.episodeTitle
              ..totalItems = entry.totalEpisodes
              ..progress = Duration(
                milliseconds: entry.positionInMilliseconds,
              ).inSeconds
              ..total = Duration(
                milliseconds: entry.durationInMilliseconds,
              ).inSeconds
              ..sourceId = entry.sourceId
              ..sourceName = entry.sourceName
              ..providerId = entry.providerId
              ..externalIdsJson = entry.externalIdsJson
              ..lastUpdated = entry.lastUpdated,
          );
        }
        for (final entry in readEntries) {
          newHistoryEntries.add(
            HistoryEntry()
              ..mediaType = MediaType.MANGA.id
              ..mediaId = entry.mangaId
              ..mediaIdMal = entry.mangaIdMal
              ..mediaTitle = entry.mangaTitle
              ..cover = entry.cover
              ..banner = entry.banner
              ..thumbnailUrl = null
              ..itemNumber = entry.chapterNumber
              ..itemTitle = entry.chapterTitle
              ..totalItems = null
              ..progress = entry.positionPage.toInt()
              ..total = entry.totalPages.toInt()
              ..sourceId = entry.sourceId
              ..sourceName = entry.sourceName
              ..providerId = entry.providerId
              ..externalIdsJson = entry.externalIdsJson
              ..lastUpdated = entry.lastUpdated,
          );
        }

        for (var i = 0; i < newHistoryEntries.length; i += 100) {
          final end = (i + 100 < newHistoryEntries.length)
              ? i + 100
              : newHistoryEntries.length;
          await isar.writeTxn(() async {
            await isar.historyEntrys.putAll(newHistoryEntries.sublist(i, end));
          });
        }

        await isar.writeTxn(() async {
          await isar.watchHistoryEntrys.clear();
          await isar.readHistoryEntrys.clear();
        });
        log.s('History Migration complete');
      }

      log.s('Isar opened');
    } catch (e, st) {
      log.e('DB INIT FAILED', e, st);
      rethrow;
    }
  }

  static Future<void> setupBridge(WidgetRef ref) async {
    final log = AppLogger.scope('AppInit').child('setupBridge');

    try {
      await AnymeXExtensionBridge.init(
        getDirectory: AnymeXExtensionBridge.defaultGetDirectory(
          baseDirectory: await getDatabaseDirectory('ShonenX'),
        ),
        projectName: "ShonenX",
      );

      await AnymeXRuntimeBridge.checkAndInitialize();

      final extManager = Get.find<ExtensionManager>();

      int retryCount = 0;
      while (extManager.managers.isEmpty && retryCount < 100) {
        await Future.delayed(const Duration(milliseconds: 50));
        retryCount++;
      }

      ref.read(extensionAdapterProvider);

      // await extManager.onRuntimeBridgeInitialization();

      log.s('Extension bridge ready');
    } catch (e, st) {
      log.e('BRIDGE INIT FAILED', e, st);
      rethrow;
    } finally {
      isBridgeInitialized = true;
    }
  }

  Future<void> _initNotifications() async {
    final log = _log.child('_initNotifications');

    try {
      await NotificationService.instance.init();
      log.s('Notification service initialized');
    } catch (e, st) {
      log.e('NOTIFICATION INIT FAILED', e, st);
      rethrow;
    }
  }

  static Future<Directory> getDatabaseDirectory(String dirName) async {
    final dir = await getApplicationDocumentsDirectory();
    if (Platform.isAndroid || Platform.isIOS || Platform.isMacOS) {
      return dir;
    } else {
      String dbDir = p.join(dir.path, dirName, 'databases');
      await Directory(dbDir).create(recursive: true);
      return Directory(dbDir);
    }
  }

  static Future<void> _initVideoEngines() async {
    final log = AppLogger.scope('AppInit').child('initVideoEngines');

    MediaKit.ensureInitialized();
    log.i('MediaKit initialized');
  }
}

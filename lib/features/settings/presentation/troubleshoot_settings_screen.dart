import 'package:shonenx/features/insights/activity_session.dart';
import 'package:shonenx/features/insights/insights_repository.dart';

import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shonenx/core/caching/cache_manager.dart';
import 'package:shonenx/core/caching/domain/cache_entry.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/features/comments/api/commentum_auth_service.dart';
import 'package:shonenx/core/network/secure_storage.dart';
import 'package:shonenx/features/tracking/providers/tracker_auth_provider.dart';
import 'package:shonenx/features/discord/providers/discord_provider.dart';
import 'package:shonenx/features/discovery/domain/media_preference.dart';
import 'package:shonenx/features/downloads/domain/models/download_task.dart';
import 'package:shonenx/features/downloads/providers/download_prefs_provider.dart';
import 'package:shonenx/features/downloads/providers/download_provider.dart';
import 'package:shonenx/features/extensions/providers/extension_service_provider.dart';
import 'package:shonenx/features/history/domain/models/history_entry.dart';
import 'package:shonenx/features/library/domain/models/library_entry.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/features/tracking/domain/isar_tracker_link.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/providers/tracker_profile_provider.dart';
import 'package:shonenx/shared/providers/database_provider.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_dialog.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/confirmation_bottom_sheet.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/utils/source_invalidation.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart'
    as fw;

class _CleanupItem {
  final String id;
  final String title;
  final String subtitle;
  final DownloadTask? task;
  final FileSystemEntity? entity;
  bool selected = true;

  _CleanupItem({
    required this.id,
    required this.title,
    required this.subtitle,
    this.task,
    this.entity,
  });
}

class _SelectiveDataCategory {
  final String key;
  final String title;
  final String subtitle;
  final IconData icon;
  final int count;
  final bool isDestructive;
  bool isSelected;

  _SelectiveDataCategory({
    required this.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.count = 0,
    this.isDestructive = false,
    this.isSelected = true,
  });
}

class TroubleshootSettingsScreen extends ConsumerStatefulWidget {
  const TroubleshootSettingsScreen({super.key});

  @override
  ConsumerState<TroubleshootSettingsScreen> createState() =>
      _TroubleshootSettingsScreenState();
}

class _TroubleshootSettingsScreenState
    extends ConsumerState<TroubleshootSettingsScreen> {
  int _mappingsCount = 0;
  int _trackerLinksCount = 0;
  int _unfinishedDownloadsCount = 0;
  int _historyCount = 0;
  int _libraryCount = 0;
  int _cacheCount = 0;
  int _authTokensCount = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCounts();
  }

  Future<void> _loadCounts() async {
    setState(() => _isLoading = true);
    try {
      final isar = ref.read(databaseProvider);
      final mappings = await isar.mediaPreferences.count();
      final trackerLinks = await isar.isarTrackerLinks.count();
      final historyCount = await isar.historyEntrys.count();
      final library = await isar.libraryEntrys.count();
      final cache = await isar.cacheEntrys.count();

      final repo = ref.read(downloadRepositoryProvider);
      final unfinishedTasks = await repo.getUnfinishedTasks();

      final storage = ref.read(secureStorageProvider);
      final allKeys = await storage.readAll();
      final authTokens = allKeys.keys
          .where((k) => k.startsWith('auth_token_') || k.startsWith('discord_'))
          .length;

      if (mounted) {
        setState(() {
          _mappingsCount = mappings;
          _trackerLinksCount = trackerLinks;
          _unfinishedDownloadsCount = unfinishedTasks.length;
          _historyCount = historyCount;
          _libraryCount = library;
          _cacheCount = cache;
          _authTokensCount = authTokens;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _reviewAndClearDownloads() async {
    final repo = ref.read(downloadRepositoryProvider);
    final unfinishedTasks = await repo.getUnfinishedTasks();
    final items = <_CleanupItem>[];
    final seenPaths = <String>{};

    for (final task in unfinishedTasks) {
      String sub = 'Status: ${task.status.name}';
      final file = File(task.savePath);
      final partFile = File('${task.savePath}.part');
      final lastSlash = task.savePath.lastIndexOf('/');
      final dirPath = lastSlash != -1
          ? task.savePath.substring(0, lastSlash)
          : '';
      final tempDir = Directory('$dirPath/.temp_${task.id}');

      int size = 0;
      if (await file.exists()) {
        size += await file.length();
        seenPaths.add(file.path);
      }
      if (await partFile.exists()) {
        size += await partFile.length();
        seenPaths.add(partFile.path);
      }
      if (await tempDir.exists()) {
        seenPaths.add(tempDir.path);
      }
      if (size > 0) {
        sub +=
            ' · ${(size / (1024 * 1024)).toStringAsFixed(1)} MB partial data';
      }

      items.add(
        _CleanupItem(
          id: 'task_${task.id}',
          title: task.fileName.isEmpty
              ? 'Episode ${task.episodeNumber}'
              : task.fileName,
          subtitle: sub,
          task: task,
        ),
      );
    }

    try {
      final prefs = await ref.read(downloadPrefsProvider.future);
      final dir = Directory(prefs.downloadPath);
      if (await dir.exists()) {
        await for (final entity in dir.list()) {
          if (seenPaths.contains(entity.path)) continue;
          final name = entity.path.split('/').last;
          if (name.endsWith('.part') || name.startsWith('.temp_')) {
            int size = 0;
            if (entity is File) {
              size = await entity.length();
            }
            items.add(
              _CleanupItem(
                id: 'file_${entity.path}',
                title: 'Orphaned: $name',
                subtitle: size > 0
                    ? '${(size / (1024 * 1024)).toStringAsFixed(1)} MB temp file'
                    : 'Incomplete temp folder',
                entity: entity,
              ),
            );
          }
        }
      }
    } catch (_) {}

    if (!mounted) return;
    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(context.t.troubleshoot.noUnfinishedDownloads),
        ),
      );
      return;
    }

    AppSheet.showContent(
      context: context,
      useRootNavigator: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final selectedCount = items.where((i) => i.selected).length;
            final colors = Theme.of(context).colorScheme;
            final tr = context.t;

            return AppSheet(
              title: tr.troubleshoot.reviewUnfinishedTitle,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr.troubleshoot.reviewUnfinishedDesc,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 16),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.45,
                    ),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return CheckboxListTile(
                          value: item.selected,
                          activeColor: colors.primary,
                          title: Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                          subtitle: Text(
                            item.subtitle,
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),
                          onChanged: (val) {
                            setSheetState(() => item.selected = val ?? false);
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.tonal(
                          onPressed: () => Navigator.pop(context),
                          child: Text(tr.common.cancel),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: colors.error,
                            foregroundColor: colors.onError,
                          ),
                          onPressed: selectedCount == 0
                              ? null
                              : () async {
                                  Navigator.pop(context);
                                  for (final item in items.where(
                                    (i) => i.selected,
                                  )) {
                                    if (item.task != null) {
                                      await ref
                                          .read(
                                            downloadManagerProvider.notifier,
                                          )
                                          .cancelDownload(item.task!.id);
                                    } else if (item.entity != null) {
                                      try {
                                        await item.entity!.delete(
                                          recursive: true,
                                        );
                                      } catch (_) {}
                                    }
                                  }
                                  await _loadCounts();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        behavior: SnackBarBehavior.floating,
                                        content: Text(
                                          tr.troubleshoot.cleanedUpSnack(
                                            count: selectedCount.toString(),
                                          ),
                                        ),
                                      ),
                                    );
                                  }
                                },
                          child: Text(
                            tr.troubleshoot.cleanUpBtn(
                              count: selectedCount.toString(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _clearAllExtensionRepos() async {
    final tr = context.t;
    final confirmed = await AppDialog.show<bool>(
      context: context,
      title: tr.troubleshoot.clearAllReposDialogTitle,
      icon: Icon(
        Icons.folder_delete_rounded,
        color: Theme.of(context).colorScheme.error,
      ),
      child: Text(
        tr.troubleshoot.clearAllReposDialogBody,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(tr.common.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Theme.of(context).colorScheme.onError,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(tr.troubleshoot.clearAllBtn),
        ),
      ],
    );

    if (confirmed == true) {
      final adapter = ref.read(extensionAdapterProvider);
      await adapter.clearAllRepos();
      ref.invalidate(activeExtReposProvider);
      ref.invalidateAllSources();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(tr.troubleshoot.allReposCleared),
          ),
        );
      }
    }
  }

  Future<void> _openForceDeleteExtensionSheet() async {
    final service = await ShonenXExtensionService.ensureInitialized();
    List<fw.ExtensionSource> installed;
    try {
      installed = await service.refreshInstalledSources();
    } catch (_) {
      installed = service.installedSources;
    }
    if (!mounted) return;

    final sorted = List<fw.ExtensionSource>.of(installed)
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    await AppSheet.show<void>(
      context: context,
      title: 'Force Delete Extension',
      child: StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          if (sorted.isEmpty) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'No installed extensions found.',
                textAlign: TextAlign.center,
                style: Theme.of(sheetContext).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(sheetContext).colorScheme.onSurfaceVariant,
                ),
              ),
            );
          }

          return ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.55,
            ),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: sorted.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (_, index) {
                final source = sorted[index];
                final cs = Theme.of(sheetContext).colorScheme;
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  leading: Icon(
                    Icons.extension_outlined,
                    color: cs.onSurfaceVariant,
                  ),
                  title: Text(
                    source.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${source.engineId} · ${source.lang.toUpperCase()}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: IconButton(
                    tooltip: 'Force delete ${source.name}',
                    icon: Icon(Icons.delete_forever_rounded, color: cs.error),
                    onPressed: () {
                      ConfirmationBottomSheet.show(
                        sheetContext,
                        title: 'Force delete ${source.name}?',
                        message:
                            'This tries a normal uninstall first, then removes '
                            'only this extension\'s local files and cached '
                            'entry if uninstall fails.\n\n'
                            'Your other extensions won\'t be touched.',
                        confirmText: 'Force delete',
                        isDestructive: true,
                        onConfirm: () async {
                          final result =
                              await service.forceDeleteSource(source);
                          ref.invalidateAllSources();
                          if (sheetContext.mounted) {
                            setSheetState(() {
                              sorted.removeWhere(
                                (s) => s.uniqueKey == source.uniqueKey,
                              );
                            });
                          }
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              behavior: SnackBarBehavior.floating,
                              content: Text(
                                result.hasErrors
                                    ? 'Partially deleted ${source.name}: '
                                          '${result.remainingErrors.join('; ')}'
                                    : result.usedFallback
                                    ? 'Force deleted ${source.name}'
                                    : 'Uninstalled ${source.name}',
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _uninstallAllExtensions() async {
    final tr = context.t;
    final confirmed = await AppDialog.show<bool>(
      context: context,
      title: tr.troubleshoot.uninstallAllExtDialogTitle,
      icon: Icon(
        Icons.extension_off_rounded,
        color: Theme.of(context).colorScheme.error,
      ),
      child: Text(
        tr.troubleshoot.uninstallAllExtDialogBody,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(tr.common.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Theme.of(context).colorScheme.onError,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(tr.troubleshoot.uninstallAllBtn),
        ),
      ],
    );

    if (confirmed == true) {
      final adapter = ref.read(extensionAdapterProvider);
      await adapter.uninstallAllExtensions();
      ref.invalidateAllSources();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(tr.troubleshoot.allExtUninstalled),
          ),
        );
      }
    }
  }

  Future<void> _resetExtensionCacheAndPreferences() async {
    final tr = context.t;
    final confirmed = await AppDialog.show<bool>(
      context: context,
      title: tr.troubleshoot.resetExtCacheDialogTitle,
      icon: Icon(
        Icons.restart_alt_rounded,
        color: Theme.of(context).colorScheme.primary,
      ),
      child: Text(
        tr.troubleshoot.resetExtCacheDialogBody,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(tr.common.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(tr.common.reset),
        ),
      ],
    );

    if (confirmed == true) {
      final adapter = ref.read(extensionAdapterProvider);
      await adapter.resetExtensionPreferencesAndCache();
      ref.invalidate(activeExtReposProvider);
      ref.invalidateAllSources();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(tr.troubleshoot.extCacheResetSnack),
          ),
        );
      }
    }
  }

  Future<void> _clearMediaMappings() async {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tr = context.t;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cs.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          tr.troubleshoot.clearMediaMappingsDialogTitle,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr.troubleshoot.clearMediaMappingsDialogBody(
                count: _mappingsCount.toString(),
              ),
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            Text(
              tr.troubleshoot.libraryNotAffected,
              style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              tr.common.cancel,
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: cs.primary,
              foregroundColor: cs.onPrimary,
              elevation: 0,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr.common.clear),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final isar = ref.read(databaseProvider);
      await isar.writeTxn(() async {
        await isar.mediaPreferences.clear();
      });
      await _loadCounts();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(tr.troubleshoot.mappingsCleared),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to clear mappings: $e')));
    }
  }

  Future<bool> _confirmDestructiveAction({
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final cs = Theme.of(context).colorScheme;
    final tr = context.t;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cs.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        content: Text(message, style: TextStyle(color: cs.onSurfaceVariant)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              tr.common.cancel,
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: cs.error,
              foregroundColor: cs.onError,
              elevation: 0,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  Future<void> _clearTrackerLinks() async {
    final tr = context.t;
    if (!await _confirmDestructiveAction(
      title: tr.troubleshoot.clearTrackerBridgesDialogTitle,
      message: tr.troubleshoot.resetTrackerBridgesSubtitle(
        count: _trackerLinksCount.toString(),
      ),
      confirmLabel: tr.common.clear,
    )) {
      return;
    }

    try {
      final isar = ref.read(databaseProvider);
      await isar.writeTxn(() async {
        await isar.isarTrackerLinks.clear();
      });
      await _loadCounts();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(tr.troubleshoot.trackerBridgesCleared),
        ),
      );
    } catch (e, stack) {
      debugPrint('Failed to clear tracker links: $e\n$stack');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Failed to clear tracker links: $e'),
        ),
      );
    }
  }

  Future<void> _clearImageCache() async {
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();

    try {
      final tempDir = await getTemporaryDirectory();
      if (await tempDir.exists()) {
        await for (final file in tempDir.list()) {
          try {
            await file.delete(recursive: true);
          } catch (_) {}
        }
      }
    } catch (_) {}

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(context.t.troubleshoot.imageCachePurged),
      ),
    );
  }

  Future<void> _resetAuthenticationData() async {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tr = context.t;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cs.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          tr.troubleshoot.resetAuthDialogTitle,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr.troubleshoot.resetAuthDialogLead,
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            Text(
              tr.troubleshoot.resetAuthDialogList,
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              tr.troubleshoot.localDataSafeNote,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: cs.primary,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              tr.common.cancel,
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: cs.error,
              foregroundColor: cs.onError,
              elevation: 0,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr.troubleshoot.resetAuthBtn),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final storage = ref.read(secureStorageProvider);
      final allKeys = await storage.readAll();
      for (final key in allKeys.keys) {
        if (key.startsWith('auth_token_') || key.startsWith('discord_')) {
          await storage.delete(key: key);
        }
      }

      final profileNotifier = ref.read(trackerProfileProvider.notifier);
      for (final type in TrackerType.values) {
        profileNotifier.removeProfile(type);
      }
      ref.invalidate(authTokensProvider);

      await ref.read(discordProvider.notifier).logout();
      await ref.read(commentumAuthServiceProvider).signOutAll();

      await _loadCounts();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(tr.troubleshoot.authClearedSnack),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to reset auth data: $e')));
    }
  }

  Future<void> _resetAppSettings() async {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tr = context.t;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cs.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          tr.troubleshoot.resetAppSettingsDialogTitle,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        content: Text(
          tr.troubleshoot.resetAppSettingsDialogBody,
          style: TextStyle(color: cs.onSurfaceVariant, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              tr.common.cancel,
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: cs.error,
              foregroundColor: cs.onError,
              elevation: 0,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr.troubleshoot.resetSettingsBtn),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final prefs = ref.read(sharedPreferencesProvider);
      await prefs.clear();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(tr.troubleshoot.settingsRestoredSnack),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to reset settings: $e')));
    }
  }

  Future<void> _showSelectiveClearDataSheet() async {
    final tr = context.t;
    final activityCount = await ref
        .read(databaseProvider)
        .activitySessions
        .count();
    if (!mounted) return;
    final categories = [
      _SelectiveDataCategory(
        key: 'history',
        title: tr.troubleshoot.catHistory,
        subtitle: tr.troubleshoot.catHistorySub(
          count: _historyCount.toString(),
        ),
        icon: Icons.history_rounded,
        count: _historyCount,
        isSelected: true,
      ),
      _SelectiveDataCategory(
        key: 'activity',
        title: 'Activity data',
        subtitle: 'Recorded watch and reading sessions ($activityCount)',
        icon: Icons.insights_rounded,
        count: activityCount,
        isSelected: false,
      ),
      _SelectiveDataCategory(
        key: 'library',
        title: tr.troubleshoot.catLibrary,
        subtitle: tr.troubleshoot.catLibrarySub(
          count: _libraryCount.toString(),
        ),
        icon: Icons.collections_bookmark_rounded,
        count: _libraryCount,
        isSelected: false,
      ),
      _SelectiveDataCategory(
        key: 'cache',
        title: tr.troubleshoot.catCache,
        subtitle: tr.troubleshoot.catCacheSub(count: _cacheCount.toString()),
        icon: Icons.cached_rounded,
        count: _cacheCount,
        isSelected: true,
      ),
      _SelectiveDataCategory(
        key: 'mappings',
        title: tr.troubleshoot.catMappings,
        subtitle: tr.troubleshoot.catMappingsSub(
          count: _mappingsCount.toString(),
        ),
        icon: Icons.link_off_rounded,
        count: _mappingsCount,
        isSelected: true,
      ),
      _SelectiveDataCategory(
        key: 'bridges',
        title: tr.troubleshoot.catBridges,
        subtitle: tr.troubleshoot.catBridgesSub(
          count: _trackerLinksCount.toString(),
        ),
        icon: Icons.sync_problem_rounded,
        count: _trackerLinksCount,
        isSelected: true,
      ),
      _SelectiveDataCategory(
        key: 'downloads',
        title: tr.troubleshoot.catDownloads,
        subtitle: tr.troubleshoot.catDownloadsSub(
          count: _unfinishedDownloadsCount.toString(),
        ),
        icon: Icons.download_for_offline_rounded,
        count: _unfinishedDownloadsCount,
        isSelected: true,
      ),
      _SelectiveDataCategory(
        key: 'auth',
        title: tr.troubleshoot.authAccountsSection,
        subtitle: tr.troubleshoot.catAuthSub(
          count: _authTokensCount.toString(),
        ),
        icon: Icons.lock_reset_rounded,
        count: _authTokensCount,
        isDestructive: true,
        isSelected: false,
      ),
      _SelectiveDataCategory(
        key: 'settings',
        title: tr.troubleshoot.catSettings,
        subtitle: tr.troubleshoot.catSettingsSub,
        icon: Icons.tune_rounded,
        isDestructive: true,
        isSelected: false,
      ),
    ];

    await AppSheet.showContent(
      context: context,
      useRootNavigator: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final cs = Theme.of(context).colorScheme;
            final selectedCount = categories.where((c) => c.isSelected).length;

            return AppSheet(
              title: tr.troubleshoot.clearDataSelectiveTitle,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr.troubleshoot.selectCategoriesToPurge,
                        style: TextStyle(
                          fontSize: 13,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          final allSelected = categories.every(
                            (c) => c.isSelected,
                          );
                          setSheetState(() {
                            for (final c in categories) {
                              c.isSelected = !allSelected;
                            }
                          });
                        },
                        child: Text(
                          categories.every((c) => c.isSelected)
                              ? tr.history.deselectAll
                              : tr.history.selectAll,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.50,
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: categories.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final cat = categories[index];
                        return CheckboxListTile(
                          value: cat.isSelected,
                          activeColor: cat.isDestructive
                              ? cs.error
                              : cs.primary,
                          secondary: Icon(
                            cat.icon,
                            color: cat.isDestructive
                                ? cs.error
                                : cs.onSurfaceVariant,
                            size: 22,
                          ),
                          title: Text(
                            cat.title,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: cat.isDestructive ? cs.error : null,
                            ),
                          ),
                          subtitle: Text(
                            cat.subtitle,
                            style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          onChanged: (val) {
                            setSheetState(() => cat.isSelected = val ?? false);
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(tr.common.cancel),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: cs.error,
                            foregroundColor: cs.onError,
                          ),
                          onPressed: selectedCount == 0
                              ? null
                              : () async {
                                  final confirmed = await showDialog<bool>(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      backgroundColor: cs.surfaceContainerHigh,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      title: Text(
                                        tr.troubleshoot.confirmDataWipeTitle,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      content: Text(
                                        tr.troubleshoot.confirmDataWipeBody(
                                          count: selectedCount.toString(),
                                        ),
                                        style: TextStyle(
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, false),
                                          child: Text(
                                            tr.common.cancel,
                                            style: TextStyle(
                                              color: cs.onSurfaceVariant,
                                            ),
                                          ),
                                        ),
                                        FilledButton(
                                          style: FilledButton.styleFrom(
                                            backgroundColor: cs.error,
                                            foregroundColor: cs.onError,
                                          ),
                                          onPressed: () =>
                                              Navigator.pop(context, true),
                                          child: Text(
                                            tr.troubleshoot.wipeSelectedBtn,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );

                                  if (confirmed != true) return;
                                  if (!context.mounted) return;
                                  Navigator.pop(context);

                                  final isar = ref.read(databaseProvider);
                                  final selectedKeys = categories
                                      .where((c) => c.isSelected)
                                      .map((c) => c.key)
                                      .toSet();

                                  if (selectedKeys.contains('activity')) {
                                    await ref
                                        .read(insightsRepositoryProvider)
                                        .clear();
                                  }
                                  await isar.writeTxn(() async {
                                    if (selectedKeys.contains('history')) {
                                      await isar.historyEntrys.clear();
                                    }
                                    if (selectedKeys.contains('library')) {
                                      await isar.libraryEntrys.clear();
                                    }
                                    if (selectedKeys.contains('cache')) {
                                      await isar.cacheEntrys.clear();
                                    }
                                    if (selectedKeys.contains('mappings')) {
                                      await isar.mediaPreferences.clear();
                                    }
                                    if (selectedKeys.contains('bridges')) {
                                      await isar.isarTrackerLinks.clear();
                                    }
                                  });

                                  if (selectedKeys.contains('cache')) {
                                    await ref
                                        .read(cacheManagerProvider)
                                        .clearCache();
                                    PaintingBinding.instance.imageCache.clear();
                                    PaintingBinding.instance.imageCache
                                        .clearLiveImages();
                                  }

                                  if (selectedKeys.contains('downloads')) {
                                    final repo = ref.read(
                                      downloadRepositoryProvider,
                                    );
                                    final tasks = await repo
                                        .getUnfinishedTasks();
                                    for (final t in tasks) {
                                      try {
                                        await ref
                                            .read(
                                              downloadManagerProvider.notifier,
                                            )
                                            .cancelDownload(t.id);
                                      } catch (_) {}
                                    }
                                  }

                                  if (selectedKeys.contains('auth')) {
                                    final storage = ref.read(
                                      secureStorageProvider,
                                    );
                                    final allKeys = await storage.readAll();
                                    for (final key in allKeys.keys) {
                                      if (key.startsWith('auth_token_') ||
                                          key.startsWith('discord_')) {
                                        await storage.delete(key: key);
                                      }
                                    }
                                    final profileNotifier = ref.read(
                                      trackerProfileProvider.notifier,
                                    );
                                    for (final type in TrackerType.values) {
                                      profileNotifier.removeProfile(type);
                                    }
                                    ref.invalidate(authTokensProvider);
                                    await ref
                                        .read(discordProvider.notifier)
                                        .logout();
                                    await ref
                                        .read(commentumAuthServiceProvider)
                                        .signOutAll();
                                  }

                                  if (selectedKeys.contains('settings')) {
                                    final prefs = ref.read(
                                      sharedPreferencesProvider,
                                    );
                                    await prefs.clear();
                                  }

                                  await _loadCounts();

                                  if (!mounted) return;
                                  ScaffoldMessenger.of(
                                    this.context,
                                  ).showSnackBar(
                                    SnackBar(
                                      behavior: SnackBarBehavior.floating,
                                      content: Text(
                                        tr.troubleshoot.purgedCategoriesSnack(
                                          count: selectedCount.toString(),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                          child: Text(
                            tr.troubleshoot.wipeSelectedCountBtn(
                              count: selectedCount.toString(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tr = context.t;

    return AppScaffold(
      title: tr.settings.troubleshoot,
      body: _isLoading
          ? const Center(
              child: AppProgressIndicator(type: AppProgressType.circular),
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 50),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text(
                    tr.troubleshoot.intro,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Storage & Cache
                SettingsSection(
                  title: tr.troubleshoot.storageCacheSection,
                  children: [
                    SettingsActionTile(
                      icon: Icons.cleaning_services_rounded,
                      title: tr.troubleshoot.cleanIncompleteDownloads,
                      subtitle: tr.troubleshoot
                          .cleanIncompleteDownloadsSubtitle(
                            count: _unfinishedDownloadsCount.toString(),
                          ),
                      onTap: _reviewAndClearDownloads,
                    ),
                    SettingsActionTile(
                      icon: Icons.photo_library_outlined,
                      title: tr.troubleshoot.clearImageCache,
                      subtitle: tr.troubleshoot.clearImageCacheSubtitle,
                      onTap: _clearImageCache,
                    ),
                    SettingsActionTile(
                      icon: Icons.cached_rounded,
                      title: tr.troubleshoot.flushScraperCache,
                      subtitle: tr.troubleshoot.flushScraperCacheSubtitle(
                        count: _cacheCount.toString(),
                      ),
                      onTap: () async {
                        await ref.read(cacheManagerProvider).clearCache();
                        final isar = ref.read(databaseProvider);
                        await isar.writeTxn(() async {
                          await isar.cacheEntrys.clear();
                        });
                        await _loadCounts();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            behavior: SnackBarBehavior.floating,
                            content: Text(tr.troubleshoot.scraperCacheFlushed),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Matching & Scrapers
                SettingsSection(
                  title: tr.troubleshoot.matchingScrapersSection,
                  children: [
                    SettingsActionTile(
                      icon: Icons.link_off_rounded,
                      title: tr.troubleshoot.clearMediaMappings,
                      subtitle: tr.troubleshoot.clearMediaMappingsSubtitle(
                        count: _mappingsCount.toString(),
                      ),
                      onTap: _mappingsCount > 0 ? _clearMediaMappings : null,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(52, 0, 16, 12),
                      child: Text(
                        tr.troubleshoot.clearMediaMappingsNote,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Extensions & Repositories
                SettingsSection(
                  title: tr.troubleshoot.extensionsReposSection,
                  children: [
                    SettingsActionTile(
                      icon: Icons.folder_delete_rounded,
                      isDestructive: true,
                      title: tr.troubleshoot.clearAllReposTitle,
                      subtitle: tr.troubleshoot.clearAllReposSubtitle,
                      onTap: _clearAllExtensionRepos,
                    ),
                    SettingsActionTile(
                      icon: Icons.delete_forever_rounded,
                      isDestructive: true,
                      title: 'Force Delete Extension',
                      subtitle:
                          'Remove a single stuck extension without uninstalling everything',
                      onTap: _openForceDeleteExtensionSheet,
                    ),
                    SettingsActionTile(
                      icon: Icons.extension_off_rounded,
                      isDestructive: true,
                      title: tr.troubleshoot.uninstallAllExtTitle,
                      subtitle: tr.troubleshoot.uninstallAllExtSubtitle,
                      onTap: _uninstallAllExtensions,
                    ),
                    SettingsActionTile(
                      icon: Icons.restart_alt_rounded,
                      title: tr.troubleshoot.resetExtCacheTitle,
                      subtitle: tr.troubleshoot.resetExtCacheSubtitle,
                      onTap: _resetExtensionCacheAndPreferences,
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Sync & Tracking
                SettingsSection(
                  title: tr.troubleshoot.syncTrackingSection,
                  child: SettingsActionTile(
                    icon: Icons.sync_problem_rounded,
                    title: tr.troubleshoot.resetTrackerBridges,
                    subtitle: tr.troubleshoot.resetTrackerBridgesSubtitle(
                      count: _trackerLinksCount.toString(),
                    ),
                    onTap: _trackerLinksCount > 0 ? _clearTrackerLinks : null,
                  ),
                ),
                const SizedBox(height: 8),

                // Authentication & Accounts
                SettingsSection(
                  title: tr.troubleshoot.authAccountsSection,
                  child: SettingsActionTile(
                    icon: Icons.lock_reset_rounded,
                    isDestructive: true,
                    title: tr.troubleshoot.resetAuthTitle,
                    subtitle: tr.troubleshoot.resetAuthSubtitle,
                    onTap: _resetAuthenticationData,
                  ),
                ),
                const SizedBox(height: 8),

                // Reset & Data Management (Danger Zone)
                SettingsSection(
                  title: tr.troubleshoot.dataMgmtSection,
                  children: [
                    SettingsActionTile(
                      icon: Icons.delete_sweep_rounded,
                      isDestructive: true,
                      title: tr.troubleshoot.clearDataSelectiveTitle,
                      subtitle: tr.troubleshoot.clearDataSelectiveSubtitle,
                      onTap: _showSelectiveClearDataSheet,
                    ),
                    SettingsActionTile(
                      icon: Icons.settings_backup_restore_rounded,
                      title: tr.troubleshoot.resetAppSettingsTitle,
                      subtitle: tr.troubleshoot.resetAppSettingsSubtitle,
                      onTap: _resetAppSettings,
                    ),
                  ],
                ),
                const SizedBox(height: 40),
              ],
            ),
    );
  }
}

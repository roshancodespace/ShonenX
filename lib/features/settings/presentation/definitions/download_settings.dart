import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/core/services/one_dm_service.dart';
import 'package:shonenx/features/downloads/providers/download_prefs_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/widgets/app_dialog.dart';
import 'package:shonenx/shared/widgets/svg_icon.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';

import 'package:shonenx/shared/widgets/app_text_field.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_search.dart';

import 'package:shonenx/features/settings/presentation/widgets/settings_definition.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_button.dart';

final _downloads = SettingsSource(
  downloadPrefsProvider,
  downloadPrefsProvider.notifier,
);

bool _usesInternalDownloader(WidgetRef ref) =>
    !ref.watch(downloadPrefsProvider.select((p) => p.requireValue.useOneDM));

String _count(double value) => value.toInt().toString();

final downloadSettings = SettingsPageDefinition(
  title: (l10n) => l10n.settingsDownloads,
  wrapBody: (context, ref, child) => ref
      .watch(downloadPrefsProvider)
      .when(
        data: (_) => child,
        loading: () => const Center(
          child: AppProgressIndicator(type: AppProgressType.circular),
        ),
        error: (error, _) => AppEmptyState(
          icon: Icons.error_outline_rounded,
          title: context.l10n.commonError,
          subtitle: error.toString(),
        ),
      ),
  sections: [
    SettingsSectionDefinition(
      id: 'download-storage',
      title: (l10n) => l10n.settingsStorage,
      settings: [
        SettingDefinition(
          id: 'download-location',
          title: (l10n) => l10n.settingsLocation,
          keywords:
              'offline folder directory save path change download location',
          builder: _storageLocation,
        ),
        SettingDefinition(
          id: 'download-file-name',
          title: (l10n) => l10n.downloadFileNameFormat,
          keywords: 'filename template rename naming organize',
          builder: _fileName,
        ),
      ],
    ),
    SettingsSectionDefinition(
      id: 'download-network',
      title: (l10n) => l10n.downloadNetworkSection,
      settings: [
        SettingDefinition.toggle(
          id: 'download-wifi-only',
          title: (l10n) => l10n.downloadWifiOnly,
          subtitle: (l10n) => l10n.downloadWifiOnlySubtitle,
          keywords: 'wi fi wifi cellular mobile data network',
          icon: Icons.wifi_outlined,
          binding: _downloads.bind(
            (p) => p.requireValue.wifiOnly,
            (n, v) => n.setWifiOnly(v),
          ),
          enabledWhen: _usesInternalDownloader,
        ),
        if (Platform.isAndroid)
          SettingDefinition(
            id: 'download-1dm',
            title: (l10n) => l10n.downloadUseOneDm,
            keywords: '1dm external download manager',
            builder: _oneDm,
          ),
      ],
    ),
    SettingsSectionDefinition(
      id: 'download-performance',
      title: (l10n) => l10n.downloadPerformanceSection,
      advanced: true,
      settings: [
        SettingDefinition.slider(
          id: 'download-concurrency',
          title: (l10n) => l10n.downloadMaxQueue,
          subtitle: (l10n) => l10n.downloadMaxQueueSubtitle,
          keywords: 'simultaneous concurrent threads queue speed',
          icon: Icons.layers_outlined,
          binding: _downloads.bind(
            (p) => p.requireValue.concurrentDownloads.toDouble(),
            (n, v) => n.setConcurrentDownloads(v.toInt()),
          ),
          min: 1,
          max: 5,
          divisions: 4,
          format: _count,
          enabledWhen: _usesInternalDownloader,
        ),
        SettingDefinition.slider(
          id: 'download-segments',
          title: (l10n) => l10n.downloadMaxSegments,
          subtitle: (l10n) => l10n.downloadMaxSegmentsSubtitle,
          icon: Icons.speed_outlined,
          binding: _downloads.bind(
            (p) => p.requireValue.concurrentSegments.toDouble(),
            (n, v) => n.setConcurrentSegments(v.toInt()),
          ),
          min: 1,
          max: 16,
          divisions: 15,
          format: _count,
          enabledWhen: _usesInternalDownloader,
        ),
        if (Platform.isLinux || Platform.isWindows || Platform.isMacOS)
          SettingDefinition.select(
            id: 'download-remuxer',
            title: (l10n) => l10n.downloadRemuxerPref,
            icon: Icons.auto_fix_high_outlined,
            binding: _downloads.bind(
              (p) => p.requireValue.remuxerPreference,
              (n, v) => n.setRemuxerPreference(v),
            ),
            options: RemuxerPreference.values,
            optionLabel: (value, _) => value.displayName,
          ),
      ],
    ),
    SettingsSectionDefinition(
      id: 'download-manga',
      title: (_) => 'Manga Downloads',
      settings: [
        SettingDefinition.select(
          id: 'download-manga-format',
          title: (_) => 'Manga Storage Format',
          subtitle: (_) => 'CBZ archive or folder of page images',
          icon: Icons.menu_book_outlined,
          binding: _downloads.bind(
            (p) => p.requireValue.mangaFormat,
            (n, v) => n.setMangaFormat(v),
          ),
          options: MangaDownloadFormat.values,
          optionLabel: (value, _) => value.displayName,
        ),
        SettingDefinition.slider(
          id: 'download-manga-concurrency',
          title: (_) => 'Concurrent Page Downloads',
          subtitle: (_) => 'Pages downloaded simultaneously per chapter',
          icon: Icons.burst_mode_outlined,
          binding: _downloads.bind(
            (p) => p.requireValue.concurrentMangaPages.toDouble(),
            (n, v) => n.setConcurrentMangaPages(v.toInt()),
          ),
          min: 1,
          max: 8,
          divisions: 7,
          format: _count,
        ),
      ],
    ),
  ],
);

Widget _storageLocation(BuildContext context, WidgetRef ref, String title) {
  final notifier = ref.read(downloadPrefsProvider.notifier);
  final currentPath = ref.watch(
    downloadPrefsProvider.select((p) => p.requireValue.downloadPath),
  );

  Future<void> changePath(Future<String?> request) async {
    final next = await request;
    if (!context.mounted || next == null || next == currentPath) return;
    await _handleLocationChangeRequest(context, notifier, currentPath, next);
  }

  return _DisableWhen(
    disabled: !_usesInternalDownloader(ref),
    child: SettingsActionTile(
      icon: Icons.folder_outlined,
      title: title,
      subtitle: currentPath,
      onTap: () => changePath(FilePicker.platform.getDirectoryPath()),
      trailing: AppButton(
        icon: Icons.restore_outlined,
        label: context.l10n.commonReset,
        onPressed: () => changePath(notifier.getDefaultDownloadPath()),
      ),
    ),
  );
}

Widget _fileName(BuildContext context, WidgetRef ref, String title) {
  final prefs = ref.watch(downloadPrefsProvider).requireValue;
  return _DisableWhen(
    disabled: prefs.useOneDM,
    child: SettingsActionTile(
      icon: Icons.title_outlined,
      title: title,
      subtitle: context.l10n.downloadPreviewFormat(
        '${prefs.formatFileName(title: 'Attack on Titan', number: 'Episode 1')}.mp4',
      ),
      onTap: () => _showFileNameTemplateDialog(
        context,
        prefs,
        ref.read(downloadPrefsProvider.notifier),
      ),
    ),
  );
}

Widget _oneDm(BuildContext context, WidgetRef ref, String title) {
  final prefs = ref.watch(downloadPrefsProvider).requireValue;
  final prefsNotifier = ref.read(downloadPrefsProvider.notifier);
  final colors = Theme.of(context).colorScheme;
  final isInstalledAsync = ref.watch(isOneDMInstalledProvider);
  final isInstalled = isInstalledAsync.value ?? false;
  final svgIcon = SvgIcon(
    color: colors.primary,
    size: 30,
    '''<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48" viewBox="0 0 48 48">
      <path fill="none" stroke="#fff" stroke-linecap="round" stroke-linejoin="round" d="M10.78 37.272h23.98c13.018 0 10.842-19.588-2.216-15.235c0-10.882-19.588-10.882-19.588 2.176C2.074 22.037 2.074 37.272 10.78 37.272" stroke-width="2.2" />
      <path fill="none" stroke="#fff" stroke-linecap="round" stroke-linejoin="round" d="M27.273 27.477L24 30.75l-3.273-3.273M24 30.75v-9.998m-5.758 12h11.516" stroke-width="2.2" />
    </svg>''',
  );

  if (isInstalled) {
    return SettingsSwitchTile(
      leading: svgIcon,
      title: title,
      subtitle: context.l10n.downloadUseOneDmSubtitle,
      value: prefs.useOneDM,
      onChanged: (val) {
        prefsNotifier.setUseOneDM(val);
      },
    );
  } else {
    return SettingsActionTile(
      leading: Opacity(opacity: 0.5, child: svgIcon),
      title: title,
      subtitle: context.l10n.downloadOneDmNotInstalled,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.info_outline_rounded, size: 20),
            tooltip: context.l10n.downloadWhatIsOneDm,
            onPressed: () {
              AppDialog.show(
                context: context,
                title: context.l10n.downloadAboutOneDmTitle,
                child: Text(context.l10n.downloadAboutOneDmBody),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(context.l10n.commonClose),
                  ),
                  FilledButton.icon(
                    icon: const Icon(Icons.get_app_rounded, size: 18),
                    label: Text(context.l10n.downloadGetOnPlayStore),
                    onPressed: () {
                      Navigator.pop(context);
                      OneDMService.instance.launchPlayStore();
                    },
                  ),
                ],
              );
            },
          ),
          const SizedBox(width: 4),
          FilledButton.tonalIcon(
            icon: const Icon(Icons.download_rounded, size: 16),
            label: Text(context.l10n.addonsActionInstall),
            onPressed: () => OneDMService.instance.launchPlayStore(),
          ),
        ],
      ),
      onTap: () => OneDMService.instance.launchPlayStore(),
    );
  }
}

Future<void> _showFileNameTemplateDialog(
  BuildContext context,
  DownloadPrefs prefs,
  DownloadPrefsNotifier prefsNotifier,
) async {
  final controller = TextEditingController(text: prefs.fileNameTemplate);
  final result = await showDialog<String>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setDialogState) {
        final preview = controller.text
            .replaceAll('{title}', 'Jujutsu Kaisen')
            .replaceAll('{number}', 'Episode 12')
            .trim();
        return AppDialog(
          title: context.l10n.downloadFileNameFormat,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: const Text('Save'),
            ),
          ],
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                children: [
                  ActionChip(
                    label: const Text('{number}'),
                    onPressed: () {
                      controller.text = '{number}';
                      setDialogState(() {});
                    },
                  ),
                  ActionChip(
                    label: const Text('{title} - {number}'),
                    onPressed: () {
                      controller.text = '{title} - {number}';
                      setDialogState(() {});
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: controller,
                decoration: const InputDecoration(
                  labelText: 'Template',
                  hintText: '{title} - {number}',
                  helperText: 'Placeholders: {title}, {number}',
                ),
                onChanged: (_) => setDialogState(() {}),
              ),
              const SizedBox(height: 8),
              Text(
                'Preview: ${preview.isEmpty ? 'Episode 12' : preview}.mp4',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        );
      },
    ),
  );
  controller.dispose();
  if (result != null) {
    await prefsNotifier.setFileNameTemplate(result);
  }
}

Future<void> _handleLocationChangeRequest(
  BuildContext context,
  DownloadPrefsNotifier notifier,
  String currentPath,
  String targetPath,
) async {
  if (targetPath == currentPath) return;

  final files = await notifier.getMigratableFiles();
  if (!context.mounted) return;

  if (files.isEmpty) {
    await notifier.migrateStorageToPath(targetPath, moveFiles: false);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.downloadLocationChanged)),
      );
    }
    return;
  }

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => _FileReviewSheet(
      files: files,
      oldPath: currentPath,
      targetPath: targetPath,
      notifier: notifier,
    ),
  );
}

class _DisableWhen extends StatelessWidget implements SettingsSearchProxy {
  final bool disabled;
  @override
  final Widget child;

  const _DisableWhen({required this.disabled, required this.child});

  @override
  Widget build(BuildContext context) {
    if (!disabled) return child;
    return IgnorePointer(child: Opacity(opacity: 0.5, child: child));
  }
}

class _FileReviewSheet extends StatefulWidget {
  final List<File> files;
  final String oldPath;
  final String targetPath;
  final DownloadPrefsNotifier notifier;

  const _FileReviewSheet({
    required this.files,
    required this.oldPath,
    required this.targetPath,
    required this.notifier,
  });

  @override
  State<_FileReviewSheet> createState() => _FileReviewSheetState();
}

class _FileReviewSheetState extends State<_FileReviewSheet> {
  late Map<File, bool> _selected;

  @override
  void initState() {
    super.initState();
    _selected = {};
    for (final file in widget.files) {
      final name = file.path.split('/').last;
      final isAnimeLikely = RegExp(
        r'(Episode|Ep\s*\d+|- \d+\.mp4|- \d+\.mkv)',
        caseSensitive: false,
      ).hasMatch(name);
      _selected[file] = isAnimeLikely;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final selectedCount = _selected.values.where((v) => v).length;

    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.rule_folder_outlined,
                          color: cs.primary,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            context.l10n.downloadReviewFilesTitle,
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.l10n.downloadMovingTo(widget.targetPath),
                      style: textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          context.l10n.downloadSelectedOfTotal(
                            selectedCount.toString(),
                            widget.files.length.toString(),
                          ),
                          style: textTheme.labelLarge,
                        ),
                        Row(
                          children: [
                            TextButton(
                              onPressed: () => setState(
                                () => _selected.updateAll((_, __) => true),
                              ),
                              child: Text(context.l10n.historySelectAll),
                            ),
                            TextButton(
                              onPressed: () => setState(
                                () => _selected.updateAll((_, __) => false),
                              ),
                              child: Text(context.l10n.commonNone),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: widget.files.length,
                  itemBuilder: (context, index) {
                    final file = widget.files[index];
                    String displayPath = file.path;
                    if (widget.oldPath.isNotEmpty &&
                        file.path.startsWith(widget.oldPath)) {
                      displayPath = file.path.substring(widget.oldPath.length);
                      if (displayPath.startsWith('/')) {
                        displayPath = displayPath.substring(1);
                      }
                    } else {
                      displayPath = file.path.split('/').last;
                    }

                    return CheckboxListTile(
                      value: _selected[file] ?? false,
                      onChanged: (val) =>
                          setState(() => _selected[file] = val ?? false),
                      title: Text(
                        displayPath.split('/').last,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: displayPath.contains('/')
                          ? Text(
                              displayPath,
                              style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurfaceVariant,
                              ),
                            )
                          : null,
                    );
                  },
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton.icon(
                      onPressed: selectedCount == 0
                          ? null
                          : () async {
                              Navigator.pop(context);
                              final toMove = _selected.entries
                                  .where((e) => e.value)
                                  .map((e) => e.key)
                                  .toList();
                              final count = await widget.notifier
                                  .migrateSelectedFiles(
                                    widget.targetPath,
                                    toMove,
                                  );
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      context.l10n.downloadMovedFiles(
                                        count.toString(),
                                      ),
                                    ),
                                  ),
                                );
                              }
                            },
                      icon: const Icon(Icons.drive_file_move_outlined),
                      label: Text(
                        context.l10n.downloadMoveSelectedBtn(
                          selectedCount.toString(),
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: () async {
                        Navigator.pop(context);
                        await widget.notifier.migrateStorageToPath(
                          widget.targetPath,
                          moveFiles: false,
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                context.l10n.downloadChangedLocationOnly,
                              ),
                            ),
                          );
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(context.l10n.downloadChangeLocationOnlyBtn),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/core/shell/shell_prefs_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/preset_apply_dialog.dart';
import 'package:shonenx/shared/models/app_theme_preset.dart';
import 'package:shonenx/shared/models/built_in_presets.dart';
import 'package:shonenx/shared/models/preset_repo_models.dart';
import 'package:shonenx/shared/providers/preset_provider.dart';
import 'package:shonenx/shared/providers/preset_repo_provider.dart';
import 'package:shonenx/shared/providers/theme_prefs_provider.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_dialog.dart';
import 'package:shonenx/shared/widgets/app_dropdown.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';

import 'package:shonenx/shared/widgets/app_text_field.dart';

class PresetGallerySheet extends ConsumerStatefulWidget {
  const PresetGallerySheet({super.key});

  static void show(BuildContext context) {
    AppSheet.show(
      context: context,
      title: context.t.presets.galleryTitle,
      child: const PresetGallerySheet(),
    );
  }

  @override
  ConsumerState<PresetGallerySheet> createState() => _PresetGallerySheetState();
}

class _PresetGallerySheetState extends ConsumerState<PresetGallerySheet> {
  int _selectedSegment = 0; // 0: Curated, 1: Saved, 2: Community Repos
  PresetFormFactor? _formFactorFilter; // null = All
  String? _downloadingRemoteId;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final repoState = ref.read(presetRepoProvider);
      if (repoState.currentEntries.isEmpty && !repoState.isLoading) {
        ref.read(presetRepoProvider.notifier).refreshSelectedRepo();
      }
    });
  }

  bool _matchesFilter(PresetFormFactor ff) =>
      _formFactorFilter == null || ff == _formFactorFilter;

  @override
  Widget build(BuildContext context) {
    final presetState = ref.watch(presetProvider);
    final repoState = ref.watch(presetRepoProvider);
    final t = context.t;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppButtonGroup<int>(
          segments: [
            ButtonSegment(
              value: 0,
              icon: const Icon(Icons.auto_awesome_rounded, size: 15),
              label: Text(
                t.presets.curatedCount(
                  count: BuiltInPresets.all.length.toString(),
                ),
              ),
            ),
            ButtonSegment(
              value: 1,
              icon: const Icon(Icons.bookmark_rounded, size: 15),
              label: Text(
                t.presets.customCount(
                  count: presetState.customPresets.length.toString(),
                ),
              ),
            ),
            ButtonSegment(
              value: 2,
              icon: Icon(Icons.public_rounded, size: 15),
              label: Text(context.t.settings.repos),
            ),
          ],
          selected: {_selectedSegment},
          onSelectionChanged: (set) =>
              setState(() => _selectedSegment = set.first),
          expandSegments: true,
          height: 40,
        ),
        const SizedBox(height: 10),
        _buildCompactToolbar(context),
        const SizedBox(height: 12),
        Flexible(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            switchInCurve: Curves.easeOutCubic,
            child: ListView(
              key: ValueKey((_selectedSegment, _formFactorFilter)),
              shrinkWrap: true,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                if (_selectedSegment == 0)
                  _buildLocalPresetList(
                    context,
                    BuiltInPresets.all
                        .where((p) => _matchesFilter(p.formFactor))
                        .toList(),
                    isCustom: false,
                  )
                else if (_selectedSegment == 1)
                  _buildLocalPresetList(
                    context,
                    presetState.customPresets
                        .where((p) => _matchesFilter(p.formFactor))
                        .toList(),
                    isCustom: true,
                  )
                else
                  _buildCommunityRepoSection(context, repoState),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompactToolbar(BuildContext context) {
    final t = context.t;
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        AppButton(
          label: t.presets.snapshotCurrent,
          icon: Icons.camera_alt_outlined,
          variant: AppButtonVariant.tonal,
          size: AppButtonSize.small,
          onPressed: () => _showSnapshotDialog(context),
        ),
        const SizedBox(width: 8),
        AppDropdown<String>(
          value: null,
          isExpanded: false,
          compact: true,
          customTrigger: Container(
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.more_horiz_rounded, size: 18, color: cs.onSurface),
              ],
            ),
          ),
          onChanged: (action) {
            switch (action) {
              case 'import_file':
                _importFromFile(context);
              case 'import_json':
                _showImportJsonDialog(context);
              case 'export':
                _showExportDialog(context, null);
            }
          },
          items: [
            DropdownMenuItem(
              value: 'import_file',
              child: Row(
                children: [
                  Icon(Icons.file_open_outlined, size: 18),
                  SizedBox(width: 10),
                  Text(context.t.common.importFile),
                ],
              ),
            ),
            DropdownMenuItem(
              value: 'import_json',
              child: Row(
                children: [
                  const Icon(Icons.data_object_rounded, size: 18),
                  const SizedBox(width: 10),
                  Text(t.presets.importJson),
                ],
              ),
            ),
            DropdownMenuItem(
              value: 'export',
              child: Row(
                children: [
                  const Icon(Icons.share_outlined, size: 18),
                  const SizedBox(width: 10),
                  Text(t.presets.exportTheme),
                ],
              ),
            ),
          ],
        ),
        const Spacer(),
        AppDropdown<PresetFormFactor?>(
          value: _formFactorFilter,
          isExpanded: false,
          compact: true,
          hint: 'All',
          leadingIcon: _formFactorFilter != null
              ? _formFactorIcon(_formFactorFilter!)
              : Icons.devices_rounded,
          selectedItemBuilder: (_) => [
            Text(context.t.common.all),
            for (final ff in PresetFormFactor.values) Text(ff.label),
          ],
          onChanged: (ff) => setState(() => _formFactorFilter = ff),
          items: [
            DropdownMenuItem<PresetFormFactor?>(
              value: null,
              child: Text(context.t.common.all),
            ),
            ...PresetFormFactor.values.map(
              (ff) => DropdownMenuItem<PresetFormFactor?>(
                value: ff,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_formFactorIcon(ff), size: 16),
                    const SizedBox(width: 8),
                    Text(ff.label),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLocalPresetList(
    BuildContext context,
    List<AppThemePreset> presets, {
    required bool isCustom,
  }) {
    final t = context.t;
    final presetState = ref.watch(presetProvider);
    final notifier = ref.read(presetProvider.notifier);

    if (presets.isEmpty) {
      return AppEmptyState(
        icon: isCustom ? Icons.style_outlined : Icons.filter_alt_off_outlined,
        title: isCustom ? t.presets.noCustomTitle : 'No matching presets',
        subtitle: isCustom
            ? t.presets.noCustomSubtitle
            : 'Try clearing the form-factor filter.',
      );
    }

    return AppCardGroup(
      padding: EdgeInsets.zero,
      children: presets
          .map(
            (preset) => _PresetCard(
              name: preset.name,
              author: preset.author,
              description: preset.description,
              subtitleMeta:
                  '${preset.cardStyle.displayName}${preset.shell != null ? ' • ${preset.shell!.style.label}' : ''}',
              previewColors: preset.previewColors,
              previewImageUrl: preset.previewImageUrl,
              formFactor: preset.formFactor,
              hasWallpaper: preset.hasWallpaper,
              isActive: presetState.activePresetId == preset.id,
              onTap: () => _handleApplyPreset(context, preset),
              onExport: () => _showExportDialog(context, preset),
              onDelete: isCustom
                  ? () => notifier.deleteCustomPreset(preset.id)
                  : null,
            ),
          )
          .toList(),
    );
  }

  Widget _buildCommunityRepoSection(
    BuildContext context,
    PresetRepoState repoState,
  ) {
    final repoNotifier = ref.read(presetRepoProvider.notifier);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final filtered = repoState.currentEntries
        .where((e) => _matchesFilter(e.formFactor))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: AppDropdown<String>(
                value: repoState.selectedRepo.id,
                items: repoState.repos
                    .map(
                      (r) => DropdownMenuItem(
                        value: r.id,
                        child: Text(
                          r.isOfficial ? '${r.name} (Official)' : r.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (id) {
                  if (id != null) repoNotifier.selectRepo(id);
                },
              ),
            ),
            const SizedBox(width: 8),
            AppButtonGroup<String>(
              selected: const {},
              height: 44,
              segments: [
                const ButtonSegment(
                  value: 'add',
                  icon: Icon(Icons.add_rounded, size: 18),
                  tooltip: 'Add Repository',
                ),
                if (!repoState.selectedRepo.isOfficial)
                  ButtonSegment(
                    value: 'remove',
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: cs.error,
                    ),
                    tooltip: 'Remove Repository',
                  ),
                ButtonSegment(
                  value: 'refresh',
                  enabled: !repoState.isLoading,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  tooltip: 'Refresh Repository',
                ),
              ],
              onSelectionChanged: (sel) {
                switch (sel.firstOrNull) {
                  case 'add':
                    _showAddRepoDialog(context);
                  case 'remove':
                    repoNotifier.removeRepo(repoState.selectedRepo.id);
                  case 'refresh':
                    repoNotifier.refreshSelectedRepo();
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (repoState.isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: AppProgressIndicator(type: AppProgressType.circular),
            ),
          )
        else if (repoState.error != null)
          AppEmptyState(
            icon: Icons.cloud_off_rounded,
            title: context.t.settings.couldNotLoadRepository,
            subtitle: repoState.error!,
            action: AppButton(
              label: context.t.common.retry,
              icon: Icons.refresh_rounded,
              onPressed: () => repoNotifier.refreshSelectedRepo(),
            ),
          )
        else if (filtered.isEmpty)
          AppEmptyState(
            icon: Icons.palette_outlined,
            title: context.t.settings.noPresetsFound,
            subtitle: context.t.settings.repositoryNoPresetsMatchingFilter,
          )
        else
          AppCardGroup(
            padding: EdgeInsets.zero,
            children: filtered.map((entry) {
              final isBusy = _downloadingRemoteId == entry.id;
              return _PresetCard(
                name: entry.name,
                author: entry.author,
                description: entry.description,
                subtitleMeta: entry.wallpaperUrl != null
                    ? 'With Wallpaper'
                    : '',
                previewColors: entry.previewColors,
                previewImageUrl: entry.previewImageUrl,
                formFactor: entry.formFactor,
                hasWallpaper: entry.wallpaperUrl != null,
                isLoading: isBusy,
                onTap: isBusy
                    ? null
                    : () => _handleRemoteEntryTap(context, entry),
              );
            }).toList(),
          ),
      ],
    );
  }

  Future<void> _handleApplyPreset(
    BuildContext context,
    AppThemePreset preset,
  ) async {
    final applied = await PresetApplyDialog.show(context, preset);
    if (applied == true && context.mounted) {
      AppSnackbar.success(
        context,
        context.t.presets.loadedSnack(name: preset.name),
      );
    }
  }

  Future<void> _handleRemoteEntryTap(
    BuildContext context,
    RemotePresetEntry entry,
  ) async {
    setState(() => _downloadingRemoteId = entry.id);
    try {
      final preset = await ref
          .read(presetRepoProvider.notifier)
          .downloadRemotePreset(entry);
      if (!context.mounted) return;
      setState(() => _downloadingRemoteId = null);
      await _handleApplyPreset(context, preset);
    } catch (e) {
      if (!context.mounted) return;
      setState(() => _downloadingRemoteId = null);
      AppSnackbar.error(context, 'Failed to download preset: $e');
    }
  }

  Future<void> _importFromFile(BuildContext context) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;

      final file = result.files.single;
      final bytes =
          file.bytes ??
          (file.path != null ? await File(file.path!).readAsBytes() : null);
      if (bytes == null) return;

      final preset = await ref
          .read(presetProvider.notifier)
          .importPresetFromBytes(bytes, apply: false);
      if (!context.mounted) return;

      setState(() => _selectedSegment = 1);
      await _handleApplyPreset(context, preset);
    } catch (e) {
      if (!context.mounted) return;
      AppSnackbar.error(context, 'Invalid preset file: $e');
    }
  }

  void _showAddRepoDialog(BuildContext context) {
    final urlController = TextEditingController();
    final nameController = TextEditingController();

    AppDialog.show(
      context: context,
      title: context.t.settings.addPresetRepository,
      icon: const Icon(Icons.public_rounded),
      maxWidth: 440,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.t.settings.enterAGitHubRepoEGOwnerRepoGitHub,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: urlController,
            autofocus: true,
            decoration: InputDecoration(
              labelText: context.t.settings.repositoryUrlOrOwnerRepo,
              hintText: context.t.settings.roshancodespaceShonenxPresets,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 10),
          AppTextField(
            controller: nameController,
            decoration: InputDecoration(
              labelText: context.t.settings.displayNameOptional,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
      actions: [
        AppButton(
          label: context.t.common.cancel,
          variant: AppButtonVariant.text,
          onPressed: () => Navigator.pop(context),
        ),
        AppButton(
          label: context.t.settings.addLoad,
          icon: Icons.add_rounded,
          onPressed: () {
            final raw = urlController.text.trim();
            if (raw.isEmpty) return;
            ref
                .read(presetRepoProvider.notifier)
                .addRepo(raw, name: nameController.text.trim());
            Navigator.pop(context);
          },
        ),
      ],
    );
  }

  void _showSnapshotDialog(BuildContext context) {
    final nameController = TextEditingController(text: 'Custom Theme');
    final authorController = TextEditingController(text: '@user');
    var formFactor = PresetFormFactor.both;
    var includeWallpaper = true;
    final t = context.t;

    AppDialog.show(
      context: context,
      title: t.presets.snapshotTitle,
      maxWidth: 440,
      child: StatefulBuilder(
        builder: (context, setDialogState) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: t.presets.presetName,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              AppTextField(
                controller: authorController,
                decoration: InputDecoration(
                  labelText: t.presets.authorCreator,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                context.t.settings.targetScreen,
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(height: 6),
              AppButtonGroup<PresetFormFactor>(
                segments: PresetFormFactor.values
                    .map(
                      (ff) => ButtonSegment(
                        value: ff,
                        icon: Icon(_formFactorIcon(ff), size: 15),
                        label: Text(ff.label),
                      ),
                    )
                    .toList(),
                selected: {formFactor},
                onSelectionChanged: (s) =>
                    setDialogState(() => formFactor = s.first),
                expandSegments: true,
                height: 36,
              ),
              const SizedBox(height: 10),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(context.t.settings.includeWallpaperLossless),
                value: includeWallpaper,
                onChanged: (v) =>
                    setDialogState(() => includeWallpaper = v ?? true),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AppButton(
                    label: t.common.cancel,
                    variant: AppButtonVariant.text,
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  AppButton(
                    label: t.presets.saveSnapshot,
                    onPressed: () async {
                      final theme = Theme.of(context);
                      final preset = await ref
                          .read(presetProvider.notifier)
                          .saveCustomPreset(
                            name: nameController.text.trim().isEmpty
                                ? 'Custom Snapshot'
                                : nameController.text.trim(),
                            author: authorController.text.trim().isEmpty
                                ? '@user'
                                : authorController.text.trim(),
                            description: 'Custom user-saved theme preset.',
                            formFactor: formFactor,
                            includeWallpaperBytes: includeWallpaper,
                            previewColors: [
                              theme.colorScheme.primary.toARGB32(),
                              theme.colorScheme.secondary.toARGB32(),
                              theme.colorScheme.surface.toARGB32(),
                            ],
                          );
                      if (context.mounted) {
                        Navigator.pop(context);
                        setState(() => _selectedSegment = 1);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              t.presets.savedSnapshotSnack(name: preset.name),
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  void _showExportDialog(BuildContext context, AppThemePreset? targetPreset) {
    final t = context.t;
    final nameController = TextEditingController(
      text: targetPreset?.name ?? 'My ShonenX Theme',
    );
    final authorController = TextEditingController(
      text: targetPreset?.author ?? '@roshancodespace',
    );
    final descController = TextEditingController(
      text: targetPreset?.description ?? 'Exported custom theme configuration.',
    );
    var formFactor = targetPreset?.formFactor ?? PresetFormFactor.both;

    AppThemePreset buildExportPreset(BuildContext ctx) {
      final name = nameController.text.trim().isEmpty
          ? 'My ShonenX Theme'
          : nameController.text.trim();
      final author = authorController.text.trim().isEmpty
          ? 'Community'
          : authorController.text.trim();
      final desc = descController.text.trim().isEmpty
          ? 'Custom ShonenX theme preset.'
          : descController.text.trim();

      if (targetPreset != null) {
        return targetPreset.copyWith(
          name: name,
          author: author,
          description: desc,
          formFactor: formFactor,
        );
      }

      final cs = Theme.of(ctx).colorScheme;
      return AppThemePreset.fromStates(
        id: 'exported_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        description: desc,
        author: author,
        formFactor: formFactor,
        previewColors: [
          cs.primary.toARGB32(),
          cs.secondary.toARGB32(),
          cs.surface.toARGB32(),
        ],
        themePrefs: ref.read(themePrefsProvider),
        uiPrefs: ref.read(uiPrefsProvider),
        shellPrefs: ref.read(shellPrefsProvider),
      );
    }

    final hasWallpaper =
        (targetPreset?.hasWallpaper ?? false) ||
        ref.read(themePrefsProvider).wallpaperSettings != null;
    var includeWallpaper = hasWallpaper;
    var exportBinary = true;

    AppDialog.show(
      context: context,
      title: targetPreset != null
          ? t.presets.exportPresetTitle
          : t.presets.exportCurrentTitle,
      maxWidth: 460,
      child: StatefulBuilder(
        builder: (context, setDialogState) {
          final cs = Theme.of(context).colorScheme;
          final clipboardBlocked = includeWallpaper && hasWallpaper;

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: t.presets.presetName,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              AppTextField(
                controller: authorController,
                decoration: InputDecoration(
                  labelText: t.presets.authorCreator,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              AppTextField(
                controller: descController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: t.presets.description,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              AppButtonGroup<PresetFormFactor>(
                segments: PresetFormFactor.values
                    .map(
                      (ff) => ButtonSegment(
                        value: ff,
                        icon: Icon(_formFactorIcon(ff), size: 15),
                        label: Text(ff.label),
                      ),
                    )
                    .toList(),
                selected: {formFactor},
                onSelectionChanged: (s) =>
                    setDialogState(() => formFactor = s.first),
                expandSegments: true,
                height: 36,
              ),
              if (hasWallpaper) ...[
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  dense: true,
                  title: Text(
                    context.t.settings.includeWallpaper,
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    exportBinary
                        ? 'Embeds full image in .sxtheme'
                        : 'Embeds base64 image in .json',
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                  ),
                  value: includeWallpaper,
                  onChanged: (v) => setDialogState(() => includeWallpaper = v),
                ),
              ],
              const SizedBox(height: 10),
              AppButtonGroup<bool>(
                expandSegments: true,
                height: 38,
                selected: {exportBinary},
                segments: [
                  ButtonSegment(
                    value: true,
                    label: Text(context.t.settings.sxthemeRecommended),
                  ),
                  ButtonSegment(
                    value: false,
                    label: Text(context.t.settings.json),
                  ),
                ],
                onSelectionChanged: (s) {
                  if (s.isNotEmpty) {
                    setDialogState(() => exportBinary = s.first);
                  }
                },
              ),
              if (clipboardBlocked) ...[
                const SizedBox(height: 8),
                Text(
                  context.t.settings.clipboardCopyDisabledWhileWallpaper,
                  style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                ),
              ],
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.end,
                children: [
                  if (!clipboardBlocked)
                    AppButton(
                      label: t.presets.copyJson,
                      variant: AppButtonVariant.outlined,
                      icon: Icons.copy_rounded,
                      onPressed: () async {
                        final raw = buildExportPreset(context);
                        final exportPreset = await ref
                            .read(presetProvider.notifier)
                            .prepareExportPreset(raw, includeWallpaper: false);
                        await Clipboard.setData(
                          ClipboardData(text: exportPreset.toJsonString()),
                        );
                        if (!context.mounted) return;
                        Navigator.pop(context);
                        AppSnackbar.success(
                          context,
                          t.presets.copiedSnack(
                            name: exportPreset.name,
                            author: exportPreset.author,
                          ),
                        );
                      },
                    ),
                  AppButton(
                    label: exportBinary ? 'Export .sxtheme' : 'Export .json',
                    icon: Platform.isLinux
                        ? Icons.save_alt_rounded
                        : Icons.share_rounded,
                    onPressed: () async {
                      final raw = buildExportPreset(context);
                      final notifier = ref.read(presetProvider.notifier);
                      final safeName = raw.name.toLowerCase().replaceAll(
                        RegExp(r'[^a-z0-9]+'),
                        '_',
                      );
                      final ext = exportBinary ? 'sxtheme' : 'json';
                      final fileName = '$safeName.$ext';

                      final List<int>? binaryBytes = exportBinary
                          ? await notifier.exportSxThemeBytes(
                              raw,
                              includeWallpaper: includeWallpaper,
                            )
                          : null;
                      final String? jsonContent = exportBinary
                          ? null
                          : (await notifier.prepareExportPreset(
                              raw,
                              includeWallpaper: includeWallpaper,
                            )).toJsonString();

                      Future<void> saveViaPicker() async {
                        final savePath = await FilePicker.platform.saveFile(
                          dialogTitle: 'Export Preset',
                          fileName: fileName,
                        );
                        if (savePath == null) return;
                        final outFile = File(savePath);
                        if (binaryBytes != null) {
                          await outFile.writeAsBytes(binaryBytes, flush: true);
                        } else if (jsonContent != null) {
                          await outFile.writeAsString(jsonContent, flush: true);
                        }
                        if (context.mounted) {
                          AppSnackbar.info(context, 'Saved to $savePath');
                          Navigator.pop(context);
                        }
                      }

                      if (Platform.isLinux) {
                        await saveViaPicker();
                        return;
                      }

                      final tempDir = await getTemporaryDirectory();
                      final outFile = File('${tempDir.path}/$fileName');
                      if (binaryBytes != null) {
                        await outFile.writeAsBytes(binaryBytes, flush: true);
                      } else if (jsonContent != null) {
                        await outFile.writeAsString(jsonContent, flush: true);
                      }

                      if (context.mounted) Navigator.pop(context);
                      try {
                        await SharePlus.instance.share(
                          ShareParams(
                            files: [XFile(outFile.path)],
                            subject: '${raw.name}.$ext',
                          ),
                        );
                      } on UnimplementedError {
                        await saveViaPicker();
                      }
                    },
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  void _showImportJsonDialog(BuildContext context) {
    final jsonController = TextEditingController();
    final t = context.t;

    AppDialog.show(
      context: context,
      title: t.presets.importTitle,
      maxWidth: 480,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  t.presets.pasteBelow,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              AppButton(
                label: t.presets.pasteClipboard,
                variant: AppButtonVariant.text,
                size: AppButtonSize.small,
                icon: Icons.paste_rounded,
                onPressed: () async {
                  final data = await Clipboard.getData(Clipboard.kTextPlain);
                  if (data?.text != null) {
                    jsonController.text = data!.text!;
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          AppTextField(
            controller: jsonController,
            maxLines: 6,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            decoration: InputDecoration(
              hintText: '{ "name": "My Theme", ... }',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
      actions: [
        AppButton(
          label: t.common.cancel,
          variant: AppButtonVariant.text,
          onPressed: () => Navigator.pop(context),
        ),
        AppButton(
          label: t.presets.saveOnly,
          variant: AppButtonVariant.outlined,
          onPressed: () async {
            final text = jsonController.text.trim();
            if (text.isEmpty) return;
            try {
              final preset = await ref
                  .read(presetProvider.notifier)
                  .importPresetFromJson(text, apply: false);
              if (!context.mounted) return;
              Navigator.pop(context);
              setState(() => _selectedSegment = 1);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(t.presets.savedNotApplied(name: preset.name)),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            } catch (e) {
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(t.presets.invalidJson(error: e.toString())),
                  backgroundColor: Theme.of(context).colorScheme.error,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          },
        ),
        AppButton(
          label: t.presets.installApply,
          onPressed: () async {
            final text = jsonController.text.trim();
            if (text.isEmpty) return;
            try {
              final preset = await ref
                  .read(presetProvider.notifier)
                  .importPresetFromJson(text, apply: false);
              if (!context.mounted) return;
              Navigator.pop(context);
              setState(() => _selectedSegment = 1);
              await _handleApplyPreset(context, preset);
            } catch (e) {
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(t.presets.invalidJson(error: e.toString())),
                  backgroundColor: Theme.of(context).colorScheme.error,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          },
        ),
      ],
    );
  }
}

IconData _formFactorIcon(PresetFormFactor ff) => switch (ff) {
  PresetFormFactor.mobile => Icons.smartphone_rounded,
  PresetFormFactor.desktop => Icons.desktop_windows_rounded,
  PresetFormFactor.both => Icons.devices_rounded,
};

class _PresetCard extends StatelessWidget {
  final String name;
  final String author;
  final String description;
  final String subtitleMeta;
  final List<int> previewColors;
  final String? previewImageUrl;
  final PresetFormFactor formFactor;
  final bool hasWallpaper;
  final bool isActive;
  final bool isLoading;
  final VoidCallback? onTap;
  final VoidCallback? onExport;
  final VoidCallback? onDelete;

  const _PresetCard({
    required this.name,
    required this.author,
    required this.description,
    required this.subtitleMeta,
    required this.previewColors,
    required this.formFactor,
    this.previewImageUrl,
    this.hasWallpaper = false,
    this.isActive = false,
    this.isLoading = false,
    this.onTap,
    this.onExport,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final radius = AppCardScope.radiusOf(context);
    final isClassic =
        AppCardScope.maybeOf(context)?.style == SettingsStyle.classic;

    return Material(
      color: isActive
          ? cs.primaryContainer.withValues(alpha: 0.35)
          : (isClassic ? Colors.transparent : cs.surfaceContainerHigh),
      shape: RoundedRectangleBorder(borderRadius: radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (previewImageUrl != null && previewImageUrl!.isNotEmpty)
                ? 172
                : 0,
          ),
          child: Stack(
            children: [
              if (previewImageUrl != null && previewImageUrl!.isNotEmpty)
                Positioned(
                  top: -22,
                  bottom: -22,
                  right: -52,
                  width: 245,
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: 0.6,
                      child: Transform.rotate(
                        angle: 0.30,
                        alignment: Alignment.topCenter,
                        child: ShaderMask(
                          blendMode: BlendMode.dstIn,
                          shaderCallback: (bounds) => const LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Colors.transparent,
                              Colors.black54,
                              Colors.black,
                            ],
                            stops: [0.0, 0.42, 0.9],
                          ).createShader(bounds),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: SmartImage(
                              imageUrl: previewImageUrl!,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Color swatch preview
                        SizedBox(
                          width: 44,
                          height: 36,
                          child: Stack(
                            children: [
                              for (
                                int i = 0;
                                i < previewColors.take(3).length;
                                i++
                              )
                                Positioned(
                                  left: i * 10.0,
                                  top: 4,
                                  child: Container(
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      color: Color(previewColors[i]),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: cs.surface,
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      name,
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  _FormFactorBadge(formFactor: formFactor),
                                  if (hasWallpaper) ...[
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.wallpaper_rounded,
                                      size: 14,
                                      color: cs.primary,
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                subtitleMeta.isNotEmpty
                                    ? '$subtitleMeta • $author'
                                    : author,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        if (isLoading)
                          const SizedBox(
                            width: 22,
                            height: 22,
                            child: AppProgressIndicator(
                              type: AppProgressType.circular,
                              strokeWidth: 2.5,
                            ),
                          )
                        else ...[
                          if (previewImageUrl != null &&
                              previewImageUrl!.isNotEmpty)
                            AppIconButton(
                              size: 32,
                              radius: 10,
                              tooltip: context.t.settings.previewScreenshot,
                              icon: const Icon(
                                Icons.fullscreen_rounded,
                                size: 18,
                              ),
                              onPressed: () => showDialog<void>(
                                context: context,
                                builder: (ctx) => Dialog(
                                  backgroundColor: Colors.transparent,
                                  insetPadding: const EdgeInsets.all(16),
                                  child: GestureDetector(
                                    onTap: () => Navigator.of(ctx).pop(),
                                    child: InteractiveViewer(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(14),
                                        child: SmartImage(
                                          imageUrl: previewImageUrl!,
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          if (isActive) ...[
                            const SizedBox(width: 4),
                            Icon(Icons.check_circle_rounded, color: cs.primary),
                          ],
                          if (onExport != null)
                            AppIconButton(
                              size: 32,
                              radius: 10,
                              tooltip: context.t.presets.exportShareTooltip,
                              icon: const Icon(Icons.share_outlined, size: 18),
                              onPressed: onExport,
                            ),
                          if (onDelete != null)
                            AppIconButton(
                              size: 32,
                              radius: 10,
                              foregroundColor: cs.error,
                              tooltip: context.t.presets.deleteTooltip,
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                              ),
                              onPressed: onDelete,
                            ),
                        ],
                      ],
                    ),
                    if (description.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        description,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormFactorBadge extends StatelessWidget {
  final PresetFormFactor formFactor;

  const _FormFactorBadge({required this.formFactor});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: cs.secondaryContainer.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _formFactorIcon(formFactor),
            size: 11,
            color: cs.onSecondaryContainer,
          ),
          const SizedBox(width: 3),
          Text(
            formFactor.label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontSize: 10,
              color: cs.onSecondaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/models/source_setting.dart';
import 'package:shonenx/source_engine/providers/media_source.dart';
import 'package:shonenx/source_engine/adapters/base_source_adapter.dart';
import 'package:shonenx/source_engine/utils/media_type_extensions.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:shonenx/source_engine/providers/source_settings_provider.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';

import 'package:shonenx/shared/widgets/app_text_field.dart';
class SourceSettingsSheet extends ConsumerStatefulWidget {
  final SourceInfo source;
  final List<SourceSetting> schema;

  const SourceSettingsSheet({
    super.key,
    required this.source,
    required this.schema,
  });

  @override
  ConsumerState<SourceSettingsSheet> createState() =>
      _SourceSettingsSheetState();
}

class _SourceSettingsSheetState extends ConsumerState<SourceSettingsSheet> {
  final _saving = <String>{};

  Future<void> _saveSetting(String id, dynamic value, MediaSource? source) async {
    if (!mounted || _saving.contains(id)) return;
    if (source == null) {
      AppSnackbar.info(context, 'Source is unavailable');
      return;
    }
    setState(() => _saving.add(id));
    try {
      final saved = await ref.read(sourceSettingsProvider(widget.source.id).notifier)
          .updateSetting(id, value, mediaSource: source);
      if (mounted && !saved) {
        AppSnackbar.info(context, 'Unable to save setting');
      }
    } finally {
      if (mounted) setState(() => _saving.remove(id));
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final notifier = ref.read(
        sourceSettingsProvider(widget.source.id).notifier,
      );
      notifier.syncSchemaDefaults(widget.schema,
          runtimeAuthoritative: _getMediaSource() is BaseSourceAdapter);
    });
  }

  MediaSource? _getMediaSource() {
    try {
      if (widget.source.mediaType.usesAnimeSources) {
        return ref.read(animeSourceProvider(widget.source)) as MediaSource;
      } else {
        return ref.read(readingSourceProvider(widget.source)) as MediaSource;
      }
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final source = widget.source;
    final schema = widget.schema;
    final settingsMap = ref.watch(sourceSettingsProvider(source.id));
    final mediaSource = _getMediaSource();
    final l10n = context.l10n;

    return AppSheet(
      title: l10n.sourceSettingsTitle(source.name),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: SettingsSection(
          title: source.name,
          children: schema
              .map((setting) {
                final theme = Theme.of(context);
                final currentValue =
                    settingsMap[setting.id] ?? setting.defaultValue;

                final isSaving = _saving.contains(setting.id);
                bool isEnabled = true;
                String? displaySubtitle = setting.description;

                if (source.id == 'animepahe') {
                  final useWebviewBypass =
                      settingsMap['use_webview_bypass'] ?? true;

                  if (setting.id == 'cf_bypass_proxy' &&
                      useWebviewBypass == true) {
                    isEnabled = false;
                    displaySubtitle = l10n.sourceSettingsCfInactive;
                  }
                }

                final canEdit = isEnabled && !isSaving;
                if (isSaving) displaySubtitle = 'Saving…';

                if (setting.isBoolean) {
                  return SettingsSwitchTile(
                    icon: Icons.toggle_on_outlined,
                    title: setting.name,
                    subtitle: displaySubtitle,
                    value: currentValue as bool? ?? false,
                    onChanged: canEdit
                        ? (val) {
                            _saveSetting(setting.id, val, mediaSource);
                          }
                        : null,
                  );
                } else if (setting.isSelect) {
                  return SettingsActionTile(
                    icon: Icons.list_alt_rounded,
                    title: setting.name,
                    subtitle:
                        currentValue?.toString() ?? l10n.sourceSettingsDefault,
                    onTap: canEdit
                        ? () {
                            _showSelectSheet(
                              context,
                              title: setting.name,
                              options: setting.options ?? [],
                              currentValue: currentValue?.toString() ?? '',
                              onChanged: (val) {
                                _saveSetting(setting.id, val, mediaSource);
                              },
                            );
                          }
                        : null,
                  );
                } else if (setting.isText) {
                  final textSubtitle = isEnabled
                      ? (currentValue?.toString() ?? displaySubtitle)
                      : '${currentValue?.toString() ?? ""}\n(Inactive - In-app Cloudflare Bypass is active)';

                  return SettingsActionTile(
                    icon: Icons.text_fields_rounded,
                    title: setting.name,
                    subtitle: textSubtitle,
                    foregroundColor: isEnabled
                        ? null
                        : theme.colorScheme.onSurface.withValues(alpha: 0.38),
                    onTap: canEdit
                        ? () {
                            _showTextEditSheet(
                              context,
                              title: setting.name,
                              currentValue: currentValue?.toString() ?? '',
                              onChanged: (val) {
                                _saveSetting(setting.id, val, mediaSource);
                              },
                            );
                          }
                        : isSaving ? null : () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(l10n.sourceSettingsCfDisableHint),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                  );
                } else if (setting.isMultiSelect) {
                  final List<String> currentList =
                      (currentValue as List<dynamic>?)
                          ?.map((e) => e.toString())
                          .toList() ??
                      [];

                  return SettingsActionTile(
                    icon: Icons.checklist_rtl_rounded,
                    title: setting.name,
                    subtitle: currentList.isEmpty
                        ? l10n.commonNone
                        : currentList.join(', '),
                    onTap: canEdit
                        ? () {
                            _showMultiSelectSheet(
                              context,
                              title: setting.name,
                              options: setting.options ?? [],
                              currentValues: currentList,
                              onChanged: (val) {
                                _saveSetting(setting.id, val, mediaSource);
                              },
                            );
                          }
                        : null,
                  );
                }

                return null;
              })
              .whereType<Widget>()
              .toList(),
        ),
      ),
    );
  }

  void _showSelectSheet(
    BuildContext context, {
    required String title,
    required List<String> options,
    required String currentValue,
    required ValueChanged<String> onChanged,
  }) {
    AppSheet.showSelector<String>(
      context: context,
      title: title,
      items: options,
      itemLabel: (item) => item,
      selectedValue: currentValue,
      onChanged: onChanged,
    );
  }

  void _showTextEditSheet(
    BuildContext context, {
    required String title,
    required String currentValue,
    required ValueChanged<String> onChanged,
  }) {
    final controller = TextEditingController(text: currentValue);
    AppSheet.show(
      context: context,
      title: title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            controller: controller,
            decoration: const InputDecoration(border: OutlineInputBorder()),
            autofocus: true,
          ),
          const SizedBox(height: 16),
          AppButton(
            label: context.l10n.commonSave,
            variant: AppButtonVariant.primary,
            isExpanded: true,
            onPressed: () {
              onChanged(controller.text);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  void _showMultiSelectSheet(
    BuildContext context, {
    required String title,
    required List<String> options,
    required List<String> currentValues,
    required ValueChanged<List<String>> onChanged,
  }) {
    List<String> selected = List.from(currentValues);

    AppSheet.show(
      context: context,
      title: title,
      child: StatefulBuilder(
        builder: (context, setState) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: AppCardGroup(
                    padding: EdgeInsets.zero,
                    children: options.map((option) {
                      final isSelected = selected.contains(option);
                      void toggle() {
                        setState(() {
                          if (!isSelected) {
                            selected.add(option);
                          } else if (selected.length > 1) {
                            selected.remove(option);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  context.l10n.sourceSettingsMinOneOption,
                                ),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          }
                        });
                      }

                      return AppCardSurface(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        onTap: toggle,
                        child: Row(
                          children: [
                            Expanded(child: Text(option)),
                            Checkbox(
                              value: isSelected,
                              onChanged: (_) => toggle(),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              AppButton(
                label: context.l10n.commonSave,
                variant: AppButtonVariant.primary,
                isExpanded: true,
                onPressed: () {
                  onChanged(selected);
                  Navigator.pop(context);
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/widgets/app_bottom_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/models/source_setting.dart';
import 'package:shonenx/source_engine/providers/media_source.dart';
import 'package:shonenx/source_engine/providers/source_settings_provider.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';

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
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = ref.read(
        sourceSettingsProvider(widget.source.id).notifier,
      );
      notifier.syncSchemaDefaults(widget.schema);
    });
  }

  MediaSource? _getMediaSource() {
    try {
      if (widget.source.mediaType == MediaType.ANIME) {
        return ref.read(animeSourceProvider(widget.source)) as MediaSource;
      } else {
        return ref.read(mangaSourceProvider(widget.source)) as MediaSource;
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
    final notifier = ref.read(sourceSettingsProvider(source.id).notifier);
    final mediaSource = _getMediaSource();
    final l10n = context.l10n;

    return AppBottomSheet(
      title: l10n.sourceSettingsTitle(source.name),
      child: Flexible(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: SettingsSection(
            title: source.name,
            children: schema
                .map((setting) {
                  final theme = Theme.of(context);
                  final currentValue =
                      settingsMap[setting.id] ?? setting.defaultValue;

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

                  if (setting.isBoolean) {
                    return SettingsSwitchTile(
                      icon: Icons.toggle_on_outlined,
                      title: setting.name,
                      subtitle: displaySubtitle,
                      value: currentValue as bool? ?? false,
                      onChanged: isEnabled
                          ? (val) {
                              notifier.updateSetting(
                                setting.id,
                                val,
                                mediaSource: mediaSource,
                              );
                            }
                          : null,
                    );
                  } else if (setting.isSelect) {
                    return SettingsActionTile(
                      icon: Icons.list_alt_rounded,
                      title: setting.name,
                      subtitle:
                          currentValue?.toString() ?? l10n.sourceSettingsDefault,
                      onTap: isEnabled
                          ? () {
                              _showSelectSheet(
                                context,
                                title: setting.name,
                                options: setting.options ?? [],
                                currentValue: currentValue?.toString() ?? '',
                                onChanged: (val) {
                                  notifier.updateSetting(
                                    setting.id,
                                    val,
                                    mediaSource: mediaSource,
                                  );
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
                      onTap: isEnabled
                          ? () {
                              _showTextEditSheet(
                                context,
                                title: setting.name,
                                currentValue: currentValue?.toString() ?? '',
                                onChanged: (val) {
                                  notifier.updateSetting(
                                    setting.id,
                                    val,
                                    mediaSource: mediaSource,
                                  );
                                },
                              );
                            }
                          : () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    l10n.sourceSettingsCfDisableHint,
                                  ),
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
                      onTap: isEnabled
                          ? () {
                              _showMultiSelectSheet(
                                context,
                                title: setting.name,
                                options: setting.options ?? [],
                                currentValues: currentList,
                                onChanged: (val) {
                                  notifier.updateSetting(
                                    setting.id,
                                    val,
                                    mediaSource: mediaSource,
                                  );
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
    AppBottomSheet.showSelector<String>(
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
    AppBottomSheet.show(
      context: context,
      title: title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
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

    AppBottomSheet.show(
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

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/l10n/generated/app_localizations.dart';

typedef SettingsLabel = String Function(AppLocalizations);
typedef SettingsControlBuilder =
    Widget Function(BuildContext context, WidgetRef ref, String title);

class SettingsSource<S, N> {
  const SettingsSource(this.provider, this.notifier);

  final ProviderListenable<S> provider;
  final ProviderListenable<N> notifier;

  SettingBinding<T> bind<T>(T Function(S) read, void Function(N, T) write) =>
      SettingBinding(
        (ref) => ref.watch(provider.select(read)),
        (ref, value) => write(ref.read(notifier), value),
      );
}

class SettingBinding<T> {
  const SettingBinding(this.watch, this.write);

  final T Function(WidgetRef) watch;
  final void Function(WidgetRef, T) write;
}

class SettingDefinition {
  const SettingDefinition({
    required this.id,
    required this.title,
    required this.builder,
    this.visibleWhen,
    this.subtitle,
    this.subpage,
    this.keywords = '',
    this.isNew = false,
  });

  final String id;
  final SettingsLabel title;
  final SettingsLabel? subtitle;
  final String? subpage;
  final String keywords;
  final bool isNew;
  final SettingsControlBuilder builder;
  final bool Function(WidgetRef ref)? visibleWhen;

  static SettingDefinition toggle({
    required String id,
    required SettingsLabel title,
    required IconData icon,
    required SettingBinding<bool> binding,
    SettingsLabel? subtitle,
    String keywords = '',
    bool isNew = false,
    bool Function(WidgetRef)? visibleWhen,
    bool Function(WidgetRef)? enabledWhen,
  }) => SettingDefinition(
    id: id,
    title: title,
    subtitle: subtitle,
    keywords: keywords,
    isNew: isNew,
    visibleWhen: visibleWhen,
    builder: (context, ref, label) => SettingsSwitchTile(
      icon: icon,
      title: label,
      subtitle: subtitle?.call(context.l10n),
      value: binding.watch(ref),
      onChanged: enabledWhen?.call(ref) == false
          ? null
          : (value) => binding.write(ref, value),
    ),
  );

  static SettingDefinition select<T extends Object>({
    required String id,
    required SettingsLabel title,
    required IconData icon,
    required SettingBinding<T> binding,
    required Iterable<T> options,
    required String Function(T, AppLocalizations) optionLabel,
    SettingsLabel? subtitle,
    String keywords = '',
    bool isNew = false,
    bool Function(WidgetRef)? visibleWhen,
    bool Function(WidgetRef)? enabledWhen,
  }) => SettingDefinition(
    id: id,
    title: title,
    subtitle: subtitle,
    keywords: keywords,
    isNew: isNew,
    visibleWhen: visibleWhen,
    builder: (context, ref, label) => SettingsDropdownTile<T>(
      icon: icon,
      title: label,
      subtitle: subtitle?.call(context.l10n),
      value: binding.watch(ref),
      items: [
        for (final option in options)
          DropdownMenuItem(
            value: option,
            child: Text(optionLabel(option, context.l10n)),
          ),
      ],
      onChanged: enabledWhen?.call(ref) == false
          ? null
          : (value) {
              if (value != null) binding.write(ref, value);
            },
    ),
  );

  static SettingDefinition slider({
    required String id,
    required SettingsLabel title,
    required IconData icon,
    required SettingBinding<double> binding,
    required double min,
    required double max,
    required int divisions,
    required String Function(double) format,
    SettingsLabel? subtitle,
    String keywords = '',
    bool isNew = false,
    bool Function(WidgetRef)? visibleWhen,
    bool Function(WidgetRef)? enabledWhen,
  }) => SettingDefinition(
    id: id,
    title: title,
    subtitle: subtitle,
    keywords: keywords,
    isNew: isNew,
    visibleWhen: visibleWhen,
    builder: (context, ref, label) {
      final value = binding.watch(ref).clamp(min, max);
      return SettingsSliderTile(
        icon: icon,
        title: label,
        subtitle: subtitle?.call(context.l10n),
        value: value,
        min: min,
        max: max,
        divisions: divisions,
        label: format(value),
        onChanged: enabledWhen?.call(ref) == false
            ? null
            : (value) => binding.write(ref, value),
      );
    },
  );

  static SettingDefinition action({
    required String id,
    required SettingsLabel title,
    required IconData icon,
    required void Function(BuildContext, WidgetRef) onTap,
    SettingsLabel? subtitle,
    String Function(WidgetRef, AppLocalizations)? summary,
    String? subpage,
    String keywords = '',
    bool isNew = false,
    bool Function(WidgetRef)? visibleWhen,
  }) => SettingDefinition(
    id: id,
    title: title,
    subtitle: subtitle,
    subpage: subpage,
    keywords: keywords,
    isNew: isNew,
    visibleWhen: visibleWhen,
    builder: (context, ref, label) => SettingsNavTile(
      icon: icon,
      title: label,
      subtitle:
          summary?.call(ref, context.l10n) ?? subtitle?.call(context.l10n),
      onTap: () => onTap(context, ref),
    ),
  );

  Widget build() => DefinedSetting(key: ValueKey(id), definition: this);
}

class SettingsSectionDefinition {
  const SettingsSectionDefinition({
    required this.id,
    required this.title,
    required this.settings,
    this.advanced = false,
  });

  final String id;
  final SettingsLabel title;
  final List<SettingDefinition> settings;
  final bool advanced;

  SettingsSection build(BuildContext context, WidgetRef ref) => SettingsSection(
    key: ValueKey(id),
    title: title(context.l10n),
    advanced: advanced,
    flat: true,
    children: [
      for (final setting in settings)
        if (setting.visibleWhen?.call(ref) ?? true) setting.build(),
    ],
  );
}

class DefinedSetting extends ConsumerWidget {
  const DefinedSetting({super.key, required this.definition});

  final SettingDefinition definition;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      definition.builder(context, ref, definition.title(context.l10n));
}

class SettingsPageDefinition {
  const SettingsPageDefinition({
    required this.title,
    required this.sections,
    this.wrapBody,
  });

  final SettingsLabel title;
  final List<SettingsSectionDefinition> sections;
  final Widget Function(BuildContext, WidgetRef, Widget)? wrapBody;
}

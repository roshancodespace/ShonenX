import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_definition.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_search.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';

class DefinedSettingsPage extends ConsumerWidget {
  const DefinedSettingsPage({super.key, required this.definition});

  final SettingsPageDefinition definition;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = DefinedSettingsList(sections: definition.sections);
    return AppScaffold(
      title: definition.title(context.l10n),
      body: definition.wrapBody?.call(context, ref, list) ?? list,
    );
  }
}

class DefinedSettingsList extends ConsumerWidget {
  const DefinedSettingsList({
    super.key,
    required this.sections,
    this.shrinkWrap = false,
  });

  final List<SettingsSectionDefinition> sections;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SettingsList(
    searchable: false,
    shrinkWrap: shrinkWrap,
    children: [
      for (final definition in sections)
        if (definition.build(context, ref) case final section
            when section.children!.isNotEmpty)
          section,
    ],
  );
}

class SettingsList extends StatefulWidget {
  const SettingsList({
    super.key,
    required this.children,
    this.padding,
    this.physics,
    this.shrinkWrap = false,
    this.searchable,
  });

  final List<Widget> children;
  final EdgeInsetsGeometry? padding;
  final ScrollPhysics? physics;
  final bool shrinkWrap;
  final bool? searchable;

  @override
  State<SettingsList> createState() => _SettingsListState();
}

class _SettingsListState extends State<SettingsList> {
  final _search = TextEditingController();
  String? _seed;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final seed = SettingsSearchSeed.of(context);
    if (_seed == seed) return;
    _seed = seed;
    final label = _labelForSeed(seed);
    _search.value = TextEditingValue(
      text: label,
      selection: TextSelection.collapsed(offset: label.length),
    );
  }

  String _labelForSeed(String seed) {
    if (seed.isEmpty) return seed;
    for (final section in widget.children.whereType<SettingsSection>()) {
      if (section.key == ValueKey(seed)) return section.title;
      for (final setting
          in (section.children ?? const <Widget>[])
              .whereType<DefinedSetting>()) {
        if (setting.definition.id == seed) {
          return setting.definition.title(context.l10n);
        }
      }
    }
    return seed;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searchable =
        widget.searchable ??
        widget.children.whereType<SettingsSection>().fold<int>(
              0,
              (count, section) => count + (section.children?.length ?? 1),
            ) >=
            6;
    return ListenableBuilder(
      listenable: _search,
      builder: (context, _) {
        final words = settingsSearchWords(_search.text);
        final children = words.isEmpty
            ? widget.children
            : [
                for (final child in widget.children)
                  if (_filter(child, words) case final match?) match,
              ];
        return ListView(
          shrinkWrap: widget.shrinkWrap,
          physics: widget.physics,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding:
              widget.padding ??
              EdgeInsets.only(bottom: AppPageInsets.bottomOf(context)),
          children: [
            if (searchable || _seed?.isNotEmpty == true)
              SettingsSearchField(
                controller: _search,
                onClear: _search.clear,
                hint: 'Search this page',
              ),
            if (children.isEmpty && words.isNotEmpty)
              const AppEmptyState(
                icon: Icons.search_off_rounded,
                title: 'No matching settings',
                subtitle: 'Try a different term or clear the search.',
              )
            else
              ...children,
          ],
        );
      },
    );
  }

  Widget? _filter(Widget widget, List<String> words) {
    if (widget is SettingsSection) {
      final items = widget.children ?? [widget.child!];
      final matches =
          settingsSearchMatches(words, [widget.title, widget.subtitle])
          ? items
          : items
                .where(
                  (item) => _matchesTile(item, words, [
                    widget.title,
                    widget.subtitle,
                  ]),
                )
                .toList();
      if (matches.isEmpty) return null;
      return SettingsSection(
        key: widget.key,
        title: widget.title,
        subtitle: widget.subtitle,
        flat: widget.flat,
        children: matches,
      );
    }
    if (widget is SettingsGridSection) {
      return settingsSearchMatches(words, [widget.title, widget.subtitle])
          ? widget
          : null;
    }
    return _matchesTile(widget, words) ? widget : null;
  }

  bool _matchesTile(
    Widget widget,
    List<String> words, [
    List<String?> section = const [],
  ]) {
    final text = switch (widget) {
      DefinedSetting(:final definition) => [
        definition.title(context.l10n),
        definition.subtitle?.call(context.l10n),
        definition.keywords,
      ],
      SettingsNavTile(:final title, :final subtitle) => [title, subtitle],
      SettingsSwitchTile(:final title, :final subtitle) => [title, subtitle],
      SettingsActionTile(:final title, :final subtitle) => [title, subtitle],
      SettingsDropdownTile(:final title, :final subtitle) => [title, subtitle],
      SettingsRadioTile(:final title, :final subtitle) => [title, subtitle],
      SettingsSliderTile(:final title, :final subtitle) => [title, subtitle],
      SettingsSelectionTile(:final title, :final subtitle) => [title, subtitle],
      SettingsChoiceTile(:final title) => [title],
      SettingsSegmentedTile(:final title) => [title],
      SettingsSearchProxy() => null,
      _ => const <String?>[],
    };
    return text == null
        ? _matchesTile((widget as SettingsSearchProxy).child, words, section)
        : text.isNotEmpty &&
              settingsSearchMatches(words, [...section, ...text]);
  }
}

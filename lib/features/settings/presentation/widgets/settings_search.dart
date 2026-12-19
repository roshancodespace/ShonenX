import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';
import 'package:shonenx/shared/widgets/app_search_bar.dart';

List<String> settingsSearchWords(String value) => value
    .toLowerCase()
    .split(RegExp(r'[\s/–—.,:_-]+'))
    .where((word) => word.isNotEmpty)
    .toList();

bool settingsSearchMatches(List<String> words, Iterable<String?> text) {
  if (words.isEmpty) return true;
  final haystack = settingsSearchWords(
    text.whereType<String>().join(' '),
  ).join(' ');
  return words.every(haystack.contains);
}

class SettingsSearchField extends StatelessWidget {
  const SettingsSearchField({
    super.key,
    required this.controller,
    required this.onClear,
    required this.hint,
  });

  final TextEditingController controller;
  final VoidCallback onClear;
  final String hint;

  @override
  Widget build(BuildContext context) => Padding(
    padding: AppPageInsets.sidesOf(
      context,
    ).copyWith(top: AppPageInsets.top, bottom: 8),
    child: AppSearchBar(
      controller: controller,
      autofocus: false,
      height: 46,
      leading: const Icon(Icons.search_rounded),
      hintText: hint,
      onBackPressed: onClear,
      onClearPressed: onClear,
      clearTooltip: context.l10n.commonClear,
    ),
  );
}

class SettingsSearchSeed extends InheritedWidget {
  const SettingsSearchSeed({
    super.key,
    required this.query,
    required super.child,
  });

  final String query;

  static String of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SettingsSearchSeed>()?.query ??
      '';

  @override
  bool updateShouldNotify(SettingsSearchSeed oldWidget) =>
      query != oldWidget.query;
}

abstract interface class SettingsSearchProxy {
  Widget get child;
}

import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/discovery/domain/models/search_filter_options.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';

class ActiveFilterBar extends StatelessWidget {
  final String? category;
  final Map<String, List<String>> filters;
  final List<FilterGroup> filterGroups;
  final VoidCallback? onClearCategory;
  final void Function(String groupId, String optionId) onRemoveFilter;
  final VoidCallback onClearAll;

  const ActiveFilterBar({
    super.key,
    this.category,
    required this.filters,
    required this.filterGroups,
    this.onClearCategory,
    required this.onRemoveFilter,
    required this.onClearAll,
  });

  String _formatLabel(String groupId, String optionId) {
    for (final group in filterGroups) {
      if (group.id == groupId) {
        final label = group.labelFor(optionId);
        if (group.type == FilterControlType.singleSelect) {
          return '${group.label}: $label';
        }
        return groupId == 'tag' ? '#$label' : label;
      }
    }
    return groupId == 'tag' ? '#$optionId' : optionId;
  }

  @override
  Widget build(BuildContext context) {
    const chipPadding = EdgeInsets.symmetric(horizontal: 10, vertical: 6);

    final chips = <Widget>[
      if (category != null && category!.isNotEmpty)
        AppChip(
          label: category!,
          selected: true,
          showCheckmark: false,
          showBorder: false,
          padding: chipPadding,
          onDeleted: onClearCategory,
        ),
      for (final entry in filters.entries)
        for (final value in entry.value)
          AppChip(
            label: _formatLabel(entry.key, value),
            selected: true,
            showCheckmark: false,
            showBorder: false,
            padding: chipPadding,
            onDeleted: () => onRemoveFilter(entry.key, value),
          ),
    ];

    if (chips.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: AppPageInsets.sides,
        physics: const BouncingScrollPhysics(),
        itemCount: chips.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          if (index == chips.length) {
            return Center(
              child: AppButton(
                label: context.t.common.clearAllLower,
                variant: AppButtonVariant.text,
                size: AppButtonSize.small,
                onPressed: onClearAll,
              ),
            );
          }
          return Center(child: chips[index]);
        },
      ),
    );
  }
}

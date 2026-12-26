import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/discovery/domain/models/search_filter_options.dart';
import 'package:shonenx/features/discovery/providers/source_filters_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_search_bar.dart';

class AdvancedSearchSheet extends ConsumerStatefulWidget {
  final String initialQuery;
  final MediaType type;
  final Map<String, List<String>> initialFilters;
  final String? sourceId;
  final void Function(String query, Map<String, List<String>> filters) onApply;
  final VoidCallback? onReset;

  const AdvancedSearchSheet({
    super.key,
    required this.initialQuery,
    required this.type,
    required this.initialFilters,
    this.sourceId,
    required this.onApply,
    this.onReset,
  });

  @override
  ConsumerState<AdvancedSearchSheet> createState() =>
      _AdvancedSearchSheetState();
}

class _AdvancedSearchSheetState extends ConsumerState<AdvancedSearchSheet> {
  late final TextEditingController _queryController;
  final Map<String, TextEditingController> _searchControllers = {};
  late Map<String, Set<String>> _selected;

  @override
  void initState() {
    super.initState();
    _queryController = TextEditingController(text: widget.initialQuery);
    _selected = {
      for (final entry in widget.initialFilters.entries)
        if (entry.value.isNotEmpty) entry.key: Set<String>.from(entry.value),
    };
  }

  @override
  void dispose() {
    _queryController.dispose();
    for (final c in _searchControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _controllerFor(String groupId) {
    return _searchControllers.putIfAbsent(
      groupId,
      () => TextEditingController()..addListener(() => setState(() {})),
    );
  }

  void _toggleOption(FilterGroup group, String optionId) {
    setState(() {
      if (group.type == FilterControlType.singleSelect) {
        if (optionId == group.defaultValue) {
          _selected.remove(group.id);
        } else {
          _selected[group.id] = {optionId};
        }
        return;
      }

      final current = _selected.putIfAbsent(group.id, () => {});
      if (!current.remove(optionId)) {
        current.add(optionId);
      }
      if (current.isEmpty) _selected.remove(group.id);
    });
  }

  void _submit() {
    final result = <String, List<String>>{
      for (final entry in _selected.entries)
        if (entry.value.isNotEmpty) entry.key: entry.value.toList(),
    };
    widget.onApply(_queryController.text, result);
    Navigator.pop(context);
  }

  void _reset() {
    if (widget.onReset != null) {
      widget.onReset!();
    } else {
      widget.onApply('', const {});
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final tagsState = ref.watch(
      discoveryFiltersProvider((type: widget.type, sourceId: widget.sourceId)),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSearchBar(
          controller: _queryController,
          onBackPressed: () => Navigator.pop(context),
          onClearPressed: () => _queryController.clear(),
          onSubmitted: (_) => _submit(),
          autofocus: false,
          height: 46,
          hintText: 'Search ${widget.type.name.toLowerCase()}...',
          leading: const Icon(Icons.search_rounded),
        ),
        const SizedBox(height: 16),
        Flexible(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: tagsState.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: AppProgressIndicator(type: AppProgressType.circular),
                ),
              ),
              error: (_, __) => AppEmptyState(
                icon: Icons.error_outline_rounded,
                title: context.t.discovery.failedToLoadFilters,
                subtitle: context.t.discovery.tryReopeningTheFilterSheet,
              ),
              data: (data) {
                final groups = data.groups;
                if (groups.isEmpty) {
                  return AppEmptyState(
                    icon: Icons.tune_rounded,
                    title: context.t.discovery.noFiltersAvailable,
                    subtitle: context.t.discovery.sourceDoesNotExposeAdditional,
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < groups.length; i++) ...[
                      _buildGroupSection(context, groups[i]),
                      if (i < groups.length - 1) const SizedBox(height: 20),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            AppButton(
              label: context.t.common.reset,
              variant: AppButtonVariant.text,
              onPressed: _reset,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AppButton(
                label: context.t.discovery.applyFilters,
                icon: Icons.check_rounded,
                isExpanded: true,
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title, {
    int selectedCount = 0,
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
              color: cs.onSurface,
            ),
          ),
          if (selectedCount > 0) ...[
            const SizedBox(width: 8),
            Text(
              '$selectedCount selected',
              style: theme.textTheme.labelSmall?.copyWith(
                color: cs.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGroupSection(BuildContext context, FilterGroup group) {
    final selectedSet = _selected[group.id] ?? const <String>{};

    if (group.type == FilterControlType.searchableMultiSelect) {
      final controller = _controllerFor(group.id);
      final query = controller.text.trim().toLowerCase();
      final suggestions = query.isEmpty
          ? const <FilterOption>[]
          : group.options
                .where(
                  (o) =>
                      !selectedSet.contains(o.id) &&
                      o.label.toLowerCase().contains(query),
                )
                .take(8)
                .toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            context,
            group.label,
            selectedCount: selectedSet.length,
          ),
          if (selectedSet.isNotEmpty) ...[
            AppChipGroup(
              spacing: 6,
              runSpacing: 6,
              children: selectedSet.map((id) {
                return AppChip(
                  showBorder: false,
                  label: group.labelFor(id),
                  selected: true,
                  onSelected: (_) => _toggleOption(group, id),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
          ],
          AppSearchBar(
            controller: controller,
            onBackPressed: controller.clear,
            onClearPressed: controller.clear,
            autofocus: false,
            height: 42,
            hintText: 'Filter ${group.label.toLowerCase()}...',
            leading: const Icon(Icons.tag_rounded, size: 18),
          ),
          if (suggestions.isNotEmpty) ...[
            const SizedBox(height: 10),
            AppChipGroup(
              spacing: 6,
              runSpacing: 6,
              children: suggestions
                  .map(
                    (opt) => AppChip(
                      showBorder: false,
                      label: opt.label,
                      icon: Icons.add_rounded,
                      onTap: () {
                        _toggleOption(group, opt.id);
                        controller.clear();
                      },
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          context,
          group.label,
          selectedCount: group.type == FilterControlType.multiSelect
              ? selectedSet.length
              : 0,
        ),
        AppChipGroup(
          spacing: 6,
          runSpacing: 6,
          children: group.options.map((opt) {
            final isSelected =
                selectedSet.contains(opt.id) ||
                (selectedSet.isEmpty &&
                    group.type == FilterControlType.singleSelect &&
                    opt.id == group.defaultValue);

            return AppChip(
              showBorder: false,
              label: opt.label,
              selected: isSelected,
              showCheckmark: group.type != FilterControlType.singleSelect,
              onSelected: (_) => _toggleOption(group, opt.id),
            );
          }).toList(),
        ),
      ],
    );
  }
}

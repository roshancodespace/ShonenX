import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/settings/presentation/source_settings_sheet.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_expandable.dart';
import 'package:shonenx/features/discovery/presentation/widgets/source_avatar_icon.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/source_engine/source_registry.dart';
import 'package:shonenx/source_engine/utils/media_type_extensions.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';

class SourceSelectorList extends ConsumerWidget {
  final List<SourceInfo> availableSources;
  final SourceInfo? currentSource;
  final MediaType mediaType;
  final void Function(BuildContext context, SourceInfo source) onSourceSelected;
  final void Function()? onSettingsClosed;
  final bool showDoneButton;
  final bool aggregateDirectSources;

  const SourceSelectorList({
    super.key,
    required this.availableSources,
    this.currentSource,
    required this.mediaType,
    required this.onSourceSelected,
    this.onSettingsClosed,
    this.showDoneButton = false,
    this.aggregateDirectSources = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (availableSources.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: Text(
            context.t.source.noSources,
            style: textTheme.bodyLarge?.copyWith(color: cs.onSurfaceVariant),
          ),
        ),
      );
    }

    final directSources = aggregateDirectSources
        ? availableSources.where((source) => source.directById).toList()
        : const <SourceInfo>[];
    final groupedList = groupSourcesByProvider(
      availableSources
          .where((source) => !directSources.contains(source))
          .toList(),
    );

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (directSources.isNotEmpty)
            _SourceRow(
              title: 'All addons',
              leading: Icon(allAddonsIcon, size: 28, color: cs.primary),
              selected: currentSource?.directById == true,
              onTap: () => onSourceSelected(
                context,
                directSources.where((s) => s == currentSource).firstOrNull ??
                    directSources.first,
              ),
            ),
          for (final group in groupedList)
            _SourceGroupCardTile(
              key: ValueKey(group.key),
              sources: group.sources,
              variantLabel: group.variantLabel,
              currentSource: currentSource,
              mediaType: mediaType,
              onSourceSelected: onSourceSelected,
              onSettingsClosed: onSettingsClosed,
            ),
          if (showDoneButton) ...[
            const SizedBox(height: 16),
            FilledButton(
              onPressed: context.pop,
              style: FilledButton.styleFrom(
                backgroundColor: cs.primary,
                foregroundColor: cs.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                elevation: 1,
              ),
              child: Text(
                context.t.common.done,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SourceGroupCardTile extends ConsumerWidget {
  final List<SourceInfo> sources;
  final String variantLabel;
  final SourceInfo? currentSource;
  final MediaType mediaType;
  final void Function(BuildContext context, SourceInfo source) onSourceSelected;
  final void Function()? onSettingsClosed;

  const _SourceGroupCardTile({
    super.key,
    required this.sources,
    required this.variantLabel,
    required this.currentSource,
    required this.mediaType,
    required this.onSourceSelected,
    this.onSettingsClosed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (sources.length == 1) {
      return _buildTile(context, ref, sources.first);
    }

    final hasSelectedVariant = sources.contains(currentSource);
    final defaultVariant = sources.firstWhere((source) {
      final lang = source.lang?.toLowerCase();
      return lang == 'en' || lang == 'english';
    }, orElse: () => sources.first);
    final activeVariant = hasSelectedVariant ? currentSource! : defaultVariant;

    return AppExpandable(
      selected: hasSelectedVariant,
      onHeaderTap: () => onSourceSelected(context, activeVariant),
      expandTooltip: 'Expand variants',
      collapseTooltip: 'Collapse variants',
      leading: SourceAvatarIcon(source: activeVariant, size: 28),
      title: activeVariant.name,
      subtitle: variantLabel,
      headerPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      childrenPadding: const EdgeInsets.fromLTRB(12, 2, 12, 6),
      children: [
        for (final source in sources)
          _buildTile(context, ref, source, isVariant: true),
      ],
    );
  }

  Future<void> _openSettings(
    BuildContext context,
    WidgetRef ref,
    SourceInfo source,
  ) async {
    final sourceImpl = mediaType.usesAnimeSources
        ? ref.read(animeSourceProvider(source))
        : ref.read(readingSourceProvider(source));
    final schema = await sourceImpl.getSettingsSchema();
    if (!context.mounted || schema.isEmpty) return;

    await AppSheet.showContent(
      context: context,
      useRootNavigator: false,
      builder: (_) => SourceSettingsSheet(source: source, schema: schema),
    );
    onSettingsClosed?.call();
  }

  Widget _buildTile(
    BuildContext context,
    WidgetRef ref,
    SourceInfo source, {
    bool isVariant = false,
  }) => _SourceRow(
    title: isVariant ? source.displayLang : source.name,
    language: isVariant ? null : source.displayLang,
    leading: SourceAvatarIcon(source: source, size: 28),
    selected: currentSource == source,
    onTap: () => onSourceSelected(context, source),
    onLongPress: () => _openSettings(context, ref, source),
  );
}

class _SourceRow extends StatelessWidget {
  final Widget leading;
  final String title;
  final String? language;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _SourceRow({
    required this.leading,
    required this.title,
    this.language,
    required this.selected,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Semantics(
      selected: selected,
      child: AppCardSurface(
        selected: selected,
        color: Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Row(
          children: [
            leading,
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
            if (language != null) ...[
              const SizedBox(width: 8),
              Text(language!, style: theme.textTheme.labelMedium),
            ],
            if (selected) ...[
              const SizedBox(width: 12),
              Icon(Icons.check_rounded, size: 20, color: cs.primary),
            ],
          ],
        ),
      ),
    );
  }
}

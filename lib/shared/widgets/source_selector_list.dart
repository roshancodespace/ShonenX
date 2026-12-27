import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/settings/presentation/source_settings_sheet.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_expandable.dart';
import 'package:shonenx/shared/widgets/selection_card_group.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/models/source_setting.dart';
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
      availableSources.where((source) => !directSources.contains(source)).toList(),
    );

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCardGroup(
            padding: EdgeInsets.zero,
            dividerIndent: 52,
            header: Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.t.source.availableSources,
                    style: textTheme.labelMedium?.copyWith(
                      color: cs.primary,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.t.source.selectExtensionMediaPlaybackChapter,
                    style: textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            children: [
              if (directSources.isNotEmpty)
                SelectionCardTile(
                  title: 'All addons',
                  leading: const Icon(Icons.layers_outlined, size: 24),
                  isSelected: currentSource?.directById == true,
                  onTap: () => onSourceSelected(
                    context,
                    directSources.where((s) => s == currentSource).firstOrNull ?? directSources.first,
                  ),
                ),
              for (final (index, group) in groupedList.indexed)
                _SourceGroupCardTile(
                  key: ValueKey(group.key),
                  sources: group.sources,
                  variantLabel: group.variantLabel,
                  currentSource: currentSource,
                  mediaType: mediaType,
                  isLastGroup: index == groupedList.length - 1,
                  onSourceSelected: onSourceSelected,
                  onSettingsClosed: onSettingsClosed,
                ),
            ],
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
  final bool isLastGroup;
  final void Function(BuildContext context, SourceInfo source) onSourceSelected;
  final void Function()? onSettingsClosed;

  const _SourceGroupCardTile({
    super.key,
    required this.sources,
    required this.variantLabel,
    required this.currentSource,
    required this.mediaType,
    required this.isLastGroup,
    required this.onSourceSelected,
    this.onSettingsClosed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;

    if (sources.length == 1) {
      return _buildTile(
        context: context,
        ref: ref,
        sourceInfo: sources.first,
        isSubItem: false,
        parentIconUrl: sources.first.iconUrl,
        showDivider: !isLastGroup,
      );
    }

    final hasSelectedVariant = sources.any((s) => s.id == currentSource?.id);
    final defaultVariant = sources.firstWhere((s) {
      final l = s.lang?.toLowerCase();
      return l == 'en' || l == 'english';
    }, orElse: () => sources.first);
    final activeVariant = hasSelectedVariant ? currentSource! : defaultVariant;

    return AppExpandable(
      selected: hasSelectedVariant,
      onHeaderTap: () => onSourceSelected(context, activeVariant),
      expandTooltip: 'Expand variants',
      collapseTooltip: 'Collapse variants',
      leading: _buildIcon(
        cs,
        activeVariant.iconUrl?.isNotEmpty == true
            ? activeVariant.iconUrl
            : sources.first.iconUrl,
        size: 24,
      ),
      title: activeVariant.name,
      subtitle: '$variantLabel • ${activeVariant.displayLang}',
      trailing: _buildSettingsButton(context, ref, activeVariant),
      headerPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      childrenPadding: const EdgeInsets.fromLTRB(10, 2, 10, 10),
      children: [
        for (final (vIdx, s) in sources.indexed)
          _buildTile(
            context: context,
            ref: ref,
            sourceInfo: s,
            isSubItem: true,
            parentIconUrl: sources.first.iconUrl,
            showDivider: vIdx < sources.length - 1,
          ),
      ],
    );
  }

  Widget _buildIcon(ColorScheme cs, String? iconUrl, {required double size}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: (iconUrl != null && iconUrl.isNotEmpty)
          ? SmartImage(
              imageUrl: iconUrl,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => Icon(
                Icons.extension_rounded,
                size: size,
                color: cs.onSurfaceVariant,
              ),
            )
          : Icon(
              Icons.extension_rounded,
              size: size,
              color: cs.onSurfaceVariant,
            ),
    );
  }

  Widget _buildSettingsButton(
    BuildContext context,
    WidgetRef ref,
    SourceInfo sourceInfo,
  ) {
    final cs = Theme.of(context).colorScheme;
    final sourceImpl = mediaType.usesAnimeSources
        ? ref.read(animeSourceProvider(sourceInfo))
        : ref.read(readingSourceProvider(sourceInfo));

    return FutureBuilder<List<SourceSetting>>(
      future: sourceImpl.getSettingsSchema(),
      builder: (context, snapshot) {
        final hasSettings = snapshot.hasData && snapshot.data!.isNotEmpty;
        if (!hasSettings) return const SizedBox.shrink();

        return IconButton(
          icon: const Icon(Icons.settings_outlined, size: 18),
          color: cs.onSurfaceVariant,
          visualDensity: VisualDensity.compact,
          tooltip: context.t.extensions.sourceSettings,
          onPressed: () {
            AppSheet.showContent(
              context: context,
              useRootNavigator: false,
              builder: (context) => SourceSettingsSheet(
                source: sourceInfo,
                schema: snapshot.data!,
              ),
            ).then((_) => onSettingsClosed?.call());
          },
        );
      },
    );
  }

  Widget _buildTile({
    required BuildContext context,
    required WidgetRef ref,
    required SourceInfo sourceInfo,
    required bool isSubItem,
    required String? parentIconUrl,
    bool showDivider = false,
  }) {
    final cs = Theme.of(context).colorScheme;
    final selected = currentSource?.id == sourceInfo.id;
    final iconUrlToUse = sourceInfo.iconUrl?.isNotEmpty == true
        ? sourceInfo.iconUrl
        : parentIconUrl;

    return SelectionCardTile(
      isSubItem: isSubItem,
      isSelected: selected,
      showDivider: showDivider,
      leading: _buildIcon(cs, iconUrlToUse, size: isSubItem ? 20 : 24),
      title: isSubItem ? sourceInfo.displayLang : sourceInfo.name,
      subtitle: isSubItem ? null : sourceInfo.displayLang,
      trailing: _buildSettingsButton(context, ref, sourceInfo),
      onTap: () => onSourceSelected(context, sourceInfo),
    );
  }
}

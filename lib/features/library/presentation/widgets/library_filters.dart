import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/library/providers/library_view_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_status.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';

class LibraryFiltersWidget extends ConsumerWidget {
  final bool isSidebar;

  const LibraryFiltersWidget({super.key, this.isSidebar = false});

  IconData _statusIcon(TrackedStatus status, bool selected) => switch (status) {
    TrackedStatus.watching =>
      selected ? Icons.play_circle_rounded : Icons.play_circle_outline_rounded,
    TrackedStatus.planning =>
      selected ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
    TrackedStatus.completed =>
      selected
          ? Icons.check_circle_rounded
          : Icons.check_circle_outline_rounded,
    TrackedStatus.paused =>
      selected
          ? Icons.pause_circle_rounded
          : Icons.pause_circle_outline_rounded,
    TrackedStatus.dropped =>
      selected ? Icons.cancel_rounded : Icons.cancel_outlined,
    TrackedStatus.unknown => Icons.help_outline_rounded,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewState = ref.watch(libraryViewStateProvider);
    final statuses = TrackedStatus.values
        .where((s) => s != TrackedStatus.unknown)
        .toList();

    if (isSidebar) {
      final theme = Theme.of(context);
      final cs = theme.colorScheme;
      final activeCount = ref.watch(
        filteredLibraryProvider.select((v) => v.value?.length),
      );

      return Padding(
        padding: const EdgeInsetsDirectional.only(
          start: AppPageInsets.horizontal,
          top: AppPageInsets.top,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'COLLECTIONS',
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.9,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                  bottom: AppPageInsets.bottomOf(context),
                ),
                physics: const BouncingScrollPhysics(),
                child: AppCardGroup(
                  padding: EdgeInsets.zero,
                  children: [
                    for (final status in statuses)
                      AppCardSurface(
                        selected: viewState.status == status,
                        selectedColor: cs.primaryContainer.withValues(
                          alpha: 0.78,
                        ),
                        enableHaptics: true,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        onTap: () {
                          if (viewState.status != status) {
                            ref
                                .read(libraryViewStateProvider.notifier)
                                .setStatus(status);
                          }
                        },
                        child: Row(
                          children: [
                            Icon(
                              _statusIcon(status, viewState.status == status),
                              size: 18,
                              color: viewState.status == status
                                  ? cs.onPrimaryContainer
                                  : cs.onSurfaceVariant,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                status.getLocalizedLabelForMedia(
                                  context,
                                  viewState.mediaType,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: viewState.status == status
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: viewState.status == status
                                      ? cs.onPrimaryContainer
                                      : cs.onSurface,
                                ),
                              ),
                            ),
                            if (viewState.status == status &&
                                activeCount != null)
                              Text(
                                '$activeCount',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                  color: cs.onPrimaryContainer,
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: AppPageInsets.sides.copyWith(top: 4, bottom: 4),
        physics: const BouncingScrollPhysics(),
        itemCount: statuses.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final status = statuses[index];
          final isActive = viewState.status == status;
          final label = status.getLocalizedLabelForMedia(
            context,
            viewState.mediaType,
          );

          return Center(
            child: AppChip(
              label: label,
              selected: isActive,
              showCheckmark: false,
              showBorder: false,
              onSelected: (_) {
                if (!isActive) {
                  ref.read(libraryViewStateProvider.notifier).setStatus(status);
                }
              },
            ),
          );
        },
      ),
    );
  }
}

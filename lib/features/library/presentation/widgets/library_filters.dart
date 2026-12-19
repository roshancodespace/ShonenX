import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/library/providers/library_view_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_status.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';
import 'package:shonenx/shared/widgets/app_sidebar.dart';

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
      final activeCount = ref.watch(
        filteredLibraryProvider.select((value) => value.value?.length),
      );
      return AppSidebar(
        child: AppSidebarSection.items(
          title: 'COLLECTIONS',
          items: [
            for (final status in statuses)
              AppSidebarTile(
                title: status.getLocalizedLabelForMedia(
                  context,
                  viewState.mediaType,
                ),
                icon: _statusIcon(status, viewState.status == status),
                count: viewState.status == status ? activeCount : null,
                selected: viewState.status == status,
                onTap: () => ref
                    .read(libraryViewStateProvider.notifier)
                    .setStatus(status),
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

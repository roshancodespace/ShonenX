import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/library/providers/library_view_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_status.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';

class LibraryFiltersWidget extends ConsumerWidget {
  const LibraryFiltersWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewState = ref.watch(libraryViewStateProvider);
    final statuses = TrackedStatus.values
        .where((s) => s != TrackedStatus.unknown)
        .toList();

    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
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

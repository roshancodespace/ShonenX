import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/discovery/providers/discovery_prefs_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/remote_tracker.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';
import 'package:shonenx/shared/widgets/selection_card_group.dart';

class DiscoveryTrackerTab extends ConsumerWidget {
  const DiscoveryTrackerTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;

    final targetId = ref.watch(
      discoveryPrefsProvider.select((prefs) => prefs.metadataTrackerId),
    );

    final primaryTracker = ref.watch(primaryTrackerProvider);
    final isLocalPrimary = primaryTracker.type == TrackerType.local;
    final autoTrackerType = isLocalPrimary
        ? TrackerType.anilist
        : primaryTracker.type;
    final trackers = ref
        .watch(availableTrackersProvider)
        .whereType<RemoteTracker>()
        .toList();

    return SelectionCardGroup(
      title: 'METADATA TRACKER',
      subtitle:
          'Select the source for trending feeds, search results, and metadata.',
      children: [
        SelectionCardTile(
          isSelected: targetId == null,
          title: 'Auto (${autoTrackerType.displayName})',
          subtitle: isLocalPrimary
              ? 'Local tracker defaults to ${autoTrackerType.displayName} for metadata'
              : 'Matches your primary tracker',
          leading: Icon(
            Icons.sync_rounded,
            size: 24,
            color: targetId == null ? cs.primary : cs.onSurfaceVariant,
          ),
          showDivider: trackers.isNotEmpty,
          onTap: () => ref
              .read(discoveryPrefsProvider.notifier)
              .setMetadataTrackerId(null),
        ),
        ...trackers.asMap().entries.map((entry) {
          final idx = entry.key;
          final tracker = entry.value;
          final isLast = idx == trackers.length - 1;
          final isSelected = tracker.type.id == targetId;

          return SelectionCardTile(
            isSelected: isSelected,
            title: tracker.type.displayName,
            subtitle: 'Use specific tracker metadata',
            leading: tracker.type.getIconWidget(
              size: 24,
              color: isSelected
                  ? cs.primary
                  : cs.onSurfaceVariant.withValues(alpha: 0.7),
            ),
            showDivider: !isLast,
            onTap: () => ref
                .read(discoveryPrefsProvider.notifier)
                .setMetadataTrackerId(tracker.type.id),
          );
        }),
      ],
    );
  }
}

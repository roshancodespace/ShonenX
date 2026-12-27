import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/remote_tracker.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/providers/cinemeta_source.dart';
import 'package:shonenx/source_engine/utils/media_type_extensions.dart';

typedef DetailsArgs = ({MediaRef? origin, MediaType type});

final originTrackerProvider = Provider.autoDispose
    .family<RemoteTracker?, MediaRef?>((ref, origin) {
      if (origin == null || origin.origin != MediaOrigin.tracker) return null;
      final type = TrackerType.tryFromId(origin.provider);
      if (type == null || type == TrackerType.local) return null;
      final tracker = type.getTracker(ref);
      return tracker is RemoteTracker ? tracker : null;
    });

final detailsProvider = FutureProvider.autoDispose
    .family<UnifiedMedia?, DetailsArgs>(retry: (_, _) => null, (
      ref,
      args,
    ) async {
      final origin = args.origin;
      if (origin == null || origin.id.isEmpty) return null;

      if (origin.origin == MediaOrigin.tracker) {
        final tracker = ref.watch(originTrackerProvider(origin));
        if (tracker == null) return null;
        return tracker.getDetails(origin.id, args.type);
      }

      if (origin.provider == cinemetaId && origin.engineId == 'stremio') {
        final source = cinemetaSources
            .where((s) => s.supportsType(args.type))
            .firstOrNull;
        if (source == null) return null;
        await ref.watch(shonenXExtensionServiceProvider.future);
        if (!ref.mounted) return null;
        return ref.read(animeSourceProvider(source)).getDetails(
          origin.id,
          args.type,
        );
      }

      final sources = await ref.watch(
        args.type.availableSourcesProvider.future,
      );
      if (!ref.mounted) return null;
      final matches = sources.where(
        (s) =>
            s.id == origin.provider &&
            (origin.engineId == null || s.engineId == origin.engineId),
      );
      if (matches.length != 1) return null;
      final info = matches.single;
      final source = args.type.usesAnimeSources
          ? ref.read(animeSourceProvider(info))
          : ref.read(readingSourceProvider(info));
      return source.getDetails(origin.id, args.type);
    }, name: 'detailsProvider');

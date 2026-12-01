import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_profile.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/presentation/widgets/profile/tracker_profile_capabilities.dart';
import 'package:shonenx/features/tracking/presentation/widgets/tracker_bio_renderer.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';
import 'package:shonenx/shared/widgets/tracker_avatar.dart';

class TrackerBannerImage extends StatelessWidget {
  final String? url;

  const TrackerBannerImage({super.key, this.url});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final cleanUrl = url?.trim();
    if (cleanUrl == null || cleanUrl.isEmpty) {
      return Container(color: cs.surfaceContainerHighest);
    }

    if (cleanUrl.startsWith('http://') || cleanUrl.startsWith('https://')) {
      return SmartImage(
        imageUrl: cleanUrl,
        fit: BoxFit.cover,
        errorWidget: (_, __, ___) =>
            Container(color: cs.surfaceContainerHighest),
      );
    }

    try {
      final file = File(cleanUrl);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              Container(color: cs.surfaceContainerHighest),
        );
      }
    } catch (_) {}

    return Container(color: cs.surfaceContainerHighest);
  }
}

class TrackerProfileHeader extends StatelessWidget {
  final TrackerType trackerType;
  final TrackerProfile? profile;
  final bool isPrimary;
  final bool isRemote;
  final VoidCallback? onOpenWeb;

  const TrackerProfileHeader({
    super.key,
    required this.trackerType,
    required this.profile,
    required this.isPrimary,
    required this.isRemote,
    this.onOpenWeb,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final name =
        profile?.username ?? (isRemote ? trackerType.displayName : 'Guest');
    final rank = profile?.episodesWatched != null
        ? TrackerProfileCapabilities.rankForEpisodes(profile!.episodesWatched!)
        : null;

    final metaParts = [
      trackerType.displayName,
      if (isPrimary) 'Primary',
      if (rank != null) rank,
    ];

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 4),
            SizedBox(
              height: 112,
              width: double.infinity,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(GlobalUI.uiRoundness),
                child: TrackerBannerImage(url: profile?.bannerUrl),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 50),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          name,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (profile?.profileUrl != null && onOpenWeb != null) ...[
                        const SizedBox(width: 4),
                        AppIconButton(
                          icon: Icon(
                            Icons.open_in_new_rounded,
                            size: 17,
                            color: cs.primary,
                          ),
                          tooltip: 'Open on ${trackerType.displayName}',
                          onPressed: onOpenWeb,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      trackerType.getIconWidget(
                        size: 13,
                        color: cs.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          metaParts.join(' · '),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  if (profile?.bio != null &&
                      profile!.bio!.trim().isNotEmpty) ...[
                    const SizedBox(height: 12),
                    TrackerBioRenderer(bio: profile!.bio!),
                  ],
                ],
              ),
            ),
          ],
        ),
        Positioned(
          top: 112 + 4 - 42,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: cs.surfaceContainer, width: 4),
            ),
            child: ClipOval(
              child: TrackerAvatarWidget(
                imageUrl: profile?.avatarUrl,
                size: 84,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_profile.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/presentation/widgets/profile/tracker_profile_capabilities.dart';
import 'package:shonenx/features/tracking/presentation/widgets/tracker_bio_renderer.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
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
  final String? primaryActionLabel;
  final IconData? primaryActionIcon;
  final VoidCallback? onPrimaryAction;

  const TrackerProfileHeader({
    super.key,
    required this.trackerType,
    required this.profile,
    required this.isPrimary,
    required this.isRemote,
    this.onOpenWeb,
    this.primaryActionLabel,
    this.primaryActionIcon,
    this.onPrimaryAction,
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

    final bannerUrl = profile?.bannerUrl?.trim();
    final avatarUrl = profile?.avatarUrl?.trim();
    final hasBanner = bannerUrl != null && bannerUrl.isNotEmpty;
    final hasAvatar = avatarUrl != null && avatarUrl.isNotEmpty;
    final heroImage = hasBanner ? bannerUrl : (hasAvatar ? avatarUrl : null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(
            GlobalUI.uiRoundness.clamp(16.0, 26.0),
          ),
          child: SizedBox(
            height: 210,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (heroImage != null)
                  TrackerBannerImage(url: heroImage)
                else
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          cs.primaryContainer.withValues(alpha: 0.75),
                          cs.surfaceContainerHighest,
                        ],
                      ),
                    ),
                  ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.18),
                        Colors.black.withValues(alpha: 0.28),
                        Colors.black.withValues(alpha: 0.82),
                      ],
                      stops: const [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (onOpenWeb != null ||
                          (primaryActionLabel != null &&
                              onPrimaryAction != null))
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (primaryActionLabel != null &&
                                onPrimaryAction != null)
                              AppButton(
                                label: primaryActionLabel!,
                                icon: primaryActionIcon,
                                variant: AppButtonVariant.tonal,
                                size: AppButtonSize.small,
                                onPressed: onPrimaryAction,
                              ),
                            if (primaryActionLabel != null &&
                                onPrimaryAction != null &&
                                onOpenWeb != null)
                              const SizedBox(width: 6),
                            if (onOpenWeb != null)
                              AppIconButton(
                                backgroundColor: Colors.black.withValues(
                                  alpha: 0.42,
                                ),
                                foregroundColor: Colors.white,
                                size: 34,
                                radius: 999,
                                icon: const Icon(
                                  Icons.open_in_new_rounded,
                                  size: 16,
                                ),
                                tooltip: 'Open on ${trackerType.displayName}',
                                onPressed: onOpenWeb,
                              ),
                          ],
                        ),
                      const Spacer(),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.85),
                                width: 2,
                              ),
                            ),
                            child: ClipOval(
                              child: TrackerAvatarWidget(
                                imageUrl: profile?.avatarUrl,
                                size: 52,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        name,
                                        style: theme.textTheme.titleLarge
                                            ?.copyWith(
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: -0.3,
                                              color: Colors.white,
                                            ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (isPrimary) ...[
                                      const SizedBox(width: 6),
                                      Icon(
                                        Icons.verified_rounded,
                                        size: 16,
                                        color: cs.primaryFixed,
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Row(
                                  children: [
                                    trackerType.getIconWidget(
                                      size: 13,
                                      color: Colors.white.withValues(
                                        alpha: 0.88,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        metaParts.join(' · '),
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: Colors.white.withValues(
                                                alpha: 0.85,
                                              ),
                                              fontWeight: FontWeight.w600,
                                            ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (profile?.bio?.trim().isNotEmpty == true) ...[
          const SizedBox(height: 16),
          Text(
            'ABOUT',
            style: theme.textTheme.labelSmall?.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          TrackerBioRenderer(bio: profile!.bio!),
        ],
      ],
    );
  }
}

import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/presentation/widgets/profile/tracker_profile_capabilities.dart';
import 'package:shonenx/features/tracking/presentation/widgets/profile/tracker_profile_header.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_dropdown.dart';
import 'package:shonenx/shared/widgets/app_text_field.dart';
import 'package:shonenx/shared/widgets/tracker_avatar.dart';

class TrackerProfileEditForm extends StatelessWidget {
  final TrackerType trackerType;
  final TextEditingController nameController;
  final TextEditingController bioController;
  final String? avatarPath;
  final String? bannerPath;
  final VoidCallback onPickAvatarFile;
  final VoidCallback onPasteAvatarUrl;
  final VoidCallback onRemoveAvatar;
  final VoidCallback onPickBannerFile;
  final VoidCallback onPasteBannerUrl;
  final VoidCallback onRemoveBanner;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  const TrackerProfileEditForm({
    super.key,
    required this.trackerType,
    required this.nameController,
    required this.bioController,
    required this.avatarPath,
    required this.bannerPath,
    required this.onPickAvatarFile,
    required this.onPasteAvatarUrl,
    required this.onRemoveAvatar,
    required this.onPickBannerFile,
    required this.onPasteBannerUrl,
    required this.onRemoveBanner,
    required this.onCancel,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final caps = TrackerProfileCapabilities.forType(trackerType);
    final hasBanner = bannerPath?.trim().isNotEmpty == true;
    final wide = MediaQuery.sizeOf(context).width >= 840;

    final heroPreview = ClipRRect(
      borderRadius: BorderRadius.circular(
        GlobalUI.uiRoundness.clamp(16.0, 26.0),
      ),
      child: SizedBox(
        height: 200,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (hasBanner)
              TrackerBannerImage(url: bannerPath)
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
                    Colors.black.withValues(alpha: 0.14),
                    Colors.black.withValues(alpha: 0.28),
                    Colors.black.withValues(alpha: 0.8),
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
                  Align(
                    alignment: Alignment.topRight,
                    child: _ImageMenuTrigger(
                      label: 'Banner',
                      hasImage: hasBanner,
                      onPickFile: onPickBannerFile,
                      onPasteUrl: onPasteBannerUrl,
                      onRemove: onRemoveBanner,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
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
                                imageUrl: avatarPath,
                                size: 64,
                              ),
                            ),
                          ),
                          Positioned(
                            right: -4,
                            bottom: -4,
                            child: _ImageMenuTrigger(
                              hasImage: avatarPath != null,
                              onPickFile: onPickAvatarFile,
                              onPasteUrl: onPasteAvatarUrl,
                              onRemove: onRemoveAvatar,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: ListenableBuilder(
                          listenable: nameController,
                          builder: (_, _) {
                            final text = nameController.text.trim();
                            final display = text.isEmpty
                                ? (trackerType == TrackerType.local
                                      ? 'Guest'
                                      : trackerType.displayName)
                                : text;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  display,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.3,
                                    color: Colors.white,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  trackerType.displayName,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.82),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            );
                          },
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
    );

    final formCard = AppCardGroup(
      padding: EdgeInsets.zero,
      children: [
        AppCardSurface(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.t.tracking.profileDetails,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: nameController,
                labelText: trackerType == TrackerType.local
                    ? 'Display name'
                    : 'Override display name',
                hintText: trackerType == TrackerType.local
                    ? 'Guest'
                    : trackerType.displayName,
                prefixIcon: const Icon(Icons.person_outline_rounded),
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: bioController,
                minLines: 3,
                maxLines: 5,
                labelText: caps.supportsRemoteBioSync
                    ? 'About / Bio (Syncs with ${trackerType.displayName})'
                    : 'About / Bio',
                hintText: caps.bioHint,
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AppButton(
                    label: context.t.common.cancel,
                    variant: AppButtonVariant.text,
                    onPressed: onCancel,
                  ),
                  const SizedBox(width: 8),
                  AppButton(
                    label: context.t.tracking.saveChanges,
                    icon: Icons.check_rounded,
                    variant: AppButtonVariant.primary,
                    onPressed: onSave,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );

    if (wide) {
      return Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 340, child: heroPreview),
            const SizedBox(width: 28),
            Expanded(child: formCard),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [heroPreview, const SizedBox(height: 14), formCard],
      ),
    );
  }
}

class _ImageMenuTrigger extends StatelessWidget {
  final String? label;
  final bool hasImage;
  final VoidCallback onPickFile;
  final VoidCallback onPasteUrl;
  final VoidCallback onRemove;

  const _ImageMenuTrigger({
    this.label,
    required this.hasImage,
    required this.onPickFile,
    required this.onPasteUrl,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AppDropdown<int>(
      value: null,
      isExpanded: false,
      customTrigger: Container(
        padding: label != null
            ? const EdgeInsets.symmetric(horizontal: 10, vertical: 6)
            : const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: cs.primaryContainer,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.edit_rounded, size: 14, color: cs.onPrimaryContainer),
            if (label != null) ...[
              const SizedBox(width: 5),
              Text(
                label!,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: cs.onPrimaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
      onChanged: (val) {
        if (val == 0) onPickFile();
        if (val == 1) onPasteUrl();
        if (val == 2) onRemove();
      },
      items: [
        DropdownMenuItem(
          value: 0,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.photo_library_outlined, size: 18),
              SizedBox(width: 10),
              Text(context.t.tracking.pickImageFile),
            ],
          ),
        ),
        DropdownMenuItem(
          value: 1,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.link_rounded, size: 18),
              SizedBox(width: 10),
              Text(context.t.tracking.pasteImageUrl),
            ],
          ),
        ),
        if (hasImage)
          DropdownMenuItem(
            value: 2,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.delete_outline_rounded, size: 18),
                SizedBox(width: 10),
                Text(context.t.tracking.removeImage),
              ],
            ),
          ),
      ],
    );
  }
}

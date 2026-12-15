import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/presentation/widgets/profile/tracker_profile_capabilities.dart';
import 'package:shonenx/features/tracking/presentation/widgets/profile/tracker_profile_header.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_dropdown.dart';
import 'package:shonenx/shared/widgets/tracker_avatar.dart';

import 'package:shonenx/shared/widgets/app_text_field.dart';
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
    final cs = Theme.of(context).colorScheme;
    final caps = TrackerProfileCapabilities.forType(trackerType);

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 6),
            SizedBox(
              height: 112,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(GlobalUI.uiRoundness),
                    child: TrackerBannerImage(url: bannerPath),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: _ImageMenuTrigger(
                      hasImage: bannerPath != null,
                      onPickFile: onPickBannerFile,
                      onPasteUrl: onPasteBannerUrl,
                      onRemove: onRemoveBanner,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 56),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: 'Override Display Name',
                      hintText: trackerType == TrackerType.local
                          ? 'Guest'
                          : trackerType.displayName,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      prefixIcon: const Icon(Icons.person_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: bioController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: caps.supportsRemoteBioSync
                          ? 'About / Bio (Syncs with ${trackerType.displayName})'
                          : 'About / Bio (Local Override)',
                      hintText: caps.bioHint,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      prefixIcon: const Icon(Icons.info_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: 'Cancel',
                          variant: AppButtonVariant.text,
                          isExpanded: true,
                          onPressed: onCancel,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppButton(
                          label: 'Save',
                          icon: Icons.check_rounded,
                          variant: AppButtonVariant.primary,
                          isExpanded: true,
                          onPressed: onSave,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        Positioned(
          top: 112 + 6 - 42,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: cs.surfaceContainer, width: 4),
                ),
                child: ClipOval(
                  child: TrackerAvatarWidget(imageUrl: avatarPath, size: 84),
                ),
              ),
              Positioned(
                right: -2,
                bottom: -2,
                child: _ImageMenuTrigger(
                  hasImage: avatarPath != null,
                  onPickFile: onPickAvatarFile,
                  onPasteUrl: onPasteAvatarUrl,
                  onRemove: onRemoveAvatar,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ImageMenuTrigger extends StatelessWidget {
  final bool hasImage;
  final VoidCallback onPickFile;
  final VoidCallback onPasteUrl;
  final VoidCallback onRemove;

  const _ImageMenuTrigger({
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
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: cs.primaryContainer,
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.edit_rounded, size: 15, color: cs.onPrimaryContainer),
      ),
      onChanged: (val) {
        if (val == 0) onPickFile();
        if (val == 1) onPasteUrl();
        if (val == 2) onRemove();
      },
      items: [
        const DropdownMenuItem(
          value: 0,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.photo_library_outlined, size: 18),
              SizedBox(width: 10),
              Text('Pick Image File'),
            ],
          ),
        ),
        const DropdownMenuItem(
          value: 1,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.link_rounded, size: 18),
              SizedBox(width: 10),
              Text('Paste Image URL'),
            ],
          ),
        ),
        if (hasImage)
          const DropdownMenuItem(
            value: 2,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.delete_outline_rounded, size: 18),
                SizedBox(width: 10),
                Text('Remove Image'),
              ],
            ),
          ),
      ],
    );
  }
}

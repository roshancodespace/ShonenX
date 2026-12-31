import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/core/router/app_router.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/providers/cinemeta_source.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

SourceInfo? extensionDiscoveryTarget(
  fw.ExtensionSource source,
  Set<MediaType> enabledTypes,
) {
  final caps = source.capabilities;
  if (!source.isEnabled || caps.configurationRequired) return null;
  final types = switch (source.mediaType) {
    fw.MediaType.anime => [MediaType.ANIME],
    fw.MediaType.manga => [MediaType.MANGA],
    fw.MediaType.novel => [MediaType.NOVEL],
    fw.MediaType.video => [MediaType.MOVIE, MediaType.TV, MediaType.ANIME],
  };

  for (final type in types.where(enabledTypes.contains)) {
    final protocolType = type == MediaType.TV ? 'series' : type.id;
    if ((caps.catalog && caps.supportsTypeFor('catalog', protocolType)) ||
        (caps.supportsSearchFor(protocolType) &&
            caps.supportsTypeFor('catalog', protocolType))) {
      return SourceInfo.fromExtension(source, type);
    }
  }

  if (caps.streams &&
      caps.directById &&
      source.mediaType == fw.MediaType.video) {
    for (final info in cinemetaSources) {
      final protocolType = info.mediaType == MediaType.TV ? 'series' : 'movie';
      if (enabledTypes.contains(info.mediaType) &&
          caps.supportsTypeFor('stream', protocolType)) {
        return info;
      }
    }
  }
  return null;
}

void showExtensionInstalled(
  BuildContext context,
  fw.ExtensionSource source,
  Set<MediaType> enabledTypes,
) {
  final target = extensionDiscoveryTarget(source, enabledTypes);
  AppSnackbar.show(
    context,
    message: target?.id == cinemetaId
        ? '${source.name} installed. Browse with Cinemeta.'
        : '${source.name} installed',
    type: AppSnackbarType.success,
    duration: target == null
        ? const Duration(seconds: 3)
        : const Duration(seconds: 8),
    actionLabel: target == null ? null : context.t.nav.discover,
    onAction: target == null
        ? null
        : () {
            final navigationContext =
                rootNavigatorKey.currentContext ?? context;
            if (!navigationContext.mounted) return;
            navigationContext.pushDiscover(
              source: target.key,
              type: target.mediaType,
              title: target.name,
            );
          },
  );
}

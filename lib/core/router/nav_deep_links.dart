import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:app_links/app_links.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_single_instance/flutter_single_instance.dart';
import 'package:go_router/go_router.dart';
import 'package:shonenx/app_init.dart';
import 'package:shonenx/core/router/app_launch_uri.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/preset_provider.dart';

mixin NavDeepLinkHandling<T extends StatefulWidget> on State<T> {
  late final AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;
  final _themeFilesInFlight = <Uri>{};

  void initNavDeepLinks() {
    _appLinks = AppLinks();
    _linkSubscription = _appLinks.uriLinkStream.listen((uri) {
      handleDeepLink(uri);
    });
    _appLinks.getInitialLink().then((uri) {
      if (uri != null) handleDeepLink(uri);
    });

    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      FlutterSingleInstance.onFocus = (metadata) {
        final args = metadata['args'];
        if (!mounted || args is! List) return;
        final uri = findAppLaunchUri(
          args.whereType<String>(),
          windows: Platform.isWindows,
        );
        if (uri != null) handleDeepLink(uri);
      };
    }
  }

  @protected
  void handleDeepLink(Uri uri) {
    if (!mounted) return;
    final scheme = uri.scheme.toLowerCase();
    final host = uri.host.toLowerCase();

    if (isThemeFileUri(uri)) {
      unawaited(_handleThemeFileUri(uri));
      return;
    }
    if (uri.isScheme('file')) return;

    if (host == 'anilist.co' ||
        host == 'myanimelist.net' ||
        host == 'kitsu.io' ||
        host == 'kitsu.app') {
      final pathSegments = uri.pathSegments;
      if (pathSegments.length >= 2) {
        final mediaTypeStr = pathSegments[0].toLowerCase();
        final id = pathSegments[1];
        MediaType? mediaType;
        if (mediaTypeStr == 'anime') mediaType = MediaType.ANIME;
        if (mediaTypeStr == 'manga') mediaType = MediaType.MANGA;

        if (mediaType != null) {
          String providerId = 'anilist';
          if (host == 'myanimelist.net') providerId = 'myanimelist';
          if (host == 'kitsu.io' || host == 'kitsu.app') providerId = 'kitsu';

          final media = UnifiedMedia(
            id: id,
            title: MediaTitle(english: 'Loading...'),
            type: mediaType,
            providerId: providerId,
          );

          context.pushDetails(mediaType: mediaType, media: media);
          return;
        }
      }
    }

    if ((scheme == 'aniyomi' ||
            scheme == 'tachiyomi' ||
            scheme == 'mihon' ||
            scheme == 'mangayomi' ||
            scheme.contains('cloudstream') ||
            scheme == 'kotatsu' ||
            scheme == 'sora' ||
            scheme == 'shonenx') &&
        (host == 'add-repo' ||
            host == 'add-repository' ||
            host == 'extension-store' ||
            scheme == 'cloudstreamrepo' ||
            uri.queryParameters.containsKey('url'))) {
      String? url = uri.queryParameters['url'];
      String? managerId;
      String? type;

      if (scheme == 'aniyomi') {
        managerId = 'aniyomi';
        type = 'anime';
      } else if (scheme == 'tachiyomi' || scheme == 'mihon') {
        managerId = 'aniyomi';
        type = 'manga';
      } else if (scheme.contains('cloudstream')) {
        managerId = 'cloudstream';
        if (url == null &&
            host.isNotEmpty &&
            host != 'add-repo' &&
            host != 'add-repository') {
          url = uri.toString().replaceFirst(
            RegExp(
              r'^cloudstreamrepo://|^cloudstream://',
              caseSensitive: false,
            ),
            '',
          );
          if (!url.startsWith('http://') && !url.startsWith('https://')) {
            url = 'https://$url';
          }
        }
      } else if (scheme == 'kotatsu') {
        managerId = 'kotatsu';
        type = 'manga';
      } else if (scheme == 'sora') {
        managerId = 'sora';
      } else if (scheme == 'shonenx' && host == 'add-repo') {
        managerId = uri.queryParameters['manager'] ?? 'aniyomi';
        type = uri.queryParameters['type'];
      }

      final targetUri = Uri(
        path: '/settings/extensions',
        queryParameters: {
          if (url != null && url.isNotEmpty && url != '()') 'autoAddUrl': url,
          if (managerId != null) 'autoAddManager': managerId,
          if (type != null) 'autoAddType': type,
        },
      );
      final target = targetUri.toString();

      _openExtensionsDeepLink(target, url);
    }
  }

  void _openExtensionsDeepLink(String target, String? url) {
    try {
      final router = GoRouter.of(context);
      final currentUri = router.routerDelegate.currentConfiguration.uri;
      final currentPath = currentUri.path;

      if (currentPath == '/settings/extensions') {
        if (currentUri.queryParameters['autoAddUrl'] == url) {
          return;
        }
        Navigator.of(context, rootNavigator: true).popUntil(
          (route) => route is PageRoute,
        );
        router.pushReplacement(target);
        return;
      }

      if (currentPath.startsWith('/settings')) {
        if (currentPath != '/settings') {
          router.pushReplacement(target);
        } else {
          router.push(target);
        }
        return;
      }
    } catch (_) {}

    context.pushSettings();
    context.pushPendingLink(target);
  }

  void checkPendingDeepLink() {
    final themeUri = AppInit.pendingThemeFileUri;
    if (themeUri != null) {
      AppInit.pendingThemeFileUri = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) handleDeepLink(themeUri);
      });
      WidgetsBinding.instance.ensureVisualUpdate();
    }

    final pendingLink = AppInit.pendingDeepLink;
    if (pendingLink != null) {
      AppInit.pendingDeepLink = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          final parsed = Uri.tryParse(pendingLink);
          _openExtensionsDeepLink(
            pendingLink,
            parsed?.queryParameters['autoAddUrl'],
          );
        }
      });
    }
  }

  Future<void> _handleThemeFileUri(Uri uri) async {
    if (!_themeFilesInFlight.add(uri)) return;
    try {
      Uint8List? bytes;
      if (uri.scheme.toLowerCase() == 'content') {
        const channel = MethodChannel(
          'com.roshancodespace.shonenx/content_uri',
        );
        bytes = await channel.invokeMethod<Uint8List>('readBytes', {
          'uri': uri.toString(),
        });
      } else {
        final file = File(uri.toFilePath());
        if (await file.exists()) {
          bytes = await file.readAsBytes();
        }
      }

      if (bytes == null || bytes.isEmpty || !mounted) return;
      final notifier = ProviderScope.containerOf(
        context,
        listen: false,
      ).read(presetProvider.notifier);

      final preset =
          bytes.length >= 4 &&
              bytes[0] == 0x53 &&
              bytes[1] == 0x58 &&
              bytes[2] == 0x54 &&
              bytes[3] == 0x48
          ? await notifier.importPresetFromBytes(bytes)
          : await notifier.importPresetFromJson(utf8.decode(bytes));

      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text('Imported & applied "${preset.name}"'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(
          content: Text('Could not open ShonenX theme file'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      _themeFilesInFlight.remove(uri);
    }
  }

  void disposeNavDeepLinks() {
    _linkSubscription?.cancel();
  }
}

import 'package:share_plus/share_plus.dart';
import 'package:shonenx/shared/models/unified_media.dart';

String? buildMediaShareUrl(UnifiedMedia media, {MediaType? mediaType}) {
  final origin = media.detailsRef;
  final type = (mediaType ?? media.type) == MediaType.ANIME ? 'anime' : 'manga';
  if (origin?.origin == MediaOrigin.tracker) {
    final id = origin!.id;
    switch (origin.provider) {
      case 'anilist':
        return 'https://anilist.co/$type/$id';
      case 'myanimelist':
        return 'https://myanimelist.net/$type/$id';
      case 'kitsu':
        return 'https://kitsu.io/$type/$id';
    }
  }
  final url = Uri.tryParse(media.url ?? '');
  return url != null && (url.scheme == 'https' || url.scheme == 'http')
      ? url.toString()
      : null;
}

Future<void> shareMedia(UnifiedMedia media, {MediaType? mediaType}) {
  final url = buildMediaShareUrl(media, mediaType: mediaType);
  return SharePlus.instance.share(
    url == null
        ? ShareParams(text: media.title.getPreferedTitle)
        : ShareParams(uri: Uri.parse(url)),
  );
}

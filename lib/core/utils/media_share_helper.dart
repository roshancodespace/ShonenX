import 'package:share_plus/share_plus.dart';
import 'package:shonenx/shared/models/unified_media.dart';

String buildMediaShareUrl(UnifiedMedia media, {MediaType? mediaType}) {
  final providerId = media.providerId ?? 'anilist';
  final id = media.id;
  final type = (mediaType ?? media.type) == MediaType.ANIME ? 'anime' : 'manga';

  if (providerId == 'myanimelist' || providerId == 'mal') {
    return 'https://myanimelist.net/$type/$id';
  }
  if (providerId == 'kitsu') {
    return 'https://kitsu.io/$type/$id';
  }
  return 'https://anilist.co/$type/$id';
}

Future<void> shareMedia(UnifiedMedia media, {MediaType? mediaType}) {
  final url = buildMediaShareUrl(media, mediaType: mediaType);
  return SharePlus.instance.share(ShareParams(uri: Uri.parse(url)));
}

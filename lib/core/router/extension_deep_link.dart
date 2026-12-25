const List<String> extensionDeepLinkSchemes = [
  'shonenx',
  'aniyomi',
  'tachiyomi',
  'mihon',
  'mangayomi',
  'kotatsu',
  'sora',
  'cloudstream',
  'cloudstreamrepo',
  'lnreader',
  'stremio',
  'nuvio',
];

const Set<String> _repoHosts = {
  'add-repo',
  'add-repository',
  'extension-store',
  'install',
};

const Set<String> _directUrlSchemes = {
  'cloudstreamrepo',
  'stremio',
  'nuvio',
  'lnreader',
};

String? _extractDirectHttpUrl(Uri uri, String scheme, String host) {
  final stripped = uri.toString().replaceFirst(
    RegExp('^${RegExp.escape(scheme)}://', caseSensitive: false),
    '',
  );
  if (stripped.isEmpty || host.isEmpty || _repoHosts.contains(host)) {
    return null;
  }
  if (stripped.startsWith('http://') || stripped.startsWith('https://')) {
    return stripped;
  }
  return 'https://$stripped';
}

String? parseExtensionDeepLink(Uri uri) {
  final scheme = uri.scheme.toLowerCase();
  final host = uri.host.toLowerCase();

  if (scheme == 'shonenx' && host == 'callback') return null;

  final isKnownScheme =
      extensionDeepLinkSchemes.contains(scheme) ||
      scheme.contains('cloudstream');
  final isRepoAction =
      _repoHosts.contains(host) ||
      _directUrlSchemes.contains(scheme) ||
      uri.queryParameters.containsKey('url') ||
      uri.path.contains('add-repo');

  if (!(isKnownScheme && isRepoAction) && !uri.path.contains('add-repo')) {
    return null;
  }

  String? url = uri.queryParameters['url'];
  String? managerId;
  String? type;

  if (scheme == 'aniyomi') {
    managerId = 'aniyomi';
    type = 'anime';
  } else if (scheme == 'tachiyomi' || scheme == 'mihon') {
    managerId = 'aniyomi';
    type = 'manga';
  } else if (scheme == 'mangayomi') {
    managerId = 'mangayomi';
  } else if (scheme.contains('cloudstream')) {
    managerId = 'cloudstream';
    type = 'video';
    url ??= _extractDirectHttpUrl(uri, scheme, host);
  } else if (scheme == 'kotatsu') {
    managerId = 'kotatsu';
    type = 'manga';
  } else if (scheme == 'sora') {
    managerId = 'sora';
    type = 'video';
  } else if (scheme == 'lnreader') {
    managerId = 'lnreader';
    type = 'novel';
    url ??= _extractDirectHttpUrl(uri, scheme, host);
  } else if (scheme == 'stremio') {
    managerId = 'stremio';
    type = 'video';
    url ??= _extractDirectHttpUrl(uri, scheme, host);
  } else if (scheme == 'nuvio') {
    managerId = 'nuvio';
    type = 'video';
    url ??= _extractDirectHttpUrl(uri, scheme, host);
  } else if (scheme == 'shonenx') {
    managerId = uri.queryParameters['manager'] ?? 'aniyomi';
    type = uri.queryParameters['type'];
  }

  if (url == '()') url = null;
  final target = Uri(
    path: '/settings/extensions',
    queryParameters: {
      if (url != null && url.isNotEmpty) 'autoAddUrl': url,
      if (managerId != null && managerId.isNotEmpty) 'autoAddManager': managerId,
      if (type != null && type.isNotEmpty) 'autoAddType': type,
    },
  );
  return target.toString();
}

import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/extensions/providers/extension_service_provider.dart';

void main() {
  group('ExtensionAdapter.normalizeRepoUrl', () {
    test('bare host or path gets https:// prepended', () {
      expect(
        ExtensionAdapter.normalizeRepoUrl('example.com/repo', 'cloudstream'),
        'https://example.com/repo',
      );
    });

    test('javascript: scheme is rejected with an empty string', () {
      expect(
        ExtensionAdapter.normalizeRepoUrl('javascript:alert(1)', 'cloudstream'),
        '',
      );
    });

    test('ftp: scheme is rejected with an empty string', () {
      expect(
        ExtensionAdapter.normalizeRepoUrl('ftp://example.com/repo', 'cloudstream'),
        '',
      );
    });

    test('file: scheme is rejected with an empty string', () {
      expect(
        ExtensionAdapter.normalizeRepoUrl('file:///tmp/repo.json', 'aniyomi'),
        '',
      );
    });

    test('cloudstreamrepo:// prefix is stripped for the cloudstream engine',
        () {
      expect(
        ExtensionAdapter.normalizeRepoUrl(
          'cloudstreamrepo://host/repo',
          'cloudstream',
        ),
        'host/repo',
      );
    });

    test('github blob URL is rewritten to raw.githubusercontent', () {
      expect(
        ExtensionAdapter.normalizeRepoUrl(
          'https://github.com/x/y/blob/main/m.json',
          'cloudstream',
        ),
        'https://raw.githubusercontent.com/x/y/main/m.json',
      );
    });
  });
}

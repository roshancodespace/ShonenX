import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/core/router/app_launch_uri.dart';

void main() {
  test('Windows drive paths and UNC shares become file URIs', () {
    for (final path in [
      r'C:\Users\A B\Café #1.SXTHEME',
      r'\\server\share\Mine.sxtheme',
    ]) {
      final uri = findAppLaunchUri([path], windows: true)!;
      expect(isThemeFileUri(uri), isTrue);
      expect(uri.toFilePath(windows: true), path);
    }
  });

  test('POSIX theme paths and encoded file URLs work', () {
    for (final path in ['/tmp/My #1 Theme.sxtheme', 'theme.sxtheme']) {
      final uri = findAppLaunchUri([path], windows: false)!;
      expect(isThemeFileUri(uri), isTrue);
      expect(uri.toFilePath(windows: false), path);
    }
    final uri = findAppLaunchUri([
      'file:///tmp/Some%20Theme.sxtheme',
    ], windows: false)!;
    expect(uri.toFilePath(windows: false), '/tmp/Some Theme.sxtheme');
  });

  test('content URIs remain importable and remote files are not local', () {
    expect(isThemeFileUri(Uri.parse('content://files/opaque-id')), isTrue);
    expect(isThemeFileUri(Uri.parse('https://example.com/file.sxtheme')), isFalse);
    expect(isThemeFileUri(Uri.file('/tmp/notes.txt')), isFalse);
  });

  test('protocol links keep their original structure', () {
    final link = Uri.parse('aniyomi://add-repo?url=https%3A%2F%2Fexample.com');
    expect(
      findAppLaunchUri(['--flag', r'C:\notes.txt', link.toString()], windows: true),
      link,
    );
    expect(findAppLaunchUri(['--flag', '/tmp/notes.txt'], windows: false), isNull);
  });
}

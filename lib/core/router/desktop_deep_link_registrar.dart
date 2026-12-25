import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:shonenx/core/router/extension_deep_link.dart';

const _linuxAppId = 'com.roshancodespace.shonenx';

Future<void> registerDesktopDeepLinks() async {
  try {
    if (Platform.isLinux) {
      await _registerLinux();
    } else if (Platform.isWindows) {
      await _registerWindows();
    }
  } catch (_) {}
}

Future<void> _registerLinux() async {
  if (Platform.environment.containsKey('FLATPAK_ID') ||
      Platform.environment.containsKey('SNAP')) {
    return;
  }
  final home = Platform.environment['HOME'];
  if (home == null || home.isEmpty) return;

  final execPath = Platform.environment['APPIMAGE'] ?? Platform.resolvedExecutable;
  if (execPath.isEmpty) return;

  final xdgDataHome =
      Platform.environment['XDG_DATA_HOME'] ?? p.join(home, '.local', 'share');
  final appsDir = Directory(p.join(xdgDataHome, 'applications'));
  final desktopFile = File(p.join(appsDir.path, '$_linuxAppId.desktop'));
  final escapedExec = execPath.replaceAll('"', r'\"');
  final mimeTypes = extensionDeepLinkSchemes
      .map((s) => 'x-scheme-handler/$s')
      .join(';');

  final content = '''[Desktop Entry]
Version=1.0
Name=ShonenX
Exec="$escapedExec" %U
Icon=shonenx
Type=Application
Terminal=false
Categories=AudioVideo;Video;
StartupWMClass=$_linuxAppId
MimeType=$mimeTypes;
''';

  if (await desktopFile.exists()) {
    final existing = await desktopFile.readAsString();
    if (existing == content) return;
  }

  await appsDir.create(recursive: true);
  await desktopFile.writeAsString(content);

  try {
    await Process.run('update-desktop-database', [appsDir.path]);
  } catch (_) {}

  for (final scheme in extensionDeepLinkSchemes) {
    try {
      await Process.run('xdg-mime', [
        'default',
        '$_linuxAppId.desktop',
        'x-scheme-handler/$scheme',
      ]);
    } catch (_) {}
  }
}

Future<void> _registerWindows() async {
  final exePath = Platform.resolvedExecutable;
  if (exePath.isEmpty) return;

  final command = '"$exePath" "%1"';
  for (final scheme in extensionDeepLinkSchemes) {
    final baseKey = r'HKCU\Software\Classes\' + scheme;
    final current = await Process.run('reg', [
      'query',
      '$baseKey\\shell\\open\\command',
      '/ve',
    ]);
    if (current.exitCode == 0 && current.stdout.toString().contains(exePath)) {
      continue;
    }

    await Process.run('reg', [
      'add',
      baseKey,
      '/ve',
      '/d',
      'URL:ShonenX $scheme',
      '/f',
    ]);
    await Process.run('reg', [
      'add',
      baseKey,
      '/v',
      'URL Protocol',
      '/d',
      '',
      '/f',
    ]);
    await Process.run('reg', [
      'add',
      '$baseKey\\shell\\open\\command',
      '/ve',
      '/d',
      command,
      '/f',
    ]);
  }
}

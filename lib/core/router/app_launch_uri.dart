final _windowsDrivePath = RegExp(r'^[a-zA-Z]:[\\/]');

bool isThemeFileUri(Uri uri) =>
    uri.isScheme('content') ||
    ((uri.isScheme('file') || !uri.hasScheme) &&
        uri.path.toLowerCase().endsWith('.sxtheme'));

Uri? findAppLaunchUri(Iterable<String> arguments, {required bool windows}) {
  for (final argument in arguments) {
    if (argument.isEmpty || argument.startsWith('-')) continue;

    final uri = Uri.tryParse(argument);
    final isWindowsPath =
        windows &&
        (_windowsDrivePath.hasMatch(argument) || argument.startsWith(r'\\'));
    if (argument.toLowerCase().endsWith('.sxtheme') &&
        (isWindowsPath || uri?.hasScheme != true)) {
      try {
        return Uri.file(argument, windows: windows);
      } on ArgumentError {
        continue;
      }
    }
    if (!isWindowsPath && uri != null && uri.hasScheme) {
      if (!uri.isScheme('file') || isThemeFileUri(uri)) return uri;
    }
  }
  return null;
}

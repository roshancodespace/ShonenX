Map<String, String> parseMpvConfig(String source) {
  final options = <String, String>{};
  var inProfile = false;
  for (final raw in source.split('\n')) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    if (line.startsWith('[')) {
      inProfile = line != '[default]';
      continue;
    }
    if (inProfile) continue;
    final index = line.indexOf('=');
    var name = (index == -1 ? line : line.substring(0, index)).trim();
    var value = index == -1 ? 'yes' : line.substring(index + 1).trim();
    if (name.startsWith('--')) name = name.substring(2);
    if (!RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(name)) continue;
    if (index == -1 && name.startsWith('no-')) {
      name = name.substring(3);
      value = 'no';
    }
    if (value.length >= 2 &&
        ((value.startsWith('"') && value.endsWith('"')) ||
         (value.startsWith("'") && value.endsWith("'")))) {
      value = value.substring(1, value.length - 1);
    }
    options[name] = value;
  }
  return options;
}

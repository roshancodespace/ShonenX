import 'dart:convert';
import 'dart:io';

Map<String, Object?> translationMessages(
  Map<String, dynamic> catalog, [
  String prefix = '',
]) {
  final messages = <String, Object?>{};
  for (final entry in catalog.entries) {
    if (entry.key.startsWith('@')) continue;
    final key = entry.key.split('(').first.trim();
    final path = '$prefix$key';
    final value = entry.value;
    if (value is Map<String, dynamic> && !entry.key.contains('(')) {
      messages.addAll(translationMessages(value, '$path.'));
    } else {
      messages[path] = value;
    }
  }
  return messages;
}

bool usableTranslation(Object? value, Object? base) {
  if (base is String) return value is String && value.trim().isNotEmpty;
  if (base is Map && value is Map) {
    return value['other'] is String &&
        value.values.every((v) => v is String && v.trim().isNotEmpty);
  }
  return false;
}

int translatedCount(Map<String, Object?> base, Map<String, Object?> locale) =>
    base.entries.where((e) => usableTranslation(locale[e.key], e.value)).length;

void main() {
  final directory = Directory('lib/i18n');
  final catalogs = <String, Map<String, Object?>>{};
  for (final file in directory.listSync().whereType<File>()) {
    final name = file.uri.pathSegments.last;
    if (!name.endsWith('.i18n.json')) continue;
    final code = name.split('.').first;
    catalogs[code] = translationMessages(
      jsonDecode(file.readAsStringSync()) as Map<String, dynamic>,
    );
  }
  final base = catalogs['en']!;
  final codes = catalogs.keys.toList()..sort();
  final output = StringBuffer()
    ..writeln('// GENERATED CODE - DO NOT MODIFY BY HAND.')
    ..writeln()
    ..writeln('const translationMessageCount = ${base.length};')
    ..writeln('const translatedMessageCounts = <String, int>{');
  for (final code in codes) {
    output.writeln("  '$code': ${translatedCount(base, catalogs[code]!)},");
  }
  output.writeln('};');
  File('lib/i18n/generated/translation_coverage.g.dart')
      .writeAsStringSync(output.toString());
}

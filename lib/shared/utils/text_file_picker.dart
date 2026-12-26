import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

class TextFilePicker {
  static Future<String?> read(List<String> extensions, {int maxBytes = 65536}) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: extensions,
      withData: true,
    );
    if (result == null) return null;
    final file = result.files.single;
    if (file.size > maxBytes || file.bytes == null) {
      throw const FormatException('Invalid or oversized file');
    }
    return utf8.decode(file.bytes!);
  }

  static Future<void> write(String name, String extension, String content) async {
    final bytes = Uint8List.fromList(utf8.encode(content));
    final path = await FilePicker.platform.saveFile(
      fileName: name,
      type: FileType.custom,
      allowedExtensions: [extension],
      bytes: bytes,
    );
    if (path != null && !(Platform.isAndroid || Platform.isIOS)) {
      await File(path).writeAsBytes(bytes);
    }
  }
}

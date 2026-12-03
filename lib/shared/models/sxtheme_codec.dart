import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:shonenx/shared/models/app_theme_preset.dart';

/// Lossless binary container for `.sxtheme` theme bundles.
///
/// Format (v1):
/// - Magic: `SXTH` (4 bytes)
/// - Version: `uint16` big-endian (2 bytes)
/// - Flags: `uint16` big-endian (bit 0 = has embedded wallpaper)
/// - Metadata length: `uint32` big-endian (4 bytes)
/// - Metadata payload: gzip-compressed UTF-8 JSON of [AppThemePreset]
/// - Optional wallpaper chunk (if bit 0 is set):
///   - Extension length: `uint8` (1 byte)
///   - Extension UTF-8 bytes (e.g., `png`, `jpg`, `webp`)
///   - Image byte length: `uint32` big-endian (4 bytes)
///   - Raw image bytes (stored verbatim with zero re-encoding / quality loss)
abstract final class SxThemeCodec {
  static const _magic = [0x53, 0x58, 0x54, 0x48]; // 'SXTH'
  static const int _version = 1;
  static const int _flagHasWallpaper = 1 << 0;

  static bool isSxThemeBytes(Uint8List bytes) {
    if (bytes.length < 12) return false;
    return bytes[0] == _magic[0] &&
        bytes[1] == _magic[1] &&
        bytes[2] == _magic[2] &&
        bytes[3] == _magic[3];
  }

  static Uint8List encode(
    AppThemePreset preset, {
    Uint8List? wallpaperBytes,
    String wallpaperExtension = 'png',
  }) {
    final jsonBytes = utf8.encode(preset.toJsonString());
    final compressedJson = Uint8List.fromList(gzip.encode(jsonBytes));
    final hasWallpaper = wallpaperBytes != null && wallpaperBytes.isNotEmpty;
    final extBytes = hasWallpaper
        ? utf8.encode(wallpaperExtension.toLowerCase().replaceAll('.', ''))
        : const <int>[];

    final builder = BytesBuilder(copy: false);
    builder.add(_magic);

    final header = ByteData(8);
    header.setUint16(0, _version, Endian.big);
    header.setUint16(2, hasWallpaper ? _flagHasWallpaper : 0, Endian.big);
    header.setUint32(4, compressedJson.length, Endian.big);
    builder.add(header.buffer.asUint8List());
    builder.add(compressedJson);

    if (hasWallpaper) {
      final safeExt = extBytes.length > 16 ? extBytes.sublist(0, 16) : extBytes;
      builder.addByte(safeExt.length);
      builder.add(safeExt);

      final imgLen = ByteData(4)..setUint32(0, wallpaperBytes.length, Endian.big);
      builder.add(imgLen.buffer.asUint8List());
      builder.add(wallpaperBytes);
    }

    return builder.toBytes();
  }

  static AppThemePreset decode(Uint8List bytes) {
    if (!isSxThemeBytes(bytes)) {
      // Fallback: try decoding as plain UTF-8 JSON
      return AppThemePreset.fromJsonString(utf8.decode(bytes));
    }

    final data = ByteData.sublistView(bytes);
    final version = data.getUint16(4, Endian.big);
    if (version > _version) {
      throw FormatException('Unsupported .sxtheme version: $version');
    }

    final flags = data.getUint16(6, Endian.big);
    final jsonLen = data.getUint32(8, Endian.big);
    var offset = 12;

    if (offset + jsonLen > bytes.length) {
      throw const FormatException('Corrupted .sxtheme metadata chunk.');
    }

    final compressedJson = bytes.sublist(offset, offset + jsonLen);
    offset += jsonLen;

    final jsonString = utf8.decode(gzip.decode(compressedJson));
    final preset = AppThemePreset.fromJsonString(jsonString);

    if ((flags & _flagHasWallpaper) != 0 && offset < bytes.length) {
      final extLen = bytes[offset++];
      if (offset + extLen + 4 > bytes.length) {
        throw const FormatException('Corrupted .sxtheme wallpaper header.');
      }
      final ext = utf8.decode(bytes.sublist(offset, offset + extLen));
      offset += extLen;

      final imgLen = ByteData.sublistView(
        bytes,
        offset,
        offset + 4,
      ).getUint32(0, Endian.big);
      offset += 4;

      if (offset + imgLen > bytes.length) {
        throw const FormatException('Corrupted .sxtheme wallpaper payload.');
      }

      final wallpaperBytes = bytes.sublist(offset, offset + imgLen);
      return preset.copyWith(
        embeddedWallpaperBytes: wallpaperBytes,
        embeddedWallpaperExt: ext,
      );
    }

    return preset;
  }
}

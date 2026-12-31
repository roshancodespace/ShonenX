import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

class LocalSeekPreview {
  String? _path;
  Process? _process;
  int _generation = 0;
  bool _unavailable = false;
  final _cache = <int, Uint8List>{};

  bool get supported => _path != null && !_unavailable;

  void setSource(String url) {
    cancel();
    _path = null;
    if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
      try {
        final uri = Uri.tryParse(url);
        if (uri?.hasAuthority != true || uri?.scheme == 'file') {
          final file = uri?.scheme == 'file' ? File.fromUri(uri!) : File(url);
          if (file.existsSync()) _path = file.absolute.path;
        }
      } catch (_) {}
    }
    _cache.clear();
    _unavailable = false;
  }

  void cancel() {
    ++_generation;
    _process?.kill();
    _process = null;
  }

  Future<Uint8List?> frame(Duration position) async {
    final path = _path;
    if (!supported || path == null) return null;
    final seconds = (position.inSeconds ~/ 5) * 5;
    if (_cache[seconds] case final Uint8List cached) return cached;
    cancel();
    final generation = _generation;
    Process? process;
    try {
      process = await Process.start('ffmpeg', [
        '-nostdin',
        '-hide_banner',
        '-loglevel',
        'error',
        '-ss',
        '$seconds',
        '-protocol_whitelist',
        'file,pipe',
        '-threads',
        '1',
        '-i',
        path,
        '-frames:v',
        '1',
        '-vf',
        'scale=160:-2',
        '-f',
        'image2pipe',
        '-vcodec',
        'mjpeg',
        'pipe:1',
      ]);
      if (generation != _generation) {
        process.kill();
        return null;
      }
      _process = process;
      final bytes = BytesBuilder(copy: false);
      final errors = process.stderr.drain<void>();
      final output = process.stdout.forEach(bytes.add);
      final exit = await process.exitCode.timeout(const Duration(seconds: 3));
      await output;
      await errors;
      if (exit != 0 || generation != _generation || bytes.isEmpty) return null;
      final result = bytes.takeBytes();
      if (_cache.length >= 16) _cache.remove(_cache.keys.first);
      return _cache[seconds] = result;
    } on ProcessException {
      if (generation == _generation) _unavailable = true;
      return null;
    } catch (_) {
      process?.kill();
      return null;
    } finally {
      if (identical(_process, process)) _process = null;
    }
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/shared/models/video_stream.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

void main() {
  test('native addon preserves stream metadata and avoids HLS rewriting', () {
    const source = fw.ExtensionSource(
      id: 'example',
      engineId: 'stremio',
      name: 'Example',
      mediaType: fw.MediaType.video,
      lang: 'all',
      version: '1',
    );
    final stream = VideoStream.fromRuntime(
      const fw.VideoStream(
        url: 'https://cdn.example/video.mp4?token=x',
        title: 'Provider\n1080p',
        quality: '1080p',
        description: 'Movie.WEB-DL.HDR.HEVC.DDP5.1.mkv',
        headers: {
          'user-agent': 'Custom agent',
          'Referer': 'https://cdn.example',
        },
        responseHeaders: {'Content-Type': 'video/mp4'},
        requiresProxy: true,
        filename: 'full-original-filename.mkv',
        language: 'English',
        size: '2 GB',
      ),
      source: source,
      showProvider: true,
    );
    expect(stream.displayTitle, contains('Movie.WEB-DL.HDR.HEVC.DDP5.1.mkv'));
    expect(stream.displayTitle, contains('full-original-filename.mkv'));
    expect(stream.displayTitle, contains('Provider\n1080p'));
    expect(stream.displayTitle, contains('English'));
    expect(stream.resolution, '1080p');
    expect(stream.headers, {
      'user-agent': 'Custom agent',
      'Referer': 'https://cdn.example',
    });
    expect(stream.responseHeaders['Content-Type'], 'video/mp4');
    expect(stream.requiresProxy, isTrue);
    expect(stream.needsHlsProxy, isFalse);
    expect(stream.copyWith(kind: fw.StreamKind.hls).needsHlsProxy, isFalse);
    final variant = stream.copyWith(
      headers: {'Referer': 'https://other.example'},
    );
    expect(variant.url, stream.url);
    expect(variant.headers, isNot(stream.headers));
    expect(variant.title, stream.title);
    expect(variant.description, stream.description);
  });
}

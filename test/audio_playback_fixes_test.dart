import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/core/network/stream_server/hls/hls_playlist.dart';
import 'package:shonenx/features/player/engine/media_kit/media_kit_engine.dart';
import 'package:shonenx/features/player/providers/selection_resolver.dart';
import 'package:shonenx/shared/models/video_stream.dart';

void main() {
  group('MediaKitEngine.mergeAudioHeaders', () {
    test('merges stream and audio headers with case-insensitive override', () {
      final merged = MediaKitEngine.mergeAudioHeaders(
        {
          'Referer': 'https://video.example/',
          'User-Agent': 'VideoAgent/1.0 (Linux, x86_64)',
        },
        {
          'referer': 'https://audio.example/',
          'Origin': 'https://audio.example',
        },
      );

      expect(merged, {
        'User-Agent': 'VideoAgent/1.0 (Linux, x86_64)',
        'referer': 'https://audio.example/',
        'Origin': 'https://audio.example',
      });
    });

    test('handles null headers cleanly', () {
      expect(MediaKitEngine.mergeAudioHeaders(null, null), isEmpty);
      expect(
        MediaKitEngine.mergeAudioHeaders(null, {'Referer': 'https://a.test'}),
        {'Referer': 'https://a.test'},
      );
    });
  });

  group('SelectionResolver audio track guards', () {
    test('resolveAudioTrack ignores sentinel auto and off tracks', () {
      final resolver = SelectionResolver(preferredAudioLang: 'no');
      final tracks = [
        AudioTrack.auto,
        AudioTrack.none,
        const AudioTrack(id: '1', label: 'English (eng)', language: 'eng'),
      ];

      expect(resolver.resolveAudioTrack(tracks), isNull);
    });

    test('shouldAutoSelectAudioTrack never overrides external audio', () {
      const jp = AudioTrack(id: '1', label: 'Japanese (jpn)', language: 'jpn');
      expect(
        SelectionResolver.shouldAutoSelectAudioTrack(
          hasExternalAudio: true,
          activeTrack: jp,
          matchedTrack: AudioTrack.auto,
        ),
        isFalse,
      );
      expect(
        SelectionResolver.shouldAutoSelectAudioTrack(
          hasExternalAudio: true,
          activeTrack: null,
          matchedTrack: jp,
        ),
        isFalse,
      );
    });

    test('shouldAutoSelectAudioTrack avoids muting and redundant switches', () {
      const jp = AudioTrack(id: '1', label: 'Japanese (jpn)', language: 'jpn');
      const en = AudioTrack(id: '2', label: 'English (eng)', language: 'eng');

      expect(
        SelectionResolver.shouldAutoSelectAudioTrack(
          hasExternalAudio: false,
          activeTrack: jp,
          matchedTrack: AudioTrack.none,
        ),
        isFalse,
      );
      expect(
        SelectionResolver.shouldAutoSelectAudioTrack(
          hasExternalAudio: false,
          activeTrack: jp,
          matchedTrack: AudioTrack.auto,
        ),
        isFalse,
      );
      expect(
        SelectionResolver.shouldAutoSelectAudioTrack(
          hasExternalAudio: false,
          activeTrack: AudioTrack.none,
          matchedTrack: AudioTrack.auto,
        ),
        isTrue,
      );
      expect(
        SelectionResolver.shouldAutoSelectAudioTrack(
          hasExternalAudio: false,
          activeTrack: jp,
          matchedTrack: jp,
        ),
        isFalse,
      );
      expect(
        SelectionResolver.shouldAutoSelectAudioTrack(
          hasExternalAudio: false,
          activeTrack: jp,
          matchedTrack: en,
        ),
        isTrue,
      );
    });
  });

  group('HlsPlaylist.rewritePlaylist', () {
    String encode(String url) => base64Url.encode(utf8.encode(url));

    test('rewrites audio/video media playlists and fMP4 map segments', () {
      const playlist = '''
#EXTM3U
#EXT-X-VERSION:7
#EXT-X-MEDIA:TYPE=AUDIO,GROUP-ID="aud",NAME="Japanese",DEFAULT=YES,URI="audio/jpn.m3u8"
#EXT-X-MEDIA:TYPE=SUBTITLES,GROUP-ID="sub",NAME="English",URI="subs/eng.vtt"
#EXT-X-STREAM-INF:BANDWIDTH=2000000,AUDIO="aud"
video/1080p.m3u8
''';
      final rewritten = HlsPlaylist.rewritePlaylist(
        playlist,
        Uri.parse('https://cdn.example/master.m3u8?token=xyz'),
        's1',
        8080,
      );

      final expectedAudio = encode(
        'https://cdn.example/audio/jpn.m3u8?token=xyz',
      );
      final expectedVideo = encode(
        'https://cdn.example/video/1080p.m3u8?token=xyz',
      );

      expect(
        rewritten,
        contains(
          '#EXT-X-MEDIA:TYPE=AUDIO,GROUP-ID="aud",NAME="Japanese",DEFAULT=YES,'
          'URI="http://127.0.0.1:8080/stream/s1/playlist.m3u8?url=$expectedAudio"',
        ),
      );
      expect(
        rewritten,
        contains(
          '#EXT-X-MEDIA:TYPE=SUBTITLES,GROUP-ID="sub",NAME="English",URI="subs/eng.vtt"',
        ),
      );
      expect(
        rewritten,
        contains(
          'http://127.0.0.1:8080/stream/s1/playlist.m3u8?url=$expectedVideo',
        ),
      );
    });

    test('rewrites EXT-X-MAP init segment with AES-128 key metadata', () {
      const playlist = '''
#EXTM3U
#EXT-X-MEDIA-SEQUENCE:5
#EXT-X-KEY:METHOD=AES-128,URI="key.bin",IV=0x01
#EXT-X-MAP:URI="init.mp4"
seg0.m4s
''';
      final rewritten = HlsPlaylist.rewritePlaylist(
        playlist,
        Uri.parse('https://cdn.example/video/index.m3u8'),
        's2',
        9000,
      );

      final expectedKey = encode('https://cdn.example/video/key.bin');
      final expectedInit = encode('https://cdn.example/video/init.mp4');
      final expectedSeg = encode('https://cdn.example/video/seg0.m4s');

      expect(rewritten, isNot(contains('#EXT-X-KEY')));
      expect(
        rewritten,
        contains(
          '#EXT-X-MAP:URI="http://127.0.0.1:9000/stream/s2/segment?url=$expectedInit&key=$expectedKey&iv=0x01"',
        ),
      );
      expect(
        rewritten,
        contains(
          'http://127.0.0.1:9000/stream/s2/segment?url=$expectedSeg&key=$expectedKey&iv=0x01',
        ),
      );
    });
  });
}

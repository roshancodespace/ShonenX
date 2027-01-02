import 'package:byte_me/byte_me.dart' as bm;

/// The download engine, behind one import.
///
/// byte_me is a local path dependency whose internals (segment
/// concurrency, retry backoff, remux strategy) can change independently of
/// the app. Routing every byte_me type and call through this file means
/// the rest of the downloads feature only sees these names, so a swap of
/// the engine touches one import instead of dozens of call sites.
class DownloadTransport {
  final bm.ByteMe _manager;

  DownloadTransport(this._manager);

  factory DownloadTransport.concurrent(int maxConcurrentDownloads) =>
      DownloadTransport(
        bm.ByteMe(maxConcurrentDownloads: maxConcurrentDownloads),
      );

  bm.DownloadTask download({
    required String id,
    required Uri url,
    required String savePath,
    Map<String, String>? headers,
    bm.RetryConfig retry = const bm.RetryConfig(),
  }) =>
      _manager.download(
        id: id,
        url: url,
        savePath: savePath,
        headers: headers,
        retry: retry,
      );

  bm.DownloadTask downloadHls({
    required String id,
    required Uri url,
    required String savePath,
    Map<String, String>? headers,
    int maxConcurrentSegments = 5,
    bm.Remuxer? remuxer,
    bm.RetryConfig retry = const bm.RetryConfig(),
    int? totalSize,
  }) =>
      _manager.downloadHls(
        id: id,
        url: url,
        savePath: savePath,
        headers: headers,
        maxConcurrentSegments: maxConcurrentSegments,
        remuxer: remuxer,
        retry: retry,
        totalSize: totalSize,
      );

  void pause(String id) => _manager.pause(id);
  void resume(String id) => _manager.resume(id);
  void cancel(String id) => _manager.cancel(id);
  bm.DownloadTask? getTask(String id) => _manager.getTask(id);

  /// A subtitle track to mux into a finished HLS download.
  static bm.SubtitleTrack subtitle({
    required String url,
    String? language,
    String? title,
    Map<String, String>? headers,
  }) =>
      bm.SubtitleTrack(
        url: url,
        language: language,
        title: title,
        headers: headers,
      );

  /// Mux with the built-in MKV remuxer, no subtitles.
  static const bm.Remuxer builtinMuxer = bm.MkvRemuxer();
  /// Mux by shelling out to ffmpeg, no subtitles.
  static const bm.Remuxer ffmpegMuxer = bm.FfmpegRemuxer();

  void dispose() => _manager.dispose();
}

typedef DownloadJob = bm.DownloadTask;
typedef DownloadJobProgress = bm.DownloadProgress;
typedef DownloadJobStatus = bm.DownloadStatus;
typedef DownloadRetryConfig = bm.RetryConfig;
typedef SubtitleTrack = bm.SubtitleTrack;
typedef RemuxerOptions = bm.Remuxer;
typedef MkvRemuxerOptions = bm.MkvRemuxer;
typedef FfmpegRemuxerOptions = bm.FfmpegRemuxer;

import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/core/utils/app_logger.dart';

import 'proxy_stream.dart';

class StreamServer {
  final HTTP _httpClient;
  HttpServer? _server;
  Future<void>? _starting;
  int _generation = 0;
  final Map<String, ProxyStream> _streams = {};
  int _port = 0;

  static final _log = AppLogger.scope(StreamServer);

  Timer? _inactivityTimer;

  StreamServer(this._httpClient);

  int get port => _port;
  bool get isRunning => _server != null;

  void _resetInactivityTimer() {
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer(const Duration(minutes: 5), () {
      _log.i('Stream Server inactive for 5 minutes, shutting down');
      stop();
    });
  }

  Future<void> start() {
    if (_server != null) return Future.value();
    return _starting ??= _bind(_generation);
  }

  Future<void> _bind(int generation) async {
    try {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      if (generation != _generation) {
        await server.close(force: true);
        throw StateError('Stream server stopped while starting');
      }
      _server = server;
      _port = server.port;
      _log.i('Stream Server started on port $_port');
      server.listen(_handleRequest);
      _resetInactivityTimer();
    } finally {
      if (generation == _generation) _starting = null;
    }
  }

  Future<void> stop() async {
    _inactivityTimer?.cancel();
    _generation++;
    _starting = null;
    final server = _server;
    _server = null;
    _port = 0;
    _streams.clear();
    await server?.close(force: true);
    _log.i('Stream Server stopped');
  }

  /// Registers a stream and returns the localhost URL to play it.
  Future<String> register(ProxyStream stream) async {
    if (!isRunning) {
      await start();
    }

    _streams[stream.id] = stream;

    _resetInactivityTimer();

    return stream.getLocalUrl(_port);
  }

  void unregister(String id) {
    _streams.remove(id);
  }

  Future<void> _handleRequest(HttpRequest request) async {
    _resetInactivityTimer();
    try {
      final uri = request.uri;
      final pathSegments = uri.pathSegments;

      if (pathSegments.length < 3 || pathSegments[0] != 'stream') {
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
        return;
      }

      final streamId = pathSegments[1];
      final stream = _streams[streamId];

      if (stream == null) {
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
        return;
      }

      await stream.handleRequest(request, _httpClient, _port);
    } catch (e, st) {
      _log.e('Error handling request', e, st);
      try {
        request.response.statusCode = HttpStatus.internalServerError;
        await request.response.close();
      } catch (_) {}
    }
  }
}

final streamServerProvider = Provider.autoDispose<StreamServer>((ref) {
  final httpClient = ref.watch(httpClientProvider);
  final server = StreamServer(httpClient);
  ref.onDispose(() {
    server.stop();
  });
  return server;
});

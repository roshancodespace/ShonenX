import 'dart:async';
import 'dart:io';

import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart';
import 'package:shonenx/source_engine/addon_service.dart';

enum PlaybackPhase {
  findingServers,
  findingStreams,
  extractingQualities,
  startingTorrent,
  addingTorrent,
  findingTorrentFiles,
  openingPlayer,
}

enum PlaybackFailureKind {
  missingAddon,
  unsupportedAddon,
  noServers,
  noStreams,
  timeout,
  torrentUnavailable,
  torrentFiles,
  cancelled,
  offlineFile,
  unknown,
  network,
  expiredStream,
  decoding,
}

class PlaybackFailure implements Exception {
  final PlaybackFailureKind kind;
  final String? detail;

  const PlaybackFailure(this.kind, [this.detail]);

  factory PlaybackFailure.from(Object error, PlaybackPhase phase) {
    if (error is PlaybackFailure) return error;
    final detail = error.toString();
    if (error is AddonNotInstalledException) {
      return PlaybackFailure(PlaybackFailureKind.missingAddon, detail);
    }
    if (error is UnsupportedPlatformException) {
      return PlaybackFailure(PlaybackFailureKind.unsupportedAddon, detail);
    }
    if (error is TorrentPreparationException) {
      return PlaybackFailure(switch (error.kind) {
        TorrentFailureKind.cancelled => PlaybackFailureKind.cancelled,
        TorrentFailureKind.metadataTimeout =>
          PlaybackFailureKind.torrentUnavailable,
        TorrentFailureKind.noPlayableFiles ||
        TorrentFailureKind.ambiguousFiles => PlaybackFailureKind.torrentFiles,
      }, detail);
    }
    if (error is TimeoutException) {
      return PlaybackFailure(PlaybackFailureKind.timeout, detail);
    }
    final lower = detail.toLowerCase();
    if (error is SocketException || error is HttpException) {
      if (RegExp(r'\b(401|403|410)\b').hasMatch(lower)) {
        return PlaybackFailure(PlaybackFailureKind.expiredStream, detail);
      }
      return PlaybackFailure(PlaybackFailureKind.network, detail);
    }
    if (phase == PlaybackPhase.openingPlayer) {
      if (RegExp(r'\b(401|403|410)\b').hasMatch(lower)) {
        return PlaybackFailure(PlaybackFailureKind.expiredStream, detail);
      }
      if (lower.contains('decoder') || lower.contains('codec')) {
        return PlaybackFailure(PlaybackFailureKind.decoding, detail);
      }
    }
    return PlaybackFailure(switch (phase) {
      PlaybackPhase.startingTorrent ||
      PlaybackPhase.addingTorrent ||
      PlaybackPhase.findingTorrentFiles =>
        PlaybackFailureKind.torrentUnavailable,
      _ => PlaybackFailureKind.unknown,
    }, detail);
  }

  @override
  String toString() => detail ?? kind.name;
}

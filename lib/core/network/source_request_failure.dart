import 'dart:async';
import 'dart:io';

import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart';

enum SourceRequestFailureKind {
  verificationRequired,
  accessDenied,
  network,
  unknown,
}

class SourceRequestFailure implements Exception {
  final SourceRequestFailureKind kind;
  final Object? cause;
  final String? sourceName;
  final Uri? website;

  const SourceRequestFailure(
    this.kind, {
    this.cause,
    this.sourceName,
    this.website,
  });

  factory SourceRequestFailure.from(
    Object? error, {
    String? sourceName,
    String? baseUrl,
  }) {
    final existing = error is SourceRequestFailure ? error : null;
    final uri = Uri.tryParse(baseUrl ?? '');
    final website =
        uri != null &&
            (uri.scheme == 'https' || uri.scheme == 'http') &&
            uri.host.isNotEmpty &&
            uri.userInfo.isEmpty
        ? uri
        : null;
    return SourceRequestFailure(
      existing?.kind ?? _classify(error),
      cause: existing?.cause ?? error,
      sourceName: sourceName ?? existing?.sourceName,
      website: website ?? existing?.website,
    );
  }

  static SourceRequestFailureKind _classify(Object? error) {
    if (error is SourceRequestFailure) return error.kind;
    if (error is SocketException || error is TimeoutException) {
      return SourceRequestFailureKind.network;
    }

    if (error is WebsiteVerificationRequiredException) {
      return SourceRequestFailureKind.verificationRequired;
    }
    if (error is JsPluginException) {
      return switch (error.reportedStatus) {
        401 || 403 => SourceRequestFailureKind.accessDenied,
        _ => SourceRequestFailureKind.unknown,
      };
    }

    if (error is ExtensionException && error.cause is JsPluginException) {
      return _classify(error.cause);
    }

    // Older runtimes report explicit challenge errors as text.
    final message =
        (error is ExtensionException
                ? error.message
                : error is HttpException
                ? error.message
                : error.toString())
            .toLowerCase();
    if (message.contains('cloudflare challenge required') ||
        message.contains('cloudflare verification failed')) {
      return SourceRequestFailureKind.verificationRequired;
    }
    if (error is ExtensionException && error.cause != null) {
      final nested = _classify(error.cause);
      if (nested != SourceRequestFailureKind.unknown) return nested;
    }
    if (RegExp(
      r'\bhttp\s*(?:status\s*)?[: ]?\s*(401|403)\b',
    ).hasMatch(message)) {
      return SourceRequestFailureKind.accessDenied;
    }
    return SourceRequestFailureKind.unknown;
  }

  bool get canOpenWebsite =>
      website != null &&
      (kind == SourceRequestFailureKind.verificationRequired ||
          kind == SourceRequestFailureKind.accessDenied);

  static int? _reportedStatus(Object? error) {
    if (error is JsPluginException) return error.reportedStatus;
    if (error is ExtensionException && error.cause != null) {
      return _reportedStatus(error.cause);
    }
    return null;
  }

  String get message => switch (kind) {
    SourceRequestFailureKind.verificationRequired =>
      'Website verification required.',
    SourceRequestFailureKind.accessDenied =>
      _reportedStatus(cause) != null
          ? 'Extension reported HTTP ${_reportedStatus(cause)}. Check the request logs or open the website.'
          : 'An HTTP access error was reported. Check the request logs or open the website.',
    SourceRequestFailureKind.network =>
      'Could not connect to the source. Check your connection and retry.',
    SourceRequestFailureKind.unknown =>
      'The source request failed. Please retry.',
  };

  @override
  String toString() => sourceName == null ? message : '$sourceName: $message';
}

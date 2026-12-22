import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/core/network/source_request_failure.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart';

void main() {
  test('explicit runtime verification errors have a website action', () {
    final failure = SourceRequestFailure.from(
      const RuntimeExecutionException('Cloudflare challenge required'),
      sourceName: 'Example',
      baseUrl: 'https://example.org',
    );
    expect(failure.kind, SourceRequestFailureKind.verificationRequired);
    expect(failure.canOpenWebsite, isTrue);
    expect(failure.sourceName, 'Example');
  });

  test('plain HTTP denial is not assumed to be verification', () {
    final failure = SourceRequestFailure.from(
      const HttpException('HTTP 403'),
      baseUrl: 'https://example.org',
    );
    expect(failure.kind, SourceRequestFailureKind.accessDenied);
  });

  test('invalid website URLs do not expose an action', () {
    final failure = SourceRequestFailure.from(
      const SourceRequestFailure(
        SourceRequestFailureKind.verificationRequired,
      ),
      baseUrl: 'file:///tmp/example',
    );
    expect(failure.canOpenWebsite, isFalse);
  });

  test('network failures retain the original cause', () {
    const error = SocketException('offline');
    final failure = SourceRequestFailure.from(error);
    expect(failure.kind, SourceRequestFailureKind.network);
    expect(failure.cause, same(error));
    expect(failure.canOpenWebsite, isFalse);
  });
}

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/core/network/get_request_coalescer.dart';

void main() {
  test('ordinary GETs coalesce but force refresh gets its own result', () async {
    final requests = GetRequestCoalescer<String>();
    final cached = Completer<String>();
    final fresh = Completer<String>();
    final first = requests.run('feed', forceRefresh: false, request: () => cached.future);
    final duplicate = requests.run('feed', forceRefresh: false, request: () => throw StateError('duplicate'));
    final forced = requests.run('feed', forceRefresh: true, request: () => fresh.future);
    expect(identical(first, duplicate), isTrue);
    expect(identical(first, forced), isFalse);
    cached.complete('old');
    fresh.complete('new');
    expect(await first, 'old');
    expect(await forced, 'new');
    expect(await requests.run('feed', forceRefresh: true, request: () async => 'next'), 'next');
  });

  test('failed requests release the key for retry', () async {
    final requests = GetRequestCoalescer<String>();
    await expectLater(
      requests.run('feed', forceRefresh: false, request: () async => throw StateError('offline')),
      throwsStateError,
    );
    expect(await requests.run('feed', forceRefresh: false, request: () async => 'ok'), 'ok');
  });
}

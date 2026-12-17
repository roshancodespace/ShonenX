import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/shared/utils/provider_cache.dart';

void main() {
  test('unused cached providers are disposed after the retention period', () async {
    var builds = 0;
    final provider = Provider.autoDispose<int>((ref) {
      retainProviderFor(ref, const Duration(milliseconds: 30));
      return ++builds;
    });
    final container = ProviderContainer.test();
    final subscription = container.listen(provider, (_, _) {});
    expect(container.read(provider), 1);
    subscription.close();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    await container.pump();
    expect(container.read(provider), 2);
  });
}

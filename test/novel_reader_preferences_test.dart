import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/features/reader/novel/novel_reader_prefs.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';

void main() {
  test('novel preferences persist independently and clamp values', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = await SharedPreferences.getInstance();
    final container = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(storage),
    ]);
    final subscription = container.listen(novelReaderPrefsProvider, (_, _) {});
    await container.read(novelReaderPrefsProvider.notifier).update(
      fontSize: 100,
      theme: NovelTheme.paper,
      serif: true,
    );
    expect(container.read(novelReaderPrefsProvider).fontSize, 32);
    expect(storage.getDouble('novel.fontSize'), 32);
    expect(storage.getString('novel.theme'), 'paper');
    expect(storage.getBool('novel.serif'), isTrue);
    subscription.close();
    container.dispose();
  });
}

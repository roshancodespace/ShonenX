import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/features/reader/providers/reader_prefs_provider.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/shared/utils/debounced_preference_writer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('flush persists only the latest pending preference', () async {
    final storage = await SharedPreferences.getInstance();
    final writer = DebouncedPreferenceWriter(storage, 'prefs');

    writer.schedule('first');
    writer.schedule('latest');
    writer.flush();

    expect(storage.getString('prefs'), 'latest');
  });

  test('cancel discards pending writes', () async {
    final storage = await SharedPreferences.getInstance();
    final writer = DebouncedPreferenceWriter(storage, 'prefs');

    writer.schedule('pending');
    writer.cancel();
    writer.flush();

    expect(storage.containsKey('prefs'), isFalse);
  });

  test('reader preferences survive disposal before the debounce fires', () async {
    final storage = await SharedPreferences.getInstance();
    final container = ProviderContainer.test(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(storage),
      ],
    );
    final subscription = container.listen(readerPrefsProvider, (_, _) {});
    final initial = container.read(readerPrefsProvider).keepScreenOn;
    container
        .read(readerPrefsProvider.notifier)
        .updateKeepScreenOn(!initial);

    subscription.close();
    await container.pump();

    expect(storage.containsKey('reader_preferences'), isTrue);
    expect(container.read(readerPrefsProvider).keepScreenOn, !initial);
  });

  test('reset does not restore a pending reader preference on disposal', () async {
    final storage = await SharedPreferences.getInstance();
    final container = ProviderContainer.test(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(storage),
      ],
    );
    final subscription = container.listen(readerPrefsProvider, (_, _) {});
    final notifier = container.read(readerPrefsProvider.notifier);
    notifier.updateKeepScreenOn(
      !container.read(readerPrefsProvider).keepScreenOn,
    );
    notifier.reset();

    subscription.close();
    await container.pump();

    expect(storage.containsKey('reader_preferences'), isFalse);
  });
}

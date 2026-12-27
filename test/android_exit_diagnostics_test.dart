import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/core/utils/android_exit_diagnostics.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('com.roshancodespace.shonenx/diagnostics');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('records a previous process exit only once', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    messenger.setMockMethodCallHandler(channel, (_) async {
      return {
        'timestamp': 1234,
        'reason': 'low memory',
        'reasonCode': 3,
        'status': 0,
        'pssKb': 100,
        'rssKb': 200,
      };
    });

    await logPreviousAndroidExit(prefs);
    expect(prefs.getInt('last_logged_android_exit'), 1234);
    await prefs.setInt('last_logged_android_exit', 5678);
    await logPreviousAndroidExit(prefs);
    expect(prefs.getInt('last_logged_android_exit'), 5678);
  });

  test('does not record an absent exit', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    messenger.setMockMethodCallHandler(channel, (_) async => null);

    await logPreviousAndroidExit(prefs);
    expect(prefs.getInt('last_logged_android_exit'), isNull);
  });
}

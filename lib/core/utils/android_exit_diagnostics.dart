import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/core/utils/app_logger.dart';

const _channel = MethodChannel('com.roshancodespace.shonenx/diagnostics');
const _lastExitKey = 'last_logged_android_exit';

Future<void> logPreviousAndroidExit(
  SharedPreferences prefs, {
  Future<void> Function() initLogger = AppLogger.init,
}) async {
  final log = AppLogger.scope('AndroidExit');
  try {
    final exit = await _channel.invokeMapMethod<String, dynamic>(
      'previousExit',
    );
    final timestamp = exit?['timestamp'];
    if (exit == null ||
        timestamp is! int ||
        timestamp <= (prefs.getInt(_lastExitKey) ?? 0)) {
      return;
    }

    await initLogger();
    log.i(
      'Previous process exit: ${exit['reason']} (${exit['reasonCode']}), '
      'status=${exit['status']}, PSS=${exit['pssKb']} KB, '
      'RSS=${exit['rssKb']} KB, '
      'time=${DateTime.fromMillisecondsSinceEpoch(timestamp).toIso8601String()}',
    );
    await prefs.setInt(_lastExitKey, timestamp);
  } catch (e, st) {
    log.w('Could not read previous process exit', e, st);
  }
}

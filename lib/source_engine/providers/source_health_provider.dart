import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/network/source_request_failure.dart';
import 'package:shonenx/shared/providers/security_prefs_provider.dart';
import 'package:shonenx/source_engine/models/source_info.dart';

typedef SourceHealth = ({
  String operation,
  SourceRequestFailureKind? failure,
  DateTime checkedAt,
});

String sourceHealthKey(SourceInfo source) => '${source.key}:${source.name}';

final sourceHealthProvider =
    NotifierProvider<SourceHealthNotifier, Map<String, SourceHealth>>(
      SourceHealthNotifier.new,
    );

class SourceHealthNotifier extends Notifier<Map<String, SourceHealth>> {
  @override
  Map<String, SourceHealth> build() => const {};

  void record(SourceInfo source, String operation, Object? error) {
    if (ref.read(securityPrefsProvider).incognitoMode) return;
    final key = sourceHealthKey(source);
    final next = {...state}..remove(key);
    next[key] = (
      operation: operation,
      failure: error == null ? null : SourceRequestFailure.from(error).kind,
      checkedAt: DateTime.now(),
    );
    if (next.length > 250) next.remove(next.keys.first);
    state = next;
  }
}

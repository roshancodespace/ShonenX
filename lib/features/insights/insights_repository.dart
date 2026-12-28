import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';
import 'package:shonenx/shared/providers/database_provider.dart';
import 'package:shonenx/shared/providers/security_prefs_provider.dart';

import 'activity_recorder.dart';
import 'activity_session.dart';

class InsightsRepository {
  InsightsRepository(this._isar, {required bool enabled}) : _enabled = enabled;

  final Isar _isar;
  final Set<ActivityRecorder> _recorders = {};
  Future<void> _pending = Future.value();
  int _generation = 0;
  bool _enabled;

  bool get enabled => _enabled;

  List<ActivityDebugState> get activeActivity => _recorders
      .map((recorder) => recorder.debugState)
      .whereType<ActivityDebugState>()
      .toList();

  void setEnabled(bool enabled) {
    if (_enabled == enabled) return;
    for (final recorder in _recorders) {
      recorder.finish();
    }
    _enabled = enabled;
  }

  ActivityRecorder createRecorder() {
    final recorder = ActivityRecorder(
      save: _save,
      generation: () => _generation,
      canRecord: () => _enabled,
    );
    _recorders.add(recorder);
    return recorder;
  }

  void release(ActivityRecorder recorder) {
    recorder.finish();
    _recorders.remove(recorder);
  }

  void _save(ActivitySession row, int generation) {
    if (!_enabled) return;
    _pending = _pending
        .then((_) async {
          if (generation != _generation) return;
          await _isar.writeTxn(() => _isar.activitySessions.putByKey(row));
        })
        .catchError((Object error, StackTrace stack) {
          debugPrint('Activity checkpoint failed: $error');
        });
  }

  Future<void> clear() {
    _generation++;
    for (final recorder in _recorders) {
      recorder.finish();
    }
    final operation = _pending.then(
      (_) => _isar.writeTxn(() => _isar.activitySessions.clear()),
    );
    _pending = operation.catchError((Object _) {});
    return operation;
  }

  Future<void> checkpoint() async {
    for (final recorder in _recorders) {
      recorder.flush();
    }
    await _pending;
  }

  Stream<List<ActivitySession>> watch() =>
      _isar.activitySessions.where().watch(fireImmediately: true);

  Future<List<ActivitySession>> sessions() =>
      _isar.activitySessions.where().findAll();
}

final insightsRepositoryProvider = Provider<InsightsRepository>((ref) {
  bool allowed(SecurityPrefs prefs) =>
      prefs.recordActivity && !prefs.incognitoMode;

  final repository = InsightsRepository(
    ref.watch(databaseProvider),
    enabled: allowed(ref.read(securityPrefsProvider)),
  );
  ref.listen(securityPrefsProvider, (_, next) {
    repository.setEnabled(allowed(next));
  });
  return repository;
});

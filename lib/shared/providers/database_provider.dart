import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';

final databaseProvider = Provider.autoDispose<Isar>((ref) {
  throw UnimplementedError('databaseProvider must be overridden in main.dart');
});

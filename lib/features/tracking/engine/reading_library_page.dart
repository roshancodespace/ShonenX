import 'package:shonenx/source_engine/models/paginated_result.dart';

Future<PaginatedResult<T>> readingLibraryPage<T>({
  required int page,
  required Future<PaginatedResult<T>> Function(int page) fetch,
  required bool Function(T item) matches,
  int pageSize = 50,
}) async {
  var skip = (page - 1) * pageSize;
  final items = <T>[];
  for (var remotePage = 1; ; remotePage++) {
    final result = await fetch(remotePage);
    for (final item in result.items.where(matches)) {
      if (skip > 0) {
        skip--;
      } else if (items.length == pageSize) {
        return PaginatedResult(items: items, hasNextPage: true);
      } else {
        items.add(item);
      }
    }
    if (!result.hasNextPage) {
      return PaginatedResult(items: items, hasNextPage: false);
    }
  }
}

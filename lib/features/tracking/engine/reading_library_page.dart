// Providers expose manga and novels in one catalog. Keep app pagination based
// on matching records, not the number of records in an unfiltered remote page.
Future<List<T>> readingLibraryPage<T>({
  required int page,
  required Future<List<T>> Function(int page) fetch,
  required bool Function(T item) matches,
  int pageSize = 50,
}) async {
  var skip = (page - 1) * pageSize;
  final items = <T>[];
  for (var remotePage = 1; items.length < pageSize; remotePage++) {
    final raw = await fetch(remotePage);
    for (final item in raw.where(matches)) {
      if (skip > 0) {
        skip--;
      } else {
        items.add(item);
        if (items.length == pageSize) break;
      }
    }
    if (raw.length < pageSize) break;
  }
  return items;
}

import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/source_engine/models/source_info.dart';

void main() {
  test('source identity includes the extension engine', () {
    const first = SourceInfo(
      id: 'same-id',
      name: 'First',
      type: SourceType.extension,
      mediaType: MediaType.MANGA,
      engineId: 'aniyomi',
    );
    const second = SourceInfo(
      id: 'same-id',
      name: 'Second',
      type: SourceType.extension,
      mediaType: MediaType.MANGA,
      engineId: 'kotatsu',
    );
    expect(first, isNot(second));
    expect({first, second}, hasLength(2));
  });
}

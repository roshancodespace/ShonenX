import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/shared/models/media_identity.dart';

void main() {
  test('verified identities require a shared non-conflicting ID', () {
    expect(verifiedMediaIdsMatch('anime', {'mal': '001'}, {'mal': '1'}), isTrue);
    expect(verifiedMediaIdsMatch('anime', {'mal': '1', 'anilist': '2'},
        {'mal': '1', 'anilist': '3'}), isFalse);
    expect(verifiedMediaIdsMatch('anime', {'imdb': 'tt123'}, {'imdb': 'tt123'}),
        isFalse);
  });

  test('identity groups keep conflicting and different media types separate', () {
    final groups = mediaIdentityGroups([
      (type: 'anime', key: 'a', externalIds: {'mal': '1', 'anilist': '2'}),
      (type: 'anime', key: 'b', externalIds: {'mal': '1', 'anilist': '3'}),
      (type: 'manga', key: 'c', externalIds: {'mal': '1'}),
      (type: 'tv', key: 'd', externalIds: {'imdb': 'tt123'}),
      (type: 'tv', key: 'e', externalIds: {'imdb': 'tt123'}),
    ]);
    expect(groups[('anime', 'a')], isNot(groups[('anime', 'b')]));
    expect(groups[('manga', 'c')], ('manga', 'c'));
    expect(groups[('tv', 'd')], groups[('tv', 'e')]);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/discovery/domain/models/home_section.dart';
import 'package:shonenx/features/extensions/testing/capability_test_helper.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

void main() {
  test('CapabilityTestPlan skips unsupported steps for stream-only and subtitle-only sources', () {
    const streamOnly = fw.ExtensionSource(
      id: 'stream-only',
      engineId: 'stremio',
      name: 'Stream Only',
      mediaType: fw.MediaType.video,
      supportsPopular: false,
      supportsLatest: false,
      metadata: {
        'capabilities': {
          'streams': true,
          'directById': true,
        },
      },
    );
    final streamPlan = CapabilityTestPlan.forSource(streamOnly);
    expect(streamPlan.runSearch, isFalse);
    expect(streamPlan.runMetadata, isFalse);
    expect(streamPlan.runStreamsDirect, isTrue);
    expect(streamPlan.runSubtitlesDirect, isFalse);

    const subsOnly = fw.ExtensionSource(
      id: 'subs-only',
      engineId: 'stremio',
      name: 'Subs Only',
      mediaType: fw.MediaType.video,
      supportsPopular: false,
      supportsLatest: false,
      metadata: {
        'capabilities': {
          'subtitles': true,
          'directById': true,
        },
      },
    );
    final subsPlan = CapabilityTestPlan.forSource(subsOnly);
    expect(subsPlan.runSearch, isFalse);
    expect(subsPlan.runMetadata, isFalse);
    expect(subsPlan.runStreamsDirect, isFalse);
    expect(subsPlan.runSubtitlesDirect, isTrue);
  });

  test('HomeSection preserves optional addonCatalogRef without changing defaults', () {
    const defaultSection = HomeSection(
      id: 'trending',
      title: 'Trending',
      type: HomeSectionType.discovery,
    );
    expect(defaultSection.toMap().containsKey('addonCatalogRef'), isFalse);

    final addonSection = HomeSection.fromJson(
      const HomeSection(
        id: 'addon-top',
        title: 'Top Movies',
        type: HomeSectionType.discovery,
        addonCatalogRef: 'org.cinemeta@abc|movie|top',
      ).toJson(),
    );
    expect(addonSection.addonCatalogRef, 'org.cinemeta@abc|movie|top');
  });
}

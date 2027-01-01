import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/shared/providers/security_prefs_provider.dart';
import 'package:shonenx/shared/models/performance_profile.dart';
import 'package:shonenx/shared/utils/debounced_preference_writer.dart';

enum ReaderDirection {
  webtoon,
  ltr,
  rtl;

  String get displayName {
    switch (this) {
      case ReaderDirection.webtoon:
        return 'Webtoon (Vertical)';
      case ReaderDirection.ltr:
        return 'Left to Right';
      case ReaderDirection.rtl:
        return 'Right to Left';
    }
  }
}

enum ReaderBackgroundColor {
  black,
  darkGrey,
  white;

  String get displayName {
    switch (this) {
      case ReaderBackgroundColor.black:
        return 'Black';
      case ReaderBackgroundColor.darkGrey:
        return 'Dark Grey';
      case ReaderBackgroundColor.white:
        return 'White';
    }
  }
}

enum ReaderScaleType {
  fitWidth,
  fitHeight,
  original;

  String get displayName {
    switch (this) {
      case ReaderScaleType.fitWidth:
        return 'Fit Width';
      case ReaderScaleType.fitHeight:
        return 'Fit Height';
      case ReaderScaleType.original:
        return 'Original Size';
    }
  }
}

enum ReaderTransition {
  slide,
  pageTurn;

  String get displayName {
    switch (this) {
      case ReaderTransition.slide:
        return 'Slide';
      case ReaderTransition.pageTurn:
        return 'Page Turn (Curl)';
    }
  }
}

enum ReaderPageLayout {
  single,
  doublePage,
  auto;

  String get displayName {
    switch (this) {
      case ReaderPageLayout.single:
        return 'Single Page';
      case ReaderPageLayout.doublePage:
        return 'Double Page';
      case ReaderPageLayout.auto:
        return 'Auto (Landscape)';
    }
  }
}

enum ReaderImageQuality {
  high,
  balanced,
  dataSaver;

  String get displayName {
    switch (this) {
      case ReaderImageQuality.high:
        return 'High (Original)';
      case ReaderImageQuality.balanced:
        return 'Balanced';
      case ReaderImageQuality.dataSaver:
        return 'Data Saver';
    }
  }

  int? get memCacheWidth {
    switch (this) {
      case ReaderImageQuality.high:
        return null;
      case ReaderImageQuality.balanced:
        return 1400;
      case ReaderImageQuality.dataSaver:
        return 900;
    }
  }

  int get maxWidthDiskCache {
    switch (this) {
      case ReaderImageQuality.high:
        return 2800;
      case ReaderImageQuality.balanced:
        return 1800;
      case ReaderImageQuality.dataSaver:
        return 1000;
    }
  }
}

class ReaderPrefState {
  final ReaderDirection direction;
  final ReaderBackgroundColor backgroundColor;
  final ReaderScaleType scaleType;
  final ReaderTransition transition;
  final ReaderPageLayout pageLayout;
  final bool doublePageShift;
  final double doublePageGap;
  final ReaderImageQuality imageQuality;
  final int preloadPagesCount;
  final bool showPageLoadingProgress;
  final double webtoonPageGap;
  final double webtoonMaxWidth;
  final bool seamlessChapterTransition;
  final double autoScrollSpeed;
  final bool showMiniStatus;
  final bool keepScreenOn;
  final bool tapToTurnPage;

  const ReaderPrefState({
    this.direction = ReaderDirection.webtoon,
    this.backgroundColor = ReaderBackgroundColor.black,
    this.scaleType = ReaderScaleType.fitWidth,
    this.transition = ReaderTransition.slide,
    this.pageLayout = ReaderPageLayout.single,
    this.doublePageShift = true,
    this.doublePageGap = 4.0,
    this.imageQuality = ReaderImageQuality.balanced,
    this.preloadPagesCount = 3,
    this.showPageLoadingProgress = true,
    this.webtoonPageGap = 0.0,
    this.webtoonMaxWidth = 820.0,
    this.seamlessChapterTransition = true,
    this.autoScrollSpeed = 1.0,
    this.showMiniStatus = true,
    this.keepScreenOn = true,
    this.tapToTurnPage = true,
  });

  ReaderPrefState copyWith({
    ReaderDirection? direction,
    ReaderBackgroundColor? backgroundColor,
    ReaderScaleType? scaleType,
    ReaderTransition? transition,
    ReaderPageLayout? pageLayout,
    bool? doublePageShift,
    double? doublePageGap,
    ReaderImageQuality? imageQuality,
    int? preloadPagesCount,
    bool? showPageLoadingProgress,
    double? webtoonPageGap,
    double? webtoonMaxWidth,
    bool? seamlessChapterTransition,
    double? autoScrollSpeed,
    bool? showMiniStatus,
    bool? keepScreenOn,
    bool? tapToTurnPage,
  }) {
    return ReaderPrefState(
      direction: direction ?? this.direction,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      scaleType: scaleType ?? this.scaleType,
      transition: transition ?? this.transition,
      pageLayout: pageLayout ?? this.pageLayout,
      doublePageShift: doublePageShift ?? this.doublePageShift,
      doublePageGap: doublePageGap ?? this.doublePageGap,
      imageQuality: imageQuality ?? this.imageQuality,
      preloadPagesCount: preloadPagesCount ?? this.preloadPagesCount,
      showPageLoadingProgress:
          showPageLoadingProgress ?? this.showPageLoadingProgress,
      webtoonPageGap: webtoonPageGap ?? this.webtoonPageGap,
      webtoonMaxWidth: webtoonMaxWidth ?? this.webtoonMaxWidth,
      seamlessChapterTransition:
          seamlessChapterTransition ?? this.seamlessChapterTransition,
      autoScrollSpeed: autoScrollSpeed ?? this.autoScrollSpeed,
      showMiniStatus: showMiniStatus ?? this.showMiniStatus,
      keepScreenOn: keepScreenOn ?? this.keepScreenOn,
      tapToTurnPage: tapToTurnPage ?? this.tapToTurnPage,
    );
  }

  PerformanceProfile get performanceProfile {
    for (final profile in PerformanceProfile.presets) {
      final value = withPerformanceProfile(profile);
      if (value.preloadPagesCount == preloadPagesCount &&
          value.imageQuality == imageQuality) return profile;
    }
    return PerformanceProfile.custom;
  }

  ReaderPrefState withPerformanceProfile(PerformanceProfile profile) =>
      switch (profile) {
        PerformanceProfile.efficient => copyWith(
          preloadPagesCount: 1,
          imageQuality: ReaderImageQuality.dataSaver,
        ),
        PerformanceProfile.balanced => copyWith(
          preloadPagesCount: 3,
          imageQuality: ReaderImageQuality.balanced,
        ),
        PerformanceProfile.performance => copyWith(
          preloadPagesCount: 6,
          imageQuality: ReaderImageQuality.high,
        ),
        PerformanceProfile.custom => this,
      };

  Map<String, dynamic> toJson() => {
    'direction': direction.name,
    'backgroundColor': backgroundColor.name,
    'scaleType': scaleType.name,
    'transition': transition.name,
    'pageLayout': pageLayout.name,
    'doublePageShift': doublePageShift,
    'doublePageGap': doublePageGap,
    'imageQuality': imageQuality.name,
    'preloadPagesCount': preloadPagesCount,
    'showPageLoadingProgress': showPageLoadingProgress,
    'webtoonPageGap': webtoonPageGap,
    'webtoonMaxWidth': webtoonMaxWidth,
    'seamlessChapterTransition': seamlessChapterTransition,
    'autoScrollSpeed': autoScrollSpeed,
    'showMiniStatus': showMiniStatus,
    'keepScreenOn': keepScreenOn,
    'tapToTurnPage': tapToTurnPage,
  };

  factory ReaderPrefState.fromJson(Map<String, dynamic> json) {
    return ReaderPrefState(
      direction: ReaderDirection.values.firstWhere(
        (e) => e.name == json['direction'],
        orElse: () => ReaderDirection.webtoon,
      ),
      backgroundColor: ReaderBackgroundColor.values.firstWhere(
        (e) => e.name == json['backgroundColor'],
        orElse: () => ReaderBackgroundColor.black,
      ),
      scaleType: ReaderScaleType.values.firstWhere(
        (e) => e.name == json['scaleType'],
        orElse: () => ReaderScaleType.fitWidth,
      ),
      transition: ReaderTransition.values.firstWhere(
        (e) => e.name == json['transition'],
        orElse: () => ReaderTransition.slide,
      ),
      pageLayout: ReaderPageLayout.values.firstWhere(
        (e) => e.name == json['pageLayout'],
        orElse: () => ReaderPageLayout.single,
      ),
      doublePageShift: json['doublePageShift'] as bool? ?? true,
      doublePageGap: (json['doublePageGap'] as num?)?.toDouble() ?? 4.0,
      imageQuality: ReaderImageQuality.values.firstWhere(
        (e) => e.name == json['imageQuality'],
        orElse: () => ReaderImageQuality.balanced,
      ),
      preloadPagesCount: (json['preloadPagesCount'] as num?)?.toInt() ?? 3,
      showPageLoadingProgress: json['showPageLoadingProgress'] as bool? ?? true,
      webtoonPageGap: (json['webtoonPageGap'] as num?)?.toDouble() ?? 0.0,
      webtoonMaxWidth: (json['webtoonMaxWidth'] as num?)?.toDouble() ?? 820.0,
      seamlessChapterTransition:
          json['seamlessChapterTransition'] as bool? ?? true,
      autoScrollSpeed: (json['autoScrollSpeed'] as num?)?.toDouble() ?? 1.0,
      showMiniStatus: json['showMiniStatus'] as bool? ?? true,
      keepScreenOn: json['keepScreenOn'] as bool? ?? true,
      tapToTurnPage: json['tapToTurnPage'] as bool? ?? true,
    );
  }
}

class ReaderPrefsNotifier extends Notifier<ReaderPrefState> {
  ReaderPrefsNotifier([this.mediaKey]);

  final String? mediaKey;
  String get _key => mediaKey == null
      ? 'reader_preferences'
      : 'reader_preferences:$mediaKey';
  late DebouncedPreferenceWriter _writer;

  SharedPreferences get _storage => ref.read(sharedPreferencesProvider);

  @override
  ReaderPrefState build() {
    final storage = _storage;
    _writer = DebouncedPreferenceWriter(storage, _key);
    ref.onDispose(_writer.flush);
    final defaults = mediaKey == null
        ? const ReaderPrefState()
        : ref.watch(readerPrefsProvider);
    final json = storage.getString(_key);
    if (json != null) {
      try {
        return ReaderPrefState.fromJson({
          ...defaults.toJson(),
          ...Map<String, dynamic>.from(jsonDecode(json) as Map),
        });
      } catch (_) {}
    }
    return defaults;
  }

  void updateDirection(ReaderDirection direction) {
    state = state.copyWith(direction: direction);
    _saveDb();
  }

  void updateBackgroundColor(ReaderBackgroundColor color) {
    state = state.copyWith(backgroundColor: color);
    _saveDb();
  }

  void updateScaleType(ReaderScaleType type) {
    state = state.copyWith(scaleType: type);
    _saveDb();
  }

  void updateTransition(ReaderTransition transition) {
    state = state.copyWith(transition: transition);
    _saveDb();
  }

  void updatePageLayout(ReaderPageLayout layout) {
    state = state.copyWith(pageLayout: layout);
    _saveDb();
  }

  void updateDoublePageShift(bool shift) {
    state = state.copyWith(doublePageShift: shift);
    _saveDb();
  }

  void updateDoublePageGap(double gap) {
    state = state.copyWith(doublePageGap: gap);
    _saveDb();
  }

  void updateImageQuality(ReaderImageQuality quality) {
    state = state.copyWith(imageQuality: quality);
    _saveDb();
  }

  void updatePreloadPagesCount(int count) {
    state = state.copyWith(preloadPagesCount: count);
    _saveDb();
  }

  void updateShowPageLoadingProgress(bool show) {
    state = state.copyWith(showPageLoadingProgress: show);
    _saveDb();
  }

  void updateWebtoonPageGap(double gap) {
    state = state.copyWith(webtoonPageGap: gap);
    _saveDb();
  }

  void updateWebtoonMaxWidth(double width) {
    state = state.copyWith(webtoonMaxWidth: width);
    _saveDb();
  }

  void updateSeamlessChapterTransition(bool enabled) {
    state = state.copyWith(seamlessChapterTransition: enabled);
    _saveDb();
  }

  void updateAutoScrollSpeed(double speed) {
    state = state.copyWith(autoScrollSpeed: speed.clamp(0.25, 4.0));
    _saveDb();
  }

  void updateShowMiniStatus(bool show) {
    state = state.copyWith(showMiniStatus: show);
    _saveDb();
  }

  void updateKeepScreenOn(bool keep) {
    state = state.copyWith(keepScreenOn: keep);
    _saveDb();
  }

  void updateTapToTurnPage(bool tap) {
    state = state.copyWith(tapToTurnPage: tap);
    _saveDb();
  }

  void applyPerformanceProfile(PerformanceProfile profile) {
    state = state.withPerformanceProfile(profile);
    _saveDb();
  }

  void reset() {
    _writer.cancel();
    if (mediaKey == null || !ref.read(securityPrefsProvider).incognitoMode) {
      _storage.remove(_key);
    }
    state = mediaKey == null
        ? const ReaderPrefState()
        : ref.read(readerPrefsProvider);
  }

  void _saveDb() {
    final values = state.toJson();
    if (mediaKey != null) {
      if (ref.read(securityPrefsProvider).incognitoMode) return;
      final defaults = ref.read(readerPrefsProvider).toJson();
      values.removeWhere((key, value) => defaults[key] == value);
    }
    _writer.schedule(jsonEncode(values));
  }
}

final readerPrefsProvider =
    NotifierProvider.autoDispose<ReaderPrefsNotifier, ReaderPrefState>(
      ReaderPrefsNotifier.new,
    );

final titleReaderPrefsProvider = NotifierProvider.autoDispose
    .family<ReaderPrefsNotifier, ReaderPrefState, String>(
      ReaderPrefsNotifier.new,
    );

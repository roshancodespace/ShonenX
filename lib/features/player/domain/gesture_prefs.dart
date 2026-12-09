enum CenterDoubleTapAction { togglePlayPause, toggleControls, none }

enum HoldSpeedZone { rightOnly, leftAndRight, anywhere }

class GesturePrefs {
  final double topMargin;
  final double bottomMargin;
  final double leftMargin;
  final double rightMargin;
  final double leftWidth;
  final double rightWidth;
  final double doubleTapWidth;
  final bool swapVolumeAndBrightness;
  final bool enableGestures;
  final bool enableHaptics;

  // Double-tap seek
  final bool enableDoubleTapSeek;
  final int seekForwardSeconds;
  final int seekBackwardSeconds;
  final int doubleTapTimeoutMs;
  final CenterDoubleTapAction centerDoubleTapAction;

  // Horizontal swipe seek
  final bool enableHorizontalSeek;
  final double horizontalSeekSensitivity;

  // Vertical swipe (brightness & volume)
  final bool enableBrightnessSwipe;
  final bool enableVolumeSwipe;
  final double brightnessSensitivity;
  final double volumeSensitivity;
  final bool restoreSystemVolumeOnExit;
  final bool restoreBrightnessOnExit;

  // Hold-to-speed (long press)
  final bool enableHoldSpeed;
  final HoldSpeedZone holdSpeedZone;
  final double defaultHoldSpeed;
  final bool enableHoldSpeedDragAdjust;
  final double holdSpeedStep;
  final double holdSpeedSensitivity;

  // Pinch-to-zoom (fit mode toggle)
  final bool enablePinchZoom;

  const GesturePrefs({
    this.topMargin = 0.05,
    this.bottomMargin = 0.05,
    this.leftMargin = 0.05,
    this.rightMargin = 0.05,
    this.leftWidth = 0.35,
    this.rightWidth = 0.35,
    this.doubleTapWidth = 0.35,
    this.swapVolumeAndBrightness = false,
    this.enableGestures = true,
    this.enableHaptics = true,
    this.enableDoubleTapSeek = true,
    this.seekForwardSeconds = 10,
    this.seekBackwardSeconds = 10,
    this.doubleTapTimeoutMs = 240,
    this.centerDoubleTapAction = CenterDoubleTapAction.togglePlayPause,
    this.enableHorizontalSeek = true,
    this.horizontalSeekSensitivity = 90.0,
    this.enableBrightnessSwipe = true,
    this.enableVolumeSwipe = true,
    this.brightnessSensitivity = 1.5,
    this.volumeSensitivity = 1.5,
    this.restoreSystemVolumeOnExit = true,
    this.restoreBrightnessOnExit = true,
    this.enableHoldSpeed = true,
    this.holdSpeedZone = HoldSpeedZone.rightOnly,
    this.defaultHoldSpeed = 2.0,
    this.enableHoldSpeedDragAdjust = true,
    this.holdSpeedStep = 0.25,
    this.holdSpeedSensitivity = 120.0,
    this.enablePinchZoom = true,
  });

  GesturePrefs copyWith({
    double? topMargin,
    double? bottomMargin,
    double? leftMargin,
    double? rightMargin,
    double? leftWidth,
    double? rightWidth,
    double? doubleTapWidth,
    bool? swapVolumeAndBrightness,
    bool? enableGestures,
    bool? enableHaptics,
    bool? enableDoubleTapSeek,
    int? seekForwardSeconds,
    int? seekBackwardSeconds,
    int? doubleTapTimeoutMs,
    CenterDoubleTapAction? centerDoubleTapAction,
    bool? enableHorizontalSeek,
    double? horizontalSeekSensitivity,
    bool? enableBrightnessSwipe,
    bool? enableVolumeSwipe,
    double? brightnessSensitivity,
    double? volumeSensitivity,
    bool? restoreSystemVolumeOnExit,
    bool? restoreBrightnessOnExit,
    bool? enableHoldSpeed,
    HoldSpeedZone? holdSpeedZone,
    double? defaultHoldSpeed,
    bool? enableHoldSpeedDragAdjust,
    double? holdSpeedStep,
    double? holdSpeedSensitivity,
    bool? enablePinchZoom,
  }) {
    return GesturePrefs(
      topMargin: topMargin ?? this.topMargin,
      bottomMargin: bottomMargin ?? this.bottomMargin,
      leftMargin: leftMargin ?? this.leftMargin,
      rightMargin: rightMargin ?? this.rightMargin,
      leftWidth: leftWidth ?? this.leftWidth,
      rightWidth: rightWidth ?? this.rightWidth,
      doubleTapWidth: doubleTapWidth ?? this.doubleTapWidth,
      swapVolumeAndBrightness:
          swapVolumeAndBrightness ?? this.swapVolumeAndBrightness,
      enableGestures: enableGestures ?? this.enableGestures,
      enableHaptics: enableHaptics ?? this.enableHaptics,
      enableDoubleTapSeek: enableDoubleTapSeek ?? this.enableDoubleTapSeek,
      seekForwardSeconds: seekForwardSeconds ?? this.seekForwardSeconds,
      seekBackwardSeconds: seekBackwardSeconds ?? this.seekBackwardSeconds,
      doubleTapTimeoutMs: doubleTapTimeoutMs ?? this.doubleTapTimeoutMs,
      centerDoubleTapAction:
          centerDoubleTapAction ?? this.centerDoubleTapAction,
      enableHorizontalSeek: enableHorizontalSeek ?? this.enableHorizontalSeek,
      horizontalSeekSensitivity:
          horizontalSeekSensitivity ?? this.horizontalSeekSensitivity,
      enableBrightnessSwipe:
          enableBrightnessSwipe ?? this.enableBrightnessSwipe,
      enableVolumeSwipe: enableVolumeSwipe ?? this.enableVolumeSwipe,
      brightnessSensitivity:
          brightnessSensitivity ?? this.brightnessSensitivity,
      volumeSensitivity: volumeSensitivity ?? this.volumeSensitivity,
      restoreSystemVolumeOnExit:
          restoreSystemVolumeOnExit ?? this.restoreSystemVolumeOnExit,
      restoreBrightnessOnExit:
          restoreBrightnessOnExit ?? this.restoreBrightnessOnExit,
      enableHoldSpeed: enableHoldSpeed ?? this.enableHoldSpeed,
      holdSpeedZone: holdSpeedZone ?? this.holdSpeedZone,
      defaultHoldSpeed: defaultHoldSpeed ?? this.defaultHoldSpeed,
      enableHoldSpeedDragAdjust:
          enableHoldSpeedDragAdjust ?? this.enableHoldSpeedDragAdjust,
      holdSpeedStep: holdSpeedStep ?? this.holdSpeedStep,
      holdSpeedSensitivity: holdSpeedSensitivity ?? this.holdSpeedSensitivity,
      enablePinchZoom: enablePinchZoom ?? this.enablePinchZoom,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'topMargin': topMargin,
      'bottomMargin': bottomMargin,
      'leftMargin': leftMargin,
      'rightMargin': rightMargin,
      'leftWidth': leftWidth,
      'rightWidth': rightWidth,
      'doubleTapWidth': doubleTapWidth,
      'swapVolumeAndBrightness': swapVolumeAndBrightness,
      'enableGestures': enableGestures,
      'enableHaptics': enableHaptics,
      'enableDoubleTapSeek': enableDoubleTapSeek,
      'seekForwardSeconds': seekForwardSeconds,
      'seekBackwardSeconds': seekBackwardSeconds,
      'doubleTapTimeoutMs': doubleTapTimeoutMs,
      'centerDoubleTapAction': centerDoubleTapAction.name,
      'enableHorizontalSeek': enableHorizontalSeek,
      'horizontalSeekSensitivity': horizontalSeekSensitivity,
      'enableBrightnessSwipe': enableBrightnessSwipe,
      'enableVolumeSwipe': enableVolumeSwipe,
      'brightnessSensitivity': brightnessSensitivity,
      'volumeSensitivity': volumeSensitivity,
      'restoreSystemVolumeOnExit': restoreSystemVolumeOnExit,
      'restoreBrightnessOnExit': restoreBrightnessOnExit,
      'enableHoldSpeed': enableHoldSpeed,
      'holdSpeedZone': holdSpeedZone.name,
      'defaultHoldSpeed': defaultHoldSpeed,
      'enableHoldSpeedDragAdjust': enableHoldSpeedDragAdjust,
      'holdSpeedStep': holdSpeedStep,
      'holdSpeedSensitivity': holdSpeedSensitivity,
      'enablePinchZoom': enablePinchZoom,
    };
  }

  factory GesturePrefs.fromMap(Map<String, dynamic> map) {
    return GesturePrefs(
      topMargin: (map['topMargin'] ?? 0.05).toDouble(),
      bottomMargin: (map['bottomMargin'] ?? 0.05).toDouble(),
      leftMargin: (map['leftMargin'] ?? 0.05).toDouble(),
      rightMargin: (map['rightMargin'] ?? 0.05).toDouble(),
      leftWidth: (map['leftWidth'] ?? 0.35).toDouble(),
      rightWidth: (map['rightWidth'] ?? 0.35).toDouble(),
      doubleTapWidth: (map['doubleTapWidth'] ?? 0.35).toDouble(),
      swapVolumeAndBrightness: map['swapVolumeAndBrightness'] ?? false,
      enableGestures: map['enableGestures'] ?? true,
      enableHaptics: map['enableHaptics'] ?? true,
      enableDoubleTapSeek: map['enableDoubleTapSeek'] ?? true,
      seekForwardSeconds: (map['seekForwardSeconds'] as num?)?.toInt() ?? 10,
      seekBackwardSeconds: (map['seekBackwardSeconds'] as num?)?.toInt() ?? 10,
      doubleTapTimeoutMs: (map['doubleTapTimeoutMs'] as num?)?.toInt() ?? 240,
      centerDoubleTapAction: CenterDoubleTapAction.values.firstWhere(
        (e) => e.name == map['centerDoubleTapAction'],
        orElse: () => CenterDoubleTapAction.togglePlayPause,
      ),
      enableHorizontalSeek: map['enableHorizontalSeek'] ?? true,
      horizontalSeekSensitivity:
          (map['horizontalSeekSensitivity'] ?? 90.0).toDouble(),
      enableBrightnessSwipe: map['enableBrightnessSwipe'] ?? true,
      enableVolumeSwipe: map['enableVolumeSwipe'] ?? true,
      brightnessSensitivity: (map['brightnessSensitivity'] ?? 1.5).toDouble(),
      volumeSensitivity: (map['volumeSensitivity'] ?? 1.5).toDouble(),
      restoreSystemVolumeOnExit: map['restoreSystemVolumeOnExit'] ?? true,
      restoreBrightnessOnExit: map['restoreBrightnessOnExit'] ?? true,
      enableHoldSpeed: map['enableHoldSpeed'] ?? true,
      holdSpeedZone: HoldSpeedZone.values.firstWhere(
        (e) => e.name == map['holdSpeedZone'],
        orElse: () => HoldSpeedZone.rightOnly,
      ),
      defaultHoldSpeed: (map['defaultHoldSpeed'] ?? 2.0).toDouble(),
      enableHoldSpeedDragAdjust: map['enableHoldSpeedDragAdjust'] ?? true,
      holdSpeedStep: (map['holdSpeedStep'] ?? 0.25).toDouble(),
      holdSpeedSensitivity: (map['holdSpeedSensitivity'] ?? 120.0).toDouble(),
      enablePinchZoom: map['enablePinchZoom'] ?? true,
    );
  }
}

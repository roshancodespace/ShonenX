import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

enum SubtitleEngineMode {
  auto,
  customOverlay,
  nativePlayer;

  String get label => switch (this) {
    SubtitleEngineMode.auto => 'Auto',
    SubtitleEngineMode.customOverlay => 'Overlay',
    SubtitleEngineMode.nativePlayer => 'Internal',
  };

  String get description => switch (this) {
    SubtitleEngineMode.auto =>
      'Uses the internal player for embedded tracks and the custom overlay for external tracks.',
    SubtitleEngineMode.customOverlay =>
      'Forces the custom overlay renderer for external subtitle tracks.',
    SubtitleEngineMode.nativePlayer =>
      'Forces the internal player renderer for all subtitle tracks.',
  };
}

class SubtitlePreset {
  final String id;
  final String name;
  final double fontSize;
  final int fontColor;
  final int backgroundColor;
  final int outlineColor;
  final bool bold;
  final double outlineSize;
  final int shadowColor;
  final double shadowBlur;
  final double padding;

  const SubtitlePreset({
    required this.id,
    required this.name,
    required this.fontSize,
    required this.fontColor,
    required this.backgroundColor,
    required this.outlineColor,
    required this.bold,
    required this.outlineSize,
    required this.shadowColor,
    required this.shadowBlur,
    required this.padding,
  });
}

const kSubtitlePresets = <SubtitlePreset>[
  SubtitlePreset(
    id: 'clean',
    name: 'Clean',
    fontSize: 1.0,
    fontColor: 0xFFFFFFFF,
    backgroundColor: 0x00000000,
    outlineColor: 0xFF000000,
    bold: true,
    outlineSize: 2.5,
    shadowColor: 0xB3000000,
    shadowBlur: 4.0,
    padding: 4.0,
  ),
  SubtitlePreset(
    id: 'classic_yellow',
    name: 'Classic Yellow',
    fontSize: 1.05,
    fontColor: 0xFFFFEB3B,
    backgroundColor: 0x00000000,
    outlineColor: 0xFF000000,
    bold: true,
    outlineSize: 2.8,
    shadowColor: 0xB3000000,
    shadowBlur: 4.0,
    padding: 4.0,
  ),
  SubtitlePreset(
    id: 'cinema_box',
    name: 'Cinema Box',
    fontSize: 1.0,
    fontColor: 0xFFFFFFFF,
    backgroundColor: 0xA6000000,
    outlineColor: 0x00000000,
    bold: false,
    outlineSize: 0.0,
    shadowColor: 0x00000000,
    shadowBlur: 0.0,
    padding: 6.0,
  ),
  SubtitlePreset(
    id: 'minimal_shadow',
    name: 'Minimal Shadow',
    fontSize: 1.0,
    fontColor: 0xFFF5F5F5,
    backgroundColor: 0x00000000,
    outlineColor: 0x00000000,
    bold: false,
    outlineSize: 0.0,
    shadowColor: 0xCC000000,
    shadowBlur: 6.0,
    padding: 4.0,
  ),
  SubtitlePreset(
    id: 'high_contrast',
    name: 'High Contrast',
    fontSize: 1.2,
    fontColor: 0xFFFFFFFF,
    backgroundColor: 0xCC000000,
    outlineColor: 0xFF000000,
    bold: true,
    outlineSize: 3.5,
    shadowColor: 0xFF000000,
    shadowBlur: 4.0,
    padding: 6.0,
  ),
];

class SubtitlePrefs {
  final SubtitleEngineMode engineMode;
  final double fontSize;
  final int fontColor;
  final int backgroundColor;
  final int outlineColor;
  final double bottomPadding;
  final bool bold;
  final bool italic;
  final bool underline;
  final double outlineSize;
  final int shadowColor;
  final double shadowOffsetX;
  final double shadowOffsetY;
  final double shadowBlur;
  final String fontFamily;
  final double letterSpacing;
  final double wordSpacing;
  final double lineHeight;
  final double padding;

  const SubtitlePrefs({
    this.engineMode = SubtitleEngineMode.auto,
    this.fontSize = 1.0,
    this.fontColor = 0xFFFFFFFF,
    this.backgroundColor = 0x00000000,
    this.outlineColor = 0xFF000000,
    this.bottomPadding = 24.0,
    this.bold = true,
    this.italic = false,
    this.underline = false,
    this.outlineSize = 2.5,
    this.shadowColor = 0xB3000000,
    this.shadowOffsetX = 0.0,
    this.shadowOffsetY = 1.5,
    this.shadowBlur = 4.0,
    this.fontFamily = 'Default',
    this.letterSpacing = 0.0,
    this.wordSpacing = 0.0,
    this.lineHeight = 1.2,
    this.padding = 4.0,
  });

  bool get useCustomSubtitle => engineMode != SubtitleEngineMode.nativePlayer;

  bool matchesPreset(SubtitlePreset p) =>
      fontSize == p.fontSize &&
      fontColor == p.fontColor &&
      backgroundColor == p.backgroundColor &&
      outlineColor == p.outlineColor &&
      bold == p.bold &&
      outlineSize == p.outlineSize &&
      shadowColor == p.shadowColor &&
      shadowBlur == p.shadowBlur &&
      padding == p.padding;

  SubtitlePrefs applyPreset(SubtitlePreset p) => copyWith(
    fontSize: p.fontSize,
    fontColor: p.fontColor,
    backgroundColor: p.backgroundColor,
    outlineColor: p.outlineColor,
    bold: p.bold,
    outlineSize: p.outlineSize,
    shadowColor: p.shadowColor,
    shadowBlur: p.shadowBlur,
    padding: p.padding,
  );

  SubtitlePrefs copyWith({
    SubtitleEngineMode? engineMode,
    bool? useCustomSubtitle,
    double? fontSize,
    int? fontColor,
    int? backgroundColor,
    int? outlineColor,
    double? bottomPadding,
    bool? bold,
    bool? italic,
    bool? underline,
    double? outlineSize,
    int? shadowColor,
    double? shadowOffsetX,
    double? shadowOffsetY,
    double? shadowBlur,
    String? fontFamily,
    double? letterSpacing,
    double? wordSpacing,
    double? lineHeight,
    double? padding,
  }) {
    return SubtitlePrefs(
      engineMode:
          engineMode ??
          (useCustomSubtitle == null
              ? this.engineMode
              : (useCustomSubtitle
                    ? SubtitleEngineMode.auto
                    : SubtitleEngineMode.nativePlayer)),
      fontSize: fontSize ?? this.fontSize,
      fontColor: fontColor ?? this.fontColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      outlineColor: outlineColor ?? this.outlineColor,
      bottomPadding: bottomPadding ?? this.bottomPadding,
      bold: bold ?? this.bold,
      italic: italic ?? this.italic,
      underline: underline ?? this.underline,
      outlineSize: outlineSize ?? this.outlineSize,
      shadowColor: shadowColor ?? this.shadowColor,
      shadowOffsetX: shadowOffsetX ?? this.shadowOffsetX,
      shadowOffsetY: shadowOffsetY ?? this.shadowOffsetY,
      shadowBlur: shadowBlur ?? this.shadowBlur,
      fontFamily: fontFamily ?? this.fontFamily,
      letterSpacing: letterSpacing ?? this.letterSpacing,
      wordSpacing: wordSpacing ?? this.wordSpacing,
      lineHeight: lineHeight ?? this.lineHeight,
      padding: padding ?? this.padding,
    );
  }

  factory SubtitlePrefs.fromMap(Map<String, dynamic> map) {
    double savedFontSize = map['fontSize']?.toDouble() ?? 1.0;
    // Migrate old huge percentage values to 1.0 multiplier
    if (savedFontSize > 5.0) {
      savedFontSize = 1.0;
    }

    final rawMode = map['engineMode']?.toString();
    final parsedMode = rawMode != null
        ? SubtitleEngineMode.values.firstWhere(
            (m) => m.name == rawMode,
            orElse: () => SubtitleEngineMode.auto,
          )
        : ((map['useCustomSubtitle'] ?? true)
              ? SubtitleEngineMode.auto
              : SubtitleEngineMode.nativePlayer);

    return SubtitlePrefs(
      engineMode: parsedMode,
      fontSize: savedFontSize.clamp(0.5, 3.0),
      fontColor: map['fontColor'] ?? 0xFFFFFFFF,
      backgroundColor: map['backgroundColor'] ?? 0x80000000,
      outlineColor: map['outlineColor'] ?? 0xFF000000,
      bottomPadding: map['bottomPadding']?.toDouble() ?? 20.0,
      bold: map['bold'] ?? true,
      italic: map['italic'] ?? false,
      underline: map['underline'] ?? false,
      outlineSize: map['outlineSize']?.toDouble() ?? 1.5,
      shadowColor: map['shadowColor'] ?? 0x00000000,
      shadowOffsetX: map['shadowOffsetX']?.toDouble() ?? 2.0,
      shadowOffsetY: map['shadowOffsetY']?.toDouble() ?? 2.0,
      shadowBlur: map['shadowBlur']?.toDouble() ?? 4.0,
      fontFamily: map['fontFamily'] ?? 'Default',
      letterSpacing: map['letterSpacing']?.toDouble() ?? 0.0,
      wordSpacing: map['wordSpacing']?.toDouble() ?? 0.0,
      lineHeight: map['lineHeight']?.toDouble() ?? 1.15,
      padding: map['padding']?.toDouble() ?? 8.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'engineMode': engineMode.name,
      'useCustomSubtitle': useCustomSubtitle,
      'fontSize': fontSize,
      'fontColor': fontColor,
      'backgroundColor': backgroundColor,
      'outlineColor': outlineColor,
      'bottomPadding': bottomPadding,
      'bold': bold,
      'italic': italic,
      'underline': underline,
      'outlineSize': outlineSize,
      'shadowColor': shadowColor,
      'shadowOffsetX': shadowOffsetX,
      'shadowOffsetY': shadowOffsetY,
      'shadowBlur': shadowBlur,
      'fontFamily': fontFamily,
      'letterSpacing': letterSpacing,
      'wordSpacing': wordSpacing,
      'lineHeight': lineHeight,
      'padding': padding,
    };
  }

  Color get color => Color(fontColor);
  Color get bg => Color(backgroundColor);
  Color get outline => Color(outlineColor);
  Color get shadow => Color(shadowColor);
}

double getResponsiveSubtitleSize(double screenWidth, double multiplier) {
  final baseSize = (14.0 + (screenWidth * 0.015)).clamp(16.0, 32.0);
  return baseSize * multiplier;
}

List<Shadow>? getSubtitleShadows(SubtitlePrefs prefs) {
  final shadows = <Shadow>[];

  // Drop Shadow
  if (prefs.shadowColor != 0x00000000 &&
      (prefs.shadowOffsetX != 0 ||
          prefs.shadowOffsetY != 0 ||
          prefs.shadowBlur != 0)) {
    shadows.add(
      Shadow(
        offset: Offset(prefs.shadowOffsetX, prefs.shadowOffsetY),
        blurRadius: prefs.shadowBlur,
        color: Color(prefs.shadowColor),
      ),
    );
  }

  return shadows.isEmpty ? null : shadows;
}

List<Shadow>? getSubtitleStrokeShadows(SubtitlePrefs prefs) {
  if (prefs.outlineColor == 0x00000000 || prefs.outlineSize <= 0) return null;

  final double strokeRadius = prefs.outlineSize * 1.2;
  final color = prefs.outline;
  final shadows = <Shadow>[];
  final int outerPoints = strokeRadius > 2.5 ? 24 : 16;
  for (int i = 0; i < outerPoints; i++) {
    final angle = (2 * math.pi * i) / outerPoints;
    shadows.add(
      Shadow(
        offset: Offset(
          strokeRadius * math.cos(angle),
          strokeRadius * math.sin(angle),
        ),
        blurRadius: 0,
        color: color,
      ),
    );
  }

  // Add an inner ring only when the outline is thick enough to need center filling.
  if (strokeRadius > 1.5) {
    final double innerRadius = strokeRadius * 0.5;
    final int innerPoints = outerPoints ~/ 2;
    for (int i = 0; i < innerPoints; i++) {
      final angle = (2 * math.pi * i) / innerPoints;
      shadows.add(
        Shadow(
          offset: Offset(
            innerRadius * math.cos(angle),
            innerRadius * math.sin(angle),
          ),
          blurRadius: 0,
          color: color,
        ),
      );
    }
  }

  return shadows.isEmpty ? null : shadows;
}

const kSubtitleFonts = [
  'Default',
  'Roboto',
  'Open Sans',
  'Lato',
  'Oswald',
  'Poppins',
  'Nunito',
  'Inter',
];

TextStyle getSubtitleTextStyle(SubtitlePrefs prefs, double responsiveFontSize) {
  final baseStyle = TextStyle(
    fontSize: responsiveFontSize,
    color: prefs.color,
    fontWeight: prefs.bold ? FontWeight.w700 : FontWeight.w500,
    fontStyle: prefs.italic ? FontStyle.italic : FontStyle.normal,
    decoration: prefs.underline
        ? TextDecoration.underline
        : TextDecoration.none,
    decorationColor: prefs.color,
    height: prefs.lineHeight,
    letterSpacing: prefs.letterSpacing,
    wordSpacing: prefs.wordSpacing,
    shadows: (prefs.outlineColor != 0x00000000 && prefs.outlineSize > 0)
        ? null
        : getSubtitleShadows(prefs),
  );

  if (prefs.fontFamily == 'Default') {
    return baseStyle;
  }
  try {
    final googleStyle = GoogleFonts.getFont(prefs.fontFamily);
    return baseStyle.copyWith(
      fontFamily: googleStyle.fontFamily,
      fontFamilyFallback: googleStyle.fontFamilyFallback,
    );
  } catch (_) {
    return baseStyle;
  }
}

TextStyle? getSubtitleStrokeStyle(
  SubtitlePrefs prefs,
  double responsiveFontSize,
) {
  if (prefs.outlineColor == 0x00000000 || prefs.outlineSize <= 0) return null;

  final baseStyle = TextStyle(
    fontSize: responsiveFontSize,
    fontWeight: prefs.bold ? FontWeight.w700 : FontWeight.w500,
    fontStyle: prefs.italic ? FontStyle.italic : FontStyle.normal,
    decoration: prefs.underline
        ? TextDecoration.underline
        : TextDecoration.none,
    decorationColor: prefs.outline,
    height: prefs.lineHeight,
    letterSpacing: prefs.letterSpacing,
    wordSpacing: prefs.wordSpacing,
    shadows: getSubtitleShadows(prefs),
    foreground: Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = prefs.outlineSize * 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = prefs.outline,
  );

  if (prefs.fontFamily == 'Default') {
    return baseStyle;
  }
  try {
    final googleStyle = GoogleFonts.getFont(prefs.fontFamily);
    return baseStyle.copyWith(
      fontFamily: googleStyle.fontFamily,
      fontFamilyFallback: googleStyle.fontFamilyFallback,
    );
  } catch (_) {
    return baseStyle;
  }
}

TextStyle getSubtitleStrokeStyleInShadowForm(
  SubtitlePrefs prefs,
  double responsiveFontSize,
) {
  final dropShadows = getSubtitleShadows(prefs) ?? [];
  final strokeShadows = getSubtitleStrokeShadows(prefs) ?? [];
  final combinedShadows = <Shadow>[...dropShadows, ...strokeShadows];

  final baseStyle = TextStyle(
    fontSize: responsiveFontSize,
    color: prefs.color,
    fontWeight: prefs.bold ? FontWeight.w700 : FontWeight.w500,
    fontStyle: prefs.italic ? FontStyle.italic : FontStyle.normal,
    decoration: prefs.underline
        ? TextDecoration.underline
        : TextDecoration.none,
    decorationColor: prefs.color,
    height: prefs.lineHeight,
    letterSpacing: prefs.letterSpacing,
    wordSpacing: prefs.wordSpacing,
    shadows: combinedShadows.isEmpty ? null : combinedShadows,
    backgroundColor: Color(prefs.backgroundColor),
  );

  if (prefs.fontFamily == 'Default') {
    return baseStyle;
  }
  try {
    final googleStyle = GoogleFonts.getFont(prefs.fontFamily);
    return baseStyle.copyWith(
      fontFamily: googleStyle.fontFamily,
      fontFamilyFallback: googleStyle.fontFamilyFallback,
    );
  } catch (_) {
    return baseStyle;
  }
}

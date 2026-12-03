import 'dart:convert';

import 'package:flutter/foundation.dart';

enum ShellLayoutMode {
  floating('Floating'),
  docked('Docked'),
  hug('M3 Hug');

  final String label;
  const ShellLayoutMode(this.label);
}

enum ShellStyle {
  material('Material'),
  materialPill('Material Pill'),
  frosted('Frosted'),
  liquidGlass('Liquid Glass'),
  minimal('Minimal'),
  classic('Classic');

  final String label;
  const ShellStyle(this.label);
}

enum ShellEdge {
  auto('Auto'),
  top('Top'),
  bottom('Bottom'),
  left('Left'),
  right('Right');

  final String label;
  const ShellEdge(this.label);

  bool get isHorizontal => this == top || this == bottom;
  bool get isVertical => this == left || this == right;

  /// Resolves [ShellEdge.auto] to a concrete edge based on screen form factor.
  ShellEdge resolve({
    required bool isDesktop,
    ShellEdge mobileEdge = ShellEdge.bottom,
    ShellEdge desktopEdge = ShellEdge.left,
  }) {
    if (this != auto) return this;
    return isDesktop ? desktopEdge : mobileEdge;
  }
}

enum ShellModule {
  logo('Logo'),
  profile('Profile'),
  greeting('Greeting'),
  destinations('Navigation'),
  downloads('Downloads'),
  selectables('Media Switcher'),
  actions('Actions'),
  spacer('Spacer'),
  stackBreak('New Row');

  final String label;
  const ShellModule(this.label);

  bool get isBreak => this == spacer || this == stackBreak;
}

enum ShellBarAlignment {
  start('Start'),
  center('Center'),
  end('End'),
  spaceBetween('Spread');

  final String label;
  const ShellBarAlignment(this.label);
}

enum ShellStackMode {
  auto('Auto'),
  row('Inline'),
  stack('Stacked');

  final String label;
  const ShellStackMode(this.label);
}

enum ShellNavLabelMode {
  selected('Selected'),
  always('Always'),
  hidden('Icons Only');

  final String label;
  const ShellNavLabelMode(this.label);
}

class ShellBarConfig {
  final bool enabled;
  final ShellEdge edge;
  final List<ShellModule> modules;
  final ShellBarAlignment alignment;
  final ShellStackMode stackMode;
  final double thickness;

  const ShellBarConfig({
    this.enabled = true,
    required this.edge,
    required this.modules,
    this.alignment = ShellBarAlignment.spaceBetween,
    this.stackMode = ShellStackMode.auto,
    this.thickness = 56.0,
  });

  bool has(ShellModule module) => modules.contains(module);

  ShellBarConfig copyWith({
    bool? enabled,
    ShellEdge? edge,
    List<ShellModule>? modules,
    ShellBarAlignment? alignment,
    ShellStackMode? stackMode,
    double? thickness,
  }) {
    return ShellBarConfig(
      enabled: enabled ?? this.enabled,
      edge: edge ?? this.edge,
      modules: modules ?? this.modules,
      alignment: alignment ?? this.alignment,
      stackMode: stackMode ?? this.stackMode,
      thickness: thickness ?? this.thickness,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ShellBarConfig &&
          enabled == other.enabled &&
          edge == other.edge &&
          alignment == other.alignment &&
          stackMode == other.stackMode &&
          thickness == other.thickness &&
          listEquals(modules, other.modules);

  @override
  int get hashCode => Object.hash(
    enabled,
    edge,
    alignment,
    stackMode,
    thickness,
    Object.hashAll(modules),
  );

  Map<String, dynamic> toJson() => {
    'enabled': enabled,
    'edge': edge.name,
    'modules': modules.map((m) => m.name).toList(),
    'alignment': alignment.name,
    'stackMode': stackMode.name,
    'thickness': thickness,
  };

  String encode() => jsonEncode(toJson());

  factory ShellBarConfig.fromJson(Map<String, dynamic> map) {
    final modulesRaw = (map['modules'] as List<dynamic>?) ?? const [];
    return ShellBarConfig(
      enabled: map['enabled'] as bool? ?? true,
      edge: _enumByName(
        ShellEdge.values,
        map['edge'] as String?,
        ShellEdge.auto,
      ),
      modules: modulesRaw
          .map((e) => _nullableEnumByName(ShellModule.values, e as String?))
          .whereType<ShellModule>()
          .toList(),
      alignment: _enumByName(
        ShellBarAlignment.values,
        map['alignment'] as String?,
        ShellBarAlignment.spaceBetween,
      ),
      stackMode: _enumByName(
        ShellStackMode.values,
        map['stackMode'] as String?,
        ShellStackMode.auto,
      ),
      thickness: ((map['thickness'] as num?)?.toDouble() ?? 56.0).clamp(
        42.0,
        80.0,
      ),
    );
  }

  static ShellBarConfig? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;

    if (raw.startsWith('{')) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        return ShellBarConfig.fromJson(map);
      } catch (_) {
        return null;
      }
    }

    // Legacy pipe-delimited format fallback
    final parts = raw.split('|');
    if (parts.length < 3) return null;
    return ShellBarConfig(
      enabled: parts[0] == '1',
      edge: _enumByName(ShellEdge.values, parts[1], ShellEdge.auto),
      modules: parts[2]
          .split(',')
          .where((s) => s.isNotEmpty)
          .map((name) => _nullableEnumByName(ShellModule.values, name))
          .whereType<ShellModule>()
          .toList(),
      alignment: parts.length >= 4
          ? _enumByName(
              ShellBarAlignment.values,
              parts[3],
              ShellBarAlignment.spaceBetween,
            )
          : ShellBarAlignment.spaceBetween,
      stackMode: parts.length >= 5
          ? _enumByName(ShellStackMode.values, parts[4], ShellStackMode.auto)
          : ShellStackMode.auto,
    );
  }
}

T _enumByName<T extends Enum>(List<T> values, String? name, T fallback) {
  if (name == null) return fallback;
  return values.where((e) => e.name == name).firstOrNull ?? fallback;
}

T? _nullableEnumByName<T extends Enum>(List<T> values, String? name) {
  if (name == null) return null;
  return values.where((e) => e.name == name).firstOrNull;
}

class ShellPrefs {
  final ShellLayoutMode layoutMode;
  final ShellStyle style;
  final ShellNavLabelMode navLabelMode;
  final double hugCurveRadius;
  final Set<int> secondaryBranches;
  final ShellBarConfig primaryBar;
  final ShellBarConfig secondaryBar;

  static const defaultPrimaryBar = ShellBarConfig(
    enabled: true,
    edge: ShellEdge.auto,
    modules: [ShellModule.destinations, ShellModule.downloads],
  );

  static const defaultSecondaryBar = ShellBarConfig(
    enabled: true,
    edge: ShellEdge.top,
    modules: [
      ShellModule.profile,
      ShellModule.greeting,
      ShellModule.spacer,
      ShellModule.selectables,
      ShellModule.spacer,
      ShellModule.actions,
    ],
  );

  const ShellPrefs({
    this.layoutMode = ShellLayoutMode.floating,
    this.style = ShellStyle.materialPill,
    this.navLabelMode = ShellNavLabelMode.selected,
    this.hugCurveRadius = 18.0,
    this.secondaryBranches = const {0, 1, 2},
    this.primaryBar = defaultPrimaryBar,
    this.secondaryBar = defaultSecondaryBar,
  });

  bool showsSecondaryOn(int branchIndex) =>
      secondaryBar.enabled && secondaryBranches.contains(branchIndex);

  ShellBarConfig barAt(int index) => index == 0 ? primaryBar : secondaryBar;

  ShellPrefs updateBar(int index, ShellBarConfig bar) =>
      index == 0 ? copyWith(primaryBar: bar) : copyWith(secondaryBar: bar);

  ShellPrefs copyWith({
    ShellLayoutMode? layoutMode,
    ShellStyle? style,
    ShellNavLabelMode? navLabelMode,
    double? hugCurveRadius,
    Set<int>? secondaryBranches,
    ShellBarConfig? primaryBar,
    ShellBarConfig? secondaryBar,
  }) {
    return ShellPrefs(
      layoutMode: layoutMode ?? this.layoutMode,
      style: style ?? this.style,
      navLabelMode: navLabelMode ?? this.navLabelMode,
      hugCurveRadius: hugCurveRadius ?? this.hugCurveRadius,
      secondaryBranches: secondaryBranches ?? this.secondaryBranches,
      primaryBar: primaryBar ?? this.primaryBar,
      secondaryBar: secondaryBar ?? this.secondaryBar,
    );
  }

  Map<String, dynamic> toJson() => {
    'layoutMode': layoutMode.name,
    'style': style.name,
    'navLabelMode': navLabelMode.name,
    'hugCurveRadius': hugCurveRadius,
    'secondaryBranches': secondaryBranches.toList(),
    'primaryBar': primaryBar.toJson(),
    'secondaryBar': secondaryBar.toJson(),
  };

  factory ShellPrefs.fromJson(Map<String, dynamic> map) {
    return ShellPrefs(
      layoutMode: _enumByName(
        ShellLayoutMode.values,
        map['layoutMode'] as String?,
        ShellLayoutMode.floating,
      ),
      style: _enumByName(
        ShellStyle.values,
        map['style'] as String?,
        ShellStyle.materialPill,
      ),
      navLabelMode: _enumByName(
        ShellNavLabelMode.values,
        map['navLabelMode'] as String?,
        ShellNavLabelMode.selected,
      ),
      hugCurveRadius: ((map['hugCurveRadius'] as num?)?.toDouble() ?? 18.0)
          .clamp(6.0, 28.0),
      secondaryBranches: (map['secondaryBranches'] is List)
          ? (map['secondaryBranches'] as List)
                .whereType<num>()
                .map((e) => e.toInt())
                .toSet()
          : const {0, 1, 2},
      primaryBar: map['primaryBar'] is Map<String, dynamic>
          ? ShellBarConfig.fromJson(map['primaryBar'] as Map<String, dynamic>)
          : ShellPrefs.defaultPrimaryBar,
      secondaryBar: map['secondaryBar'] is Map<String, dynamic>
          ? ShellBarConfig.fromJson(map['secondaryBar'] as Map<String, dynamic>)
          : ShellPrefs.defaultSecondaryBar,
    );
  }
}

class ShellPreset {
  final String id;
  final String label;
  final String subtitle;
  final ShellLayoutMode layoutMode;
  final ShellStyle style;
  final Set<int> secondaryBranches;
  final ShellBarConfig primaryBar;
  final ShellBarConfig secondaryBar;

  const ShellPreset({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.layoutMode,
    required this.style,
    required this.secondaryBranches,
    required this.primaryBar,
    required this.secondaryBar,
  });

  bool matches(ShellPrefs prefs) =>
      prefs.layoutMode == layoutMode &&
      prefs.style == style &&
      prefs.primaryBar == primaryBar &&
      prefs.secondaryBar == secondaryBar &&
      setEquals(prefs.secondaryBranches, secondaryBranches);

  static const _mobilePrimary = ShellBarConfig(
    enabled: true,
    edge: ShellEdge.bottom,
    modules: [
      ShellModule.destinations,
      ShellModule.downloads,
      ShellModule.stackBreak,
      ShellModule.selectables,
    ],
  );

  static const _mobileSecondary = ShellBarConfig(
    enabled: true,
    edge: ShellEdge.top,
    modules: [
      ShellModule.profile,
      ShellModule.greeting,
      ShellModule.spacer,
      ShellModule.actions,
    ],
  );

  static const _desktopPrimary = ShellBarConfig(
    enabled: true,
    edge: ShellEdge.left,
    modules: [ShellModule.destinations, ShellModule.downloads],
  );

  static const _desktopSecondary = ShellBarConfig(
    enabled: true,
    edge: ShellEdge.top,
    modules: [
      ShellModule.profile,
      ShellModule.greeting,
      ShellModule.spacer,
      ShellModule.selectables,
      ShellModule.spacer,
      ShellModule.actions,
    ],
  );

  static List<ShellPreset> forWidth(double width) =>
      width >= 900 ? desktopPresets : mobilePresets;

  static const List<ShellPreset> mobilePresets = [
    ShellPreset(
      id: 'mobile_default',
      label: 'Default',
      subtitle: 'Floating bottom nav + compact top header',
      layoutMode: ShellLayoutMode.floating,
      style: ShellStyle.materialPill,
      secondaryBranches: {0, 1, 2},
      primaryBar: _mobilePrimary,
      secondaryBar: _mobileSecondary,
    ),
    ShellPreset(
      id: 'mobile_dashboard',
      label: 'Dashboard',
      subtitle: 'Docked bottom bar + persistent header',
      layoutMode: ShellLayoutMode.docked,
      style: ShellStyle.material,
      secondaryBranches: {0, 1, 2, 3},
      primaryBar: _mobilePrimary,
      secondaryBar: _mobileSecondary,
    ),
    ShellPreset(
      id: 'mobile_m3_hug',
      label: 'M3 Hug',
      subtitle: 'Edge-hugging bottom & top islands',
      layoutMode: ShellLayoutMode.hug,
      style: ShellStyle.materialPill,
      secondaryBranches: {0, 1, 2},
      primaryBar: _mobilePrimary,
      secondaryBar: _mobileSecondary,
    ),
    ShellPreset(
      id: 'mobile_single_bar',
      label: 'Single Bar',
      subtitle: 'Compact bottom bar with profile, nav & menu',
      layoutMode: ShellLayoutMode.floating,
      style: ShellStyle.materialPill,
      secondaryBranches: {0, 1, 2},
      primaryBar: ShellBarConfig(
        enabled: true,
        edge: ShellEdge.bottom,
        modules: [
          ShellModule.profile,
          ShellModule.destinations,
          ShellModule.downloads,
          ShellModule.selectables,
          ShellModule.actions,
        ],
      ),
      secondaryBar: ShellBarConfig(
        enabled: false,
        edge: ShellEdge.top,
        modules: [],
      ),
    ),
    ShellPreset(
      id: 'mobile_frosted',
      label: 'Frosted Glass',
      subtitle: 'Translucent blur across floating bars',
      layoutMode: ShellLayoutMode.floating,
      style: ShellStyle.frosted,
      secondaryBranches: {0, 1, 2},
      primaryBar: _mobilePrimary,
      secondaryBar: _mobileSecondary,
    ),
    ShellPreset(
      id: 'mobile_minimal',
      label: 'Minimal',
      subtitle: 'Clean compact bar with dot indicator',
      layoutMode: ShellLayoutMode.floating,
      style: ShellStyle.minimal,
      secondaryBranches: {0, 1, 2},
      primaryBar: _mobilePrimary,
      secondaryBar: _mobileSecondary,
    ),
  ];

  static const List<ShellPreset> desktopPresets = [
    ShellPreset(
      id: 'desktop_default',
      label: 'Default',
      subtitle: 'Floating left rail + full top header',
      layoutMode: ShellLayoutMode.floating,
      style: ShellStyle.materialPill,
      secondaryBranches: {0, 1, 2},
      primaryBar: _desktopPrimary,
      secondaryBar: _desktopSecondary,
    ),
    ShellPreset(
      id: 'desktop_dashboard',
      label: 'Dashboard',
      subtitle: 'Docked rail + persistent header on all tabs',
      layoutMode: ShellLayoutMode.docked,
      style: ShellStyle.material,
      secondaryBranches: {0, 1, 2, 3},
      primaryBar: _desktopPrimary,
      secondaryBar: _desktopSecondary,
    ),
    ShellPreset(
      id: 'desktop_m3_hug',
      label: 'M3 Hug',
      subtitle: 'Edge-hugging rail & header with concave fillets',
      layoutMode: ShellLayoutMode.hug,
      style: ShellStyle.materialPill,
      secondaryBranches: {0, 1, 2},
      primaryBar: _desktopPrimary,
      secondaryBar: _desktopSecondary,
    ),
    ShellPreset(
      id: 'desktop_single_bar',
      label: 'Single Bar',
      subtitle: 'One unified left rail with profile, nav & menu',
      layoutMode: ShellLayoutMode.floating,
      style: ShellStyle.materialPill,
      secondaryBranches: {0, 1, 2},
      primaryBar: ShellBarConfig(
        enabled: true,
        edge: ShellEdge.left,
        modules: [
          ShellModule.profile,
          ShellModule.destinations,
          ShellModule.downloads,
          ShellModule.selectables,
          ShellModule.actions,
        ],
      ),
      secondaryBar: ShellBarConfig(
        enabled: false,
        edge: ShellEdge.top,
        modules: [],
      ),
    ),
    ShellPreset(
      id: 'desktop_frosted',
      label: 'Frosted Glass',
      subtitle: 'Translucent blur across floating rail & header',
      layoutMode: ShellLayoutMode.floating,
      style: ShellStyle.frosted,
      secondaryBranches: {0, 1, 2},
      primaryBar: _desktopPrimary,
      secondaryBar: _desktopSecondary,
    ),
    ShellPreset(
      id: 'desktop_minimal',
      label: 'Minimal',
      subtitle: 'Clean compact rail with dot indicator',
      layoutMode: ShellLayoutMode.floating,
      style: ShellStyle.minimal,
      secondaryBranches: {0, 1, 2},
      primaryBar: _desktopPrimary,
      secondaryBar: ShellBarConfig(
        enabled: true,
        edge: ShellEdge.top,
        modules: [
          ShellModule.profile,
          ShellModule.spacer,
          ShellModule.selectables,
          ShellModule.spacer,
          ShellModule.actions,
        ],
      ),
    ),
  ];

  static const List<ShellPreset> presets = mobilePresets;
}

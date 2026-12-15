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
  expressive('Expressive'),
  tonal('Tonal'),
  frosted('Frosted'),
  liquidGlass('Liquid Glass'),
  outlined('Outlined'),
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

  ShellEdge resolve({
    required bool isDesktop,
    ShellEdge mobileEdge = ShellEdge.bottom,
    ShellEdge desktopEdge = ShellEdge.left,
  }) {
    if (this != auto) return this;
    return isDesktop ? desktopEdge : mobileEdge;
  }
}

enum ShellItem {
  logo('Logo'),
  profile('Profile'),
  greeting('Greeting'),
  navGroup('Navigation'),
  selectables('Media Switcher'),
  actions('Actions'),
  settings('Settings'),
  divider('Divider');

  final String label;
  const ShellItem(this.label);

  bool get isRepeatable => this == divider;
}

enum ShellIndicatorStyle {
  pill('Pill'),
  dot('Dot'),
  outline('Outline');

  final String label;
  const ShellIndicatorStyle(this.label);
}

enum ShellBarAlignment {
  start('Start'),
  center('Center'),
  end('End'),
  spaceBetween('Spread');

  final String label;
  const ShellBarAlignment(this.label);
}

enum ShellNavLabelMode {
  selected('Selected'),
  always('Always'),
  hidden('Icons Only');

  final String label;
  const ShellNavLabelMode(this.label);
}

class ShellContainer {
  final List<ShellItem> items;
  final ShellStyle? styleOverride;
  final double? cornerRadius;
  final double? itemSpacing;
  final bool breakBefore;

  const ShellContainer({
    required this.items,
    this.styleOverride,
    this.cornerRadius,
    this.itemSpacing,
    this.breakBefore = false,
  });

  bool has(ShellItem item) => items.contains(item);

  ShellContainer copyWith({
    List<ShellItem>? items,
    ShellStyle? styleOverride,
    bool clearStyleOverride = false,
    double? cornerRadius,
    bool clearCornerRadius = false,
    double? itemSpacing,
    bool clearItemSpacing = false,
    bool? breakBefore,
  }) => ShellContainer(
    items: items ?? this.items,
    styleOverride: clearStyleOverride
        ? null
        : (styleOverride ?? this.styleOverride),
    cornerRadius: clearCornerRadius
        ? null
        : (cornerRadius ?? this.cornerRadius),
    itemSpacing: clearItemSpacing ? null : (itemSpacing ?? this.itemSpacing),
    breakBefore: breakBefore ?? this.breakBefore,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ShellContainer &&
          styleOverride == other.styleOverride &&
          cornerRadius == other.cornerRadius &&
          itemSpacing == other.itemSpacing &&
          breakBefore == other.breakBefore &&
          listEquals(items, other.items);

  @override
  int get hashCode => Object.hash(
    styleOverride,
    cornerRadius,
    itemSpacing,
    breakBefore,
    Object.hashAll(items),
  );

  Map<String, dynamic> toJson() => {
    'items': items.map((e) => e.name).toList(),
    if (styleOverride != null) 'styleOverride': styleOverride!.name,
    if (cornerRadius != null) 'cornerRadius': cornerRadius,
    if (itemSpacing != null) 'itemSpacing': itemSpacing,
    if (breakBefore) 'breakBefore': true,
  };

  factory ShellContainer.fromJson(Map<String, dynamic> map) {
    final raw = (map['items'] as List<dynamic>?) ?? const [];
    return ShellContainer(
      items: raw
          .map((e) => _nullableEnumByName(ShellItem.values, e as String?))
          .whereType<ShellItem>()
          .toList(),
      styleOverride: _nullableEnumByName(
        ShellStyle.values,
        map['styleOverride'] as String?,
      ),
      cornerRadius: (map['cornerRadius'] as num?)?.toDouble(),
      itemSpacing: (map['itemSpacing'] as num?)?.toDouble(),
      breakBefore: map['breakBefore'] as bool? ?? false,
    );
  }
}

class ShellBarConfig {
  final bool enabled;
  final ShellEdge edge;
  final List<ShellContainer> containers;
  final ShellBarAlignment alignment;
  final double thickness;

  const ShellBarConfig({
    this.enabled = true,
    required this.edge,
    required this.containers,
    this.alignment = ShellBarAlignment.spaceBetween,
    this.thickness = 56.0,
  });

  bool has(ShellItem item) => containers.any((c) => c.has(item));

  ShellBarConfig copyWith({
    bool? enabled,
    ShellEdge? edge,
    List<ShellContainer>? containers,
    ShellBarAlignment? alignment,
    double? thickness,
  }) {
    return ShellBarConfig(
      enabled: enabled ?? this.enabled,
      edge: edge ?? this.edge,
      containers: containers ?? this.containers,
      alignment: alignment ?? this.alignment,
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
          thickness == other.thickness &&
          listEquals(containers, other.containers);

  @override
  int get hashCode => Object.hash(
    enabled,
    edge,
    alignment,
    thickness,
    Object.hashAll(containers),
  );

  Map<String, dynamic> toJson() => {
    'enabled': enabled,
    'edge': edge.name,
    'containers': containers.map((c) => c.toJson()).toList(),
    'alignment': alignment.name,
    'thickness': thickness,
  };

  String encode() => jsonEncode(toJson());

  factory ShellBarConfig.fromJson(Map<String, dynamic> map) {
    final containersRaw = map['containers'] as List<dynamic>?;
    final containers = containersRaw != null
        ? containersRaw
              .whereType<Map<String, dynamic>>()
              .map(ShellContainer.fromJson)
              .where((c) => c.items.isNotEmpty)
              .toList()
        : _migrateLegacyModules((map['modules'] as List<dynamic>?) ?? const []);

    return ShellBarConfig(
      enabled: map['enabled'] as bool? ?? true,
      edge: _enumByName(
        ShellEdge.values,
        map['edge'] as String?,
        ShellEdge.auto,
      ),
      containers: containers,
      alignment: _enumByName(
        ShellBarAlignment.values,
        map['alignment'] as String?,
        ShellBarAlignment.spaceBetween,
      ),
      thickness: ((map['thickness'] as num?)?.toDouble() ?? 56.0).clamp(
        42.0,
        80.0,
      ),
    );
  }

  static ShellBarConfig? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    if (!raw.startsWith('{')) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return ShellBarConfig.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  static List<ShellContainer> _migrateLegacyModules(List<dynamic> raw) {
    final result = <ShellContainer>[];
    var current = <ShellItem>[];

    void flush() {
      if (current.isNotEmpty) {
        result.add(ShellContainer(items: current));
        current = <ShellItem>[];
      }
    }

    for (final entry in raw) {
      final name = entry as String?;
      if (name == 'spacer' || name == 'stackBreak') {
        flush();
      } else if (name == 'destinations') {
        current.add(ShellItem.navGroup);
      } else if (name != 'downloads') {
        final item = _nullableEnumByName(ShellItem.values, name);
        if (item != null) current.add(item);
      }
    }
    flush();
    return result;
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
  final ShellIndicatorStyle indicatorStyle;
  final double hugCurveRadius;
  final Set<int> secondaryBranches;
  final Set<int> hiddenNavBranches;
  final List<int> navOrder;
  final ShellBarConfig primaryBar;
  final ShellBarConfig secondaryBar;

  static const defaultNavOrder = [0, 1, 2, 3];

  static const defaultPrimaryBar = ShellBarConfig(
    enabled: true,
    edge: ShellEdge.auto,
    containers: [
      ShellContainer(items: [ShellItem.navGroup]),
    ],
  );

  static const defaultSecondaryBar = ShellBarConfig(
    enabled: true,
    edge: ShellEdge.top,
    thickness: 48.0,
    containers: [
      ShellContainer(items: [ShellItem.profile, ShellItem.greeting]),
      ShellContainer(items: [ShellItem.selectables]),
      ShellContainer(items: [ShellItem.actions]),
    ],
  );

  const ShellPrefs({
    this.layoutMode = ShellLayoutMode.floating,
    this.style = ShellStyle.materialPill,
    this.navLabelMode = ShellNavLabelMode.selected,
    this.indicatorStyle = ShellIndicatorStyle.pill,
    this.hugCurveRadius = 18.0,
    this.secondaryBranches = const {0, 1, 2, 3},
    this.hiddenNavBranches = const {},
    this.navOrder = defaultNavOrder,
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
    ShellIndicatorStyle? indicatorStyle,
    double? hugCurveRadius,
    Set<int>? secondaryBranches,
    Set<int>? hiddenNavBranches,
    List<int>? navOrder,
    ShellBarConfig? primaryBar,
    ShellBarConfig? secondaryBar,
  }) {
    return ShellPrefs(
      layoutMode: layoutMode ?? this.layoutMode,
      style: style ?? this.style,
      navLabelMode: navLabelMode ?? this.navLabelMode,
      indicatorStyle: indicatorStyle ?? this.indicatorStyle,
      hugCurveRadius: hugCurveRadius ?? this.hugCurveRadius,
      secondaryBranches: secondaryBranches ?? this.secondaryBranches,
      hiddenNavBranches: hiddenNavBranches ?? this.hiddenNavBranches,
      navOrder: navOrder ?? this.navOrder,
      primaryBar: primaryBar ?? this.primaryBar,
      secondaryBar: secondaryBar ?? this.secondaryBar,
    );
  }

  Map<String, dynamic> toJson() => {
    'layoutMode': layoutMode.name,
    'style': style.name,
    'navLabelMode': navLabelMode.name,
    'indicatorStyle': indicatorStyle.name,
    'hugCurveRadius': hugCurveRadius,
    'secondaryBranches': secondaryBranches.toList(),
    'hiddenNavBranches': hiddenNavBranches.toList(),
    'navOrder': navOrder,
    'primaryBar': primaryBar.toJson(),
    'secondaryBar': secondaryBar.toJson(),
  };

  factory ShellPrefs.fromJson(Map<String, dynamic> map) {
    final rawOrder = (map['navOrder'] is List)
        ? (map['navOrder'] as List)
              .whereType<num>()
              .map((e) => e.toInt())
              .where((i) => i >= 0 && i <= 3)
              .toSet()
              .toList()
        : <int>[];
    for (final d in defaultNavOrder) {
      if (!rawOrder.contains(d)) rawOrder.add(d);
    }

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
      indicatorStyle: _enumByName(
        ShellIndicatorStyle.values,
        map['indicatorStyle'] as String?,
        ShellIndicatorStyle.pill,
      ),
      hugCurveRadius: ((map['hugCurveRadius'] as num?)?.toDouble() ?? 18.0)
          .clamp(6.0, 28.0),
      secondaryBranches: (map['secondaryBranches'] is List)
          ? (map['secondaryBranches'] as List)
                .whereType<num>()
                .map((e) => e.toInt())
                .toSet()
          : const {0, 1, 2},
      hiddenNavBranches: (map['hiddenNavBranches'] is List)
          ? (map['hiddenNavBranches'] as List)
                .whereType<num>()
                .map((e) => e.toInt())
                .toSet()
          : const {},
      navOrder: rawOrder,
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
    containers: [
      ShellContainer(items: [ShellItem.selectables]),
      ShellContainer(items: [ShellItem.navGroup], breakBefore: true),
    ],
  );

  static const _mobileSecondary = ShellBarConfig(
    enabled: true,
    edge: ShellEdge.top,
    thickness: 48.0,
    containers: [
      ShellContainer(items: [ShellItem.profile, ShellItem.greeting]),
      ShellContainer(items: [ShellItem.actions]),
    ],
  );

  static const _desktopPrimary = ShellBarConfig(
    enabled: true,
    edge: ShellEdge.left,
    containers: [
      ShellContainer(items: [ShellItem.navGroup]),
    ],
  );

  static const _desktopSecondary = ShellBarConfig(
    enabled: true,
    edge: ShellEdge.top,
    thickness: 48.0,
    containers: [
      ShellContainer(items: [ShellItem.profile, ShellItem.greeting]),
      ShellContainer(items: [ShellItem.selectables]),
      ShellContainer(items: [ShellItem.actions]),
    ],
  );

  static List<ShellPreset> forWidth(double width) =>
      width >= 900 ? desktopPresets : mobilePresets;

  static ShellPreset defaultPreset({required bool isDesktop}) =>
      isDesktop ? desktopPresets.first : mobilePresets.first;

  static const List<ShellPreset> mobilePresets = [
    ShellPreset(
      id: 'mobile_default',
      label: 'Default',
      subtitle: 'Floating bottom nav + switcher above, top islands',
      layoutMode: ShellLayoutMode.floating,
      style: ShellStyle.materialPill,
      secondaryBranches: {0, 1, 2, 3},
      primaryBar: _mobilePrimary,
      secondaryBar: _mobileSecondary,
    ),
    ShellPreset(
      id: 'mobile_dashboard',
      label: 'Dashboard',
      subtitle: 'Docked edge-to-edge bars',
      layoutMode: ShellLayoutMode.docked,
      style: ShellStyle.materialPill,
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
      secondaryBranches: {0, 1, 2, 3},
      primaryBar: _mobilePrimary,
      secondaryBar: _mobileSecondary,
    ),
    ShellPreset(
      id: 'mobile_single_dock',
      label: 'Single Dock',
      subtitle: 'All-in-one stacked bottom dock',
      layoutMode: ShellLayoutMode.floating,
      style: ShellStyle.materialPill,
      secondaryBranches: {},
      primaryBar: ShellBarConfig(
        enabled: true,
        edge: ShellEdge.bottom,
        containers: [
          ShellContainer(items: [ShellItem.selectables]),
          ShellContainer(
            items: [ShellItem.profile, ShellItem.navGroup],
            breakBefore: true,
          ),
          ShellContainer(items: [ShellItem.actions]),
        ],
      ),
      secondaryBar: ShellBarConfig(
        enabled: false,
        edge: ShellEdge.top,
        containers: [],
      ),
    ),
    ShellPreset(
      id: 'mobile_frosted',
      label: 'Frosted Glass',
      subtitle: 'Blurred translucent floating pills',
      layoutMode: ShellLayoutMode.floating,
      style: ShellStyle.frosted,
      secondaryBranches: {0, 1, 2, 3},
      primaryBar: _mobilePrimary,
      secondaryBar: _mobileSecondary,
    ),
    ShellPreset(
      id: 'mobile_liquid_glass',
      label: 'Liquid Glass',
      subtitle: 'Refractive Apple-style floating glass',
      layoutMode: ShellLayoutMode.floating,
      style: ShellStyle.liquidGlass,
      secondaryBranches: {0, 1, 2, 3},
      primaryBar: _mobilePrimary,
      secondaryBar: _mobileSecondary,
    ),
    ShellPreset(
      id: 'mobile_minimal',
      label: 'Minimal',
      subtitle: 'Clean nav bar with no top header',
      layoutMode: ShellLayoutMode.floating,
      style: ShellStyle.minimal,
      secondaryBranches: {},
      primaryBar: _mobilePrimary,
      secondaryBar: ShellBarConfig(
        enabled: false,
        edge: ShellEdge.top,
        containers: [],
      ),
    ),
  ];

  static const List<ShellPreset> desktopPresets = [
    ShellPreset(
      id: 'desktop_default',
      label: 'Default',
      subtitle: 'Floating left rail + top header',
      layoutMode: ShellLayoutMode.floating,
      style: ShellStyle.materialPill,
      secondaryBranches: {0, 1, 2, 3},
      primaryBar: _desktopPrimary,
      secondaryBar: _desktopSecondary,
    ),
    ShellPreset(
      id: 'desktop_dashboard',
      label: 'Dashboard',
      subtitle: 'Docked left rail + top header',
      layoutMode: ShellLayoutMode.docked,
      style: ShellStyle.materialPill,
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
      secondaryBranches: {0, 1, 2, 3},
      primaryBar: _desktopPrimary,
      secondaryBar: _desktopSecondary,
    ),
    ShellPreset(
      id: 'desktop_single_rail',
      label: 'Single Rail',
      subtitle: 'Compact left rail with profile, nav, switcher & actions',
      layoutMode: ShellLayoutMode.floating,
      style: ShellStyle.materialPill,
      secondaryBranches: {},
      primaryBar: ShellBarConfig(
        enabled: true,
        edge: ShellEdge.left,
        containers: [
          ShellContainer(items: [ShellItem.profile]),
          ShellContainer(items: [ShellItem.navGroup]),
          ShellContainer(items: [ShellItem.selectables]),
          ShellContainer(items: [ShellItem.actions]),
        ],
      ),
      secondaryBar: ShellBarConfig(
        enabled: false,
        edge: ShellEdge.top,
        containers: [],
      ),
    ),
    ShellPreset(
      id: 'desktop_liquid_glass',
      label: 'Liquid Glass',
      subtitle: 'Refractive glass rail & top bar',
      layoutMode: ShellLayoutMode.floating,
      style: ShellStyle.liquidGlass,
      secondaryBranches: {0, 1, 2, 3},
      primaryBar: _desktopPrimary,
      secondaryBar: _desktopSecondary,
    ),
    ShellPreset(
      id: 'desktop_top_bar',
      label: 'Top Bar',
      subtitle: 'Dual-row top navigation, zero sidebars',
      layoutMode: ShellLayoutMode.floating,
      style: ShellStyle.materialPill,
      secondaryBranches: {0, 1, 2, 3},
      primaryBar: ShellBarConfig(
        enabled: true,
        edge: ShellEdge.top,
        containers: [
          ShellContainer(items: [ShellItem.profile]),
          ShellContainer(items: [ShellItem.navGroup]),
          ShellContainer(items: [ShellItem.selectables], breakBefore: true),
          ShellContainer(items: [ShellItem.actions]),
        ],
      ),
      secondaryBar: ShellBarConfig(
        enabled: false,
        edge: ShellEdge.bottom,
        containers: [],
      ),
    ),
  ];
}

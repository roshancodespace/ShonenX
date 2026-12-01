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
  minimal('Minimal'),
  classic('Classic');

  final String label;
  const ShellStyle(this.label);
}

enum ShellEdge {
  top('Top'),
  bottom('Bottom'),
  left('Left'),
  right('Right');

  final String label;
  const ShellEdge(this.label);

  bool get isHorizontal => this == top || this == bottom;
  bool get isVertical => !isHorizontal;
}

enum ShellModule {
  logo('Logo'),
  profile('Profile'),
  greeting('Greeting'),
  destinations('Navigation'),
  downloads('Downloads'),
  selectables('Media Switcher'),
  actions('Actions'),
  spacer('Spacer');

  final String label;
  const ShellModule(this.label);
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
  row('Row'),
  stack('Stack');

  final String label;
  const ShellStackMode(this.label);
}

class ShellBarConfig {
  final bool enabled;
  final ShellEdge edge;
  final List<ShellModule> modules;
  final ShellBarAlignment alignment;
  final ShellStackMode stackMode;

  const ShellBarConfig({
    this.enabled = true,
    required this.edge,
    required this.modules,
    this.alignment = ShellBarAlignment.spaceBetween,
    this.stackMode = ShellStackMode.auto,
  });

  bool has(ShellModule module) => modules.contains(module);

  ShellBarConfig copyWith({
    bool? enabled,
    ShellEdge? edge,
    List<ShellModule>? modules,
    ShellBarAlignment? alignment,
    ShellStackMode? stackMode,
  }) {
    return ShellBarConfig(
      enabled: enabled ?? this.enabled,
      edge: edge ?? this.edge,
      modules: modules ?? this.modules,
      alignment: alignment ?? this.alignment,
      stackMode: stackMode ?? this.stackMode,
    );
  }

  String encode() =>
      '${enabled ? 1 : 0}|${edge.name}|${modules.map((m) => m.name).join(',')}|${alignment.name}|${stackMode.name}';

  static ShellBarConfig? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final parts = raw.split('|');
    if (parts.length < 3) return null;
    final enabled = parts[0] == '1';
    final edge = ShellEdge.values.firstWhere(
      (e) => e.name == parts[1],
      orElse: () => ShellEdge.left,
    );
    final modules = parts[2]
        .split(',')
        .where((s) => s.isNotEmpty)
        .map(
          (name) => ShellModule.values.where((m) => m.name == name).firstOrNull,
        )
        .whereType<ShellModule>()
        .toList();
    final alignment = parts.length >= 4
        ? ShellBarAlignment.values.firstWhere(
            (a) => a.name == parts[3],
            orElse: () => ShellBarAlignment.spaceBetween,
          )
        : ShellBarAlignment.spaceBetween;
    final stackMode = parts.length >= 5
        ? ShellStackMode.values.firstWhere(
            (m) => m.name == parts[4],
            orElse: () => ShellStackMode.auto,
          )
        : ShellStackMode.auto;
    return ShellBarConfig(
      enabled: enabled,
      edge: edge,
      modules: modules,
      alignment: alignment,
      stackMode: stackMode,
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

  static const List<ShellPreset> presets = [
    ShellPreset(
      id: 'default',
      label: 'Default',
      subtitle: 'Floating Material nav + Home header',
      layoutMode: ShellLayoutMode.floating,
      style: ShellStyle.material,
      secondaryBranches: {0, 1, 2},
      primaryBar: ShellBarConfig(
        enabled: true,
        edge: ShellEdge.left,
        modules: [ShellModule.destinations, ShellModule.downloads],
      ),
      secondaryBar: ShellBarConfig(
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
      ),
    ),
    ShellPreset(
      id: 'dashboard',
      label: 'Dashboard',
      subtitle: 'Docked rail + persistent top bar on all tabs',
      layoutMode: ShellLayoutMode.docked,
      style: ShellStyle.material,
      secondaryBranches: {0, 1, 2, 3},
      primaryBar: ShellBarConfig(
        enabled: true,
        edge: ShellEdge.left,
        modules: [ShellModule.destinations, ShellModule.downloads],
      ),
      secondaryBar: ShellBarConfig(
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
      ),
    ),
    ShellPreset(
      id: 'm3_hug',
      label: 'M3 Hug',
      subtitle: 'Edge-hugging islands with concave fillets',
      layoutMode: ShellLayoutMode.hug,
      style: ShellStyle.materialPill,
      secondaryBranches: {0, 1, 2},
      primaryBar: ShellBarConfig(
        enabled: true,
        edge: ShellEdge.left,
        modules: [ShellModule.destinations, ShellModule.downloads],
      ),
      secondaryBar: ShellBarConfig(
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
      ),
    ),
    ShellPreset(
      id: 'single_bar',
      label: 'Single Bar',
      subtitle: 'One unified bar with profile, nav & menu',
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
      id: 'frosted',
      label: 'Frosted Glass',
      subtitle: 'Translucent blur across floating bars',
      layoutMode: ShellLayoutMode.floating,
      style: ShellStyle.frosted,
      secondaryBranches: {0, 1, 2},
      primaryBar: ShellBarConfig(
        enabled: true,
        edge: ShellEdge.left,
        modules: [ShellModule.destinations, ShellModule.downloads],
      ),
      secondaryBar: ShellBarConfig(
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
      ),
    ),
    ShellPreset(
      id: 'minimal',
      label: 'Minimal',
      subtitle: 'Clean compact rail with dot indicator',
      layoutMode: ShellLayoutMode.floating,
      style: ShellStyle.minimal,
      secondaryBranches: {0, 1, 2},
      primaryBar: ShellBarConfig(
        enabled: true,
        edge: ShellEdge.left,
        modules: [ShellModule.destinations, ShellModule.downloads],
      ),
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
}

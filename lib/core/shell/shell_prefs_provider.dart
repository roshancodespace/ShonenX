import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/core/shell/shell_models.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';

class ShellPrefs {
  final ShellLayoutMode layoutMode;
  final ShellStyle style;
  final double hugCurveRadius;
  final Set<int> secondaryBranches;
  final ShellBarConfig primaryBar;
  final ShellBarConfig secondaryBar;

  const ShellPrefs({
    this.layoutMode = ShellLayoutMode.floating,
    this.style = ShellStyle.material,
    this.hugCurveRadius = 18.0,
    this.secondaryBranches = const {0, 1, 2},
    this.primaryBar = const ShellBarConfig(
      enabled: true,
      edge: ShellEdge.left,
      modules: [ShellModule.destinations, ShellModule.downloads],
    ),
    this.secondaryBar = const ShellBarConfig(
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
  });

  bool showsSecondaryOn(int branchIndex) =>
      secondaryBar.enabled && secondaryBranches.contains(branchIndex);

  ShellPrefs copyWith({
    ShellLayoutMode? layoutMode,
    ShellStyle? style,
    double? hugCurveRadius,
    Set<int>? secondaryBranches,
    ShellBarConfig? primaryBar,
    ShellBarConfig? secondaryBar,
  }) {
    return ShellPrefs(
      layoutMode: layoutMode ?? this.layoutMode,
      style: style ?? this.style,
      hugCurveRadius: hugCurveRadius ?? this.hugCurveRadius,
      secondaryBranches: secondaryBranches ?? this.secondaryBranches,
      primaryBar: primaryBar ?? this.primaryBar,
      secondaryBar: secondaryBar ?? this.secondaryBar,
    );
  }
}

class ShellPrefsNotifier extends Notifier<ShellPrefs> {
  static const _layoutKey = 'shell_layout_mode';
  static const _styleKey = 'shell_style';
  static const _hugCurveKey = 'shell_hug_curve_radius';
  static const _branchesKey = 'shell_top_bar_branches';
  static const _primaryKey = 'shell_primary_bar';
  static const _secondaryKey = 'shell_secondary_bar';

  SharedPreferences get _storage => ref.read(sharedPreferencesProvider);

  @override
  ShellPrefs build() {
    final layoutMode = ShellLayoutMode.values.firstWhere(
      (e) => e.name == _storage.getString(_layoutKey),
      orElse: () => ShellLayoutMode.floating,
    );
    final style = ShellStyle.values.firstWhere(
      (e) => e.name == _storage.getString(_styleKey),
      orElse: () => ShellStyle.material,
    );
    final hugCurveRadius = (_storage.getDouble(_hugCurveKey) ?? 18.0).clamp(
      6.0,
      28.0,
    );
    final rawBranches = _storage.getStringList(_branchesKey);
    final branches = rawBranches == null
        ? const {0, 1, 2}
        : rawBranches.map((e) => int.tryParse(e)).whereType<int>().toSet();

    final primary =
        ShellBarConfig.decode(_storage.getString(_primaryKey)) ??
        const ShellBarConfig(
          enabled: true,
          edge: ShellEdge.left,
          modules: [ShellModule.destinations, ShellModule.downloads],
        );
    var secondary =
        ShellBarConfig.decode(_storage.getString(_secondaryKey)) ??
        const ShellBarConfig(
          enabled: true,
          edge: ShellEdge.top,
          modules: [
            ShellModule.profile,
            ShellModule.greeting,
            ShellModule.selectables,
            ShellModule.actions,
          ],
        );

    if (primary.enabled &&
        secondary.enabled &&
        primary.edge == secondary.edge) {
      secondary = secondary.copyWith(
        edge: ShellEdge.values.firstWhere((e) => e != primary.edge),
      );
    }

    return ShellPrefs(
      layoutMode: layoutMode,
      style: style,
      hugCurveRadius: hugCurveRadius,
      secondaryBranches: branches,
      primaryBar: primary,
      secondaryBar: secondary,
    );
  }

  void restore(ShellPrefs prev) {
    _storage.setString(_layoutKey, prev.layoutMode.name);
    _storage.setString(_styleKey, prev.style.name);
    _storage.setDouble(_hugCurveKey, prev.hugCurveRadius);
    _storage.setStringList(
      _branchesKey,
      prev.secondaryBranches.map((e) => e.toString()).toList(),
    );
    _storage.setString(_primaryKey, prev.primaryBar.encode());
    _storage.setString(_secondaryKey, prev.secondaryBar.encode());
    state = prev;
  }

  void applyPreset(ShellPreset preset) {
    restore(
      state.copyWith(
        layoutMode: preset.layoutMode,
        style: preset.style,
        secondaryBranches: preset.secondaryBranches,
        primaryBar: preset.primaryBar,
        secondaryBar: preset.secondaryBar,
      ),
    );
  }

  void setLayoutMode(ShellLayoutMode mode) {
    _storage.setString(_layoutKey, mode.name);
    state = state.copyWith(layoutMode: mode);
  }

  void setStyle(ShellStyle style) {
    _storage.setString(_styleKey, style.name);
    state = state.copyWith(style: style);
  }

  void setHugCurveRadius(double radius) {
    final clamped = radius.clamp(6.0, 28.0);
    _storage.setDouble(_hugCurveKey, clamped);
    state = state.copyWith(hugCurveRadius: clamped);
  }

  void toggleSecondaryBranch(int branchIndex) {
    final next = Set<int>.from(state.secondaryBranches);
    if (!next.remove(branchIndex)) next.add(branchIndex);
    _storage.setStringList(
      _branchesKey,
      next.map((e) => e.toString()).toList(),
    );
    state = state.copyWith(secondaryBranches: next);
  }

  void setBarEdge(int barIndex, ShellEdge edge) {
    var p = state.primaryBar;
    var s = state.secondaryBar;

    if (barIndex == 0) {
      final prevEdge = p.edge;
      p = p.copyWith(edge: edge);
      if (s.edge == edge) s = s.copyWith(edge: prevEdge);
    } else {
      final prevEdge = s.edge;
      s = s.copyWith(edge: edge);
      if (p.edge == edge) p = p.copyWith(edge: prevEdge);
    }
    _saveBars(p, s);
  }

  void setBarStackMode(int barIndex, ShellStackMode mode) {
    final p = barIndex == 0
        ? state.primaryBar.copyWith(stackMode: mode)
        : state.primaryBar;
    final s = barIndex == 1
        ? state.secondaryBar.copyWith(stackMode: mode)
        : state.secondaryBar;
    _saveBars(p, s);
  }

  void setBarAlignment(int barIndex, ShellBarAlignment alignment) {
    final p = barIndex == 0
        ? state.primaryBar.copyWith(alignment: alignment)
        : state.primaryBar;
    final s = barIndex == 1
        ? state.secondaryBar.copyWith(alignment: alignment)
        : state.secondaryBar;
    _saveBars(p, s);
  }

  void setBarEnabled(int barIndex, bool enabled) {
    var p = state.primaryBar;
    var s = state.secondaryBar;
    if (barIndex == 0) {
      p = p.copyWith(enabled: enabled);
    } else {
      s = s.copyWith(enabled: enabled);
    }
    _saveBars(p, s);
  }

  void toggleBarModule(int barIndex, ShellModule module) {
    final target = barIndex == 0 ? state.primaryBar : state.secondaryBar;
    final next = List<ShellModule>.from(target.modules);
    if (!next.remove(module)) next.add(module);

    if (barIndex == 0) {
      _saveBars(target.copyWith(modules: next), state.secondaryBar);
    } else {
      _saveBars(state.primaryBar, target.copyWith(modules: next));
    }
  }

  void addBarModule(int barIndex, ShellModule module) {
    final target = barIndex == 0 ? state.primaryBar : state.secondaryBar;
    if (module != ShellModule.spacer && target.has(module)) return;
    final next = [...target.modules, module];
    if (barIndex == 0) {
      _saveBars(target.copyWith(modules: next), state.secondaryBar);
    } else {
      _saveBars(state.primaryBar, target.copyWith(modules: next));
    }
  }

  void removeBarModuleAt(int barIndex, int index) {
    final target = barIndex == 0 ? state.primaryBar : state.secondaryBar;
    if (index < 0 || index >= target.modules.length) return;
    final next = List<ShellModule>.from(target.modules)..removeAt(index);
    if (barIndex == 0) {
      _saveBars(target.copyWith(modules: next), state.secondaryBar);
    } else {
      _saveBars(state.primaryBar, target.copyWith(modules: next));
    }
  }

  void moveBarModule(int fromBar, int fromIndex, int toBar, [int? toIndex]) {
    if (fromBar == toBar) {
      final target = toIndex ?? fromIndex;
      reorderBarModules(fromBar, fromIndex, target);
      return;
    }

    final src = fromBar == 0 ? state.primaryBar : state.secondaryBar;
    final dst = toBar == 0 ? state.primaryBar : state.secondaryBar;
    if (fromIndex < 0 || fromIndex >= src.modules.length) return;

    final module = src.modules[fromIndex];
    final nextSrc = List<ShellModule>.from(src.modules)..removeAt(fromIndex);
    final nextDst = List<ShellModule>.from(dst.modules);

    if (module == ShellModule.spacer || !dst.has(module)) {
      final insertAt = (toIndex ?? nextDst.length).clamp(0, nextDst.length);
      nextDst.insert(insertAt, module);
    }

    if (fromBar == 0) {
      _saveBars(src.copyWith(modules: nextSrc), dst.copyWith(modules: nextDst));
    } else {
      _saveBars(dst.copyWith(modules: nextDst), src.copyWith(modules: nextSrc));
    }
  }

  void reorderBarModules(int barIndex, int oldIndex, int newIndex) {
    final target = barIndex == 0 ? state.primaryBar : state.secondaryBar;
    final next = List<ShellModule>.from(target.modules);
    if (oldIndex < newIndex) newIndex--;
    final item = next.removeAt(oldIndex);
    next.insert(newIndex, item);
    if (barIndex == 0) {
      _saveBars(target.copyWith(modules: next), state.secondaryBar);
    } else {
      _saveBars(state.primaryBar, target.copyWith(modules: next));
    }
  }

  void _saveBars(ShellBarConfig p, ShellBarConfig s) {
    _storage.setString(_primaryKey, p.encode());
    _storage.setString(_secondaryKey, s.encode());
    state = state.copyWith(primaryBar: p, secondaryBar: s);
  }
}

final shellPrefsProvider = NotifierProvider<ShellPrefsNotifier, ShellPrefs>(
  ShellPrefsNotifier.new,
);

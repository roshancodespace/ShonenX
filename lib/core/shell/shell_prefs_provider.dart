import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/core/shell/shell_models.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';

class ShellPrefsNotifier extends Notifier<ShellPrefs> {
  static const _layoutKey = 'shell_layout_mode';
  static const _styleKey = 'shell_style';
  static const _navLabelModeKey = 'shell_nav_label_mode';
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
      orElse: () => ShellStyle.materialPill,
    );
    final navLabelMode = ShellNavLabelMode.values.firstWhere(
      (e) => e.name == _storage.getString(_navLabelModeKey),
      orElse: () => ShellNavLabelMode.selected,
    );
    final hugCurveRadius = (_storage.getDouble(_hugCurveKey) ?? 18.0).clamp(
      6.0,
      28.0,
    );
    final rawBranches = _storage.getStringList(_branchesKey);
    final branches = rawBranches == null
        ? const {0, 1, 2}
        : rawBranches.map(int.tryParse).whereType<int>().toSet();

    final primary =
        ShellBarConfig.decode(_storage.getString(_primaryKey)) ??
        ShellPrefs.defaultPrimaryBar;
    var secondary =
        ShellBarConfig.decode(_storage.getString(_secondaryKey)) ??
        ShellPrefs.defaultSecondaryBar;

    if (primary.enabled &&
        secondary.enabled &&
        primary.edge != ShellEdge.auto &&
        primary.edge == secondary.edge) {
      secondary = secondary.copyWith(
        edge: ShellEdge.values.firstWhere(
          (e) => e != ShellEdge.auto && e != primary.edge,
        ),
      );
    }

    return ShellPrefs(
      layoutMode: layoutMode,
      style: style,
      navLabelMode: navLabelMode,
      hugCurveRadius: hugCurveRadius,
      secondaryBranches: branches,
      primaryBar: primary,
      secondaryBar: secondary,
    );
  }

  void restore(ShellPrefs prev) {
    _storage.setString(_layoutKey, prev.layoutMode.name);
    _storage.setString(_styleKey, prev.style.name);
    _storage.setString(_navLabelModeKey, prev.navLabelMode.name);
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

  void setNavLabelMode(ShellNavLabelMode mode) {
    _storage.setString(_navLabelModeKey, mode.name);
    state = state.copyWith(navLabelMode: mode);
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
    final otherIndex = 1 - barIndex;
    final current = state.barAt(barIndex);
    var other = state.barAt(otherIndex);

    if (edge != ShellEdge.auto && other.edge == edge) {
      final fallback = current.edge == ShellEdge.auto
          ? ShellEdge.values.firstWhere(
              (e) => e != ShellEdge.auto && e != edge,
            )
          : current.edge;
      other = other.copyWith(edge: fallback);
    }

    final nextState = state
        .updateBar(barIndex, current.copyWith(edge: edge))
        .updateBar(otherIndex, other);
    _saveBars(nextState.primaryBar, nextState.secondaryBar);
  }

  void setBarStackMode(int barIndex, ShellStackMode mode) =>
      _updateBar(barIndex, (b) => b.copyWith(stackMode: mode));

  void setBarAlignment(int barIndex, ShellBarAlignment alignment) =>
      _updateBar(barIndex, (b) => b.copyWith(alignment: alignment));

  void setBarThickness(int barIndex, double thickness) =>
      _updateBar(barIndex, (b) => b.copyWith(thickness: thickness.clamp(38.0, 68.0)));

  void setBarEnabled(int barIndex, bool enabled) =>
      _updateBar(barIndex, (b) => b.copyWith(enabled: enabled));

  void toggleBarModule(int barIndex, ShellModule module) {
    _updateBar(barIndex, (b) {
      final next = List<ShellModule>.from(b.modules);
      if (!next.remove(module)) next.add(module);
      return b.copyWith(modules: next);
    });
  }

  void addBarModule(int barIndex, ShellModule module) {
    _updateBar(barIndex, (b) {
      if (!module.isBreak && b.has(module)) return b;
      return b.copyWith(modules: [...b.modules, module]);
    });
  }

  void removeBarModuleAt(int barIndex, int index) {
    _updateBar(barIndex, (b) {
      if (index < 0 || index >= b.modules.length) return b;
      final next = List<ShellModule>.from(b.modules)..removeAt(index);
      return b.copyWith(modules: next);
    });
  }

  void moveBarModule(int fromBar, int fromIndex, int toBar, [int? toIndex]) {
    if (fromBar == toBar) {
      reorderBarModules(fromBar, fromIndex, toIndex ?? fromIndex);
      return;
    }

    final src = state.barAt(fromBar);
    final dst = state.barAt(toBar);
    if (fromIndex < 0 || fromIndex >= src.modules.length) return;

    final module = src.modules[fromIndex];
    final nextSrc = List<ShellModule>.from(src.modules)..removeAt(fromIndex);
    final nextDst = List<ShellModule>.from(dst.modules);

    if (module.isBreak || !dst.has(module)) {
      final insertAt = (toIndex ?? nextDst.length).clamp(0, nextDst.length);
      nextDst.insert(insertAt, module);
    }

    final nextState = state
        .updateBar(fromBar, src.copyWith(modules: nextSrc))
        .updateBar(toBar, dst.copyWith(modules: nextDst));
    _saveBars(nextState.primaryBar, nextState.secondaryBar);
  }

  void reorderBarModules(int barIndex, int oldIndex, int newIndex) {
    _updateBar(barIndex, (b) {
      final next = List<ShellModule>.from(b.modules);
      var target = newIndex;
      if (oldIndex < target) target--;
      final item = next.removeAt(oldIndex);
      next.insert(target, item);
      return b.copyWith(modules: next);
    });
  }

  void _updateBar(int barIndex, ShellBarConfig Function(ShellBarConfig) fn) {
    final updated = fn(state.barAt(barIndex));
    final nextState = state.updateBar(barIndex, updated);
    _saveBars(nextState.primaryBar, nextState.secondaryBar);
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

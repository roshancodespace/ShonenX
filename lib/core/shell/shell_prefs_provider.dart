import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/core/shell/shell_models.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';

class ShellPrefsNotifier extends Notifier<ShellPrefs> {
  static const _layoutKey = 'shell_layout_mode';
  static const _styleKey = 'shell_style';
  static const _navLabelModeKey = 'shell_nav_label_mode';
  static const _indicatorStyleKey = 'shell_indicator_style';
  static const _hugCurveKey = 'shell_hug_curve_radius';
  static const _branchesKey = 'shell_top_bar_branches';
  static const _hiddenNavKey = 'shell_hidden_nav_branches';
  static const _navOrderKey = 'shell_nav_order';
  static const _primaryKey = 'shell_primary_bar';
  static const _secondaryKey = 'shell_secondary_bar';

  static const _allKeys = <String>[
    _layoutKey,
    _styleKey,
    _navLabelModeKey,
    _indicatorStyleKey,
    _hugCurveKey,
    _branchesKey,
    _hiddenNavKey,
    _navOrderKey,
    _primaryKey,
    _secondaryKey,
  ];

  SharedPreferences get _storage => ref.read(sharedPreferencesProvider);

  /// Preset that new users start from. Native desktop platforms use the
  /// desktop preset; other platforms pick by viewport width (>= 900 uses the
  /// desktop layout).
  static ShellPreset get _defaultPreset {
    final view = PlatformDispatcher.instance.implicitView;
    final width = view == null || view.devicePixelRatio <= 0
        ? 0.0
        : view.physicalSize.width / view.devicePixelRatio;

    final isDesktopPlatform =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.linux ||
            defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.macOS);

    return ShellPreset.defaultPreset(
      isDesktop: isDesktopPlatform || width >= 900,
    );
  }

  @override
  ShellPrefs build() {
    final defaults = _defaultPreset;
    final needsSeed = _allKeys.any((key) => !_storage.containsKey(key));

    final layoutMode = ShellLayoutMode.values.firstWhere(
      (e) => e.name == _storage.getString(_layoutKey),
      orElse: () => defaults.layoutMode,
    );
    final style = ShellStyle.values.firstWhere(
      (e) => e.name == _storage.getString(_styleKey),
      orElse: () => defaults.style,
    );
    final navLabelMode = ShellNavLabelMode.values.firstWhere(
      (e) => e.name == _storage.getString(_navLabelModeKey),
      orElse: () => ShellNavLabelMode.selected,
    );
    final indicatorStyle = ShellIndicatorStyle.values.firstWhere(
      (e) => e.name == _storage.getString(_indicatorStyleKey),
      orElse: () => ShellIndicatorStyle.pill,
    );
    final hugCurveRadius = (_storage.getDouble(_hugCurveKey) ?? 18.0).clamp(
      6.0,
      28.0,
    );
    final rawBranches = _storage.getStringList(_branchesKey);
    final branches = rawBranches == null
        ? defaults.secondaryBranches
        : rawBranches.map(int.tryParse).whereType<int>().toSet();

    final rawHiddenNav = _storage.getStringList(_hiddenNavKey);
    final hiddenNav = rawHiddenNav == null
        ? const <int>{}
        : rawHiddenNav.map(int.tryParse).whereType<int>().toSet();

    final rawOrder = _storage.getStringList(_navOrderKey);
    final navOrder = rawOrder == null
        ? List<int>.from(ShellPrefs.defaultNavOrder)
        : rawOrder
              .map(int.tryParse)
              .whereType<int>()
              .where((i) => i >= 0 && i <= 3)
              .toSet()
              .toList();
    for (final d in ShellPrefs.defaultNavOrder) {
      if (!navOrder.contains(d)) navOrder.add(d);
    }

    final primary =
        ShellBarConfig.decode(_storage.getString(_primaryKey)) ??
        defaults.primaryBar;
    var secondary =
        ShellBarConfig.decode(_storage.getString(_secondaryKey)) ??
        defaults.secondaryBar;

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

    final resolved = ShellPrefs(
      layoutMode: layoutMode,
      style: style,
      navLabelMode: navLabelMode,
      indicatorStyle: indicatorStyle,
      hugCurveRadius: hugCurveRadius,
      secondaryBranches: branches,
      hiddenNavBranches: hiddenNav,
      navOrder: navOrder,
      primaryBar: primary,
      secondaryBar: secondary,
    );

    if (needsSeed) _persist(resolved);
    return resolved;
  }

  void restore(ShellPrefs prev) {
    _persist(prev);
    state = prev;
  }

  void _persist(ShellPrefs prefs) {
    _storage.setString(_layoutKey, prefs.layoutMode.name);
    _storage.setString(_styleKey, prefs.style.name);
    _storage.setString(_navLabelModeKey, prefs.navLabelMode.name);
    _storage.setString(_indicatorStyleKey, prefs.indicatorStyle.name);
    _storage.setDouble(_hugCurveKey, prefs.hugCurveRadius);
    _storage.setStringList(
      _branchesKey,
      prefs.secondaryBranches.map((e) => e.toString()).toList(),
    );
    _storage.setStringList(
      _hiddenNavKey,
      prefs.hiddenNavBranches.map((e) => e.toString()).toList(),
    );
    _storage.setStringList(
      _navOrderKey,
      prefs.navOrder.map((e) => e.toString()).toList(),
    );
    _storage.setString(_primaryKey, prefs.primaryBar.encode());
    _storage.setString(_secondaryKey, prefs.secondaryBar.encode());
  }

  String exportJson() => const JsonEncoder.withIndent('  ').convert(state.toJson());

  bool importJson(String raw) {
    try {
      final decoded = jsonDecode(raw.trim());
      if (decoded is! Map<String, dynamic>) return false;
      restore(ShellPrefs.fromJson(decoded));
      return true;
    } catch (_) {
      return false;
    }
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

  void setIndicatorStyle(ShellIndicatorStyle style) {
    _storage.setString(_indicatorStyleKey, style.name);
    state = state.copyWith(indicatorStyle: style);
  }

  void reorderNavBranches(int oldIndex, int newIndex) {
    final next = List<int>.from(state.navOrder);
    var target = newIndex;
    if (oldIndex < target) target--;
    final moved = next.removeAt(oldIndex);
    next.insert(target.clamp(0, next.length), moved);
    _storage.setStringList(
      _navOrderKey,
      next.map((e) => e.toString()).toList(),
    );
    state = state.copyWith(navOrder: next);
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

  void toggleNavBranch(int branchIndex) {
    final next = Set<int>.from(state.hiddenNavBranches);
    if (!next.remove(branchIndex)) {
      // Keep at least one navigation destination visible
      if (next.length >= 3) return;
      next.add(branchIndex);
    }
    _storage.setStringList(
      _hiddenNavKey,
      next.map((e) => e.toString()).toList(),
    );
    state = state.copyWith(hiddenNavBranches: next);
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

  void setBarAlignment(int barIndex, ShellBarAlignment alignment) =>
      _updateBar(barIndex, (b) => b.copyWith(alignment: alignment));

  void setBarThickness(int barIndex, double thickness) => _updateBar(
    barIndex,
    (b) => b.copyWith(thickness: thickness.clamp(42.0, 80.0)),
  );

  void setBarEnabled(int barIndex, bool enabled) =>
      _updateBar(barIndex, (b) => b.copyWith(enabled: enabled));

  void addContainer(int barIndex, {List<ShellItem> items = const []}) {
    _updateBar(
      barIndex,
      (b) => b.copyWith(
        containers: [...b.containers, ShellContainer(items: items)],
      ),
    );
  }

  void removeContainer(int barIndex, int containerIndex) {
    _updateBar(barIndex, (b) {
      if (containerIndex < 0 || containerIndex >= b.containers.length) return b;
      final next = List<ShellContainer>.from(b.containers)
        ..removeAt(containerIndex);
      return b.copyWith(containers: next);
    });
  }

  void reorderContainers(int barIndex, int oldIndex, int newIndex) {
    _updateBar(barIndex, (b) {
      final next = List<ShellContainer>.from(b.containers);
      var target = newIndex;
      if (oldIndex < target) target--;
      final moved = next.removeAt(oldIndex);
      next.insert(target.clamp(0, next.length), moved);
      return b.copyWith(containers: next);
    });
  }

  void addItemToContainer(int barIndex, int containerIndex, ShellItem item) {
    _updateBar(barIndex, (b) {
      if (containerIndex < 0 || containerIndex >= b.containers.length) return b;
      if (!item.isRepeatable && b.has(item)) return b;
      final next = List<ShellContainer>.from(b.containers);
      final target = next[containerIndex];
      next[containerIndex] = target.copyWith(items: [...target.items, item]);
      return b.copyWith(containers: next);
    });
  }

  void updateContainer(
    int barIndex,
    int containerIndex,
    ShellContainer Function(ShellContainer) fn,
  ) {
    _updateBar(barIndex, (b) {
      if (containerIndex < 0 || containerIndex >= b.containers.length) return b;
      final next = List<ShellContainer>.from(b.containers);
      next[containerIndex] = fn(next[containerIndex]);
      return b.copyWith(containers: next);
    });
  }

  void moveItemToContainer(
    int barIndex,
    int fromContainer,
    int itemIndex,
    int toContainer,
  ) {
    if (fromContainer == toContainer) return;
    _updateBar(barIndex, (b) {
      if (fromContainer < 0 ||
          fromContainer >= b.containers.length ||
          toContainer < 0 ||
          toContainer >= b.containers.length) {
        return b;
      }
      final next = List<ShellContainer>.from(b.containers);
      final srcItems = List<ShellItem>.from(next[fromContainer].items);
      if (itemIndex < 0 || itemIndex >= srcItems.length) return b;
      final item = srcItems.removeAt(itemIndex);
      final dstItems = List<ShellItem>.from(next[toContainer].items)..add(item);
      next[toContainer] = next[toContainer].copyWith(items: dstItems);
      if (srcItems.isEmpty) {
        next.removeAt(fromContainer);
      } else {
        next[fromContainer] = next[fromContainer].copyWith(items: srcItems);
      }
      return b.copyWith(containers: next);
    });
  }

  void removeItemFromContainer(
    int barIndex,
    int containerIndex,
    int itemIndex,
  ) {
    _updateBar(barIndex, (b) {
      if (containerIndex < 0 || containerIndex >= b.containers.length) return b;
      final next = List<ShellContainer>.from(b.containers);
      final items = List<ShellItem>.from(next[containerIndex].items);
      if (itemIndex < 0 || itemIndex >= items.length) return b;
      items.removeAt(itemIndex);
      if (items.isEmpty) {
        next.removeAt(containerIndex);
      } else {
        next[containerIndex] = next[containerIndex].copyWith(items: items);
      }
      return b.copyWith(containers: next);
    });
  }

  void reorderItemsInContainer(
    int barIndex,
    int containerIndex,
    int oldIndex,
    int newIndex,
  ) {
    _updateBar(barIndex, (b) {
      if (containerIndex < 0 || containerIndex >= b.containers.length) return b;
      final next = List<ShellContainer>.from(b.containers);
      final items = List<ShellItem>.from(next[containerIndex].items);
      var target = newIndex;
      if (oldIndex < target) target--;
      final moved = items.removeAt(oldIndex);
      items.insert(target.clamp(0, items.length), moved);
      next[containerIndex] = next[containerIndex].copyWith(items: items);
      return b.copyWith(containers: next);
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

final shellPrefsProvider = NotifierProvider.autoDispose<ShellPrefsNotifier, ShellPrefs>(
  ShellPrefsNotifier.new,
);

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/player/domain/player_layout.dart';
import 'package:shonenx/features/player/presentation/widgets/player_layout_surface.dart';
import 'package:shonenx/features/player/presentation/widgets/player_controls.dart';
import 'package:shonenx/features/player/presentation/widgets/progress_bar.dart';
import 'package:shonenx/features/player/providers/player_layout_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/utils/text_file_picker.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_dialog.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:shonenx/shared/widgets/app_text_field.dart';

class PlayerLayoutEditor extends ConsumerStatefulWidget {
  const PlayerLayoutEditor({super.key});

  static Future<void> show(BuildContext context) async {
    await AppSheet.show(
      context: context,
      title: 'Player layout',
      enableDrag: false,
      child: const PlayerLayoutEditor(),
    );
  }

  @override
  ConsumerState<PlayerLayoutEditor> createState() => _PlayerLayoutEditorState();
}

class _PlayerLayoutEditorState extends ConsumerState<PlayerLayoutEditor> {
  late PlayerLayout _draft;
  PlayerControl? _selected;
  bool _dirty = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _draft = ref.read(playerLayoutProvider);
  }

  void _edit(PlayerLayout layout) => setState(() {
    _draft = layout;
    _dirty = true;
  });

  void _move(PlayerControl control, PlayerRegion region, PlayerControl? before) {
    _edit(_draft.move(control, region, before: before));
    setState(() => _selected = control);
  }

  void _style(PlayerControl control, PlayerControlStyle style) {
    final layout = _draft.editable();
    _edit(layout.copyWith(styles: {...layout.styles, control: style}));
  }

  void _selectPreset(PlayerLayout layout) => setState(() {
    _draft = layout;
    _selected = null;
    _dirty = false;
  });

  Future<void> _import() async {
    try {
      final content = await TextFilePicker.read(['json']);
      if (content != null && mounted) {
        _edit(PlayerLayout.decode(content));
        setState(() => _selected = null);
      }
    } catch (_) {
      if (mounted) AppSnackbar.error(context, 'Invalid player layout');
    }
  }

  Future<void> _export() async {
    try {
      await TextFilePicker.write(
        'player-layout.json',
        'json',
        const JsonEncoder.withIndent('  ').convert(_draft.toJson()),
      );
    } catch (_) {
      if (mounted) AppSnackbar.error(context, 'Could not export layout');
    }
  }

  Future<void> _apply() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      var layout = _draft;
      if (_dirty) {
        final name = await _askName();
        if (!mounted || name == null) return;
        layout = layout.copyWith(name: name);
      }
      await ref.read(playerLayoutProvider.notifier).select(layout, save: _dirty);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) AppSnackbar.error(context, 'Could not save layout');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<String?> _askName() async {
    final builtIn = PlayerLayout.presets.any((p) => p.name == _draft.name);
    final controller = TextEditingController(
      text: builtIn ? 'Custom' : _draft.name,
    );
    try {
      return await AppDialog.show<String>(
        context: context,
        title: 'Save layout',
        child: AppTextField(
          controller: controller,
          labelText: 'Name',
          maxLength: 40,
          autofocus: true,
        ),
        actions: [
          AppButton(
            label: 'Save',
            onPressed: () {
              final name = controller.text.trim();
              if (name.isEmpty ||
                  PlayerLayout.presets.any((p) => p.name == name)) {
                return;
              }
              Navigator.of(context, rootNavigator: true).pop(name);
            },
          ),
        ],
      );
    } finally {
      controller.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final saved = ref.read(playerLayoutProvider.notifier).saved;
    final layouts = [...PlayerLayout.presets, ...saved];
    final matching = layouts.indexWhere((p) => p.encode() == _draft.encode());
    final layout = _draft.editable();
    final selected = _selected;
    final region = selected == null ? null : layout.regionOf(selected);
    final style = selected == null ? null : layout.styleFor(selected);
    final available = PlayerControl.values.where((c) => layout.regionOf(c) == null).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SettingsDropdownTile<int>(
            icon: Icons.dashboard_outlined, title: 'Preset', value: matching,
            items: [
              if (matching == -1) DropdownMenuItem(value: -1, child: Text(_draft.name)),
              for (var i = 0; i < layouts.length; i++)
                DropdownMenuItem(value: i, child: Text(layouts[i].name)),
            ],
            onChanged: (i) { if (i != null && i >= 0) _selectPreset(layouts[i]); },
          ),
        Align(alignment: Alignment.centerRight, child: AppActionButtonGroup(items: [
            AppActionItem(icon: Icons.file_download_outlined, tooltip: 'Import', onTap: _import),
            AppActionItem(icon: Icons.file_upload_outlined, tooltip: 'Export', onTap: _export),
            if (saved.any((p) => p.name == _draft.name))
              AppActionItem(icon: Icons.delete_outline, tooltip: 'Delete saved layout', onTap: () async {
                await ref.read(playerLayoutProvider.notifier).delete(_draft.name);
                if (mounted) _selectPreset(PlayerLayout.original);
              }),
          ])),
        const SizedBox(height: 10),
        _LayoutPreview(layout: layout, selected: selected,
          onSelect: (c) => setState(() => _selected = c), onMove: _move),
        const SizedBox(height: 8),
        Text('Tap a control to edit. Hold and drag to move or reorder.',
          style: Theme.of(context).textTheme.bodySmall),
        SettingsDropdownTile<String>(
          icon: Icons.touch_app_outlined, title: 'Edit control', value: region == null ? '' : selected!.name,
          items: [const DropdownMenuItem(value: '', child: Text('Choose control')),
            for (final c in PlayerControl.values)
              if (layout.regionOf(c) != null) DropdownMenuItem(value: c.name, child: Text(c.label))],
          onChanged: (c) => setState(() => _selected = c == null || c.isEmpty ? null : PlayerControl.values.byName(c)),
        ),
        if (available.isNotEmpty) ...[
          const SizedBox(height: 8),
          AppButton(label: 'Add control', icon: Icons.add, variant: AppButtonVariant.tonal,
            onPressed: () => AppSheet.showSelector<PlayerControl>(
              context: context, title: 'Add control', items: available,
              selectedValue: null, itemLabel: (c) => c.label,
              onChanged: (c) => _move(c, region ?? PlayerRegion.topEnd, null),
            )),
        ],
        if (selected != null && region != null && style != null) ...[
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: Text(selected.label, style: Theme.of(context).textTheme.titleMedium)),
            AppActionButtonGroup(items: [
              AppActionItem(icon: Icons.arrow_back, tooltip: 'Move earlier',
                enabled: layout.inRegion(region).indexOf(selected) > 0,
                onTap: () {
                  final items = layout.inRegion(region);
                  final i = items.indexOf(selected);
                  if (i > 0) _move(selected, region, items[i - 1]);
                }),
              AppActionItem(icon: Icons.arrow_forward, tooltip: 'Move later',
                enabled: layout.inRegion(region).indexOf(selected) < layout.inRegion(region).length - 1,
                onTap: () {
                  final items = layout.inRegion(region);
                  final i = items.indexOf(selected);
                  if (i < items.length - 1) _move(selected, region, i + 2 < items.length ? items[i + 2] : null);
                }),
              if (!PlayerLayout.requiredControls.contains(selected))
                AppActionItem(icon: Icons.visibility_off_outlined, tooltip: 'Remove', onTap: () {
                  _edit(layout.remove(selected));
                  setState(() => _selected = null);
                }),
            ]),
          ]),
          SettingsDropdownTile<PlayerRegion>(
            icon: Icons.open_with, title: 'Position', value: region,
            items: [for (final r in PlayerRegion.values) DropdownMenuItem(value: r, child: Text(r.label))],
            onChanged: (r) { if (r != null) _move(selected, r, null); },
          ),
          if (!_LayoutPreview.specialControls.contains(selected)) ...[
            SettingsDropdownTile<PlayerControlShape>(
              icon: Icons.category_outlined, title: 'Shape', value: style.shape,
              items: [for (final shape in PlayerControlShape.values) DropdownMenuItem(value: shape, child: Text(shape.name))],
              onChanged: (shape) { if (shape != null) _style(selected, style.copyWith(shape: shape)); },
            ),
            SettingsSliderTile(icon: Icons.format_size, title: 'Icon size', value: style.size.clamp(16.0, 48.0),
              min: 16, max: 48, label: style.size.round().toString(),
              onChanged: (size) => _style(selected, style.copyWith(size: size))),
            SettingsSwitchTile(title: 'Show label', value: style.label,
              onChanged: (value) => _style(selected, style.copyWith(label: value))),
            SettingsDropdownTile<int>(icon: Icons.palette_outlined, title: 'Icon color', value: style.color ?? 0xffffffff,
              items: [
                for (final entry in {
                  0xffffffff: 'White', 0xffe6b9ff: 'Lilac', 0xffffc477: 'Amber',
                  0xff79dfd1: 'Mint', 0xff80bfff: 'Blue',
                  if (style.color != null && ![0xffffffff, 0xffe6b9ff, 0xffffc477, 0xff79dfd1, 0xff80bfff].contains(style.color)) style.color!: 'Custom',
                }.entries) DropdownMenuItem(value: entry.key, child: Text(entry.value)),
              ],
              onChanged: (color) { if (color != null) _style(selected, style.copyWith(color: color)); }),
          ],
          SettingsDropdownTile<PlayerGroupStyle>(
            icon: Icons.view_week_outlined, title: 'Row grouping', value: layout.groups[region] ?? PlayerGroupStyle.separate,
            items: [for (final group in PlayerGroupStyle.values) DropdownMenuItem(value: group, child: Text(group.name))],
            onChanged: (group) { if (group != null) _edit(layout.copyWith(groups: {...layout.groups, region: group})); },
          ),
        ],
        const SizedBox(height: 12),
        SettingsSection(title: 'Timeline & overlay', children: [
          SettingsSwitchTile(title: 'Expressive timeline', value: layout.expressiveTimeline,
            onChanged: (v) => _edit(layout.copyWith(expressiveTimeline: v))),
          SettingsSliderTile(icon: Icons.linear_scale, title: 'Timeline thickness', value: layout.seekHeight,
            min: 2, max: 12, label: layout.seekHeight.round().toString(),
            onChanged: (v) => _edit(layout.copyWith(seekHeight: v))),
          SettingsSliderTile(icon: Icons.opacity, title: 'Overlay strength', value: layout.overlayStrength,
            min: 0.4, max: 1, label: '${(layout.overlayStrength * 100).round()}%',
            onChanged: (v) => _edit(layout.copyWith(overlayStrength: v))),
          SettingsDropdownTile<int>(icon: Icons.palette_outlined, title: 'Timeline color',
            value: layout.accent ?? 0xffffffff,
            items: [
              for (final entry in {0xffffffff: 'White', 0xffe6b9ff: 'Lilac', 0xffffc477: 'Amber', 0xff79dfd1: 'Mint', 0xff80bfff: 'Blue',
                if (layout.accent != null && ![0xffffffff, 0xffe6b9ff, 0xffffc477, 0xff79dfd1, 0xff80bfff].contains(layout.accent)) layout.accent!: 'Custom',
              }.entries) DropdownMenuItem(value: entry.key, child: Text(entry.value)),
            ],
            onChanged: (v) { if (v != null) _edit(layout.copyWith(accent: v)); }),
        ]),
        const SizedBox(height: 12),
        AppButton(label: _dirty ? 'Save and apply' : 'Apply',
          isLoading: _saving, isExpanded: true, onPressed: _apply),
      ]),
    );
  }
}

class _LayoutPreview extends StatelessWidget {
  const _LayoutPreview({required this.layout, required this.selected,
    required this.onSelect, required this.onMove});
  final PlayerLayout layout;
  final PlayerControl? selected;
  final ValueChanged<PlayerControl> onSelect;
  final PlayerControlMove onMove;
  static const specialControls = {PlayerControl.title, PlayerControl.time, PlayerControl.subDub, PlayerControl.skip};

  static IconData icon(PlayerControl c) => switch (c) {
    PlayerControl.previous => Icons.skip_previous_rounded,
    PlayerControl.playPause => Icons.play_arrow_rounded,
    PlayerControl.next => Icons.skip_next_rounded,
    PlayerControl.rewind => Icons.replay_10_rounded,
    PlayerControl.forward => Icons.forward_10_rounded,
    PlayerControl.lock => Icons.lock_outline_rounded,
    PlayerControl.torrent => Icons.network_check_rounded,
    PlayerControl.subtitles => Icons.subtitles_outlined,
    PlayerControl.audio => Icons.audiotrack_outlined,
    PlayerControl.episodes => Icons.format_list_bulleted_rounded,
    PlayerControl.server => Icons.dns_outlined,
    PlayerControl.streams || PlayerControl.quality => Icons.hd_outlined,
    PlayerControl.orientation => Icons.screen_lock_landscape_outlined,
    PlayerControl.fullscreen => Icons.fullscreen_rounded,
    PlayerControl.back => Icons.arrow_back_ios_new_outlined,
    PlayerControl.comments => Icons.comment_outlined,
    PlayerControl.fit => Icons.fit_screen_rounded,
    PlayerControl.screenshot => Icons.camera_alt_outlined,
    PlayerControl.pip => Icons.picture_in_picture_alt_rounded,
    PlayerControl.settings => Icons.settings_outlined,
    _ => Icons.more_horiz,
  };

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 16 / 9,
    child: ClipRRect(borderRadius: BorderRadius.circular(12), child: DecoratedBox(
      decoration: const BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color(0xff334768), Color(0xff675271), Color(0xff223749)],
      )),
      child: FittedBox(fit: BoxFit.contain, child: SizedBox(width: 720, height: 405,
        child: Material(type: MaterialType.transparency, child: MediaQuery.removePadding(
          context: context, removeBottom: true,
          child: PlayerLayoutSurface(
            layout: layout, selected: selected, onSelect: onSelect, onMove: onMove,
            actions: {for (final c in PlayerControl.values)
              if (!specialControls.contains(c)) c: AppActionItem(icon: icon(c),
                label: switch (c) {PlayerControl.quality => '1080p', PlayerControl.server => 'Default', PlayerControl.streams => 'Auto', _ => null},
                onTap: () {})},
            specials: {
              PlayerControl.title: const SizedBox(width: 180, child: PlayerTitle(title: 'Sample title', subtitle: 'Episode 12')),
              PlayerControl.time: const PlayerTimeText(position: Duration(minutes: 8, seconds: 42), duration: Duration(minutes: 23, seconds: 14)),
              PlayerControl.subDub: PlayerActionButton(displayText: 'SUB', onTap: () {}, isHighlighted: true,
                highlightedAccentColor: Theme.of(context).colorScheme.secondary,
                highlightedBackgroundColor: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.1)),
              PlayerControl.skip: PlayerQuickSkipButton(skipDuration: 10, onTap: () {}),
            },
            timeline: IgnorePointer(child: PlayerTimeline(value: 0.38, buffer: 0.6, max: 1,
              trackHeight: layout.seekHeight, layout: layout, onChanged: (_) {})),
          ),
        )),
      )),
    )),
  );
}

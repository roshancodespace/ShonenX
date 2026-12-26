import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/player/domain/player_layout.dart';
import 'package:shonenx/features/player/presentation/widgets/player_controls.dart';
import 'package:shonenx/features/player/providers/player_layout_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/utils/text_file_picker.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_dialog.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_slider.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:shonenx/shared/widgets/app_text_field.dart';

class PlayerLayoutEditor extends ConsumerStatefulWidget {
  const PlayerLayoutEditor({super.key});

  static Future<void> show(BuildContext context) async {
    await AppSheet.show(
      context: context,
      title: 'Player layout',
      child: const PlayerLayoutEditor(),
    );
  }

  @override
  ConsumerState<PlayerLayoutEditor> createState() => _PlayerLayoutEditorState();
}

enum _Region { center, left, right }

class _PlayerLayoutEditorState extends ConsumerState<PlayerLayoutEditor> {
  late PlayerLayout _draft;
  _Region _region = _Region.center;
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

  List<PlayerControl> get _controls => switch (_region) {
    _Region.center => _draft.center,
    _Region.left => _draft.left,
    _Region.right => _draft.right,
  };

  void _replace(List<PlayerControl> controls) {
    _edit(switch (_region) {
      _Region.center => _draft.copyWith(center: controls),
      _Region.left => _draft.copyWith(left: controls),
      _Region.right => _draft.copyWith(right: controls),
    });
  }

  void _reorder(int index, int delta) {
    final controls = _controls.toList();
    final item = controls.removeAt(index);
    controls.insert(index + delta, item);
    _replace(controls);
  }

  void _move(PlayerControl control) {
    final left = _draft.left.where((c) => c != control).toList();
    final right = _draft.right.where((c) => c != control).toList();
    (_region == _Region.left ? right : left).add(control);
    _edit(_draft.copyWith(left: left, right: right));
  }

  Future<void> _import() async {
    try {
      final content = await TextFilePicker.read(['json']);
      if (content != null && mounted) _edit(PlayerLayout.decode(content));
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
    final current = _draft.name;
    final controls = _controls;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: _LayoutPreview(layout: _draft),
          ),
          SettingsSection(
            title: 'Layout',
            children: [
              SettingsDropdownTile<String>(
                icon: Icons.dashboard_outlined,
                title: 'Preset',
                value: current,
                items: [
                  if (!layouts.any((layout) => layout.name == current))
                    DropdownMenuItem(value: current, child: Text(current)),
                  for (final layout in layouts)
                    DropdownMenuItem(
                      value: layout.name,
                      child: Text(layout.name),
                    ),
                ],
                onChanged: (value) {
                  if (value == null || !layouts.any((p) => p.name == value)) return;
                  setState(() {
                    _draft = layouts.firstWhere((p) => p.name == value);
                    _dirty = false;
                  });
                },
              ),
              SettingsActionTile(
                icon: Icons.restart_alt,
                title: 'Restore original',
                onTap: () => setState(() {
                  _draft = PlayerLayout.original;
                  _dirty = false;
                }),
              ),
              SettingsActionTile(
                icon: Icons.file_download_outlined,
                title: 'Import layout',
                onTap: _import,
              ),
              SettingsActionTile(
                icon: Icons.file_upload_outlined,
                title: 'Export layout',
                onTap: _export,
              ),
              if (saved.any((p) => p.name == _draft.name))
                SettingsActionTile(
                  icon: Icons.delete_outline,
                  title: 'Delete saved layout',
                  onTap: () async {
                    await ref.read(playerLayoutProvider.notifier).delete(_draft.name);
                    if (mounted) setState(() {});
                  },
                ),
            ],
          ),
          SettingsSection(
            title: 'Controls',
            children: [
              SettingsDropdownTile<_Region>(
                icon: Icons.view_quilt_outlined,
                title: 'Region',
                value: _region,
                items: const [
                  DropdownMenuItem(value: _Region.center, child: Text('Center')),
                  DropdownMenuItem(value: _Region.left, child: Text('Above progress')),
                  DropdownMenuItem(value: _Region.right, child: Text('Below progress')),
                ],
                onChanged: (region) {
                  if (region != null) setState(() => _region = region);
                },
              ),
              for (var i = 0; i < controls.length; i++)
                SettingsActionTile(
                  title: controls[i].label,
                  trailing: AppActionButtonGroup(
                    items: [
                      AppActionItem(
                        icon: Icons.keyboard_arrow_up,
                        tooltip: 'Move up',
                        onTap: i == 0 ? null : () => _reorder(i, -1),
                        enabled: i > 0,
                      ),
                      AppActionItem(
                        icon: Icons.keyboard_arrow_down,
                        tooltip: 'Move down',
                        onTap: i == controls.length - 1 ? null : () => _reorder(i, 1),
                        enabled: i < controls.length - 1,
                      ),
                      if (_region != _Region.center)
                        AppActionItem(
                          icon: Icons.swap_vert,
                          tooltip: 'Move to other row',
                          onTap: () => _move(controls[i]),
                        ),
                      if (_region == _Region.center &&
                          controls[i] != PlayerControl.playPause)
                        AppActionItem(
                          icon: Icons.visibility_off_outlined,
                          tooltip: 'Hide',
                          onTap: () => _replace(controls.where((c) => c != controls[i]).toList()),
                        ),
                      if (_region != _Region.center &&
                          ![PlayerControl.lock, PlayerControl.orientation, PlayerControl.fullscreen].contains(controls[i]))
                        AppActionItem(
                          icon: _draft.hidden.contains(controls[i])
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          tooltip: 'Toggle visibility',
                          onTap: () {
                            final hidden = _draft.hidden.toList();
                            if (!hidden.remove(controls[i])) hidden.add(controls[i]);
                            _edit(_draft.copyWith(hidden: hidden));
                          },
                        ),
                    ],
                  ),
                ),
              if (_region == _Region.center)
                for (final control in PlayerLayout.centerControls)
                  if (!controls.contains(control))
                    SettingsActionTile(
                      icon: Icons.add,
                      title: control.label,
                      onTap: () => _replace([...controls, control]),
                    ),
            ],
          ),
          SettingsSection(
            title: 'Appearance',
            children: [
              SettingsSwitchTile(
                icon: Icons.title,
                title: 'Show title',
                value: _draft.showTitle,
                onChanged: (v) => _edit(_draft.copyWith(showTitle: v)),
              ),
              SettingsSliderTile(
                icon: Icons.format_size,
                title: 'Center control size',
                value: _draft.centerScale,
                min: 0.65,
                max: 1.2,
                divisions: 11,
                label: '${(_draft.centerScale * 100).round()}%',
                onChanged: (v) => _edit(_draft.copyWith(centerScale: v)),
              ),
              SettingsSliderTile(
                icon: Icons.linear_scale,
                title: 'Seek bar thickness',
                value: _draft.seekHeight,
                min: 2,
                max: 12,
                label: _draft.seekHeight.round().toString(),
                onChanged: (v) => _edit(_draft.copyWith(seekHeight: v)),
              ),
              SettingsSliderTile(
                icon: Icons.opacity,
                title: 'Overlay strength',
                value: _draft.overlayStrength,
                min: 0.4,
                max: 1,
                divisions: 6,
                label: '${(_draft.overlayStrength * 100).round()}%',
                onChanged: (v) => _edit(_draft.copyWith(overlayStrength: v)),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: AppButton(
              label: _dirty ? 'Save and apply' : 'Apply',
              isLoading: _saving,
              isExpanded: true,
              onPressed: _apply,
            ),
          ),
        ],
      ),
    );
  }
}

class _LayoutPreview extends StatelessWidget {
  final PlayerLayout layout;
  const _LayoutPreview({required this.layout});

  IconData _icon(PlayerControl c) => switch (c) {
    PlayerControl.previous => Icons.skip_previous_outlined,
    PlayerControl.playPause => Icons.play_arrow,
    PlayerControl.next => Icons.skip_next_outlined,
    PlayerControl.lock => Icons.lock_outline,
    PlayerControl.torrent => Icons.network_check,
    PlayerControl.subtitles => Icons.subtitles_outlined,
    PlayerControl.audio => Icons.audiotrack_outlined,
    PlayerControl.episodes => Icons.list,
    PlayerControl.server => Icons.dns_outlined,
    PlayerControl.streams => Icons.hd_outlined,
    PlayerControl.orientation => Icons.screen_rotation_outlined,
    PlayerControl.fullscreen => Icons.fullscreen,
  };

  Widget _row(List<PlayerControl> controls, {double size = 19}) =>
      AppActionButtonGroup(
        height: 36,
        foregroundColor: Colors.white,
        borderColor: Colors.white30,
        iconSize: size,
        items: [
          for (final control in controls)
            if (!layout.hidden.contains(control))
              AppActionItem(icon: _icon(control), onTap: () {}),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: ColoredBox(
          color: colors.surfaceContainerHighest,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.85 * layout.overlayStrength),
                  Colors.black.withValues(alpha: 0.15),
                  Colors.black.withValues(alpha: layout.overlayStrength),
                ],
              ),
            ),
            child: FittedBox(
              fit: BoxFit.contain,
              child: SizedBox(
                width: 480,
                height: 270,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: IgnorePointer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                            const SizedBox(width: 8),
                            if (layout.showTitle)
                              const Text('Episode 12', style: TextStyle(color: Colors.white)),
                            const Spacer(),
                            const Icon(Icons.settings_outlined, color: Colors.white),
                          ],
                        ),
                        Expanded(
                          child: Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (final control in layout.center)
                                  if (control == PlayerControl.playPause)
                                    PlayerPlayPauseButton(
                                      isPlaying: false,
                                      scale: layout.centerScale * 0.65,
                                      onToggle: () {},
                                    )
                                  else
                                    PlayerEpisodeNavButton(
                                      isNext: control == PlayerControl.next,
                                      isEnabled: true,
                                      scale: layout.centerScale * 0.65,
                                      onTap: () {},
                                    ),
                              ],
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: FittedBox(fit: BoxFit.scaleDown, child: _row(layout.left)),
                        ),
                        AppSlider(
                          value: 0.4,
                          trackHeight: layout.seekHeight,
                          activeTrackColor: colors.primaryContainer,
                          thumbColor: colors.onPrimaryContainer,
                          onChanged: (_) {},
                        ),
                        Row(
                          children: [
                            const Text('08:42 / 23:14', style: TextStyle(color: Colors.white)),
                            const SizedBox(width: 8),
                            Expanded(child: FittedBox(alignment: Alignment.centerRight, fit: BoxFit.scaleDown, child: _row(layout.right))),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

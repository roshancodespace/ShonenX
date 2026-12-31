import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/shell/shell_island.dart';
import 'package:shonenx/core/shell/shell_models.dart';
import 'package:shonenx/core/shell/shell_prefs_provider.dart';
import 'package:shonenx/core/shell/shell_theme.dart';
import 'package:shonenx/features/player/domain/player_layout.dart';
import 'package:shonenx/features/player/presentation/widgets/player_layout_control_menu.dart';
import 'package:shonenx/features/player/presentation/widgets/player_layout_editor_preview.dart';
import 'package:shonenx/features/player/providers/player_layout_provider.dart';
import 'package:shonenx/shared/utils/text_file_picker.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_dialog.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:shonenx/shared/widgets/app_text_field.dart';

class PlayerLayoutEditor extends ConsumerStatefulWidget {
  const PlayerLayoutEditor({super.key});

  static Future<void> show(BuildContext context) async {
    await Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const PlayerLayoutEditor(),
      ),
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

  Future<void> _openControlMenu(
    PlayerControl control,
    Offset globalPosition,
    ShellTheme shellTheme,
  ) async {
    setState(() => _selected = control);
    await showPlayerControlMenu(
      context: context,
      anchor: globalPosition,
      shellTheme: shellTheme,
      control: control,
      readLayout: () => _draft,
      onEdit: _edit,
      onMove: _move,
      onStyle: _style,
    );
    if (mounted) setState(() => _selected = null);
  }

  Future<void> _openTimelineMenu(BuildContext btnCtx, ShellTheme shellTheme) async {
    final box = btnCtx.findRenderObject() as RenderBox?;
    final anchor = box == null
        ? Offset(MediaQuery.sizeOf(context).width * 0.75, 64)
        : box.localToGlobal(Offset(box.size.width / 2, box.size.height));
    await showPlayerTimelineMenu(
      context: context,
      anchor: anchor,
      shellTheme: shellTheme,
      readLayout: () => _draft,
      onEdit: _edit,
    );
  }

  void _openAddControl(PlayerLayout layout, List<PlayerControl> available) {
    AppSheet.showSelector<PlayerControl>(
      context: context,
      title: 'Add control',
      items: available,
      selectedValue: null,
      itemLabel: (c) => c.label,
      onChanged: (c) => _move(c, PlayerRegion.topEnd, null),
    );
  }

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

  Future<void> _deleteSaved() async {
    await ref.read(playerLayoutProvider.notifier).delete(_draft.name);
    if (mounted) _selectPreset(PlayerLayout.original);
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

  Widget _buildTopBar({
    required ShellTheme shellTheme,
    required PlayerLayout layout,
    required List<PlayerLayout> layouts,
    required int matching,
    required List<PlayerControl> available,
    required bool isCustomSaved,
    required bool compact,
  }) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(compact ? 10 : 16, 10, compact ? 10 : 16, 4),
      child: Row(
        children: [
          Flexible(
            child: ShellIsland(
              theme: shellTheme,
              layoutMode: ShellLayoutMode.floating,
              edge: ShellEdge.top,
              cornerRadiusOverride: 999,
              minHeight: 46,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                    visualDensity: VisualDensity.compact,
                    color: cs.onSurface,
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 2),
                  Flexible(
                    child: SizedBox(
                      height: 34,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        shrinkWrap: true,
                        itemCount: layouts.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 6),
                        itemBuilder: (_, i) => AppChip(
                          label: layouts[i].name,
                          selected: matching == i,
                          showBorder: false,
                          showCheckmark: false,
                          onSelected: (_) => _selectPreset(layouts[i]),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          ShellIsland(
            theme: shellTheme,
            layoutMode: ShellLayoutMode.floating,
            edge: ShellEdge.top,
            cornerRadiusOverride: 999,
            minHeight: 46,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (available.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.add_rounded, size: 20),
                    visualDensity: VisualDensity.compact,
                    color: cs.onSurface,
                    tooltip: 'Add control',
                    onPressed: () => _openAddControl(layout, available),
                  ),
                Builder(
                  builder: (btnCtx) => IconButton(
                    icon: const Icon(Icons.linear_scale_rounded, size: 19),
                    visualDensity: VisualDensity.compact,
                    color: cs.onSurface,
                    tooltip: 'Timeline & overlay',
                    onPressed: () => _openTimelineMenu(btnCtx, shellTheme),
                  ),
                ),
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_horiz_rounded, color: cs.onSurfaceVariant),
                  tooltip: 'More',
                  onSelected: (value) {
                    if (value == 'import') _import();
                    if (value == 'export') _export();
                    if (value == 'delete') _deleteSaved();
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'import',
                      child: ListTile(
                        dense: true,
                        leading: Icon(Icons.file_download_outlined, size: 20),
                        title: Text('Import JSON'),
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'export',
                      child: ListTile(
                        dense: true,
                        leading: Icon(Icons.file_upload_outlined, size: 20),
                        title: Text('Export JSON'),
                      ),
                    ),
                    if (isCustomSaved)
                      const PopupMenuItem(
                        value: 'delete',
                        child: ListTile(
                          dense: true,
                          leading: Icon(Icons.delete_outline_rounded, size: 20),
                          title: Text('Delete layout'),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 2),
                AppButton(
                  label: _dirty ? 'Save' : 'Apply',
                  size: AppButtonSize.small,
                  isLoading: _saving,
                  onPressed: _apply,
                ),
                const SizedBox(width: 2),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final saved = ref.read(playerLayoutProvider.notifier).saved;
    final layouts = [...PlayerLayout.presets, ...saved];
    final matching = layouts.indexWhere((p) => p.encode() == _draft.encode());
    final layout = _draft.editable();
    final available = PlayerControl.values
        .where((c) => layout.regionOf(c) == null)
        .toList();
    final isCustomSaved = saved.any((p) => p.name == _draft.name);
    final shellPrefs = ref.watch(shellPrefsProvider);
    final cs = Theme.of(context).colorScheme;
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 640;
    final shellTheme = ShellTheme.resolve(
      shellPrefs.style,
      cs,
      layoutMode: ShellLayoutMode.floating,
      screenWidth: width,
    );

    return Scaffold(
      backgroundColor: const Color(0xff0b0c10),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(
              shellTheme: shellTheme,
              layout: layout,
              layouts: layouts,
              matching: matching,
              available: available,
              isCustomSaved: isCustomSaved,
              compact: compact,
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(compact ? 10 : 20),
                  child: PlayerLayoutEditorPreview(
                    layout: layout,
                    selected: _selected,
                    onSelectAt: (control, pos) =>
                        _openControlMenu(control, pos, shellTheme),
                    onMove: _move,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shonenx/features/player/providers/media_kit_prefs_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';

class MpvShaderSettings extends ConsumerWidget {
  const MpvShaderSettings({super.key});

  static Future<void> show(BuildContext context) async {
    await AppSheet.show(
      context: context,
      title: 'Shaders',
      child: const SingleChildScrollView(child: MpvShaderSettings()),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(mediaKitPrefsProvider);
    final notifier = ref.read(mediaKitPrefsProvider.notifier);
    return SettingsSection(
      title: 'GLSL shaders',
      subtitle: 'Applied in order. Support depends on the MPV renderer.',
      children: [
        for (var i = 0; i < prefs.shaders.length; i++)
          SettingsActionTile(
            title: p.basename(prefs.shaders[i]),
            trailing: AppActionButtonGroup(
              items: [
                AppActionItem(
                  icon: prefs.disabledShaders.contains(prefs.shaders[i])
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  tooltip: 'Toggle shader',
                  onTap: () {
                    final disabled = prefs.disabledShaders.toList();
                    if (!disabled.remove(prefs.shaders[i])) disabled.add(prefs.shaders[i]);
                    notifier.updatePrefs(prefs.copyWith(disabledShaders: disabled));
                  },
                ),
                AppActionItem(
                  icon: Icons.arrow_upward,
                  tooltip: 'Move up',
                  enabled: i > 0,
                  onTap: i == 0 ? null : () {
                    final shaders = prefs.shaders.toList();
                    shaders.insert(i - 1, shaders.removeAt(i));
                    notifier.updatePrefs(prefs.copyWith(shaders: shaders));
                  },
                ),
                AppActionItem(
                  icon: Icons.delete_outline,
                  tooltip: 'Remove',
                  onTap: () {
                    final path = prefs.shaders[i];
                    notifier.updatePrefs(prefs.copyWith(
                      shaders: prefs.shaders.where((value) => value != path).toList(),
                      disabledShaders: prefs.disabledShaders.where((value) => value != path).toList(),
                    ));
                  },
                ),
              ],
            ),
          ),
        SettingsActionTile(
          icon: Icons.add,
          title: 'Import shader',
          onTap: () async {
            try {
              final result = await FilePicker.platform.pickFiles(
                type: FileType.custom,
                allowedExtensions: ['glsl', 'hook'],
                allowMultiple: true,
              );
              if (result == null || !context.mounted) return;
              final root = await getApplicationSupportDirectory();
              final directory = Directory(p.join(root.path, 'mpv-shaders'));
              await directory.create(recursive: true);
              final imported = <String>[];
              for (final file in result.files) {
                if (file.path == null || file.size > 4 * 1024 * 1024) continue;
                final folder = await directory.createTemp('shader-');
                final target = p.join(folder.path, p.basename(file.name).replaceAll(RegExp(r'[:;]'), '_'));
                await File(file.path!).copy(target);
                imported.add(target);
              }
              if (context.mounted && imported.isNotEmpty) {
                final current = ref.read(mediaKitPrefsProvider);
                notifier.updatePrefs(current.copyWith(shaders: [...current.shaders, ...imported]));
              }
            } catch (_) {
              if (context.mounted) AppSnackbar.error(context, 'Could not import shader');
            }
          },
        ),
      ],
    );
  }
}

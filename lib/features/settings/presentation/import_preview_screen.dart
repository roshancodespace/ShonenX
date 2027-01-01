import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/shared/providers/backup_provider.dart';
import 'package:shonenx/core/services/backup_service.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';

class ImportPreviewScreen extends ConsumerStatefulWidget {
  final BackupManifest manifest;

  const ImportPreviewScreen({super.key, required this.manifest});

  @override
  ConsumerState<ImportPreviewScreen> createState() =>
      _ImportPreviewScreenState();
}

class _ImportPreviewScreenState extends ConsumerState<ImportPreviewScreen> {
  late final Set<BackupCategory> _selected;
  Map<BackupCategory, int>? _existingCounts;
  bool _loading = true;
  bool _importing = false;

  @override
  void initState() {
    super.initState();
    _selected = Set.from(widget.manifest.categories)
      ..remove(BackupCategory.activity);
    _loadCounts();
  }

  Future<void> _loadCounts() async {
    final counts = await ref.read(backupServiceProvider).getExistingCounts();
    if (mounted) {
      setState(() {
        _existingCounts = counts;
        _loading = false;
      });
    }
  }

  Future<void> _confirmImport() async {
    if (_selected.isEmpty) return;
    setState(() => _importing = true);

    try {
      await ref
          .read(backupServiceProvider)
          .importData(widget.manifest, _selected);
      if (mounted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.t.backup.restoredSuccess),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.t.backup.importFailed(error: e.toString())),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final manifest = widget.manifest;

    final t = context.t;

    return AppScaffold(
      title: t.backup.importPreviewTitle,
      body: _loading
          ? const Center(
              child: AppProgressIndicator(type: AppProgressType.circular),
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 50),
              children: [
                // File info
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                  leading: Icon(
                    Icons.description_outlined,
                    color: colorScheme.primary,
                  ),
                  title: Text(
                    context.t.settings.shonenxBackup,
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    'v${manifest.appVersion} • ${_fmtDate(manifest.exportDate)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),

                // Warning
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: Text(
                    t.backup.importWarning,
                    style: TextStyle(fontSize: 12, color: colorScheme.error),
                  ),
                ),

                SettingsSection(
                  title: t.backup.categoriesSection,
                  children: [
                    for (final cat in manifest.categories) ...[
                      SettingsSwitchTile(
                        icon: cat.icon,
                        title: cat.label,
                        subtitle: _subtitle(cat),
                        value: _selected.contains(cat),
                        onChanged: (v) => setState(() {
                          v ? _selected.add(cat) : _selected.remove(cat);
                        }),
                      ),
                    ],
                  ],
                ),

                // Import action
                SettingsActionTile(
                  icon: Icons.download_done_outlined,
                  title: t.backup.confirmImport,
                  subtitle: _importing
                      ? t.backup.importing
                      : t.backup.categoriesSelected(
                          count: _selected.length.toString(),
                        ),
                  isDestructive: true,
                  onTap: _importing || _selected.isEmpty
                      ? null
                      : _confirmImport,
                  trailing: _importing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: AppProgressIndicator(
                            type: AppProgressType.circular,
                            strokeWidth: 2,
                          ),
                        )
                      : null,
                ),

                const SizedBox(height: 40),
              ],
            ),
    );
  }

  String _subtitle(BackupCategory cat) {
    final incoming = widget.manifest.countFor(cat);
    final existing = _existingCounts?[cat] ?? 0;
    if (cat == BackupCategory.activity) {
      return '$incoming activity records · merges with existing data';
    }
    if (cat.isPreferences) {
      return '$incoming settings · updates matching preferences';
    }
    if (existing > 0 && _selected.contains(cat)) {
      return context.t.backup.itemsReplace(
        incoming: incoming.toString(),
        existing: existing.toString(),
      );
    }
    return context.t.backup.itemsCount(count: incoming.toString());
  }

  String _fmtDate(DateTime d) {
    const m = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final p = d.hour < 12 ? 'AM' : 'PM';
    return '${m[d.month - 1]} ${d.day}, ${d.year} $h:${d.minute.toString().padLeft(2, '0')} $p';
  }
}

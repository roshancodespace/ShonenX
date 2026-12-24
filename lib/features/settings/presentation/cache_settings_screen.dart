import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/caching/cache_config.dart';
import 'package:shonenx/core/caching/cache_manager.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';

class CacheSettingsScreen extends ConsumerStatefulWidget {
  const CacheSettingsScreen({super.key});

  @override
  ConsumerState<CacheSettingsScreen> createState() =>
      _CacheSettingsScreenState();
}

class _CacheSettingsScreenState extends ConsumerState<CacheSettingsScreen> {
  int _totalCacheSize = 0;

  @override
  void initState() {
    super.initState();
    _loadCacheData();
  }

  Future<void> _loadCacheData() async {
    final cacheManager = ref.read(cacheManagerProvider);
    final size = await cacheManager.getCacheSize();
    if (mounted) {
      setState(() {
        _totalCacheSize = size;
      });
    }
  }

  String _formatBytes(int bytes) {
    if (bytes >= 1024 * 1024 * 1024) {
      final gb = bytes / (1024 * 1024 * 1024);
      return gb % 1 == 0 ? '${gb.toInt()} GB' : '${gb.toStringAsFixed(1)} GB';
    } else {
      final mb = bytes / (1024 * 1024);
      return mb % 1 == 0 ? '${mb.toInt()} MB' : '${mb.toStringAsFixed(1)} MB';
    }
  }

  @override
  Widget build(BuildContext context) {
    final cacheConfig = ref.watch(cacheConfigProvider);
    final notifier = ref.read(cacheConfigProvider.notifier);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final maxCacheSize = cacheConfig.maxCacheSize;
    final usedFraction = maxCacheSize > 0
        ? (_totalCacheSize / maxCacheSize).clamp(0.0, 1.0)
        : 0.0;

    final double pct = usedFraction * 100;
    final String pctLabel;
    if (_totalCacheSize == 0) {
      pctLabel = '0%';
    } else if (pct < 0.1) {
      pctLabel = '<0.1%';
    } else if (pct < 1.0) {
      pctLabel = '${pct.toStringAsFixed(1)}%';
    } else {
      pctLabel = '${pct.toStringAsFixed(0)}%';
    }

    final visualFraction = _totalCacheSize > 0
        ? usedFraction.clamp(0.02, 1.0)
        : 0.0;

    return AppScaffold(
      title: context.t.settings.cache,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 50),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 16.0,
              horizontal: 8.0,
            ),
            child: Row(
              children: [
                SizedBox(
                  height: 80,
                  width: 80,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0.0, end: visualFraction),
                        duration: const Duration(milliseconds: 900),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, child) {
                          return SizedBox(
                            height: 70,
                            width: 70,
                            child: AppProgressIndicator(
                              type: AppProgressType.circular,
                              value: value,
                              strokeWidth: 6,
                              trackColor: cs.surfaceContainerHighest,
                              color: value > 0.85 ? cs.error : cs.primary,
                            ),
                          );
                        },
                      ),
                      Text(
                        pctLabel,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: pctLabel.length > 4 ? 10 : 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.t.cache.storageUsage,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.t.cache.usedOutOf(
                          used: (_totalCacheSize / 1024 / 1024).toStringAsFixed(
                            2,
                          ),
                          total: _formatBytes(maxCacheSize),
                        ),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        context.t.cache.isarActive,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: cs.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 32),
          SettingsSection(
            title: context.t.cache.sectionTitle,
            children: [
              SettingsSwitchTile(
                icon: Icons.cached_outlined,
                title: context.t.cache.enableHttp,
                subtitle: context.t.cache.enableHttpSubtitle,
                value: cacheConfig.enableCaching,
                onChanged: (val) {
                  notifier.setEnableCaching(val);
                },
              ),
              SettingsSwitchTile(
                icon: Icons.refresh_rounded,
                title: context.t.cache.bypassTitle,
                subtitle: context.t.cache.bypassSubtitle,
                value: cacheConfig.bypassCache,
                onChanged: (val) {
                  notifier.setBypassCache(val);
                },
              ),
              SettingsDropdownTile<int>(
                icon: Icons.storage_outlined,
                title: context.t.settings.maxCacheSize,
                value: cacheConfig.maxCacheSize,
                items: const [
                  DropdownMenuItem(
                    value: 100 * 1024 * 1024,
                    child: Text('100 MB'),
                  ),
                  DropdownMenuItem(
                    value: 250 * 1024 * 1024,
                    child: Text('250 MB'),
                  ),
                  DropdownMenuItem(
                    value: 500 * 1024 * 1024,
                    child: Text('500 MB'),
                  ),
                  DropdownMenuItem(
                    value: 1024 * 1024 * 1024,
                    child: Text('1 GB'),
                  ),
                ],
                onChanged: cacheConfig.enableCaching
                    ? (val) {
                        if (val != null) {
                          notifier.setMaxCacheSize(val);
                        }
                      }
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 20),
          SettingsSection(
            title: context.t.cache.globalActions,
            child: SettingsActionTile(
              icon: Icons.delete_forever_outlined,
              title: context.t.settings.clearEntireCache,
              subtitle: context.t.cache.clearEntireSubtitle,
              isDestructive: true,
              onTap: () async {
                await ref.read(cacheManagerProvider).clearCache();
                await _loadCacheData();
              },
            ),
          ),
        ],
      ),
    );
  }
}

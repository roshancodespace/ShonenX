import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/caching/cache_config.dart';
import 'package:shonenx/core/caching/cache_manager.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_definition.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:shonenx/shared/widgets/confirmation_bottom_sheet.dart';

const _megabyte = 1024 * 1024;
const _gigabyte = 1024 * _megabyte;
const _cacheSizes = [
  100 * _megabyte,
  250 * _megabyte,
  500 * _megabyte,
  _gigabyte,
];

final _cache = SettingsSource(
  cacheConfigProvider,
  cacheConfigProvider.notifier,
);
final _cacheSizeProvider = FutureProvider.autoDispose<int>(
  (ref) => ref.watch(cacheManagerProvider).getCacheSize(),
);

String _formatBytes(int bytes) => bytes >= _gigabyte
    ? '${(bytes / _gigabyte).toStringAsFixed(bytes % _gigabyte == 0 ? 0 : 1)} GB'
    : '${(bytes / _megabyte).round()} MB';

final cacheSettings = SettingsPageDefinition(
  title: (l10n) => l10n.settingsCache,
  sections: [
    SettingsSectionDefinition(
      id: 'cache-storage',
      title: (l10n) => l10n.cacheStorageUsage,
      settings: [
        SettingDefinition(
          id: 'cache-clear',
          title: (l10n) => l10n.settingsClearEntireCache,
          keywords: 'disk space images thumbnails clear cache',
          builder: (_, _, title) => _CacheStorage(title: title),
        ),
      ],
    ),
    SettingsSectionDefinition(
      id: 'cache-config',
      title: (l10n) => l10n.cacheSectionTitle,
      settings: [
        SettingDefinition.toggle(
          id: 'cache-http',
          title: (l10n) => l10n.cacheEnableHttp,
          subtitle: (l10n) => l10n.cacheEnableHttpSubtitle,
          icon: Icons.cached_outlined,
          binding: _cache.bind(
            (p) => p.enableCaching,
            (n, v) => n.setEnableCaching(v),
          ),
        ),
        SettingDefinition.toggle(
          id: 'cache-bypass',
          title: (l10n) => l10n.cacheBypassTitle,
          subtitle: (l10n) => l10n.cacheBypassSubtitle,
          icon: Icons.refresh_rounded,
          binding: _cache.bind(
            (p) => p.bypassCache,
            (n, v) => n.setBypassCache(v),
          ),
        ),
        SettingDefinition.select(
          id: 'cache-max-size',
          title: (l10n) => l10n.settingsMaxCacheSize,
          icon: Icons.storage_outlined,
          binding: _cache.bind(
            (p) => p.maxCacheSize,
            (n, v) => n.setMaxCacheSize(v),
          ),
          options: _cacheSizes,
          optionLabel: (value, _) => _formatBytes(value),
          enabledWhen: (ref) =>
              ref.watch(cacheConfigProvider.select((p) => p.enableCaching)),
        ),
      ],
    ),
  ],
);

class _CacheStorage extends ConsumerStatefulWidget {
  const _CacheStorage({required this.title});

  final String title;

  @override
  ConsumerState<_CacheStorage> createState() => _CacheStorageState();
}

class _CacheStorageState extends ConsumerState<_CacheStorage> {
  bool _clearing = false;

  Future<void> _clear() async {
    if (_clearing || !mounted) return;
    setState(() => _clearing = true);
    try {
      await ref.read(cacheManagerProvider).clearCache();
      if (!mounted) return;
      ref.invalidate(_cacheSizeProvider);
    } catch (error) {
      if (mounted) AppSnackbar.error(context, error.toString());
    } finally {
      if (mounted) setState(() => _clearing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final usage = ref.watch(_cacheSizeProvider);
    final limit = ref.watch(cacheConfigProvider.select((p) => p.maxCacheSize));
    final l10n = context.l10n;
    return AbsorbPointer(
      absorbing: _clearing,
      child: SettingsActionTile(
        icon: Icons.delete_forever_outlined,
        title: widget.title,
        subtitle: usage.when(
          data: (bytes) => l10n.cacheUsedOutOf(
            (bytes / _megabyte).toStringAsFixed(2),
            _formatBytes(limit),
          ),
          loading: () => null,
          error: (_, _) => l10n.commonError,
        ),
        trailing: _clearing
            ? const SizedBox.square(
                dimension: 20,
                child: AppProgressIndicator(type: AppProgressType.circular),
              )
            : null,
        isDestructive: true,
        onTap: () => ConfirmationBottomSheet.show(
          context,
          title: widget.title,
          message: l10n.cacheClearEntireSubtitle,
          confirmText: l10n.commonClear,
          cancelText: l10n.commonCancel,
          isDestructive: true,
          onConfirm: _clear,
        ),
      ),
    );
  }
}

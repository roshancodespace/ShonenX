import 'dart:async';

import 'package:flutter/services.dart';
import 'package:shonenx/features/settings/presentation/extension_batch_tab.dart';

import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_dropdown.dart';
import 'package:shonenx/shared/widgets/app_expandable.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:shonenx/source_engine/framework_integration.dart';

import 'package:shonenx/shared/widgets/app_text_field.dart';

/// Tabbed debug workbench for testing all [ExtensionFramework] features
/// using ShonenX's shared M3 Expressive UI components.
class ExtensionFrameworkDebugScreen extends ConsumerStatefulWidget {
  const ExtensionFrameworkDebugScreen({super.key});

  @override
  ConsumerState<ExtensionFrameworkDebugScreen> createState() =>
      _ExtensionFrameworkDebugScreenState();
}

class _ExtensionFrameworkDebugScreenState
    extends ConsumerState<ExtensionFrameworkDebugScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  String _selectedEngineId = 'aniyomi';
  final _searchController = TextEditingController(text: 'one piece');
  final _catalogFilterController = TextEditingController();

  bool _jvmAvailable = false;
  bool _busy = false;
  bool _batchBusy = false;
  String _statusLine = 'Idle';
  double? _progress;

  List<ExtensionSource> _installed = const [];
  ExtensionSource? _selectedSource;
  List<MediaItem> _mediaItems = const [];
  MediaDetail? _detail;
  List<PageImage> _pages = const [];
  List<VideoStream> _videos = const [];
  final List<LogRecord> _logs = [];
  final _logVersion = ValueNotifier<int>(0);
  Timer? _logRefresh;
  bool _showLogs = false;
  bool _errorsOnly = true;
  bool _manualTest = false;
  String? _chapterText;

  CancellationToken? _activeToken;
  StreamSubscription<LogRecord>? _logSub;
  StreamSubscription<RuntimeStatus>? _runtimeSub;

  void _update(VoidCallback action) {
    if (mounted) setState(action);
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    unawaited(_activeToken?.cancel() ?? Future<void>.value());
    _logSub?.cancel();
    _logRefresh?.cancel();
    _logVersion.dispose();
    _runtimeSub?.cancel();
    _searchController.dispose();
    _catalogFilterController.dispose();
    super.dispose();
  }

  void _attachListeners(ShonenXExtensionService service) {
    _logSub ??= service.framework.logger.stream.listen((record) {
      if (!mounted) return;
      _logs.add(record);
      if (_logs.length > 2000) _logs.removeAt(0);
      _logRefresh ??= Timer(const Duration(milliseconds: 250), () {
        _logRefresh = null;
        if (mounted) _logVersion.value++;
      });
    });
    final jvm = service.framework.runtimes.find('jvm');
    if (jvm != null) {
      _runtimeSub ??= jvm.statusStream.listen((_) {
        if (!mounted) return;
        if (_tabController.index == 2 && !_showLogs && !_busy) {
          _update(() {});
        }
      });
    }
  }

  Future<void> _runTask(
    ShonenXExtensionService service,
    String label,
    Future<void> Function() action,
  ) async {
    if (_busy || _batchBusy) return;
    service.framework.logger.info('DebugUI', 'Starting: $label');
    _update(() {
      _busy = true;
      _statusLine = label;
      _progress = null;
    });
    try {
      await action();
      service.framework.logger.info('DebugUI', 'Completed: $label');
    } catch (e, st) {
      service.framework.logger.error(
        'DebugUI',
        '$label failed: $e',
        error: e,
        stackTrace: st,
      );
      if (mounted) {
        _update(() => _statusLine = 'Error ($label): $e');
        AppSnackbar.show(
          context,
          message: '$label failed: $e',
          type: AppSnackbarType.error,
        );
      }
    } finally {
      if (mounted) {
        _update(() {
          _busy = false;
          _activeToken = null;
          _progress = null;
        });
      }
    }
  }

  Future<void> _refreshEngineState(ShonenXExtensionService service) async {
    final avail = await service.isJvmRuntimeAvailable();
    if (!mounted) return;
    _update(() {
      _jvmAvailable = avail;
      _statusLine = avail
          ? 'Provisioned (available locally)'
          : 'Not provisioned';
    });
  }

  @override
  Widget build(BuildContext context) {
    final serviceAsync = ref.watch(shonenXExtensionServiceProvider);

    return AppScaffold(
      title: 'Extension workbench',
      body: serviceAsync.when(
        loading: () => const Center(
          child: AppProgressIndicator(type: AppProgressType.circular),
        ),
        error: (err, _) => AppEmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Framework Init Failed',
          subtitle: '$err',
        ),
        data: (service) {
          _attachListeners(service);
          return Column(
            children: [
              TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(text: 'Batch'),
                  Tab(text: 'Single'),
                  Tab(text: 'Diagnostics'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    ExtensionBatchTab(
                      service: service,
                      blocked: _busy,
                      onBusyChanged: (busy) {
                        if (mounted) _update(() => _batchBusy = busy);
                      },
                    ),
                    Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Wrap(
                            spacing: 8,
                            children: [
                              AppChip(
                                label: 'Sources',
                                selected: !_manualTest,
                                onSelected: (_) =>
                                    _update(() => _manualTest = false),
                              ),
                              AppChip(
                                label: 'Test',
                                selected: _manualTest,
                                onSelected: (_) =>
                                    _update(() => _manualTest = true),
                              ),
                            ],
                          ),
                        ),
                        if (_busy || _statusLine.startsWith('Error'))
                          _buildStatusHeader(context),
                        Expanded(
                          child: _manualTest
                              ? _buildTesterTab(service)
                              : _buildCatalogTab(service),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Wrap(
                            spacing: 8,
                            children: [
                              AppChip(
                                label: 'Runtime',
                                selected: !_showLogs,
                                onSelected: (_) =>
                                    _update(() => _showLogs = false),
                              ),
                              AppChip(
                                label: 'Logs',
                                selected: _showLogs,
                                onSelected: (_) =>
                                    _update(() => _showLogs = true),
                              ),
                            ],
                          ),
                        ),
                        if (_busy) _buildStatusHeader(context),
                        Expanded(
                          child: _showLogs
                              ? _buildLogsTab()
                              : _buildRuntimeTab(service),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatusHeader(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: colors.surfaceContainerHighest.withValues(alpha: 0.6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (_busy) ...[
                const AppProgressIndicator(
                  type: AppProgressType.circular,
                  size: 14,
                  strokeWidth: 2,
                ),
                const SizedBox(width: 8),
              ],
              SettingsValueChip(label: _selectedEngineId),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _statusLine,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
          if (_progress != null) ...[
            const SizedBox(height: 6),
            AppProgressIndicator(
              type: AppProgressType.linear,
              value: _progress,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRuntimeTab(ShonenXExtensionService service) {
    final jvm = service.framework.runtimes.find('jvm');
    final engines = service.framework.engines.all;
    final currentEngine = service.framework.engines.find(_selectedEngineId);

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        SettingsSection(
          title: 'JVM Runtime',
          children: [
            SettingsActionTile(
              icon: Icons.memory_rounded,
              title: 'Runtime Status',
              subtitle: jvm is JvmRuntimeProvider
                  ? 'Available: $_jvmAvailable\n${jvm.defaultBridgePath}'
                  : 'Available: $_jvmAvailable',
              trailing: SettingsValueChip(
                label: jvm?.status.state.name ?? 'missing',
              ),
              onTap: (_busy || _batchBusy)
                  ? () {}
                  : () => _runTask(
                      service,
                      'Checking runtime',
                      () => _refreshEngineState(service),
                    ),
            ),
            SettingsCustomTile(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  AppButton(
                    label: 'Refresh',
                    icon: Icons.refresh_rounded,
                    variant: AppButtonVariant.tonal,
                    size: AppButtonSize.small,
                    onPressed: (_busy || _batchBusy)
                        ? null
                        : () => _runTask(
                            service,
                            'Checking runtime',
                            () => _refreshEngineState(service),
                          ),
                  ),
                  AppButton(
                    label: 'Provision JVM',
                    icon: Icons.download_rounded,
                    variant: AppButtonVariant.primary,
                    size: AppButtonSize.small,
                    onPressed: (_busy || _batchBusy)
                        ? null
                        : () => _runTask(service, 'Provisioning JVM', () async {
                            await service.provisionJvmRuntime(
                              onProgress: (p) {
                                if (!mounted) return;
                                _update(() {
                                  _statusLine = p.stage;
                                  _progress = p.progress;
                                });
                              },
                            );
                            await _refreshEngineState(service);
                          }),
                  ),
                  AppButton(
                    label: 'Initialize',
                    icon: Icons.play_arrow_rounded,
                    variant: AppButtonVariant.outlined,
                    size: AppButtonSize.small,
                    onPressed: (_busy || _batchBusy)
                        ? null
                        : () => _runTask(service, 'Initializing JVM', () async {
                            await service.framework.runtimes.acquireTransport(
                              'jvm',
                            );
                            await _refreshEngineState(service);
                            _update(() => _statusLine = 'JVM Ready');
                          }),
                  ),
                ],
              ),
            ),
          ],
        ),
        SettingsSection(
          title: 'Extension Engines',
          children: [
            SettingsCustomTile(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: engines.map((e) {
                      return AppChip(
                        label: e.displayName,
                        selected: e.id == _selectedEngineId,
                        enabled: !_busy && !_batchBusy,
                        onSelected: (_busy || _batchBusy)
                            ? null
                            : (_) {
                                _update(() {
                                  _selectedEngineId = e.id;
                                  _installed = const [];
                                  _selectedSource = null;
                                  _mediaItems = const [];
                                  _detail = null;
                                  _pages = const [];
                                  _videos = const [];
                                  _chapterText = null;
                                });
                                _runTask(
                                  service,
                                  'Checking runtime',
                                  () => _refreshEngineState(service),
                                );
                              },
                      );
                    }).toList(),
                  ),
                  if (currentEngine != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      'Types: ${currentEngine.supportedMediaTypes.map((e) => e.name).join(', ')} • Supported: ${currentEngine.isSupportedOnCurrentPlatform}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _loadInstalled(
    ShonenXExtensionService service,
    String engineId,
  ) => _runTask(service, 'Loading sources', () async {
    final installed = await service.framework.fetchInstalled(
      engineId: engineId,
    );
    if (mounted)
      _update(() {
        _installed = installed;
        _statusLine = '${installed.length} sources';
      });
  });

  void _selectSource(ExtensionSource source) {
    if (_busy || _batchBusy) return;
    _update(() {
      _selectedSource = source;
      _mediaItems = [];
      _detail = null;
      _pages = [];
      _videos = [];
      _chapterText = null;
      _manualTest = true;
    });
  }

  Widget _buildCatalogTab(ShonenXExtensionService service) {
    final engines = service.framework.engines.supported;
    if (engines.isEmpty) {
      return const AppEmptyState(
        icon: Icons.extension_outlined,
        title: 'No supported extension engines',
        subtitle: '',
      );
    }
    final engineId = engines.any((e) => e.id == _selectedEngineId)
        ? _selectedEngineId
        : engines.first.id;
    final query = _catalogFilterController.text.trim().toLowerCase();
    final sources = _installed
        .where(
          (source) => '${source.name} ${source.lang} ${source.id}'
              .toLowerCase()
              .contains(query),
        )
        .toList();
    final locked = _busy || _batchBusy;
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: 1 + sources.length,
      itemBuilder: (_, index) {
        if (index == 0) {
          return SettingsSection(
            title: 'Installed sources',
            child: SettingsCustomTile(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppDropdown<String>(
                    value: engineId,
                    isExpanded: true,
                    items: [
                      for (final engine in engines)
                        DropdownMenuItem(
                          value: engine.id,
                          child: Text(engine.displayName),
                        ),
                    ],
                    onChanged: locked
                        ? null
                        : (value) {
                            if (value == null) return;
                            _update(() {
                              _selectedEngineId = value;
                              _installed = [];
                              _selectedSource = null;
                            });
                            _loadInstalled(service, value);
                          },
                  ),
                  const SizedBox(height: 8),
                  AppButton(
                    label: 'Load installed',
                    icon: Icons.refresh,
                    variant: AppButtonVariant.tonal,
                    onPressed: locked
                        ? null
                        : () => _loadInstalled(service, engineId),
                  ),
                  const SizedBox(height: 8),
                  AppTextField(
                    controller: _catalogFilterController,
                    labelText: 'Filter sources',
                    onChanged: (_) => _update(() {}),
                  ),
                ],
              ),
            ),
          );
        }
        final source = sources[index - 1];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          child: SettingsActionTile(
            icon: Icons.extension_outlined,
            title: source.name,
            subtitle: '${source.lang.toUpperCase()} · ${source.mediaType.name}',
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _selectSource(source),
          ),
        );
      },
    );
  }

  Widget _buildTesterTab(ShonenXExtensionService service) {
    final source = _selectedSource;
    if (source == null) {
      return const AppEmptyState(
        icon: Icons.science_outlined,
        title: 'No Extension Selected',
        subtitle: 'Select an installed source.',
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        SettingsSection(
          title: source.name,
          children: [
            SettingsCustomTile(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _searchController,
                          decoration: const InputDecoration(
                            hintText: 'Search query',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      AppButton(
                        label: 'Search',
                        size: AppButtonSize.small,
                        onPressed: (_busy || _batchBusy)
                            ? null
                            : () => _runTask(
                                service,
                                'Searching ${source.name}',
                                () async {
                                  _activeToken = CancellationToken();
                                  final page = await service.searchSource(
                                    source,
                                    _searchController.text.trim(),
                                    cancellationToken: _activeToken,
                                  );
                                  _update(() {
                                    _mediaItems = page.items;
                                    _detail = null;
                                    _pages = const [];
                                    _videos = const [];
                                    _chapterText = null;
                                    _statusLine =
                                        'Search: ${page.items.length} results';
                                  });
                                },
                              ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      AppButton(
                        label: 'Popular',
                        variant: AppButtonVariant.outlined,
                        size: AppButtonSize.small,
                        onPressed: (_busy || _batchBusy)
                            ? null
                            : () => _runTask(service, 'getPopular', () async {
                                _activeToken = CancellationToken();
                                final session = service.framework.openSession(
                                  source,
                                );
                                try {
                                  final page = await session.getPopular(
                                    1,
                                    cancellationToken: _activeToken,
                                  );
                                  _update(() {
                                    _mediaItems = page.items;
                                    _detail = null;
                                    _pages = const [];
                                    _videos = const [];
                                    _chapterText = null;
                                    _statusLine =
                                        'Popular: ${page.items.length} items';
                                  });
                                } finally {
                                  await session.dispose();
                                }
                              }),
                      ),
                      AppButton(
                        label: 'Latest',
                        variant: AppButtonVariant.outlined,
                        size: AppButtonSize.small,
                        onPressed: (_busy || _batchBusy)
                            ? null
                            : () => _runTask(service, 'getLatest', () async {
                                _activeToken = CancellationToken();
                                final session = service.framework.openSession(
                                  source,
                                );
                                try {
                                  final page = await session.getLatest(
                                    1,
                                    cancellationToken: _activeToken,
                                  );
                                  _update(() {
                                    _mediaItems = page.items;
                                    _detail = null;
                                    _pages = const [];
                                    _videos = const [];
                                    _chapterText = null;
                                    _statusLine =
                                        'Latest: ${page.items.length} items';
                                  });
                                } finally {
                                  await session.dispose();
                                }
                              }),
                      ),
                      if (_activeToken != null && _busy)
                        AppButton(
                          label: 'Cancel',
                          variant: AppButtonVariant.destructive,
                          size: AppButtonSize.small,
                          onPressed: () => _activeToken?.cancel(),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        if (_chapterText != null)
          SettingsSection(
            title: 'Chapter',
            child: SettingsCustomTile(
              child: SelectableText(
                _chapterText!.isEmpty ? 'Empty chapter' : _chapterText!,
              ),
            ),
          ),
        if (_pages.isNotEmpty)
          SettingsSection(
            title: 'Pages (${_pages.length})',
            children: _pages
                .take(10)
                .map(
                  (p) => SettingsActionTile(
                    icon: Icons.image_outlined,
                    title: 'Page ${p.index + 1}',
                    subtitle: p.effectiveUrl,
                    onTap: () {},
                  ),
                )
                .toList(),
          ),
        if (_videos.isNotEmpty)
          SettingsSection(
            title: 'Video Streams (${_videos.length})',
            children: _videos
                .map(
                  (v) => SettingsActionTile(
                    icon: Icons.ondemand_video_rounded,
                    title: '[${v.quality}] ${v.title ?? 'Stream'}',
                    subtitle: v.url,
                    onTap: () {},
                  ),
                )
                .toList(),
          ),
        if (_detail != null)
          SettingsSection(
            title: 'Episodes / Chapters (${_detail!.episodes.length})',
            children: _detail!.episodes
                .take(20)
                .map(
                  (ep) => SettingsActionTile(
                    icon: Icons.play_arrow_rounded,
                    title: ep.name,
                    subtitle: null,
                    onTap: (_busy || _batchBusy)
                        ? () {}
                        : () => _runTask(
                            service,
                            'Loading ${ep.name}',
                            () async {
                              final session = service.framework.openSession(
                                source,
                              );
                              _activeToken = CancellationToken();
                              try {
                                if (source.mediaType == MediaType.novel) {
                                  final text = await session.getChapterText(
                                    ep,
                                    cancellationToken: _activeToken,
                                  );
                                  if (mounted)
                                    _update(() {
                                      _chapterText = text;
                                      _statusLine =
                                          'Chapter: ${text.length} characters';
                                    });
                                } else if (source.mediaType ==
                                    MediaType.manga) {
                                  final pages = await session.getPageList(
                                    ep,
                                    cancellationToken: _activeToken,
                                  );
                                  _update(() {
                                    _pages = pages;
                                    _statusLine = 'Pages: ${pages.length}';
                                  });
                                } else {
                                  final videos = await session.getVideoList(
                                    ep,
                                    cancellationToken: _activeToken,
                                  );
                                  _update(() {
                                    _videos = videos;
                                    _statusLine = 'Videos: ${videos.length}';
                                  });
                                }
                              } finally {
                                await session.dispose();
                              }
                            },
                          ),
                  ),
                )
                .toList(),
          ),
        if (_mediaItems.isNotEmpty)
          SettingsSection(
            title: 'Results (${_mediaItems.length})',
            children: _mediaItems
                .take(20)
                .map(
                  (item) => SettingsActionTile(
                    icon: Icons.movie_outlined,
                    title: item.title,
                    subtitle: null,
                    onTap: (_busy || _batchBusy)
                        ? () {}
                        : () => _runTask(service, 'getDetail', () async {
                            final session = service.framework.openSession(
                              source,
                            );
                            _activeToken = CancellationToken();
                            try {
                              final detail = await session.getDetail(
                                item,
                                cancellationToken: _activeToken,
                              );
                              _update(() {
                                _detail = detail;
                                _pages = const [];
                                _videos = const [];
                                _chapterText = null;
                                _statusLine =
                                    'Detail: ${detail.episodes.length} episodes/chapters';
                              });
                            } finally {
                              await session.dispose();
                            }
                          }),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }

  Widget _buildLogsTab() => ValueListenableBuilder<int>(
    valueListenable: _logVersion,
    builder: (context, _, _) {
      final logs = _logs.reversed
          .where(
            (record) =>
                !_errorsOnly || record.level.index >= LogLevel.warning.index,
          )
          .toList();
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                AppChip(
                  label: 'Warnings / errors',
                  selected: _errorsOnly,
                  onSelected: (value) => _update(() => _errorsOnly = value),
                ),
                AppButton(
                  label: 'Copy',
                  icon: Icons.copy,
                  variant: AppButtonVariant.text,
                  size: AppButtonSize.small,
                  onPressed: _logs.isEmpty
                      ? null
                      : () => Clipboard.setData(
                          ClipboardData(
                            text: _logs
                                .map(
                                  (record) =>
                                      '${record.timestamp.toIso8601String()} $record${record.stackTrace == null ? '' : '\n${record.stackTrace}'}',
                                )
                                .join('\n\n'),
                          ),
                        ),
                ),
                AppButton(
                  label: 'Clear',
                  icon: Icons.delete_outline,
                  variant: AppButtonVariant.text,
                  size: AppButtonSize.small,
                  onPressed: _logs.isEmpty
                      ? null
                      : () {
                          _logs.clear();
                          _logVersion.value++;
                        },
                ),
              ],
            ),
          ),
          Expanded(
            child: logs.isEmpty
                ? AppEmptyState(
                    icon: Icons.terminal_rounded,
                    title: _errorsOnly ? 'No warnings or errors' : 'No logs',
                    subtitle: '',
                  )
                : ListView.builder(
                    itemCount: logs.length,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    itemBuilder: (_, index) {
                      final record = logs[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: AppExpandable(
                          key: ObjectKey(record),
                          title: '${record.scope} · ${record.level.name}',
                          subtitle: record.message,
                          bodyBuilder: (_) => SelectableText(
                            '${record.timestamp.toIso8601String()} $record'
                            '${record.stackTrace == null ? '' : '\n${record.stackTrace}'}',
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      );
    },
  );
}

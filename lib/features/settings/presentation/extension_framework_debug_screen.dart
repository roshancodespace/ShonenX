import 'dart:async';

import 'package:flutter/services.dart';
import 'package:shonenx/features/settings/presentation/extension_batch_tab.dart';

import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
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
  final _repoController = TextEditingController();
  final _searchController = TextEditingController(text: 'one piece');
  final _catalogFilterController = TextEditingController();

  bool _jvmAvailable = false;
  bool _busy = false;
  bool _batchBusy = false;
  String _statusLine = 'Idle';
  double? _progress;

  List<ExtensionRepository> _repos = const [];
  List<ExtensionSource> _available = const [];
  List<ExtensionSource> _installed = const [];
  ExtensionSource? _selectedSource;
  List<MediaItem> _mediaItems = const [];
  MediaDetail? _detail;
  List<PageImage> _pages = const [];
  List<VideoStream> _videos = const [];
  final List<String> _logs = [];

  CancellationToken? _activeToken;
  StreamSubscription<LogRecord>? _logSub;
  StreamSubscription<RuntimeStatus>? _runtimeSub;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    unawaited(_activeToken?.cancel() ?? Future<void>.value());
    _logSub?.cancel();
    _runtimeSub?.cancel();
    _repoController.dispose();
    _searchController.dispose();
    _catalogFilterController.dispose();
    super.dispose();
  }

  void _attachListeners(ShonenXExtensionService service) {
    _logSub ??= service.framework.logger.stream.listen((record) {
      if (!mounted) return;
      setState(() {
        _logs.insert(
          0,
          '${record.timestamp.toIso8601String()} ${record.toString()}${record.stackTrace == null ? '' : '\n${record.stackTrace}'}',
        );
        if (_logs.length > 2000) _logs.removeLast();
      });
    });
    final jvm = service.framework.runtimes.find('jvm');
    if (jvm != null) {
      _runtimeSub ??= jvm.statusStream.listen((status) {
        if (!mounted) return;
        setState(() {
          _statusLine =
              'JVM: ${status.state.name}'
              '${status.message != null ? ' (${status.message})' : ''}';
        });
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
    setState(() {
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
        setState(() => _statusLine = 'Error ($label): $e');
        AppSnackbar.show(
          context,
          message: '$label failed: $e',
          type: AppSnackbarType.error,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _progress = null;
        });
      }
    }
  }

  Future<void> _refreshEngineState(ShonenXExtensionService service) async {
    final avail = await service.isJvmRuntimeAvailable();
    final repos = await service.framework.getRepositories(
      engineId: _selectedEngineId,
    );
    if (!mounted) return;
    setState(() {
      _jvmAvailable = avail;
      _repos = repos;
      _statusLine = avail
          ? 'Provisioned (available locally)'
          : 'Not provisioned';
    });
  }

  @override
  Widget build(BuildContext context) {
    final serviceAsync = ref.watch(shonenXExtensionServiceProvider);

    return AppScaffold(
      title: 'Extension Runtime Workbench',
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
              _buildStatusHeader(context),
              TabBar(
                controller: _tabController,
                isScrollable: true,
                tabs: [
                  const Tab(icon: Icon(Icons.memory_rounded), text: 'Runtime'),
                  Tab(
                    icon: const Icon(Icons.extension_rounded),
                    text: 'Catalog (${_installed.length})',
                  ),
                  Tab(
                    icon: const Icon(Icons.science_rounded),
                    text: _selectedSource == null
                        ? 'Tester'
                        : 'Tester: ${_selectedSource!.name}',
                  ),
                  const Tab(
                    icon: Icon(Icons.playlist_play_rounded),
                    text: 'Batch',
                  ),
                  Tab(
                    icon: const Icon(Icons.terminal_rounded),
                    text: 'Logs (${_logs.length})',
                  ),
                ],
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildRuntimeTab(service),
                    _buildCatalogTab(service),
                    _buildTesterTab(service),
                    ExtensionBatchTab(
                      service: service,
                      blocked: _busy,
                      onBusyChanged: (busy) =>
                          setState(() => _batchBusy = busy),
                    ),
                    _buildLogsTab(),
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
                                setState(() {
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
                            setState(() => _statusLine = 'JVM Ready');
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
                      return ChoiceChip(
                        label: Text(e.displayName),
                        selected: e.id == _selectedEngineId,
                        onSelected: (_busy || _batchBusy)
                            ? null
                            : (_) {
                                setState(() {
                                  _selectedEngineId = e.id;
                                  _available = const [];
                                  _installed = const [];
                                  _selectedSource = null;
                                  _mediaItems = const [];
                                  _detail = null;
                                  _pages = const [];
                                  _videos = const [];
                                });
                                _refreshEngineState(service);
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

  Widget _buildCatalogTab(ShonenXExtensionService service) {
    final filteredAvailable = _available.where((s) {
      final q = _catalogFilterController.text.trim().toLowerCase();
      if (q.isEmpty) return true;
      return s.name.toLowerCase().contains(q) || s.id.toLowerCase().contains(q);
    }).toList();

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        SettingsSection(
          title: 'Repositories',
          children: [
            SettingsCustomTile(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _repoController,
                          decoration: const InputDecoration(
                            hintText: 'https://.../index.min.json',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      AppButton(
                        label: 'Add',
                        size: AppButtonSize.small,
                        onPressed: (_busy || _batchBusy)
                            ? null
                            : () => _runTask(service, 'Adding repo', () async {
                                final url = _repoController.text.trim();
                                if (url.isEmpty) return;
                                final avail = await service
                                    .addRepositoryAndRefresh(
                                      engineId: _selectedEngineId,
                                      repoUrl: url,
                                    );
                                final repos = await service.framework
                                    .getRepositories(
                                      engineId: _selectedEngineId,
                                    );
                                setState(() {
                                  _repos = repos;
                                  _available = avail;
                                  _statusLine =
                                      'Loaded ${avail.length} available';
                                });
                              }),
                      ),
                    ],
                  ),
                  if (_repos.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: _repos
                          .map(
                            (r) => InputChip(
                              label: Text(
                                r.url,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 11),
                              ),
                              onDeleted: (_busy || _batchBusy)
                                  ? null
                                  : () => _runTask(
                                      service,
                                      'Removing repo',
                                      () async {
                                        await service.framework.engines
                                            .require(_selectedEngineId)
                                            .removeRepository(r.url);
                                        await _refreshEngineState(service);
                                      },
                                    ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      AppButton(
                        label: 'Fetch Available (${_available.length})',
                        icon: Icons.cloud_download_outlined,
                        variant: AppButtonVariant.outlined,
                        size: AppButtonSize.small,
                        onPressed: (_busy || _batchBusy)
                            ? null
                            : () => _runTask(
                                service,
                                'Fetching available',
                                () async {
                                  final list = await service.framework
                                      .fetchAvailable(
                                        engineId: _selectedEngineId,
                                        forceRefresh: true,
                                      );
                                  setState(() {
                                    _available = list;
                                    _statusLine = 'Available: ${list.length}';
                                  });
                                },
                              ),
                      ),
                      AppButton(
                        label: 'Fetch Installed (${_installed.length})',
                        icon: Icons.inventory_2_outlined,
                        variant: AppButtonVariant.tonal,
                        size: AppButtonSize.small,
                        onPressed: (_busy || _batchBusy)
                            ? null
                            : () => _runTask(
                                service,
                                'Fetching installed',
                                () async {
                                  final list = await service.framework
                                      .fetchInstalled(
                                        engineId: _selectedEngineId,
                                      );
                                  setState(() {
                                    _installed = list;
                                    _statusLine = 'Installed: ${list.length}';
                                  });
                                },
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        if (_installed.isNotEmpty)
          SettingsSection(
            title: 'Installed (${_installed.length})',
            children: _installed
                .map(
                  (s) => SettingsActionTile(
                    icon: Icons.check_circle_outline_rounded,
                    title: '${s.name} (${s.lang})',
                    subtitle: 'v${s.version} • ${s.mediaType.name}',
                    onTap: () {
                      setState(() {
                        _selectedSource = s;
                        _mediaItems = const [];
                        _detail = null;
                        _pages = const [];
                        _videos = const [];
                      });
                      _tabController.animateTo(2);
                    },
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppButton(
                          label: 'Test',
                          variant: AppButtonVariant.tonal,
                          size: AppButtonSize.small,
                          onPressed: () {
                            setState(() {
                              _selectedSource = s;
                              _mediaItems = const [];
                              _detail = null;
                              _pages = const [];
                              _videos = const [];
                            });
                            _tabController.animateTo(2);
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: (_busy || _batchBusy)
                              ? null
                              : () => _runTask(
                                  service,
                                  'Uninstalling ${s.name}',
                                  () async {
                                    await service.framework.uninstall(s);
                                    final list = await service.framework
                                        .fetchInstalled(
                                          engineId: _selectedEngineId,
                                        );
                                    setState(() => _installed = list);
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        if (_available.isNotEmpty)
          SettingsSection(
            title:
                'Available (${filteredAvailable.take(30).length} / ${filteredAvailable.length})',
            children: [
              SettingsCustomTile(
                child: AppTextField(
                  controller: _catalogFilterController,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    hintText: 'Filter by name or id...',
                    prefixIcon: Icon(Icons.filter_list_rounded),
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              ...filteredAvailable.take(30).map((s) {
                final isInst = _installed.any(
                  (i) =>
                      i.id == s.id ||
                      (i.metadata['pkgName'] != null &&
                          i.metadata['pkgName'] == s.metadata['pkgName']),
                );
                return SettingsActionTile(
                  icon: Icons.extension_outlined,
                  title: '${s.name} (${s.lang})',
                  subtitle: 'v${s.version} • ${s.mediaType.name}',
                  onTap: () {},
                  trailing: isInst
                      ? const SettingsValueChip(label: 'Installed')
                      : AppButton(
                          label: 'Install',
                          variant: AppButtonVariant.primary,
                          size: AppButtonSize.small,
                          onPressed: (_busy || _batchBusy)
                              ? null
                              : () => _runTask(service, 'Installing ${s.name}', () async {
                                  await service.framework.install(
                                    s,
                                    onProgress: (p) {
                                      if (mounted) {
                                        setState(() => _progress = p);
                                      }
                                    },
                                  );
                                  final list = await service.framework
                                      .fetchInstalled(
                                        engineId: _selectedEngineId,
                                      );
                                  service.framework.logger.info(
                                    'DebugUI',
                                    'fetchInstalled($_selectedEngineId) -> ${list.length} source(s)',
                                  );
                                  setState(() {
                                    _installed = list;
                                    _statusLine = 'Installed: ${list.length}';
                                  });
                                }),
                        ),
                );
              }),
            ],
          ),
      ],
    );
  }

  Widget _buildTesterTab(ShonenXExtensionService service) {
    final source = _selectedSource;
    if (source == null) {
      return const AppEmptyState(
        icon: Icons.science_outlined,
        title: 'No Extension Selected',
        subtitle:
            'Pick an installed extension in the Catalog tab and tap Test.',
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        SettingsSection(
          title: 'Query: ${source.name}',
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
                                  setState(() {
                                    _mediaItems = page.items;
                                    _detail = null;
                                    _pages = const [];
                                    _videos = const [];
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
                                  setState(() {
                                    _mediaItems = page.items;
                                    _detail = null;
                                    _pages = const [];
                                    _videos = const [];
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
                                  setState(() {
                                    _mediaItems = page.items;
                                    _detail = null;
                                    _pages = const [];
                                    _videos = const [];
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
                    subtitle: ep.url,
                    onTap: (_busy || _batchBusy)
                        ? () {}
                        : () => _runTask(
                            service,
                            'Loading ${ep.name}',
                            () async {
                              final session = service.framework.openSession(
                                source,
                              );
                              try {
                                if (source.mediaType == MediaType.manga) {
                                  final pages = await session.getPageList(ep);
                                  setState(() {
                                    _pages = pages;
                                    _statusLine = 'Pages: ${pages.length}';
                                  });
                                } else {
                                  final videos = await session.getVideoList(ep);
                                  setState(() {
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
                    subtitle: item.url,
                    onTap: (_busy || _batchBusy)
                        ? () {}
                        : () => _runTask(service, 'getDetail', () async {
                            final session = service.framework.openSession(
                              source,
                            );
                            try {
                              final detail = await session.getDetail(item);
                              setState(() {
                                _detail = detail;
                                _pages = const [];
                                _videos = const [];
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

  Widget _buildLogsTab() {
    if (_logs.isEmpty) {
      return const AppEmptyState(
        icon: Icons.terminal_rounded,
        title: 'No Logs Yet',
        subtitle:
            'Run runtime or extension operations to see live framework logs.',
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              SettingsValueChip(label: '${_logs.length} entries'),
              const Spacer(),
              AppButton(
                label: 'Copy',
                icon: Icons.copy,
                variant: AppButtonVariant.text,
                size: AppButtonSize.small,
                onPressed: () => Clipboard.setData(
                  ClipboardData(text: _logs.reversed.join('\n\n')),
                ),
              ),
              AppButton(
                label: 'Clear',
                icon: Icons.delete_sweep_outlined,
                variant: AppButtonVariant.text,
                size: AppButtonSize.small,
                onPressed: () => setState(() => _logs.clear()),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: _logs.length,
            itemBuilder: (_, idx) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: SelectableText(
                _logs[idx],
                style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart';
import 'package:shonenx/features/extensions/providers/extension_service_provider.dart';
import 'package:shonenx/features/extensions/testing/extension_batch_runner.dart';
import 'package:shonenx/features/extensions/testing/extension_batch_installation.dart';
import 'package:shonenx/shared/widgets/confirmation_bottom_sheet.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_expandable.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_text_field.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/source_registry.dart';

class ExtensionBatchTab extends ConsumerStatefulWidget {
  final ShonenXExtensionService service;
  final bool blocked;
  final ValueChanged<bool> onBusyChanged;

  const ExtensionBatchTab({
    super.key,
    required this.service,
    required this.blocked,
    required this.onBusyChanged,
  });

  @override
  ConsumerState<ExtensionBatchTab> createState() => _ExtensionBatchTabState();
}

class _ExtensionBatchTabState extends ConsumerState<ExtensionBatchTab>
    with AutomaticKeepAliveClientMixin {
  final _repo = TextEditingController();
  final _queries = TextEditingController(text: 'One Piece');
  final _filter = TextEditingController();
  final _events = <ProbeEvent>[];
  final _ledger = BatchInstallLedger();
  final _installProgress = <String, int>{};
  final _selected = <String>{};
  List<ExtensionSource> _catalog = [];
  String? _engineId;
  ExtensionBatchRunner? _runner;
  bool _busy = false;
  bool _fromRepo = true;
  bool _extended = true;
  bool _overlap = false;
  int _parallel = 2;
  int _rounds = 1;
  int _batchSize = 10;
  String _status = 'Load a catalog to begin';
  Timer? _refresh;

  @override
  bool get wantKeepAlive => true;

  ExtensionFramework get _framework => widget.service.framework;
  bool get _locked => _busy || widget.blocked;
  String _key(ExtensionSource s) =>
      s.engineId == 'kotatsu' || s.packageName == null
      ? s.uniqueKey
      : s.packageKey;

  void _record(ProbeEvent event) {
    if (!mounted) return;
    _events.add(event);
    _refresh ??= Timer(const Duration(milliseconds: 120), () {
      _refresh = null;
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _refresh?.cancel();
    unawaited(_runner?.stop() ?? Future<void>.value());
    _repo.dispose();
    _queries.dispose();
    _filter.dispose();
    super.dispose();
  }

  void _resetCatalog() {
    _catalog = [];
    _selected.clear();
  }

  Future<void> _task(Future<void> Function() action) async {
    if (_locked) return;
    setState(() => _busy = true);
    widget.onBusyChanged(true);
    try {
      await action();
    } catch (error, stack) {
      _record(
        ProbeEvent(
          'Workbench',
          'Batch',
          ProbeStatus.failed,
          detail: '$error\n$stack',
        ),
      );
      if (mounted) setState(() => _status = 'Failed: $error');
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _runner = null;
        });
        widget.onBusyChanged(false);
      }
    }
  }

  Future<void> _load(String engineId) => _task(() async {
    setState(() {
      _resetCatalog();
      _events.clear();
      _installProgress.clear();
      _status = 'Loading catalog…';
    });
    final engine = _framework.engines.require(engineId);
    List<ExtensionSource> sources;
    if (_fromRepo) {
      final url = ExtensionAdapter.normalizeRepoUrl(_repo.text, engineId);
      final uri = Uri.tryParse(url);
      if (uri == null ||
          !uri.hasAuthority ||
          !{'http', 'https'}.contains(uri.scheme)) {
        throw const FormatException('Enter a valid repository URL');
      }
      final repos = await engine.getRepositories();
      final configured = repos.where((r) => r.url == url).firstOrNull;
      if (engineId == 'kotatsu' &&
          configured == null &&
          !uri.path.toLowerCase().endsWith('.json') &&
          repos.isNotEmpty) {
        throw StateError(
          'Adding another Kotatsu bundle can replace the existing parser runtime. Use its configured repository or Installed mode.',
        );
      }
      final repository = configured ?? await engine.addRepository(url);
      sources = (await engine.fetchAvailable(forceRefresh: true))
          .where((s) => s.repoUrl == repository.url)
          .toList();
      if (mounted) ref.invalidate(activeExtReposProvider);
    } else {
      sources = await engine.fetchInstalled();
    }
    if (!mounted) return;
    setState(() {
      _catalog = sources;
      _status = '${sources.length} catalog entries';
      _selected.addAll(_visiblePackages.take(_batchSize).map(_selectionKey));
    });
  });

  List<ExtensionSource> get _visiblePackages {
    final query = _filter.text.trim().toLowerCase();
    final unique = <String, ExtensionSource>{};
    for (final source in _catalog) {
      if (query.isNotEmpty &&
          !'${source.name} ${source.lang} ${source.id} ${source.mediaType.name}'
              .toLowerCase()
              .contains(query))
        continue;
      unique.putIfAbsent(
        _fromRepo ? _key(source) : source.uniqueKey,
        () => source,
      );
    }
    return unique.values.toList();
  }

  String _selectionKey(ExtensionSource source) =>
      _fromRepo ? _key(source) : source.uniqueKey;

  Future<void> _run(String engineId) async {
    await _task(() async {
      final queries = _queries.text
          .split('\n')
          .map((q) => q.trim())
          .where((q) => q.isNotEmpty)
          .toSet()
          .take(3)
          .toList();
      if (queries.isEmpty)
        throw const FormatException('Enter at least one search query');
      final targets = _visiblePackages
          .where((s) => _selected.contains(_selectionKey(s)))
          .toList();
      if (targets.isEmpty) return;
      final runner = ExtensionBatchRunner(
        options: BatchOptions(
          queries: queries,
          concurrency: _parallel,
          repetitions: _rounds,
          extended: _extended,
          overlapRounds: _overlap,
        ),
        onEvent: _record,
      );
      _runner = runner;
      setState(() {
        _events.clear();
        _installProgress.clear();
        _status = 'Running ${targets.length} targets';
      });
      final engine = _framework.engines.require(engineId);
      var completed = true;
      List<ExtensionSource> before = [];
      final attempted = <ExtensionSource>[];
      try {
        for (
          var offset = 0;
          offset < targets.length && !runner.stopped;
          offset += _batchSize
        ) {
          final batch = targets.skip(offset).take(_batchSize).toList();
          if (mounted)
            setState(
              () => _status =
                  'Batch ${offset ~/ _batchSize + 1} / ${(targets.length / _batchSize).ceil()}',
            );
          final batchLabel = 'Batch ${offset ~/ _batchSize + 1}';
          List<ExtensionSource> testSources = batch;
          if (_fromRepo) {
            final installed = await runner.probe(
              batchLabel,
              'Read installed sources',
              (_) => engine.fetchInstalled(),
            );
            if (installed == null) {
              completed = false;
              break;
            }
            before = installed;
            attempted.clear();
            final accepted = <ExtensionSource>[];
            final matches = sameBatchInstallUnit;
            for (final source in batch) {
              if (runner.stopped) break;
              final label = '${source.name} · ${_key(source)}';
              final existing = installed
                  .where((s) => matches(s, source))
                  .toList();
              if (existing.any(
                (s) => s.repoUrl != null && s.repoUrl != source.repoUrl,
              )) {
                _record(
                  ProbeEvent(
                    label,
                    'Install',
                    ProbeStatus.skipped,
                    detail: 'Package already installed from a different repository; not overwritten',
                  ),
                );
                continue;
              }
              if (existing.isNotEmpty) {
                _record(
                  ProbeEvent(
                    label,
                    'Install',
                    ProbeStatus.skipped,
                    detail: 'Using existing installation (not overwritten)',
                  ),
                );
                accepted.add(source);
                continue;
              }
              final success = await runner.probe(label, 'Install', (_) async {
                attempted.add(source);
                await engine.install(
                  source,
                  onProgress: (progress) {
                    final percent = (progress * 10).clamp(0, 10).floor() * 10;
                    if (mounted &&
                        _installProgress[source.uniqueKey] != percent) {
                      _installProgress[source.uniqueKey] = percent;
                      _record(
                        ProbeEvent(
                          label,
                          'Install progress',
                          ProbeStatus.running,
                          detail: '$percent%',
                        ),
                      );
                    }
                  },
                );
                return true;
              });
              if (success == true) accepted.add(source);
            }
            final refreshed = await runner.probe(
              batchLabel,
              'Discover installed variants',
              (_) => engine.fetchInstalled(),
            );
            if (refreshed == null) {
              completed = false;
              break;
            }
            _ledger.capture(
              before: before,
              attempted: attempted,
              after: refreshed,
            );
            attempted.clear();
            for (final entry in accepted) {
              if (!refreshed.any((s) => matches(s, entry))) {
                _record(
                  ProbeEvent(
                    '${entry.name} · ${_key(entry)}',
                    'Load installed source',
                    ProbeStatus.failed,
                    detail: 'Installation exposed no matching runtime source',
                  ),
                );
              }
            }
            testSources = refreshed
                .where(
                  (source) => accepted.any((entry) => matches(source, entry)),
                )
                .toList();
          }
          await runner.runSources(testSources, _framework.openSession);
        }
      } finally {
        if (_fromRepo) {
          final refreshed = await widget.service.refreshInstalledSources(
            engineId: engineId,
          );
          _ledger.capture(
            before: before,
            attempted: attempted,
            after: refreshed,
          );
          if (mounted)
            ref.read(extensionCatalogVersionProvider.notifier).bump();
        }
      }
      if (mounted)
        setState(
          () => _status = runner.stopped
              ? 'Stopped'
              : completed
              ? 'Run complete'
              : 'Batch aborted; see errors',
        );
    });
    if (mounted && _ledger.temporary.isNotEmpty) _confirmCleanup();
  }

  void _confirmCleanup() {
    if (_locked || _ledger.temporary.isEmpty) return;
    final count = _ledger.temporary.length;
    ConfirmationBottomSheet.show(
      context,
      title: 'Remove temporary extensions?',
      message:
          'Uninstall $count package(s) installed by the workbench? Previously installed extensions are not included. Repositories are kept.',
      confirmText: 'Remove temporary',
      cancelText: 'Keep installed',
      isDestructive: true,
      onConfirm: () => _task(() async {
        final records = _ledger.temporary;
        setState(() => _status = 'Removing temporary extensions…');
        for (final recorded in records) {
          try {
            final engine = _framework.engines.require(recorded.engineId);
            final installed = await engine.fetchInstalled();
            final matches = installed
                .where((s) => sameBatchInstallUnit(s, recorded))
                .toList();
            if (matches.isEmpty) {
              _ledger.forget(recorded);
              continue;
            }
            if (matches.any((source) => !_ledger.unchanged(source, recorded))) {
              _record(
                ProbeEvent(
                  recorded.uniqueKey,
                  'Cleanup',
                  ProbeStatus.skipped,
                  detail: 'Installed version or repository changed; left untouched.',
                ),
              );
              _ledger.forget(recorded);
              continue;
            }
            await _framework.uninstall(matches.first);
            _ledger.forget(recorded);
            _record(
              ProbeEvent(recorded.uniqueKey, 'Cleanup', ProbeStatus.passed),
            );
          } catch (error, stack) {
            _record(
              ProbeEvent(
                recorded.uniqueKey,
                'Cleanup',
                ProbeStatus.failed,
                detail: '$error\n$stack',
              ),
            );
          }
        }
        await widget.service.refreshInstalledSources();
        if (mounted) {
          ref.read(extensionCatalogVersionProvider.notifier).bump();
          setState(
            () => _status = _ledger.temporary.isEmpty
                ? 'Temporary cleanup complete'
                : 'Cleanup incomplete; retry remaining packages',
          );
        }
      }),
    );
  }

  Widget _choice(
    String label,
    int value,
    List<int> values,
    ValueChanged<int> onChange,
  ) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text('$label  '),
      DropdownButton<int>(
        value: value,
        items: values
            .map((i) => DropdownMenuItem(value: i, child: Text('$i')))
            .toList(),
        onChanged: _locked
            ? null
            : (i) {
                if (i != null) setState(() => onChange(i));
              },
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final engines = _framework.engines.supported;
    if (engines.isEmpty)
      return const Center(child: Text('No supported extension engines'));
    final engineId = _engineId ?? engines.first.id;
    final packages = _visiblePackages;
    final summary = <ProbeStatus, int>{};
    final rows = <String, Map<String, ProbeEvent>>{};
    for (final event in _events) {
      if (event.operation == 'Install progress') continue;
      rows.putIfAbsent(event.target, () => {})[event.operation] = event;
    }
    for (final event in rows.values.expand((r) => r.values)) {
      summary.update(event.status, (n) => n + 1, ifAbsent: () => 1);
    }
    final resultRows = rows.entries.toList();
    final latencies =
        rows.values
            .expand((r) => r.values)
            .where((e) => e.elapsed != null)
            .map((e) => e.elapsed!.inMilliseconds)
            .toList()
          ..sort();
    final colors = Theme.of(context).colorScheme;
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 32),
      itemCount: 2 + packages.length + resultRows.length,
      itemBuilder: (context, index) {
        if (index == 0)
          return SettingsSection(
            title: 'Batch configuration',
            children: [
              SettingsCustomTile(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      children: [
                        DropdownButton<String>(
                          value: engineId,
                          items: engines
                              .map(
                                (e) => DropdownMenuItem(
                                  value: e.id,
                                  child: Text(e.displayName),
                                ),
                              )
                              .toList(),
                          onChanged: _locked
                              ? null
                              : (v) => setState(() {
                                  _engineId = v;
                                  _resetCatalog();
                                }),
                        ),
                        ChoiceChip(
                          label: const Text('Repository'),
                          selected: _fromRepo,
                          onSelected: _locked
                              ? null
                              : (_) => setState(() {
                                  _fromRepo = true;
                                  _resetCatalog();
                                }),
                        ),
                        ChoiceChip(
                          label: const Text('Installed'),
                          selected: !_fromRepo,
                          onSelected: _locked
                              ? null
                              : (_) => setState(() {
                                  _fromRepo = false;
                                  _resetCatalog();
                                }),
                        ),
                      ],
                    ),
                    if (_fromRepo) ...[
                      AppTextField(
                        controller: _repo,
                        labelText: 'Repository URL',
                        enabled: !_locked,
                      ),
                      const Text(
                        'Only use trusted repositories. Selected packages are installed temporarily; cleanup requires confirmation.',
                      ),
                    ],
                    const SizedBox(height: 8),
                    AppButton(
                      label: 'Load catalog',
                      icon: Icons.download,
                      onPressed: _locked ? null : () => _load(engineId),
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: _queries,
                      labelText: 'Search queries (up to 3, one per line)',
                      maxLines: 3,
                      enabled: !_locked,
                    ),
                    Wrap(
                      spacing: 12,
                      children: [
                        _choice('Batch size', _batchSize, [
                          5,
                          10,
                          20,
                        ], (i) => _batchSize = i),
                        _choice('Workers', _parallel, [
                          1,
                          2,
                          4,
                        ], (i) => _parallel = i),
                        _choice('Rounds', _rounds, [
                          1,
                          2,
                          3,
                        ], (i) => _rounds = i),
                      ],
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Extended probes'),
                      subtitle: const Text(
                        'Pagination, popular, latest, filters and preferences',
                      ),
                      value: _extended,
                      onChanged: _locked
                          ? null
                          : (v) => setState(() => _extended = v),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Overlap rounds'),
                      subtitle: const Text(
                        'Open competing sessions for the same source within the worker limit',
                      ),
                      value: _overlap,
                      onChanged: _locked
                          ? null
                          : (v) => setState(() => _overlap = v),
                    ),
                    const Text(
                      'Each operation has a 30s deadline. Stop cancels supported calls and waits for pending host work. Use higher worker counts only with sources you are authorized to test.',
                    ),
                    const SizedBox(height: 8),
                    AppTextField(
                      controller: _filter,
                      labelText: 'Filter catalog',
                      enabled: !_locked,
                      onChanged: (_) => setState(() {}),
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        AppButton(
                          label: 'Select visible',
                          variant: AppButtonVariant.tonal,
                          onPressed: _locked
                              ? null
                              : () => setState(
                                  () => _selected.addAll(
                                    packages.map(_selectionKey),
                                  ),
                                ),
                        ),
                        AppButton(
                          label: 'Clear',
                          variant: AppButtonVariant.text,
                          onPressed: _locked
                              ? null
                              : () => setState(_selected.clear),
                        ),
                        AppButton(
                          label:
                              'Run ${packages.where((s) => _selected.contains(_selectionKey(s))).length}',
                          icon: Icons.play_arrow,
                          onPressed:
                              _locked ||
                                  !packages.any(
                                    (s) => _selected.contains(_selectionKey(s)),
                                  )
                              ? null
                              : () => _run(engineId),
                        ),
                        if (_runner != null)
                          AppButton(
                            label: _runner!.stopped ? 'Stopping…' : 'Stop',
                            variant: AppButtonVariant.destructive,
                            onPressed: _runner!.stopped
                                ? null
                                : () {
                                    final runner = _runner!;
                                    unawaited(runner.stop());
                                    setState(
                                      () => _status =
                                          'Stopping; waiting for host calls',
                                    );
                                  },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        if (index == 1)
          return SettingsSection(
            title: 'Live results',
            children: [
              SettingsCustomTile(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _status,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (_busy)
                      const AppProgressIndicator(type: AppProgressType.linear),
                    if (_busy && _events.isNotEmpty)
                      Text(
                        '${_events.last.target}: ${_events.last.operation} ${_events.last.detail?.split('\n').first ?? ''}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: summary.entries
                          .map(
                            (e) => SettingsValueChip(
                              label: '${e.key.name}: ${e.value}',
                            ),
                          )
                          .toList(),
                    ),
                    if (latencies.isNotEmpty)
                      Text(
                        'Median: ${latencies[latencies.length ~/ 2]} ms · P95: ${latencies[(latencies.length * .95).ceil() - 1]} ms',
                      ),
                    if (_ledger.temporary.isNotEmpty)
                      AppButton(
                        label:
                            'Remove ${_ledger.temporary.length} temporary packages',
                        icon: Icons.delete_outline,
                        variant: AppButtonVariant.destructive,
                        onPressed: _locked ? null : _confirmCleanup,
                      ),
                    if (_events.isNotEmpty)
                      AppButton(
                        label: 'Copy full test log',
                        icon: Icons.copy,
                        variant: AppButtonVariant.text,
                        onPressed: () => Clipboard.setData(
                          ClipboardData(text: _events.join('\n\n')),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        final rowIndex = index - 2;
        if (rowIndex < resultRows.length) {
          final row = resultRows[rowIndex];
          final steps = row.value.values.toList();
          final current = steps.reduce(
            (a, b) => a.timestamp.isAfter(b.timestamp) ? a : b,
          );
          final errors = steps
              .where(
                (e) =>
                    e.status == ProbeStatus.failed ||
                    e.status == ProbeStatus.timedOut,
              )
              .length;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            child: AppExpandable(
              key: ValueKey(row.key),
              title: row.key,
              subtitle:
                  '${steps.length} operations · $errors errors · ${current.operation}: ${current.status.name}',
              leading: current.status == ProbeStatus.running
                  ? const AppProgressIndicator(
                      type: AppProgressType.circular,
                      size: 20,
                    )
                  : Icon(
                      errors > 0 ? Icons.error_outline : Icons.science_outlined,
                      color: errors > 0 ? colors.error : colors.primary,
                    ),
              bodyBuilder: (_) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: steps
                    .map(
                      (e) => Padding(
                        padding: const EdgeInsets.all(6),
                        child: SelectableText(e.toString()),
                      ),
                    )
                    .toList(),
              ),
            ),
          );
        }
        final source = packages[rowIndex - resultRows.length];
        return CheckboxListTile(
          dense: true,
          title: Text(source.name),
          subtitle: Text(
            '${source.lang} · ${source.mediaType.name} · ${source.version}',
          ),
          value: _selected.contains(_selectionKey(source)),
          onChanged: _locked
              ? null
              : (v) => setState(() {
                  if (v == true) {
                    _selected.add(_selectionKey(source));
                  } else {
                    _selected.remove(_selectionKey(source));
                  }
                }),
        );
      },
    );
  }
}

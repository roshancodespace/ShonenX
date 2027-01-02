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
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_dropdown.dart';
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
  final _events = <TestEvent>[];
  final _ledger = TestInstalls();
  final _results = <String, Map<String, TestEvent>>{};
  final _selected = <String>{};
  List<ExtensionSource> _catalog = [];
  List<ExtensionSource> _packages = [];
  String? _engineId;
  ExtensionBatchRunner? _runner;
  bool _busy = false;
  bool _fromRepo = true;
  bool _extended = false;
  bool _allLanguages = false;
  bool _showResults = false;
  bool _issuesOnly = false;
  int _finished = 0;
  int _total = 0;
  bool _overlap = false;
  int _parallel = 2;
  int _rounds = 1;
  int _batchSize = 10;
  String _status = 'Load a catalog to begin';
  Timer? _refresh;
  int? _installPercent;

  @override
  bool get wantKeepAlive => true;

  ExtensionFramework get _framework => widget.service.framework;
  bool get _locked => _busy || widget.blocked;
  String _key(ExtensionSource s) =>
      s.engineId == 'kotatsu' || s.packageName == null
      ? s.uniqueKey
      : s.packageKey;

  void _record(TestEvent event) {
    if (!mounted) return;
    _events.add(event);
    _results.putIfAbsent(event.target, () => {})[event.operation] = event;
    _scheduleRefresh();
  }

  void _scheduleRefresh() {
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
    _packages = [];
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
        TestEvent(
          'Workbench',
          'Batch',
          TestStatus.failed,
          detail: '$error\n$stack',
        ),
      );
      if (mounted)
        setState(() {
          _status = 'Failed: $error';
          _showResults = true;
        });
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
      _results.clear();
      _finished = 0;
      _total = 0;
      _status = 'Loading catalog…';
    });
    final engine = _framework.engines.require(engineId);
    List<ExtensionSource> sources;
    if (_fromRepo) {
      String url;
      try {
        url = ExtensionAdapter.normalizeRepoUrl(_repo.text, engineId);
      } on FormatException catch (e) {
        throw FormatException('Invalid repository URL: ${e.message}');
      }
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
      sources = (await engine.fetchAvailable(
        forceRefresh: true,
      )).where((s) => s.repoUrl == repository.url).toList();
      if (mounted) ref.invalidate(activeExtReposProvider);
    } else {
      sources = await engine.fetchInstalled();
    }
    if (!mounted) return;
    setState(() {
      _catalog = sources;
      _updatePackages();
      _showResults = false;
      _status = 'Ready';
      _selected.addAll(_visiblePackages.take(_batchSize).map(_selectionKey));
    });
  });

  void _updatePackages() {
    final eligible = selectBatchSources(_catalog, allLanguages: _allLanguages);
    if (!_fromRepo) {
      _packages = eligible;
      return;
    }
    final unique = <String, ExtensionSource>{};
    for (final source in eligible) {
      unique.putIfAbsent(_key(source), () => source);
    }
    _packages = unique.values.toList();
  }

  List<ExtensionSource> get _visiblePackages {
    final query = _filter.text.trim().toLowerCase();
    return _packages
        .where(
          (source) =>
              '${source.name} ${source.lang} ${source.id} ${source.mediaType.name}'
                  .toLowerCase()
                  .contains(query),
        )
        .toList();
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
      final targets = _packages
          .where((s) => _selected.contains(_selectionKey(s)))
          .toList();
      if (targets.isEmpty) return;
      final runner = ExtensionBatchRunner(
        options: BatchOptions(
          queries: queries,
          concurrency: _parallel,
          repetitions: _rounds,
          extended: _extended,
          overlapRounds: _rounds > 1 && _overlap,
        ),
        onEvent: _record,
      );
      _runner = runner;
      setState(() {
        _events.clear();
        _results.clear();
        _status = 'Running';
        _showResults = true;
        _issuesOnly = false;
        _finished = 0;
        _total = targets.length;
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
                  TestEvent(
                    label,
                    'Install',
                    TestStatus.skipped,
                    detail:
                        'Package already installed from a different repository; not overwritten',
                  ),
                );
                continue;
              }
              if (existing.isNotEmpty) {
                _record(
                  TestEvent(
                    label,
                    'Install',
                    TestStatus.skipped,
                    detail: 'Using existing installation (not overwritten)',
                  ),
                );
                accepted.add(source);
                continue;
              }
              final success = await runner.probe(label, 'Install', (_) async {
                attempted.add(source);
                try {
                  await engine.install(
                    source,
                    onProgress: (progress) {
                      final percent = (progress.clamp(0, 1) * 100).floor();
                      if (mounted && _installPercent != percent) {
                        _installPercent = percent;
                        _scheduleRefresh();
                      }
                    },
                  );
                  return true;
                } finally {
                  _installPercent = null;
                  if (mounted) _scheduleRefresh();
                }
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
                  TestEvent(
                    '${entry.name} · ${_key(entry)}',
                    'Load installed source',
                    TestStatus.failed,
                    detail: 'Installation exposed no matching runtime source',
                  ),
                );
              }
            }
            testSources = selectBatchSources(
              refreshed.where(
                (source) => accepted.any((entry) => matches(source, entry)),
              ),
              allLanguages: _allLanguages,
            );
            for (final entry in accepted) {
              if (refreshed.any((source) => matches(source, entry)) &&
                  !testSources.any((source) => matches(source, entry))) {
                _record(
                  TestEvent(
                    '${entry.name} · ${_key(entry)}',
                    'Language selection',
                    TestStatus.skipped,
                    detail: 'No matching English or universal source',
                  ),
                );
              }
            }
          }
          bool matchesTarget(ExtensionSource source, ExtensionSource target) =>
              _fromRepo
              ? sameBatchInstallUnit(source, target)
              : source.uniqueKey == target.uniqueKey;
          final remaining = {
            for (final target in batch)
              _selectionKey(target): testSources
                  .where((s) => matchesTarget(s, target))
                  .length,
          };
          if (!runner.stopped && mounted) {
            setState(
              () => _finished += remaining.values.where((n) => n == 0).length,
            );
          }
          await runner.runSources(
            testSources,
            _framework.openSession,
            onSourceCompleted: (source) {
              for (final target in batch.where(
                (t) => matchesTarget(source, t),
              )) {
                final count = remaining.update(
                  _selectionKey(target),
                  (n) => n - 1,
                );
                if (count == 0 && mounted) setState(() => _finished++);
              }
            },
          );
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
                TestEvent(
                  recorded.uniqueKey,
                  'Cleanup',
                  TestStatus.skipped,
                  detail:
                      'Installed version or repository changed; left untouched.',
                ),
              );
              _ledger.forget(recorded);
              continue;
            }
            await _framework.uninstall(matches.first);
            _ledger.forget(recorded);
            _record(
              TestEvent(recorded.uniqueKey, 'Cleanup', TestStatus.passed),
            );
          } catch (error, stack) {
            _record(
              TestEvent(
                recorded.uniqueKey,
                'Cleanup',
                TestStatus.failed,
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
      Text(label),
      const SizedBox(width: 8),
      AppDropdown<int>(
        value: value,
        compact: true,
        items: [
          for (final value in values)
            DropdownMenuItem(value: value, child: Text('$value')),
        ],
        onChanged: _locked
            ? null
            : (value) {
                if (value != null) setState(() => onChange(value));
              },
      ),
    ],
  );

  bool _issue(TestEvent event) =>
      event.status == TestStatus.failed ||
      event.status == TestStatus.timedOut ||
      event.status == TestStatus.empty;

  String _shortTarget(String target) {
    final parts = target.split(' · ');
    return parts.length > 1 && !parts[1].contains(':')
        ? parts.take(2).join(' · ')
        : parts.first;
  }

  Widget _configuration(
    String engineId,
    List<ExtensionEngine> engines,
  ) => SettingsSection(
    title: 'Test setup',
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
            onChanged: _locked
                ? null
                : (value) => setState(() {
                    _engineId = value;
                    _resetCatalog();
                  }),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final repo in [true, false])
                AppChip(
                  label: repo ? 'Repository' : 'Installed',
                  selected: _fromRepo == repo,
                  enabled: !_locked,
                  onSelected: (_) => setState(() {
                    _fromRepo = repo;
                    _resetCatalog();
                  }),
                ),
            ],
          ),
          if (_fromRepo) ...[
            const SizedBox(height: 8),
            AppTextField(
              controller: _repo,
              labelText: 'Repository URL',
              enabled: !_locked,
            ),
          ],
          const SizedBox(height: 8),
          AppButton(
            label: _catalog.isEmpty ? 'Load sources' : 'Reload sources',
            variant: AppButtonVariant.tonal,
            icon: Icons.refresh_rounded,
            onPressed: _locked ? null : () => _load(engineId),
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _queries,
            labelText: 'Search queries (one per line)',
            maxLines: 3,
            enabled: !_locked,
          ),
          const SizedBox(height: 8),
          AppExpandable(
            title: 'Advanced',
            subtitle:
                '${_allLanguages ? 'All languages' : 'English / universal'} · $_parallel workers',
            flat: true,
            bodyBuilder: (_) => Column(
              children: [
                SettingsSwitchTile(
                  title: 'All languages',
                  subtitle: 'Include other language variants',
                  value: _allLanguages,
                  onChanged: _locked
                      ? null
                      : (value) => setState(() {
                          _allLanguages = value;
                          _updatePackages();
                          _selected.retainAll(
                            _packages.map(_selectionKey).toSet(),
                          );
                        }),
                ),
                SettingsSwitchTile(
                  title: 'Extended probes',
                  subtitle: 'Pagination, popular, latest, filters, preferences',
                  value: _extended,
                  onChanged: _locked
                      ? null
                      : (value) => setState(() => _extended = value),
                ),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    _choice('Batch', _batchSize, [
                      5,
                      10,
                      20,
                    ], (v) => _batchSize = v),
                    _choice('Workers', _parallel, [
                      1,
                      2,
                      4,
                    ], (v) => _parallel = v),
                    _choice('Rounds', _rounds, [1, 2, 3], (v) => _rounds = v),
                  ],
                ),
                if (_rounds > 1)
                  SettingsSwitchTile(
                    title: 'Overlap rounds',
                    value: _overlap,
                    onChanged: _locked
                        ? null
                        : (v) => setState(() => _overlap = v),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _sourceRow(ExtensionSource source) {
    final key = _selectionKey(source);
    final selected = _selected.contains(key);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      child: SettingsCustomTile(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        onTap: _locked
            ? null
            : () => setState(() {
                if (selected) {
                  _selected.remove(key);
                } else {
                  _selected.add(key);
                }
              }),
        child: Row(
          children: [
            Checkbox(
              value: selected,
              onChanged: _locked
                  ? null
                  : (value) => setState(() {
                      if (value == true) {
                        _selected.add(key);
                      } else {
                        _selected.remove(key);
                      }
                    }),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    source.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${source.lang.toUpperCase()} · ${source.mediaType.name}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _resultRow(MapEntry<String, Map<String, TestEvent>> row) {
    final steps = row.value.values.toList();
    final issues = steps.where(_issue).length;
    final running = steps.any((event) => event.status == TestStatus.running);
    final failed = steps.any(
      (event) =>
          event.status == TestStatus.failed ||
          event.status == TestStatus.timedOut,
    );
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      child: AppExpandable(
        key: ValueKey(row.key),
        title: _shortTarget(row.key),
        subtitle: running
            ? 'Running'
            : failed
            ? 'Failed'
            : issues > 0
            ? 'Empty result'
            : steps.every((e) => e.status == TestStatus.skipped)
            ? 'Skipped'
            : steps.any((e) => e.status == TestStatus.cancelled)
            ? 'Cancelled'
            : 'Passed',
        leading: running
            ? const AppProgressIndicator(
                type: AppProgressType.circular,
                size: 20,
              )
            : Icon(
                failed
                    ? Icons.error_outline
                    : issues > 0
                    ? Icons.info_outline
                    : Icons.check_circle_outline,
                color: failed ? colors.error : colors.primary,
              ),
        bodyBuilder: (_) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final event in steps)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${event.operation} · ${event.status.name}'
                      '${event.elapsed == null ? '' : ' · ${event.elapsed!.inMilliseconds} ms'}',
                    ),
                    if (event.detail != null)
                      SelectableText(
                        event.detail!.split('\n').first,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
            AppButton(
              label: 'Copy details',
              icon: Icons.copy,
              variant: AppButtonVariant.text,
              size: AppButtonSize.small,
              onPressed: () => Clipboard.setData(
                ClipboardData(
                  text: _events.where((e) => e.target == row.key).join('\n\n'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final engines = _framework.engines.supported;
    if (engines.isEmpty) {
      return const Center(child: Text('No supported extension engines'));
    }
    final engineId = _engineId ?? engines.first.id;
    final packages = _showResults ? <ExtensionSource>[] : _visiblePackages;
    final selected = _packages
        .where((s) => _selected.contains(_selectionKey(s)))
        .length;
    final rows = _results.entries
        .where((row) => !_issuesOnly || row.value.values.any(_issue))
        .toList();
    final events = _results.values.expand((row) => row.values);
    final failures = events
        .where(
          (e) =>
              e.status == TestStatus.failed || e.status == TestStatus.timedOut,
        )
        .length;
    final empty = events.where((e) => e.status == TestStatus.empty).length;
    final passed = events.where((e) => e.status == TestStatus.passed).length;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              AppChip(
                label: 'Sources',
                selected: !_showResults,
                onSelected: (_) => setState(() => _showResults = false),
              ),
              AppChip(
                label: 'Results',
                selected: _showResults,
                onSelected: (_) => setState(() => _showResults = true),
              ),
              if (_events.isNotEmpty)
                AppButton(
                  label: 'Copy log',
                  icon: Icons.copy,
                  size: AppButtonSize.small,
                  variant: AppButtonVariant.text,
                  onPressed: () => Clipboard.setData(
                    ClipboardData(text: _events.join('\n\n')),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            key: PageStorageKey(_showResults),
            padding: const EdgeInsets.only(bottom: 16),
            itemCount: _showResults ? 1 + rows.length : 2 + packages.length,
            itemBuilder: (context, index) {
              if (_showResults) {
                if (index > 0) return _resultRow(rows[index - 1]);
                return SettingsSection(
                  title: 'Results',
                  child: SettingsCustomTile(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _status,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        if (_total > 0) ...[
                          const SizedBox(height: 8),
                          AppProgressIndicator(
                            type: AppProgressType.linear,
                            value: _finished / _total,
                          ),
                          Text('$_finished / $_total targets processed'),
                        ],
                        const SizedBox(height: 8),
                        Text(
                          'Operation results',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            SettingsValueChip(label: '$passed passed'),
                            SettingsValueChip(label: '$failures failed'),
                            SettingsValueChip(label: '$empty empty'),
                            AppChip(
                              label: 'Issues only',
                              selected: _issuesOnly,
                              onSelected: (v) =>
                                  setState(() => _issuesOnly = v),
                            ),
                          ],
                        ),
                        if (_ledger.temporary.isNotEmpty)
                          AppButton(
                            label:
                                'Remove ${_ledger.temporary.length} temporary packages',
                            icon: Icons.delete_outline,
                            variant: AppButtonVariant.destructive,
                            onPressed: _locked ? null : _confirmCleanup,
                          ),
                      ],
                    ),
                  ),
                );
              }
              if (index == 0) return _configuration(engineId, engines);
              if (index == 1) {
                return SettingsSection(
                  title: 'Sources · $selected selected',
                  subtitle: _catalog.isEmpty
                      ? null
                      : '${_packages.length} eligible · ${_allLanguages ? 'All languages' : 'EN / ALL'}',
                  child: SettingsCustomTile(
                    child: Column(
                      children: [
                        AppTextField(
                          controller: _filter,
                          labelText: 'Filter sources',
                          enabled: !_locked,
                          onChanged: (_) => setState(() {}),
                        ),
                        Wrap(
                          spacing: 8,
                          children: [
                            AppButton(
                              label: 'Select visible',
                              size: AppButtonSize.small,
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
                              size: AppButtonSize.small,
                              variant: AppButtonVariant.text,
                              onPressed: _locked
                                  ? null
                                  : () => setState(_selected.clear),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }
              return _sourceRow(packages[index - 2]);
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_busy) ...[
                  Text(
                    _runner != null && !_runner!.stopped && _events.isNotEmpty
                        ? '$_status · ${_shortTarget(_events.last.target)}${_installPercent == null ? '' : ' · $_installPercent%'}'
                        : _status,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  const AppProgressIndicator(type: AppProgressType.linear),
                ],
                const SizedBox(height: 6),
                if (_runner != null)
                  AppButton(
                    label: _runner!.stopped ? 'Stopping…' : 'Stop',
                    variant: AppButtonVariant.destructive,
                    onPressed: _runner!.stopped
                        ? null
                        : () {
                            unawaited(_runner!.stop());
                            setState(
                              () =>
                                  _status = 'Stopping; waiting for host calls',
                            );
                          },
                  )
                else
                  AppButton(
                    label: selected == 1
                        ? 'Test source'
                        : 'Test $selected sources',
                    icon: Icons.play_arrow_rounded,
                    onPressed: _locked || selected == 0
                        ? null
                        : () => _run(engineId),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

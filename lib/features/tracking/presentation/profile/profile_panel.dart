import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/tracking/domain/models/profile_content.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/presentation/widgets/tracker_bio_renderer.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/providers/content_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_card_grid.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_dialog.dart';
import 'package:shonenx/shared/widgets/app_dropdown.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_search_bar.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:shonenx/shared/widgets/app_text_field.dart';
part 'profile_action_dialog.dart';
part 'profile_item_tile.dart';

typedef LoadProfilePage = Future<ProfilePage> Function(
  int page,
  String? filter,
  String query,
);

String profileLocation(TrackerType type, [String? userId]) => Uri(
  path: '/profile',
  queryParameters: {'tracker': type.id, if (userId != null) 'user': userId},
).toString();

String profileError(Object error) {
  if (error is FormatException) return error.message;
  final text = error.toString();
  if (text.contains('HTTP 401')) {
    return 'Reconnect this tracker in Tracking settings.';
  }
  if (text.contains('HTTP 403')) {
    return 'This tracker account does not have access.';
  }
  if (text.contains('HTTP 404')) return 'The tracker could not find this item.';
  if (text.contains('HTTP 429')) {
    return 'The tracker is rate limiting requests. Try again shortly.';
  }
  return 'The tracker could not complete the request. Try again.';
}

class ProfilePanel extends ConsumerStatefulWidget {
  const ProfilePanel({
    super.key,
    required this.type,
    required this.load,
    this.filters = const [],
    this.searchLabel,
    this.searchFilter,
    this.onChanged,
    this.scrollable = true,
  });

  final TrackerType type;
  final LoadProfilePage load;
  final List<String> filters;
  final String? searchLabel;
  final String? searchFilter;
  final VoidCallback? onChanged;
  final bool scrollable;

  @override
  ConsumerState<ProfilePanel> createState() => _ProfilePanelState();
}

bool allowsProfileItem(ProfileItem item, ContentPrefs prefs) {
  final media = item.media;
  return media == null ||
      (prefs.enabledMediaTypes.contains(media.type) &&
          prefs.adultContentMode.allows(media.isAdult));
}

class _ProfilePanelState extends ConsumerState<ProfilePanel> {
  final _query = TextEditingController();
  final _scroll = ScrollController();
  final _items = <ProfileItem>[];
  List<ProfileAction> _actions = const [];
  String? _filter;
  String _submittedQuery = '';
  bool _loading = false;
  bool _working = false;
  bool _hasMore = false;
  Object? _error;
  int _page = 0;
  int _request = 0;

  bool get _hasSearch => widget.searchLabel != null;

  bool get _isSearchMode =>
      _hasSearch &&
      (widget.searchFilter == null || widget.searchFilter == _filter);

  @override
  void initState() {
    super.initState();
    _filter = widget.filters.firstOrNull;
    _load(reset: true);
  }

  @override
  void dispose() {
    _query.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load({bool reset = false, bool retain = false}) async {
    final request = ++_request;
    final page = reset ? 1 : _page + 1;
    setState(() {
      _loading = true;
      _error = null;
      if (reset && !retain) {
        _items.clear();
        _actions = const [];
        _page = 0;
        _hasMore = false;
      }
    });
    try {
      final result = await widget.load(page, _filter, _submittedQuery);
      if (!mounted || request != _request) return;
      setState(() {
        if (reset) _items.clear();
        _items.addAll(result.items);
        if (page == 1) _actions = result.actions;
        _page = page;
        _hasMore = result.hasNextPage;
      });
    } catch (error) {
      if (!mounted || request != _request) return;
      setState(() => _error = error);
    } finally {
      if (mounted && request == _request) setState(() => _loading = false);
    }
  }

  void _search(String value) {
    final query = value.trim();
    if (query.isNotEmpty &&
        widget.searchFilter != null &&
        _filter != widget.searchFilter) {
      setState(() => _filter = widget.searchFilter);
    } else if (_submittedQuery == query) {
      return;
    }
    _submittedQuery = query;
    if (_scroll.hasClients) _scroll.jumpTo(0);
    _load(reset: true);
  }

  Future<void> _run(ProfileAction action) async {
    if (_working) return;
    setState(() => _working = true);
    try {
      if (await runProfileAction(context, action) && mounted) {
        widget.onChanged?.call();
        await _load(reset: true, retain: true);
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(contentPrefsProvider);
    final visibleItems =
        _items.where((item) => allowsProfileItem(item, prefs)).toList();
    final children = <Widget>[
      if (widget.filters.length > 1 || _hasSearch)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final filterWidget =
                  widget.filters.length > 1 && widget.filters.length <= 6
                  ? Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final filter in widget.filters)
                          AppChip(
                            label: filter,
                            selected: _filter == filter,
                            showBorder: false,
                            showCheckmark: false,
                            onSelected: (_) {
                              if (filter == _filter) return;
                              _query.clear();
                              _submittedQuery = '';
                              setState(() => _filter = filter);
                              if (_scroll.hasClients) _scroll.jumpTo(0);
                              _load(reset: true);
                            },
                          ),
                      ],
                    )
                  : (widget.filters.length > 6
                        ? AppDropdown<String>(
                            value: _filter,
                            isExpanded: false,
                            items: [
                              for (final filter in widget.filters)
                                DropdownMenuItem(
                                  value: filter,
                                  child: Text(filter),
                                ),
                            ],
                            onChanged: (value) {
                              if (value == _filter) return;
                              _query.clear();
                              _submittedQuery = '';
                              setState(() => _filter = value);
                              if (_scroll.hasClients) _scroll.jumpTo(0);
                              _load(reset: true);
                            },
                          )
                        : null);

              final searchWidget = _hasSearch
                  ? AppSearchBar(
                      controller: _query,
                      autofocus: false,
                      hintText: widget.searchLabel!,
                      leading: const Icon(Icons.search_rounded),
                      onBackPressed: () => FocusScope.of(context).unfocus(),
                      onClearPressed: () {
                        _query.clear();
                        _search('');
                      },
                      onSubmitted: _search,
                    )
                  : null;

              if (filterWidget != null &&
                  searchWidget != null &&
                  constraints.maxWidth >= 620) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    filterWidget,
                    const SizedBox(width: 12),
                    Expanded(child: searchWidget),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (filterWidget != null) filterWidget,
                  if (filterWidget != null && searchWidget != null)
                    const SizedBox(height: 10),
                  if (searchWidget != null) searchWidget,
                ],
              );
            },
          ),
        ),
      if (_actions.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final action in _actions)
                AppButton(
                  label: action.label,
                  variant: AppButtonVariant.tonal,
                  size: AppButtonSize.small,
                  onPressed: _working ? null : () => _run(action),
                ),
            ],
          ),
        ),
      if (_loading || _working)
        const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: AppProgressIndicator(type: AppProgressType.linear),
        ),
      if (_error != null)
        AppEmptyState(
          icon: Icons.cloud_off_outlined,
          title: context.t.tracking.couldnTLoadThisSection,
          subtitle: profileError(_error!),
          action: AppButton(
            label: context.t.common.retry,
            variant: AppButtonVariant.tonal,
            onPressed: () => _load(reset: !_hasMore, retain: true),
          ),
        ),
      if (!_loading && _error == null && visibleItems.isEmpty && !_hasMore)
        AppEmptyState(
          icon: _isSearchMode ? Icons.search_rounded : Icons.inbox_outlined,
          title: _isSearchMode && _submittedQuery.isEmpty
              ? widget.searchLabel!
              : _isSearchMode && _submittedQuery.isNotEmpty
              ? 'No results found'
              : 'Nothing here yet',
          subtitle: _isSearchMode && _submittedQuery.isEmpty
              ? 'Enter a search and press Return.'
              : 'There are no entries to display.',
        ),
      if (visibleItems.isNotEmpty)
        LayoutBuilder(
          builder: (context, constraints) {
            final chartItems = visibleItems
                .where(
                  (item) =>
                      item.statKind != null && item.statEntries.isNotEmpty,
                )
                .toList();
            final regularItems = visibleItems
                .where(
                  (item) => item.statKind == null || item.statEntries.isEmpty,
                )
                .toList();
            if (chartItems.isNotEmpty) {
              final chartCols = constraints.maxWidth >= 680 ? 2 : 1;
              final listCols = constraints.maxWidth >= 920
                  ? 3
                  : (constraints.maxWidth >= 540 ? 2 : 1);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (chartCols == 1)
                    AppCardGroup(
                      padding: EdgeInsets.zero,
                      gap: 4,
                      children: [
                        for (final item in chartItems)
                          ProfileItemTile(
                            item: item,
                            type: widget.type,
                            enabled: !_working,
                            onAction: _run,
                          ),
                      ],
                    )
                  else
                    AppCardGrid.count(
                      crossAxisCount: chartCols,
                      padding: EdgeInsets.zero,
                      gap: 4,
                      outerRadius: 20,
                      innerRadius: 8,
                      items: [
                        for (final item in chartItems)
                          AppCardGridItem(
                            span: item.statKind == ProfileStatKind.summary
                                ? chartCols
                                : 1,
                            padding: EdgeInsets.zero,
                            child: ProfileItemTile(
                              item: item,
                              type: widget.type,
                              enabled: !_working,
                              inGrid: true,
                              onAction: _run,
                            ),
                          ),
                      ],
                    ),
                  if (regularItems.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    if (listCols == 1)
                      AppCardGroup(
                        padding: EdgeInsets.zero,
                        gap: 4,
                        children: [
                          for (final item in regularItems)
                            ProfileItemTile(
                              item: item,
                              type: widget.type,
                              enabled: !_working,
                              onAction: _run,
                            ),
                        ],
                      )
                    else
                      AppCardGrid.count(
                        crossAxisCount: listCols,
                        padding: EdgeInsets.zero,
                        gap: 4,
                        outerRadius: 20,
                        innerRadius: 8,
                        items: [
                          for (final item in regularItems)
                            AppCardGridItem(
                              padding: EdgeInsets.zero,
                              child: ProfileItemTile(
                                item: item,
                                type: widget.type,
                                enabled: !_working,
                                inGrid: true,
                                onAction: _run,
                              ),
                            ),
                        ],
                      ),
                  ],
                ],
              );
            }
            final hasBodies = visibleItems.any(
              (item) => item.body != null && item.body!.trim().isNotEmpty,
            );
            final cols = hasBodies
                ? 1
                : (constraints.maxWidth >= 920
                      ? 3
                      : (constraints.maxWidth >= 540 ? 2 : 1));
            if (cols == 1) {
              return AppCardGroup(
                padding: EdgeInsets.zero,
                gap: 4,
                children: [
                  for (final item in visibleItems)
                    ProfileItemTile(
                      item: item,
                      type: widget.type,
                      enabled: !_working,
                      onAction: _run,
                      onDetailChanged: () {
                        widget.onChanged?.call();
                        _load(reset: true, retain: true);
                      },
                    ),
                ],
              );
            }
            return AppCardGrid.count(
              crossAxisCount: cols,
              padding: EdgeInsets.zero,
              gap: 4,
              outerRadius: 20,
              innerRadius: 8,
              items: [
                for (final item in visibleItems)
                  AppCardGridItem(
                    span: item.statKind == ProfileStatKind.summary ? cols : 1,
                    padding: EdgeInsets.zero,
                    child: ProfileItemTile(
                      item: item,
                      type: widget.type,
                      enabled: !_working,
                      inGrid: true,
                      onAction: _run,
                      onDetailChanged: () {
                        widget.onChanged?.call();
                        _load(reset: true, retain: true);
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      if (_hasMore && _error == null)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Align(
            alignment: Alignment.centerLeft,
            child: AppButton(
              label: context.t.common.loadMore,
              variant: AppButtonVariant.tonal,
              size: AppButtonSize.small,
              onPressed: _loading ? null : _load,
            ),
          ),
        ),
      const SizedBox(height: 24),
    ];
    return widget.scrollable
        ? ListView(controller: _scroll, children: children)
        : SliverList.list(children: children);
  }
}

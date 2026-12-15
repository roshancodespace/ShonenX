part of 'profile_panel.dart';

class ProfileItemActionMenu extends StatelessWidget {
  const ProfileItemActionMenu({
    super.key,
    required this.item,
    required this.enabled,
    required this.onAction,
  });

  final ProfileItem item;
  final bool enabled;
  final ValueChanged<ProfileAction> onAction;

  @override
  Widget build(BuildContext context) {
    final url = Uri.tryParse(item.url ?? '');
    final web = url != null && (url.scheme == 'https' || url.scheme == 'http');
    final copyAction = web
        ? profileAction(ProfileActionKind.add, 'Copy link', (_) async {
            await Clipboard.setData(ClipboardData(text: url.toString()));
            if (context.mounted) {
              AppSnackbar.info(context, 'Link copied');
            }
          })
        : null;
    final allActions = [...item.actions, ?copyAction];
    if (allActions.isEmpty) return const SizedBox.shrink();

    return AppDropdown<ProfileAction>(
      value: null,
      isExpanded: false,
      compact: true,
      customTrigger: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.52),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.more_vert_rounded,
          size: 15,
          color: Colors.white,
        ),
      ),
      items: [
        for (final action in allActions)
          DropdownMenuItem(value: action, child: Text(action.label)),
      ],
      onChanged: enabled
          ? (action) {
              if (action != null) onAction(action);
            }
          : null,
    );
  }
}

class ProfileItemTile extends StatefulWidget {
  const ProfileItemTile({
    super.key,
    required this.item,
    required this.type,
    required this.enabled,
    required this.onAction,
    this.onDetailChanged,
    this.inGrid = false,
  });

  final ProfileItem item;
  final TrackerType type;
  final bool enabled;
  final ValueChanged<ProfileAction> onAction;
  final VoidCallback? onDetailChanged;
  final bool inGrid;

  @override
  State<ProfileItemTile> createState() => _ProfileItemTileState();
}

class _ProfileItemTileState extends State<ProfileItemTile> {
  bool _reveal = false;

  @override
  void didUpdateWidget(covariant ProfileItemTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.body != widget.item.body) _reveal = false;
  }

  Future<void> _openDetail() async {
    final item = widget.item;
    final type = widget.type;
    final width = MediaQuery.sizeOf(context).width;
    var changed = false;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AppScaffold(
          title: item.title,
          body: Padding(
            padding: EdgeInsets.symmetric(horizontal: width >= 840 ? 28 : 16),
            child: ProfilePanel(
              type: type,
              load: (page, _, _) => item.detail!(page),
              onChanged: () => changed = true,
            ),
          ),
        ),
      ),
    );
    if (mounted && changed) widget.onDetailChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final media = item.media;
    final body = item.body;
    final url = Uri.tryParse(item.url ?? '');
    final web = url != null && (url.scheme == 'https' || url.scheme == 'http');
    void openMedia() =>
        context.push('/details/${media!.type.id}', extra: media);
    void openPerson() =>
        context.push(profileLocation(widget.type, item.userId));
    final VoidCallback? primary = item.detail != null
        ? _openDetail
        : (item.userId != null
              ? openPerson
              : (media != null
                    ? openMedia
                    : (web
                          ? () => launchUrl(
                              url,
                              mode: LaunchMode.externalApplication,
                            )
                          : null)));
    if (item.statKind != null && item.statEntries.isNotEmpty) {
      final chartContent = _ProfileStatCardContent(
        title: item.title,
        kind: item.statKind!,
        entries: item.statEntries,
        hasDetail: item.detail != null,
      );
      if (widget.inGrid) {
        return InkWell(
          onTap: primary,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: chartContent,
          ),
        );
      }
      return AppCardSurface(
        onTap: primary,
        padding: const EdgeInsets.all(16),
        child: chartContent,
      );
    }

    final thumbRadius = (GlobalUI.uiRoundness * 0.55).clamp(6.0, 14.0);
    final hasBody = body != null && body.trim().isNotEmpty;
    final hasFooterActions =
        item.actions.isNotEmpty ||
        (item.userId != null && item.detail != null) ||
        (media != null && (item.detail != null || item.userId != null)) ||
        (web && item.detail != null);

    IconData actionIcon(ProfileActionKind kind) => switch (kind) {
      ProfileActionKind.favorite => Icons.favorite_border_rounded,
      ProfileActionKind.unfavorite => Icons.heart_broken_outlined,
      ProfileActionKind.moveUp => Icons.arrow_upward_rounded,
      ProfileActionKind.moveDown => Icons.arrow_downward_rounded,
      ProfileActionKind.delete => Icons.delete_outline_rounded,
      ProfileActionKind.follow => Icons.person_add_alt_1_outlined,
      ProfileActionKind.unfollow => Icons.person_remove_outlined,
      ProfileActionKind.like => Icons.thumb_up_outlined,
      ProfileActionKind.unlike => Icons.thumb_up_rounded,
      ProfileActionKind.edit => Icons.edit_outlined,
      ProfileActionKind.reply => Icons.reply_rounded,
      ProfileActionKind.message => Icons.mail_outline_rounded,
      ProfileActionKind.markRead => Icons.done_all_rounded,
      _ => Icons.bolt_rounded,
    };

    Widget buildOverflow() {
      final copyAction = web
          ? profileAction(ProfileActionKind.add, 'Copy link', (_) async {
              await Clipboard.setData(ClipboardData(text: url.toString()));
              if (context.mounted) {
                AppSnackbar.info(context, 'Link copied');
              }
            })
          : null;
      final overflowItems = [...item.actions.skip(2), ?copyAction];
      if (overflowItems.isEmpty) return const SizedBox.shrink();
      return AppDropdown<ProfileAction>(
        value: null,
        isExpanded: false,
        compact: true,
        customTrigger: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(
            Icons.more_vert_rounded,
            size: 18,
            color: colors.onSurfaceVariant,
          ),
        ),
        items: [
          for (final action in overflowItems)
            DropdownMenuItem(value: action, child: Text(action.label)),
        ],
        onChanged: widget.enabled
            ? (action) {
                if (action != null) widget.onAction(action);
              }
            : null,
      );
    }

    final inlineActions = !hasBody && hasFooterActions;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (item.image != null && item.image!.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(thumbRadius),
                child: SizedBox(
                  width: 46,
                  height: 66,
                  child: SmartImage(imageUrl: item.image!, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (item.subtitle != null && item.subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.subtitle!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (inlineActions) ...[
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (item.actions.isNotEmpty)
                    AppActionButtonGroup(
                      outlined: false,
                      variant: AppActionGroupVariant.surface,
                      height: 32,
                      iconSize: 16,
                      gap: 2,
                      items: [
                        for (final action in item.actions.take(2))
                          AppActionItem(
                            icon: actionIcon(action.kind),
                            tooltip: action.label,
                            enabled: widget.enabled,
                            isDestructive:
                                action.kind == ProfileActionKind.delete ||
                                action.kind == ProfileActionKind.unfavorite,
                            onTap: () => widget.onAction(action),
                          ),
                      ],
                    ),
                  if (item.actions.length > 2 || (web && item.detail != null))
                    buildOverflow(),
                ],
              ),
            ],
            if (item.detail != null)
              Icon(
                Icons.chevron_right_rounded,
                color: colors.onSurfaceVariant,
              ),
          ],
        ),
        if (hasBody) ...[
          const SizedBox(height: 10),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topLeft,
            child: item.showSpoiler && !_reveal
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: AppButton(
                      label: 'Reveal spoiler',
                      variant: AppButtonVariant.tonal,
                      size: AppButtonSize.small,
                      onPressed: () => setState(() => _reveal = true),
                    ),
                  )
                : TrackerBioRenderer(bio: body),
          ),
        ],
        if (hasBody && hasFooterActions) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (item.userId != null && item.detail != null)
                AppButton(
                  label: 'View profile',
                  variant: AppButtonVariant.text,
                  size: AppButtonSize.small,
                  onPressed: openPerson,
                ),
              if (media != null &&
                  (item.detail != null || item.userId != null))
                AppButton(
                  label: 'View title',
                  variant: AppButtonVariant.text,
                  size: AppButtonSize.small,
                  onPressed: openMedia,
                ),
              for (final action in item.actions.take(2))
                AppButton(
                  label: action.label,
                  variant: AppButtonVariant.tonal,
                  size: AppButtonSize.small,
                  onPressed: widget.enabled
                      ? () => widget.onAction(action)
                      : null,
                ),
              if (item.actions.length > 2 || (web && item.detail != null))
                buildOverflow(),
            ],
          ),
        ],
      ],
    );

    if (widget.inGrid) {
      return InkWell(
        onTap: primary,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: content,
        ),
      );
    }

    return AppCardSurface(
      onTap: primary,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: content,
    );
  }
}

class _ProfileStatCardContent extends StatelessWidget {
  const _ProfileStatCardContent({
    required this.title,
    required this.kind,
    required this.entries,
    required this.hasDetail,
  });

  final String title;
  final ProfileStatKind kind;
  final List<ProfileStatEntry> entries;
  final bool hasDetail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final maxVal = entries.fold<num>(
      1,
      (prev, e) => e.value > prev ? e.value : prev,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title.toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ),
            if (hasDetail)
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: cs.onSurfaceVariant,
              ),
          ],
        ),
        const SizedBox(height: 14),
        if (kind == ProfileStatKind.summary)
          Builder(
            builder: (context) {
              Widget buildSummaryItem(ProfileStatEntry entry) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (entry.meta == 'score' && entry.value > 0) ...[
                    SizedBox(
                      width: 34,
                      height: 34,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(
                          begin: 0,
                          end:
                              (entry.value > 10
                                      ? entry.value / 100
                                      : entry.value / 10)
                                  .clamp(0.05, 1.0)
                                  .toDouble(),
                        ),
                        duration: const Duration(milliseconds: 480),
                        curve: Curves.easeOutCubic,
                        builder: (_, v, _) => Stack(
                          alignment: Alignment.center,
                          children: [
                            AppProgressIndicator(
                              type: AppProgressType.circular,
                              style: AppProgressStyle.classic,
                              value: v,
                              size: 34,
                              strokeWidth: 3.5,
                            ),
                            Icon(
                              Icons.star_rounded,
                              size: 14,
                              color: cs.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        entry.meta != null && entry.meta != 'score'
                            ? entry.meta!
                            : '${entry.value}',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        entry.label.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              );

              final wideSummary =
                  MediaQuery.sizeOf(context).width >= 600 &&
                  entries.length <= 4;
              if (wideSummary) {
                return Row(
                  children: [
                    for (final entry in entries)
                      Expanded(child: Center(child: buildSummaryItem(entry))),
                  ],
                );
              }
              if (entries.length == 4) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Center(child: buildSummaryItem(entries[0])),
                        ),
                        Expanded(
                          child: Center(child: buildSummaryItem(entries[1])),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Center(child: buildSummaryItem(entries[2])),
                        ),
                        Expanded(
                          child: Center(child: buildSummaryItem(entries[3])),
                        ),
                      ],
                    ),
                  ],
                );
              }
              return Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 28,
                  runSpacing: 14,
                  children: [
                    for (final entry in entries) buildSummaryItem(entry),
                  ],
                ),
              );
            },
          )
        else if (kind == ProfileStatKind.columns)
          SizedBox(
            height: 118,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final entry in entries)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '${entry.value}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: cs.onSurfaceVariant,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                            maxLines: 1,
                          ),
                          const SizedBox(height: 4),
                          Expanded(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: TweenAnimationBuilder<double>(
                                tween: Tween(
                                  begin: 0,
                                  end: (entry.value / maxVal)
                                      .clamp(0.06, 1.0)
                                      .toDouble(),
                                ),
                                duration: const Duration(milliseconds: 420),
                                curve: Curves.easeOutCubic,
                                builder: (_, t, _) => FractionallySizedBox(
                                  heightFactor: t,
                                  widthFactor: 1,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: entry.value == maxVal
                                          ? cs.primary
                                          : cs.primary.withValues(alpha: 0.42),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            entry.label,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: cs.onSurfaceVariant,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < entries.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        entries[i].label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (entries[i].meta != null) ...[
                      Text(
                        entries[i].meta!,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      '${entries[i].value}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    height: 6,
                    color: cs.surfaceContainerHighest,
                    alignment: Alignment.centerLeft,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(
                        begin: 0,
                        end: (entries[i].value / maxVal)
                            .clamp(0.04, 1.0)
                            .toDouble(),
                      ),
                      duration: const Duration(milliseconds: 420),
                      curve: Curves.easeOutCubic,
                      builder: (_, t, _) => FractionallySizedBox(
                        widthFactor: t,
                        child: Container(
                          color: i == 0
                              ? cs.primary
                              : cs.primary.withValues(alpha: 0.65),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
      ],
    );
  }
}

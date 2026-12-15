part of 'profile_panel.dart';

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

    Widget buildOverflow() => PopupMenuButton<ProfileAction>(
      tooltip: 'More actions',
      enabled: widget.enabled,
      icon: Icon(
        Icons.more_vert_rounded,
        size: 18,
        color: colors.onSurfaceVariant,
      ),
      onSelected: widget.onAction,
      itemBuilder: (_) => [
        for (final action in item.actions.skip(2))
          PopupMenuItem(value: action, child: Text(action.label)),
        if (web)
          PopupMenuItem(
            value: profileAction(
              ProfileActionKind.add,
              'Copy link',
              (_) async {
                await Clipboard.setData(ClipboardData(text: url.toString()));
                if (context.mounted) {
                  AppSnackbar.info(context, 'Link copied');
                }
              },
            ),
            child: const Text('Copy link'),
          ),
      ],
    );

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
                  for (final action in item.actions.take(2))
                    AppIconButton(
                      size: 32,
                      radius: 10,
                      backgroundColor: colors.surfaceContainerHighest
                          .withValues(alpha: 0.7),
                      foregroundColor:
                          action.kind == ProfileActionKind.delete ||
                              action.kind == ProfileActionKind.unfavorite
                          ? colors.error
                          : colors.onSurface,
                      tooltip: action.label,
                      icon: Icon(actionIcon(action.kind), size: 17),
                      onPressed: widget.enabled
                          ? () => widget.onAction(action)
                          : null,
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

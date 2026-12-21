import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/core/services/notification_service.dart';
import 'package:shonenx/core/utils/formatting.dart';
import 'package:shonenx/features/discovery/presentation/widgets/cards/media_card.dart';
import 'package:shonenx/features/discovery/presentation/widgets/rows/horizontal_section.dart';
import 'package:shonenx/features/discovery/presentation/widgets/sheets/characters_sheet.dart';
import 'package:shonenx/features/notifications/domain/airing_reminders.dart';
import 'package:shonenx/features/notifications/domain/models/notification_subscription.dart';
import 'package:shonenx/features/notifications/presentation/widgets/notification_subscription_sheet.dart';
import 'package:shonenx/features/notifications/providers/notification_subscriptions_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/staggered_fade_in.dart';
import 'package:shonenx/features/discovery/providers/details_provider.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';

abstract final class _Space {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

const double _characterImageWidth = 74;
const double _characterImageHeight = 112;
const double _characterCardPadding = 0;
const double _characterCardWidth = 284;

const StadiumBorder _stadium = StadiumBorder();

double _largeRadius(double uiRoundness) =>
    uiRoundness.clamp(16.0, 28.0).toDouble();

bool _hasText(String? value) => value != null && value.isNotEmpty;

String _sentenceCase(String value) {
  final text = value.replaceAll('_', ' ').trim().toLowerCase();
  if (text.isEmpty) return text;
  return text[0].toUpperCase() + text.substring(1);
}

String _compactNumber(int number) {
  String trim(double value) {
    final fixed = value.toStringAsFixed(1);
    return fixed.endsWith('.0') ? fixed.substring(0, fixed.length - 2) : fixed;
  }

  if (number >= 1000000) return '${trim(number / 1000000)}M';
  if (number >= 1000) return '${trim(number / 1000)}k';
  return number.toString();
}

String _formatAirTimestamp(DateTime dt) {
  final local = dt.toLocal();
  const months = [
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
  final month = months[(local.month - 1).clamp(0, 11)];
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '$month ${local.day} · $hour:$minute';
}

List<_DetailPair> _detailPairs(BuildContext context, UnifiedMedia media) {
  final l10n = context.l10n;
  return [
    if (media.studios != null && media.studios!.isNotEmpty)
      _DetailPair(l10n.detailsStudio, media.studios!.join(', ')),
    if (_hasText(media.source))
      _DetailPair('Source', _sentenceCase(media.source!)),
    if ((media.duration ?? 0) > 0)
      _DetailPair(l10n.detailsDuration, l10n.detailsMinutes(media.duration!)),
    if ((media.volumes ?? 0) > 0)
      _DetailPair(l10n.detailsVolumes, '${media.volumes}'),
    if ((media.favourites ?? 0) > 0)
      _DetailPair(l10n.detailsFavorites, _compactNumber(media.favourites!)),
    if ((media.popularity ?? 0) > 0)
      _DetailPair(l10n.detailsPopularity, '#${media.popularity}'),
  ];
}

class AboutTabWidget extends ConsumerStatefulWidget {
  final UnifiedMedia media;
  final VoidCallback? onEpisodesTabRequested;
  final double uiRoundness;
  final bool hasFloatingAction;

  const AboutTabWidget({
    super.key,
    required this.media,
    this.onEpisodesTabRequested,
    required this.uiRoundness,
    this.hasFloatingAction = false,
  });

  @override
  ConsumerState<AboutTabWidget> createState() => _AboutTabWidgetState();
}

class _AboutTabWidgetState extends ConsumerState<AboutTabWidget>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final media = widget.media;
    final radius = _largeRadius(widget.uiRoundness);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isWideScreen = screenWidth >= 840;
    final cs = Theme.of(context).colorScheme;

    final hasSynopsis = _hasText(media.description);
    final hasTags = media.tags != null && media.tags!.isNotEmpty;
    final hasGenres = media.genres != null && media.genres!.isNotEmpty;
    final hasRelations = media.relations != null && media.relations!.isNotEmpty;
    final hasRecommendations =
        media.recommendations != null && media.recommendations!.isNotEmpty;
    final hasCharacters =
        (media.characters != null && media.characters!.isNotEmpty) ||
        media.id.isNotEmpty;
    final hasLinks =
        media.externalLinks != null && media.externalLinks!.isNotEmpty;
    final hasAlternativeTitles =
        _hasText(media.title.english) ||
        _hasText(media.title.romaji) ||
        _hasText(media.title.native) ||
        (media.synonyms != null && media.synonyms!.isNotEmpty);
    final details = _detailPairs(context, media);
    final hasLeftColumn = hasSynopsis || hasGenres || hasTags;
    final hasRightColumn =
        details.isNotEmpty || hasAlternativeTitles || hasLinks;

    final status = media.status?.toLowerCase();
    final showReminderPreview =
        canConfigureAiringReminders &&
        !NotificationService.supportsScheduledReminders &&
        media.type == MediaType.ANIME;
    final items = <Widget>[
      if (media.airingAt != null ||
          (canConfigureAiringReminders &&
              (status == 'releasing' ||
                  status == 'currently_airing' ||
                  showReminderPreview)))
        _AiringBanner(
          media: media,
          onEpisodesTabRequested: widget.onEpisodesTabRequested,
        ),
      if (isWideScreen && hasLeftColumn && hasRightColumn)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hasSynopsis) Synopsis(description: media.description!),
                  if (hasSynopsis && (hasGenres || hasTags))
                    const SizedBox(height: _Space.xl),
                  if (hasGenres || hasTags)
                    _GenresAndTagsSection(
                      genres: media.genres ?? [],
                      tags: media.tags ?? [],
                      mediaType: media.type,
                    ),
                ],
              ),
            ),
            const SizedBox(width: 28),
            Expanded(
              flex: 2,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: cs.outlineVariant.withValues(alpha: 0.18),
                      width: 1,
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(left: AppPageInsets.paneGap),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (details.isNotEmpty)
                        _MediaDetailsSection(details: details),
                      if (details.isNotEmpty && hasAlternativeTitles)
                        const SizedBox(height: _Space.xl),
                      if (hasAlternativeTitles)
                        _AlternativeTitlesTile(
                          title: media.title,
                          synonyms: media.synonyms ?? [],
                        ),
                      if ((details.isNotEmpty || hasAlternativeTitles) &&
                          hasLinks)
                        const SizedBox(height: _Space.xl),
                      if (hasLinks)
                        _ExternalLinksList(links: media.externalLinks!),
                    ],
                  ),
                ),
              ),
            ),
          ],
        )
      else ...[
        if (hasSynopsis) Synopsis(description: media.description!),
        if (details.isNotEmpty) _MediaDetailsSection(details: details),
        if (hasGenres || hasTags)
          _GenresAndTagsSection(
            genres: media.genres ?? [],
            tags: media.tags ?? [],
            mediaType: media.type,
          ),
        if (hasAlternativeTitles)
          _AlternativeTitlesTile(
            title: media.title,
            synonyms: media.synonyms ?? [],
          ),
        if (hasLinks) _ExternalLinksList(links: media.externalLinks!),
      ],
      if (hasCharacters)
        _CharactersList(
          origin: media.detailsRef,
          mediaId: media.id,
          mediaType: media.type,
          mediaTitle: media.title.getPreferedTitle,
          characters: media.characters ?? [],
          radius: radius,
        ),
      if (hasRelations)
        _RelationsList(relations: media.relations!, parentType: media.type),
      if (hasRecommendations)
        _RecommendationsList(recommendations: media.recommendations!),
    ];

    final bottomPadding = widget.hasFloatingAction
        ? 88.0
        : AppPageInsets.bottomOf(context);
    const horizontalPadding = AppPageInsets.horizontal;

    return ListView.separated(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        _Space.md,
        horizontalPadding,
        bottomPadding,
      ),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: _Space.xxl),
      itemBuilder: (context, index) {
        return StaggeredFadeIn(index: index, child: items[index]);
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onTap;
  final Widget? trailing;

  const _SectionHeader({required this.title, this.onTap, this.trailing});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 36),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );

    if (onTap == null) return row;

    return InkWell(onTap: onTap, customBorder: _stadium, child: row);
  }
}

class _SubLabel extends StatelessWidget {
  final String text;

  const _SubLabel(this.text);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.titleSmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _TonalCircle extends StatelessWidget {
  final Widget child;

  const _TonalCircle({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        shape: BoxShape.circle,
      ),
      child: child,
    );
  }
}

class _DetailPair {
  final String label;
  final String value;
  const _DetailPair(this.label, this.value);
}

class _EditorialSpecGrid extends StatelessWidget {
  final List<_DetailPair> rows;

  const _EditorialSpecGrid({required this.rows});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 540 ? 3 : 2;
        const spacing = 16.0;
        final itemWidth = (width - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: _Space.lg,
          children: [
            for (final row in rows)
              SizedBox(
                width: itemWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      row.label.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.9,
                        fontSize: 10,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      row.value,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: cs.onSurface,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _HairlineRows extends StatelessWidget {
  final List<_DetailPair> rows;

  const _HairlineRows({required this.rows});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0)
            Divider(
              height: 1,
              thickness: 1,
              color: cs.outlineVariant.withValues(alpha: 0.14),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: _Space.sm + 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 96,
                  child: Text(
                    rows[i].label,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    rows[i].value,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: cs.onSurface,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _MediaDetailsSection extends StatelessWidget {
  final List<_DetailPair> details;

  const _MediaDetailsSection({required this.details});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(title: context.l10n.detailsInformation),
        const SizedBox(height: _Space.md),
        _EditorialSpecGrid(rows: details),
      ],
    );
  }
}

class _AlternativeTitlesTile extends StatefulWidget {
  final MediaTitle title;
  final List<String> synonyms;

  const _AlternativeTitlesTile({required this.title, required this.synonyms});

  @override
  State<_AlternativeTitlesTile> createState() => _AlternativeTitlesTileState();
}

class _AlternativeTitlesTileState extends State<_AlternativeTitlesTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final title = widget.title;
    final hasSynonyms = widget.synonyms.isNotEmpty;

    final rows = <_DetailPair>[
      if (_hasText(title.english))
        _DetailPair(l10n.detailsEnglish, title.english!),
      if (_hasText(title.romaji))
        _DetailPair(l10n.detailsRomaji, title.romaji!),
      if (_hasText(title.native))
        _DetailPair(l10n.detailsNative, title.native!),
      if (_expanded && hasSynonyms)
        _DetailPair(l10n.detailsSynonyms, widget.synonyms.join(', ')),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          title: l10n.detailsAlternativeTitles,
          onTap: hasSynonyms
              ? () => setState(() => _expanded = !_expanded)
              : null,
          trailing: hasSynonyms
              ? _TonalCircle(
                  child: AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 22,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                )
              : null,
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: rows.isEmpty
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(top: _Space.sm),
                  child: _HairlineRows(rows: rows),
                ),
        ),
      ],
    );
  }
}

class _GenresAndTagsSection extends StatelessWidget {
  final List<String> genres;
  final List<MediaTag> tags;
  final MediaType? mediaType;

  const _GenresAndTagsSection({
    required this.genres,
    required this.tags,
    this.mediaType,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (genres.isNotEmpty) ...[
          const _SectionHeader(title: 'Genres'),
          const SizedBox(height: _Space.md),
          Wrap(
            spacing: _Space.sm,
            runSpacing: _Space.sm,
            children: [
              for (final genre in genres)
                AppChip(
                  label: genre,
                  selected: true,
                  showCheckmark: false,
                  showBorder: false,
                  onTap: () =>
                      context.goDiscover(genres: [genre], type: mediaType),
                ),
            ],
          ),
        ],
        if (genres.isNotEmpty && tags.isNotEmpty)
          const SizedBox(height: _Space.xl),
        if (tags.isNotEmpty) ...[
          const _SubLabel('Tags'),
          const SizedBox(height: _Space.sm),
          Wrap(
            spacing: _Space.sm,
            runSpacing: _Space.sm,
            children: [
              for (final tag in tags)
                AppChip(
                  label: tag.name,
                  onTap: () =>
                      context.goDiscover(tags: [tag.name], type: mediaType),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _CharactersList extends ConsumerStatefulWidget {
  final MediaRef? origin;
  final String mediaId;
  final MediaType mediaType;
  final String mediaTitle;
  final List<MediaCharacter> characters;
  final double radius;

  const _CharactersList({
    required this.origin,
    required this.mediaId,
    required this.mediaType,
    required this.mediaTitle,
    required this.characters,
    required this.radius,
  });

  @override
  ConsumerState<_CharactersList> createState() => _CharactersListState();
}

class _CharactersListState extends ConsumerState<_CharactersList> {
  List<MediaCharacter> _list = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _list = List.from(widget.characters);
    if (_list.isEmpty && widget.mediaId.isNotEmpty) {
      _fetchInitialCharacters();
    }
  }

  Future<void> _fetchInitialCharacters() async {
    setState(() => _isLoading = true);
    try {
      final tracker = ref.read(originTrackerProvider(widget.origin));
      if (tracker == null) {
        setState(() => _isLoading = false);
        return;
      }
      final res = await tracker.getCharacters(
        widget.origin?.id ?? widget.mediaId,
        page: 1,
        perPage: 15,
        type: widget.mediaType,
      );
      if (mounted) {
        setState(() {
          _list = res.items;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _openAll() {
    CharactersSheet.show(
      context,
      origin: widget.origin,
      mediaId: widget.mediaId,
      mediaType: widget.mediaType,
      mediaTitle: widget.mediaTitle,
      initialCharacters: widget.characters,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_list.isEmpty && !_isLoading) return const SizedBox.shrink();

    final cs = Theme.of(context).colorScheme;
    const height = _characterImageHeight + _characterCardPadding * 2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          title: 'Characters & cast',
          onTap: _openAll,
          trailing: _TonalCircle(
            child: Icon(
              Icons.arrow_forward_ios_rounded,
              size: 20,
              color: cs.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: _Space.md),
        SizedBox(
          height: height,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _isLoading ? 4 : _list.length,
            separatorBuilder: (_, __) => const SizedBox(width: _Space.sm),
            itemBuilder: (context, index) {
              if (_isLoading) {
                return _CharacterSkeleton(radius: widget.radius);
              }
              return CharacterCastCard(
                character: _list[index],
                origin: widget.origin,
                radius: widget.radius,
                width: _characterCardWidth,
                height: _characterImageHeight,
                characterImageWidth: _characterImageWidth,
                voiceActorImageWidth: 56,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CharacterSkeleton extends StatelessWidget {
  final double radius;

  const _CharacterSkeleton({required this.radius});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final block = cs.surfaceContainerHighest.withValues(alpha: 0.6);
    final imageRadius = (radius - _characterCardPadding)
        .clamp(8.0, 28.0)
        .toDouble();

    Widget line(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: block,
        borderRadius: BorderRadius.circular(height / 2),
      ),
    );

    return Container(
      width: _characterCardWidth,
      padding: const EdgeInsets.all(_characterCardPadding),
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Row(
        children: [
          Container(
            width: _characterImageWidth,
            height: _characterImageHeight,
            decoration: BoxDecoration(
              color: block,
              borderRadius: BorderRadius.circular(imageRadius),
            ),
          ),
          const SizedBox(width: _Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                line(84, 12),
                const SizedBox(height: _Space.sm),
                line(52, 10),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExternalLinksList extends StatelessWidget {
  final List<MediaExternalLink> links;

  const _ExternalLinksList({required this.links});

  Future<void> _open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(title: context.l10n.detailsExternalLinks),
        const SizedBox(height: _Space.md),
        Wrap(
          spacing: _Space.sm,
          runSpacing: _Space.sm,
          children: [
            for (final link in links)
              AppChip(
                label: link.site,
                icon: Icons.open_in_new_rounded,
                onTap: () => _open(link.url),
              ),
          ],
        ),
      ],
    );
  }
}

class _AiringBanner extends ConsumerWidget {
  final UnifiedMedia media;
  final VoidCallback? onEpisodesTabRequested;

  const _AiringBanner({required this.media, this.onEpisodesTabRequested});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final type = airingSubscriptionType(media.type);
    final subscription = canConfigureAiringReminders
        ? ref.watch(
            notificationSubscriptionsProvider.select(
              (items) => items['${type.name}_${media.id}'],
            ),
          )
        : null;
    final enabled = subscription?.isEnabled == true;
    final unit = type == SubscriptionType.mangaChapter ? 'Chapter' : 'Episode';
    final episode = media.nextEpisode;
    final release = media.airingAt;
    final isUpcoming = release?.isAfter(DateTime.now()) == true;
    final releaseLabel = episode == null
        ? 'Airing schedule'
        : '$unit $episode${release != null && !isUpcoming ? ' aired' : ''}';
    final target = subscription?.upcomingEpisode;
    final status = enabled
        ? switch (subscription!.mode) {
            SubscriptionMode.nextOnly => 'Next ${unit.toLowerCase()} reminder',
            SubscriptionMode.targetEpisode =>
              target == null
                  ? 'Specific release reminder'
                  : '$unit $target reminder',
            SubscriptionMode.entireSeason => 'Following every episode',
          }
        : null;

    final foreground = colors.onPrimaryContainer;
    final timing = release == null
        ? 'Release date to be announced'
        : isUpcoming
        ? 'Airs in ${formatCountdown(release)}'
        : _formatAirTimestamp(release);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 440;
            return Row(
              children: [
                CircleAvatar(
                  radius: compact ? 18 : 24,
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  child: const Icon(Icons.schedule_rounded, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        releaseLabel,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: foreground,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        timing,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: foreground,
                        ),
                      ),
                      if (!compact && release != null && isUpcoming)
                        Text(
                          _formatAirTimestamp(release),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: foreground,
                          ),
                        ),
                      if (status != null)
                        Text(
                          status,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: foreground,
                          ),
                        ),
                    ],
                  ),
                ),
                if (canConfigureAiringReminders) ...[
                  const SizedBox(width: 8),
                  AppButton(
                    label: compact
                        ? 'Reminders'
                        : enabled
                        ? 'Manage reminders'
                        : 'Reminder options',
                    icon: compact
                        ? null
                        : enabled
                        ? Icons.notifications_active_outlined
                        : Icons.notifications_outlined,
                    variant: AppButtonVariant.text,
                    foregroundColor: foreground,
                    size: AppButtonSize.small,
                    onPressed: () =>
                        NotificationSubscriptionSheet.show(context, media),
                  ),
                ] else if (release != null &&
                    !isUpcoming &&
                    onEpisodesTabRequested != null) ...[
                  const SizedBox(width: 8),
                  AppButton(
                    label: type == SubscriptionType.mangaChapter
                        ? 'Chapters'
                        : 'Episodes',
                    variant: AppButtonVariant.text,
                    foregroundColor: foreground,
                    size: AppButtonSize.small,
                    onPressed: onEpisodesTabRequested,
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _RelationsList extends ConsumerWidget {
  final List<UnifiedMedia> relations;
  final MediaType parentType;

  const _RelationsList({required this.relations, required this.parentType});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = ref.watch(uiPrefsProvider.select((s) => s.cardStyle));
    final isWide = ref.watch(
      uiPrefsProvider.select((s) => s.isMediaCardWide(style.name)),
    );
    final cardHeight = style.getLayout(isWideMode: isWide).height;

    final grouped = <String, List<UnifiedMedia>>{};
    for (final relation in relations) {
      if (relation.type != parentType) continue;
      final label = _sentenceCase(relation.relationType ?? 'Other');
      grouped.putIfAbsent(label, () => []).add(relation);
    }

    if (grouped.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(title: context.l10n.detailsRelations),
        const SizedBox(height: _Space.sm),
        for (final entry in grouped.entries) ...[
          _SubLabel(entry.key),
          const SizedBox(height: _Space.sm),
          HorizontalSection<UnifiedMedia>(
            headerPadding: EdgeInsets.zero,
            listPadding: EdgeInsets.zero,
            data: AsyncValue.data(entry.value),
            height: cardHeight,
            gap: _Space.md,
            itemBuilder: (context, relation) {
              return MediaCard(
                media: relation,
                tag: 'details-${relation.id}',
                onTap: () => context.pushReplacementDetails(
                  mediaType: relation.type,
                  media: relation,
                  tag: 'details-${relation.id}',
                ),
                style: style,
              );
            },
          ),
          if (entry.key != grouped.keys.last) const SizedBox(height: _Space.xl),
        ],
      ],
    );
  }
}

class _RecommendationsList extends ConsumerWidget {
  final List<UnifiedMedia> recommendations;

  const _RecommendationsList({required this.recommendations});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = ref.watch(uiPrefsProvider.select((s) => s.cardStyle));
    final isWide = ref.watch(
      uiPrefsProvider.select((s) => s.isMediaCardWide(style.name)),
    );
    final cardHeight = style.getLayout(isWideMode: isWide).height;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(title: context.l10n.detailsRecommendations),
        const SizedBox(height: _Space.md),
        HorizontalSection<UnifiedMedia>(
          data: AsyncValue.data(recommendations),
          height: cardHeight,
          gap: _Space.md,
          listPadding: EdgeInsets.zero,
          itemBuilder: (context, rec) {
            return MediaCard(
              media: rec,
              tag: 'details-rec-${rec.id}',
              onTap: () => context.pushReplacementDetails(
                mediaType: rec.type,
                media: rec,
                tag: 'details-rec-${rec.id}',
              ),
              style: style,
            );
          },
        ),
      ],
    );
  }
}

class Synopsis extends StatefulWidget {
  final String description;
  final double collapsedHeight;
  final bool isLoading;

  const Synopsis({
    super.key,
    required this.description,
    this.collapsedHeight = 150,
    this.isLoading = false,
  });

  @override
  State<Synopsis> createState() => _SynopsisState();
}

class _SynopsisState extends State<Synopsis> {
  bool _isExpanded = false;

  static final _lineBreak = RegExp(r'<\s*br\s*/?\s*>', caseSensitive: false);
  static final _openTag = RegExp(r'<\s*(b|i)\s*>', caseSensitive: false);
  static final _closeTag = RegExp(r'<\s*/\s*(b|i)\s*>', caseSensitive: false);
  static final _styled = RegExp(r'<(b|i)>(.*?)</\1>', dotAll: true);
  static final _otherTags = RegExp(r'<[^>]+>');

  String _plain(String value) => value.replaceAll(_otherTags, '');

  List<InlineSpan> _spans(String text) {
    final normalized = text
        .replaceAll(_lineBreak, '\n')
        .replaceAllMapped(_openTag, (m) => '<${m[1]!.toLowerCase()}>')
        .replaceAllMapped(_closeTag, (m) => '</${m[1]!.toLowerCase()}>');

    final spans = <InlineSpan>[];
    var last = 0;

    for (final match in _styled.allMatches(normalized)) {
      if (match.start > last) {
        spans.add(
          TextSpan(text: _plain(normalized.substring(last, match.start))),
        );
      }
      final isBold = match[1] == 'b';
      spans.add(
        TextSpan(
          text: _plain(match[2]!),
          style: isBold
              ? const TextStyle(fontWeight: FontWeight.w700)
              : const TextStyle(fontStyle: FontStyle.italic),
        ),
      );
      last = match.end;
    }

    if (last < normalized.length) {
      spans.add(TextSpan(text: _plain(normalized.substring(last))));
    }

    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textStyle = theme.textTheme.bodyLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      height: 1.55,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(title: context.l10n.detailsSynopsis),
        const SizedBox(height: _Space.sm),
        if (widget.isLoading)
          const _SynopsisSkeleton()
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final span = TextSpan(
                style: textStyle,
                children: _spans(widget.description),
              );
              final painter = TextPainter(
                text: span,
                textDirection: Directionality.of(context),
                textScaler: MediaQuery.textScalerOf(context),
              )..layout(maxWidth: constraints.maxWidth);
              final collapsible = painter.height > widget.collapsedHeight;
              painter.dispose();
              final collapsed = collapsible && !_isExpanded;

              Widget body = ConstrainedBox(
                constraints: collapsed
                    ? BoxConstraints(maxHeight: widget.collapsedHeight)
                    : const BoxConstraints(),
                child: Text.rich(span),
              );

              if (collapsed) {
                body = GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _isExpanded = true),
                  child: ShaderMask(
                    blendMode: BlendMode.dstOut,
                    shaderCallback: (bounds) => const LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Colors.white, Colors.transparent],
                      stops: [0.0, 0.4],
                    ).createShader(bounds),
                    child: body,
                  ),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    alignment: Alignment.topCenter,
                    child: body,
                  ),
                  if (collapsible) ...[
                    const SizedBox(height: _Space.sm),
                    AppButton(
                      label: _isExpanded ? 'Show less' : 'Read more',
                      variant: AppButtonVariant.tonal,
                      size: AppButtonSize.small,
                      trailing: AnimatedRotation(
                        turns: _isExpanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOutCubic,
                        child: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 18,
                        ),
                      ),
                      onPressed: () =>
                          setState(() => _isExpanded = !_isExpanded),
                    ),
                  ],
                ],
              );
            },
          ),
      ],
    );
  }
}

class _SynopsisSkeleton extends StatelessWidget {
  const _SynopsisSkeleton();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHigh
        .withValues(alpha: 0.5);

    Widget line(double width) => Container(
      width: width,
      height: 14,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(7),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        line(double.infinity),
        const SizedBox(height: _Space.sm),
        line(double.infinity),
        const SizedBox(height: _Space.sm),
        line(MediaQuery.sizeOf(context).width * 0.6),
      ],
    );
  }
}

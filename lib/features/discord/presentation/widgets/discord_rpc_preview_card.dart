import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/discord/models/discord_rpc_custom_settings.dart';
import 'package:shonenx/features/discord/models/discord_user.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';

enum RpcPreviewTab { idle, watching, reading }

class DiscordRpcPreviewCard extends StatefulWidget {
  final DiscordUser? user;
  final DiscordRpcCustomSettings settings;

  const DiscordRpcPreviewCard({super.key, this.user, required this.settings});

  @override
  State<DiscordRpcPreviewCard> createState() => _DiscordRpcPreviewCardState();
}

class _DiscordRpcPreviewCardState extends State<DiscordRpcPreviewCard> {
  RpcPreviewTab _activeTab = RpcPreviewTab.idle;

  static const _blurple = Color(0xFF5865F2);
  static const _cardBg = Color(0xFF1E1F22);
  static const _surfaceBg = Color(0xFF2B2D31);
  static const _green = Color(0xFF23A55A);
  static const _textMuted = Color(0xFF949BA4);
  static const _textSub = Color(0xFFDBDEE1);
  static const _appIconUrl =
      'https://raw.githubusercontent.com/roshancodespace/ShonenX/refs/heads/main/assets/images/app_icon.png';
  static const _previewCoverUrl =
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT8--VpUm_3ewaKmioaFpTjAUA4z46Qbb-4GQ&s';

  @override
  Widget build(BuildContext context) {
    final s = widget.settings;
    final isDisabled = switch (_activeTab) {
      RpcPreviewTab.idle => false,
      RpcPreviewTab.watching => !s.enablePlayerPresence,
      RpcPreviewTab.reading => !s.enableReaderPresence,
    };

    final (
      header,
      title,
      line1,
      line2,
      coverUrl,
      isIdle,
      progress,
      start,
      end,
    ) = switch (_activeTab) {
      RpcPreviewTab.idle => (
        'Playing',
        'ShonenX',
        s.idleActivity,
        s.idleDetails,
        null,
        true,
        0.0,
        '',
        '',
      ),
      RpcPreviewTab.watching => (
        'Watching',
        'One Piece',
        s.showEpisodeNumber
            ? 'Episode 7 – I Will Become King!'
            : 'I Will Become King!',
        'Viewing Episode',
        s.showMediaImage ? _previewCoverUrl : null,
        false,
        0.6,
        '12:00',
        '20:00',
      ),
      RpcPreviewTab.reading => (
        'Reading',
        'One Piece',
        s.showEpisodeNumber ? 'Chapter 236 · Page 14/20' : 'Page 14/20',
        'Reading Chapter',
        s.showMediaImage ? _previewCoverUrl : null,
        false,
        0.7,
        '12:00',
        '20:00',
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButtonGroup<RpcPreviewTab>(
          expandSegments: true,
          height: 34,
          selected: {_activeTab},
          segments: [
            ButtonSegment(
              value: RpcPreviewTab.idle,
              label: Text(context.t.discord.idle),
            ),
            ButtonSegment(
              value: RpcPreviewTab.watching,
              label: Text(context.t.tracking.statusWatching),
            ),
            ButtonSegment(
              value: RpcPreviewTab.reading,
              label: Text(context.t.tracking.statusReading),
            ),
          ],
          onSelectionChanged: (sel) {
            if (sel.isNotEmpty) setState(() => _activeTab = sel.first);
          },
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _cardBg,
            borderRadius: BorderRadius.circular(18),
          ),
          child: AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: AnimatedCrossFade(
              duration: const Duration(milliseconds: 200),
              firstCurve: Curves.easeOutCubic,
              secondCurve: Curves.easeOutCubic,
              sizeCurve: Curves.easeOutCubic,
              crossFadeState: isDisabled
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              secondChild: SizedBox(
                height: 82,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.visibility_off_outlined,
                        color: _textMuted,
                        size: 20,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${_activeTab == RpcPreviewTab.watching ? 'Player' : 'Reader'} presence is off',
                        style: const TextStyle(
                          color: _textMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              firstChild: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Text(
                        header,
                        style: const TextStyle(
                          color: _textMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.more_horiz_rounded,
                        color: _textMuted,
                        size: 16,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _ArtworkBadge(
                        imageUrl: isIdle
                            ? _appIconUrl
                            : (s.showMediaImage ? coverUrl : null),
                        showSmallBadge: !isIdle && coverUrl != null,
                        isIdle: isIdle,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              line1,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: _textSub,
                                fontSize: 12.5,
                              ),
                            ),
                            Text(
                              line2,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: _textMuted,
                                fontSize: 12,
                              ),
                            ),
                            AnimatedSize(
                              duration: const Duration(milliseconds: 180),
                              curve: Curves.easeOutCubic,
                              alignment: Alignment.topLeft,
                              child: isIdle
                                  ? const Padding(
                                      padding: EdgeInsets.only(top: 4),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.sports_esports_rounded,
                                            color: _green,
                                            size: 14,
                                          ),
                                          SizedBox(width: 5),
                                          Text(
                                            '01:58',
                                            style: TextStyle(
                                              color: _green,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              fontFeatures: [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  : s.showProgress
                                  ? Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Row(
                                        children: [
                                          Text(
                                            start,
                                            style: const TextStyle(
                                              color: _textSub,
                                              fontSize: 10.5,
                                              fontFeatures: [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: AppProgressIndicator(
                                              type: AppProgressType.linear,
                                              value: progress,
                                              height: 3.5,
                                              color: _textSub,
                                              trackColor: _surfaceBg,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            end,
                                            style: const TextStyle(
                                              color: _textSub,
                                              fontSize: 10.5,
                                              fontFeatures: [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    child: (s.showButtons && !isIdle)
                        ? Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 7),
                              decoration: BoxDecoration(
                                color: _surfaceBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                context.t.discord.viewOnShonenX,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ArtworkBadge extends StatelessWidget {
  final String? imageUrl;
  final bool showSmallBadge;
  final bool isIdle;

  const _ArtworkBadge({
    required this.imageUrl,
    required this.showSmallBadge,
    required this.isIdle,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(isIdle ? 16 : 10);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: radius,
          child: Container(
            width: 66,
            height: 66,
            color: _DiscordRpcPreviewCardState._surfaceBg,
            child: imageUrl != null
                ? SmartImage(
                    imageUrl: imageUrl!,
                    width: 66,
                    height: 66,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => const ColoredBox(
                      color: _DiscordRpcPreviewCardState._surfaceBg,
                    ),
                    errorWidget: (_, __, ___) => const Icon(
                      Icons.discord,
                      color: _DiscordRpcPreviewCardState._blurple,
                      size: 30,
                    ),
                  )
                : const Icon(
                    Icons.discord,
                    color: _DiscordRpcPreviewCardState._blurple,
                    size: 30,
                  ),
          ),
        ),
        if (showSmallBadge)
          Positioned(
            right: -4,
            bottom: -4,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: _DiscordRpcPreviewCardState._cardBg,
                shape: BoxShape.circle,
                border: Border.all(
                  color: _DiscordRpcPreviewCardState._cardBg,
                  width: 3,
                  strokeAlign: BorderSide.strokeAlignInside,
                ),
              ),
              child: ClipOval(
                child: SmartImage(
                  imageUrl: _DiscordRpcPreviewCardState._appIconUrl,
                  width: 24,
                  height: 24,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

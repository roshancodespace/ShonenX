import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/reader/providers/reader_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';
import 'package:shonenx/source_engine/models/chapter_page.dart';

class ReaderImage extends StatefulWidget {
  final String url;
  final Map<String, String>? headers;
  final Uint8List? bytes;
  final int index;
  final ReaderScaleType scaleType;
  final ReaderImageQuality imageQuality;
  final bool showLoadingProgress;
  final Color textColor;
  final BoxFit? overrideFit;
  final double? width;
  final double? height;

  const ReaderImage({
    super.key,
    required this.url,
    required this.index,
    required this.scaleType,
    required this.textColor,
    this.imageQuality = ReaderImageQuality.balanced,
    this.showLoadingProgress = true,
    this.headers,
    this.bytes,
    this.overrideFit,
    this.width,
    this.height,
  });

  static void prefetchPages(
    BuildContext context,
    List<ChapterPage> pages,
    int currentIndex,
    int preloadCount, {
    ReaderImageQuality quality = ReaderImageQuality.balanced,
  }) {
    if (pages.isEmpty || preloadCount <= 0) return;
    final start = (currentIndex + 1).clamp(0, pages.length);
    final end = (currentIndex + 1 + preloadCount).clamp(0, pages.length);
    for (int i = start; i < end; i++) {
      final page = pages[i];
      if (page.bytes != null) continue;
      final url = page.url.trim();
      if (!url.startsWith('http://') && !url.startsWith('https://')) continue;
      precacheImage(
        CachedNetworkImageProvider(
          url,
          headers: page.headers,
          maxWidth: quality.maxWidthDiskCache,
        ),
        context,
      );
    }
  }

  @override
  State<ReaderImage> createState() => _ReaderImageState();
}

class _ReaderImageState extends State<ReaderImage> {
  int _retryKey = 0;

  @override
  Widget build(BuildContext context) {
    BoxFit fit = widget.overrideFit ?? BoxFit.fitWidth;
    if (widget.overrideFit == null) {
      if (widget.scaleType == ReaderScaleType.fitHeight) {
        fit = BoxFit.fitHeight;
      } else if (widget.scaleType == ReaderScaleType.original) {
        fit = BoxFit.contain;
      }
    }

    final filterQuality = widget.imageQuality == ReaderImageQuality.high
        ? FilterQuality.medium
        : FilterQuality.low;

    if (widget.bytes != null) {
      return Image.memory(
        widget.bytes!,
        fit: fit,
        width: widget.width ?? double.infinity,
        height: widget.height,
        filterQuality: filterQuality,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) => _buildError(context),
      );
    }

    return SmartImage(
      key: ValueKey('${widget.url}_$_retryKey'),
      imageUrl: widget.url,
      httpHeaders: widget.headers,
      fit: fit,
      width: widget.width ?? double.infinity,
      height: widget.height,
      filterQuality: filterQuality,
      memCacheWidth: widget.imageQuality.memCacheWidth,
      maxWidthDiskCache: widget.imageQuality.maxWidthDiskCache,
      progressIndicatorBuilder: (context, url, progress) => SizedBox(
        height: widget.height ?? MediaQuery.of(context).size.height * 0.55,
        child: Center(
          child: widget.showLoadingProgress
              ? AppProgressIndicator(
                  type: AppProgressType.circular,
                  value: progress.progress,
                  strokeWidth: 2.2,
                )
              : const SizedBox.shrink(),
        ),
      ),
      errorWidget: (context, url, error) => _buildError(context),
    );
  }

  Widget _buildError(BuildContext context) {
    return SizedBox(
      height: widget.height ?? MediaQuery.of(context).size.height * 0.65,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.broken_image_rounded,
              color: widget.textColor.withValues(alpha: 0.4),
              size: 40,
            ),
            const SizedBox(height: 10),
            Text(
              'Failed to load page ${widget.index + 1}',
              style: TextStyle(
                color: widget.textColor.withValues(alpha: 0.6),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 14),
            AppButton(
              label: 'Retry',
              icon: Icons.refresh_rounded,
              variant: AppButtonVariant.tonal,
              size: AppButtonSize.small,
              onPressed: () => setState(() => _retryKey++),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:typed_data';

import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/reader/presentation/widgets/page_translation_overlay.dart';
import 'package:shonenx/features/reader/providers/manga_translation_provider.dart';
import 'package:shonenx/features/reader/providers/reader_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';
import 'package:shonenx/source_engine/models/chapter_page.dart';

/// Renders a single manga page image and optionally reports its resolved
/// intrinsic aspect ratio (`width / height`) to the layout engine.
class ReaderImageView extends ConsumerStatefulWidget {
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
  final void Function(double aspectRatio)? onAspectRatioResolved;
  final bool translationEnabled;
  final String translationTargetLanguage;
  final String? translationPageKey;

  const ReaderImageView({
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
    this.onAspectRatioResolved,
    this.translationEnabled = false,
    this.translationTargetLanguage = 'en',
    this.translationPageKey,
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
        ResizeImage.resizeIfNeeded(
          quality.maxWidthDiskCache,
          null,
          CachedNetworkImageProvider(
            url,
            headers: page.headers,
            maxWidth: quality.maxWidthDiskCache,
          ),
        ),
        context,
      );
    }
  }

  @override
  ConsumerState<ReaderImageView> createState() => _ReaderImageViewState();
}

class _ReaderImageViewState extends ConsumerState<ReaderImageView> {
  int _retryKey = 0;

  BoxFit _resolveFit() {
    if (widget.overrideFit != null) return widget.overrideFit!;
    switch (widget.scaleType) {
      case ReaderScaleType.fitWidth:
        return BoxFit.fitWidth;
      case ReaderScaleType.fitHeight:
        return BoxFit.fitHeight;
      case ReaderScaleType.original:
        return BoxFit.contain;
    }
  }

  @override
  Widget build(BuildContext context) {
    final base = _buildBaseImage(context);
    if (!widget.translationEnabled) return base;

    final request = MangaPageTranslationRequest(
      pageKey: widget.translationPageKey ?? widget.url,
      url: widget.url,
      headers: widget.headers,
      bytes: widget.bytes,
      targetLanguage: widget.translationTargetLanguage,
    );
    final translation = ref.watch(mangaPageTranslationProvider(request));
    final regions = translation.value?.regions ?? const [];
    final isLoading = translation.isLoading;
    final hasError = translation.hasError;

    return Stack(
      fit: StackFit.passthrough,
      alignment: Alignment.topCenter,
      children: [
        base,
        if (regions.isNotEmpty)
          Positioned.fill(
            child: IgnorePointer(
              child: PageTranslationOverlay(regions: regions),
            ),
          ),
        if (isLoading || hasError)
          Positioned(
            top: 8,
            right: 8,
            child: IgnorePointer(
              child: _TranslationStatusBadge(loading: isLoading),
            ),
          ),
      ],
    );
  }

  Widget _buildBaseImage(BuildContext context) {
    final fit = _resolveFit();
    final filterQuality = widget.imageQuality == ReaderImageQuality.high
        ? FilterQuality.medium
        : FilterQuality.low;

    if (widget.bytes != null) {
      return _AspectRatioImage(
        imageProvider: MemoryImage(widget.bytes!),
        width: widget.width ?? double.infinity,
        height: widget.height,
        fit: fit,
        filterQuality: filterQuality,
        onAspectRatioResolved: widget.onAspectRatioResolved,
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
      preserveAspectRatio: widget.onAspectRatioResolved != null,
      maxWidthDiskCache: widget.imageQuality.maxWidthDiskCache,
      imageBuilder: widget.onAspectRatioResolved == null
          ? null
          : (context, imageProvider) => _AspectRatioImage(
              imageProvider: imageProvider,
              width: widget.width ?? double.infinity,
              height: widget.height,
              fit: fit,
              filterQuality: filterQuality,
              onAspectRatioResolved: widget.onAspectRatioResolved,
              errorBuilder: (context, error, stackTrace) =>
                  _buildError(context),
            ),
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
              label: context.t.common.retry,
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

class _TranslationStatusBadge extends StatelessWidget {
  final bool loading;

  const _TranslationStatusBadge({required this.loading});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xCC000000),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (loading)
            const SizedBox(
              width: 11,
              height: 11,
              child: CircularProgressIndicator(
                strokeWidth: 1.8,
                color: Colors.white,
              ),
            )
          else
            const Icon(Icons.translate_rounded, size: 13, color: Colors.white),
          const SizedBox(width: 5),
          Text(
            loading ? t.reader.translating : t.reader.translationFailed,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _AspectRatioImage extends StatefulWidget {
  final ImageProvider imageProvider;
  final double? width;
  final double? height;
  final BoxFit fit;
  final FilterQuality filterQuality;
  final void Function(double aspectRatio)? onAspectRatioResolved;
  final ImageErrorWidgetBuilder? errorBuilder;

  const _AspectRatioImage({
    required this.imageProvider,
    this.width,
    this.height,
    required this.fit,
    required this.filterQuality,
    this.onAspectRatioResolved,
    this.errorBuilder,
  });

  @override
  State<_AspectRatioImage> createState() => _AspectRatioImageState();
}

class _AspectRatioImageState extends State<_AspectRatioImage> {
  ImageStream? _stream;
  ImageStreamListener? _listener;
  double? _reportedRatio;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(covariant _AspectRatioImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageProvider != widget.imageProvider) {
      _unresolve();
      _reportedRatio = null;
      _resolve();
    }
  }

  @override
  void dispose() {
    _unresolve();
    super.dispose();
  }

  void _resolve() {
    if (widget.onAspectRatioResolved == null) return;
    final stream = widget.imageProvider.resolve(ImageConfiguration.empty);
    _stream = stream;
    _listener = ImageStreamListener((info, _) {
      final w = info.image.width;
      final h = info.image.height;
      if (w > 0 && h > 0) {
        final ratio = w / h;
        if (_reportedRatio == null ||
            (ratio - _reportedRatio!).abs() / _reportedRatio! >= 0.002) {
          _reportedRatio = ratio;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              widget.onAspectRatioResolved?.call(ratio);
            }
          });
        }
      }
    }, onError: (_, _) {});
    stream.addListener(_listener!);
  }

  void _unresolve() {
    if (_stream != null && _listener != null) {
      _stream!.removeListener(_listener!);
    }
    _stream = null;
    _listener = null;
  }

  @override
  Widget build(BuildContext context) {
    return Image(
      image: widget.imageProvider,
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      filterQuality: widget.filterQuality,
      gaplessPlayback: true,
      errorBuilder: widget.errorBuilder,
    );
  }
}

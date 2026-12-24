import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/utils/image_headers.dart';
import 'package:shonenx/core/network/session_manager.dart';
import 'package:shonenx/core/network/network_config.dart';

class SmartImage extends StatelessWidget {
  final String? imageUrl;
  final Object? heroTag;
  final BoxFit fit;
  final Alignment alignment;
  final int? memCacheWidth;
  final int? memCacheHeight;
  final bool preserveAspectRatio;
  final int maxWidthDiskCache;
  final PlaceholderWidgetBuilder? placeholder;
  final LoadingErrorWidgetBuilder? errorWidget;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final bool fadeFromBottom;
  final bool fadeFromLeft;
  final List<double>? fadeStops;
  final ShaderCallback? shaderCallback;
  final BlendMode blendMode;
  final ImageFilter? imageFilter;
  final ColorFilter? colorFilter;
  final Duration? fadeInDuration;
  final Duration? fadeOutDuration;
  final Duration? placeholderFadeInDuration;
  final Map<String, String>? httpHeaders;
  final FilterQuality filterQuality;
  final Widget Function(BuildContext, ImageProvider)? imageBuilder;
  final ProgressIndicatorBuilder? progressIndicatorBuilder;
  final Color? color;
  final BlendMode? colorBlendMode;

  const SmartImage({
    super.key,
    required this.imageUrl,
    this.heroTag,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.memCacheWidth,
    this.memCacheHeight,
    this.preserveAspectRatio = false,
    this.maxWidthDiskCache = 800,
    this.placeholder,
    this.errorWidget,
    this.width,
    this.height,
    this.borderRadius,
    this.fadeFromBottom = false,
    this.fadeFromLeft = false,
    this.fadeStops,
    this.shaderCallback,
    this.blendMode = BlendMode.dstIn,
    this.imageFilter,
    this.colorFilter,
    this.fadeInDuration = const Duration(milliseconds: 220),
    this.fadeOutDuration = const Duration(milliseconds: 1000),
    this.placeholderFadeInDuration = const Duration(milliseconds: 120),
    this.httpHeaders,
    this.filterQuality = FilterQuality.low,
    this.imageBuilder,
    this.progressIndicatorBuilder,
    this.color,
    this.colorBlendMode,
  });

  @override
  Widget build(BuildContext context) {
    final tag = heroTag;
    final url = imageUrl?.trim();
    final image = _buildImage(context);
    if (tag == null || url == null || url.isEmpty) return image;
    return Hero(tag: (tag, url), child: image);
  }

  Widget _buildImage(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isHero = heroTag != null;
    // Both routes and the flight must resolve the same decoded cache entry.
    final cacheWidth = isHero
        ? (170 * MediaQuery.devicePixelRatioOf(context)).round().clamp(1, 1024)
        : memCacheWidth;
    final cacheHeight = isHero ? null : memCacheHeight;
    final safeWidth = width != null && width!.isFinite && width! > 0
        ? width
        : null;
    final safeHeight = height != null && height!.isFinite && height! > 0
        ? height
        : null;

    final fallback = errorWidget != null
        ? errorWidget!(
            context,
            imageUrl ?? '',
            Exception('SmartImage fallback'),
          )
        : Container(
            width: safeWidth,
            height: safeHeight,
            color: cs.surfaceContainerHighest,
            alignment: Alignment.center,
            child: Icon(
              Icons.image_not_supported_rounded,
              color: cs.onSurfaceVariant,
              size: 28,
            ),
          );

    if (imageUrl == null || imageUrl!.trim().isEmpty) {
      return _applyEffects(fallback);
    }

    final raw = imageUrl!.trim();

    if (raw.startsWith('/') ||
        raw.startsWith('file://') ||
        RegExp(r'^[a-zA-Z]:[\\/]').hasMatch(raw)) {
      final filePath = raw.startsWith('file://')
          ? Uri.parse(raw).toFilePath()
          : raw;
      final dpr = MediaQuery.devicePixelRatioOf(context);
      final resolvedCacheW =
          cacheWidth ?? (safeWidth != null ? (safeWidth * dpr).round() : null);
      final resolvedCacheH = preserveAspectRatio || isHero
          ? null
          : cacheHeight ??
                (safeHeight != null ? (safeHeight * dpr).round() : null);
      final img = Image.file(
        File(filePath),
        width: safeWidth,
        height: safeHeight,
        cacheWidth: resolvedCacheW,
        cacheHeight: resolvedCacheH,
        fit: fit,
        alignment: alignment,
        gaplessPlayback: true,
        filterQuality: filterQuality,
        color: color,
        colorBlendMode: colorBlendMode,
        errorBuilder: (_, __, ___) => fallback,
      );
      if (imageBuilder != null) {
        return _applyEffects(imageBuilder!(context, img.image));
      }
      return _applyEffects(img);
    }

    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      final cleanUrl = raw.split('#').first;
      final encodedHeaders = decodeUrlHeaders(raw);

      // Fetch global cookies and user-agent dynamically
      final sessionManager = SessionManager();
      final cookies = sessionManager.getCookiesSync(cleanUrl);
      final userAgent =
          sessionManager.getUserAgentSync(cleanUrl) ??
          NetworkConfig.globalUserAgent;

      final Map<String, String> finalHeaders;
      if (cookies.isEmpty &&
          httpHeaders == null &&
          encodedHeaders.isEmpty &&
          NetworkConfig.globalHeaders['User-Agent'] == userAgent) {
        finalHeaders = NetworkConfig.globalHeaders;
      } else {
        finalHeaders = {
          'User-Agent': userAgent,
          if (cookies.isNotEmpty) 'Cookie': cookies,
          ...NetworkConfig.globalHeaders,
          ...?httpHeaders,
          ...encodedHeaders,
        };
      }

      return _applyEffects(
        CachedNetworkImage(
          imageUrl: cleanUrl,
          httpHeaders: finalHeaders,
          width: safeWidth,
          height: safeHeight,
          fit: fit,
          alignment: alignment,
          memCacheWidth: cacheWidth,
          memCacheHeight: cacheHeight,
          maxWidthDiskCache: maxWidthDiskCache,
          fadeInDuration: isHero
              ? Duration.zero
              : fadeInDuration ?? const Duration(milliseconds: 220),
          fadeOutDuration: isHero ? Duration.zero : fadeOutDuration,
          placeholderFadeInDuration: isHero
              ? Duration.zero
              : placeholderFadeInDuration,
          filterQuality: filterQuality,
          imageBuilder: imageBuilder,
          progressIndicatorBuilder: progressIndicatorBuilder,
          color: color,
          colorBlendMode: colorBlendMode,
          placeholder: progressIndicatorBuilder != null
              ? null
              : (placeholder ??
                    (_, _) => Container(
                      width: safeWidth,
                      height: safeHeight,
                      color: cs.surfaceContainerHighest.withValues(alpha: 0.35),
                    )),
          errorWidget: errorWidget ?? (_, __, ___) => fallback,
        ),
      );
    }

    return _InlineImageBytes(
      source: raw,
      builder: (bytes) {
        if (bytes == null) return _applyEffects(fallback);
        final dpr = MediaQuery.devicePixelRatioOf(context);
        final img = Image.memory(
          bytes,
          width: safeWidth,
          height: safeHeight,
          cacheWidth:
              cacheWidth ??
              (safeWidth != null
                  ? (safeWidth * dpr).round().clamp(1, 4096).toInt()
                  : null),
          cacheHeight: preserveAspectRatio || isHero
              ? null
              : cacheHeight ??
                    (safeHeight != null
                        ? (safeHeight * dpr).round().clamp(1, 4096).toInt()
                        : null),
          fit: fit,
          alignment: alignment,
          gaplessPlayback: true,
          filterQuality: filterQuality,
          color: color,
          colorBlendMode: colorBlendMode,
          errorBuilder: (_, __, ___) => fallback,
        );

        if (imageBuilder != null) {
          return _applyEffects(imageBuilder!(context, img.image));
        }

        return _applyEffects(img);
      },
    );
  }

  Widget _applyEffects(Widget child) {
    Widget result = child;

    if (imageFilter != null) {
      result = ImageFiltered(imageFilter: imageFilter!, child: result);
    }

    if (colorFilter != null) {
      result = ColorFiltered(colorFilter: colorFilter!, child: result);
    }

    if (shaderCallback != null) {
      result = ShaderMask(
        shaderCallback: shaderCallback!,
        blendMode: blendMode,
        child: result,
      );
    }

    if (fadeFromBottom) {
      result = ShaderMask(
        shaderCallback: (Rect bounds) {
          return LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: fadeStops ?? const [0.0, 0.15, 0.42, 0.70, 0.85, 1.0],
            colors: const [
              Colors.white,
              Colors.white,
              Color(0x99FFFFFF),
              Color(0x22FFFFFF),
              Colors.transparent,
              Colors.transparent,
            ],
          ).createShader(bounds);
        },
        blendMode: BlendMode.dstIn,
        child: result,
      );
    }

    if (fadeFromLeft) {
      result = ShaderMask(
        shaderCallback: (Rect bounds) {
          return const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            stops: [0.0, 0.15, 0.45, 1.0],
            colors: [
              Colors.transparent,
              Color(0x33FFFFFF),
              Color(0xDDFFFFFF),
              Colors.white,
            ],
          ).createShader(bounds);
        },
        blendMode: BlendMode.dstIn,
        child: result,
      );
    }

    if (borderRadius != null) {
      result = ClipRRect(borderRadius: borderRadius!, child: result);
    }

    return result;
  }
}

// Keep Uint8List identity stable so MemoryImage reuses its cache entry.
class _InlineImageBytes extends StatefulWidget {
  const _InlineImageBytes({required this.source, required this.builder});

  final String source;
  final Widget Function(Uint8List?) builder;

  @override
  State<_InlineImageBytes> createState() => _InlineImageBytesState();
}

class _InlineImageBytesState extends State<_InlineImageBytes> {
  late Uint8List? _bytes = _decode();

  Uint8List? _decode() {
    final source = widget.source;
    try {
      return base64Decode(source.substring(source.lastIndexOf(',') + 1).trim());
    } on FormatException {
      return null;
    }
  }

  @override
  void didUpdateWidget(_InlineImageBytes oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.source != widget.source) _bytes = _decode();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_bytes);
}

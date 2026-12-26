import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/network/network_config.dart';
import 'package:shonenx/core/network/session_manager.dart';
import 'package:shonenx/core/utils/image_headers.dart';

/// Displays an image that is blurred **once** offscreen and cached in Flutter's
/// [ImageCache] so scrolling and rebuilds never run a live GPU blur pass.
class CachedBlurredImage extends StatelessWidget {
  const CachedBlurredImage({
    super.key,
    required this.imageUrl,
    this.sigma = 24.0,
    this.cacheWidth = 96,
    this.referenceWidth,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.width,
    this.height,
    this.maxWidthDiskCache = 800,
    this.httpHeaders,
    this.fadeInDuration = const Duration(milliseconds: 220),
    this.fallback,
  });

  final String? imageUrl;

  /// Logical blur sigma, matching what you would pass to `ImageFilter.blur`.
  final double sigma;

  /// Target pixel width of the cached blurred texture.
  ///
  /// Smaller values are faster to blur and use less GPU memory while looking
  /// virtually identical for heavy frost blurs.
  final int cacheWidth;

  /// Optional logical width that [sigma] was authored for. When provided,
  /// the offscreen blur sigma is scaled by `cacheWidth / referenceWidth` so
  /// the perceived softness stays consistent regardless of [cacheWidth].
  final double? referenceWidth;

  final BoxFit fit;
  final Alignment alignment;
  final double? width;
  final double? height;
  final int maxWidthDiskCache;
  final Map<String, String>? httpHeaders;
  final Duration fadeInDuration;
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final raw = imageUrl?.trim();
    if (raw == null || raw.isEmpty) {
      return fallback ?? const SizedBox.shrink();
    }

    final safeWidth = (width != null && width!.isFinite && width! > 0)
        ? width
        : null;
    final safeHeight = (height != null && height!.isFinite && height! > 0)
        ? height
        : null;

    if (sigma <= 0.01) {
      final baseProvider = _resolveProvider(
        raw,
        httpHeaders: httpHeaders,
        maxWidthDiskCache: maxWidthDiskCache,
      );
      if (baseProvider == null) return fallback ?? const SizedBox.shrink();
      return Image(
        image: ResizeImage.resizeIfNeeded(
          cacheWidth > 0 ? cacheWidth : null,
          null,
          baseProvider,
        ),
        width: safeWidth,
        height: safeHeight,
        fit: fit,
        alignment: alignment,
        gaplessPlayback: true,
        filterQuality: FilterQuality.low,
        errorBuilder: (_, _, _) => fallback ?? const SizedBox.shrink(),
      );
    }

    final baseProvider = _resolveProvider(
      raw,
      httpHeaders: httpHeaders,
      maxWidthDiskCache: maxWidthDiskCache,
    );
    if (baseProvider == null) {
      return fallback ?? const SizedBox.shrink();
    }

    final provider = BlurredImageProvider(
      source: ResizeImage.resizeIfNeeded(cacheWidth, null, baseProvider),
      cacheKey: raw,
      sigma: sigma,
      cacheWidth: cacheWidth,
      referenceWidth: referenceWidth ?? safeWidth,
    );

    return Image(
      image: provider,
      width: safeWidth,
      height: safeHeight,
      fit: fit,
      alignment: alignment,
      gaplessPlayback: true,
      filterQuality: FilterQuality.low,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || fadeInDuration == Duration.zero) {
          return child;
        }
        return AnimatedOpacity(
          opacity: frame == null ? 0.0 : 1.0,
          duration: fadeInDuration,
          curve: Curves.easeOut,
          child: child,
        );
      },
      errorBuilder: (_, _, _) => fallback ?? const SizedBox.shrink(),
    );
  }

  static ImageProvider<Object>? _resolveProvider(
    String raw, {
    Map<String, String>? httpHeaders,
    int maxWidthDiskCache = 800,
  }) {
    if (raw.startsWith('/') ||
        raw.startsWith('file://') ||
        RegExp(r'^[a-zA-Z]:[\\/]').hasMatch(raw)) {
      final filePath = raw.startsWith('file://')
          ? Uri.parse(raw).toFilePath()
          : raw;
      return FileImage(File(filePath));
    }

    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      final cleanUrl = raw.split('#').first;
      final encodedHeaders = decodeUrlHeaders(raw);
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

      return CachedNetworkImageProvider(
        cleanUrl,
        headers: finalHeaders,
        maxWidth: maxWidthDiskCache,
      );
    }

    try {
      final bytes = base64Decode(
        raw.substring(raw.lastIndexOf(',') + 1).trim(),
      );
      return MemoryImage(bytes);
    } on FormatException {
      return null;
    }
  }
}

/// An [ImageProvider] that resolves [source], blurs its first frame once
/// offscreen onto a compact [ui.Image], and lets Flutter's [ImageCache] manage
/// caching and eviction.
@immutable
class BlurredImageProvider extends ImageProvider<BlurredImageProvider> {
  const BlurredImageProvider({
    required this.source,
    required this.cacheKey,
    required this.sigma,
    this.cacheWidth = 96,
    this.referenceWidth,
  });

  final ImageProvider<Object> source;
  final String cacheKey;
  final double sigma;
  final int cacheWidth;
  final double? referenceWidth;

  int get _sigmaBucket => (sigma * 2).round();
  int get _refWidthBucket =>
      referenceWidth != null && referenceWidth!.isFinite && referenceWidth! > 0
      ? (referenceWidth! / 16).round()
      : 0;

  @override
  Future<BlurredImageProvider> obtainKey(ImageConfiguration configuration) {
    return SynchronousFuture<BlurredImageProvider>(this);
  }

  @override
  ImageStreamCompleter loadImage(
    BlurredImageProvider key,
    ImageDecoderCallback decode,
  ) {
    return _BlurredImageStreamCompleter(key);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BlurredImageProvider &&
        other.cacheKey == cacheKey &&
        other._sigmaBucket == _sigmaBucket &&
        other.cacheWidth == cacheWidth &&
        other._refWidthBucket == _refWidthBucket;
  }

  @override
  int get hashCode =>
      Object.hash(cacheKey, _sigmaBucket, cacheWidth, _refWidthBucket);
}

class _BlurredImageStreamCompleter extends ImageStreamCompleter {
  _BlurredImageStreamCompleter(BlurredImageProvider key) {
    final stream = key.source.resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;

    listener = ImageStreamListener(
      (ImageInfo info, bool synchronousCall) {
        stream.removeListener(listener);
        _renderBlurred(info, key);
      },
      onError: (Object error, StackTrace? stackTrace) {
        stream.removeListener(listener);
        reportError(
          context: ErrorDescription('resolving source image for blur'),
          exception: error,
          stack: stackTrace,
        );
      },
    );

    stream.addListener(listener);
    _sourceStream = stream;
    _sourceListener = listener;
  }

  ImageStream? _sourceStream;
  ImageStreamListener? _sourceListener;
  bool _disposed = false;

  Future<void> _renderBlurred(ImageInfo info, BlurredImageProvider key) async {
    final src = info.image;
    try {
      final srcW = src.width.toDouble();
      final srcH = src.height.toDouble();
      if (srcW <= 0 || srcH <= 0) {
        reportError(
          context: ErrorDescription('blurring image with zero dimensions'),
          exception: StateError('Source image has empty dimensions'),
        );
        return;
      }

      final targetW = key.cacheWidth.clamp(16, 512);
      final outW = srcW > targetW ? targetW : src.width;
      final outH = (outW * (srcH / srcW)).round().clamp(1, 512);

      // Scale sigma to match the downsampled canvas so the perceived frost
      // matches the original live blur authored against referenceWidth.
      final refW =
          (key.referenceWidth != null &&
              key.referenceWidth!.isFinite &&
              key.referenceWidth! > 0)
          ? key.referenceWidth!
          : srcW;
      final scaledSigma = (key.sigma * (outW / refW)).clamp(0.5, 48.0);

      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      final dstRect = ui.Rect.fromLTWH(0, 0, outW.toDouble(), outH.toDouble());
      final srcRect = ui.Rect.fromLTWH(0, 0, srcW, srcH);

      final paint = ui.Paint()
        ..filterQuality = ui.FilterQuality.medium
        ..imageFilter = ui.ImageFilter.blur(
          sigmaX: scaledSigma,
          sigmaY: scaledSigma,
          tileMode: ui.TileMode.clamp,
        );

      canvas.drawImageRect(src, srcRect, dstRect, paint);

      final picture = recorder.endRecording();
      final blurred = await picture.toImage(outW, outH);
      picture.dispose();

      if (_disposed) {
        blurred.dispose();
        return;
      }

      setImage(ImageInfo(image: blurred, scale: 1.0));
    } catch (e, st) {
      if (!_disposed) {
        reportError(
          context: ErrorDescription('rendering cached blurred image'),
          exception: e,
          stack: st,
        );
      }
    } finally {
      info.dispose();
    }
  }

  @override
  void onDisposed() {
    _disposed = true;
    final stream = _sourceStream;
    final listener = _sourceListener;
    if (stream != null && listener != null) {
      stream.removeListener(listener);
    }
    _sourceStream = null;
    _sourceListener = null;
    super.onDisposed();
  }
}

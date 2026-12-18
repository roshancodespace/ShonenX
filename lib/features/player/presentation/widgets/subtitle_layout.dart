import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:shonenx/features/player/utils/subtitle_cue.dart';

class SubtitleLayout extends MultiChildLayoutDelegate {
  final List<SubtitleCue> cues;
  final List<TextDirection> directions;
  final BoxFit fit;
  final Size videoSize;
  final double lineHeight;
  final double edgePadding;
  final double sidePadding;

  SubtitleLayout({
    required this.cues,
    required this.directions,
    required this.fit,
    required this.videoSize,
    required this.lineHeight,
    required this.edgePadding,
    required this.sidePadding,
  });

  @override
  void performLayout(Size size) {
    final viewport = Offset.zero & size;
    final video = videoSize.isEmpty
        ? viewport
        : Alignment.center.inscribe(
            applyBoxFit(fit, videoSize, size).destination,
            viewport,
          );
    final occupied = <Rect>[];
    final regions = <VttRegion, double>{};
    final deferred = <int>[];

    for (var i = 0; i < cues.length; i++) {
      final cue = cues[i];
      final vtt = cue.vtt;
      if (cue.position != null ||
          vtt?.linePercent != null ||
          (vtt?.lineNumber ?? -1) >= 0 ||
          (vtt == null && cue.alignment.y < 1)) {
        _place(i, video, occupied, regions);
      } else {
        deferred.add(i);
      }
    }
    for (final i in deferred.reversed) {
      _place(i, video, occupied, regions);
    }
  }

  void _place(
    int index,
    Rect video,
    List<Rect> occupied,
    Map<VttRegion, double> regions,
  ) {
    final cue = cues[index];
    final vtt = cue.vtt;
    if (vtt == null) {
      final horizontal = math.min(sidePadding, video.width / 4);
      final vertical = math.min(edgePadding, video.height / 4);
      final bounds = cue.position == null
          ? Rect.fromLTRB(
              video.left + horizontal,
              video.top + vertical,
              video.right - horizontal,
              video.bottom - vertical,
            )
          : video;
      final size = layoutChild(index, BoxConstraints.loose(bounds.size));
      final point = cue.position;
      final origin = point == null
          ? cue.alignment.inscribe(size, bounds).topLeft
          : Offset(
              video.left +
                  video.width * point.dx -
                  size.width * (cue.alignment.x + 1) / 2,
              video.top +
                  video.height * point.dy -
                  size.height * (cue.alignment.y + 1) / 2,
            );
      final rect = origin & size;
      final placed = point == null
          ? _avoid(
              rect,
              bounds,
              occupied,
              vertical: false,
              forward: cue.alignment.y < 0,
            )
          : rect;
      occupied.add(placed);
      positionChild(index, placed.topLeft);
      return;
    }

    final region = vtt.region;
    var bounds = video;
    if (region != null) {
      final width = video.width * region.width;
      final height = math.min(video.height, region.lines * lineHeight);
      bounds = Rect.fromLTWH(
        video.left +
            video.width * region.viewportAnchor.dx -
            width * region.regionAnchor.dx,
        video.top +
            video.height * region.viewportAnchor.dy -
            height * region.regionAnchor.dy,
        width,
        height,
      ).intersect(video);
    }
    final vertical = vtt.vertical != VttVertical.horizontal;
    final reverse = vtt.vertical == VttVertical.rightToLeft;
    final inlineExtent = math.max(0.0, vertical ? bounds.height : bounds.width);
    final blockExtent = math.max(0.0, vertical ? bounds.width : bounds.height);
    final rtl = directions[index] == TextDirection.rtl;
    final defaultAnchor = switch (vtt.align) {
      TextAlign.left => 0.0,
      TextAlign.right => 1.0,
      TextAlign.start => rtl ? 1.0 : 0.0,
      TextAlign.end => rtl ? 0.0 : 1.0,
      _ => 0.5,
    };
    final inlinePosition = vtt.position ?? defaultAnchor;
    final anchor = vtt.positionAnchor ?? defaultAnchor;
    final maxSize = switch (anchor) {
      0 => 1 - inlinePosition,
      1 => inlinePosition,
      _ => 2 * math.min(inlinePosition, 1 - inlinePosition),
    };
    final inlineSize = inlineExtent * math.min(vtt.size, maxSize);
    final inlineOffset = inlineExtent * inlinePosition - inlineSize * anchor;
    final regionSpace = region == null
        ? blockExtent
        : regions[region] ?? blockExtent;

    final size = layoutChild(
      index,
      vertical
          ? BoxConstraints(
              minHeight: inlineSize,
              maxHeight: inlineSize,
              maxWidth: blockExtent,
            )
          : BoxConstraints(
              minWidth: inlineSize,
              maxWidth: inlineSize,
              maxHeight: regionSpace,
            ),
    );
    final blockSize = vertical ? size.width : size.height;
    final line = vtt.lineNumber ?? -1;
    final linePercent = vtt.linePercent;
    final inset =
        vtt.lineNumber == null && linePercent == null && region == null
        ? math.min(edgePadding, blockExtent / 4)
        : 0.0;
    final offset = region != null
        ? regionSpace - blockSize
        : linePercent != null
        ? blockExtent * linePercent - blockSize * vtt.lineAnchor
        : line >= 0
        ? line * lineHeight
        : blockExtent + (line + 1) * lineHeight - blockSize - inset;
    final blockOffset = offset.clamp(
      0.0,
      math.max(0.0, blockExtent - blockSize),
    );
    if (region != null) regions[region] = offset;
    final rect =
        Offset(
          bounds.left +
              (vertical
                  ? (reverse
                        ? blockExtent - blockSize - blockOffset
                        : blockOffset)
                  : inlineOffset),
          bounds.top + (vertical ? inlineOffset : blockOffset),
        ) &
        size;
    final placed = linePercent != null || region != null
        ? rect
        : _avoid(
            rect,
            bounds,
            occupied,
            vertical: vertical,
            forward: (line >= 0) != reverse,
          );
    occupied.add(placed);
    positionChild(index, placed.topLeft);
  }

  Rect _avoid(
    Rect rect,
    Rect bounds,
    List<Rect> occupied, {
    required bool vertical,
    required bool forward,
  }) {
    Rect? move(bool positive) {
      var candidate = rect;
      while (true) {
        Rect? collision;
        for (final other in occupied) {
          if (candidate.overlaps(other)) {
            collision = other;
            break;
          }
        }
        if (collision == null) return candidate;
        final delta = vertical
            ? (positive
                  ? collision.right - candidate.left
                  : collision.left - candidate.right)
            : (positive
                  ? collision.bottom - candidate.top
                  : collision.top - candidate.bottom);
        // The small gap also keeps edge rounding from repeating a collision.
        final step = delta + (positive ? 1 : -1);
        candidate = candidate.shift(
          vertical ? Offset(step, 0) : Offset(0, step),
        );
        if (candidate.top < bounds.top ||
            candidate.bottom > bounds.bottom ||
            candidate.left < bounds.left ||
            candidate.right > bounds.right) {
          return null;
        }
      }
    }

    return move(forward) ?? move(!forward) ?? rect;
  }

  @override
  bool shouldRelayout(SubtitleLayout oldDelegate) =>
      cues != oldDelegate.cues ||
      fit != oldDelegate.fit ||
      videoSize != oldDelegate.videoSize ||
      lineHeight != oldDelegate.lineHeight ||
      edgePadding != oldDelegate.edgePadding ||
      sidePadding != oldDelegate.sidePadding;
}

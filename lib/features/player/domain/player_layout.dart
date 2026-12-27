import 'dart:convert';

enum PlayerControl {
  previous('Previous episode'),
  playPause('Play / pause'),
  next('Next episode'),
  lock('Lock'),
  torrent('Torrent status'),
  subtitles('Subtitles'),
  audio('Audio tracks'),
  episodes('Episodes'),
  server('Server'),
  streams('Streams'),
  orientation('Orientation'),
  fullscreen('Fullscreen'),
  back('Back'), title('Title'), quality('Quality'), comments('Comments'),
  fit('Aspect ratio'), screenshot('Screenshot'), pip('Picture-in-picture'),
  settings('Settings'), rewind('Rewind 10s'), forward('Forward 10s'),
  time('Time'), subDub('Sub / Dub'), skip('Skip actions');

  const PlayerControl(this.label);
  final String label;
}

enum PlayerRegion {
  topStart('Top left'), topEnd('Top right'), center('Center'),
  aboveStart('Above timeline · left'), aboveEnd('Above timeline · right'),
  bottomStart('Bottom left'), bottomEnd('Bottom right');

  const PlayerRegion(this.label);
  final String label;
}

enum PlayerControlShape { flat, circle, rounded, outline }
enum PlayerGroupStyle { separate, pill, outline }

class PlayerContainer {
  final List<PlayerControl> items;
  final PlayerGroupStyle style;

  const PlayerContainer({
    required this.items,
    this.style = PlayerGroupStyle.separate,
  });

  PlayerContainer copyWith({
    List<PlayerControl>? items,
    PlayerGroupStyle? style,
  }) => PlayerContainer(
    items: items ?? this.items,
    style: style ?? this.style,
  );

  Map<String, dynamic> toJson() => {
    'items': items.map((c) => c.name).toList(),
    'style': style.name,
  };

  factory PlayerContainer.fromJson(
    Map<String, dynamic> json,
    Set<PlayerControl> seen,
  ) {
    final rawItems = json['items'];
    final list = <PlayerControl>[];
    if (rawItems is List) {
      for (final name in rawItems) {
        for (final c in PlayerControl.values) {
          if (c.name == name && seen.add(c)) list.add(c);
        }
      }
    }
    final style = PlayerGroupStyle.values.firstWhere(
      (s) => s.name == json['style'],
      orElse: () => PlayerGroupStyle.separate,
    );
    return PlayerContainer(items: list, style: style);
  }
}

class PlayerControlStyle {
  final double size;
  final PlayerControlShape shape;
  final bool label;
  final int? color;

  const PlayerControlStyle({
    this.size = 24,
    this.shape = PlayerControlShape.flat,
    this.label = false,
    this.color,
  });

  PlayerControlStyle copyWith({
    double? size, PlayerControlShape? shape, bool? label, int? color,
  }) => PlayerControlStyle(size: size ?? this.size, shape: shape ?? this.shape,
      label: label ?? this.label, color: color ?? this.color);

  Map<String, dynamic> toJson() => {
    'size': size, 'shape': shape.name, 'label': label,
    if (color != null) 'color': color,
  };

  factory PlayerControlStyle.fromJson(Map<String, dynamic> json) {
    final size = json['size'];
    final color = json['color'];
    return PlayerControlStyle(
      size: size is num && size.isFinite ? size.toDouble().clamp(16, 48) : 24,
      shape: PlayerControlShape.values.firstWhere(
        (s) => s.name == json['shape'], orElse: () => PlayerControlShape.flat),
      label: json['label'] == true,
      color: color is int && color >= 0xff000000 && color <= 0xffffffff ? color : null,
    );
  }
}

class PlayerLayout {
  static const centerControls = [
    PlayerControl.previous,
    PlayerControl.playPause,
    PlayerControl.next,
  ];
  static const leftControls = [
    PlayerControl.lock,
    PlayerControl.torrent,
    PlayerControl.subtitles,
    PlayerControl.audio,
    PlayerControl.episodes,
  ];
  static const rightControls = [
    PlayerControl.server,
    PlayerControl.streams,
    PlayerControl.orientation,
    PlayerControl.fullscreen,
  ];

  static const original = PlayerLayout();
  static const cinema = PlayerLayout(
    name: 'Cinema', seekHeight: 3, accent: 0xffe6b9ff,
    regions: {
      PlayerRegion.topStart: [PlayerControl.back],
      PlayerRegion.topEnd: [PlayerControl.comments, PlayerControl.screenshot, PlayerControl.fit, PlayerControl.torrent, PlayerControl.pip, PlayerControl.lock, PlayerControl.settings],
      PlayerRegion.center: [PlayerControl.rewind, PlayerControl.playPause, PlayerControl.forward],
      PlayerRegion.aboveStart: [PlayerControl.title],
      PlayerRegion.aboveEnd: [PlayerControl.skip, PlayerControl.time],
      PlayerRegion.bottomStart: [PlayerControl.previous, PlayerControl.next, PlayerControl.episodes],
      PlayerRegion.bottomEnd: [PlayerControl.server, PlayerControl.streams, PlayerControl.quality, PlayerControl.subDub, PlayerControl.audio, PlayerControl.subtitles, PlayerControl.orientation, PlayerControl.fullscreen],
    },
    styles: {
      PlayerControl.playPause: PlayerControlStyle(size: 48),
      PlayerControl.rewind: PlayerControlStyle(size: 34),
      PlayerControl.forward: PlayerControlStyle(size: 34),
      PlayerControl.episodes: PlayerControlStyle(label: true),
      PlayerControl.audio: PlayerControlStyle(label: true),
      PlayerControl.subtitles: PlayerControlStyle(label: true),
    },
  );
  static const anime = PlayerLayout(
    name: 'Anime', seekHeight: 7, accent: 0xffffc477, expressiveTimeline: true,
    regions: {
      PlayerRegion.topStart: [PlayerControl.back, PlayerControl.title],
      PlayerRegion.topEnd: [PlayerControl.comments, PlayerControl.screenshot, PlayerControl.fit, PlayerControl.pip, PlayerControl.quality, PlayerControl.settings],
      PlayerRegion.center: [PlayerControl.previous, PlayerControl.rewind, PlayerControl.playPause, PlayerControl.forward, PlayerControl.next],
      PlayerRegion.aboveStart: [PlayerControl.episodes, PlayerControl.subDub, PlayerControl.audio, PlayerControl.subtitles],
      PlayerRegion.aboveEnd: [PlayerControl.skip],
      PlayerRegion.bottomStart: [PlayerControl.time, PlayerControl.lock, PlayerControl.torrent],
      PlayerRegion.bottomEnd: [PlayerControl.server, PlayerControl.streams, PlayerControl.orientation, PlayerControl.fullscreen],
    },
    styles: {
      PlayerControl.playPause: PlayerControlStyle(size: 42, shape: PlayerControlShape.circle),
      PlayerControl.rewind: PlayerControlStyle(shape: PlayerControlShape.circle),
      PlayerControl.forward: PlayerControlStyle(shape: PlayerControlShape.circle),
      PlayerControl.episodes: PlayerControlStyle(label: true),
    },
    groups: {PlayerRegion.aboveStart: PlayerGroupStyle.pill,
      PlayerRegion.bottomEnd: PlayerGroupStyle.outline},
  );
  static const studio = PlayerLayout(
    name: 'Studio', seekHeight: 4, accent: 0xff79dfd1,
    regions: {
      PlayerRegion.topStart: [PlayerControl.back, PlayerControl.title],
      PlayerRegion.topEnd: [PlayerControl.lock, PlayerControl.pip, PlayerControl.comments, PlayerControl.screenshot],
      PlayerRegion.aboveStart: [PlayerControl.episodes, PlayerControl.subDub, PlayerControl.torrent],
      PlayerRegion.aboveEnd: [PlayerControl.skip, PlayerControl.server, PlayerControl.streams],
      PlayerRegion.bottomStart: [PlayerControl.playPause, PlayerControl.previous, PlayerControl.next, PlayerControl.rewind, PlayerControl.forward, PlayerControl.time],
      PlayerRegion.bottomEnd: [PlayerControl.fit, PlayerControl.quality, PlayerControl.audio, PlayerControl.subtitles, PlayerControl.settings, PlayerControl.orientation, PlayerControl.fullscreen],
    },
    styles: {PlayerControl.playPause: PlayerControlStyle(size: 32)},
    groups: {PlayerRegion.bottomEnd: PlayerGroupStyle.pill},
  );
  static const compact = PlayerLayout(name: 'Compact',
    center: [PlayerControl.playPause], centerScale: 0.75,
    seekHeight: 4, overlayStrength: 0.7, showTitle: false);
  static const presets = [original, cinema, anime, studio, compact];

  static const requiredControls = {
    PlayerControl.back, PlayerControl.settings, PlayerControl.playPause,
    PlayerControl.lock, PlayerControl.orientation, PlayerControl.fullscreen,
  };
  final Map<PlayerRegion, List<PlayerControl>>? regions;
  final Map<PlayerRegion, List<PlayerContainer>>? containers;
  final Map<PlayerControl, PlayerControlStyle> styles;
  final Map<PlayerRegion, PlayerGroupStyle> groups;
  final int? accent;
  final bool expressiveTimeline;

  PlayerControlStyle styleFor(PlayerControl control) =>
      styles[control] ?? const PlayerControlStyle();

  List<PlayerContainer> containersIn(PlayerRegion region) {
    final explicit = containers?[region];
    if (explicit != null) return explicit;
    final items = regions?[region] ?? const [];
    if (items.isEmpty) return const [];
    return [
      PlayerContainer(
        items: items,
        style: groups[region] ?? PlayerGroupStyle.separate,
      ),
    ];
  }

  List<PlayerControl> inRegion(PlayerRegion region) {
    final explicit = containers?[region];
    if (explicit != null) {
      return [for (final box in explicit) ...box.items];
    }
    return regions?[region] ?? const [];
  }

  PlayerRegion? regionOf(PlayerControl control) {
    for (final region in PlayerRegion.values) {
      if (inRegion(region).contains(control)) return region;
    }
    return null;
  }

  int containerIndexOf(PlayerControl control) {
    final region = regionOf(control);
    if (region == null) return -1;
    final boxes = containersIn(region);
    for (var i = 0; i < boxes.length; i++) {
      if (boxes[i].items.contains(control)) return i;
    }
    return -1;
  }

  Map<PlayerRegion, List<PlayerContainer>> _mutableContainers() => {
    for (final r in PlayerRegion.values)
      r: [
        for (final box in containersIn(r))
          PlayerContainer(items: [...box.items], style: box.style),
      ],
  };

  Map<PlayerRegion, List<PlayerControl>> _flatten(
    Map<PlayerRegion, List<PlayerContainer>> map,
  ) => {
    for (final r in PlayerRegion.values)
      r: [for (final box in map[r] ?? const []) ...box.items],
  };

  PlayerLayout _withContainers(Map<PlayerRegion, List<PlayerContainer>> map) {
    final cleaned = {
      for (final r in PlayerRegion.values)
        r: (map[r] ?? const []).where((box) => box.items.isNotEmpty).toList(),
    };
    return copyWith(
      containers: cleaned,
      regions: _flatten(cleaned),
    );
  }

  PlayerLayout editable() {
    if (containers != null) return this;
    if (regions != null) {
      return _withContainers(_mutableContainers());
    }
    final bottomEndBoxes = [
      const PlayerContainer(
        items: [PlayerControl.subDub],
        style: PlayerGroupStyle.separate,
      ),
      PlayerContainer(
        items: right.where((c) => !hidden.contains(c)).toList(),
        style: PlayerGroupStyle.outline,
      ),
    ];
    final initial = <PlayerRegion, List<PlayerContainer>>{
      PlayerRegion.topStart: [
        PlayerContainer(
          items: [PlayerControl.back, if (showTitle) PlayerControl.title],
        ),
      ],
      PlayerRegion.topEnd: const [
        PlayerContainer(
          items: [
            PlayerControl.quality,
            PlayerControl.comments,
            PlayerControl.fit,
            PlayerControl.screenshot,
            PlayerControl.pip,
            PlayerControl.settings,
          ],
          style: PlayerGroupStyle.outline,
        ),
      ],
      PlayerRegion.center: [PlayerContainer(items: center)],
      PlayerRegion.aboveStart: [
        PlayerContainer(
          items: left.where((c) => !hidden.contains(c)).toList(),
          style: PlayerGroupStyle.outline,
        ),
      ],
      PlayerRegion.aboveEnd: const [PlayerContainer(items: [PlayerControl.skip])],
      PlayerRegion.bottomStart: const [PlayerContainer(items: [PlayerControl.time])],
      PlayerRegion.bottomEnd: bottomEndBoxes,
    };
    return copyWith(
      containers: initial,
      regions: _flatten(initial),
      expressiveTimeline: true,
      styles: {
        for (final c in center)
          c: PlayerControlStyle(
            size: (c == PlayerControl.playPause ? 42 : 30) * centerScale,
            shape: PlayerControlShape.circle,
          ),
      },
      groups: const {
        PlayerRegion.topEnd: PlayerGroupStyle.outline,
        PlayerRegion.aboveStart: PlayerGroupStyle.outline,
        PlayerRegion.bottomEnd: PlayerGroupStyle.outline,
      },
    );
  }

  PlayerLayout move(
    PlayerControl control,
    PlayerRegion region, {
    PlayerControl? before,
    int? containerIndex,
  }) {
    final layout = editable();
    if (control == before) return layout;
    final map = layout._mutableContainers();
    for (final r in PlayerRegion.values) {
      map[r] = [
        for (final box in map[r]!)
          PlayerContainer(
            items: box.items.where((c) => c != control).toList(),
            style: box.style,
          ),
      ].where((box) => box.items.isNotEmpty).toList();
    }

    final targetBoxes = map[region]!;
    if (before != null) {
      var inserted = false;
      for (final box in targetBoxes) {
        final idx = box.items.indexOf(before);
        if (idx >= 0) {
          box.items.insert(idx, control);
          inserted = true;
          break;
        }
      }
      if (!inserted) {
        targetBoxes.add(PlayerContainer(items: [control]));
      }
    } else if (containerIndex != null &&
        containerIndex >= 0 &&
        containerIndex < targetBoxes.length) {
      targetBoxes[containerIndex].items.add(control);
    } else if (targetBoxes.isEmpty) {
      targetBoxes.add(PlayerContainer(items: [control]));
    } else {
      targetBoxes.last.items.add(control);
    }
    return layout._withContainers(map);
  }

  PlayerLayout setContainerStyle(
    PlayerRegion region,
    int index,
    PlayerGroupStyle style,
  ) {
    final layout = editable();
    final map = layout._mutableContainers();
    final boxes = map[region]!;
    if (index < 0 || index >= boxes.length) return layout;
    boxes[index] = boxes[index].copyWith(style: style);
    return layout._withContainers(map);
  }

  PlayerLayout splitControl(PlayerControl control) {
    final layout = editable();
    final region = layout.regionOf(control);
    if (region == null) return layout;
    final map = layout._mutableContainers();
    final boxes = map[region]!;
    for (var i = 0; i < boxes.length; i++) {
      final items = boxes[i].items;
      final idx = items.indexOf(control);
      if (idx >= 0 && items.length > 1) {
        items.removeAt(idx);
        final insertAt = idx == 0 ? i : i + 1;
        boxes.insert(
          insertAt,
          PlayerContainer(items: [control], style: PlayerGroupStyle.separate),
        );
        return layout._withContainers(map);
      }
    }
    return layout;
  }

  PlayerLayout mergeContainer(PlayerRegion region, int index, int delta) {
    final layout = editable();
    final map = layout._mutableContainers();
    final boxes = map[region]!;
    final target = index + delta;
    if (index < 0 || index >= boxes.length || target < 0 || target >= boxes.length) {
      return layout;
    }
    final first = delta < 0 ? target : index;
    final second = delta < 0 ? index : target;
    boxes[first] = PlayerContainer(
      items: [...boxes[first].items, ...boxes[second].items],
      style: boxes[first].style,
    );
    boxes.removeAt(second);
    return layout._withContainers(map);
  }

  PlayerLayout remove(PlayerControl control) {
    if (requiredControls.contains(control)) return this;
    final layout = editable();
    final map = layout._mutableContainers();
    for (final r in PlayerRegion.values) {
      map[r] = [
        for (final box in map[r]!)
          PlayerContainer(
            items: box.items.where((c) => c != control).toList(),
            style: box.style,
          ),
      ];
    }
    return layout._withContainers(map);
  }

  final String name;
  final List<PlayerControl> center;
  final List<PlayerControl> left;
  final List<PlayerControl> right;
  final List<PlayerControl> hidden;
  final bool showTitle;
  final double centerScale;
  final double seekHeight;
  final double overlayStrength;

  const PlayerLayout({
    this.name = 'Original',
    this.regions, this.containers, this.styles = const {}, this.groups = const {},
    this.accent, this.expressiveTimeline = false,
    this.center = centerControls,
    this.left = leftControls,
    this.right = rightControls,
    this.hidden = const [],
    this.showTitle = true,
    this.centerScale = 1,
    this.seekHeight = 8,
    this.overlayStrength = 1,
  });

  PlayerLayout copyWith({
    String? name,
    Map<PlayerRegion, List<PlayerControl>>? regions,
    Map<PlayerRegion, List<PlayerContainer>>? containers,
    Map<PlayerControl, PlayerControlStyle>? styles,
    Map<PlayerRegion, PlayerGroupStyle>? groups,
    int? accent, bool? expressiveTimeline,
    List<PlayerControl>? center,
    List<PlayerControl>? left,
    List<PlayerControl>? right,
    List<PlayerControl>? hidden,
    bool? showTitle,
    double? centerScale,
    double? seekHeight,
    double? overlayStrength,
  }) => PlayerLayout(
    name: name ?? this.name,
    regions: regions ?? this.regions,
    containers: containers ?? this.containers,
    styles: styles ?? this.styles,
    groups: groups ?? this.groups, accent: accent ?? this.accent,
    expressiveTimeline: expressiveTimeline ?? this.expressiveTimeline,
    center: center ?? this.center,
    left: left ?? this.left,
    right: right ?? this.right,
    hidden: hidden ?? this.hidden,
    showTitle: showTitle ?? this.showTitle,
    centerScale: centerScale ?? this.centerScale,
    seekHeight: seekHeight ?? this.seekHeight,
    overlayStrength: overlayStrength ?? this.overlayStrength,
  );

  Map<String, dynamic> toJson() => {
    'version': regions == null && containers == null ? 1 : 2,
    if (regions != null || containers != null) ...{
      'regions': {for (final r in PlayerRegion.values) r.name: inRegion(r).map((c) => c.name).toList()},
      if (containers != null)
        'containers': {
          for (final r in PlayerRegion.values)
            r.name: containersIn(r).map((box) => box.toJson()).toList(),
        },
      'styles': {for (final e in styles.entries) e.key.name: e.value.toJson()},
      'groups': {for (final e in groups.entries) e.key.name: e.value.name},
      'accent': accent, 'expressiveTimeline': expressiveTimeline,
    },
    'name': name,
    'center': center.map((c) => c.name).toList(),
    'left': left.map((c) => c.name).toList(),
    'right': right.map((c) => c.name).toList(),
    'hidden': hidden.map((c) => c.name).toList(),
    'showTitle': showTitle,
    'centerScale': centerScale,
    'seekHeight': seekHeight,
    'overlayStrength': overlayStrength,
  };

  factory PlayerLayout.fromJson(Map<String, dynamic> json) {
    if (json['version'] != 1 && json['version'] != 2) {
      throw const FormatException('Unsupported layout version');
    }
    List<PlayerControl> controls(
      String key,
      List<PlayerControl> defaults,
      List<PlayerControl> allowed,
    ) {
      final value = json[key];
      if (value == null) return defaults;
      if (value is! List) throw FormatException('Invalid $key controls');
      return List.unmodifiable(
        allowed.where((c) => value.contains(c.name)).toList()
          ..sort((a, b) => value.indexOf(a.name).compareTo(value.indexOf(b.name))),
      );
    }

    double number(String key, double fallback, double min, double max) {
      final value = json[key];
      if (value is! num || !value.isFinite) return fallback;
      return value.toDouble().clamp(min, max);
    }

    final rawName = json['name'];
    final name = rawName is String ? rawName.trim() : 'Custom';
    final center = controls('center', centerControls, centerControls).toList();
    if (!center.contains(PlayerControl.playPause)) {
      center.add(PlayerControl.playPause);
    }
    final available = [...leftControls, ...rightControls];
    final left = controls('left', leftControls, available).toList();
    final right = controls('right', rightControls, available)
        .where((c) => !left.contains(c))
        .toList();
    for (final control in available) {
      if (!left.contains(control) && !right.contains(control)) {
        (leftControls.contains(control) ? left : right).add(control);
      }
    }

    Map<PlayerRegion, List<PlayerControl>>? regions;
    Map<PlayerRegion, List<PlayerContainer>>? containers;
    final styles = <PlayerControl, PlayerControlStyle>{};
    final groups = <PlayerRegion, PlayerGroupStyle>{};
    if (json['version'] == 2) {
      final rawContainers = json['containers'];
      final raw = json['regions'];
      final seen = <PlayerControl>{};
      if (rawContainers is Map) {
        containers = {for (final r in PlayerRegion.values) r: <PlayerContainer>[]};
        for (final r in PlayerRegion.values) {
          final items = rawContainers[r.name];
          if (items is List) {
            for (final entry in items) {
              if (entry is Map<String, dynamic>) {
                final box = PlayerContainer.fromJson(entry, seen);
                if (box.items.isNotEmpty) containers[r]!.add(box);
              }
            }
          }
        }
        regions = {
          for (final r in PlayerRegion.values)
            r: [for (final box in containers[r]!) ...box.items],
        };
      } else {
        if (raw is! Map) throw const FormatException('Invalid regions');
        regions = {for (final r in PlayerRegion.values) r: <PlayerControl>[]};
        for (final r in PlayerRegion.values) {
          final items = raw[r.name];
          if (items != null && items is! List) throw const FormatException('Invalid region');
          if (items is List) {
            for (final item in items) {
              for (final c in PlayerControl.values) {
                if (c.name == item && seen.add(c)) regions[r]!.add(c);
              }
            }
          }
        }
      }
      for (final c in requiredControls) {
        if (seen.add(c)) {
          final r = original.editable().regionOf(c) ?? PlayerRegion.bottomEnd;
          regions[r]!.add(c);
          containers?[r]!.add(PlayerContainer(items: [c]));
        }
      }
      final rawStyles = json['styles'];
      if (rawStyles is Map) {
        for (final c in PlayerControl.values) {
          final value = rawStyles[c.name];
          if (value is Map<String, dynamic>) styles[c] = PlayerControlStyle.fromJson(value);
        }
      }
      final rawGroups = json['groups'];
      if (rawGroups is Map) {
        for (final r in PlayerRegion.values) {
          for (final g in PlayerGroupStyle.values) {
            if (rawGroups[r.name] == g.name) groups[r] = g;
          }
        }
      }
    }
    final accent = json['accent'];
    return PlayerLayout(
      regions: regions, containers: containers, styles: styles, groups: groups,
      accent: accent is int && accent >= 0xff000000 && accent <= 0xffffffff ? accent : null,
      expressiveTimeline: json['expressiveTimeline'] == true,
      name: name.isEmpty ? 'Custom' : name.substring(0, name.length > 40 ? 40 : name.length),
      center: List.unmodifiable(center),
      left: List.unmodifiable(left),
      right: List.unmodifiable(right),
      hidden: controls('hidden', const [], available)
          .where((c) => c != PlayerControl.lock &&
              c != PlayerControl.fullscreen &&
              c != PlayerControl.orientation)
          .toList(growable: false),
      showTitle: json['showTitle'] is bool ? json['showTitle'] as bool : true,
      centerScale: number('centerScale', 1, 0.65, 1.2),
      seekHeight: number('seekHeight', 8, 2, 12),
      overlayStrength: number('overlayStrength', 1, 0.4, 1),
    );
  }

  factory PlayerLayout.decode(String source) =>
      PlayerLayout.fromJson(jsonDecode(source) as Map<String, dynamic>);

  String encode() => jsonEncode(toJson());
}

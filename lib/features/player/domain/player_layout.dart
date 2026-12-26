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
  fullscreen('Fullscreen');

  const PlayerControl(this.label);
  final String label;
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
    name: 'Cinema',
    centerScale: 0.9,
    seekHeight: 4,
    overlayStrength: 0.85,
    left: [
      PlayerControl.lock,
      PlayerControl.torrent,
      PlayerControl.episodes,
      PlayerControl.audio,
      PlayerControl.subtitles,
    ],
  );
  static const compact = PlayerLayout(
    name: 'Compact',
    center: [PlayerControl.playPause],
    centerScale: 0.75,
    seekHeight: 4,
    overlayStrength: 0.7,
    showTitle: false,
  );
  static const presets = [original, cinema, compact];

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
    'version': 1,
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
    if (json['version'] != 1) {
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

    return PlayerLayout(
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

# Player layouts

Original and existing version 1 layouts retain their legacy renderer. Editing a
layout converts it to version 2; applying an unmodified legacy preset does not.

Version 2 is portable JSON. A preset contains a name, ordered controls in seven
named regions, optional per-control styles, per-region grouping, and timeline
and overlay settings. No callbacks, engine settings, paths or remote code are
part of the format.

```json
{
  "version": 2,
  "name": "My layout",
  "regions": {
    "topStart": ["back", "title"],
    "topEnd": ["settings", "lock"],
    "center": ["rewind", "playPause", "forward"],
    "aboveStart": ["episodes"],
    "aboveEnd": ["skip"],
    "bottomStart": ["time"],
    "bottomEnd": ["audio", "subtitles", "orientation", "fullscreen"]
  },
  "styles": {
    "playPause": {"size": 40, "shape": "circle", "label": false}
  },
  "groups": {"bottomEnd": "pill"},
  "seekHeight": 5,
  "overlayStrength": 0.8,
  "accent": 4286177233,
  "expressiveTimeline": true
}
```

Shapes: flat, circle, rounded, outline. Groups: separate, pill, outline.
Colors are opaque ARGB integers. Icon sizes are bounded to 16–48, timeline
thickness to 2–12, and overlay strength to 0.4–1. Unknown control identifiers
are ignored, duplicate controls are kept only once, and required navigation
and playback controls are restored if missing. Unsupported versions are
rejected. Unavailable actions are omitted during playback.

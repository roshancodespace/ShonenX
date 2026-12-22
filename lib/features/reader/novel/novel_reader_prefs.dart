import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';

enum NovelTheme { system, paper, dark }

class NovelReaderPrefs {
  const NovelReaderPrefs({
    this.fontSize = 18,
    this.lineHeight = 1.65,
    this.paragraphGap = 16,
    this.maxWidth = 720,
    this.serif = false,
    this.theme = NovelTheme.system,
  });

  final double fontSize;
  final double lineHeight;
  final double paragraphGap;
  final double maxWidth;
  final bool serif;
  final NovelTheme theme;
}

class NovelReaderPrefsNotifier extends Notifier<NovelReaderPrefs> {
  @override
  NovelReaderPrefs build() {
    final storage = ref.watch(sharedPreferencesProvider);
    return NovelReaderPrefs(
      fontSize: (storage.getDouble('novel.fontSize') ?? 18).clamp(14.0, 32.0),
      lineHeight: (storage.getDouble('novel.lineHeight') ?? 1.65).clamp(1.2, 2.2),
      paragraphGap: (storage.getDouble('novel.paragraphGap') ?? 16).clamp(0.0, 32.0),
      maxWidth: (storage.getDouble('novel.maxWidth') ?? 720).clamp(480.0, 960.0),
      serif: storage.getBool('novel.serif') ?? false,
      theme: NovelTheme.values.firstWhere(
        (theme) => theme.name == storage.getString('novel.theme'),
        orElse: () => NovelTheme.system,
      ),
    );
  }

  Future<void> update({
    double? fontSize,
    double? lineHeight,
    double? paragraphGap,
    double? maxWidth,
    bool? serif,
    NovelTheme? theme,
  }) async {
    final storage = ref.read(sharedPreferencesProvider);
    state = NovelReaderPrefs(
      fontSize: (fontSize ?? state.fontSize).clamp(14.0, 32.0),
      lineHeight: (lineHeight ?? state.lineHeight).clamp(1.2, 2.2),
      paragraphGap: (paragraphGap ?? state.paragraphGap).clamp(0.0, 32.0),
      maxWidth: (maxWidth ?? state.maxWidth).clamp(480.0, 960.0),
      serif: serif ?? state.serif,
      theme: theme ?? state.theme,
    );
    await Future.wait([
      if (fontSize != null) storage.setDouble('novel.fontSize', state.fontSize),
      if (lineHeight != null) storage.setDouble('novel.lineHeight', state.lineHeight),
      if (paragraphGap != null) storage.setDouble('novel.paragraphGap', state.paragraphGap),
      if (maxWidth != null) storage.setDouble('novel.maxWidth', state.maxWidth),
      if (serif != null) storage.setBool('novel.serif', state.serif),
      if (theme != null) storage.setString('novel.theme', state.theme.name),
    ]);
  }
}

final novelReaderPrefsProvider =
    NotifierProvider.autoDispose<NovelReaderPrefsNotifier, NovelReaderPrefs>(
      NovelReaderPrefsNotifier.new,
    );

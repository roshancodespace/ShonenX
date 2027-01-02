///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:slang/generated.dart';
import 'translations.g.dart';

// Path: <root>
class TranslationsJa extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsJa({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.ja,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver);

	/// Metadata for the translations of <ja>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	late final TranslationsJa _root = this; // ignore: unused_field

	@override 
	TranslationsJa $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsJa(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$nav$ja nav = _Translations$nav$ja._(_root);
	@override late final _Translations$common$ja common = _Translations$common$ja._(_root);
	@override late final _Translations$home$ja home = _Translations$home$ja._(_root);
	@override late final _Translations$discovery$ja discovery = _Translations$discovery$ja._(_root);
	@override late final _Translations$details$ja details = _Translations$details$ja._(_root);
	@override late final _Translations$player$ja player = _Translations$player$ja._(_root);
	@override late final _Translations$reader$ja reader = _Translations$reader$ja._(_root);
	@override late final _Translations$library$ja library = _Translations$library$ja._(_root);
	@override late final _Translations$tracking$ja tracking = _Translations$tracking$ja._(_root);
	@override late final _Translations$downloads$ja downloads = _Translations$downloads$ja._(_root);
	@override late final _Translations$settings$ja settings = _Translations$settings$ja._(_root);
	@override late final _Translations$tv$ja tv = _Translations$tv$ja._(_root);
	@override late final _Translations$episodes$ja episodes = _Translations$episodes$ja._(_root);
	@override late final _Translations$chapters$ja chapters = _Translations$chapters$ja._(_root);
	@override late final _Translations$results$ja results = _Translations$results$ja._(_root);
	@override late final _Translations$notifications$ja notifications = _Translations$notifications$ja._(_root);
	@override late final _Translations$items$ja items = _Translations$items$ja._(_root);
	@override late final _Translations$history$ja history = _Translations$history$ja._(_root);
	@override late final _Translations$ui$ja ui = _Translations$ui$ja._(_root);
	@override late final _Translations$about$ja about = _Translations$about$ja._(_root);
	@override late final _Translations$addons$ja addons = _Translations$addons$ja._(_root);
	@override late final _Translations$cache$ja cache = _Translations$cache$ja._(_root);
	@override late final _Translations$content$ja content = _Translations$content$ja._(_root);
	@override late final _Translations$permissions$ja permissions = _Translations$permissions$ja._(_root);
	@override late final _Translations$source$ja source = _Translations$source$ja._(_root);
	@override late final _Translations$updates$ja updates = _Translations$updates$ja._(_root);
	@override late final _Translations$backup$ja backup = _Translations$backup$ja._(_root);
	@override late final _Translations$download$ja download = _Translations$download$ja._(_root);
	@override late final _Translations$security$ja security = _Translations$security$ja._(_root);
	@override late final _Translations$discord$ja discord = _Translations$discord$ja._(_root);
	@override late final _Translations$extensions$ja extensions = _Translations$extensions$ja._(_root);
	@override late final _Translations$troubleshoot$ja troubleshoot = _Translations$troubleshoot$ja._(_root);
	@override late final _Translations$appearance$ja appearance = _Translations$appearance$ja._(_root);
	@override late final _Translations$picker$ja picker = _Translations$picker$ja._(_root);
	@override late final _Translations$card$ja card = _Translations$card$ja._(_root);
	@override late final _Translations$episode$ja episode = _Translations$episode$ja._(_root);
	@override late final _Translations$header$ja header = _Translations$header$ja._(_root);
	@override late final _Translations$presets$ja presets = _Translations$presets$ja._(_root);
	@override late final _Translations$subtitle$ja subtitle = _Translations$subtitle$ja._(_root);
	@override late final _Translations$theme$ja theme = _Translations$theme$ja._(_root);
	@override late final _Translations$onboarding$ja onboarding = _Translations$onboarding$ja._(_root);
	@override late final _Translations$calendar$ja calendar = _Translations$calendar$ja._(_root);
	@override late final _Translations$comments$ja comments = _Translations$comments$ja._(_root);
}

// Path: nav
class _Translations$nav$ja extends Translations$nav$en {
	_Translations$nav$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get home => 'ホーム';
	@override String get search => '検索';
	@override String get library => 'ライブラリ';
	@override String get downloads => 'ダウンロード';
	@override String get settings => '設定';
	@override String get discover => '見つける';
	@override String get barStylePreset => 'ナビゲーションバープリセット';
	@override String get barClassicDesc => 'モダンな背景ぼかし付きフローティングバー';
	@override String get barMinimalDesc => '洗練された透明フローティングガラス風ドック';
	@override String get barFrostedDesc => '高透過率のすりガラス風レイアウト';
	@override String get barMaterialDesc => 'インジケーター付き Material You カプセルデザイン';
	@override String get barDockedDesc => '画面下部に固定されたフルワイドレイアウト';
}

// Path: common
class _Translations$common$ja extends Translations$common$en {
	_Translations$common$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get cancel => 'キャンセル';
	@override String get save => '保存';
	@override String get confirm => '確認';
	@override String get delete => '削除';
	@override String get retry => '再試行';
	@override String get close => '閉じる';
	@override String get done => '完了';
	@override String get error => 'エラー';
	@override String get loading => '読み込み中...';
	@override String get none => 'なし';
	@override String get unknown => '不明';
	@override String get search => '検索';
	@override String get filter => 'フィルター';
	@override String get clear => 'クリア';
	@override String get back => '戻る';
	@override String get apply => '適用';
	@override String get reset => 'リセット';
	@override String get edit => '編集';
	@override String get share => '共有';
	@override String get copy => 'コピー';
	@override String get copied => 'クリップボードにコピーしました';
	@override String get refresh => '更新';
	@override String get success => '成功';
	@override String get warning => '警告';
	@override String get failed => '失敗';
	@override String get remove => '削除';
	@override String get all => 'すべて';
	@override String get install => 'インストール';
	@override String get uninstall => 'アンインストール';
	@override String get update => '更新';
	@override String get installed => 'インストール済み';
	@override String get enabled => '有効';
	@override String get disabled => '無効';
	@override String get defaultValue => 'デフォルト';
	@override String get selectAll => 'すべて選択';
	@override String get clearAll => 'すべてクリア';
	@override String get resetFilters => 'フィルターをリセット';
	@override String get viewAll => 'すべて表示';
	@override String get moreActions => 'その他の操作';
	@override String get reload => '再読み込み';
	@override String get openInBrowser => 'ブラウザで開く';
	@override String get forward => '進む';
	@override String get importFile => 'ファイルをインポート';
	@override String get importAction => 'インポート';
	@override String get exportAction => 'エクスポート';
	@override String get dismiss => '閉じる';
	@override String get signIn => 'ログイン';
	@override String get next => '次へ';
	@override String get previous => '前へ';
	@override String get continueAction => '続行';
	@override String get skip => 'スキップ';
	@override String get noResults => '結果が見つかりません';
	@override String get add => '追加';
	@override String get more => 'その他';
	@override String get options => 'オプション';
	@override String get moreOptions => 'その他のオプション';
	@override String get manage => '管理';
	@override String get switchAction => '切り替え';
	@override String get loadMore => 'さらに読み込む';
	@override String get resume => '再開';
	@override String get setup => '設定';
	@override String get deleteAll => 'すべて削除';
	@override String get copyUrl => 'URL をコピー';
	@override String get recheck => '再確認';
	@override String get clearAllLower => 'すべてクリア';
	@override String get resetAll => 'すべてリセット';
	@override String get download => 'ダウンロード';
	@override String get audio => '音声';
	@override String get details => '詳細';
	@override String get comments => 'コメント';
	@override String get screenshot => 'スクリーンショット';
	@override String get logOut => 'ログアウト';
	@override String get privacyPolicy => 'プライバシーポリシー';
	@override String get acceptContinue => '同意して続ける';
	@override String get notNow => 'あとで';
	@override String get whyWeNeedThis => 'なぜ必要ですか？';
}

// Path: home
class _Translations$home$ja extends Translations$home$en {
	_Translations$home$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get continueWatching => '続きから再生';
	@override String get continueReading => '続きから読む';
	@override String get trendingAnime => 'トレンドアニメ';
	@override String get trendingManga => 'トレンドマンガ';
	@override String get topRatedAnime => '高評価アニメ';
	@override String get topRatedManga => '高評価マンガ';
	@override String get popularAnime => '人気アニメ';
	@override String get popularManga => '人気マンガ';
	@override String get airingToday => '本日放送';
	@override String get recentlyUpdated => '最近の更新';
	@override String get recentEpisodes => '最新エピソード';
	@override String get recentChapters => '最新話';
	@override String get viewAll => 'すべて表示';
	@override String get goodMorning => 'おはようございます';
	@override String get goodAfternoon => 'こんにちは';
	@override String get goodEvening => 'こんばんは';
	@override String get noActiveSections => '有効なセクションまたはソースがありません';
	@override String get settingsTitle => 'ホームセクション';
	@override String get sourceModeActive => 'ソース探索モードが有効';
	@override String get sourceModeBannerDesc => 'コンテンツ拡張機能はトレンドフィードのみ対応しています。カスタムカテゴリを使うにはトラッカー探索モードに切り替えてください。';
	@override String continueProgressSubtitle({required String mediaType}) => '${mediaType} • 続きから';
	@override String get autoSource => '自動ソース';
	@override String get addSection => 'セクションを追加';
	@override String get editSection => 'セクションを編集';
	@override String get sectionOptions => 'セクションオプション';
	@override String get sectionType => 'セクションの種類';
	@override String get discoveryFeed => 'ディスカバリーフィード';
	@override String get continueProgress => '続きから再生/閲覧';
	@override String get libraryList => 'ライブラリリスト';
	@override String get allAdded => ' (すべて追加済み)';
	@override String get alreadyAdded => ' (追加済み)';
	@override String get mediaType => 'メディアの種類';
	@override String get category => 'カテゴリ';
	@override String get categoriesLockedHelper => 'ソース探索モードではカテゴリはトレンドに固定されます。';
	@override String get listToDisplay => '表示するリスト';
	@override String get dataSource => 'データソース';
	@override String get autoDefault => '自動（デフォルト）';
	@override String get sectionTitle => 'セクションタイトル';
	@override String myStatusPrefix({required String status}) => 'マイ ${status}';
}

// Path: discovery
class _Translations$discovery$ja extends Translations$discovery$en {
	_Translations$discovery$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get searchHint => 'アニメ、マンガ、キャラクターを検索...';
	@override String get noResults => '結果が見つかりません';
	@override String get genres => 'ジャンル';
	@override String get seasons => 'シーズン';
	@override String get year => '年';
	@override String get format => 'フォーマット';
	@override String get status => '状態';
	@override String get noSupportedMediaTypes => '対応するメディアタイプがありません';
	@override String get enableCompatibleMedia => '対応するメディアタイプを有効にするか、検索プロバイダーを変更してください。';
	@override String get failedLoadSearch => '検索結果を読み込めませんでした';
	@override String get changeMediaType => 'メディアタイプを変更';
	@override String get chooseMediaType => 'メディアタイプを選択';
	@override String get failedLoadResults => '結果を読み込めませんでした';
	@override String get tryDifferentSearch => '別の検索語を試すか、有効なフィルターを解除してください。';
	@override String get applyFilters => 'フィルターを適用';
	@override String get switchSource => 'ソースを切り替え';
	@override String get categories => 'カテゴリ';
}

// Path: details
class _Translations$details$ja extends Translations$details$en {
	_Translations$details$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get episodes => 'エピソード一覧';
	@override String get chapters => '話数一覧';
	@override String get synopsis => 'あらすじ';
	@override String get genres => 'ジャンル';
	@override String get status => '連載状況';
	@override String get airingDate => '放送日';
	@override String get score => 'スコア';
	@override String get rank => '順位';
	@override String get studios => 'アニメーション制作';
	@override String get author => '作者';
	@override String get watchNow => '今すぐ視聴';
	@override String get readNow => '今すぐ読む';
	@override String get addToLibrary => 'ライブラリに追加';
	@override String get inLibrary => 'ライブラリに追加済み';
	@override String get shareMedia => '作品を共有';
	@override String get characters => 'キャラクター';
	@override String get staff => 'スタッフ';
	@override String get trailers => '予告編';
	@override String get relations => '関連作品';
	@override String get recommendations => 'おすすめ作品';
	@override String get noEpisodesFound => 'エピソードが見つかりません';
	@override String get noChaptersFound => '話数が見つかりません';
	@override String get about => '詳細情報';
	@override String get discussion => 'ディスカッション';
	@override String get information => '情報';
	@override String get studio => 'アニメーション制作';
	@override String get duration => '再生時間';
	@override String minutes({required int count}) => '${count}分';
	@override String get volumes => '巻数';
	@override String get favorites => 'お気に入り';
	@override String get popularity => '人気度';
	@override String get alternativeTitles => '別名';
	@override String get tags => 'タグ';
	@override String get externalLinks => '外部リンク';
	@override String get addTracker => 'トラッカーを追加';
	@override String get manageTrackers => 'トラッカーを管理';
	@override String get syncError => '同期エラー';
	@override String get manualMatch => '手動マッチ';
	@override String get retrySearch => '再検索';
	@override String get english => '英語';
	@override String get romaji => 'ローマ字';
	@override String get native => '原語';
	@override String get synonyms => '別名・同義語';
	@override String get notReleased => '未公開';
}

// Path: player
class _Translations$player$ja extends Translations$player$en {
	_Translations$player$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get quality => '画質';
	@override String get server => 'サーバー';
	@override String get speed => '再生速度';
	@override String get audioTrack => '音声トラック';
	@override String get subtitleTrack => '字幕';
	@override String get autoPlay => '次のエピソードを自動再生';
	@override String get autoSkipIntro => 'オープニングを自動スキップ';
	@override String get autoSkipOutro => 'エンディングを自動スキップ';
	@override String get nextEpisode => '次のエピソード';
	@override String get previousEpisode => '前のエピソード';
	@override String get lockControls => '画面ロック';
	@override String get unlockControls => 'ロック解除';
	@override String get aspectRatio => 'アスペクト比';
	@override String get fitToScreen => '画面に合わせる';
	@override String get playbackError => '再生エラー';
	@override String get sourceUnavailable => '再生ソースを利用できません。別のサーバーをお試しください';
	@override String get buffering => '読み込み中...';
	@override String get subtitleTranslation => '字幕翻訳';
	@override String get subtitleTargetLanguage => '翻訳言語';
	@override String get videoEngineSection => '動画エンジンと設定';
	@override String get mediaKitTitle => 'Media Kit (MPV)';
	@override String get mediaKitSubtitle => '高度な字幕・シェーダー対応の独立プレーヤーエンジン';
	@override String get betterPlayerTitle => 'Better Player (ExoPlayer)';
	@override String get betterPlayerSubtitle => '公式 Android ネイティブ動画レンダリングエンジン';
	@override String get playbackDefaultsSection => '再生のデフォルト設定';
	@override String get defaultServerType => 'デフォルトのサーバー種別 (Sub / Dub)';
	@override String get serverAny => 'すべて';
	@override String get defaultVideoQuality => 'デフォルトの動画画質';
	@override String get customOption => 'カスタム...';
	@override String get customVideoQualityTitle => 'カスタム動画画質';
	@override String get customVideoQualityHint => '例: 4K, 2160p, 1440p, 1080p';
	@override String get defaultAudioLang => 'デフォルトの音声言語';
	@override String get customAudioLangTitle => 'カスタム音声言語';
	@override String get customAudioLangHint => '例: jpn, eng, spa, de';
	@override String get defaultSubtitleLang => 'デフォルトの字幕言語';
	@override String get customSubtitleLangTitle => 'カスタム字幕言語';
	@override String get customSubtitleLangHint => '例: eng, spa, ger, ja';
	@override String get autoNextQuickSkipSection => '自動再生とクイックスキップ';
	@override String get autoSwitchNextEpisode => '自動で次のエピソードへ切り替え';
	@override String get autoSwitchNextEpisodeSubtitle => 'カウントダウン終了または動画終了時に次のエピソードを自動で読み込みます';
	@override String get nextEpisodePromptThreshold => '次のエピソード通知のタイミング';
	@override String secondsBeforeEnd({required String seconds}) => '終了 ${seconds} 秒前';
	@override String get showQuickSkip => 'クイックスキップボタンを表示';
	@override String get showQuickSkipSubtitle => '再生中にクイックシークボタン (+X秒) を表示します';
	@override String get quickSkipDuration => 'クイックスキップの長さ';
	@override String get subtitlesGesturesSection => '字幕とジェスチャー';
	@override String get subtitlePreferences => '字幕設定';
	@override String get subtitlePreferencesSubtitle => '字幕の見た目とレンダリングエンジンをカスタマイズ';
	@override String get subtitleTranslationSubtitle => 'AI 翻訳プロバイダー、API キー、自動翻訳を設定します';
	@override String get gestureArea => 'ジェスチャー領域';
	@override String get gestureAreaSubtitle => '音量と明るさの操作エリアをカスタマイズします';
	@override String get enableGestures => 'ジェスチャーを有効にする';
	@override String get enableGesturesSubtitle => 'スワイプでシーク、音量、明るさを調整できるようにします';
	@override String get swapVolumeBrightness => '音量と明るさを入れ替える';
	@override String get swapVolumeBrightnessSubtitle => '音量を左側、明るさを右側に配置します';
	@override String get pipTitle => 'ピクチャーインピクチャー';
	@override String get pipBehavior => 'PiP の動作';
	@override String get pauseOnInactive => '通知・コントロールパネル表示時に一時停止';
	@override String get pauseOnInactiveSubtitle => '通知パネルまたはコントロールパネルを開くと自動で再生を一時停止';
	@override String get playback => '再生';
	@override String get selectQuality => '画質を選択';
	@override String get playbackSpeed => '再生速度';
	@override String get videoQuality => '動画の画質';
	@override String get playerSettings => 'プレーヤー設定';
	@override String get keyboardShortcuts => 'キーボードショートカット';
	@override String get noServers => '利用可能なサーバーがありません';
}

// Path: reader
class _Translations$reader$ja extends Translations$reader$en {
	_Translations$reader$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get mode => '閲覧モード';
	@override String get modeWebtoon => '縦スクロール (Webtoon)';
	@override String get modePaged => 'ページ送り';
	@override String get modeContinuous => '横スクロール';
	@override String get readingDirection => '読み進める方向';
	@override String get leftToRight => '左から右';
	@override String get rightToLeft => '右から左 (マンガ標準)';
	@override String get vertical => '縦スクロール';
	@override String get backgroundColor => '背景色';
	@override String get fitWidth => '幅に合わせる';
	@override String get fitHeight => '高さに合わせる';
	@override String get zoom => 'ズーム';
	@override String pageNumber({required int current, required int total}) => '${current} / ${total} ページ';
	@override String get previousChapter => '前の話';
	@override String get nextChapter => '次の話';
	@override String get previousPage => '前のページ';
	@override String get nextPage => '次のページ';
	@override String get chaptersList => 'エピソード一覧';
	@override String get settings => 'リーダー設定';
	@override String get bgBlack => '黒';
	@override String get bgDarkGrey => 'ダークグレー';
	@override String get bgWhite => '白';
	@override String get pageTransition => 'ページ切り替え';
	@override String get controlsBehavior => '操作と動作';
	@override String get miniStatusPill => 'ミニステータスピル';
	@override String get miniStatusPillSubtitle => 'コントロール非表示時にページ番号と進捗を表示';
	@override String get tapToTurnPages => 'タップでページめくり';
	@override String get tapToTurnPagesSubtitle => '画面端のタップでページめくり、中央でコントロール表示';
	@override String get keepScreenAwake => '画面を常時点灯';
	@override String get keepScreenAwakeSubtitle => '読書中に画面がスリープしないようにします';
	@override String get failedLoadChapters => 'チャプターを読み込めませんでした';
	@override String get failedLoadPages => 'ページを読み込めませんでした';
	@override String get emptyChapter => '空のチャプター';
	@override String get noReadableText => '読み取り可能なテキストが見つかりません。';
	@override String get autoScroll => '自動スクロール';
	@override String get stopAutoScroll => '自動スクロールを停止';
}

// Path: library
class _Translations$library$ja extends Translations$library$en {
	_Translations$library$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get animeTab => 'アニメ';
	@override String get mangaTab => 'マンガ';
	@override String get empty => 'ライブラリが空です';
	@override String get emptyDescription => 'お気に入りの作品をここに追加してください';
	@override String get fromLibrary => 'ライブラリから';
	@override String get cloud => 'クラウドライブラリ';
	@override String get local => 'ローカルライブラリ';
	@override String get emptyList => 'リストは空です';
	@override String get failedLoad => 'ライブラリを読み込めませんでした';
}

// Path: tracking
class _Translations$tracking$ja extends Translations$tracking$en {
	_Translations$tracking$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get title => 'トラッキング連携';
	@override String connectedAs({required String username}) => '${username} として接続中';
	@override String get notConnected => '未接続';
	@override String get connectAnilist => 'AniListに接続';
	@override String get connectMal => 'MyAnimeListに接続';
	@override String get statusWatching => '視聴中';
	@override String get statusReading => '読書中';
	@override String get statusCompleted => '完了';
	@override String get statusPlanToWatch => '視聴予定';
	@override String get statusPlanToRead => '読書予定';
	@override String get statusOnHold => '一時中断';
	@override String get statusDropped => '中止';
	@override String get updateProgress => '進捗を更新';
	@override String get score => 'スコア';
	@override String get syncTitle => 'トラッキングと同期';
	@override String credentialsTitle({required String tracker}) => '${tracker} 認証情報';
	@override String get credentialsBody => '独自の API Client ID と Secret を入力します（デフォルト設定を上書きします）。\n空欄にするかリセットを押すとデフォルトを使用します。';
	@override String activeRedirectUri({required String mode}) => '有効なリダイレクト URI (${mode} モード):';
	@override String get clientId => 'Client ID';
	@override String get clientSecret => 'Client Secret';
	@override String get leaveEmptyDefault => 'デフォルトを使用する場合は空欄';
	@override String credentialsResetSnack({required String tracker}) => '${tracker} の認証情報をデフォルトに戻しました';
	@override String get oAuthMethod => 'OAuth 認証方式';
	@override String get authAuto => '自動';
	@override String get authBrowser => 'ブラウザ';
	@override String get authWebview => 'WebView';
	@override String get syncThreshold => '同期のしきい値';
	@override String syncThresholdSubtitle({required String percent}) => '再生時間が ${percent}% を超えたら視聴済みにします';
	@override String get automationSection => '自動化';
	@override String get autoLink => 'トラッカーの自動リンク';
	@override String get autoLinkSubtitle => '一致する ID が見つかった場合、有効なトラッカーと自動でマッピングを作成します';
	@override String get autoLinkSheetHeading => 'トラッカー項目を自動接続';
	@override String get autoLinkSheetBody => '通常は手動でトラッカーにリンクする必要がありますが、自動リンクを有効にすると一致する ID が見つかった際に自動で紐付けられます。';
	@override String get autoLinkSheetHighlight => 'すでにクラウドライブラリにある作品は、手動リンクなしで状態と進捗が即座に表示され、自動同期されます。';
	@override String get bestResultsPrefix => '推奨設定: ';
	@override String get bestResultsBody => '探索ソースとプライマリトラッカーに同じサービスを使用してください（例: AniList + AniList）。';
	@override String get autoLinkFooter => '無効の場合、自動マッピングは作成されず、未リンクの作品は同期されません。';
	@override String get trackersSection => 'トラッカー';
	@override String get guest => 'ゲスト';
	@override String get primaryBadge => ' (メイン)';
	@override String get loggingIn => 'ログイン中...';
	@override String loggedInAs({required String username}) => '${username} としてログイン中';
	@override String get missingApiCreds => 'API 認証情報がありません';
	@override String get notLoggedIn => '未ログイン';
	@override String get customApiCredsTooltip => 'カスタム API 認証情報';
	@override String get addCredentials => '認証情報を追加';
	@override String get login => 'ログイン';
	@override String get manageTrackers => 'トラッカーを管理';
	@override String get refreshProfile => 'プロフィールを更新';
	@override String get saveChanges => '変更を保存';
	@override String get about => 'SHONENX について';
}

// Path: downloads
class _Translations$downloads$ja extends Translations$downloads$en {
	_Translations$downloads$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get title => 'ダウンロード';
	@override String get active => 'ダウンロード中';
	@override String get completed => '完了';
	@override String get pauseAll => 'すべて一時停止';
	@override String get resumeAll => 'すべて再開';
	@override String get cancelAll => 'すべてキャンセル';
	@override String get noDownloads => 'ダウンロードはありません';
	@override String get deleteConfirm => 'このダウンロードを削除してもよろしいですか？';
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count,
		zero: 'ダウンロードなし',
		other: '${count} 件のダウンロード',
	);
	@override String get queue => 'キュー';
	@override String get offlineFiles => 'オフラインファイル';
	@override String get queueEmpty => 'キューは空です';
	@override String get queueEmptySubtitle => '進行中のダウンロードがここに表示されます';
	@override String get clearCompleted => '完了済みを消去';
	@override String get failedLoadQueue => 'ダウンロードキューを読み込めませんでした';
	@override String get noFiles => 'ダウンロード済みファイルはありません';
	@override String get noMatchingFiles => '一致するダウンロードがありません';
	@override String get deleteFolder => 'フォルダーを削除';
	@override String get emptyFolder => 'フォルダーは空です';
	@override String get batchDownload => '一括ダウンロード';
	@override String get downloadChapter => 'チャプターをダウンロード';
	@override String get downloadStarted => 'ダウンロードを開始しました';
	@override String get deleteDownload => 'ダウンロードを削除';
	@override String get downloadedFilesSubtitle => 'ダウンロードしたエピソードやチャプターはここに表示されます。';
	@override String get couldNotLoadFiles => 'ダウンロード済みファイルを読み込めませんでした';
}

// Path: settings
class _Translations$settings$ja extends Translations$settings$en {
	_Translations$settings$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get title => '設定';
	@override String get general => '一般';
	@override String get appearance => '外観';
	@override String get appearanceSubtitle => 'テーマ、ダークモード、アクセントカラー';
	@override String get player => 'プレーヤー設定';
	@override String get playerSubtitle => 'ジェスチャー、標準画質、スキップ機能';
	@override String get reader => 'リーダー設定';
	@override String get readerSubtitle => '閲覧モード、背景色、拡大率';
	@override String get extensions => '拡張機能';
	@override String get extensionsSubtitle => '外部実行モジュールとネイティブソース';
	@override String get addons => 'アドオン';
	@override String get addonsSubtitle => 'Torrentエンジンとストリーミング連携';
	@override String get downloads => 'ダウンロード設定';
	@override String get downloadsSubtitle => '保存先フォルダ、ファイル名形式';
	@override String get content => 'コンテンツ設定';
	@override String get contentSubtitle => '年齢制限フィルター、18+表示切替';
	@override String get security => 'セキュリティとプライバシー';
	@override String get securitySubtitle => 'PINロック、生体認証、保護機能';
	@override String get tracking => '外部連携と同期';
	@override String get trackingSubtitle => 'AniList、MyAnimeList アカウント連携';
	@override String get backup => 'バックアップと復元';
	@override String get backupSubtitle => 'データのエクスポートとインポート';
	@override String get ui => 'インターフェース';
	@override String get uiSubtitle => 'カードデザイン、レイアウト設定';
	@override String get home => 'ホーム設定';
	@override String get homeSubtitle => 'ホーム画面のセクション表示設定';
	@override String get notifications => '通知設定';
	@override String get notificationsSubtitle => '配信更新通知とお知らせの管理';
	@override String get cache => 'キャッシュ管理';
	@override String get cacheSubtitle => '画像キャッシュと一時ファイルの削除';
	@override String get updates => 'アップデート';
	@override String get updatesSubtitle => '最新バージョンの確認';
	@override String get about => 'ShonenX について';
	@override String get aboutSubtitle => 'バージョン情報、開発者リンク';
	@override String get discordRpc => 'Discord Rich Presence';
	@override String get discordRpcSubtitle => '視聴状況をDiscordに表示';
	@override String get troubleshoot => 'トラブルシューティング';
	@override String get troubleshootSubtitle => '話数不整合の修復ツール';
	@override String get debug => 'デバッグ';
	@override String get debugSubtitle => '通知およびUIコンポーネントのテスト';
	@override String get logs => 'ログ';
	@override String get logsSubtitle => '動作ログの確認・コピー・書き出し';
	@override String get permissions => '権限の管理';
	@override String get permissionsSubtitle => 'アプリに必要な権限の管理';
	@override String get support => 'サポート';
	@override String get dataSync => 'データと同期';
	@override String get misc => 'その他';
	@override String get integrations => '外部連携';
	@override String get advanced => '高度な設定';
	@override String get language => '言語';
	@override String get languageSubtitle => 'アプリの表示言語を選択 (日本語)';
	@override String get systemDefault => 'システムデフォルト';
	@override String get themeMode => 'テーマモード';
	@override String get themeSystem => 'システム準拠';
	@override String get themeLight => 'ライト';
	@override String get themeDark => 'ダーク';
	@override String get amoled => 'AMOLED (完全な黒)';
	@override String get dynamicColor => 'ダイナミックカラー';
	@override String get accentColor => 'アクセントカラー';
	@override String get uiScaling => 'UI倍率';
	@override String get roundness => '角の丸み';
	@override String get adultContent => '18+ 成人向けコンテンツ';
	@override String get titleLanguage => '作品タイトルの優先言語';
	@override String get clearCache => 'キャッシュを削除';
	@override String get cacheCleared => 'キャッシュを削除しました';
	@override String get checkUpdates => 'アップデートを確認';
	@override String version({required String version}) => 'バージョン ${version}';
	@override String get themes => 'テーマ';
	@override String get effects => 'エフェクト';
	@override String get wallpaper => '壁紙';
	@override String get resetDefaults => 'デフォルトに戻す';
	@override String get themeResetSuccess => 'テーマ設定を初期化しました';
	@override String get mode => 'モード';
	@override String get display => 'ディスプレイ';
	@override String get storage => 'ストレージ';
	@override String get location => 'ダウンロード先';
	@override String get filters => 'フィルター';
	@override String get safe => 'セーフ';
	@override String get mixed => '混合';
	@override String get adultOnly => '18+のみ';
	@override String get links => 'リンク';
	@override String get reportIssue => '問題を報告';
	@override String get developer => '開発者';
	@override String get contributors => '貢献者';
	@override String get maxCacheSize => '最大キャッシュサイズ';
	@override String get clearEntireCache => 'キャッシュを完全に消去';
	@override String get supportDevelopment => '開発を支援する';
	@override String get supportDevelopmentSubtitle => 'プロジェクトを存続させ、広告なしで保つためにコーヒーを買ってください！';
	@override String get info => '情報';
	@override String get customize => 'カスタマイズ';
	@override String get advancedSettings => '設定';
	@override String get colorSource => 'カラーソース';
	@override String get colorSourceDynamicNote => 'カラースキームはダイナミックカラーで管理されています。';
	@override String get colorTweaks => 'カラー調整';
	@override String get dynamicColorSubtitle => '壁紙の色を使用します';
	@override String get amoledSubtitle => 'OLED画面でバッテリーを節約します';
	@override String get amoledDisabledWithWallpaper => '背景画像が設定されている間は無効';
	@override String get themeVariantTitle => 'カラーブレンド';
	@override String get themeVariantSubtitle => 'システムの色がパレットにどのように混ぜられるか';
	@override String get themeStyle => 'カラーブレンドスタイル';
	@override String get swapColors => '色を入れ替え';
	@override String get swapColorsSubtitle => 'プライマリとセカンダリの色を入れ替えます';
	@override String get presets => 'プリセット';
	@override String get themePresetsTitle => 'テーマプリセットとギャラリー';
	@override String get themePresetsSubtitle => 'テーマを探索し、JSONプリセットをインポート/エクスポート';
	@override String get exclusiveThemes => '限定テーマ';
	@override String get standardSchemes => '標準カラースキーム';
	@override String get exclusiveSchemes => '限定カラースキーム';
	@override String get topGeneratedSchemes => 'トップ生成スキーム';
	@override String get followSystemLanguage => '端末のシステム言語に従う';
	@override String translationCoverage({required Object percent, required Object translated, required Object total}) => '${percent}% 翻訳済み · ${translated}/${total}';
	@override String get translationCoverageNote => '登録済みのUI文言の翻訳率です。未翻訳の項目は英語で表示されます。一部の画面には未翻訳の文言が残っている場合があります。';
	@override String get immersiveMode => '没入モード';
	@override String get shellCustomizer => 'シェルのカスタマイズ';
	@override String get style => 'スタイル';
	@override String get layout => 'レイアウト';
	@override String get lineHeight => '行間';
}

// Path: tv
class _Translations$tv$ja extends Translations$tv$en {
	_Translations$tv$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get title => 'ShonenX TV';
	@override String get home => 'ホーム';
	@override String get discover => '見つける';
	@override String get library => 'ライブラリ';
	@override String get settings => '設定';
}

// Path: episodes
class _Translations$episodes$ja extends Translations$episodes$en {
	_Translations$episodes$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count,
		zero: 'エピソードなし',
		other: '${count} エピソード',
	);
}

// Path: chapters
class _Translations$chapters$ja extends Translations$chapters$en {
	_Translations$chapters$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count,
		zero: '話数なし',
		other: '${count} 話',
	);
}

// Path: results
class _Translations$results$ja extends Translations$results$en {
	_Translations$results$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count,
		zero: '結果なし',
		other: '${count} 件の結果',
	);
}

// Path: notifications
class _Translations$notifications$ja extends Translations$notifications$en {
	_Translations$notifications$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count,
		zero: '通知なし',
		other: '${count} 件の通知',
	);
	@override String get manageTitle => 'アニメ通知の管理';
	@override String get emptyTitle => '購読はまだありません';
	@override String get emptySubtitle => 'アニメ詳細ページから今後のエピソード通知を直接有効にできます。';
	@override String get upcoming => '近日予定';
	@override String get allSubscriptions => 'すべての購読';
	@override String get followingSeason => 'シーズン全体をフォロー中';
	@override String get followingNextEp => '次のエピソードをフォロー中';
	@override String nextReminder({required String time}) => '次のリマインダー: ${time}';
}

// Path: items
class _Translations$items$ja extends Translations$items$en {
	_Translations$items$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String selected({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count,
		other: '${count} 件選択中',
	);
}

// Path: history
class _Translations$history$ja extends Translations$history$en {
	_Translations$history$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get searchHint => '履歴を検索...';
	@override String get empty => '履歴が見つかりません';
	@override String get selectItems => '項目を選択';
	@override String get selectAll => 'すべて選択';
	@override String get deselectAll => 'すべて選択解除';
	@override String get pickUpWhereYouLeftOff => '前回の続きから再生';
	@override String get selectItemsToDelete => '削除する項目を選択';
	@override String get deleteSelected => '選択した項目を削除';
	@override String get cancelSelection => '選択をキャンセル';
	@override String deletedCount({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count,
		other: '履歴から${count}件を削除しました',
	);
	@override String get removed => '履歴から削除しました';
	@override String get openDetails => '詳細を開く（再生しない）';
	@override String get failedLoad => '履歴を読み込めませんでした';
	@override String get noMatchingItems => '一致する履歴がありません';
}

// Path: ui
class _Translations$ui$ja extends Translations$ui$en {
	_Translations$ui$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get settingsExperimental => '実験的';
	@override String get settingsLayoutMotion => 'レイアウトとモーション';
	@override String get settingsLayoutMotionSubtitle => '全体のサイズとシートのモーション — テーマカラーは「外観」にあります';
	@override String get settingsHomeScreen => 'ホーム画面';
	@override String get settingsMediaCards => 'メディアカード';
	@override String get settingsEpisodes => 'エピソード';
	@override String get settingsNavigationBar => 'ナビゲーションバー';
	@override String get settingsExperimentalTvTitle => '実験的なTV / 新しいUI';
	@override String get settingsExperimentalTvSubtitle => 'D-pad、リモコン、キーボード操作向けに作られたシネマティックで空間的なインターフェース';
	@override String get settingsSizingTitle => 'サイズと角丸';
	@override String get settingsSizingSubtitle => '角丸半径、ウィジェットの倍率、文字の倍率を調整します';
	@override String get settingsSheetPhysicsTitle => 'シートの物理';
	@override String get settingsSheetPhysicsSubtitle => 'ボトムシートのモーション物理を調整します';
	@override String get settingsSheetPhysicsHammer => 'ハンマー';
	@override String get settingsSheetPhysicsSlideUp => '上にスライド';
	@override String get settingsHeaderStyleTitle => 'ヘッダースタイル';
	@override String get settingsHeaderStyleSubtitle => 'ホームヘッダーのレイアウトを選択';
	@override String get settingsCardStyleTitle => 'カードスタイル';
	@override String get settingsCardStyleSubtitle => 'ホームと発見のメディアカードのスタイル';
	@override String get settingsContinueWatchingTitle => '続きから再生スタイル';
	@override String get settingsContinueWatchingSubtitle => '続きから再生行のカードのスタイル';
	@override String get settingsContinueReadingTitle => '続きから読むスタイル';
	@override String get settingsContinueReadingSubtitle => '続きから読む行のカードのスタイル';
	@override String get settingsEpisodeViewTitle => 'エピソード / 章のレイアウト';
	@override String get settingsEpisodeViewSubtitle => 'エピソード一覧の既定の表示モード';
	@override String get settingsNavBarTitle => 'ナビゲーションバースタイル';
	@override String get settingsNavBarSubtitle => 'ボトムナビゲーションバーのスタイル';
}

// Path: about
class _Translations$about$ja extends Translations$about$en {
	_Translations$about$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get checkUpdatesSubtitle => 'アップデート設定とプレリリース設定';
	@override String get githubSubtitle => 'ソースコードとリリース';
	@override String get discordSubtitle => 'コミュニティに参加する';
	@override String get reportIssueSubtitle => 'バグを見つけましたか？お知らせください';
	@override String get loadingContributors => 'コントリビューターを読み込み中...';
	@override String get failedContributors => 'コントリビューターの読み込みに失敗しました';
	@override String contributionsCount({required String count}) => '${count} 件の貢献';
}

// Path: addons
class _Translations$addons$ja extends Translations$addons$en {
	_Translations$addons$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get updatesAvailable => 'アドオンのアップデートがあります。';
	@override String get upToDate => 'すべてのアドオンは最新です。';
	@override String checkFailed({required String error}) => 'アップデート確認に失敗しました: ${error}';
	@override String get downloadInProgress => 'ダウンロード中...';
	@override String installFailed({required String name, required String error}) => '${name} のインストールに失敗しました: ${error}';
	@override String updateAvailableDialog({required String name}) => '${name} のアップデートが利用可能です。';
	@override String installedActiveDialog({required String name}) => '${name} はインストール済みで有効です。';
	@override String get actionUpdate => '更新';
	@override String get actionUninstall => 'アンインストール';
	@override String get actionInstall => 'インストール';
	@override String get actionInstalled => 'インストール済み';
	@override String updateFailed({required String name, required String error}) => '${name} の更新に失敗しました: ${error}';
	@override String uninstalled({required String name}) => '${name} をアンインストールしました';
	@override String uninstallFailed({required String name, required String error}) => '${name} のアンインストールに失敗しました: ${error}';
	@override String get availableSection => '利用可能なアドオン';
	@override String get noneRegistered => '登録されているアドオンはありません。';
	@override String get maintenanceSection => 'メンテナンス';
	@override String get checkUpdatesSubtitle => 'インストール済みアドオンの新しいバージョンを確認';
}

// Path: cache
class _Translations$cache$ja extends Translations$cache$en {
	_Translations$cache$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get storageUsage => 'ストレージ使用量';
	@override String usedOutOf({required String total, required String used}) => '${total} 中 ${used} MB 使用中';
	@override String get isarActive => 'Isar データベースストレージが有効';
	@override String get sectionTitle => 'キャッシュ設定';
	@override String get enableHttp => 'HTTP キャッシュを有効にする';
	@override String get enableHttpSubtitle => 'ネットワーク応答をキャッシュして読み込みを高速化し、通信量を節約します。';
	@override String get bypassTitle => 'キャッシュをバイパス（強制更新）';
	@override String get bypassSubtitle => 'キャッシュされた結果を無視して常にネットワークから取得します。';
	@override String get globalActions => 'グローバル操作';
	@override String get clearEntireSubtitle => 'キャッシュされたすべてのファイルとネットワークログを削除します。';
}

// Path: content
class _Translations$content$ja extends Translations$content$en {
	_Translations$content$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get episodeMetadata => 'エピソードメタデータ';
	@override String get episodeMetadataProvider => 'エピソードメタデータプロバイダー';
	@override String get availableProviders => '利用可能なプロバイダー';
	@override String get availableProvidersSubtitle => 'エピソードのタイトルやサムネイルを補完するプロバイダーを選択します。';
	@override String get providerAutoTitle => '自動（推奨）';
	@override String get providerTenraiSubtitle => 'MyAnimeList の公式タイトル・放送日・サムネイル';
	@override String get providerKitsuSubtitle => 'コミュニティのタイトル・あらすじ・プレビューサムネイル';
	@override String get providerAnizipSubtitle => 'AniList / MAL からの高速タイトル＆あらすじ';
	@override String get providerDisabled => '無効';
	@override String get providerDisabledSubtitle => '外部メタデータなしの生のストリームタイトル';
}

// Path: permissions
class _Translations$permissions$ja extends Translations$permissions$en {
	_Translations$permissions$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get systemSection => 'システム権限';
	@override String get checking => '確認中...';
	@override String get granted => '許可済み';
	@override String get denied => '拒否';
	@override String get deniedLocked => '拒否（ロック）';
	@override String get restricted => '制限付き';
	@override String get notifSubtitle => 'プッシュ通知とエピソード配信リマインダー';
	@override String get batteryTitle => 'バッテリー最適化を無視';
	@override String get batterySubtitle => 'バックグラウンドでもダウンロードを継続します';
	@override String get exactAlarmsTitle => '正確なアラーム (Android 12+)';
	@override String get exactAlarmsSubtitle => 'システムの遅延なく正確な放送リマインダーを設定します';
	@override String get storageLegacyTitle => 'ストレージ (Android 10 以下)';
	@override String get storageLegacySubtitle => '古い Android バージョンでダウンロードを保存します';
	@override String get manageStorageTitle => '外部ストレージの管理 (Android 11+)';
	@override String get manageStorageSubtitle => 'デバイス内のカスタムディレクトリにダウンロードを保存します';
	@override String get permanentlyDeniedNote => '権限が恒久的に拒否されている場合、タップするとアプリ設定が開き手動で許可できます。';
}

// Path: source
class _Translations$source$ja extends Translations$source$en {
	_Translations$source$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String settingsTitle({required String name}) => '${name} の設定';
	@override String get settingsCfInactive => '無効（アプリ内 Cloudflare バイパスが有効です）';
	@override String get settingsDefault => 'デフォルト';
	@override String get settingsCfDisableHint => 'カスタムプロキシを使うには「アプリ内 Cloudflare バイパス」を無効にしてください。';
	@override String get settingsMinOneOption => '少なくとも1つのオプションを選択する必要があります。';
	@override String get noSources => '利用可能なソースがありません';
	@override String get switchSource => 'ソースを切り替え';
	@override String get changeSource => 'ソースを変更';
	@override String get fixMatch => '一致を修正';
	@override String get noMatches => '一致する項目がありません。';
	@override String get unableOpenWebsite => 'ウェブサイトを開けません';
	@override String get retrySource => 'ソースを再試行';
	@override String get searchSource => 'ソース内を検索';
	@override String get failedLoadSources => 'ソースを読み込めませんでした';
	@override String get selectSource => 'ソースを選択';
	@override String get selectSources => 'ソースを選択';
	@override String get loadingSources => 'ソースを読み込み中…';
	@override String get searchSources => 'ソースを検索…';
}

// Path: updates
class _Translations$updates$ja extends Translations$updates$en {
	_Translations$updates$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get latestVersion => '最新バージョンを使用しています！';
	@override String get linuxSection => 'Linux インストールとアップデーター';
	@override String get linuxOpenTitle => 'Linux アップデートマネージャーを開く';
	@override String get linuxOpenSubtitle => '対話型インストーラー、カスタムリポ/アイコン設定、ライブターミナル出力';
	@override String get checkNow => '今すぐ確認';
	@override String get checkNowSubtitle => 'GitHub から最新リリースを直接取得します';
	@override String get checkButton => '確認';
	@override String get preferences => '設定';
	@override String get includePrerelease => 'プレリリースを含める';
	@override String get includePrereleaseSubtitle => 'GitHub でプレリリースとしてマークされた早期ビルドを受け取ります';
	@override String get autoCheck => '起動時に自動確認';
	@override String get autoCheckSubtitle => 'アプリ起動時に自動でアップデートを確認します';
	@override String get browseReleases => 'リリース一覧';
	@override String get browseReleasesSubtitle => 'リリースをタップして変更履歴とダウンロードオプションを表示';
	@override String get loadFailed => 'リリースの読み込みに失敗しました。';
	@override String get noneFound => 'リリースが見つかりません。';
}

// Path: backup
class _Translations$backup$ja extends Translations$backup$en {
	_Translations$backup$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get selectAtLeastOne => 'エクスポートするカテゴリを1つ以上選択してください';
	@override String get saveDialogTitle => 'バックアップを保存';
	@override String get saved => 'バックアップを保存しました';
	@override String exportFailed({required String error}) => 'エクスポートに失敗しました: ${error}';
	@override String get fileEmpty => 'バックアップファイルが空です';
	@override String get noValidData => '有効なバックアップデータが見つかりません';
	@override String invalidFile({required String error}) => '無効なバックアップファイル: ${error}';
	@override String get restoreSection => '復元';
	@override String get restoreSectionSubtitle => '以前にエクスポートしたバックアップファイルからデータをインポート';
	@override String get restoreFromFile => 'ファイルから復元';
	@override String get restoreFromFileSubtitle => '確認して復元する .json バックアップファイルを選択';
	@override String get exportSection => 'エクスポート';
	@override String get exportSectionSubtitle => 'バックアップファイルに含める項目を選択';
	@override String localRecordsCount({required String count}) => '${count} 件のローカル記録';
	@override String get exporting => 'エクスポート中…';
	@override String get saveBackup => 'バックアップを保存';
	@override String get shareBackup => 'バックアップを共有';
	@override String get importPreviewTitle => 'インポートプレビュー';
	@override String get restoredSuccess => 'バックアップを正常に復元しました';
	@override String importFailed({required String error}) => 'インポートに失敗しました: ${error}';
	@override String get importWarning => 'インポートすると、選択したカテゴリの既存データが置き換わります。';
	@override String get categoriesSection => 'カテゴリ';
	@override String get confirmImport => 'インポートを確定';
	@override String get importing => 'インポート中…';
	@override String categoriesSelected({required String count}) => '${count} 個のカテゴリを選択';
	@override String itemsReplace({required String incoming, required String existing}) => '${incoming} 件 → 既存 ${existing} 件を置換';
	@override String itemsCount({required String count}) => '${count} 件';
}

// Path: download
class _Translations$download$ja extends Translations$download$en {
	_Translations$download$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get organizationSection => '整理';
	@override String get createSubfolders => 'アニメごとのフォルダを作成';
	@override String get createSubfoldersSubtitle => 'アニメタイトル名のフォルダ内にエピソードをまとめます';
	@override String get fileNameFormat => 'ファイル名の形式';
	@override String previewFormat({required String preview}) => '↳ プレビュー: ${preview}';
	@override String get networkSection => 'ネットワークと連携';
	@override String get wifiOnly => 'Wi-Fi 接続時のみダウンロード';
	@override String get wifiOnlySubtitle => 'モバイルデータ通信時はダウンロードを一時停止します';
	@override String get useOneDm => '外部ダウンローダー (1DM) を使用';
	@override String get useOneDmSubtitle => '内蔵エンジンの代わりに外部アプリへリンクを送信します';
	@override String get oneDmNotInstalled => '1DM がインストールされていません。Android 向けの高速マルチスレッドダウンローダーです。';
	@override String get whatIsOneDm => '1DM とは？';
	@override String get aboutOneDmTitle => '1DM ダウンローダーについて';
	@override String get aboutOneDmBody => '1DM は最大32並列接続・バックグラウンドダウンロード・エラー復旧に対応した人気の Android 向けダウンローダーです。\n\nインストールされている場合、ShonenX から直接 1DM へダウンロードを送信できます。';
	@override String get getOnPlayStore => 'Play ストアで入手';
	@override String get performanceSection => 'パフォーマンス調整';
	@override String get maxQueue => '最大キュー（同時ダウンロード数）';
	@override String get maxQueueSubtitle => '同時にアクティブにできる最大ダウンロード数';
	@override String get maxSegments => '最大同時セグメント数 (HLS)';
	@override String get maxSegmentsSubtitle => 'ストリームセグメント用の並列スレッド数';
	@override String get remuxerPref => 'HLS リマクサー設定';
	@override String get locationChanged => 'ダウンロード先を変更しました。';
	@override String get reviewFilesTitle => '移動するファイルを確認';
	@override String movingTo({required String path}) => '移動先:\n${path}';
	@override String selectedOfTotal({required String total, required String selected}) => '${total} 件中 ${selected} 件を選択';
	@override String movedFiles({required String count}) => '${count} 個のファイルを移動し、保存先を更新しました。';
	@override String moveSelectedBtn({required String count}) => '選択した ${count} 件を移動して保存先を変更';
	@override String get changedLocationOnly => 'ファイルを移動せずに保存先を変更しました。';
	@override String get changeLocationOnlyBtn => '保存先のみ変更（移動しない）';
}

// Path: security
class _Translations$security$ja extends Translations$security$en {
	_Translations$security$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get appLockActive => 'アプリロックが有効です';
	@override String get appLockDisabled => 'アプリロックは無効です';
	@override String get protectedPinBio => 'PIN と生体認証で保護されています';
	@override String get protectedPin => '4桁の PIN で保護されています';
	@override String get setupPinPrompt => 'データを保護するために PIN を設定してください。';
	@override String get appLockSection => 'アプリロック';
	@override String get enableAppLock => 'アプリロックを有効にする';
	@override String get enableAppLockSubtitle => 'ShonenX を開くときに認証を要求します';
	@override String get disableAppLock => 'アプリロックを無効にする';
	@override String get disableAppLockSubtitle => 'アプリロックを解除するには PIN を入力してください';
	@override String get changePin => 'PIN を変更';
	@override String get changePinSubtitle => '4桁のセキュリティ PIN を更新します';
	@override String get pinUpdated => 'PIN を更新しました';
	@override String get biometricUnlock => '生体認証ロック解除';
	@override String get confirmBiometricsReason => 'ロック解除を有効にするため生体認証を確認してください';
	@override String get autoPromptBiometrics => '生体認証を自動表示';
	@override String get autoPromptBiometricsSubtitle => 'アプリ起動時にすぐ認証画面を表示します';
	@override String get autoLockTimeout => '自動ロックまでの時間';
	@override String get privacySection => 'プライバシー';
	@override String get incognitoMode => 'シークレットモード';
	@override String get incognitoSubtitle => '視聴履歴・閲覧履歴・クラウド同期を一時停止します';
	@override String get incognitoSheetHeading => 'プライベート視聴・閲覧';
	@override String get incognitoSheetBody => 'シークレットモードでは、視聴・閲覧履歴の保存や接続済みトラッカーへの同期を行いません。';
	@override String get incognitoSheetPauseNote => '無効にするまで履歴とクラウドトラッカーの更新は一時停止されます。';
	@override String get incognitoSheetFooter => 'トラッカーアカウントや既存の履歴は保持されます。オフにすると通常の同期が再開します。';
	@override String get networkDnsSection => 'ネットワークと DNS';
	@override String get dohTitle => 'DNS over HTTPS (DoH)';
	@override String get actionsSection => '操作';
	@override String get lockNow => '今すぐアプリをロック';
	@override String get lockNowSubtitle => 'セキュリティを確認するため即座にロックします';
	@override String get resetTitle => 'セキュリティ設定をリセット';
	@override String get resetSubtitle => 'PIN を消去し、すべてのロック設定を削除します';
	@override String get resetConfirmMessage => 'PIN を削除してアプリロックを無効にします。よろしいですか？';
	@override String get settingsResetSnack => 'セキュリティ設定をリセットしました';
	@override String get dohSheetHeading => '暗号化された DNS ルックアップ';
	@override String get dohSheetBody => 'DNS over HTTPS (DoH) は HTTPS 経由でドメイン問い合わせを暗号化し、ISP による監視や検閲を防ぎます。デフォルトでは Cloudflare DNS (1.1.1.1) を使用します。';
	@override String get dohCloudflareNote => '• Cloudflare: 高速・ノーログ DNS (1.1.1.1 & 1.0.0.1)';
	@override String get dohGoogleNote => '• Google: 高信頼のグローバルリゾルバ (8.8.8.8 & 8.8.4.4)';
	@override String get dohSystemNote => '• システム: DoH を使用せずデバイスの標準 DNS を使用';
	@override String get dnsCacheFlushed => 'DNS キャッシュをフラッシュしました';
	@override String get testingDns => 'テスト中...';
	@override String get testDns => 'DNS 名前解決をテスト';
	@override String get flushDnsCache => 'DNS キャッシュを消去';
	@override String get testFailed => 'テスト失敗';
	@override String resolvedTo({required String addresses}) => '解決先: ${addresses}';
}

// Path: discord
class _Translations$discord$ja extends Translations$discord$en {
	_Translations$discord$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get editIdleTitle => 'アイドル時の RPC ステータス設定';
	@override String get activityName => 'アクティビティ名';
	@override String get detailsSubtitle => '詳細 / サブタイトル';
	@override String get saveChanges => '変更を保存';
	@override String get disconnectTitle => 'Discord アカウントの連携解除';
	@override String get disconnectMessage => 'Discord アカウントの連携を解除しますか？保存されたトークンは削除されます。';
	@override String get disconnectAction => '切断';
	@override String get userFallback => 'Discord ユーザー';
	@override String get activeSynced => '有効・同期済み';
	@override String get connected => '接続済み';
	@override String get refreshProfile => 'プロフィールを更新';
	@override String get richPresenceTitle => 'Discord Rich Presence';
	@override String get shareActivity => '視聴・閲覧アクティビティを共有します';
	@override String get desktopAutoConnectNote => 'デスクトップでは起動中の Discord アプリと自動接続されます。トークンでのログインは任意です（モバイル向け）。';
	@override String get signInButton => 'Discord アカウントでサインイン';
	@override String get presenceControl => 'プレゼンス制御';
	@override String get enableRpc => 'Discord RPC を有効にする';
	@override String get enableRpcSubtitle => 'アニメ視聴やマンガ閲覧のアクティビティを配信します';
	@override String get activityBroadcasting => 'アクティビティ配信';
	@override String get showDetailsActivity => '詳細画面のアクティビティを表示';
	@override String showDetailsActivitySubtitle({required String title}) => '詳細閲覧時に「${title} を閲覧中」と表示します';
	@override String get showPlayerActivity => '動画プレーヤーのアクティビティを表示';
	@override String get showPlayerActivitySubtitle => '再生中に「エピソード X を視聴中」と表示します';
	@override String get showReaderActivity => 'マンガリーダーのアクティビティを表示';
	@override String get showReaderActivitySubtitle => '読書中に「第 X 話を閲覧中」と表示します';
	@override String get presenceCustomization => 'プレゼンスのカスタマイズ';
	@override String get idleActivityStatus => 'アイドル時のステータス';
	@override String get showEpisodeNumbers => 'エピソード/話数を表示';
	@override String get showEpisodeNumbersSubtitle => '現在のエピソードまたはチャプター番号を含めます';
	@override String get showProgress => '視聴・閲覧の進捗を表示';
	@override String get showProgressSubtitle => '経過時間とページの進捗を表示します';
	@override String get showMediaImages => 'メディアのカバー画像を表示';
	@override String get showMediaImagesSubtitle => 'Discord にアニメ/マンガのポスターを表示します';
	@override String get showViewButtons => '表示ボタンを表示';
	@override String get showViewButtonsSubtitle => 'AniList ページへのクリック可能なボタンを追加します';
}

// Path: extensions
class _Translations$extensions$ja extends Translations$extensions$en {
	_Translations$extensions$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get sourcesTitle => 'ソース';
	@override String get catalogsSubtitle => '拡張機能とカタログ';
	@override String get allEngines => 'すべてのエンジン';
	@override String get allLanguages => 'すべての言語';
	@override String installedCount({required String count}) => 'インストール済み (${count})';
	@override String getExtensionsCount({required String count}) => '拡張機能を入手 (${count})';
	@override String get addonsTooltip => 'アドオン (TorrServer)';
	@override String get testTooltip => '拡張機能をテスト';
	@override String get guideTooltip => '拡張機能ガイド';
	@override String get searchHint => '拡張機能を検索...';
	@override String get manageEngines => 'エンジン管理';
	@override String get manageRepos => 'リポジトリ管理';
	@override String get manageEnginesTitle => '拡張機能エンジンの管理';
	@override String get manageEnginesDesc => '外部拡張機能ランタイムエンジンの有効/無効を切り替えます。有効なエンジンはカタログに表示されます。';
	@override String get engineMangayomiDesc => 'アニメ・マンガ拡張機能用の外部ランタイムエンジン';
	@override String get engineAniyomiDesc => 'マンガ・アニメ拡張機能用の外部ランタイムエンジン';
	@override String get engineCloudStreamDesc => '動画ストリーミング拡張機能用の外部ランタイムエンジン';
	@override String get engineKotatsuDesc => 'マンガ閲覧拡張機能用の外部ランタイムエンジン';
	@override String get engineSoraDesc => '小説・アニメ拡張機能用の外部ランタイムエンジン';
	@override String get setupRuntime => 'ランタイムの設定';
	@override String get filterExtensions => '拡張機能を絞り込む';
	@override String get allRepositories => 'すべてのリポジトリ';
	@override String get addRepository => 'リポジトリを追加';
	@override String get removeRepository => 'リポジトリを削除';
	@override String get refreshRepository => 'リポジトリを更新';
	@override String get failedLoad => '拡張機能を読み込めませんでした';
	@override String get sourceSettings => 'ソース設定';
	@override String get updateAll => 'すべて更新';
	@override String get installAll => 'すべてインストール';
	@override String get manageExtensions => '拡張機能を管理';
	@override String get noInstalled => '拡張機能がインストールされていません';
	@override String get extensionRuntime => '拡張機能ランタイム';
	@override String get language => '言語';
	@override String get checkForUpdates => 'アップデートを確認';
}

// Path: troubleshoot
class _Translations$troubleshoot$ja extends Translations$troubleshoot$en {
	_Translations$troubleshoot$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get intro => '再生の不具合、スクレイパーの停止、同期ずれ、設定の破損などが起きた場合に使用してください。';
	@override String get storageCacheSection => 'ストレージとキャッシュ';
	@override String get cleanIncompleteDownloads => '未完了のダウンロードを削除';
	@override String cleanIncompleteDownloadsSubtitle({required String count}) => '${count} 件の未完了タスクと不要な一時ファイルを確認して削除します';
	@override String get noUnfinishedDownloads => '未完了のダウンロードや不要な一時ファイルは見つかりませんでした。';
	@override String get reviewUnfinishedTitle => '未完了のダウンロードを確認';
	@override String get reviewUnfinishedDesc => '完全に削除する未完了タスクや一時フォルダを選択してください。';
	@override String cleanUpBtn({required String count}) => '削除 (${count})';
	@override String cleanedUpSnack({required String count}) => '${count} 件の項目を削除しました。';
	@override String get clearImageCache => '画像・ポスターキャッシュを削除';
	@override String get clearImageCacheSubtitle => 'メモリとディスクからカバー画像と一時ファイルを削除します';
	@override String get imageCachePurged => '画像・ポスターキャッシュを削除しました。';
	@override String get flushScraperCache => 'スクレイパーキャッシュを消去';
	@override String flushScraperCacheSubtitle({required String count}) => '${count} 件の一時的な応答とストリームリンクを削除します';
	@override String get scraperCacheFlushed => 'スクレイパーキャッシュを消去しました。';
	@override String get matchingScrapersSection => 'マッチングとスクレイパー';
	@override String get clearMediaMappings => 'すべてのメディアマッピングを削除';
	@override String clearMediaMappingsSubtitle({required String count}) => '${count} 件の優先ソースと手動マッチをリセットします';
	@override String get clearMediaMappingsNote => '拡張機能更新後の「エピソードが見つかりません」を修正し、次回アクセス時に自動再マッチを強制します。';
	@override String get clearMediaMappingsDialogTitle => 'メディアマッピングを削除しますか？';
	@override String clearMediaMappingsDialogBody({required String count}) => '保存されている ${count} 件の優先ソースと手動マッチが削除されます。';
	@override String get libraryNotAffected => 'ライブラリのブックマーク、視聴履歴、トラッキング進捗には影響しません。';
	@override String get mappingsCleared => 'メディアマッピングを削除しました。';
	@override String get extensionsReposSection => '拡張機能とリポジトリ';
	@override String get clearAllReposTitle => 'すべての拡張機能リポジトリを削除';
	@override String get clearAllReposSubtitle => 'Aniyomi / Mangayomi / CloudStream / Kotatsu / Sora のリポジトリ URL をすべて削除します';
	@override String get clearAllReposDialogTitle => 'すべてのリポジトリを削除しますか？';
	@override String get clearAllReposDialogBody => '追加されたすべてのリポジトリ URL を削除します。\n\nインストール済みの拡張機能はアンインストールするまで残ります。';
	@override String get clearAllBtn => 'すべて削除';
	@override String get allReposCleared => 'すべての拡張機能リポジトリを削除しました。';
	@override String get uninstallAllExtTitle => 'すべての拡張機能をアンインストール';
	@override String get uninstallAllExtSubtitle => '破損したビルドを修復するため全エンジンの拡張プラグインをアンインストールします';
	@override String get uninstallAllExtDialogTitle => 'すべての拡張機能をアンインストールしますか？';
	@override String get uninstallAllExtDialogBody => 'すべてのエンジンからインストール済み拡張プラグインを削除します。\n\n古い・破損した拡張機能によるクラッシュを修復します。';
	@override String get uninstallAllBtn => 'すべてアンインストール';
	@override String get allExtUninstalled => 'すべての拡張機能をアンインストールしました。';
	@override String get resetExtCacheTitle => '拡張機能のキャッシュと設定をリセット';
	@override String get resetExtCacheSubtitle => 'カスタムソース設定やキャッシュを削除し、エンジンを再読み込みします';
	@override String get resetExtCacheDialogTitle => '拡張機能のキャッシュと設定をリセットしますか？';
	@override String get resetExtCacheDialogBody => '拡張機能ごとの設定、ソース設定、キャッシュ済みメタデータをリセットし、マネージャーを再読み込みします。';
	@override String get extCacheResetSnack => '拡張機能のキャッシュと設定をリセットしました。';
	@override String get syncTrackingSection => '同期とトラッキング';
	@override String get resetTrackerBridges => 'トラッカー連携ブリッジをリセット';
	@override String resetTrackerBridgesSubtitle({required String count}) => '${count} 件のキャッシュ済み AniList-MAL ID ペアを削除します';
	@override String get clearTrackerBridgesDialogTitle => 'トラッカー連携ブリッジを削除しますか？';
	@override String get trackerBridgesCleared => 'トラッカー連携ブリッジを削除しました。';
	@override String get authAccountsSection => '認証とアカウント';
	@override String get resetAuthTitle => '認証データをリセット';
	@override String get resetAuthSubtitle => 'ログアウトして保存されたすべての認証情報を消去します';
	@override String get resetAuthDialogTitle => '認証データをリセットしますか？';
	@override String get resetAuthDialogLead => 'すべての連携アカウントからサインアウトし、保存されたトークンを削除します:';
	@override String get resetAuthDialogList => '• トラッカーアカウント (AniList, MyAnimeList, Kitsu, SIMKL)\n• Discord Rich Presence 連携\n• Commentum ディスカッションセッション';
	@override String get localDataSafeNote => 'ローカルのブックマーク、視聴履歴、ダウンロードには影響しません。';
	@override String get resetAuthBtn => '認証をリセット';
	@override String get authClearedSnack => 'すべての認証トークンを消去し、サインアウトしました。';
	@override String get dataMgmtSection => 'データ管理とリセット';
	@override String get clearDataSelectiveTitle => 'アプリデータを削除（選択式）';
	@override String get clearDataSelectiveSubtitle => '履歴、ブックマーク、キャッシュ、マッピングを選択して削除または全消去します';
	@override String get selectCategoriesToPurge => '削除するデータカテゴリを選択:';
	@override String get confirmDataWipeTitle => 'データ消去を確認しますか？';
	@override String confirmDataWipeBody({required String count}) => '選択した ${count} 個のカテゴリを完全に削除します。この操作は取り消せません。';
	@override String get wipeSelectedBtn => '選択項目を消去';
	@override String wipeSelectedCountBtn({required String count}) => '選択項目を消去 (${count})';
	@override String purgedCategoriesSnack({required String count}) => '選択した ${count} 個のデータカテゴリを削除しました。';
	@override String get resetAppSettingsTitle => 'アプリ設定をデフォルトに戻す';
	@override String get resetAppSettingsSubtitle => '保存データに影響せず、プレーヤー・UI・拡張機能の設定を初期化します';
	@override String get resetAppSettingsDialogTitle => 'アプリ設定をリセットしますか？';
	@override String get resetAppSettingsDialogBody => 'プレーヤー、UIテーマ、拡張機能、コンテンツ設定をすべて初期状態に戻します。\n\nブックマーク、履歴、ダウンロードは保持されます。';
	@override String get resetSettingsBtn => '設定をリセット';
	@override String get settingsRestoredSnack => 'アプリ設定をデフォルトに戻しました。';
	@override String get catHistory => '視聴・閲覧履歴';
	@override String catHistorySub({required String count}) => '${count} 件の履歴';
	@override String get catLibrary => 'ライブラリとブックマーク';
	@override String catLibrarySub({required String count}) => 'ライブラリに ${count} 件の保存済み作品';
	@override String get catCache => 'スクレイパー・ネットワークキャッシュ';
	@override String catCacheSub({required String count}) => '${count} 件のキャッシュ済み API 応答とリンク';
	@override String get catMappings => 'メディア・ソースマッピング';
	@override String catMappingsSub({required String count}) => '${count} 件の優先ソースと手動マッチ';
	@override String get catBridges => 'トラッカー連携ブリッジ';
	@override String catBridgesSub({required String count}) => '${count} 件の AniList-MAL ID マッピング';
	@override String get catDownloads => '未完了のダウンロードと一時ファイル';
	@override String catDownloadsSub({required String count}) => '${count} 件の保留中ダウンロードと一時ファイル';
	@override String catAuthSub({required String count}) => '${count} 件の保存済みトークン (AniList, MAL, Kitsu, Discord)';
	@override String get catSettings => 'アプリ設定とプリファレンス';
	@override String get catSettingsSub => 'プレーヤー、UI、拡張機能の設定をすべて初期値にリセットします';
}

// Path: appearance
class _Translations$appearance$ja extends Translations$appearance$en {
	_Translations$appearance$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get globalUiTitle => 'グローバル UI カスタマイズ';
	@override String get borderRoundness => '角の丸み';
	@override String get borderRoundnessSubtitle => 'アプリ全体の角の丸み';
	@override String get fontScale => 'フォント倍率';
	@override String get fontScaleSubtitle => 'テキストサイズを全体的に拡大・縮小';
	@override String get widgetScale => 'ウィジェット倍率';
	@override String get widgetScaleSubtitle => 'メディアカードとナビゲーションバーを拡大・縮小';
	@override String get primaryText => 'メインテキスト';
	@override String get secondaryText => 'サブテキスト';
}

// Path: picker
class _Translations$picker$ja extends Translations$picker$en {
	_Translations$picker$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get displayOptions => '表示オプション';
	@override String get cardStylePreset => 'カードスタイルプリセット';
	@override String get continueWatchingPreset => '視聴中カードスタイルプリセット';
	@override String get continueReadingPreset => '読書中カードスタイルプリセット';
	@override String get ratingsChip => '評価';
	@override String get releaseYearChip => '公開年';
	@override String get wideModeChip => 'ワイドモード';
	@override String get portraitModeChip => '縦長モード';
}

// Path: card
class _Translations$card$ja extends Translations$card$en {
	_Translations$card$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get styleClassicDesc => 'メタデータ付きのクラシックなポスター表示';
	@override String get styleMinimalDesc => '枠なしのシンプルなポスターカード';
	@override String get styleExpressiveDesc => 'バッジが際立つゆとりのあるデザイン';
	@override String get styleMaterialDesc => '角丸の Material カードスタイル';
	@override String get styleCinematicDesc => '全面シネマティック横長ビュー';
	@override String get styleNeonDesc => '鮮やかに光るアクセント枠';
	@override String get styleCompactDesc => '高密度表示向けのコンパクトなレイアウト';
	@override String get styleEditorialDesc => '余白を活かした雑誌風デザイン';
	@override String get styleWideBannerDesc => 'ワイドな横長バナーカード';
}

// Path: episode
class _Translations$episode$ja extends Translations$episode$en {
	_Translations$episode$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get modeTitle => 'エピソード表示モード';
	@override String get modePreset => 'エピソード表示プリセット';
	@override String get modeClassicDesc => 'サムネイルとタイトル付きの詳細リスト';
	@override String get modeGridDesc => 'エピソード番号付きのサムネイルグリッド';
	@override String get modeBoxDesc => 'コンパクトな番号ボックス（長編アニメに最適）';
	@override String get modeCompactDesc => 'サムネイルなしのすっきりしたテキスト行で高速閲覧';
	@override String get modeCoverDesc => 'サムネイルと詳細付きのワイドな横長カード';
}

// Path: header
class _Translations$header$ja extends Translations$header$en {
	_Translations$header$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get styleTitle => 'ホームヘッダースタイル';
	@override String get stylePreset => 'ヘッダーレイアウトプリセット';
	@override String get styleClassicDesc => 'バランスの取れたアバターと挨拶';
	@override String get styleMinimalDesc => 'コンパクトな1行レイアウト';
	@override String get styleMaterialDesc => 'セグメント化されたピル型レイアウト';
	@override String get styleProminentDesc => '表現豊かなヒーローレイアウト';
	@override String get styleDockedDesc => 'シームレスな横並び TV レイアウト';
}

// Path: presets
class _Translations$presets$ja extends Translations$presets$en {
	_Translations$presets$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get galleryTitle => 'プリセットギャラリー';
	@override String curatedCount({required String count}) => '公式 (${count})';
	@override String customCount({required String count}) => 'カスタム (${count})';
	@override String get builtInHeader => '内蔵テーマ';
	@override String get customHeader => 'カスタムテーマ';
	@override String loadedSnack({required String name}) => 'プリセットを読み込みました: ${name}';
	@override String get noCustomTitle => 'カスタムプリセットはまだありません';
	@override String get noCustomSubtitle => '上の「現在の設定を保存」を使うか、コミュニティの .json テーマをインポートしてください。';
	@override String get snapshotCurrent => '現在を保存';
	@override String get importJson => 'JSON をインポート';
	@override String get exportTheme => 'エクスポート';
	@override String get exportPresetTitle => 'プリセット JSON をエクスポート';
	@override String get exportCurrentTitle => '現在のテーマをエクスポート';
	@override String exportPresetPrompt({required String name}) => '「${name}」をクリップボードにエクスポートする前にメタデータを編集:';
	@override String get exportCurrentPrompt => '現在のテーマ設定をクリップボードにエクスポートする前にメタデータを編集:';
	@override String get presetName => 'プリセット名';
	@override String get authorCreator => '作成者';
	@override String get description => '説明';
	@override String get copyJson => 'JSON をコピー';
	@override String copiedSnack({required String author, required String name}) => '${author} の「${name}」JSON をコピーしました！';
	@override String get importTitle => 'テーマをインポート (.json)';
	@override String get pasteBelow => '以下に ShonenX テーマの JSON コードを貼り付けてください:';
	@override String get pasteClipboard => '貼り付け';
	@override String get saveOnly => '保存のみ';
	@override String get installApply => 'インストールして適用';
	@override String savedNotApplied({required String name}) => '「${name}」をカスタムテーマに保存しました（未適用）。';
	@override String installedApplied({required String name}) => '「${name}」をインストールして適用しました！';
	@override String invalidJson({required String error}) => '無効な JSON 形式です: ${error}';
	@override String get snapshotTitle => '現在のテーマを保存';
	@override String get saveSnapshot => '保存';
	@override String savedSnapshotSnack({required String name}) => '「${name}」をプリセットに保存しました！';
	@override String get exportShareTooltip => 'JSON をエクスポート / 共有';
	@override String get deleteTooltip => 'プリセットを削除';
}

// Path: subtitle
class _Translations$subtitle$ja extends Translations$subtitle$en {
	_Translations$subtitle$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get advancedSettings => '詳細設定';
	@override String get customEngineOverlay => 'カスタムエンジンオーバーレイ';
	@override String get nativeActiveWarning => 'ネイティブ字幕が有効です。一部の外観設定は無視される場合があります。';
	@override String get fontFamily => 'フォント';
	@override String get sizeScale => 'サイズ倍率';
	@override String get fontColor => '文字色';
	@override String get boldText => '太字';
	@override String get lineHeight => '行間';
	@override String get outlineColor => '縁取りの色';
	@override String get outlineSize => '縁取りの太さ';
	@override String get shadowColor => '影の色';
	@override String get shadowBlur => '影のぼかし';
	@override String get bottomPadding => '下余白';
	@override String get bgPadding => '背景の余白';
	@override String get letterSpacing => '文字間隔';
	@override String get wordSpacing => '単語間隔';
	@override String get hexCodeLabel => '16進数コード (AARRGGBB)';
	@override String get transEnable => '翻訳を有効にする';
	@override String get transAuto => '自動翻訳';
	@override String get transAutoSubtitle => '優先する字幕言語がない場合に翻訳します';
	@override String get transStrategy => '方式';
	@override String get transStrategyBulk => '一括（エピソード全体を事前読み込み）';
	@override String get transStrategyOnDemand => 'オンデマンド（逐次翻訳）';
	@override String get transProviderPriority => 'プロバイダーの優先順位';
	@override String get transApiKeys => 'API キー';
	@override String transConfigured({required String detail}) => '設定済み (${detail})';
	@override String get transSetApiKey => 'API キーを設定';
	@override String get transSetAuthKey => '認証キーを設定';
	@override String get transSetApiKeyUrl => 'API キーと URL を設定';
	@override String get transCalculating => '計算中...';
	@override String get transFreeNoKey => '無料（キー不要）';
	@override String get transKeyMissing => 'キーがありません';
	@override String get transApiKeyLabel => 'API キー';
	@override String get transModelLabel => 'モデル';
	@override String get transAuthKeyLabel => '認証キー';
	@override String get transUseDeepLPro => 'DeepL Pro API を使用';
	@override String get transBaseUrlLabel => 'ベース URL';
	@override String get transDeleteAllConfirm => '保存されているすべてのオフライン翻訳を削除しますか？';
}

// Path: theme
class _Translations$theme$ja extends Translations$theme$en {
	_Translations$theme$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get effectsSurfaceStyling => 'サーフェススタイル';
	@override String get effectsBlendLevel => 'ブレンド強度';
	@override String get effectsBlendLevelSubtitle => '背景色へのアクセントカラー反映度';
	@override String get effectsGradientSurfaces => 'グラデーションサーフェス';
	@override String get effectsDisabledWithPureBlack => 'ピュアブラック使用時は無効';
	@override String get effectsGradientSurfacesSubtitle => '単色の代わりに繊細なグラデーションを使用';
	@override String get effectsGradientShape => 'グラデーション形状';
	@override String get effectsGradientAngle => 'グラデーション角度';
	@override String get effectsGradientPalette => 'グラデーションパレット';
	@override String get effectsGradientIntensity => 'グラデーション強度';
	@override String get effectsGradientIntensitySubtitle => '背景に対する色の鮮やかさ';
	@override String get effectsTextureSection => 'テクスチャ';
	@override String get effectsNoiseOverlay => 'ノイズオーバーレイ';
	@override String get effectsNoiseOverlaySubtitle => '繊細な粒子状のテクスチャを重ねます';
	@override String get effectsNoiseIntensity => 'ノイズ強度';
	@override String get effectsNoiseIntensitySubtitle => '粒子テクスチャの強さ';
	@override String get wallpaperCustomTitle => 'カスタム壁紙';
	@override String get wallpaperChangeSubtitle => 'カスタム背景画像を変更';
	@override String get wallpaperSelectSubtitle => 'カスタム背景画像を選択';
	@override String get wallpaperCustomizeTitle => '壁紙をカスタマイズ';
	@override String get wallpaperCustomizeSubtitle => 'ぼかし、不透明度、彩度、明るさを調整します';
	@override String get wallpaperUseColors => '壁紙の色を使用';
	@override String get wallpaperUseColorsSubtitle => '壁紙からテーマカラーを生成します';
	@override String get wallpaperRemoveTitle => '壁紙を削除';
	@override String get wallpaperRemoveSubtitle => 'カスタム背景画像を消去します';
	@override String get wallpaperApplyBtn => '壁紙を適用';
	@override String countThemes({required String count}) => '${count} テーマ';
	@override String countPalettes({required String count}) => '${count} パレット';
}

// Path: onboarding
class _Translations$onboarding$ja extends Translations$onboarding$en {
	_Translations$onboarding$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get skipSetup => '設定をスキップ';
	@override String get welcomeToShonenX => 'ShonenX へようこそ';
	@override String get whatAreYouExploring => '何を探しますか？';
	@override String get community => 'コミュニティ';
	@override String get accentPalette => 'アクセントカラーパレット';
	@override String get pureBlackAmoled => 'ピュアブラック（AMOLED）';
	@override String get browseThemePresets => 'テーマプリセットを閲覧';
	@override String get navigationShell => 'ナビゲーションとシェル';
	@override String get layout => 'レイアウト';
	@override String get style => 'スタイル';
	@override String get largeScreenTv => '大画面とテレビ';
	@override String get experimentalTvUi => '試験的なテレビ UI';
	@override String get optimizedForTvDesktopLargeDisplays => 'テレビ、デスクトップ、大画面向けに最適化';
	@override String get cardPresentationStyle => 'カードの表示スタイル';
	@override String get browse => '閲覧';
	@override String get homeFeed => 'ホームフィード';
	@override String get libraryRows => 'ライブラリの行';
	@override String get homeDiscovery => 'ホームと探索';
	@override String get discoveryEngine => '探索エンジン';
	@override String get trackerFeeds => 'トラッカーフィード';
	@override String get sourceMode => 'ソースモード';
	@override String get syncSources => '同期とソース';
	@override String get extensionsRuntime => '拡張機能とランタイム';
	@override String get integrationsAlerts => '連携と通知';
	@override String get connectedForGatewaySync => 'ゲートウェイ同期に接続済み';
	@override String get autoDetectsRunningDiscordApp => '実行中の Discord アプリを自動検出';
	@override String get tokenSignInIsOptionalOnDesktop => 'デスクトップではトークンによるログインは任意です。';
	@override String get tokenSignIn => 'トークンでログイン';
	@override String get signInWithDiscordToken => 'Discord トークンでログイン';
	@override String get presencePrivacy => 'プレゼンスのプライバシー';
	@override String get releaseDownloadAlerts => '配信・ダウンロード通知';
	@override String get allowNotifications => '通知を許可';
	@override String get exactAlarms => '正確なアラーム';
	@override String get youReAllSet => '準備完了';
	@override String get themeMode => 'テーマモード';
	@override String get presets => 'プリセット';
	@override String get trackers => 'トラッカー';
	@override String get discordRichPresence => 'DISCORD RICH PRESENCE';
	@override String get discoverStreamReadTrackAnime => 'アニメ、漫画、小説、映画、テレビ番組を見つけ、視聴・読書・記録しましょう。';
	@override String get fineTuneThemeModeAccent => 'テーマモード、アクセントカラー、プリセットを好みに合わせて調整できます。';
	@override String get deepPitchBlackBackgroundsOled => 'OLED ディスプレイ向けの真っ黒な背景';
	@override String get pickPresetCustomizeHowNavigation => 'プリセットを選ぶか、アプリのナビゲーションバーとレールをカスタマイズしてください。';
	@override String get discoveryRowsLoadDynamicallyActive => '探索の行は有効な拡張機能から動的に読み込まれます。';
	@override String get chooseMetadataEngineToggleWhich => 'メタデータエンジンとホームフィードに表示するセクションを選択してください。';
	@override String get connectTrackingAccountsSetUp => 'トラッカーアカウントを接続し、視聴・読書用の拡張機能ランタイムを設定してください。';
	@override String get getNotifiedExactMinuteNew => '新しいエピソードの配信開始時に通知を受け取り、バックグラウンドのダウンロードを追跡できます。';
	@override String get shonenxNeedsNotificationAccessKeep => '最新情報をお知らせするには ShonenX に通知の許可が必要です。';
	@override String get allowShonenxSchedulePreciseNotifications => 'ShonenX に配信リマインダーの正確な通知を予定することを許可してください。';
	@override String get everythingConfiguredAlwaysFineTune => '設定が完了しました。これらの設定は後から設定画面でいつでも変更できます。';
}

// Path: calendar
class _Translations$calendar$ja extends Translations$calendar$en {
	_Translations$calendar$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get filters => 'フィルター';
	@override String get next => '次へ';
	@override String get today2 => '今日';
	@override String get airing => '放送中';
	@override String get nextWeek => '来週';
	@override String get previousWeek => '先週';
	@override String get noReleasesScheduled => '予定なし';
	@override String get calendarSource => 'カレンダーソース';
	@override String get airingCalendar => '放送カレンダー';
	@override String get thisWeek2 => '今週';
	@override String get hideAired => '既放送を隠す';
	@override String get failedToLoadSchedule => 'スケジュールを読み込めませんでした';
	@override String get noCompatibleMediaTypes => '対応するメディアタイプがありません';
	@override String get searchAnimeRelease => 'アニメの放送を検索...';
	@override String get nothingMatchesCurrentFiltersDay => 'この日の条件に合致する作品がありません。別の日、または条件を変更してください。';
	@override String get chooseAnotherCalendarProviderEnable => '別のカレンダープロバイダーを選択するか、対応メディアタイプを有効にしてください。';
	@override String get countdownNow => '現在';
	@override String get countdownAired => '前回 放送済み';
	@override String countdownInDays({required Object d}) => '${d}日後';
	@override String countdownInHoursMinutes({required Object h, required Object m}) => '${h}時間${m}分後';
	@override String countdownInMinutes({required Object m}) => '${m}分後';
	@override String countdownMinutesAgo({required Object m}) => '${m}分前';
	@override String countdownHoursAgo({required Object h}) => '${h}時間前';
}

// Path: comments
class _Translations$comments$ja extends Translations$comments$en {
	_Translations$comments$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get loadMore => 'さらに読み込む';
	@override String get signIn => 'ログイン';
}

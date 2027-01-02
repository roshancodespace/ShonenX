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
class TranslationsYue extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsYue({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.yue,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver);

	/// Metadata for the translations of <yue>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	late final TranslationsYue _root = this; // ignore: unused_field

	@override 
	TranslationsYue $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsYue(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$nav$yue nav = _Translations$nav$yue._(_root);
	@override late final _Translations$common$yue common = _Translations$common$yue._(_root);
	@override late final _Translations$home$yue home = _Translations$home$yue._(_root);
	@override late final _Translations$discovery$yue discovery = _Translations$discovery$yue._(_root);
	@override late final _Translations$details$yue details = _Translations$details$yue._(_root);
	@override late final _Translations$player$yue player = _Translations$player$yue._(_root);
	@override late final _Translations$reader$yue reader = _Translations$reader$yue._(_root);
	@override late final _Translations$library$yue library = _Translations$library$yue._(_root);
	@override late final _Translations$tracking$yue tracking = _Translations$tracking$yue._(_root);
	@override late final _Translations$downloads$yue downloads = _Translations$downloads$yue._(_root);
	@override late final _Translations$settings$yue settings = _Translations$settings$yue._(_root);
	@override late final _Translations$tv$yue tv = _Translations$tv$yue._(_root);
	@override late final _Translations$episodes$yue episodes = _Translations$episodes$yue._(_root);
	@override late final _Translations$chapters$yue chapters = _Translations$chapters$yue._(_root);
	@override late final _Translations$results$yue results = _Translations$results$yue._(_root);
	@override late final _Translations$notifications$yue notifications = _Translations$notifications$yue._(_root);
	@override late final _Translations$items$yue items = _Translations$items$yue._(_root);
	@override late final _Translations$history$yue history = _Translations$history$yue._(_root);
	@override late final _Translations$ui$yue ui = _Translations$ui$yue._(_root);
	@override late final _Translations$about$yue about = _Translations$about$yue._(_root);
	@override late final _Translations$addons$yue addons = _Translations$addons$yue._(_root);
	@override late final _Translations$cache$yue cache = _Translations$cache$yue._(_root);
	@override late final _Translations$content$yue content = _Translations$content$yue._(_root);
	@override late final _Translations$permissions$yue permissions = _Translations$permissions$yue._(_root);
	@override late final _Translations$source$yue source = _Translations$source$yue._(_root);
	@override late final _Translations$updates$yue updates = _Translations$updates$yue._(_root);
	@override late final _Translations$backup$yue backup = _Translations$backup$yue._(_root);
	@override late final _Translations$download$yue download = _Translations$download$yue._(_root);
	@override late final _Translations$security$yue security = _Translations$security$yue._(_root);
	@override late final _Translations$discord$yue discord = _Translations$discord$yue._(_root);
	@override late final _Translations$extensions$yue extensions = _Translations$extensions$yue._(_root);
	@override late final _Translations$troubleshoot$yue troubleshoot = _Translations$troubleshoot$yue._(_root);
	@override late final _Translations$appearance$yue appearance = _Translations$appearance$yue._(_root);
	@override late final _Translations$picker$yue picker = _Translations$picker$yue._(_root);
	@override late final _Translations$card$yue card = _Translations$card$yue._(_root);
	@override late final _Translations$episode$yue episode = _Translations$episode$yue._(_root);
	@override late final _Translations$header$yue header = _Translations$header$yue._(_root);
	@override late final _Translations$presets$yue presets = _Translations$presets$yue._(_root);
	@override late final _Translations$subtitle$yue subtitle = _Translations$subtitle$yue._(_root);
	@override late final _Translations$theme$yue theme = _Translations$theme$yue._(_root);
	@override late final _Translations$onboarding$yue onboarding = _Translations$onboarding$yue._(_root);
	@override late final _Translations$calendar$yue calendar = _Translations$calendar$yue._(_root);
	@override late final _Translations$comments$yue comments = _Translations$comments$yue._(_root);
}

// Path: nav
class _Translations$nav$yue extends Translations$nav$en {
	_Translations$nav$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get home => '主頁';
	@override String get search => '搜尋';
	@override String get library => '媒體庫';
	@override String get downloads => '下載';
	@override String get settings => '設定';
	@override String get discover => '探索';
	@override String get barStylePreset => '導覽列預設';
	@override String get barClassicDesc => '懸浮容器配現代背景模糊效果';
	@override String get barMinimalDesc => '簡約透明懸浮玻璃 Dock 樣式';
	@override String get barFrostedDesc => '高透光度磨砂玻璃風格佈局';
	@override String get barMaterialDesc => 'Material You 圓角膠囊配導覽指示器';
	@override String get barDockedDesc => '貼合螢幕底部嘅實色全寬佈局';
}

// Path: common
class _Translations$common$yue extends Translations$common$en {
	_Translations$common$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get cancel => '取消';
	@override String get save => '儲存';
	@override String get confirm => '確認';
	@override String get delete => '刪除';
	@override String get retry => '重試';
	@override String get close => '關閉';
	@override String get done => '搞掂';
	@override String get error => '出錯';
	@override String get loading => '載入緊...';
	@override String get none => '無';
	@override String get unknown => '未知';
	@override String get search => '搜尋';
	@override String get filter => '篩選';
	@override String get clear => '清除';
	@override String get back => '返回';
	@override String get apply => '套用';
	@override String get reset => '重設';
	@override String get edit => '編輯';
	@override String get share => '分享';
	@override String get copy => '複製';
	@override String get copied => '已複製到剪貼簿';
	@override String get refresh => '重新整理';
	@override String get success => '成功';
	@override String get warning => '警告';
	@override String get failed => '失敗';
	@override String get remove => '移除';
	@override String get all => '全部';
	@override String get install => '安裝';
	@override String get uninstall => '解除安裝';
	@override String get update => '更新';
	@override String get installed => '已安裝';
	@override String get enabled => '已啟用';
	@override String get disabled => '已停用';
	@override String get defaultValue => '預設';
	@override String get selectAll => '全選';
	@override String get clearAll => '清除全部';
	@override String get resetFilters => '重設篩選';
	@override String get viewAll => '睇晒';
	@override String get moreActions => '更多操作';
	@override String get reload => '重新載入';
	@override String get openInBrowser => '用瀏覽器開啟';
	@override String get forward => '向前';
	@override String get importFile => '匯入檔案';
	@override String get importAction => '匯入';
	@override String get exportAction => '匯出';
	@override String get dismiss => '關閉';
	@override String get signIn => '登入';
	@override String get next => '下一步';
	@override String get previous => '上一步';
	@override String get continueAction => '繼續';
	@override String get skip => '略過';
	@override String get noResults => '搵唔到結果';
	@override String get add => '新增';
	@override String get more => '更多';
	@override String get options => '選項';
	@override String get moreOptions => '更多選項';
	@override String get manage => '管理';
	@override String get switchAction => '切換';
	@override String get loadMore => '載入更多';
	@override String get resume => '繼續';
	@override String get setup => '設定';
	@override String get deleteAll => '全部刪除';
	@override String get copyUrl => '複製網址';
	@override String get recheck => '重新檢查';
	@override String get clearAllLower => '清除全部';
	@override String get resetAll => '全部重設';
	@override String get download => '下載';
	@override String get audio => '音訊';
	@override String get details => '詳情';
	@override String get comments => '留言';
	@override String get screenshot => '螢幕截圖';
	@override String get logOut => '登出';
	@override String get privacyPolicy => '私隱政策';
	@override String get acceptContinue => '接受並繼續';
	@override String get notNow => '而家唔好';
	@override String get whyWeNeedThis => '點解需要呢個？';
}

// Path: home
class _Translations$home$yue extends Translations$home$en {
	_Translations$home$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get continueWatching => '繼續睇';
	@override String get continueReading => '繼續睇漫畫';
	@override String get trendingAnime => '人氣熱播動畫';
	@override String get trendingManga => '熱門人氣漫畫';
	@override String get topRatedAnime => '高分精選動畫';
	@override String get topRatedManga => '高分漫畫推薦';
	@override String get popularAnime => '最受歡迎動畫';
	@override String get popularManga => '最受歡迎漫畫';
	@override String get airingToday => '今日放送';
	@override String get recentlyUpdated => '最近更新';
	@override String get recentEpisodes => '最新集數';
	@override String get recentChapters => '最新話數';
	@override String get viewAll => '睇晒全部';
	@override String get goodMorning => '早晨';
	@override String get goodAfternoon => '午安';
	@override String get goodEvening => '晚安';
	@override String get noActiveSections => '冇啟用嘅分區或來源';
	@override String get settingsTitle => '主頁區段';
	@override String get sourceModeActive => '來源探索模式已啟用';
	@override String get sourceModeBannerDesc => '內容擴充功能只支援單一熱門動態。切換至追蹤器探索模式即可解鎖自訂分類（人氣、即將推出、高分）。';
	@override String continueProgressSubtitle({required String mediaType}) => '${mediaType} • 繼續進度';
	@override String get autoSource => '自動來源';
	@override String get addSection => '新增分區';
	@override String get editSection => '編輯分區';
	@override String get sectionOptions => '分區選項';
	@override String get sectionType => '分區類型';
	@override String get discoveryFeed => '探索動態';
	@override String get continueProgress => '繼續進度';
	@override String get libraryList => '書庫清單';
	@override String get allAdded => '（已全部新增）';
	@override String get alreadyAdded => '（已新增）';
	@override String get mediaType => '媒體類型';
	@override String get category => '分類';
	@override String get categoriesLockedHelper => '喺來源探索模式下，分類鎖定為熱門。';
	@override String get listToDisplay => '顯示清單';
	@override String get dataSource => '資料來源';
	@override String get autoDefault => '自動（預設）';
	@override String get sectionTitle => '分區標題';
	@override String myStatusPrefix({required String status}) => '我的 ${status}';
}

// Path: discovery
class _Translations$discovery$yue extends Translations$discovery$en {
	_Translations$discovery$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get searchHint => '搜尋動畫、漫畫、角色...';
	@override String get noResults => '搵唔到任何結果';
	@override String get genres => '類型';
	@override String get seasons => '季度';
	@override String get year => '年份';
	@override String get format => '格式';
	@override String get status => '狀態';
	@override String get noSupportedMediaTypes => '冇支援嘅媒體類型';
	@override String get enableCompatibleMedia => '啟用相容嘅媒體類型，或者更改探索供應商。';
	@override String get failedLoadSearch => '載入搜尋結果失敗';
	@override String get changeMediaType => '更改媒體類型';
	@override String get chooseMediaType => '選擇媒體類型';
	@override String get failedLoadResults => '載入結果失敗';
	@override String get tryDifferentSearch => '試吓其他搜尋字詞，或者清除目前嘅篩選。';
	@override String get applyFilters => '套用篩選';
	@override String get switchSource => '切換來源';
	@override String get categories => '類別';
}

// Path: details
class _Translations$details$yue extends Translations$details$en {
	_Translations$details$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get episodes => '集數列表';
	@override String get chapters => '話數列表';
	@override String get synopsis => '劇情簡介';
	@override String get genres => '題材';
	@override String get status => '連載狀態';
	@override String get airingDate => '放送日期';
	@override String get score => '評分';
	@override String get rank => '排名';
	@override String get studios => '動畫製作';
	@override String get author => '作者';
	@override String get watchNow => '即刻睇';
	@override String get readNow => '即刻睇漫畫';
	@override String get addToLibrary => '加到收藏';
	@override String get inLibrary => '已在收藏';
	@override String get shareMedia => '分享作品';
	@override String get characters => '角色一覽';
	@override String get staff => '製作人員';
	@override String get trailers => '預告片';
	@override String get relations => '關聯作品';
	@override String get recommendations => '推薦作品';
	@override String get noEpisodesFound => '此來源搵唔到任何集數';
	@override String get noChaptersFound => '此來源搵唔到任何話數';
	@override String get about => '簡介';
	@override String get discussion => '討論';
	@override String get information => '詳細資訊';
	@override String get studio => '動畫製作室';
	@override String get duration => '片長';
	@override String minutes({required int count}) => '${count} 分鐘';
	@override String get volumes => '卷數';
	@override String get favorites => '最愛';
	@override String get popularity => '人氣';
	@override String get alternativeTitles => '其他名稱';
	@override String get tags => '標籤';
	@override String get externalLinks => '外部連結';
	@override String get addTracker => '加入追蹤';
	@override String get manageTrackers => '管理追蹤';
	@override String get syncError => '同步失敗';
	@override String get manualMatch => '手動配對';
	@override String get retrySearch => '重新搜尋';
	@override String get english => '英文';
	@override String get romaji => '羅馬拼音';
	@override String get native => '原文';
	@override String get synonyms => '其他譯名';
	@override String get notReleased => '尚未推出';
}

// Path: player
class _Translations$player$yue extends Translations$player$en {
	_Translations$player$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get quality => '畫質選擇';
	@override String get server => '伺服器';
	@override String get speed => '播放速度';
	@override String get audioTrack => '音軌';
	@override String get subtitleTrack => '字幕';
	@override String get autoPlay => '自動播放下一集';
	@override String get autoSkipIntro => '自動跳過片頭';
	@override String get autoSkipOutro => '自動跳過片尾';
	@override String get nextEpisode => '下一集';
	@override String get previousEpisode => '上一集';
	@override String get lockControls => '鎖定螢幕';
	@override String get unlockControls => '解鎖螢幕';
	@override String get aspectRatio => '畫面比例';
	@override String get fitToScreen => '符合螢幕';
	@override String get playbackError => '播放失敗';
	@override String get sourceUnavailable => '影片來源無法播放，請切換其他伺服器';
	@override String get buffering => '緩衝緊...';
	@override String get subtitleTranslation => '字幕翻譯';
	@override String get subtitleTargetLanguage => '翻譯目標語言';
	@override String get videoEngineSection => '影片引擎與偏好設定';
	@override String get mediaKitTitle => 'Media Kit (MPV)';
	@override String get mediaKitSubtitle => '獨立播放器引擎，支援進階字幕同著色器';
	@override String get betterPlayerTitle => 'Better Player (ExoPlayer)';
	@override String get betterPlayerSubtitle => '官方 Android 原生影片渲染引擎';
	@override String get playbackDefaultsSection => '預設播放設定';
	@override String get defaultServerType => '預設伺服器類型（字幕 / 配音）';
	@override String get serverAny => '任何';
	@override String get defaultVideoQuality => '預設影片畫質';
	@override String get customOption => '自訂...';
	@override String get customVideoQualityTitle => '自訂影片畫質';
	@override String get customVideoQualityHint => '例如 4K, 2160p, 1440p, 1080p';
	@override String get defaultAudioLang => '預設音訊語言';
	@override String get customAudioLangTitle => '自訂音訊語言';
	@override String get customAudioLangHint => '例如 jpn, eng, spa, de';
	@override String get defaultSubtitleLang => '預設字幕語言';
	@override String get customSubtitleLangTitle => '自訂字幕語言';
	@override String get customSubtitleLangHint => '例如 eng, spa, ger, ja';
	@override String get autoNextQuickSkipSection => '自動下一集與快速跳過';
	@override String get autoSwitchNextEpisode => '自動切換至下一集';
	@override String get autoSwitchNextEpisodeSubtitle => '倒數結束或影片播完時自動載入下一集';
	@override String get nextEpisodePromptThreshold => '下一集提示時間點';
	@override String secondsBeforeEnd({required String seconds}) => '結束前 ${seconds} 秒';
	@override String get showQuickSkip => '顯示快速跳過按鈕';
	@override String get showQuickSkipSubtitle => '播放期間顯示快速跳轉按鈕 (+Xs)';
	@override String get quickSkipDuration => '快速跳過時長';
	@override String get subtitlesGesturesSection => '字幕與手勢';
	@override String get subtitlePreferences => '字幕偏好設定';
	@override String get subtitlePreferencesSubtitle => '自訂字幕外觀同渲染引擎';
	@override String get subtitleTranslationSubtitle => '設定 AI 翻譯供應商、API 金鑰同自動翻譯';
	@override String get gestureArea => '手勢區域';
	@override String get gestureAreaSubtitle => '自訂音量同亮度嘅觸控區域';
	@override String get enableGestures => '啟用手勢';
	@override String get enableGesturesSubtitle => '允許滑動以快轉、調整音量同亮度';
	@override String get swapVolumeBrightness => '對調音量與亮度';
	@override String get swapVolumeBrightnessSubtitle => '將音量放喺左邊，亮度放喺右邊';
	@override String get pipTitle => '子母畫面';
	@override String get pipBehavior => '子母畫面行為';
	@override String get pauseOnInactive => '開啟通知或控制面板時暫停';
	@override String get pauseOnInactiveSubtitle => '拉低通知或控制面板時自動暫停播放';
	@override String get playback => '播放';
	@override String get selectQuality => '選擇畫質';
	@override String get playbackSpeed => '播放速度';
	@override String get videoQuality => '影片畫質';
	@override String get playerSettings => '播放器設定';
	@override String get keyboardShortcuts => '鍵盤快捷鍵';
	@override String get noServers => '冇可用伺服器';
}

// Path: reader
class _Translations$reader$yue extends Translations$reader$en {
	_Translations$reader$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get mode => '閱讀模式';
	@override String get modeWebtoon => '條漫模式 (直向連續)';
	@override String get modePaged => '分頁模式';
	@override String get modeContinuous => '橫向連續';
	@override String get readingDirection => '翻頁方向';
	@override String get leftToRight => '由左至右';
	@override String get rightToLeft => '由右至左 (日漫傳統)';
	@override String get vertical => '垂直滾動';
	@override String get backgroundColor => '背景顏色';
	@override String get fitWidth => '符合闊度';
	@override String get fitHeight => '符合高度';
	@override String get zoom => '縮放';
	@override String pageNumber({required int current, required int total}) => '第 ${current} 頁 / 共 ${total} 頁';
	@override String get previousChapter => '上一話';
	@override String get nextChapter => '下一話';
	@override String get previousPage => '上一頁';
	@override String get nextPage => '下一頁';
	@override String get chaptersList => '話數清單';
	@override String get settings => '閱讀器設定';
	@override String get bgBlack => '黑色';
	@override String get bgDarkGrey => '深灰';
	@override String get bgWhite => '白色';
	@override String get pageTransition => '翻頁動畫';
	@override String get controlsBehavior => '控制同行為';
	@override String get miniStatusPill => '迷你狀態膠囊';
	@override String get miniStatusPillSubtitle => '隱藏控制列時顯示頁碼同進度';
	@override String get tapToTurnPages => '輕觸翻頁';
	@override String get tapToTurnPagesSubtitle => '輕觸螢幕邊緣翻頁，輕觸中間顯示控制項';
	@override String get keepScreenAwake => '保持螢幕長亮';
	@override String get keepScreenAwakeSubtitle => '閱讀時防止螢幕休眠';
	@override String get failedLoadChapters => '載入章節失敗';
	@override String get failedLoadPages => '載入頁面失敗';
	@override String get emptyChapter => '空白章節';
	@override String get noReadableText => '搵唔到可閱讀嘅文字。';
	@override String get autoScroll => '自動捲動';
	@override String get stopAutoScroll => '停止自動捲動';
}

// Path: library
class _Translations$library$yue extends Translations$library$en {
	_Translations$library$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get animeTab => '動畫';
	@override String get mangaTab => '漫畫';
	@override String get empty => '媒體庫空空如也';
	@override String get emptyDescription => '喺度追蹤你鍾意嘅動畫同漫畫';
	@override String get fromLibrary => '來自媒體庫';
	@override String get cloud => '雲端媒體庫';
	@override String get local => '本地媒體庫';
	@override String get emptyList => '清單係空嘅';
	@override String get failedLoad => '載入收藏庫失敗';
}

// Path: tracking
class _Translations$tracking$yue extends Translations$tracking$en {
	_Translations$tracking$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get title => '追蹤平台連動';
	@override String connectedAs({required String username}) => '已連接帳號：${username}';
	@override String get notConnected => '未連接';
	@override String get connectAnilist => '連接 AniList';
	@override String get connectMal => '連接 MyAnimeList';
	@override String get statusWatching => '睇緊';
	@override String get statusReading => '睇緊';
	@override String get statusCompleted => '睇完';
	@override String get statusPlanToWatch => '想睇';
	@override String get statusPlanToRead => '想睇';
	@override String get statusOnHold => '暫停';
	@override String get statusDropped => '棄坑';
	@override String get updateProgress => '更新進度';
	@override String get score => '評分';
	@override String get syncTitle => '追蹤與同步';
	@override String credentialsTitle({required String tracker}) => '${tracker} 憑證';
	@override String get credentialsBody => '輸入你嘅 API Client ID 同 Secret，以覆寫預設憑證。\n留空或撳重設即可使用預設憑證。';
	@override String activeRedirectUri({required String mode}) => '使用中嘅重新導向 URI（${mode} 模式）：';
	@override String get clientId => 'Client ID';
	@override String get clientSecret => 'Client Secret';
	@override String get leaveEmptyDefault => '留空以使用預設值';
	@override String credentialsResetSnack({required String tracker}) => '已重設 ${tracker} 憑證為預設值';
	@override String get oAuthMethod => 'OAuth 驗證方式';
	@override String get authAuto => '自動';
	@override String get authBrowser => '瀏覽器';
	@override String get authWebview => 'WebView';
	@override String get syncThreshold => '同步閾值';
	@override String syncThresholdSubtitle({required String percent}) => '播放達 ${percent}% 後標記集數為已觀看';
	@override String get automationSection => '自動化';
	@override String get autoLink => '自動連結追蹤器';
	@override String get autoLinkSubtitle => '搵到相符 ID 時自動同啟用中嘅追蹤器建立配對';
	@override String get autoLinkSheetHeading => '自動連接追蹤器項目';
	@override String get autoLinkSheetBody => '通常你需要手動將動漫同漫畫連結到追蹤器。啟用自動連結後，ShonenX 會喺搵到相符 ID 時自動建立配對。';
	@override String get autoLinkSheetHighlight => '如果作品已經喺你嘅雲端追蹤器書庫入面，狀態同進度會即時顯示，觀看同閱讀進度亦會自動同步。';
	@override String get bestResultsPrefix => '最佳效果：';
	@override String get bestResultsBody => '探索來源同主要追蹤器建議使用同一個服務（例如 AniList + AniList）。';
	@override String get autoLinkFooter => '停用後，系統唔會自動建立追蹤器配對，未連結嘅作品亦唔會同步。';
	@override String get trackersSection => '追蹤器';
	@override String get guest => '訪客';
	@override String get primaryBadge => '（主要）';
	@override String get loggingIn => '登入緊...';
	@override String loggedInAs({required String username}) => '已登入為 ${username}';
	@override String get missingApiCreds => '缺少 API 憑證';
	@override String get notLoggedIn => '未登入';
	@override String get customApiCredsTooltip => '自訂 API 憑證';
	@override String get addCredentials => '新增憑證';
	@override String get login => '登入';
	@override String get manageTrackers => '管理追蹤';
	@override String get refreshProfile => '重新整理個人檔案';
	@override String get saveChanges => '儲存變更';
	@override String get about => '關於 SHONENX';
}

// Path: downloads
class _Translations$downloads$yue extends Translations$downloads$en {
	_Translations$downloads$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get title => '下載中心';
	@override String get active => '下載緊';
	@override String get completed => '已完成';
	@override String get pauseAll => '全部暫停';
	@override String get resumeAll => '全部繼續';
	@override String get cancelAll => '全部取消';
	@override String get noDownloads => '暫時冇任何下載項目';
	@override String get deleteConfirm => '確定要刪除呢個下載項目？';
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('yue'))(count,
		zero: '冇任何下載',
		other: '${count} 個下載',
	);
	@override String get queue => '排程';
	@override String get offlineFiles => '離線檔案';
	@override String get queueEmpty => '排程係空嘅';
	@override String get queueEmptySubtitle => '進行中嘅下載會喺度顯示';
	@override String get clearCompleted => '清除已完成';
	@override String get failedLoadQueue => '載入下載隊列失敗';
	@override String get noFiles => '冇已下載檔案';
	@override String get noMatchingFiles => '冇符合條件嘅下載';
	@override String get deleteFolder => '刪除資料夾';
	@override String get emptyFolder => '資料夾係空嘅';
	@override String get batchDownload => '批量下載';
	@override String get downloadChapter => '下載章節';
	@override String get downloadStarted => '已開始下載';
	@override String get deleteDownload => '刪除下載';
	@override String get downloadedFilesSubtitle => '已下載嘅集數同章節會喺呢度顯示。';
	@override String get couldNotLoadFiles => '載入已下載檔案失敗';
}

// Path: settings
class _Translations$settings$yue extends Translations$settings$en {
	_Translations$settings$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get title => '設定';
	@override String get general => '一般設定';
	@override String get appearance => '外觀風格';
	@override String get appearanceSubtitle => '主題顏色、純黑 AMOLED、強調色';
	@override String get player => '播放器設定';
	@override String get playerSubtitle => '手勢操作、預設畫質、跳過片頭片尾';
	@override String get reader => '閱讀器設定';
	@override String get readerSubtitle => '閱讀模式、背景色、縮放比例';
	@override String get extensions => '擴充套件管理';
	@override String get extensionsSubtitle => '外部運行模組與原生來源插件';
	@override String get addons => '額外附加元件';
	@override String get addonsSubtitle => 'BT 種子串流與外掛伺服器支援';
	@override String get downloads => '下載選項';
	@override String get downloadsSubtitle => '儲存路徑、檔案命名規則';
	@override String get content => '內容過濾';
	@override String get contentSubtitle => '年齡限制、18+ 內容顯示切換';
	@override String get security => '安全與隱私';
	@override String get securitySubtitle => 'PIN 碼鎖、生物辨識、隱私防護';
	@override String get tracking => '資料同步與追蹤';
	@override String get trackingSubtitle => 'AniList、MyAnimeList 帳戶連結';
	@override String get backup => '備份與還原';
	@override String get backupSubtitle => '匯出或還原你嘅個人資料';
	@override String get ui => '介面版面';
	@override String get uiSubtitle => '排版卡片風格、外觀佈局';
	@override String get home => '主頁佈局';
	@override String get homeSubtitle => '自訂主頁推薦區塊與排序';
	@override String get notifications => '推播通知';
	@override String get notificationsSubtitle => '管理訂閱動態與更新提醒';
	@override String get cache => '快取管理';
	@override String get cacheSubtitle => '清除暫存圖片與系統快取';
	@override String get updates => '版本更新';
	@override String get updatesSubtitle => '檢查應用程式更新與測試版通道';
	@override String get about => '關於 ShonenX';
	@override String get aboutSubtitle => '版本資訊、開發者及社群連結';
	@override String get discordRpc => 'Discord Rich Presence';
	@override String get discordRpcSubtitle => '即時同步播放狀態到 Discord';
	@override String get troubleshoot => '疑難排解與修復';
	@override String get troubleshootSubtitle => '強制修復集數匹配與來源連結問題';
	@override String get debug => '除錯模式';
	@override String get debugSubtitle => '測試系統通知與介面元件';
	@override String get logs => '系統日誌';
	@override String get logsSubtitle => '查看、複製及匯出運行日誌';
	@override String get permissions => '系統權限';
	@override String get permissionsSubtitle => '管理應用程式所需權限';
	@override String get support => '贊助支援';
	@override String get dataSync => '資料與同步';
	@override String get misc => '其他工具';
	@override String get integrations => '外部整合';
	@override String get advanced => '進階選項';
	@override String get language => '介面語言';
	@override String get languageSubtitle => '選擇應用程式顯示語言 (廣東話)';
	@override String get systemDefault => '跟隨系統預設';
	@override String get themeMode => '主題色彩';
	@override String get themeSystem => '跟隨系統';
	@override String get themeLight => '淺色模式';
	@override String get themeDark => '深色模式';
	@override String get amoled => '純黑 AMOLED';
	@override String get dynamicColor => '動態配色 (Material You)';
	@override String get accentColor => '主題強調色';
	@override String get uiScaling => '介面縮放比例';
	@override String get roundness => '邊角圓弧度';
	@override String get adultContent => '顯示 18+ 敏感內容';
	@override String get titleLanguage => '作品標題偏好語言';
	@override String get clearCache => '清除快取暫存';
	@override String get cacheCleared => '快取已順利清除';
	@override String get checkUpdates => '檢查是否有更新';
	@override String version({required String version}) => '版本 ${version}';
	@override String get themes => '主題';
	@override String get effects => '特效';
	@override String get wallpaper => '枱布';
	@override String get resetDefaults => '重設為預設值';
	@override String get themeResetSuccess => '主題設定已重設為預設值';
	@override String get mode => '模式';
	@override String get display => '顯示';
	@override String get storage => '儲存空間';
	@override String get location => '下載位置';
	@override String get filters => '篩選';
	@override String get safe => '安全';
	@override String get mixed => '混合';
	@override String get adultOnly => '僅限 18+';
	@override String get links => '連結';
	@override String get reportIssue => '回報問題';
	@override String get developer => '開發者';
	@override String get contributors => '貢獻者';
	@override String get maxCacheSize => '最大快取容量';
	@override String get clearEntireCache => '清除全部快取';
	@override String get supportDevelopment => '支援開發';
	@override String get supportDevelopmentSubtitle => '買杯咖啡俾我，讓個項目繼續運作同保持無廣告！';
	@override String get info => '資訊';
	@override String get customize => '自訂';
	@override String get advancedSettings => '設定';
	@override String get colorSource => '顏色來源';
	@override String get colorSourceDynamicNote => '配色方案由動態配色管理。';
	@override String get colorTweaks => '顏色微調';
	@override String get dynamicColorSubtitle => '使用桌布顏色';
	@override String get amoledSubtitle => '喺 OLED 熒幕上節省電量';
	@override String get amoledDisabledWithWallpaper => '設定咗背景圖片時停用';
	@override String get themeVariantTitle => '顏色混合';
	@override String get themeVariantSubtitle => '系統顏色點樣混合入調色盤';
	@override String get themeStyle => '顏色混合風格';
	@override String get swapColors => '交換顏色';
	@override String get swapColorsSubtitle => '交換主要同次要顏色';
	@override String get presets => '預設';
	@override String get themePresetsTitle => '主題預設同圖庫';
	@override String get themePresetsSubtitle => '探索主題同匯入/匯出 JSON 預設';
	@override String get exclusiveThemes => '獨家主題';
	@override String get standardSchemes => '標準配色方案';
	@override String get exclusiveSchemes => '獨家配色方案';
	@override String get topGeneratedSchemes => '頂級生成配色';
	@override String get followSystemLanguage => '跟隨裝置系統語言';
	@override String translationCoverage({required Object percent, required Object translated, required Object total}) => '已翻譯 ${percent}% · ${translated}/${total}';
	@override String get translationCoverageNote => '已登記介面文字嘅翻譯覆蓋率。未有翻譯嘅項目會顯示英文。部分畫面可能仍有未翻譯嘅文字。';
	@override String get immersiveMode => '沉浸模式';
	@override String get shellCustomizer => '自訂介面';
	@override String get style => '樣式';
	@override String get layout => '版面配置';
	@override String get lineHeight => '行高';
}

// Path: tv
class _Translations$tv$yue extends Translations$tv$en {
	_Translations$tv$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get title => 'ShonenX 電視版';
	@override String get home => '主頁';
	@override String get discover => '探索';
	@override String get library => '媒體庫';
	@override String get settings => '設定';
}

// Path: episodes
class _Translations$episodes$yue extends Translations$episodes$en {
	_Translations$episodes$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('yue'))(count,
		zero: '冇任何集數',
		other: '${count} 集',
	);
}

// Path: chapters
class _Translations$chapters$yue extends Translations$chapters$en {
	_Translations$chapters$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('yue'))(count,
		zero: '冇任何話數',
		other: '${count} 話',
	);
}

// Path: results
class _Translations$results$yue extends Translations$results$en {
	_Translations$results$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('yue'))(count,
		zero: '冇任何搜尋結果',
		other: '${count} 個結果',
	);
}

// Path: notifications
class _Translations$notifications$yue extends Translations$notifications$en {
	_Translations$notifications$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('yue'))(count,
		zero: '冇任何新通知',
		other: '${count} 個通知',
	);
	@override String get manageTitle => '管理動漫通知';
	@override String get emptyTitle => '暫時未有訂閱';
	@override String get emptySubtitle => '你可以直接喺動漫詳情頁開啟即將播出集數嘅通知。';
	@override String get upcoming => '即將播出';
	@override String get allSubscriptions => '所有訂閱';
	@override String get followingSeason => '追蹤全季';
	@override String get followingNextEp => '追蹤下一集';
	@override String nextReminder({required String time}) => '下次提醒：${time}';
}

// Path: items
class _Translations$items$yue extends Translations$items$en {
	_Translations$items$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String selected({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('yue'))(count,
		other: '已選取 ${count} 個項目',
	);
}

// Path: history
class _Translations$history$yue extends Translations$history$en {
	_Translations$history$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get searchHint => '搜尋紀錄...';
	@override String get empty => '搵唔到紀錄';
	@override String get selectItems => '揀選項目';
	@override String get selectAll => '全選';
	@override String get deselectAll => '取消全選';
	@override String get pickUpWhereYouLeftOff => '繼續上次睇到嘅進度';
	@override String get selectItemsToDelete => '揀選要刪除嘅項目';
	@override String get deleteSelected => '刪除所選';
	@override String get cancelSelection => '取消選取';
	@override String deletedCount({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('yue'))(count,
		other: '已由紀錄刪除 ${count} 個項目',
	);
	@override String get removed => '已從紀錄移除';
	@override String get openDetails => '睇詳情（唔播放）';
	@override String get failedLoad => '載入紀錄失敗';
	@override String get noMatchingItems => '冇符合條件嘅紀錄';
}

// Path: ui
class _Translations$ui$yue extends Translations$ui$en {
	_Translations$ui$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get settingsExperimental => '實驗性';
	@override String get settingsLayoutMotion => '版面同動效';
	@override String get settingsLayoutMotionSubtitle => '全域尺寸同埋面板動效 — 主題顏色喺「外觀風格」度';
	@override String get settingsHomeScreen => '主頁';
	@override String get settingsMediaCards => '媒體卡';
	@override String get settingsEpisodes => '集數列表';
	@override String get settingsNavigationBar => '導覽列';
	@override String get settingsExperimentalTvTitle => '實驗性電視 / 新介面';
	@override String get settingsExperimentalTvSubtitle => '為 D-pad、遙控同鍵盤導覽而設嘅電影感空間介面';
	@override String get settingsSizingTitle => '尺寸同圓角';
	@override String get settingsSizingSubtitle => '調整圓角半徑、元件縮放同文字縮放';
	@override String get settingsSheetPhysicsTitle => '面板物理';
	@override String get settingsSheetPhysicsSubtitle => '調整底部面板嘅動態物理';
	@override String get settingsSheetPhysicsHammer => '鎚仔';
	@override String get settingsSheetPhysicsSlideUp => '向上滑動';
	@override String get settingsHeaderStyleTitle => '標頭樣式';
	@override String get settingsHeaderStyleSubtitle => '揀選主頁標頭嘅版面';
	@override String get settingsCardStyleTitle => '卡片樣式';
	@override String get settingsCardStyleSubtitle => '主頁同探索嘅媒體卡樣式';
	@override String get settingsContinueWatchingTitle => '繼續睇樣式';
	@override String get settingsContinueWatchingSubtitle => '繼續睇嗰排卡片嘅樣式';
	@override String get settingsContinueReadingTitle => '繼續睇漫畫樣式';
	@override String get settingsContinueReadingSubtitle => '繼續睇漫畫嗰排卡片嘅樣式';
	@override String get settingsEpisodeViewTitle => '集數 / 話數排版';
	@override String get settingsEpisodeViewSubtitle => '集數列表嘅預設檢視模式';
	@override String get settingsNavBarTitle => '導覽列樣式';
	@override String get settingsNavBarSubtitle => '底部導覽列嘅樣式';
}

// Path: about
class _Translations$about$yue extends Translations$about$en {
	_Translations$about$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get checkUpdatesSubtitle => '更新設定同預覽版選項';
	@override String get githubSubtitle => '源碼同發佈版本';
	@override String get discordSubtitle => '加入社群';
	@override String get reportIssueSubtitle => '搵到 Bug？話俾我哋知';
	@override String get loadingContributors => '正在載入貢獻者...';
	@override String get failedContributors => '載入貢獻者失敗';
	@override String contributionsCount({required String count}) => '${count} 次貢獻';
}

// Path: addons
class _Translations$addons$yue extends Translations$addons$en {
	_Translations$addons$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get updatesAvailable => '附加元件有可用更新。';
	@override String get upToDate => '所有附加元件都係最新。';
	@override String checkFailed({required String error}) => '檢查更新失敗：${error}';
	@override String get downloadInProgress => '正在下載...';
	@override String installFailed({required String name, required String error}) => '安裝 ${name} 失敗：${error}';
	@override String updateAvailableDialog({required String name}) => '${name} 有可用更新。';
	@override String installedActiveDialog({required String name}) => '${name} 已安裝並啟用。';
	@override String get actionUpdate => '更新';
	@override String get actionUninstall => '解除安裝';
	@override String get actionInstall => '安裝';
	@override String get actionInstalled => '已安裝';
	@override String updateFailed({required String name, required String error}) => '更新 ${name} 失敗：${error}';
	@override String uninstalled({required String name}) => '已解除安裝 ${name}';
	@override String uninstallFailed({required String name, required String error}) => '解除安裝 ${name} 失敗：${error}';
	@override String get availableSection => '可用附加元件';
	@override String get noneRegistered => '未註冊任何附加元件。';
	@override String get maintenanceSection => '維護';
	@override String get checkUpdatesSubtitle => '掃描已安裝附加元件嘅新版本';
}

// Path: cache
class _Translations$cache$yue extends Translations$cache$en {
	_Translations$cache$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get storageUsage => '儲存空間使用量';
	@override String usedOutOf({required String used, required String total}) => '已使用 ${used} MB（上限 ${total}）';
	@override String get isarActive => 'Isar 資料庫儲存已啟用';
	@override String get sectionTitle => '快取設定';
	@override String get enableHttp => '啟用 HTTP 快取';
	@override String get enableHttpSubtitle => '快取網絡回應以加快載入速度並節省數據。';
	@override String get bypassTitle => '略過快取（強制重新整理）';
	@override String get bypassSubtitle => '強制從網絡擷取資料，略過快取結果。';
	@override String get globalActions => '全域操作';
	@override String get clearEntireSubtitle => '刪除所有快取檔案同網絡紀錄。';
}

// Path: content
class _Translations$content$yue extends Translations$content$en {
	_Translations$content$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get episodeMetadata => '集數中繼資料';
	@override String get episodeMetadataProvider => '集數中繼資料來源';
	@override String get availableProviders => '可用來源';
	@override String get availableProvidersSubtitle => '選擇邊個來源用嚟補充集數標題同縮圖。';
	@override String get providerAutoTitle => '自動（推薦）';
	@override String get providerTenraiSubtitle => '來自 MyAnimeList 嘅官方標題、播出日期同縮圖';
	@override String get providerKitsuSubtitle => '社群標題、簡介同預覽縮圖';
	@override String get providerAnizipSubtitle => '來自 AniList / MAL 嘅快速標題同簡介';
	@override String get providerDisabled => '已停用';
	@override String get providerDisabledSubtitle => '唔使用外部中繼資料嘅原始串流標題';
}

// Path: permissions
class _Translations$permissions$yue extends Translations$permissions$en {
	_Translations$permissions$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get systemSection => '系統權限';
	@override String get checking => '檢查緊...';
	@override String get granted => '已授權';
	@override String get denied => '已拒絕';
	@override String get deniedLocked => '已拒絕（鎖定）';
	@override String get restricted => '受限制';
	@override String get notifSubtitle => '推送通知同新集數發佈提醒';
	@override String get batteryTitle => '忽略電池最佳化';
	@override String get batterySubtitle => '喺背景執行時保持下載運作';
	@override String get exactAlarmsTitle => '精準鬧鐘 (Android 12+)';
	@override String get exactAlarmsSubtitle => '準時排程播出提醒，唔受系統延遲影響';
	@override String get storageLegacyTitle => '儲存空間 (Android 10 及以下)';
	@override String get storageLegacySubtitle => '喺舊版 Android 上儲存下載檔案';
	@override String get manageStorageTitle => '管理外部儲存空間 (Android 11+)';
	@override String get manageStorageSubtitle => '將下載儲存到裝置上嘅自訂資料夾';
	@override String get permanentlyDeniedNote => '如果權限被永久拒絕，撳一下會開啟應用程式設定，你可以手動授權。';
}

// Path: source
class _Translations$source$yue extends Translations$source$en {
	_Translations$source$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String settingsTitle({required String name}) => '${name} 設定';
	@override String get settingsCfInactive => '停用（已啟用應用程式內 Cloudflare 繞過）';
	@override String get settingsDefault => '預設';
	@override String get settingsCfDisableHint => '停用「應用程式內 Cloudflare 繞過」先可以使用自訂代理。';
	@override String get settingsMinOneOption => '至少要揀選一個選項。';
	@override String get noSources => '冇可用來源';
	@override String get switchSource => '切換來源';
	@override String get changeSource => '更改來源';
	@override String get fixMatch => '修正配對';
	@override String get noMatches => '搵唔到配對結果。';
	@override String get unableOpenWebsite => '開唔到網站';
	@override String get retrySource => '重試來源';
	@override String get searchSource => '搜尋來源';
	@override String get failedLoadSources => '載入來源失敗';
	@override String get selectSource => '選擇來源';
	@override String get selectSources => '選擇來源';
	@override String get loadingSources => '載入來源中…';
	@override String get searchSources => '搜尋來源…';
}

// Path: updates
class _Translations$updates$yue extends Translations$updates$en {
	_Translations$updates$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get latestVersion => '你已經用緊最新版本！';
	@override String get linuxSection => 'Linux 安裝同更新工具';
	@override String get linuxOpenTitle => '開啟 Linux 更新管理員';
	@override String get linuxOpenSubtitle => '互動式安裝程式、自訂 repo/圖示設定同即時終端機輸出';
	@override String get checkNow => '立即檢查';
	@override String get checkNowSubtitle => '直接從 GitHub 擷取最新版本';
	@override String get checkButton => '檢查';
	@override String get preferences => '偏好設定';
	@override String get includePrerelease => '包含預覽版';
	@override String get includePrereleaseSubtitle => '接收 GitHub 上標記為預覽版嘅早期版本';
	@override String get autoCheck => '啟動時自動檢查';
	@override String get autoCheckSubtitle => '啟動應用程式時自動檢查更新';
	@override String get browseReleases => '瀏覽發佈版本';
	@override String get browseReleasesSubtitle => '撳一下版本查看完整更新日誌同下載選項';
	@override String get loadFailed => '載入發佈版本失敗。';
	@override String get noneFound => '搵唔到任何發佈版本。';
}

// Path: backup
class _Translations$backup$yue extends Translations$backup$en {
	_Translations$backup$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get selectAtLeastOne => '請最少揀選一個類別進行匯出';
	@override String get saveDialogTitle => '儲存備份';
	@override String get saved => '已儲存備份';
	@override String exportFailed({required String error}) => '匯出失敗：${error}';
	@override String get fileEmpty => '備份檔案係空的';
	@override String get noValidData => '檔案入面搵唔到有效嘅備份資料';
	@override String invalidFile({required String error}) => '無效嘅備份檔案：${error}';
	@override String get restoreSection => '還原';
	@override String get restoreSectionSubtitle => '從之前匯出嘅備份檔案匯入資料';
	@override String get restoreFromFile => '從檔案還原';
	@override String get restoreFromFileSubtitle => '揀選 .json 備份檔案嚟檢查同還原';
	@override String get exportSection => '匯出';
	@override String get exportSectionSubtitle => '揀選要包含喺備份檔案入面嘅內容';
	@override String localRecordsCount({required String count}) => '${count} 筆本機紀錄';
	@override String get exporting => '匯出緊…';
	@override String get saveBackup => '儲存備份';
	@override String get shareBackup => '分享備份';
	@override String get importPreviewTitle => '匯入預覽';
	@override String get restoredSuccess => '成功還原備份';
	@override String importFailed({required String error}) => '匯入失敗：${error}';
	@override String get importWarning => '匯入將會取代所選類別嘅現有資料。';
	@override String get categoriesSection => '類別';
	@override String get confirmImport => '確認匯入';
	@override String get importing => '匯入緊…';
	@override String categoriesSelected({required String count}) => '已揀選 ${count} 個類別';
	@override String itemsReplace({required String incoming, required String existing}) => '${incoming} 項 → 取代現有 ${existing} 項';
	@override String itemsCount({required String count}) => '${count} 項';
}

// Path: download
class _Translations$download$yue extends Translations$download$en {
	_Translations$download$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get organizationSection => '檔案整理';
	@override String get createSubfolders => '建立動漫資料夾';
	@override String get createSubfoldersSubtitle => '將集數放入以動漫標題命名嘅資料夾';
	@override String get fileNameFormat => '檔案名稱格式';
	@override String previewFormat({required String preview}) => '↳ 預覽：${preview}';
	@override String get networkSection => '網絡與整合';
	@override String get wifiOnly => '僅限 Wi-Fi 下載';
	@override String get wifiOnlySubtitle => '使用流動數據時暫停下載';
	@override String get useOneDm => '使用外部下載器 (1DM)';
	@override String get useOneDmSubtitle => '將連結傳送到外部應用程式，而唔用內建引擎';
	@override String get oneDmNotInstalled => '你嘅裝置未安裝 1DM。Android 專用高速多線程下載器。';
	@override String get whatIsOneDm => '咩係 1DM？';
	@override String get aboutOneDmTitle => '關於 1DM 下載器';
	@override String get aboutOneDmBody => '1DM 係一款受歡迎嘅 Android 第三方下載管理應用程式，支援高達 32 個並行連線、背景下載同智能錯誤恢復。\n\n如果已安裝，ShonenX 可以直接將集數下載串流傳送到 1DM。';
	@override String get getOnPlayStore => '喺 Play Store 下載';
	@override String get performanceSection => '效能微調';
	@override String get maxQueue => '最大佇列（同時下載數）';
	@override String get maxQueueSubtitle => '同時進行嘅最大下載數量';
	@override String get maxSegments => '最大並行片段數 (HLS)';
	@override String get maxSegmentsSubtitle => '串流片段嘅並行線程數';
	@override String get remuxerPref => 'HLS 重新封裝偏好';
	@override String get locationChanged => '已成功更改下載位置。';
	@override String get reviewFilesTitle => '檢視要移動嘅檔案';
	@override String movingTo({required String path}) => '移動到：\n${path}';
	@override String selectedOfTotal({required String selected, required String total}) => '已揀選 ${selected} / ${total}';
	@override String movedFiles({required String count}) => '已移動 ${count} 個檔案並更新位置。';
	@override String moveSelectedBtn({required String count}) => '移動已選 (${count}) 並更改位置';
	@override String get changedLocationOnly => '已更改位置，未有移動檔案。';
	@override String get changeLocationOnlyBtn => '只更改位置（唔移動任何檔案）';
}

// Path: security
class _Translations$security$yue extends Translations$security$en {
	_Translations$security$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get appLockActive => '應用程式鎖定已啟用';
	@override String get appLockDisabled => '應用程式鎖定已停用';
	@override String get protectedPinBio => '已使用 PIN 碼同生物辨識保護';
	@override String get protectedPin => '已使用 4 位數 PIN 碼保護';
	@override String get setupPinPrompt => '設定 PIN 碼以保護你嘅資料。';
	@override String get appLockSection => '應用程式鎖定';
	@override String get enableAppLock => '啟用應用程式鎖定';
	@override String get enableAppLockSubtitle => '開啟 ShonenX 時需要驗證身份';
	@override String get disableAppLock => '停用應用程式鎖定';
	@override String get disableAppLockSubtitle => '輸入你嘅 PIN 碼以關閉應用程式鎖定';
	@override String get changePin => '更改 PIN 碼';
	@override String get changePinSubtitle => '更新你嘅 4 位數安全 PIN 碼';
	@override String get pinUpdated => '已成功更新 PIN 碼';
	@override String get biometricUnlock => '生物辨識解鎖';
	@override String get confirmBiometricsReason => '驗證生物辨識以啟用解鎖';
	@override String get autoPromptBiometrics => '自動彈出生物辨識';
	@override String get autoPromptBiometricsSubtitle => '開啟應用程式時立即顯示驗證提示';
	@override String get autoLockTimeout => '自動鎖定逾時';
	@override String get privacySection => '私隱';
	@override String get incognitoMode => '無痕模式';
	@override String get incognitoSubtitle => '暫停觀看紀錄、閱讀紀錄同雲端追蹤';
	@override String get incognitoSheetHeading => '私密觀看與閱讀';
	@override String get incognitoSheetBody => '無痕模式會防止 ShonenX 儲存你嘅觀看進度、閱讀紀錄或同步到已連接嘅追蹤器。';
	@override String get incognitoSheetPauseNote => '觀看紀錄、已讀章節同雲端追蹤更新會暫停，直到停用此模式。';
	@override String get incognitoSheetFooter => '你嘅追蹤器帳戶同現有紀錄會完整保留。關閉無痕模式後會恢復正常同步。';
	@override String get networkDnsSection => '網絡與 DNS';
	@override String get dohTitle => 'DNS over HTTPS (DoH)';
	@override String get actionsSection => '操作';
	@override String get lockNow => '立即鎖定應用程式';
	@override String get lockNowSubtitle => '即時鎖定應用程式以測試安全性';
	@override String get resetTitle => '重設安全設定';
	@override String get resetSubtitle => '清除 PIN 碼並移除所有鎖定偏好';
	@override String get resetConfirmMessage => '呢個操作會移除你嘅 PIN 碼並停用應用程式鎖定。確定要繼續？';
	@override String get settingsResetSnack => '已重設安全設定';
	@override String get dohSheetHeading => '加密 DNS 查詢';
	@override String get dohSheetBody => 'DNS over HTTPS (DoH) 會透過 HTTPS 加密所有域名查詢，防止網絡供應商窺探同審查。預設使用 Cloudflare DNS (1.1.1.1)。';
	@override String get dohCloudflareNote => '• Cloudflare：高速、零紀錄 DNS (1.1.1.1 & 1.0.0.1)';
	@override String get dohGoogleNote => '• Google：高度可靠嘅全球解析器 (8.8.8.8 & 8.8.4.4)';
	@override String get dohSystemNote => '• 系統：略過 DoH 並使用裝置標準 DNS';
	@override String get dnsCacheFlushed => '已成功清除 DNS 快取';
	@override String get testingDns => '測試緊...';
	@override String get testDns => '測試 DNS 解析';
	@override String get flushDnsCache => '清除 DNS 快取';
	@override String get testFailed => '測試失敗';
	@override String resolvedTo({required String addresses}) => '解析結果：${addresses}';
}

// Path: discord
class _Translations$discord$yue extends Translations$discord$en {
	_Translations$discord$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get editIdleTitle => '自訂閒置 RPC 狀態';
	@override String get activityName => '活動名稱';
	@override String get detailsSubtitle => '詳情 / 副標題';
	@override String get saveChanges => '儲存變更';
	@override String get disconnectTitle => '中斷連接 Discord 帳戶';
	@override String get disconnectMessage => '確定要中斷連接 Discord 帳戶？已儲存嘅帳戶權杖將會被移除。';
	@override String get disconnectAction => '中斷連接';
	@override String get userFallback => 'Discord 用戶';
	@override String get activeSynced => '已啟用並同步';
	@override String get connected => '已連接';
	@override String get refreshProfile => '重新整理個人檔案';
	@override String get richPresenceTitle => 'Discord Rich Presence';
	@override String get shareActivity => '分享你嘅觀看同閱讀動態';
	@override String get desktopAutoConnectNote => '桌面版用戶會透過執行中嘅 Discord 自動連接。使用權杖登入係可選嘅（適用於流動裝置）。';
	@override String get signInButton => '使用 Discord 帳戶登入';
	@override String get presenceControl => '狀態控制';
	@override String get enableRpc => '啟用 Discord RPC';
	@override String get enableRpcSubtitle => '廣播觀看動漫同閱讀漫畫嘅動態';
	@override String get activityBroadcasting => '動態廣播';
	@override String get showDetailsActivity => '顯示詳情頁動態';
	@override String showDetailsActivitySubtitle({required String title}) => '瀏覽動漫/漫畫時顯示「正在查看 ${title}」';
	@override String get showPlayerActivity => '顯示影片播放器動態';
	@override String get showPlayerActivitySubtitle => '播放動漫時顯示「正在觀看第 X 集」';
	@override String get showReaderActivity => '顯示漫畫閱讀器動態';
	@override String get showReaderActivitySubtitle => '閱讀漫畫時顯示「正在閱讀第 X 話」';
	@override String get presenceCustomization => '狀態自訂';
	@override String get idleActivityStatus => '閒置活動狀態';
	@override String get showEpisodeNumbers => '顯示集數/話數';
	@override String get showEpisodeNumbersSubtitle => '包含目前集數或話數';
	@override String get showProgress => '顯示觀看/閱讀進度';
	@override String get showProgressSubtitle => '顯示已播放時間同頁數進度';
	@override String get showMediaImages => '顯示媒體封面圖片';
	@override String get showMediaImagesSubtitle => '喺 Discord 顯示動漫/漫畫海報';
	@override String get showViewButtons => '顯示查看按鈕';
	@override String get showViewButtonsSubtitle => '加入可點擊前往 AniList 頁面嘅按鈕';
}

// Path: extensions
class _Translations$extensions$yue extends Translations$extensions$en {
	_Translations$extensions$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get sourcesTitle => '來源';
	@override String get catalogsSubtitle => '擴充功能與目錄';
	@override String get allEngines => '所有引擎';
	@override String get allLanguages => '所有語言';
	@override String installedCount({required String count}) => '已安裝 (${count})';
	@override String getExtensionsCount({required String count}) => '取得擴充功能 (${count})';
	@override String get addonsTooltip => '附加元件 (TorrServer)';
	@override String get testTooltip => '測試擴充功能';
	@override String get guideTooltip => '擴充功能指南';
	@override String get searchHint => '搜尋擴充功能...';
	@override String get manageEngines => '管理引擎';
	@override String get manageRepos => '管理儲存庫';
	@override String get manageEnginesTitle => '管理擴充功能引擎';
	@override String get manageEnginesDesc => '啟用或停用外部擴充功能執行引擎。已啟用嘅引擎會同內建來源一齊顯示喺目錄同探索動態中。';
	@override String get engineMangayomiDesc => '動漫與漫畫擴充功能嘅外部執行引擎';
	@override String get engineAniyomiDesc => '漫畫與動漫擴充功能嘅外部執行引擎';
	@override String get engineCloudStreamDesc => '影片串流擴充功能嘅外部執行引擎';
	@override String get engineKotatsuDesc => '漫畫閱讀擴充功能嘅外部執行引擎';
	@override String get engineSoraDesc => '小說與動漫擴充功能嘅外部執行引擎';
	@override String get setupRuntime => '設定執行環境';
	@override String get filterExtensions => '篩選擴充功能';
	@override String get allRepositories => '全部儲存庫';
	@override String get addRepository => '新增儲存庫';
	@override String get removeRepository => '移除儲存庫';
	@override String get refreshRepository => '重新整理儲存庫';
	@override String get failedLoad => '載入擴充功能失敗';
	@override String get sourceSettings => '來源設定';
	@override String get updateAll => '全部更新';
	@override String get installAll => '全部安裝';
	@override String get manageExtensions => '管理擴充功能';
	@override String get noInstalled => '冇已安裝嘅擴充功能';
	@override String get extensionRuntime => '擴充功能執行環境';
	@override String get language => '介面語言';
	@override String get checkForUpdates => '檢查是否有更新';
}

// Path: troubleshoot
class _Translations$troubleshoot$yue extends Translations$troubleshoot$en {
	_Translations$troubleshoot$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get intro => '如果遇到播放異常、來源卡住、追蹤唔同步或設定損壞，可以使用以下選項。';
	@override String get storageCacheSection => '儲存與快取';
	@override String get cleanIncompleteDownloads => '清理未完成嘅下載';
	@override String cleanIncompleteDownloadsSubtitle({required String count}) => '檢視並清除 ${count} 個未完成任務同孤立暫存檔案';
	@override String get noUnfinishedDownloads => '搵唔到未完成嘅下載或孤立暫存檔案。';
	@override String get reviewUnfinishedTitle => '檢視未完成嘅下載';
	@override String get reviewUnfinishedDesc => '揀選要永久移除嘅未完成任務或暫存資料夾。';
	@override String cleanUpBtn({required String count}) => '清理 (${count})';
	@override String cleanedUpSnack({required String count}) => '已清理 ${count} 個項目。';
	@override String get clearImageCache => '清除圖片與海報快取';
	@override String get clearImageCacheSubtitle => '從記憶體同磁碟清除已載入嘅封面縮圖同暫存檔案';
	@override String get imageCachePurged => '已從記憶體同磁碟清除圖片及海報快取。';
	@override String get flushScraperCache => '清除擷取器快取';
	@override String flushScraperCacheSubtitle({required String count}) => '清除 ${count} 個暫存擷取回應同串流連結';
	@override String get scraperCacheFlushed => '已清除擷取器快取。';
	@override String get matchingScrapersSection => '配對與擷取器';
	@override String get clearMediaMappings => '清除所有媒體配對';
	@override String clearMediaMappingsSubtitle({required String count}) => '重設 ${count} 個偏好來源同手動配對';
	@override String get clearMediaMappingsNote => '修復擴充功能更新後「搵唔到集數」嘅問題，下次開啟時會強制自動重新配對。';
	@override String get clearMediaMappingsDialogTitle => '清除媒體配對？';
	@override String clearMediaMappingsDialogBody({required String count}) => '呢個操作會清除 ${count} 個已儲存嘅偏好來源同手動配對。';
	@override String get libraryNotAffected => '你嘅書庫書籤、觀看紀錄同追蹤進度唔會受影響。';
	@override String get mappingsCleared => '已清除媒體配對。';
	@override String get extensionsReposSection => '擴充功能與儲存庫';
	@override String get clearAllReposTitle => '清除所有擴充功能儲存庫';
	@override String get clearAllReposSubtitle => '清除 Aniyomi、Mangayomi、CloudStream、Kotatsu 同 Sora 嘅所有儲存庫網址';
	@override String get clearAllReposDialogTitle => '清除所有儲存庫？';
	@override String get clearAllReposDialogBody => '呢個操作會移除所有已加入嘅擴充功能儲存庫網址。\n\n已安裝嘅擴充功能會保留，直至你手動解除安裝。';
	@override String get clearAllBtn => '全部清除';
	@override String get allReposCleared => '已清除所有擴充功能儲存庫。';
	@override String get uninstallAllExtTitle => '解除安裝所有擴充功能';
	@override String get uninstallAllExtSubtitle => '解除安裝所有引擎上嘅擴充功能外掛，以修復損壞嘅版本';
	@override String get uninstallAllExtDialogTitle => '解除安裝所有擴充功能？';
	@override String get uninstallAllExtDialogBody => '呢個操作會移除所有引擎上已安裝嘅擴充功能外掛。\n\n可修復因舊版或損壞外掛導致嘅閃退或來源異常。';
	@override String get uninstallAllBtn => '全部解除安裝';
	@override String get allExtUninstalled => '已解除安裝所有擴充功能。';
	@override String get resetExtCacheTitle => '重設擴充功能快取與偏好';
	@override String get resetExtCacheSubtitle => '清除自訂來源偏好、快取中繼資料並重新整理引擎';
	@override String get resetExtCacheDialogTitle => '重設擴充功能快取與偏好？';
	@override String get resetExtCacheDialogBody => '呢個操作會重設擴充功能設定、來源偏好同快取中繼資料，並重新載入擴充功能管理員。';
	@override String get extCacheResetSnack => '已重設擴充功能快取與偏好。';
	@override String get syncTrackingSection => '同步與追蹤';
	@override String get resetTrackerBridges => '重設追蹤器橋接';
	@override String resetTrackerBridgesSubtitle({required String count}) => '清除 ${count} 個已快取嘅 AniList 與 MAL ID 配對';
	@override String get clearTrackerBridgesDialogTitle => '清除追蹤器橋接？';
	@override String get trackerBridgesCleared => '已清除追蹤器橋接。';
	@override String get authAccountsSection => '驗證與帳戶';
	@override String get resetAuthTitle => '重設驗證資料';
	@override String get resetAuthSubtitle => '登出並清除所有已儲存嘅憑證（AniList、MAL、Kitsu、SIMKL、Discord、Commentum）';
	@override String get resetAuthDialogTitle => '重設驗證資料？';
	@override String get resetAuthDialogLead => '呢個操作會登出所有已連結帳戶並清除已儲存嘅權杖：';
	@override String get resetAuthDialogList => '• 追蹤器帳戶（AniList、MyAnimeList、Kitsu、SIMKL）\n• Discord Rich Presence 整合\n• Commentum 討論區工作階段';
	@override String get localDataSafeNote => '你嘅本機書籤、觀看紀錄同下載檔案唔會受影響。';
	@override String get resetAuthBtn => '重設驗證';
	@override String get authClearedSnack => '已清除所有驗證權杖並登出帳戶。';
	@override String get dataMgmtSection => '資料管理與重設';
	@override String get clearDataSelectiveTitle => '清除應用程式資料（選擇性）';
	@override String get clearDataSelectiveSubtitle => '選擇性清除紀錄、書籤、快取、配對或完全清除';
	@override String get selectCategoriesToPurge => '揀選要清除嘅資料類別：';
	@override String get confirmDataWipeTitle => '確認清除資料？';
	@override String confirmDataWipeBody({required String count}) => '呢個操作會永久刪除已揀選嘅 ${count} 個類別，且無法復原。';
	@override String get wipeSelectedBtn => '清除已選項目';
	@override String wipeSelectedCountBtn({required String count}) => '清除已選 (${count})';
	@override String purgedCategoriesSnack({required String count}) => '已清除 ${count} 個已揀選嘅資料類別。';
	@override String get resetAppSettingsTitle => '重設應用程式設定為預設值';
	@override String get resetAppSettingsSubtitle => '還原所有播放器、介面同擴充功能偏好，唔會影響已儲存資料';
	@override String get resetAppSettingsDialogTitle => '重設應用程式設定？';
	@override String get resetAppSettingsDialogBody => '呢個操作會將所有播放器、介面主題、擴充功能同內容設定還原為出廠預設值。\n\n你嘅書庫書籤、紀錄同下載檔案會完整保留。';
	@override String get resetSettingsBtn => '重設設定';
	@override String get settingsRestoredSnack => '已將應用程式設定還原為預設值。';
	@override String get catHistory => '觀看與閱讀紀錄';
	@override String catHistorySub({required String count}) => '${count} 筆紀錄';
	@override String get catLibrary => '書庫與書籤';
	@override String catLibrarySub({required String count}) => '書庫中已儲存 ${count} 部作品';
	@override String get catCache => '擷取器與網絡快取';
	@override String catCacheSub({required String count}) => '${count} 個已快取嘅 API 回應同串流連結';
	@override String get catMappings => '媒體與來源配對';
	@override String catMappingsSub({required String count}) => '${count} 個偏好來源同手動配對';
	@override String get catBridges => '追蹤器橋接';
	@override String catBridgesSub({required String count}) => '${count} 個 AniList 至 MAL ID 配對連結';
	@override String get catDownloads => '未完成下載與暫存檔案';
	@override String catDownloadsSub({required String count}) => '${count} 個待處理下載任務同暫存檔案';
	@override String catAuthSub({required String count}) => '${count} 個已儲存權杖 (AniList, MAL, Kitsu, Discord)';
	@override String get catSettings => '應用程式偏好與設定';
	@override String get catSettingsSub => '將所有播放器、介面同擴充功能設定重設為預設值';
}

// Path: appearance
class _Translations$appearance$yue extends Translations$appearance$en {
	_Translations$appearance$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get globalUiTitle => '全域介面自訂';
	@override String get borderRoundness => '邊框圓角';
	@override String get borderRoundnessSubtitle => '全應用程式嘅圓角程度';
	@override String get fontScale => '字體縮放';
	@override String get fontScaleSubtitle => '全域調整文字大小';
	@override String get widgetScale => '元件縮放';
	@override String get widgetScaleSubtitle => '縮放媒體卡片同導覽列';
	@override String get primaryText => '主要文字';
	@override String get secondaryText => '次要文字';
}

// Path: picker
class _Translations$picker$yue extends Translations$picker$en {
	_Translations$picker$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get displayOptions => '顯示選項';
	@override String get cardStylePreset => '卡片樣式預設';
	@override String get continueWatchingPreset => '繼續觀看樣式預設';
	@override String get continueReadingPreset => '繼續閱讀樣式預設';
	@override String get ratingsChip => '評分';
	@override String get releaseYearChip => '發行年份';
	@override String get wideModeChip => '寬螢幕模式';
	@override String get portraitModeChip => '直向模式';
}

// Path: card
class _Translations$card$yue extends Translations$card$en {
	_Translations$card$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get styleClassicDesc => '經典海報佈局配中繼資料疊加';
	@override String get styleMinimalDesc => '簡潔無邊框海報卡片';
	@override String get styleExpressiveDesc => '寬敞容器配醒目徽章';
	@override String get styleMaterialDesc => '圓角 Material 卡片樣式';
	@override String get styleCinematicDesc => '全版電影感橫向檢視';
	@override String get styleNeonDesc => '發光鮮豔強調邊框';
	@override String get styleCompactDesc => '高密度緊湊佈局';
	@override String get styleEditorialDesc => '留白感強嘅雜誌風設計';
	@override String get styleWideBannerDesc => '寬橫幅橫向卡片';
}

// Path: episode
class _Translations$episode$yue extends Translations$episode$en {
	_Translations$episode$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get modeTitle => '集數檢視模式';
	@override String get modePreset => '集數檢視模式預設';
	@override String get modeClassicDesc => '包含集數縮圖同標題嘅詳細清單';
	@override String get modeGridDesc => '附有集數編號嘅縮圖網格';
	@override String get modeBoxDesc => '緊湊編號方格 — 適合長篇動漫';
	@override String get modeCompactDesc => '無縮圖簡潔文字行，方便快速瀏覽';
	@override String get modeCoverDesc => '附有縮圖預覽同詳情嘅寬橫向卡片';
}

// Path: header
class _Translations$header$yue extends Translations$header$en {
	_Translations$header$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get styleTitle => '主頁頂部樣式';
	@override String get stylePreset => '頂部佈局預設';
	@override String get styleClassicDesc => '均衡頭像與問候語';
	@override String get styleMinimalDesc => '緊湊單行佈局';
	@override String get styleMaterialDesc => '分段膠囊佈局';
	@override String get styleProminentDesc => '富表現力主視覺佈局';
	@override String get styleDockedDesc => '無縫並排電視佈局';
}

// Path: presets
class _Translations$presets$yue extends Translations$presets$en {
	_Translations$presets$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get galleryTitle => '預設主題庫';
	@override String curatedCount({required String count}) => '精選 (${count})';
	@override String customCount({required String count}) => '自訂 (${count})';
	@override String get builtInHeader => '內建主題';
	@override String get customHeader => '你嘅自訂主題';
	@override String loadedSnack({required String name}) => '已載入預設：${name}';
	@override String get noCustomTitle => '暫時未有自訂預設';
	@override String get noCustomSubtitle => '使用上方「儲存目前設定」或從社群匯入 .json 主題。';
	@override String get snapshotCurrent => '儲存目前設定';
	@override String get importJson => '匯入 JSON';
	@override String get exportTheme => '匯出';
	@override String get exportPresetTitle => '匯出預設 JSON';
	@override String get exportCurrentTitle => '匯出目前主題';
	@override String exportPresetPrompt({required String name}) => '將「${name}」複製到剪貼簿前自訂中繼資料：';
	@override String get exportCurrentPrompt => '將目前主題設定複製到剪貼簿前自訂中繼資料：';
	@override String get presetName => '預設名稱';
	@override String get authorCreator => '作者 / 建立者';
	@override String get description => '描述';
	@override String get copyJson => '複製 JSON';
	@override String copiedSnack({required String author, required String name}) => '已將 ${author} 嘅「${name}」JSON 複製到剪貼簿！';
	@override String get importTitle => '匯入主題 (.json)';
	@override String get pasteBelow => '喺下面貼上 ShonenX 主題 JSON 碼：';
	@override String get pasteClipboard => '從剪貼簿貼上';
	@override String get saveOnly => '只儲存';
	@override String get installApply => '安裝並套用';
	@override String savedNotApplied({required String name}) => '已將「${name}」儲存至自訂主題（未套用）。';
	@override String installedApplied({required String name}) => '已成功安裝並套用「${name}」！';
	@override String invalidJson({required String error}) => '無效嘅 JSON 格式：${error}';
	@override String get snapshotTitle => '儲存目前主題';
	@override String get saveSnapshot => '儲存快照';
	@override String savedSnapshotSnack({required String name}) => '已將「${name}」儲存至你嘅預設！';
	@override String get exportShareTooltip => '匯出 / 分享 JSON';
	@override String get deleteTooltip => '刪除預設';
}

// Path: subtitle
class _Translations$subtitle$yue extends Translations$subtitle$en {
	_Translations$subtitle$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get advancedSettings => '進階設定';
	@override String get customEngineOverlay => '自訂引擎字幕疊加';
	@override String get nativeActiveWarning => '正使用原生字幕，部分外觀設定可能會被忽略。';
	@override String get fontFamily => '字體';
	@override String get sizeScale => '大小縮放';
	@override String get fontColor => '字體顏色';
	@override String get boldText => '粗體文字';
	@override String get lineHeight => '行高';
	@override String get outlineColor => '外框顏色';
	@override String get outlineSize => '外框粗幼';
	@override String get shadowColor => '陰影顏色';
	@override String get shadowBlur => '陰影模糊';
	@override String get bottomPadding => '底部間距';
	@override String get bgPadding => '背景內距';
	@override String get letterSpacing => '字距';
	@override String get wordSpacing => '詞距';
	@override String get hexCodeLabel => '十六進制色碼 (AARRGGBB)';
	@override String get transEnable => '啟用翻譯';
	@override String get transAuto => '自動翻譯';
	@override String get transAutoSubtitle => '當缺少偏好字幕語言時自動翻譯';
	@override String get transStrategy => '策略';
	@override String get transStrategyBulk => '批量（預先載入全集）';
	@override String get transStrategyOnDemand => '按需（即時分段）';
	@override String get transProviderPriority => '供應商優先順序';
	@override String get transApiKeys => 'API 金鑰';
	@override String transConfigured({required String detail}) => '已設定 (${detail})';
	@override String get transSetApiKey => '設定 API 金鑰';
	@override String get transSetAuthKey => '設定驗證金鑰';
	@override String get transSetApiKeyUrl => '設定 API 金鑰同網址';
	@override String get transCalculating => '計算緊...';
	@override String get transFreeNoKey => '免費（無需金鑰）';
	@override String get transKeyMissing => '缺少金鑰';
	@override String get transApiKeyLabel => 'API 金鑰';
	@override String get transModelLabel => '模型';
	@override String get transAuthKeyLabel => '驗證金鑰';
	@override String get transUseDeepLPro => '使用 DeepL Pro API';
	@override String get transBaseUrlLabel => '基礎網址';
	@override String get transDeleteAllConfirm => '刪除所有已儲存嘅離線翻譯？';
}

// Path: theme
class _Translations$theme$yue extends Translations$theme$en {
	_Translations$theme$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get effectsSurfaceStyling => '介面質感';
	@override String get effectsBlendLevel => '色彩融合度';
	@override String get effectsBlendLevelSubtitle => '色彩融入強度';
	@override String get effectsGradientSurfaces => '漸層介面';
	@override String get effectsDisabledWithPureBlack => '使用純黑模式時停用';
	@override String get effectsGradientSurfacesSubtitle => '以細緻漸層取代純色填充';
	@override String get effectsGradientShape => '漸層形狀';
	@override String get effectsGradientAngle => '漸層角度';
	@override String get effectsGradientPalette => '漸層色盤';
	@override String get effectsGradientIntensity => '漸層強度';
	@override String get effectsGradientIntensitySubtitle => '背景上嘅色彩鮮豔度';
	@override String get effectsTextureSection => '紋理';
	@override String get effectsNoiseOverlay => '雜訊紋理疊加';
	@override String get effectsNoiseOverlaySubtitle => '疊加細緻顆粒紋理';
	@override String get effectsNoiseIntensity => '雜訊強度';
	@override String get effectsNoiseIntensitySubtitle => '顆粒紋理強度';
	@override String get wallpaperCustomTitle => '自訂桌布';
	@override String get wallpaperChangeSubtitle => '更改自訂背景圖片';
	@override String get wallpaperSelectSubtitle => '揀選自訂背景圖片';
	@override String get wallpaperCustomizeTitle => '自訂桌布效果';
	@override String get wallpaperCustomizeSubtitle => '調整模糊度、透明度、飽和度同亮度';
	@override String get wallpaperUseColors => '使用桌布色彩';
	@override String get wallpaperUseColorsSubtitle => '從桌布自動產生主題配色';
	@override String get wallpaperRemoveTitle => '移除桌布';
	@override String get wallpaperRemoveSubtitle => '清除自訂背景圖片';
	@override String get wallpaperApplyBtn => '套用桌布';
	@override String countThemes({required String count}) => '${count} 個主題';
	@override String countPalettes({required String count}) => '${count} 個色盤';
}

// Path: onboarding
class _Translations$onboarding$yue extends Translations$onboarding$en {
	_Translations$onboarding$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get skipSetup => '略過設定';
	@override String get welcomeToShonenX => '歡迎使用 ShonenX';
	@override String get whatAreYouExploring => '你想探索啲乜？';
	@override String get community => '社群';
	@override String get accentPalette => '強調色調色板';
	@override String get pureBlackAmoled => '純黑（AMOLED）';
	@override String get browseThemePresets => '瀏覽主題預設';
	@override String get navigationShell => '導覽同介面';
	@override String get layout => '版面配置';
	@override String get style => '樣式';
	@override String get largeScreenTv => '大螢幕同電視';
	@override String get experimentalTvUi => '實驗性電視介面';
	@override String get optimizedForTvDesktopLargeDisplays => '針對電視、桌面同大螢幕優化';
	@override String get cardPresentationStyle => '卡片顯示樣式';
	@override String get browse => '瀏覽';
	@override String get homeFeed => '首頁動態';
	@override String get libraryRows => '收藏庫列';
	@override String get homeDiscovery => '首頁同探索';
	@override String get discoveryEngine => '探索引擎';
	@override String get trackerFeeds => '追蹤器動態';
	@override String get sourceMode => '來源模式';
	@override String get syncSources => '同步同來源';
	@override String get extensionsRuntime => '擴充功能同執行環境';
	@override String get integrationsAlerts => '整合同通知';
	@override String get connectedForGatewaySync => '已連接閘道同步';
	@override String get autoDetectsRunningDiscordApp => '自動偵測運行中嘅 Discord';
	@override String get tokenSignInIsOptionalOnDesktop => '桌面版可以選擇唔用權杖登入。';
	@override String get tokenSignIn => '權杖登入';
	@override String get signInWithDiscordToken => '用 Discord 權杖登入';
	@override String get presencePrivacy => '在線狀態私隱';
	@override String get releaseDownloadAlerts => '上架同下載通知';
	@override String get allowNotifications => '允許通知';
	@override String get exactAlarms => '精確鬧鐘';
	@override String get youReAllSet => '搞掂晒';
	@override String get themeMode => '主題色彩';
	@override String get presets => '預設';
	@override String get trackers => '追蹤器';
	@override String get discordRichPresence => 'DISCORD RICH PRESENCE';
	@override String get discoverStreamReadTrackAnime => '探索、收睇、閱讀同追蹤動畫、漫畫、小說、電影同電視劇。';
	@override String get fineTuneThemeModeAccent => '按你喜好微調主題模式、強調色同精選預設。';
	@override String get deepPitchBlackBackgroundsOled => 'OLED 螢幕專用純黑背景';
	@override String get pickPresetCustomizeHowNavigation => '選擇預設，或者自訂應用程式導覽列同側邊導覽列嘅外觀。';
	@override String get discoveryRowsLoadDynamicallyActive => '探索列會由已啟用嘅擴充功能動態載入。';
	@override String get chooseMetadataEngineToggleWhich => '選擇中繼資料引擎同首頁要顯示嘅部分。';
	@override String get connectTrackingAccountsSetUp => '連接追蹤帳戶，同埋設定串流同閱讀用嘅擴充功能執行環境。';
	@override String get getNotifiedExactMinuteNew => '新一集播出時即刻收到通知，仲可以追蹤背景下載。';
	@override String get shonenxNeedsNotificationAccessKeep => 'ShonenX 需要通知權限先可以畀你收到最新消息。';
	@override String get allowShonenxSchedulePreciseNotifications => '允許 ShonenX 排程準時嘅上架提醒通知。';
	@override String get everythingConfiguredAlwaysFineTune => '全部設定完成。之後可以隨時喺設定入面微調。';
}

// Path: calendar
class _Translations$calendar$yue extends Translations$calendar$en {
	_Translations$calendar$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get filters => '篩選';
	@override String get next => '下一步';
	@override String get today2 => '今日';
	@override String get airing => '播出緊';
	@override String get nextWeek => '下週';
	@override String get previousWeek => '上週';
	@override String get noReleasesScheduled => '冇任何發布排期';
	@override String get calendarSource => '月曆來源';
	@override String get airingCalendar => '播出月曆';
	@override String get thisWeek2 => '呢週';
	@override String get hideAired => '隱藏已播出';
	@override String get failedToLoadSchedule => '載入排程失敗';
	@override String get noCompatibleMediaTypes => '冇任何兼顧嘅媒體類型';
	@override String get searchAnimeRelease => '搜尋動畫發布...';
	@override String get nothingMatchesCurrentFiltersDay => '今日冇任何內容符合而家嘅篩選。試下另一日或者調整篩選。';
	@override String get chooseAnotherCalendarProviderEnable => '揀另一個月曆供應商，或者啟用受支持嘅媒體類型。';
	@override String get countdownNow => '而家';
	@override String get countdownAired => '上回 播出過';
	@override String countdownInDays({required Object d}) => '${d} 日後';
	@override String countdownInHoursMinutes({required Object h, required Object m}) => '${h} 小時 ${m} 分後';
	@override String countdownInMinutes({required Object m}) => '${m} 分後';
	@override String countdownMinutesAgo({required Object m}) => '${m} 分前';
	@override String countdownHoursAgo({required Object h}) => '${h} 小時前';
}

// Path: comments
class _Translations$comments$yue extends Translations$comments$en {
	_Translations$comments$yue._(TranslationsYue root) : this._root = root, super.internal(root);

	final TranslationsYue _root; // ignore: unused_field

	// Translations
	@override String get loadMore => '載入更多';
	@override String get signIn => '登入';
}

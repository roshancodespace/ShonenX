///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

part of 'translations.g.dart';

// Path: <root>
typedef TranslationsEn = Translations; // ignore: unused_element
class Translations with BaseTranslations<AppLocale, Translations> {
	/// Returns the current translations of the given [context].
	///
	/// Usage:
	/// final t = Translations.of(context);
	static Translations of(BuildContext context) => InheritedLocaleData.of<AppLocale, Translations>(context).translations;

	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	Translations({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.en,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  );

	/// Metadata for the translations of <en>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	late final Translations _root = this; // ignore: unused_field

	Translations $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

	// Translations
	late final Translations$nav$en nav = Translations$nav$en.internal(_root);
	late final Translations$common$en common = Translations$common$en.internal(_root);
	late final Translations$home$en home = Translations$home$en.internal(_root);
	late final Translations$discovery$en discovery = Translations$discovery$en.internal(_root);
	late final Translations$details$en details = Translations$details$en.internal(_root);
	late final Translations$player$en player = Translations$player$en.internal(_root);
	late final Translations$reader$en reader = Translations$reader$en.internal(_root);
	late final Translations$library$en library = Translations$library$en.internal(_root);
	late final Translations$tracking$en tracking = Translations$tracking$en.internal(_root);
	late final Translations$downloads$en downloads = Translations$downloads$en.internal(_root);
	late final Translations$settings$en settings = Translations$settings$en.internal(_root);
	late final Translations$tv$en tv = Translations$tv$en.internal(_root);
	late final Translations$episodes$en episodes = Translations$episodes$en.internal(_root);
	late final Translations$chapters$en chapters = Translations$chapters$en.internal(_root);
	late final Translations$results$en results = Translations$results$en.internal(_root);
	late final Translations$notifications$en notifications = Translations$notifications$en.internal(_root);
	late final Translations$items$en items = Translations$items$en.internal(_root);
	late final Translations$history$en history = Translations$history$en.internal(_root);
	late final Translations$ui$en ui = Translations$ui$en.internal(_root);
	late final Translations$about$en about = Translations$about$en.internal(_root);
	late final Translations$addons$en addons = Translations$addons$en.internal(_root);
	late final Translations$cache$en cache = Translations$cache$en.internal(_root);
	late final Translations$content$en content = Translations$content$en.internal(_root);
	late final Translations$permissions$en permissions = Translations$permissions$en.internal(_root);
	late final Translations$source$en source = Translations$source$en.internal(_root);
	late final Translations$updates$en updates = Translations$updates$en.internal(_root);
	late final Translations$backup$en backup = Translations$backup$en.internal(_root);
	late final Translations$download$en download = Translations$download$en.internal(_root);
	late final Translations$security$en security = Translations$security$en.internal(_root);
	late final Translations$discord$en discord = Translations$discord$en.internal(_root);
	late final Translations$extensions$en extensions = Translations$extensions$en.internal(_root);
	late final Translations$troubleshoot$en troubleshoot = Translations$troubleshoot$en.internal(_root);
	late final Translations$appearance$en appearance = Translations$appearance$en.internal(_root);
	late final Translations$picker$en picker = Translations$picker$en.internal(_root);
	late final Translations$card$en card = Translations$card$en.internal(_root);
	late final Translations$episode$en episode = Translations$episode$en.internal(_root);
	late final Translations$header$en header = Translations$header$en.internal(_root);
	late final Translations$presets$en presets = Translations$presets$en.internal(_root);
	late final Translations$subtitle$en subtitle = Translations$subtitle$en.internal(_root);
	late final Translations$theme$en theme = Translations$theme$en.internal(_root);
}

// Path: nav
class Translations$nav$en {
	Translations$nav$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Navigation bar label for Home
	///
	/// en: 'Home'
	String get home => 'Home';

	/// Navigation bar label for Search
	///
	/// en: 'Search'
	String get search => 'Search';

	/// Navigation bar label for Library
	///
	/// en: 'Library'
	String get library => 'Library';

	/// Navigation bar label for Downloads
	///
	/// en: 'Downloads'
	String get downloads => 'Downloads';

	/// Navigation bar label for Settings
	///
	/// en: 'Settings'
	String get settings => 'Settings';

	/// Navigation bar label for Discover
	///
	/// en: 'Discover'
	String get discover => 'Discover';

	/// Options title for nav bar style
	///
	/// en: 'Navigation Bar Preset'
	String get barStylePreset => 'Navigation Bar Preset';

	/// Description for classic nav bar
	///
	/// en: 'Floating container with modern backdrop blur'
	String get barClassicDesc => 'Floating container with modern backdrop blur';

	/// Description for minimal nav bar
	///
	/// en: 'Sleek, transparent floating glass dock style'
	String get barMinimalDesc => 'Sleek, transparent floating glass dock style';

	/// Description for frosted nav bar
	///
	/// en: 'Super-translucent frosted glassmorphism layout'
	String get barFrostedDesc => 'Super-translucent frosted glassmorphism layout';

	/// Description for material nav bar
	///
	/// en: 'Material You rounded capsules with navigation indicators'
	String get barMaterialDesc => 'Material You rounded capsules with navigation indicators';

	/// Description for docked nav bar
	///
	/// en: 'Solid edge-to-edge layout connected to screen bottom'
	String get barDockedDesc => 'Solid edge-to-edge layout connected to screen bottom';
}

// Path: common
class Translations$common$en {
	Translations$common$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Generic cancel button text
	///
	/// en: 'Cancel'
	String get cancel => 'Cancel';

	/// Generic save button text
	///
	/// en: 'Save'
	String get save => 'Save';

	/// Generic confirm button text
	///
	/// en: 'Confirm'
	String get confirm => 'Confirm';

	/// Generic delete button text
	///
	/// en: 'Delete'
	String get delete => 'Delete';

	/// Generic retry button text
	///
	/// en: 'Retry'
	String get retry => 'Retry';

	/// Generic close button text
	///
	/// en: 'Close'
	String get close => 'Close';

	/// Generic done button text
	///
	/// en: 'Done'
	String get done => 'Done';

	/// Generic error text
	///
	/// en: 'Error'
	String get error => 'Error';

	/// Generic loading state text
	///
	/// en: 'Loading...'
	String get loading => 'Loading...';

	/// Generic none text
	///
	/// en: 'None'
	String get none => 'None';

	/// Generic unknown text
	///
	/// en: 'Unknown'
	String get unknown => 'Unknown';

	/// Generic search action text
	///
	/// en: 'Search'
	String get search => 'Search';

	/// Generic filter action text
	///
	/// en: 'Filter'
	String get filter => 'Filter';

	/// Generic clear action text
	///
	/// en: 'Clear'
	String get clear => 'Clear';

	/// Generic back action text
	///
	/// en: 'Back'
	String get back => 'Back';

	/// Generic apply action text
	///
	/// en: 'Apply'
	String get apply => 'Apply';

	/// Generic reset action text
	///
	/// en: 'Reset'
	String get reset => 'Reset';

	/// Generic edit action text
	///
	/// en: 'Edit'
	String get edit => 'Edit';

	/// Generic share action text
	///
	/// en: 'Share'
	String get share => 'Share';

	/// Generic copy action text
	///
	/// en: 'Copy'
	String get copy => 'Copy';

	/// Snackbar message when content is copied
	///
	/// en: 'Copied to clipboard'
	String get copied => 'Copied to clipboard';

	/// Generic refresh action text
	///
	/// en: 'Refresh'
	String get refresh => 'Refresh';

	/// Generic success message title
	///
	/// en: 'Success'
	String get success => 'Success';

	/// Generic warning message title
	///
	/// en: 'Warning'
	String get warning => 'Warning';

	/// Generic failure message
	///
	/// en: 'Failed'
	String get failed => 'Failed';

	/// Generic remove action text
	///
	/// en: 'Remove'
	String get remove => 'Remove';
}

// Path: home
class Translations$home$en {
	Translations$home$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Home section title for watching history
	///
	/// en: 'Continue Watching'
	String get continueWatching => 'Continue Watching';

	/// Home section title for reading history
	///
	/// en: 'Continue Reading'
	String get continueReading => 'Continue Reading';

	/// Home section title for trending anime
	///
	/// en: 'Trending Anime'
	String get trendingAnime => 'Trending Anime';

	/// Home section title for trending manga
	///
	/// en: 'Trending Manga'
	String get trendingManga => 'Trending Manga';

	/// Home section title for top rated anime
	///
	/// en: 'Top Rated Anime'
	String get topRatedAnime => 'Top Rated Anime';

	/// Home section title for top rated manga
	///
	/// en: 'Top Rated Manga'
	String get topRatedManga => 'Top Rated Manga';

	/// Home section title for popular anime
	///
	/// en: 'Popular Anime'
	String get popularAnime => 'Popular Anime';

	/// Home section title for popular manga
	///
	/// en: 'Popular Manga'
	String get popularManga => 'Popular Manga';

	/// Home section title for today's airing schedule
	///
	/// en: 'Airing Today'
	String get airingToday => 'Airing Today';

	/// Home section title for recently updated media
	///
	/// en: 'Recently Updated'
	String get recentlyUpdated => 'Recently Updated';

	/// Home section title for recent episodes
	///
	/// en: 'Recent Episodes'
	String get recentEpisodes => 'Recent Episodes';

	/// Home section title for recent chapters
	///
	/// en: 'Recent Chapters'
	String get recentChapters => 'Recent Chapters';

	/// Action button to view all items in a section
	///
	/// en: 'View All'
	String get viewAll => 'View All';

	/// Localization for homeGoodMorning
	///
	/// en: 'Good morning'
	String get goodMorning => 'Good morning';

	/// Localization for homeGoodAfternoon
	///
	/// en: 'Good afternoon'
	String get goodAfternoon => 'Good afternoon';

	/// Localization for homeGoodEvening
	///
	/// en: 'Good evening'
	String get goodEvening => 'Good evening';

	/// Localization for homeNoActiveSections
	///
	/// en: 'No active sections or sources'
	String get noActiveSections => 'No active sections or sources';

	/// Title for home settings screen
	///
	/// en: 'Home Settings'
	String get settingsTitle => 'Home Settings';

	/// Banner title when source discovery mode is active
	///
	/// en: 'Source Discovery Mode Active'
	String get sourceModeActive => 'Source Discovery Mode Active';

	/// Banner description when source discovery mode is active
	///
	/// en: 'Content extensions only support a single Trending feed. Switch to Tracker Discovery Mode to unlock custom categories (Popular, Upcoming, Top Rated).'
	String get sourceModeBannerDesc => 'Content extensions only support a single Trending feed. Switch to Tracker Discovery Mode to unlock custom categories (Popular, Upcoming, Top Rated).';

	/// Subtitle for continue media section in home settings
	///
	/// en: '{mediaType: String} • Continue Progress'
	String continueProgressSubtitle({required String mediaType}) => '${mediaType} • Continue Progress';

	/// Fallback tracker label in home settings
	///
	/// en: 'Auto Source'
	String get autoSource => 'Auto Source';

	/// Tooltip/title for adding a home section
	///
	/// en: 'Add Section'
	String get addSection => 'Add Section';

	/// Sheet title for editing a home section
	///
	/// en: 'Edit Section'
	String get editSection => 'Edit Section';

	/// Sheet title for section options
	///
	/// en: 'Section Options'
	String get sectionOptions => 'Section Options';

	/// Dropdown label for section type
	///
	/// en: 'Section Type'
	String get sectionType => 'Section Type';

	/// Section type label for discovery feed
	///
	/// en: 'Discovery Feed'
	String get discoveryFeed => 'Discovery Feed';

	/// Section type label for continue progress
	///
	/// en: 'Continue Progress'
	String get continueProgress => 'Continue Progress';

	/// Section type label for library list
	///
	/// en: 'Library List'
	String get libraryList => 'Library List';

	/// Suffix when all items of a section type are already added
	///
	/// en: ' (All added)'
	String get allAdded => ' (All added)';

	/// Suffix when continue progress section is already added
	///
	/// en: ' (Already added)'
	String get alreadyAdded => ' (Already added)';

	/// Dropdown label for media type
	///
	/// en: 'Media Type'
	String get mediaType => 'Media Type';

	/// Dropdown label for category
	///
	/// en: 'Category'
	String get category => 'Category';

	/// Helper text when categories are locked in source discovery mode
	///
	/// en: 'Categories are locked to Trending in Source Discovery Mode.'
	String get categoriesLockedHelper => 'Categories are locked to Trending in Source Discovery Mode.';

	/// Dropdown label for library list status
	///
	/// en: 'List to Display'
	String get listToDisplay => 'List to Display';

	/// Dropdown label for data source
	///
	/// en: 'Data Source'
	String get dataSource => 'Data Source';

	/// Dropdown item for auto default data source
	///
	/// en: 'Auto (Default)'
	String get autoDefault => 'Auto (Default)';

	/// TextField label for section title
	///
	/// en: 'Section Title'
	String get sectionTitle => 'Section Title';

	/// Auto title prefix for library status section
	///
	/// en: 'My {status: String}'
	String myStatusPrefix({required String status}) => 'My ${status}';
}

// Path: discovery
class Translations$discovery$en {
	Translations$discovery$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Search field placeholder
	///
	/// en: 'Search anime, manga, characters...'
	String get searchHint => 'Search anime, manga, characters...';

	/// Empty search results state
	///
	/// en: 'No results found'
	String get noResults => 'No results found';

	/// Genre filter header
	///
	/// en: 'Genres'
	String get genres => 'Genres';

	/// Season filter header
	///
	/// en: 'Seasons'
	String get seasons => 'Seasons';

	/// Year filter header
	///
	/// en: 'Year'
	String get year => 'Year';

	/// Media format filter header
	///
	/// en: 'Format'
	String get format => 'Format';

	/// Media status filter header
	///
	/// en: 'Status'
	String get status => 'Status';
}

// Path: details
class Translations$details$en {
	Translations$details$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Episodes section header in media details
	///
	/// en: 'Episodes'
	String get episodes => 'Episodes';

	/// Chapters section header in media details
	///
	/// en: 'Chapters'
	String get chapters => 'Chapters';

	/// Synopsis section header in media details
	///
	/// en: 'Synopsis'
	String get synopsis => 'Synopsis';

	/// Genres label in media details
	///
	/// en: 'Genres'
	String get genres => 'Genres';

	/// Status label in media details
	///
	/// en: 'Status'
	String get status => 'Status';

	/// Airing date label
	///
	/// en: 'Airing Date'
	String get airingDate => 'Airing Date';

	/// Score label
	///
	/// en: 'Score'
	String get score => 'Score';

	/// Rank label
	///
	/// en: 'Rank'
	String get rank => 'Rank';

	/// Studios label
	///
	/// en: 'Studios'
	String get studios => 'Studios';

	/// Author label
	///
	/// en: 'Author'
	String get author => 'Author';

	/// Primary action button to watch anime
	///
	/// en: 'Watch Now'
	String get watchNow => 'Watch Now';

	/// Primary action button to read manga
	///
	/// en: 'Read Now'
	String get readNow => 'Read Now';

	/// Action button to add media to user library
	///
	/// en: 'Add to Library'
	String get addToLibrary => 'Add to Library';

	/// Indicator that media is already in library
	///
	/// en: 'In Library'
	String get inLibrary => 'In Library';

	/// Action button to share media link
	///
	/// en: 'Share Media'
	String get shareMedia => 'Share Media';

	/// Characters section header in media details
	///
	/// en: 'Characters'
	String get characters => 'Characters';

	/// Staff section header in media details
	///
	/// en: 'Staff'
	String get staff => 'Staff';

	/// Trailers section header in media details
	///
	/// en: 'Trailers'
	String get trailers => 'Trailers';

	/// Related media section header
	///
	/// en: 'Relations'
	String get relations => 'Relations';

	/// Recommended media section header
	///
	/// en: 'Recommendations'
	String get recommendations => 'Recommendations';

	/// Empty state for episodes
	///
	/// en: 'No episodes found for this source'
	String get noEpisodesFound => 'No episodes found for this source';

	/// Empty state for chapters
	///
	/// en: 'No chapters found for this source'
	String get noChaptersFound => 'No chapters found for this source';

	/// Localization for detailsAbout
	///
	/// en: 'About'
	String get about => 'About';

	/// Localization for detailsDiscussion
	///
	/// en: 'Discussion'
	String get discussion => 'Discussion';

	/// Localization for detailsInformation
	///
	/// en: 'Information'
	String get information => 'Information';

	/// Localization for detailsStudio
	///
	/// en: 'Studio'
	String get studio => 'Studio';

	/// Localization for detailsDuration
	///
	/// en: 'Duration'
	String get duration => 'Duration';

	/// Localization for detailsMinutes
	///
	/// en: '{count: int} mins'
	String minutes({required int count}) => '${count} mins';

	/// Localization for detailsVolumes
	///
	/// en: 'Volumes'
	String get volumes => 'Volumes';

	/// Localization for detailsFavorites
	///
	/// en: 'Favorites'
	String get favorites => 'Favorites';

	/// Localization for detailsPopularity
	///
	/// en: 'Popularity'
	String get popularity => 'Popularity';

	/// Localization for detailsAlternativeTitles
	///
	/// en: 'Alternative Titles'
	String get alternativeTitles => 'Alternative Titles';

	/// Localization for detailsTags
	///
	/// en: 'Tags'
	String get tags => 'Tags';

	/// Localization for detailsExternalLinks
	///
	/// en: 'External Links'
	String get externalLinks => 'External Links';

	/// Localization for detailsAddTracker
	///
	/// en: 'Add Tracker'
	String get addTracker => 'Add Tracker';

	/// Localization for detailsManageTrackers
	///
	/// en: 'Manage Trackers'
	String get manageTrackers => 'Manage Trackers';

	/// Localization for detailsSyncError
	///
	/// en: 'Sync Error'
	String get syncError => 'Sync Error';

	/// Localization for detailsManualMatch
	///
	/// en: 'Manual Match'
	String get manualMatch => 'Manual Match';

	/// Localization for detailsRetrySearch
	///
	/// en: 'Retry Search'
	String get retrySearch => 'Retry Search';

	/// Label for detailsEnglish
	///
	/// en: 'English'
	String get english => 'English';

	/// Label for detailsRomaji
	///
	/// en: 'Romaji'
	String get romaji => 'Romaji';

	/// Label for detailsNative
	///
	/// en: 'Native'
	String get native => 'Native';

	/// Label for detailsSynonyms
	///
	/// en: 'Synonyms'
	String get synonyms => 'Synonyms';
}

// Path: player
class Translations$player$en {
	Translations$player$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Player quality settings option
	///
	/// en: 'Quality'
	String get quality => 'Quality';

	/// Player server selection option
	///
	/// en: 'Server'
	String get server => 'Server';

	/// Playback speed selection option
	///
	/// en: 'Speed'
	String get speed => 'Speed';

	/// Player audio track selection option
	///
	/// en: 'Audio Track'
	String get audioTrack => 'Audio Track';

	/// Player subtitle track selection option
	///
	/// en: 'Subtitles'
	String get subtitleTrack => 'Subtitles';

	/// Auto play toggle label
	///
	/// en: 'Auto Play'
	String get autoPlay => 'Auto Play';

	/// Auto skip intro toggle label
	///
	/// en: 'Auto Skip Intro'
	String get autoSkipIntro => 'Auto Skip Intro';

	/// Auto skip outro toggle label
	///
	/// en: 'Auto Skip Outro'
	String get autoSkipOutro => 'Auto Skip Outro';

	/// Next episode button tooltip
	///
	/// en: 'Next Episode'
	String get nextEpisode => 'Next Episode';

	/// Previous episode button tooltip
	///
	/// en: 'Previous Episode'
	String get previousEpisode => 'Previous Episode';

	/// Lock video controls button tooltip
	///
	/// en: 'Lock Controls'
	String get lockControls => 'Lock Controls';

	/// Unlock video controls button tooltip
	///
	/// en: 'Unlock Controls'
	String get unlockControls => 'Unlock Controls';

	/// Aspect ratio settings option
	///
	/// en: 'Aspect Ratio'
	String get aspectRatio => 'Aspect Ratio';

	/// Fit video to screen option
	///
	/// en: 'Fit to Screen'
	String get fitToScreen => 'Fit to Screen';

	/// Error message when video playback fails
	///
	/// en: 'Playback Error'
	String get playbackError => 'Playback Error';

	/// Message when current video source fails
	///
	/// en: 'Source unavailable, please try another server'
	String get sourceUnavailable => 'Source unavailable, please try another server';

	/// Buffering status indicator
	///
	/// en: 'Buffering...'
	String get buffering => 'Buffering...';

	/// Subtitle translation settings title
	///
	/// en: 'Subtitle Translation'
	String get subtitleTranslation => 'Subtitle Translation';

	/// Subtitle translation target language label
	///
	/// en: 'Target Language'
	String get subtitleTargetLanguage => 'Target Language';

	/// Section title for video engine and preferences
	///
	/// en: 'Video Engine & Preferences'
	String get videoEngineSection => 'Video Engine & Preferences';

	/// Title for Media Kit (MPV) engine
	///
	/// en: 'Media Kit (MPV)'
	String get mediaKitTitle => 'Media Kit (MPV)';

	/// Subtitle for Media Kit (MPV) engine
	///
	/// en: 'Standalone player engine with advanced subtitle & shader support'
	String get mediaKitSubtitle => 'Standalone player engine with advanced subtitle & shader support';

	/// Title for Better Player (ExoPlayer)
	///
	/// en: 'Better Player (ExoPlayer)'
	String get betterPlayerTitle => 'Better Player (ExoPlayer)';

	/// Subtitle for Better Player (ExoPlayer)
	///
	/// en: 'Official Android native video rendering engine'
	String get betterPlayerSubtitle => 'Official Android native video rendering engine';

	/// Section title for playback defaults
	///
	/// en: 'Playback Defaults'
	String get playbackDefaultsSection => 'Playback Defaults';

	/// Dropdown title for default server type
	///
	/// en: 'Default Server Type (Sub / Dub)'
	String get defaultServerType => 'Default Server Type (Sub / Dub)';

	/// Server type Any
	///
	/// en: 'Any'
	String get serverAny => 'Any';

	/// Dropdown title for default video quality
	///
	/// en: 'Default Video Quality'
	String get defaultVideoQuality => 'Default Video Quality';

	/// Dropdown item for custom value
	///
	/// en: 'Custom...'
	String get customOption => 'Custom...';

	/// Dialog title for custom video quality
	///
	/// en: 'Custom Video Quality'
	String get customVideoQualityTitle => 'Custom Video Quality';

	/// Hint for custom video quality input
	///
	/// en: 'e.g. 4K, 2160p, 1440p, 1080p'
	String get customVideoQualityHint => 'e.g. 4K, 2160p, 1440p, 1080p';

	/// Dropdown title for default audio language
	///
	/// en: 'Default Audio Language'
	String get defaultAudioLang => 'Default Audio Language';

	/// Dialog title for custom audio language
	///
	/// en: 'Custom Audio Language'
	String get customAudioLangTitle => 'Custom Audio Language';

	/// Hint for custom audio language input
	///
	/// en: 'e.g. jpn, eng, spa, de'
	String get customAudioLangHint => 'e.g. jpn, eng, spa, de';

	/// Dropdown title for default subtitle language
	///
	/// en: 'Default Subtitle Language'
	String get defaultSubtitleLang => 'Default Subtitle Language';

	/// Dialog title for custom subtitle language
	///
	/// en: 'Custom Subtitle Language'
	String get customSubtitleLangTitle => 'Custom Subtitle Language';

	/// Hint for custom subtitle language input
	///
	/// en: 'e.g. eng, spa, ger, ja'
	String get customSubtitleLangHint => 'e.g. eng, spa, ger, ja';

	/// Section title for auto-next and quick skip
	///
	/// en: 'Auto-Next & Quick Skip'
	String get autoNextQuickSkipSection => 'Auto-Next & Quick Skip';

	/// Switch title for auto-switching to next episode
	///
	/// en: 'Auto-Switch to Next Episode'
	String get autoSwitchNextEpisode => 'Auto-Switch to Next Episode';

	/// Switch subtitle for auto-switching to next episode
	///
	/// en: 'Automatically load next episode when countdown finishes or video ends'
	String get autoSwitchNextEpisodeSubtitle => 'Automatically load next episode when countdown finishes or video ends';

	/// Dropdown title for next episode prompt threshold
	///
	/// en: 'Next Episode Prompt Threshold'
	String get nextEpisodePromptThreshold => 'Next Episode Prompt Threshold';

	/// Dropdown item showing seconds before end
	///
	/// en: '{seconds: String}s before end'
	String secondsBeforeEnd({required String seconds}) => '${seconds}s before end';

	/// Switch title for showing quick skip button
	///
	/// en: 'Show Quick Skip Button'
	String get showQuickSkip => 'Show Quick Skip Button';

	/// Switch subtitle for showing quick skip button
	///
	/// en: 'Display quick seek button (+Xs) during playback'
	String get showQuickSkipSubtitle => 'Display quick seek button (+Xs) during playback';

	/// Dropdown title for quick skip duration
	///
	/// en: 'Quick Skip Duration'
	String get quickSkipDuration => 'Quick Skip Duration';

	/// Section title for subtitles and gestures
	///
	/// en: 'Subtitles & Gestures'
	String get subtitlesGesturesSection => 'Subtitles & Gestures';

	/// Tile and sheet title for subtitle preferences
	///
	/// en: 'Subtitle Preferences'
	String get subtitlePreferences => 'Subtitle Preferences';

	/// Tile subtitle for subtitle preferences
	///
	/// en: 'Customize subtitle appearance and rendering engine'
	String get subtitlePreferencesSubtitle => 'Customize subtitle appearance and rendering engine';

	/// Tile subtitle for subtitle translation
	///
	/// en: 'Configure AI translation providers, API keys, and auto-translation'
	String get subtitleTranslationSubtitle => 'Configure AI translation providers, API keys, and auto-translation';

	/// Tile and sheet title for gesture area
	///
	/// en: 'Gesture Area'
	String get gestureArea => 'Gesture Area';

	/// Tile subtitle for gesture area
	///
	/// en: 'Customize active zones for volume and brightness'
	String get gestureAreaSubtitle => 'Customize active zones for volume and brightness';

	/// Switch title for enabling gestures
	///
	/// en: 'Enable Gestures'
	String get enableGestures => 'Enable Gestures';

	/// Switch subtitle for enabling gestures
	///
	/// en: 'Allow swiping to seek, change volume, and brightness'
	String get enableGesturesSubtitle => 'Allow swiping to seek, change volume, and brightness';

	/// Switch title for swapping volume and brightness gestures
	///
	/// en: 'Swap Volume & Brightness'
	String get swapVolumeBrightness => 'Swap Volume & Brightness';

	/// Switch subtitle for swapping volume and brightness gestures
	///
	/// en: 'Place Volume on the left and Brightness on the right'
	String get swapVolumeBrightnessSubtitle => 'Place Volume on the left and Brightness on the right';

	/// Setting title for pausing playback when opening the notification shade or control panel
	///
	/// en: 'Pause on Notification / Control Panel'
	String get pauseOnInactive => 'Pause on Notification / Control Panel';

	/// Setting subtitle for pausing playback when opening the notification shade or control panel
	///
	/// en: 'Automatically pause playback when pulling down the notification shade or control panel'
	String get pauseOnInactiveSubtitle => 'Automatically pause playback when pulling down the notification shade or control panel';
}

// Path: reader
class Translations$reader$en {
	Translations$reader$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Reader mode settings option
	///
	/// en: 'Reading Mode'
	String get mode => 'Reading Mode';

	/// Continuous vertical webtoon reading mode
	///
	/// en: 'Webtoon'
	String get modeWebtoon => 'Webtoon';

	/// Paged reading mode
	///
	/// en: 'Paged'
	String get modePaged => 'Paged';

	/// Continuous horizontal reading mode
	///
	/// en: 'Continuous'
	String get modeContinuous => 'Continuous';

	/// Reading direction settings option
	///
	/// en: 'Reading Direction'
	String get readingDirection => 'Reading Direction';

	/// Left to right reading direction
	///
	/// en: 'Left to Right'
	String get leftToRight => 'Left to Right';

	/// Right to left reading direction (Manga)
	///
	/// en: 'Right to Left'
	String get rightToLeft => 'Right to Left';

	/// Vertical reading direction
	///
	/// en: 'Vertical'
	String get vertical => 'Vertical';

	/// Reader background color settings option
	///
	/// en: 'Background Color'
	String get backgroundColor => 'Background Color';

	/// Fit manga page to screen width
	///
	/// en: 'Fit Width'
	String get fitWidth => 'Fit Width';

	/// Fit manga page to screen height
	///
	/// en: 'Fit Height'
	String get fitHeight => 'Fit Height';

	/// Zoom label
	///
	/// en: 'Zoom'
	String get zoom => 'Zoom';

	/// Page indicator in manga reader
	///
	/// en: 'Page {current: int} of {total: int}'
	String pageNumber({required int current, required int total}) => 'Page ${current} of ${total}';

	/// Localization for readerPreviousChapter
	///
	/// en: 'Previous Chapter'
	String get previousChapter => 'Previous Chapter';

	/// Localization for readerNextChapter
	///
	/// en: 'Next Chapter'
	String get nextChapter => 'Next Chapter';

	/// Localization for readerPreviousPage
	///
	/// en: 'Previous Page'
	String get previousPage => 'Previous Page';

	/// Localization for readerNextPage
	///
	/// en: 'Next Page'
	String get nextPage => 'Next Page';

	/// Localization for readerChaptersList
	///
	/// en: 'Chapters List'
	String get chaptersList => 'Chapters List';

	/// Localization for readerSettings
	///
	/// en: 'Reader Settings'
	String get settings => 'Reader Settings';

	/// Black reader background option
	///
	/// en: 'Black'
	String get bgBlack => 'Black';

	/// Dark grey reader background option
	///
	/// en: 'Dark Grey'
	String get bgDarkGrey => 'Dark Grey';

	/// White reader background option
	///
	/// en: 'White'
	String get bgWhite => 'White';

	/// Page transition setting title
	///
	/// en: 'Page Transition'
	String get pageTransition => 'Page Transition';

	/// Section title for reader controls and behavior
	///
	/// en: 'Controls & Behavior'
	String get controlsBehavior => 'Controls & Behavior';

	/// Mini status pill switch title
	///
	/// en: 'Mini Status Pill'
	String get miniStatusPill => 'Mini Status Pill';

	/// Mini status pill switch subtitle
	///
	/// en: 'Show page number & progress when controls are hidden'
	String get miniStatusPillSubtitle => 'Show page number & progress when controls are hidden';

	/// Tap to turn pages switch title
	///
	/// en: 'Tap to Turn Pages'
	String get tapToTurnPages => 'Tap to Turn Pages';

	/// Tap to turn pages switch subtitle
	///
	/// en: 'Tap screen edges to turn pages, center to show controls'
	String get tapToTurnPagesSubtitle => 'Tap screen edges to turn pages, center to show controls';

	/// Keep screen awake switch title
	///
	/// en: 'Keep Screen Awake'
	String get keepScreenAwake => 'Keep Screen Awake';

	/// Keep screen awake switch subtitle
	///
	/// en: 'Prevent display from sleeping while reading'
	String get keepScreenAwakeSubtitle => 'Prevent display from sleeping while reading';
}

// Path: library
class Translations$library$en {
	Translations$library$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Library tab label for anime
	///
	/// en: 'Anime'
	String get animeTab => 'Anime';

	/// Library tab label for manga
	///
	/// en: 'Manga'
	String get mangaTab => 'Manga';

	/// Empty library headline
	///
	/// en: 'Your library is empty'
	String get empty => 'Your library is empty';

	/// Empty library subtext
	///
	/// en: 'Track your favorite anime and manga here'
	String get emptyDescription => 'Track your favorite anime and manga here';

	/// Localization for libraryFromLibrary
	///
	/// en: 'From Library'
	String get fromLibrary => 'From Library';

	/// Localization for libraryCloud
	///
	/// en: 'Cloud Library'
	String get cloud => 'Cloud Library';

	/// Localization for libraryLocal
	///
	/// en: 'Local Library'
	String get local => 'Local Library';

	/// Localization for libraryEmptyList
	///
	/// en: 'Empty list'
	String get emptyList => 'Empty list';
}

// Path: tracking
class Translations$tracking$en {
	Translations$tracking$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Tracking settings and status title
	///
	/// en: 'Tracking'
	String get title => 'Tracking';

	/// Tracker connected status
	///
	/// en: 'Connected as {username: String}'
	String connectedAs({required String username}) => 'Connected as ${username}';

	/// Tracker not connected status
	///
	/// en: 'Not Connected'
	String get notConnected => 'Not Connected';

	/// Button to connect AniList account
	///
	/// en: 'Connect AniList'
	String get connectAnilist => 'Connect AniList';

	/// Button to connect MyAnimeList account
	///
	/// en: 'Connect MyAnimeList'
	String get connectMal => 'Connect MyAnimeList';

	/// Anime tracking status: Watching
	///
	/// en: 'Watching'
	String get statusWatching => 'Watching';

	/// Manga tracking status: Reading
	///
	/// en: 'Reading'
	String get statusReading => 'Reading';

	/// Tracking status: Completed
	///
	/// en: 'Completed'
	String get statusCompleted => 'Completed';

	/// Anime tracking status: Plan to Watch
	///
	/// en: 'Plan to Watch'
	String get statusPlanToWatch => 'Plan to Watch';

	/// Manga tracking status: Plan to Read
	///
	/// en: 'Plan to Read'
	String get statusPlanToRead => 'Plan to Read';

	/// Tracking status: On Hold
	///
	/// en: 'On Hold'
	String get statusOnHold => 'On Hold';

	/// Tracking status: Dropped
	///
	/// en: 'Dropped'
	String get statusDropped => 'Dropped';

	/// Action to update tracking progress
	///
	/// en: 'Update Progress'
	String get updateProgress => 'Update Progress';

	/// Tracking score label
	///
	/// en: 'Score'
	String get score => 'Score';

	/// Title for tracking & sync screen
	///
	/// en: 'Tracking & Sync'
	String get syncTitle => 'Tracking & Sync';

	/// Dialog title for tracker API credentials
	///
	/// en: '{tracker: String} Credentials'
	String credentialsTitle({required String tracker}) => '${tracker} Credentials';

	/// Dialog description for custom tracker credentials
	///
	/// en: 'Provide your own API Client ID and Secret. This overrides the default bundled credentials. Leave blank or click Reset to use the default credentials.'
	String get credentialsBody => 'Provide your own API Client ID and Secret. This overrides the default bundled credentials.\nLeave blank or click Reset to use the default credentials.';

	/// Label showing active redirect URI
	///
	/// en: 'Active Redirect URI ({mode: String} mode):'
	String activeRedirectUri({required String mode}) => 'Active Redirect URI (${mode} mode):';

	/// TextField label for Client ID
	///
	/// en: 'Client ID'
	String get clientId => 'Client ID';

	/// TextField label for Client Secret
	///
	/// en: 'Client Secret'
	String get clientSecret => 'Client Secret';

	/// TextField hint to leave empty for default
	///
	/// en: 'Leave empty for default'
	String get leaveEmptyDefault => 'Leave empty for default';

	/// Snackbar when custom credentials are reset
	///
	/// en: 'Reset {tracker: String} credentials to default'
	String credentialsResetSnack({required String tracker}) => 'Reset ${tracker} credentials to default';

	/// Title for OAuth authentication method
	///
	/// en: 'OAuth Authentication Method'
	String get oAuthMethod => 'OAuth Authentication Method';

	/// OAuth mode Auto
	///
	/// en: 'Auto'
	String get authAuto => 'Auto';

	/// OAuth mode Browser
	///
	/// en: 'Browser'
	String get authBrowser => 'Browser';

	/// OAuth mode WebView
	///
	/// en: 'WebView'
	String get authWebview => 'WebView';

	/// Slider title for sync threshold
	///
	/// en: 'Sync Threshold'
	String get syncThreshold => 'Sync Threshold';

	/// Slider subtitle for sync threshold
	///
	/// en: 'Mark episode as watched after {percent: String}% runtime'
	String syncThresholdSubtitle({required String percent}) => 'Mark episode as watched after ${percent}% runtime';

	/// Section title for tracking automation
	///
	/// en: 'Automation'
	String get automationSection => 'Automation';

	/// Switch title for auto-link trackers
	///
	/// en: 'Auto-Link Trackers'
	String get autoLink => 'Auto-Link Trackers';

	/// Switch subtitle for auto-link trackers
	///
	/// en: 'Automatically create mappings with active trackers when matching IDs are found'
	String get autoLinkSubtitle => 'Automatically create mappings with active trackers when matching IDs are found';

	/// Heading inside auto-link info sheet
	///
	/// en: 'Automatically connect tracker entries'
	String get autoLinkSheetHeading => 'Automatically connect tracker entries';

	/// Body inside auto-link info sheet
	///
	/// en: 'Normally you need to manually link anime and manga to your trackers. With Auto-Link Trackers enabled, ShonenX automatically creates mappings with your active trackers whenever matching IDs are found.'
	String get autoLinkSheetBody => 'Normally you need to manually link anime and manga to your trackers. With Auto-Link Trackers enabled, ShonenX automatically creates mappings with your active trackers whenever matching IDs are found.';

	/// Highlighted box inside auto-link info sheet
	///
	/// en: 'If a media is already in your cloud tracker library, its status and progress will appear instantly without manual linking. Watched episodes and read chapters will also sync progress automatically.'
	String get autoLinkSheetHighlight => 'If a media is already in your cloud tracker library, its status and progress will appear instantly without manual linking. Watched episodes and read chapters will also sync progress automatically.';

	/// Bold prefix for best results tip
	///
	/// en: 'Best results: '
	String get bestResultsPrefix => 'Best results: ';

	/// Body for best results tip
	///
	/// en: 'Use the same service for both your Discovery Source and Primary Tracker (for example, AniList + AniList).'
	String get bestResultsBody => 'Use the same service for both your Discovery Source and Primary Tracker (for example, AniList + AniList).';

	/// Footer note inside auto-link info sheet
	///
	/// en: 'When disabled, tracker mappings will never be created automatically and unlinked media will not sync.'
	String get autoLinkFooter => 'When disabled, tracker mappings will never be created automatically and unlinked media will not sync.';

	/// Section title for trackers list
	///
	/// en: 'Trackers'
	String get trackersSection => 'Trackers';

	/// Guest username label
	///
	/// en: 'Guest'
	String get guest => 'Guest';

	/// Badge suffix for primary tracker
	///
	/// en: ' (Primary)'
	String get primaryBadge => ' (Primary)';

	/// Status label while logging into tracker
	///
	/// en: 'Logging in...'
	String get loggingIn => 'Logging in...';

	/// Subtitle showing logged-in username
	///
	/// en: 'Logged in as {username: String}'
	String loggedInAs({required String username}) => 'Logged in as ${username}';

	/// Subtitle when tracker API credentials are missing
	///
	/// en: 'Missing API Credentials'
	String get missingApiCreds => 'Missing API Credentials';

	/// Subtitle when not logged into tracker
	///
	/// en: 'Not logged in'
	String get notLoggedIn => 'Not logged in';

	/// Tooltip for custom API credentials button
	///
	/// en: 'Custom API Credentials'
	String get customApiCredsTooltip => 'Custom API Credentials';

	/// Button label to add API credentials
	///
	/// en: 'Add Credentials'
	String get addCredentials => 'Add Credentials';

	/// Button label to log in
	///
	/// en: 'Login'
	String get login => 'Login';
}

// Path: downloads
class Translations$downloads$en {
	Translations$downloads$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Downloads screen and section title
	///
	/// en: 'Downloads'
	String get title => 'Downloads';

	/// Active downloads tab
	///
	/// en: 'Active'
	String get active => 'Active';

	/// Completed downloads tab
	///
	/// en: 'Completed'
	String get completed => 'Completed';

	/// Action button to pause all downloads
	///
	/// en: 'Pause All'
	String get pauseAll => 'Pause All';

	/// Action button to resume all downloads
	///
	/// en: 'Resume All'
	String get resumeAll => 'Resume All';

	/// Action button to cancel all downloads
	///
	/// en: 'Cancel All'
	String get cancelAll => 'Cancel All';

	/// Empty state for downloads
	///
	/// en: 'No downloads yet'
	String get noDownloads => 'No downloads yet';

	/// Confirmation message before deleting a downloaded episode
	///
	/// en: 'Are you sure you want to delete this download?'
	String get deleteConfirm => 'Are you sure you want to delete this download?';

	/// Pluralized download count
	///
	/// en: '(zero) {No downloads} (one) {1 download} (other) {{count: int} downloads}'
	String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count,
		zero: 'No downloads',
		one: '1 download',
		other: '${count} downloads',
	);

	/// Localization for downloadsQueue
	///
	/// en: 'Queue'
	String get queue => 'Queue';

	/// Localization for downloadsOfflineFiles
	///
	/// en: 'Offline Files'
	String get offlineFiles => 'Offline Files';

	/// Localization for downloadsQueueEmpty
	///
	/// en: 'Queue is empty'
	String get queueEmpty => 'Queue is empty';

	/// Localization for downloadsQueueEmptySubtitle
	///
	/// en: 'Active downloads will appear here'
	String get queueEmptySubtitle => 'Active downloads will appear here';
}

// Path: settings
class Translations$settings$en {
	Translations$settings$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Main settings screen title
	///
	/// en: 'Settings'
	String get title => 'Settings';

	/// General settings section title
	///
	/// en: 'General'
	String get general => 'General';

	/// Appearance settings title
	///
	/// en: 'Appearance'
	String get appearance => 'Appearance';

	/// Appearance settings subtitle
	///
	/// en: 'Theme, pure black, accent colors'
	String get appearanceSubtitle => 'Theme, pure black, accent colors';

	/// Player settings title
	///
	/// en: 'Player'
	String get player => 'Player';

	/// Player settings subtitle
	///
	/// en: 'Gestures, default quality, skips'
	String get playerSubtitle => 'Gestures, default quality, skips';

	/// Reader settings title
	///
	/// en: 'Reader'
	String get reader => 'Reader';

	/// Reader settings subtitle
	///
	/// en: 'Reading mode, background, scale'
	String get readerSubtitle => 'Reading mode, background, scale';

	/// Extensions settings title
	///
	/// en: 'Extensions'
	String get extensions => 'Extensions';

	/// Extensions settings subtitle
	///
	/// en: 'External runtime engines & native sources'
	String get extensionsSubtitle => 'External runtime engines & native sources';

	/// Addons settings title
	///
	/// en: 'Addons'
	String get addons => 'Addons';

	/// Addons settings subtitle
	///
	/// en: 'Torrent engines & streaming helpers'
	String get addonsSubtitle => 'Torrent engines & streaming helpers';

	/// Downloads settings title
	///
	/// en: 'Downloads'
	String get downloads => 'Downloads';

	/// Downloads settings subtitle
	///
	/// en: 'Download location, file naming'
	String get downloadsSubtitle => 'Download location, file naming';

	/// Content settings title
	///
	/// en: 'Content'
	String get content => 'Content';

	/// Content settings subtitle
	///
	/// en: 'Content filters, 18+ toggle'
	String get contentSubtitle => 'Content filters, 18+ toggle';

	/// Security settings title
	///
	/// en: 'Security & Privacy'
	String get security => 'Security & Privacy';

	/// Security settings subtitle
	///
	/// en: 'PIN lock, biometrics, app protection'
	String get securitySubtitle => 'PIN lock, biometrics, app protection';

	/// Tracking settings title
	///
	/// en: 'Tracking'
	String get tracking => 'Tracking';

	/// Tracking settings subtitle
	///
	/// en: 'AniList, MyAnimeList connections'
	String get trackingSubtitle => 'AniList, MyAnimeList connections';

	/// Backup settings title
	///
	/// en: 'Backup & Restore'
	String get backup => 'Backup & Restore';

	/// Backup settings subtitle
	///
	/// en: 'Export or import your data'
	String get backupSubtitle => 'Export or import your data';

	/// UI settings title
	///
	/// en: 'UI'
	String get ui => 'UI';

	/// UI settings subtitle
	///
	/// en: 'UI settings, cards, layouts'
	String get uiSubtitle => 'UI settings, cards, layouts';

	/// Home settings title
	///
	/// en: 'Home'
	String get home => 'Home';

	/// Home settings subtitle
	///
	/// en: 'Home screen settings and sections'
	String get homeSubtitle => 'Home screen settings and sections';

	/// Notifications settings title
	///
	/// en: 'Notifications'
	String get notifications => 'Notifications';

	/// Notifications settings subtitle
	///
	/// en: 'Manage active subscriptions and reminders'
	String get notificationsSubtitle => 'Manage active subscriptions and reminders';

	/// Cache settings title
	///
	/// en: 'Cache Manager'
	String get cache => 'Cache Manager';

	/// Cache settings subtitle
	///
	/// en: 'Clear cache and thumbnails'
	String get cacheSubtitle => 'Clear cache and thumbnails';

	/// Updates settings title
	///
	/// en: 'Updates'
	String get updates => 'Updates';

	/// Updates settings subtitle
	///
	/// en: 'Check for updates and release preferences'
	String get updatesSubtitle => 'Check for updates and release preferences';

	/// About settings title
	///
	/// en: 'About'
	String get about => 'About';

	/// About settings subtitle
	///
	/// en: 'Version, developer, and links'
	String get aboutSubtitle => 'Version, developer, and links';

	/// Discord settings title
	///
	/// en: 'Discord RPC'
	String get discordRpc => 'Discord RPC';

	/// Discord settings subtitle
	///
	/// en: 'Send Rich Presence to Discord'
	String get discordRpcSubtitle => 'Send Rich Presence to Discord';

	/// Troubleshoot settings title
	///
	/// en: 'Troubleshoot & Repair'
	String get troubleshoot => 'Troubleshoot & Repair';

	/// Troubleshoot settings subtitle
	///
	/// en: 'Force fix missing episodes and broken matches'
	String get troubleshootSubtitle => 'Force fix missing episodes and broken matches';

	/// Debug settings title
	///
	/// en: 'Debug'
	String get debug => 'Debug';

	/// Debug settings subtitle
	///
	/// en: 'Test notifications and UI components'
	String get debugSubtitle => 'Test notifications and UI components';

	/// Logs settings title
	///
	/// en: 'Logs'
	String get logs => 'Logs';

	/// Logs settings subtitle
	///
	/// en: 'View, copy, and export app logs'
	String get logsSubtitle => 'View, copy, and export app logs';

	/// Permissions settings title
	///
	/// en: 'Permissions'
	String get permissions => 'Permissions';

	/// Permissions settings subtitle
	///
	/// en: 'Manage app permissions'
	String get permissionsSubtitle => 'Manage app permissions';

	/// Support settings section title
	///
	/// en: 'Support'
	String get support => 'Support';

	/// Data and sync settings section title
	///
	/// en: 'Data & Sync'
	String get dataSync => 'Data & Sync';

	/// Misc settings section title
	///
	/// en: 'Misc'
	String get misc => 'Misc';

	/// Integrations settings section title
	///
	/// en: 'Integrations'
	String get integrations => 'Integrations';

	/// Advanced settings section title
	///
	/// en: 'Advanced'
	String get advanced => 'Advanced';

	/// Language selection tile title
	///
	/// en: 'Language'
	String get language => 'Language';

	/// Language selection tile subtitle
	///
	/// en: 'Select application interface language'
	String get languageSubtitle => 'Select application interface language';

	/// Option to follow system default locale
	///
	/// en: 'System Default'
	String get systemDefault => 'System Default';

	/// Theme mode settings label
	///
	/// en: 'Theme Mode'
	String get themeMode => 'Theme Mode';

	/// System theme option
	///
	/// en: 'System'
	String get themeSystem => 'System';

	/// Light theme option
	///
	/// en: 'Light'
	String get themeLight => 'Light';

	/// Dark theme option
	///
	/// en: 'Dark'
	String get themeDark => 'Dark';

	/// Pure black dark mode toggle
	///
	/// en: 'AMOLED (Pure Black)'
	String get amoled => 'AMOLED (Pure Black)';

	/// Dynamic material color toggle
	///
	/// en: 'Dynamic Colors'
	String get dynamicColor => 'Dynamic Colors';

	/// Accent color selector title
	///
	/// en: 'Accent Color'
	String get accentColor => 'Accent Color';

	/// UI scale slider title
	///
	/// en: 'UI Scale'
	String get uiScaling => 'UI Scale';

	/// UI corner roundness slider title
	///
	/// en: 'Corner Roundness'
	String get roundness => 'Corner Roundness';

	/// Adult content toggle label
	///
	/// en: '18+ Adult Content'
	String get adultContent => '18+ Adult Content';

	/// Preferred title language label
	///
	/// en: 'Preferred Title Language'
	String get titleLanguage => 'Preferred Title Language';

	/// Clear cache button text
	///
	/// en: 'Clear Cache'
	String get clearCache => 'Clear Cache';

	/// Snackbar message when cache is cleared
	///
	/// en: 'Cache cleared successfully'
	String get cacheCleared => 'Cache cleared successfully';

	/// Check for updates action button
	///
	/// en: 'Check for Updates'
	String get checkUpdates => 'Check for Updates';

	/// Version display string
	///
	/// en: 'Version {version: String}'
	String version({required String version}) => 'Version ${version}';

	/// Localization for settingsThemes
	///
	/// en: 'Themes'
	String get themes => 'Themes';

	/// Localization for settingsEffects
	///
	/// en: 'Effects'
	String get effects => 'Effects';

	/// Localization for settingsWallpaper
	///
	/// en: 'Wallpaper'
	String get wallpaper => 'Wallpaper';

	/// Localization for settingsResetDefaults
	///
	/// en: 'Reset to Defaults'
	String get resetDefaults => 'Reset to Defaults';

	/// Localization for settingsThemeResetSuccess
	///
	/// en: 'Theme settings reset to default'
	String get themeResetSuccess => 'Theme settings reset to default';

	/// Localization for settingsMode
	///
	/// en: 'Mode'
	String get mode => 'Mode';

	/// Localization for settingsDisplay
	///
	/// en: 'Display'
	String get display => 'Display';

	/// Localization for settingsStorage
	///
	/// en: 'Storage'
	String get storage => 'Storage';

	/// Localization for settingsLocation
	///
	/// en: 'Download Location'
	String get location => 'Download Location';

	/// Localization for settingsFilters
	///
	/// en: 'Filters'
	String get filters => 'Filters';

	/// Localization for settingsSafe
	///
	/// en: 'Safe'
	String get safe => 'Safe';

	/// Localization for settingsMixed
	///
	/// en: 'Mixed'
	String get mixed => 'Mixed';

	/// Localization for settingsAdultOnly
	///
	/// en: '18+ Only'
	String get adultOnly => '18+ Only';

	/// Localization for settingsLinks
	///
	/// en: 'Links'
	String get links => 'Links';

	/// Localization for settingsReportIssue
	///
	/// en: 'Report an Issue'
	String get reportIssue => 'Report an Issue';

	/// Localization for settingsDeveloper
	///
	/// en: 'Developer'
	String get developer => 'Developer';

	/// Localization for settingsContributors
	///
	/// en: 'Contributors'
	String get contributors => 'Contributors';

	/// Localization for settingsMaxCacheSize
	///
	/// en: 'Maximum Cache Size'
	String get maxCacheSize => 'Maximum Cache Size';

	/// Localization for settingsClearEntireCache
	///
	/// en: 'Clear Entire Cache'
	String get clearEntireCache => 'Clear Entire Cache';

	/// Title for the support development tile on the settings index
	///
	/// en: 'Support Development'
	String get supportDevelopment => 'Support Development';

	/// Subtitle for the support development tile on the settings index
	///
	/// en: 'Buy me a coffee to keep the project alive and ad-free!'
	String get supportDevelopmentSubtitle => 'Buy me a coffee to keep the project alive and ad-free!';

	/// Tooltip for the info button on settings dropdown tiles
	///
	/// en: 'Info'
	String get info => 'Info';

	/// Label for the button that opens customization options for a selected setting
	///
	/// en: 'Customize'
	String get customize => 'Customize';

	/// Label for the Media Kit engine settings button
	///
	/// en: 'Settings'
	String get advancedSettings => 'Settings';

	/// Section title grouping the color source options
	///
	/// en: 'Color Source'
	String get colorSource => 'Color Source';

	/// Note shown when Dynamic Color manages the color scheme
	///
	/// en: 'Color scheme is managed by Dynamic Color.'
	String get colorSourceDynamicNote => 'Color scheme is managed by Dynamic Color.';

	/// Section title grouping the color tweak options
	///
	/// en: 'Color Tweaks'
	String get colorTweaks => 'Color Tweaks';

	/// Subtitle for the Dynamic Color switch
	///
	/// en: 'Uses wallpaper colors'
	String get dynamicColorSubtitle => 'Uses wallpaper colors';

	/// Subtitle for the AMOLED switch
	///
	/// en: 'Saves battery on OLED screens'
	String get amoledSubtitle => 'Saves battery on OLED screens';

	/// Subtitle for the AMOLED switch when it is disabled by a wallpaper
	///
	/// en: 'Disabled while background image is set'
	String get amoledDisabledWithWallpaper => 'Disabled while background image is set';

	/// Title for the theme variant / color blend picker entry
	///
	/// en: 'Color Blend'
	String get themeVariantTitle => 'Color Blend';

	/// Subtitle for the theme variant / color blend picker entry
	///
	/// en: 'How system colors are blended into the palette'
	String get themeVariantSubtitle => 'How system colors are blended into the palette';

	/// Title of the theme variant picker sheet
	///
	/// en: 'Color Blend Style'
	String get themeStyle => 'Color Blend Style';

	/// Title for the Swap Colors switch
	///
	/// en: 'Swap Colors'
	String get swapColors => 'Swap Colors';

	/// Subtitle for the Swap Colors switch
	///
	/// en: 'Swap primary and secondary colors'
	String get swapColorsSubtitle => 'Swap primary and secondary colors';

	/// Title of the presets section
	///
	/// en: 'Presets'
	String get presets => 'Presets';

	/// Title of the theme presets gallery entry
	///
	/// en: 'Theme Presets & Gallery'
	String get themePresetsTitle => 'Theme Presets & Gallery';

	/// Subtitle of the theme presets gallery entry
	///
	/// en: 'Explore themes & import/export JSON presets'
	String get themePresetsSubtitle => 'Explore themes & import/export JSON presets';

	/// Title of the exclusive themes shelf
	///
	/// en: 'Exclusive Themes'
	String get exclusiveThemes => 'Exclusive Themes';

	/// Title of the standard color schemes shelf or picker
	///
	/// en: 'Standard Color Schemes'
	String get standardSchemes => 'Standard Color Schemes';

	/// Title of the exclusive color schemes picker sheet
	///
	/// en: 'Exclusive Color Schemes'
	String get exclusiveSchemes => 'Exclusive Color Schemes';

	/// Title of the top generated schemes shelf
	///
	/// en: 'Top Generated Schemes'
	String get topGeneratedSchemes => 'Top Generated Schemes';
}

// Path: tv
class Translations$tv$en {
	Translations$tv$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// TV interface app bar title
	///
	/// en: 'ShonenX TV'
	String get title => 'ShonenX TV';

	/// TV navigation Home tab
	///
	/// en: 'Home'
	String get home => 'Home';

	/// TV navigation Discover tab
	///
	/// en: 'Discover'
	String get discover => 'Discover';

	/// TV navigation Library tab
	///
	/// en: 'Library'
	String get library => 'Library';

	/// TV navigation Settings tab
	///
	/// en: 'Settings'
	String get settings => 'Settings';
}

// Path: episodes
class Translations$episodes$en {
	Translations$episodes$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Pluralized episode count
	///
	/// en: '(zero) {No episodes} (one) {1 episode} (other) {{count: int} episodes}'
	String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count,
		zero: 'No episodes',
		one: '1 episode',
		other: '${count} episodes',
	);
}

// Path: chapters
class Translations$chapters$en {
	Translations$chapters$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Pluralized chapter count
	///
	/// en: '(zero) {No chapters} (one) {1 chapter} (other) {{count: int} chapters}'
	String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count,
		zero: 'No chapters',
		one: '1 chapter',
		other: '${count} chapters',
	);
}

// Path: results
class Translations$results$en {
	Translations$results$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Pluralized search result count
	///
	/// en: '(zero) {No results} (one) {1 result} (other) {{count: int} results}'
	String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count,
		zero: 'No results',
		one: '1 result',
		other: '${count} results',
	);
}

// Path: notifications
class Translations$notifications$en {
	Translations$notifications$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Pluralized notification count
	///
	/// en: '(zero) {No notifications} (one) {1 notification} (other) {{count: int} notifications}'
	String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count,
		zero: 'No notifications',
		one: '1 notification',
		other: '${count} notifications',
	);

	/// Title for notifications settings screen
	///
	/// en: 'Manage Anime Notifications'
	String get manageTitle => 'Manage Anime Notifications';

	/// Empty state title for notifications
	///
	/// en: 'No Subscriptions Yet'
	String get emptyTitle => 'No Subscriptions Yet';

	/// Empty state subtitle for notifications
	///
	/// en: 'You can enable notifications for upcoming episodes directly from the anime details page.'
	String get emptySubtitle => 'You can enable notifications for upcoming episodes directly from the anime details page.';

	/// Heading for upcoming notifications
	///
	/// en: 'Upcoming'
	String get upcoming => 'Upcoming';

	/// Heading for all notification subscriptions
	///
	/// en: 'All Subscriptions'
	String get allSubscriptions => 'All Subscriptions';

	/// Subscription mode label for entire season
	///
	/// en: 'Following Season'
	String get followingSeason => 'Following Season';

	/// Subscription mode label for next episode
	///
	/// en: 'Following Next Episode'
	String get followingNextEp => 'Following Next Episode';

	/// Next reminder timestamp label
	///
	/// en: 'Next reminder: {time: String}'
	String nextReminder({required String time}) => 'Next reminder: ${time}';
}

// Path: items
class Translations$items$en {
	Translations$items$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Pluralized selected item count
	///
	/// en: '(one) {1 item selected} (other) {{count: int} items selected}'
	String selected({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count,
		one: '1 item selected',
		other: '${count} items selected',
	);
}

// Path: history
class Translations$history$en {
	Translations$history$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Localization for historySearchHint
	///
	/// en: 'Search history...'
	String get searchHint => 'Search history...';

	/// Localization for historyEmpty
	///
	/// en: 'No history found'
	String get empty => 'No history found';

	/// Localization for historySelectItems
	///
	/// en: 'Select Items'
	String get selectItems => 'Select Items';

	/// Localization for historySelectAll
	///
	/// en: 'Select All'
	String get selectAll => 'Select All';

	/// Localization for historyDeselectAll
	///
	/// en: 'Deselect All'
	String get deselectAll => 'Deselect All';

	/// Localization for historyPickUpWhereYouLeftOff
	///
	/// en: 'Pick up where you left off'
	String get pickUpWhereYouLeftOff => 'Pick up where you left off';

	/// Localization for historySelectItemsToDelete
	///
	/// en: 'Select items to delete'
	String get selectItemsToDelete => 'Select items to delete';

	/// Localization for historyDeleteSelected
	///
	/// en: 'Delete Selected'
	String get deleteSelected => 'Delete Selected';

	/// Localization for historyCancelSelection
	///
	/// en: 'Cancel Selection'
	String get cancelSelection => 'Cancel Selection';

	/// Localization for historyDeletedCount
	///
	/// en: '(one) {Deleted 1 item from history} (other) {Deleted {count: int} items from history}'
	String deletedCount({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count,
		one: 'Deleted 1 item from history',
		other: 'Deleted ${count} items from history',
	);

	/// Localization for historyRemoved
	///
	/// en: 'Removed from history'
	String get removed => 'Removed from history';

	/// Localization for historyOpenDetails
	///
	/// en: 'Open Details (No Play)'
	String get openDetails => 'Open Details (No Play)';
}

// Path: ui
class Translations$ui$en {
	Translations$ui$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Section title for experimental UI options
	///
	/// en: 'Experimental'
	String get settingsExperimental => 'Experimental';

	/// Section title for layout and sheet motion settings
	///
	/// en: 'Layout & Motion'
	String get settingsLayoutMotion => 'Layout & Motion';

	/// Subtitle directing theme colors to the Appearance section
	///
	/// en: 'Global sizing and sheet motion — theme colors live under Appearance'
	String get settingsLayoutMotionSubtitle => 'Global sizing and sheet motion — theme colors live under Appearance';

	/// Section title for home screen settings
	///
	/// en: 'Home Screen'
	String get settingsHomeScreen => 'Home Screen';

	/// Section title for media card settings
	///
	/// en: 'Media Cards'
	String get settingsMediaCards => 'Media Cards';

	/// Section title for episode settings
	///
	/// en: 'Episodes'
	String get settingsEpisodes => 'Episodes';

	/// Section title for navigation bar settings
	///
	/// en: 'Navigation Bar'
	String get settingsNavigationBar => 'Navigation Bar';

	/// Title for the experimental TV / new UI toggle
	///
	/// en: 'Experimental TV / New UI'
	String get settingsExperimentalTvTitle => 'Experimental TV / New UI';

	/// Subtitle for the experimental TV / new UI toggle
	///
	/// en: 'A cinematic, spatial interface built for D-pad, remote, and keyboard navigation'
	String get settingsExperimentalTvSubtitle => 'A cinematic, spatial interface built for D-pad, remote, and keyboard navigation';

	/// Title for the sizing and corners appearance sheet entry
	///
	/// en: 'Sizing & Corners'
	String get settingsSizingTitle => 'Sizing & Corners';

	/// Subtitle for the sizing and corners appearance sheet entry
	///
	/// en: 'Adjust corner radius, widget scale, and text scale'
	String get settingsSizingSubtitle => 'Adjust corner radius, widget scale, and text scale';

	/// Title for the sheet physics entry
	///
	/// en: 'Sheet Physics'
	String get settingsSheetPhysicsTitle => 'Sheet Physics';

	/// Subtitle for the sheet physics entry
	///
	/// en: 'Adjust bottom sheet motion physics'
	String get settingsSheetPhysicsSubtitle => 'Adjust bottom sheet motion physics';

	/// Chip label for hammer sheet physics
	///
	/// en: 'Hammer'
	String get settingsSheetPhysicsHammer => 'Hammer';

	/// Chip label for slide-up sheet physics
	///
	/// en: 'Slide Up'
	String get settingsSheetPhysicsSlideUp => 'Slide Up';

	/// Title for the home header style entry
	///
	/// en: 'Header Style'
	String get settingsHeaderStyleTitle => 'Header Style';

	/// Subtitle for the home header style entry
	///
	/// en: 'Choose the home header layout'
	String get settingsHeaderStyleSubtitle => 'Choose the home header layout';

	/// Title for the media card style entry
	///
	/// en: 'Card Style'
	String get settingsCardStyleTitle => 'Card Style';

	/// Subtitle for the media card style entry
	///
	/// en: 'Style of media cards on Home & Discover'
	String get settingsCardStyleSubtitle => 'Style of media cards on Home & Discover';

	/// Title for the continue watching style entry
	///
	/// en: 'Continue Watching Style'
	String get settingsContinueWatchingTitle => 'Continue Watching Style';

	/// Subtitle for the continue watching style entry
	///
	/// en: 'Style of cards on the Continue Watching row'
	String get settingsContinueWatchingSubtitle => 'Style of cards on the Continue Watching row';

	/// Title for the continue reading style entry
	///
	/// en: 'Continue Reading Style'
	String get settingsContinueReadingTitle => 'Continue Reading Style';

	/// Subtitle for the continue reading style entry
	///
	/// en: 'Style of cards on the Continue Reading row'
	String get settingsContinueReadingSubtitle => 'Style of cards on the Continue Reading row';

	/// Title for the episode / chapter layout entry
	///
	/// en: 'Episode / Chapter Layout'
	String get settingsEpisodeViewTitle => 'Episode / Chapter Layout';

	/// Subtitle for the episode / chapter layout entry
	///
	/// en: 'Default view mode for episode lists'
	String get settingsEpisodeViewSubtitle => 'Default view mode for episode lists';

	/// Title for the navigation bar style entry
	///
	/// en: 'Navigation Bar Style'
	String get settingsNavBarTitle => 'Navigation Bar Style';

	/// Subtitle for the navigation bar style entry
	///
	/// en: 'Style of the bottom navigation bar'
	String get settingsNavBarSubtitle => 'Style of the bottom navigation bar';
}

// Path: about
class Translations$about$en {
	Translations$about$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Subtitle for Check for Updates in About screen
	///
	/// en: 'Update settings and pre-release options'
	String get checkUpdatesSubtitle => 'Update settings and pre-release options';

	/// Subtitle for GitHub link in About screen
	///
	/// en: 'Source code and releases'
	String get githubSubtitle => 'Source code and releases';

	/// Subtitle for Discord link in About screen
	///
	/// en: 'Join the community'
	String get discordSubtitle => 'Join the community';

	/// Subtitle for Report an Issue in About screen
	///
	/// en: 'Found a bug? Let us know'
	String get reportIssueSubtitle => 'Found a bug? Let us know';

	/// Loading contributors text
	///
	/// en: 'Loading contributors...'
	String get loadingContributors => 'Loading contributors...';

	/// Failed to load contributors text
	///
	/// en: 'Failed to load contributors'
	String get failedContributors => 'Failed to load contributors';

	/// Number of contributions for a GitHub contributor
	///
	/// en: '{count: String} contributions'
	String contributionsCount({required String count}) => '${count} contributions';
}

// Path: addons
class Translations$addons$en {
	Translations$addons$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Snackbar when addon updates are available
	///
	/// en: 'Updates available for addons.'
	String get updatesAvailable => 'Updates available for addons.';

	/// Snackbar when all addons are up to date
	///
	/// en: 'All addons are up to date.'
	String get upToDate => 'All addons are up to date.';

	/// Snackbar when checking addon updates fails
	///
	/// en: 'Failed to check for updates: {error: String}'
	String checkFailed({required String error}) => 'Failed to check for updates: ${error}';

	/// Snackbar when addon download is already running
	///
	/// en: 'Download in progress...'
	String get downloadInProgress => 'Download in progress...';

	/// Snackbar when installing an addon fails
	///
	/// en: 'Failed to install {name: String}: {error: String}'
	String installFailed({required String name, required String error}) => 'Failed to install ${name}: ${error}';

	/// Dialog text when an addon has an update
	///
	/// en: 'An update is available for {name: String}.'
	String updateAvailableDialog({required String name}) => 'An update is available for ${name}.';

	/// Dialog text when an addon is installed and active
	///
	/// en: '{name: String} is installed and active.'
	String installedActiveDialog({required String name}) => '${name} is installed and active.';

	/// Update button label
	///
	/// en: 'Update'
	String get actionUpdate => 'Update';

	/// Uninstall button label
	///
	/// en: 'Uninstall'
	String get actionUninstall => 'Uninstall';

	/// Install button label
	///
	/// en: 'Install'
	String get actionInstall => 'Install';

	/// Installed status label
	///
	/// en: 'Installed'
	String get actionInstalled => 'Installed';

	/// Snackbar when updating an addon fails
	///
	/// en: 'Failed to update {name: String}: {error: String}'
	String updateFailed({required String name, required String error}) => 'Failed to update ${name}: ${error}';

	/// Snackbar when an addon is uninstalled
	///
	/// en: 'Uninstalled {name: String}'
	String uninstalled({required String name}) => 'Uninstalled ${name}';

	/// Snackbar when uninstalling an addon fails
	///
	/// en: 'Failed to uninstall {name: String}: {error: String}'
	String uninstallFailed({required String name, required String error}) => 'Failed to uninstall ${name}: ${error}';

	/// Section title for available addons
	///
	/// en: 'Available Addons'
	String get availableSection => 'Available Addons';

	/// Message when no addons are registered
	///
	/// en: 'No addons registered.'
	String get noneRegistered => 'No addons registered.';

	/// Section title for addon maintenance
	///
	/// en: 'Maintenance'
	String get maintenanceSection => 'Maintenance';

	/// Subtitle for checking addon updates
	///
	/// en: 'Scan for new versions of installed addons'
	String get checkUpdatesSubtitle => 'Scan for new versions of installed addons';
}

// Path: cache
class Translations$cache$en {
	Translations$cache$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Heading for cache storage usage
	///
	/// en: 'Storage Usage'
	String get storageUsage => 'Storage Usage';

	/// Text showing used MB out of max cache size
	///
	/// en: '{used: String} MB used out of {total: String}'
	String usedOutOf({required String used, required String total}) => '${used} MB used out of ${total}';

	/// Label indicating Isar database storage is active
	///
	/// en: 'Isar Database storage active'
	String get isarActive => 'Isar Database storage active';

	/// Section title for caching settings
	///
	/// en: 'Caching Settings'
	String get sectionTitle => 'Caching Settings';

	/// Switch title for enabling HTTP caching
	///
	/// en: 'Enable HTTP Caching'
	String get enableHttp => 'Enable HTTP Caching';

	/// Switch subtitle for HTTP caching
	///
	/// en: 'Cache network responses to load pages faster and save data.'
	String get enableHttpSubtitle => 'Cache network responses to load pages faster and save data.';

	/// Switch title for bypassing cache
	///
	/// en: 'Bypass Cache (Force Refresh)'
	String get bypassTitle => 'Bypass Cache (Force Refresh)';

	/// Switch subtitle for bypassing cache
	///
	/// en: 'Forces network fetching, bypassing cached results on reads.'
	String get bypassSubtitle => 'Forces network fetching, bypassing cached results on reads.';

	/// Section title for global cache actions
	///
	/// en: 'Global Actions'
	String get globalActions => 'Global Actions';

	/// Subtitle for clearing entire cache
	///
	/// en: 'Delete all cached files and network logs.'
	String get clearEntireSubtitle => 'Delete all cached files and network logs.';
}

// Path: content
class Translations$content$en {
	Translations$content$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Section title for episode metadata
	///
	/// en: 'Episode Metadata'
	String get episodeMetadata => 'Episode Metadata';

	/// Title for episode metadata provider setting
	///
	/// en: 'Episode Metadata Provider'
	String get episodeMetadataProvider => 'Episode Metadata Provider';

	/// Title for available metadata providers group
	///
	/// en: 'Available Providers'
	String get availableProviders => 'Available Providers';

	/// Subtitle for available metadata providers group
	///
	/// en: 'Select which provider enriches episode titles and thumbnails.'
	String get availableProvidersSubtitle => 'Select which provider enriches episode titles and thumbnails.';

	/// Auto metadata provider title
	///
	/// en: 'Auto (Recommended)'
	String get providerAutoTitle => 'Auto (Recommended)';

	/// Tenrai metadata provider subtitle
	///
	/// en: 'Official titles, air dates & thumbnails from MyAnimeList'
	String get providerTenraiSubtitle => 'Official titles, air dates & thumbnails from MyAnimeList';

	/// Kitsu metadata provider subtitle
	///
	/// en: 'Community titles, synopses & preview thumbnails'
	String get providerKitsuSubtitle => 'Community titles, synopses & preview thumbnails';

	/// AniZip metadata provider subtitle
	///
	/// en: 'Fast titles & synopses from AniList / MAL'
	String get providerAnizipSubtitle => 'Fast titles & synopses from AniList / MAL';

	/// Disabled label
	///
	/// en: 'Disabled'
	String get providerDisabled => 'Disabled';

	/// Disabled metadata provider subtitle
	///
	/// en: 'Raw stream titles without external metadata'
	String get providerDisabledSubtitle => 'Raw stream titles without external metadata';
}

// Path: permissions
class Translations$permissions$en {
	Translations$permissions$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Section title for system permissions
	///
	/// en: 'System Permissions'
	String get systemSection => 'System Permissions';

	/// Permission status checking
	///
	/// en: 'Checking...'
	String get checking => 'Checking...';

	/// Permission status granted
	///
	/// en: 'Granted'
	String get granted => 'Granted';

	/// Permission status denied
	///
	/// en: 'Denied'
	String get denied => 'Denied';

	/// Permission status permanently denied
	///
	/// en: 'Denied (Locked)'
	String get deniedLocked => 'Denied (Locked)';

	/// Permission status restricted
	///
	/// en: 'Restricted'
	String get restricted => 'Restricted';

	/// Subtitle for notification permission
	///
	/// en: 'Push notifications and episode release reminders'
	String get notifSubtitle => 'Push notifications and episode release reminders';

	/// Title for ignore battery optimizations permission
	///
	/// en: 'Ignore Battery Optimizations'
	String get batteryTitle => 'Ignore Battery Optimizations';

	/// Subtitle for ignore battery optimizations permission
	///
	/// en: 'Keep downloads running when app is in background or recent apps'
	String get batterySubtitle => 'Keep downloads running when app is in background or recent apps';

	/// Title for exact alarms permission
	///
	/// en: 'Exact Alarms (Android 12+)'
	String get exactAlarmsTitle => 'Exact Alarms (Android 12+)';

	/// Subtitle for exact alarms permission
	///
	/// en: 'Scheduling precise airing reminders without system delays'
	String get exactAlarmsSubtitle => 'Scheduling precise airing reminders without system delays';

	/// Title for legacy storage permission
	///
	/// en: 'Storage (Android 10 and below)'
	String get storageLegacyTitle => 'Storage (Android 10 and below)';

	/// Subtitle for legacy storage permission
	///
	/// en: 'Save downloads on older Android versions'
	String get storageLegacySubtitle => 'Save downloads on older Android versions';

	/// Title for manage external storage permission
	///
	/// en: 'Manage External Storage (Android 11+)'
	String get manageStorageTitle => 'Manage External Storage (Android 11+)';

	/// Subtitle for manage external storage permission
	///
	/// en: 'Save downloads to custom directories across device'
	String get manageStorageSubtitle => 'Save downloads to custom directories across device';

	/// Footnote explaining permanently denied permissions
	///
	/// en: 'If a permission is permanently denied, tapping on it will open the app settings where you can manually grant the permission.'
	String get permanentlyDeniedNote => 'If a permission is permanently denied, tapping on it will open the app settings where you can manually grant the permission.';
}

// Path: source
class Translations$source$en {
	Translations$source$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Bottom sheet title for source settings
	///
	/// en: '{name: String} Settings'
	String settingsTitle({required String name}) => '${name} Settings';

	/// Subtitle when proxy setting is inactive due to in-app CF bypass
	///
	/// en: 'Inactive (In-app Cloudflare Bypass is enabled)'
	String get settingsCfInactive => 'Inactive (In-app Cloudflare Bypass is enabled)';

	/// Default fallback value label
	///
	/// en: 'Default'
	String get settingsDefault => 'Default';

	/// Snackbar when tapping disabled proxy setting
	///
	/// en: 'Disable "In-app Cloudflare Bypass" to use a custom proxy.'
	String get settingsCfDisableHint => 'Disable "In-app Cloudflare Bypass" to use a custom proxy.';

	/// Snackbar when trying to uncheck last multi-select option
	///
	/// en: 'At least one option must be selected.'
	String get settingsMinOneOption => 'At least one option must be selected.';
}

// Path: updates
class Translations$updates$en {
	Translations$updates$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Snackbar when already on latest version
	///
	/// en: 'You are using the latest version!'
	String get latestVersion => 'You are using the latest version!';

	/// Section title for Linux updater
	///
	/// en: 'Linux Installation & Updater'
	String get linuxSection => 'Linux Installation & Updater';

	/// Tile title to open Linux update manager
	///
	/// en: 'Open Linux Update Manager'
	String get linuxOpenTitle => 'Open Linux Update Manager';

	/// Tile subtitle for Linux update manager
	///
	/// en: 'Interactive installer, custom repo/icon config, and live terminal output'
	String get linuxOpenSubtitle => 'Interactive installer, custom repo/icon config, and live terminal output';

	/// Tile title for manual update check
	///
	/// en: 'Check now'
	String get checkNow => 'Check now';

	/// Tile subtitle for manual update check
	///
	/// en: 'Fetch the latest releases directly from GitHub'
	String get checkNowSubtitle => 'Fetch the latest releases directly from GitHub';

	/// Button label to check updates
	///
	/// en: 'Check'
	String get checkButton => 'Check';

	/// Section title for update preferences
	///
	/// en: 'Preferences'
	String get preferences => 'Preferences';

	/// Switch title for including pre-releases
	///
	/// en: 'Include Pre-releases'
	String get includePrerelease => 'Include Pre-releases';

	/// Switch subtitle for including pre-releases
	///
	/// en: 'Receive early builds marked as pre-release on GitHub'
	String get includePrereleaseSubtitle => 'Receive early builds marked as pre-release on GitHub';

	/// Switch title for auto check on startup
	///
	/// en: 'Auto Check on Startup'
	String get autoCheck => 'Auto Check on Startup';

	/// Switch subtitle for auto check on startup
	///
	/// en: 'Automatically check for updates when the application launches'
	String get autoCheckSubtitle => 'Automatically check for updates when the application launches';

	/// Section title for browsing GitHub releases
	///
	/// en: 'Browse Releases'
	String get browseReleases => 'Browse Releases';

	/// Section subtitle for browsing releases
	///
	/// en: 'Tap a release to view full changelog and download options'
	String get browseReleasesSubtitle => 'Tap a release to view full changelog and download options';

	/// Error text when releases fail to load
	///
	/// en: 'Failed to load releases.'
	String get loadFailed => 'Failed to load releases.';

	/// Empty text when no releases found
	///
	/// en: 'No releases found.'
	String get noneFound => 'No releases found.';
}

// Path: backup
class Translations$backup$en {
	Translations$backup$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Snackbar when exporting without selected categories
	///
	/// en: 'Select at least one category to export'
	String get selectAtLeastOne => 'Select at least one category to export';

	/// Dialog title when saving backup
	///
	/// en: 'Save backup'
	String get saveDialogTitle => 'Save backup';

	/// Snackbar when backup is saved
	///
	/// en: 'Backup saved'
	String get saved => 'Backup saved';

	/// Snackbar when export fails
	///
	/// en: 'Export failed: {error: String}'
	String exportFailed({required String error}) => 'Export failed: ${error}';

	/// Snackbar when picked backup file is empty
	///
	/// en: 'Backup file is empty'
	String get fileEmpty => 'Backup file is empty';

	/// Snackbar when backup file has no valid data
	///
	/// en: 'No valid backup data found in file'
	String get noValidData => 'No valid backup data found in file';

	/// Snackbar when backup file is invalid
	///
	/// en: 'Invalid backup file: {error: String}'
	String invalidFile({required String error}) => 'Invalid backup file: ${error}';

	/// Section title for restoring backup
	///
	/// en: 'Restore'
	String get restoreSection => 'Restore';

	/// Section subtitle for restoring backup
	///
	/// en: 'Import data from a previously exported backup file'
	String get restoreSectionSubtitle => 'Import data from a previously exported backup file';

	/// Tile title for restoring from file
	///
	/// en: 'Restore from file'
	String get restoreFromFile => 'Restore from file';

	/// Tile subtitle for restoring from file
	///
	/// en: 'Select a .json backup file to inspect and restore'
	String get restoreFromFileSubtitle => 'Select a .json backup file to inspect and restore';

	/// Section title for exporting backup
	///
	/// en: 'Export'
	String get exportSection => 'Export';

	/// Section subtitle for exporting backup
	///
	/// en: 'Choose what to include in your backup file'
	String get exportSectionSubtitle => 'Choose what to include in your backup file';

	/// Count of local records in backup screen
	///
	/// en: '{count: String} local records'
	String localRecordsCount({required String count}) => '${count} local records';

	/// Button label while exporting
	///
	/// en: 'Exporting…'
	String get exporting => 'Exporting…';

	/// Button label to save backup
	///
	/// en: 'Save Backup'
	String get saveBackup => 'Save Backup';

	/// Tooltip for sharing backup
	///
	/// en: 'Share Backup'
	String get shareBackup => 'Share Backup';

	/// Title for import preview screen
	///
	/// en: 'Import Preview'
	String get importPreviewTitle => 'Import Preview';

	/// Snackbar when backup is restored
	///
	/// en: 'Backup restored successfully'
	String get restoredSuccess => 'Backup restored successfully';

	/// Snackbar when backup import fails
	///
	/// en: 'Import failed: {error: String}'
	String importFailed({required String error}) => 'Import failed: ${error}';

	/// Warning text on import preview screen
	///
	/// en: 'Importing will replace existing data for selected categories.'
	String get importWarning => 'Importing will replace existing data for selected categories.';

	/// Section title for backup categories
	///
	/// en: 'Categories'
	String get categoriesSection => 'Categories';

	/// Tile title to confirm backup import
	///
	/// en: 'Confirm Import'
	String get confirmImport => 'Confirm Import';

	/// Subtitle while importing backup
	///
	/// en: 'Importing…'
	String get importing => 'Importing…';

	/// Subtitle showing number of selected categories
	///
	/// en: '{count: String} categories selected'
	String categoriesSelected({required String count}) => '${count} categories selected';

	/// Subtitle showing incoming items replacing existing items
	///
	/// en: '{incoming: String} items → replaces {existing: String} existing'
	String itemsReplace({required String incoming, required String existing}) => '${incoming} items → replaces ${existing} existing';

	/// Subtitle showing incoming items count
	///
	/// en: '{count: String} items'
	String itemsCount({required String count}) => '${count} items';
}

// Path: download
class Translations$download$en {
	Translations$download$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Section title for download organization
	///
	/// en: 'Organization'
	String get organizationSection => 'Organization';

	/// Switch title for creating anime subfolders
	///
	/// en: 'Create Anime Folders'
	String get createSubfolders => 'Create Anime Folders';

	/// Switch subtitle for creating anime subfolders
	///
	/// en: 'Groups episodes inside a folder named after the anime title'
	String get createSubfoldersSubtitle => 'Groups episodes inside a folder named after the anime title';

	/// Dropdown title for file name format
	///
	/// en: 'File Name Format'
	String get fileNameFormat => 'File Name Format';

	/// Preview label for file name format
	///
	/// en: '↳ Preview: {preview: String}'
	String previewFormat({required String preview}) => '↳ Preview: ${preview}';

	/// Section title for download network & integration
	///
	/// en: 'Network & Integration'
	String get networkSection => 'Network & Integration';

	/// Switch title for Wi-Fi only downloads
	///
	/// en: 'Download over Wi-Fi Only'
	String get wifiOnly => 'Download over Wi-Fi Only';

	/// Switch subtitle for Wi-Fi only downloads
	///
	/// en: 'Pause downloads when connected to mobile data'
	String get wifiOnlySubtitle => 'Pause downloads when connected to mobile data';

	/// Title for using external 1DM downloader
	///
	/// en: 'Use External Downloader (1DM)'
	String get useOneDm => 'Use External Downloader (1DM)';

	/// Subtitle when 1DM is installed
	///
	/// en: 'Send links to external apps instead of the built-in engine'
	String get useOneDmSubtitle => 'Send links to external apps instead of the built-in engine';

	/// Subtitle when 1DM is not installed
	///
	/// en: '1DM is not installed on your device. High-speed multi-threaded downloader for Android.'
	String get oneDmNotInstalled => '1DM is not installed on your device. High-speed multi-threaded downloader for Android.';

	/// Tooltip for 1DM info button
	///
	/// en: 'What is 1DM?'
	String get whatIsOneDm => 'What is 1DM?';

	/// Dialog title about 1DM
	///
	/// en: 'About 1DM Downloader'
	String get aboutOneDmTitle => 'About 1DM Downloader';

	/// Dialog body explaining 1DM
	///
	/// en: '1DM (Internet Download Manager) is a popular third-party Android download manager app. It supports up to 32 parallel download connections, background downloads, and smart error recovery. If installed, ShonenX can send episode download streams directly to 1DM.'
	String get aboutOneDmBody => '1DM (Internet Download Manager) is a popular third-party Android download manager app. It supports up to 32 parallel download connections, background downloads, and smart error recovery.\n\nIf installed, ShonenX can send episode download streams directly to 1DM.';

	/// Button label to open Play Store
	///
	/// en: 'Get on Play Store'
	String get getOnPlayStore => 'Get on Play Store';

	/// Section title for download performance tweaks
	///
	/// en: 'Performance Tweaks'
	String get performanceSection => 'Performance Tweaks';

	/// Slider title for max concurrent downloads
	///
	/// en: 'Max Queue (Concurrent Downloads)'
	String get maxQueue => 'Max Queue (Concurrent Downloads)';

	/// Slider subtitle for max concurrent downloads
	///
	/// en: 'Maximum active downloads at a time'
	String get maxQueueSubtitle => 'Maximum active downloads at a time';

	/// Slider title for max concurrent HLS segments
	///
	/// en: 'Max Concurrent Segments (HLS)'
	String get maxSegments => 'Max Concurrent Segments (HLS)';

	/// Slider subtitle for max concurrent HLS segments
	///
	/// en: 'Parallel threads for stream segments'
	String get maxSegmentsSubtitle => 'Parallel threads for stream segments';

	/// Dropdown title for HLS remuxer preference
	///
	/// en: 'HLS Remuxer Preference'
	String get remuxerPref => 'HLS Remuxer Preference';

	/// Snackbar when download location changed
	///
	/// en: 'Download location changed successfully.'
	String get locationChanged => 'Download location changed successfully.';

	/// Sheet title for reviewing files to move
	///
	/// en: 'Review Files to Move'
	String get reviewFilesTitle => 'Review Files to Move';

	/// Label showing target path for moving files
	///
	/// en: 'Moving to: {path: String}'
	String movingTo({required String path}) => 'Moving to:\n${path}';

	/// Count of selected files out of total
	///
	/// en: '{selected: String} of {total: String} selected'
	String selectedOfTotal({required String selected, required String total}) => '${selected} of ${total} selected';

	/// Snackbar when files are moved
	///
	/// en: 'Moved {count: String} files and updated location.'
	String movedFiles({required String count}) => 'Moved ${count} files and updated location.';

	/// Button label to move selected files and change location
	///
	/// en: 'Move Selected ({count: String}) & Change Location'
	String moveSelectedBtn({required String count}) => 'Move Selected (${count}) & Change Location';

	/// Snackbar when location changed without moving files
	///
	/// en: 'Changed location without moving files.'
	String get changedLocationOnly => 'Changed location without moving files.';

	/// Button label to change location without moving files
	///
	/// en: 'Change Location Only (Don't Move Any)'
	String get changeLocationOnlyBtn => 'Change Location Only (Don\'t Move Any)';
}

// Path: security
class Translations$security$en {
	Translations$security$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Banner title when app lock is active
	///
	/// en: 'App Lock is Active'
	String get appLockActive => 'App Lock is Active';

	/// Banner title when app lock is disabled
	///
	/// en: 'App Lock is Disabled'
	String get appLockDisabled => 'App Lock is Disabled';

	/// Banner subtitle when protected with PIN and biometrics
	///
	/// en: 'Protected with PIN & Biometrics'
	String get protectedPinBio => 'Protected with PIN & Biometrics';

	/// Banner subtitle when protected with 4-digit PIN
	///
	/// en: 'Protected with 4-digit PIN'
	String get protectedPin => 'Protected with 4-digit PIN';

	/// Banner subtitle prompting to set up a PIN
	///
	/// en: 'Set up a PIN to protect your data.'
	String get setupPinPrompt => 'Set up a PIN to protect your data.';

	/// Section title for app lock
	///
	/// en: 'App Lock'
	String get appLockSection => 'App Lock';

	/// Switch title to enable app lock
	///
	/// en: 'Enable App Lock'
	String get enableAppLock => 'Enable App Lock';

	/// Switch subtitle to enable app lock
	///
	/// en: 'Require authentication to open ShonenX'
	String get enableAppLockSubtitle => 'Require authentication to open ShonenX';

	/// Title when disabling app lock
	///
	/// en: 'Disable App Lock'
	String get disableAppLock => 'Disable App Lock';

	/// Subtitle when disabling app lock
	///
	/// en: 'Enter your PIN to turn off app lock'
	String get disableAppLockSubtitle => 'Enter your PIN to turn off app lock';

	/// Tile title to change PIN
	///
	/// en: 'Change PIN'
	String get changePin => 'Change PIN';

	/// Tile subtitle to change PIN
	///
	/// en: 'Update your 4-digit security PIN'
	String get changePinSubtitle => 'Update your 4-digit security PIN';

	/// Snackbar when PIN is updated
	///
	/// en: 'PIN updated successfully'
	String get pinUpdated => 'PIN updated successfully';

	/// Switch title for biometric unlock
	///
	/// en: 'Biometric Unlock'
	String get biometricUnlock => 'Biometric Unlock';

	/// Biometric prompt reason when enabling
	///
	/// en: 'Confirm biometrics to enable unlock'
	String get confirmBiometricsReason => 'Confirm biometrics to enable unlock';

	/// Switch title for auto-prompt biometrics
	///
	/// en: 'Auto-prompt Biometrics'
	String get autoPromptBiometrics => 'Auto-prompt Biometrics';

	/// Switch subtitle for auto-prompt biometrics
	///
	/// en: 'Immediately show prompt when opening app'
	String get autoPromptBiometricsSubtitle => 'Immediately show prompt when opening app';

	/// Dropdown title for auto-lock timeout
	///
	/// en: 'Auto-Lock Timeout'
	String get autoLockTimeout => 'Auto-Lock Timeout';

	/// Section title for privacy
	///
	/// en: 'Privacy'
	String get privacySection => 'Privacy';

	/// Title for incognito mode
	///
	/// en: 'Incognito Mode'
	String get incognitoMode => 'Incognito Mode';

	/// Subtitle for incognito mode
	///
	/// en: 'Pause watch history, read history, and cloud tracking'
	String get incognitoSubtitle => 'Pause watch history, read history, and cloud tracking';

	/// Heading inside incognito info sheet
	///
	/// en: 'Private Viewing & Reading'
	String get incognitoSheetHeading => 'Private Viewing & Reading';

	/// Body inside incognito info sheet
	///
	/// en: 'Incognito Mode prevents ShonenX from saving your watch progress, read history, or syncing activity to your connected trackers (MAL, AniList, etc.).'
	String get incognitoSheetBody => 'Incognito Mode prevents ShonenX from saving your watch progress, read history, or syncing activity to your connected trackers (MAL, AniList, etc.).';

	/// Highlighted note inside incognito info sheet
	///
	/// en: 'Watch history, read chapters, and cloud tracker updates are paused until disabled.'
	String get incognitoSheetPauseNote => 'Watch history, read chapters, and cloud tracker updates are paused until disabled.';

	/// Footer note inside incognito info sheet
	///
	/// en: 'Your tracker accounts and existing history remain intact. Normal syncing and history resume when Incognito Mode is turned off.'
	String get incognitoSheetFooter => 'Your tracker accounts and existing history remain intact. Normal syncing and history resume when Incognito Mode is turned off.';

	/// Section title for network and DNS
	///
	/// en: 'Network & DNS'
	String get networkDnsSection => 'Network & DNS';

	/// Title for DNS over HTTPS
	///
	/// en: 'DNS over HTTPS (DoH)'
	String get dohTitle => 'DNS over HTTPS (DoH)';

	/// Section title for quick security actions
	///
	/// en: 'Actions'
	String get actionsSection => 'Actions';

	/// Tile title to lock app immediately
	///
	/// en: 'Lock App Now'
	String get lockNow => 'Lock App Now';

	/// Tile subtitle to lock app immediately
	///
	/// en: 'Instantly lock the app to test security'
	String get lockNowSubtitle => 'Instantly lock the app to test security';

	/// Tile title to reset security settings
	///
	/// en: 'Reset Security Settings'
	String get resetTitle => 'Reset Security Settings';

	/// Tile subtitle to reset security settings
	///
	/// en: 'Clear PIN and remove all lock preferences'
	String get resetSubtitle => 'Clear PIN and remove all lock preferences';

	/// Confirmation message for resetting security settings
	///
	/// en: 'This will remove your PIN and disable app lock. Are you sure?'
	String get resetConfirmMessage => 'This will remove your PIN and disable app lock. Are you sure?';

	/// Snackbar when security settings are reset
	///
	/// en: 'Security settings reset'
	String get settingsResetSnack => 'Security settings reset';

	/// Heading inside DoH info sheet
	///
	/// en: 'Encrypted DNS Lookups'
	String get dohSheetHeading => 'Encrypted DNS Lookups';

	/// Body inside DoH info sheet
	///
	/// en: 'DNS over HTTPS (DoH) encrypts all domain name queries via HTTPS to prevent ISP snooping, ISP domain hijacking, and censorship. By default, ShonenX uses Cloudflare DNS (1.1.1.1) for maximum speed and privacy.'
	String get dohSheetBody => 'DNS over HTTPS (DoH) encrypts all domain name queries via HTTPS to prevent ISP snooping, ISP domain hijacking, and censorship. By default, ShonenX uses Cloudflare DNS (1.1.1.1) for maximum speed and privacy.';

	/// Bullet point for Cloudflare DNS
	///
	/// en: '• Cloudflare: Fast, zero-logging DNS (1.1.1.1 & 1.0.0.1)'
	String get dohCloudflareNote => '• Cloudflare: Fast, zero-logging DNS (1.1.1.1 & 1.0.0.1)';

	/// Bullet point for Google DNS
	///
	/// en: '• Google: Highly reliable global resolver (8.8.8.8 & 8.8.4.4)'
	String get dohGoogleNote => '• Google: Highly reliable global resolver (8.8.8.8 & 8.8.4.4)';

	/// Bullet point for System DNS
	///
	/// en: '• System: Bypasses DoH and uses standard device DNS'
	String get dohSystemNote => '• System: Bypasses DoH and uses standard device DNS';

	/// Snackbar when DNS cache is flushed
	///
	/// en: 'DNS cache flushed successfully'
	String get dnsCacheFlushed => 'DNS cache flushed successfully';

	/// Button label while testing DNS
	///
	/// en: 'Testing...'
	String get testingDns => 'Testing...';

	/// Button label to test DNS resolution
	///
	/// en: 'Test DNS Resolution'
	String get testDns => 'Test DNS Resolution';

	/// Tooltip to flush DNS cache
	///
	/// en: 'Flush DNS Cache'
	String get flushDnsCache => 'Flush DNS Cache';

	/// Title when DNS test fails
	///
	/// en: 'Test Failed'
	String get testFailed => 'Test Failed';

	/// Label showing resolved DNS IP addresses
	///
	/// en: 'Resolved to: {addresses: String}'
	String resolvedTo({required String addresses}) => 'Resolved to: ${addresses}';
}

// Path: discord
class Translations$discord$en {
	Translations$discord$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Sheet title to customize idle Discord RPC status
	///
	/// en: 'Customize Idle RPC Status'
	String get editIdleTitle => 'Customize Idle RPC Status';

	/// TextField label for Discord activity name
	///
	/// en: 'Activity Name'
	String get activityName => 'Activity Name';

	/// TextField label for Discord details/subtitle
	///
	/// en: 'Details / Subtitle'
	String get detailsSubtitle => 'Details / Subtitle';

	/// Button label to save changes
	///
	/// en: 'Save Changes'
	String get saveChanges => 'Save Changes';

	/// Dialog title to disconnect Discord account
	///
	/// en: 'Disconnect Discord Account'
	String get disconnectTitle => 'Disconnect Discord Account';

	/// Dialog message to disconnect Discord account
	///
	/// en: 'Are you sure you want to disconnect your Discord account? Your saved account token will be removed.'
	String get disconnectMessage => 'Are you sure you want to disconnect your Discord account? Your saved account token will be removed.';

	/// Button label to disconnect
	///
	/// en: 'Disconnect'
	String get disconnectAction => 'Disconnect';

	/// Fallback display name for Discord user
	///
	/// en: 'Discord User'
	String get userFallback => 'Discord User';

	/// Status label when Discord RPC is active and synced
	///
	/// en: 'Active & Synced'
	String get activeSynced => 'Active & Synced';

	/// Status label when Discord is connected
	///
	/// en: 'Connected'
	String get connected => 'Connected';

	/// Tooltip to refresh Discord profile
	///
	/// en: 'Refresh Profile'
	String get refreshProfile => 'Refresh Profile';

	/// Title in Discord card when logged out
	///
	/// en: 'Discord Rich Presence'
	String get richPresenceTitle => 'Discord Rich Presence';

	/// Subtitle in Discord card when logged out
	///
	/// en: 'Share your watch & read activity'
	String get shareActivity => 'Share your watch & read activity';

	/// Info note about Discord desktop vs token login
	///
	/// en: 'Desktop users connect automatically via the running Discord app. Signing in with a user token is optional (for mobile/gateway sync).'
	String get desktopAutoConnectNote => 'Desktop users connect automatically via the running Discord app. Signing in with a user token is optional (for mobile/gateway sync).';

	/// Button label to sign in with Discord account
	///
	/// en: 'Sign in with Discord Account'
	String get signInButton => 'Sign in with Discord Account';

	/// Section title for presence control
	///
	/// en: 'Presence Control'
	String get presenceControl => 'Presence Control';

	/// Switch title to enable Discord RPC
	///
	/// en: 'Enable Discord RPC'
	String get enableRpc => 'Enable Discord RPC';

	/// Switch subtitle to enable Discord RPC
	///
	/// en: 'Broadcast anime watching & manga reading activity'
	String get enableRpcSubtitle => 'Broadcast anime watching & manga reading activity';

	/// Section title for activity broadcasting
	///
	/// en: 'Activity Broadcasting'
	String get activityBroadcasting => 'Activity Broadcasting';

	/// Switch title for showing details screen activity
	///
	/// en: 'Show Details Screen Activity'
	String get showDetailsActivity => 'Show Details Screen Activity';

	/// Switch subtitle for showing details screen activity
	///
	/// en: 'Display "Viewing {title: String}" when inspecting anime/manga'
	String showDetailsActivitySubtitle({required String title}) => 'Display "Viewing ${title}" when inspecting anime/manga';

	/// Switch title for showing video player activity
	///
	/// en: 'Show Video Player Activity'
	String get showPlayerActivity => 'Show Video Player Activity';

	/// Switch subtitle for showing video player activity
	///
	/// en: 'Display "Watching Episode X" while playing anime'
	String get showPlayerActivitySubtitle => 'Display "Watching Episode X" while playing anime';

	/// Switch title for showing manga reader activity
	///
	/// en: 'Show Manga Reader Activity'
	String get showReaderActivity => 'Show Manga Reader Activity';

	/// Switch subtitle for showing manga reader activity
	///
	/// en: 'Display "Reading Chapter X" while reading manga'
	String get showReaderActivitySubtitle => 'Display "Reading Chapter X" while reading manga';

	/// Section title for presence customization
	///
	/// en: 'Presence Customization'
	String get presenceCustomization => 'Presence Customization';

	/// Tile title for idle activity status
	///
	/// en: 'Idle Activity Status'
	String get idleActivityStatus => 'Idle Activity Status';

	/// Switch title for showing episode/chapter numbers
	///
	/// en: 'Show Episode/Chapter Numbers'
	String get showEpisodeNumbers => 'Show Episode/Chapter Numbers';

	/// Switch subtitle for showing episode/chapter numbers
	///
	/// en: 'Include the current episode or chapter number'
	String get showEpisodeNumbersSubtitle => 'Include the current episode or chapter number';

	/// Switch title for showing watch/read progress
	///
	/// en: 'Show Watch/Read Progress'
	String get showProgress => 'Show Watch/Read Progress';

	/// Switch subtitle for showing watch/read progress
	///
	/// en: 'Display elapsed time and page progress'
	String get showProgressSubtitle => 'Display elapsed time and page progress';

	/// Switch title for showing media cover images
	///
	/// en: 'Show Media Cover Images'
	String get showMediaImages => 'Show Media Cover Images';

	/// Switch subtitle for showing media cover images
	///
	/// en: 'Display the anime/manga poster in Discord'
	String get showMediaImagesSubtitle => 'Display the anime/manga poster in Discord';

	/// Switch title for showing view buttons
	///
	/// en: 'Show View Buttons'
	String get showViewButtons => 'Show View Buttons';

	/// Switch subtitle for showing view buttons
	///
	/// en: 'Add a clickable button to the Anilist page'
	String get showViewButtonsSubtitle => 'Add a clickable button to the Anilist page';
}

// Path: extensions
class Translations$extensions$en {
	Translations$extensions$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Title for extensions/sources screen
	///
	/// en: 'Sources'
	String get sourcesTitle => 'Sources';

	/// Subtitle for extensions/sources screen
	///
	/// en: 'Extensions & Catalogs'
	String get catalogsSubtitle => 'Extensions & Catalogs';

	/// Filter label for all extension engines
	///
	/// en: 'All Engines'
	String get allEngines => 'All Engines';

	/// Filter label for all extension languages
	///
	/// en: 'All Languages'
	String get allLanguages => 'All Languages';

	/// Segment label for installed extensions with count
	///
	/// en: 'Installed ({count: String})'
	String installedCount({required String count}) => 'Installed (${count})';

	/// Segment label for available extensions with count
	///
	/// en: 'Get Extensions ({count: String})'
	String getExtensionsCount({required String count}) => 'Get Extensions (${count})';

	/// Tooltip for addons button on extensions screen
	///
	/// en: 'Addons (TorrServer)'
	String get addonsTooltip => 'Addons (TorrServer)';

	/// Tooltip for testing extensions
	///
	/// en: 'Test Extensions'
	String get testTooltip => 'Test Extensions';

	/// Tooltip for extension guide
	///
	/// en: 'Extension Guide'
	String get guideTooltip => 'Extension Guide';

	/// Search hint for extensions
	///
	/// en: 'Search extensions...'
	String get searchHint => 'Search extensions...';

	/// FAB label to manage engines
	///
	/// en: 'Manage Engines'
	String get manageEngines => 'Manage Engines';

	/// FAB label to manage repos
	///
	/// en: 'Manage Repos'
	String get manageRepos => 'Manage Repos';

	/// Bottom sheet title for managing extension engines
	///
	/// en: 'Manage Extension Engines'
	String get manageEnginesTitle => 'Manage Extension Engines';

	/// Description inside manage extension engines sheet
	///
	/// en: 'Enable or disable external extension runtime engines. Enabled engines will appear in your catalogs and discovery feeds alongside your native inbuilt sources.'
	String get manageEnginesDesc => 'Enable or disable external extension runtime engines. Enabled engines will appear in your catalogs and discovery feeds alongside your native inbuilt sources.';

	/// Subtitle for Mangayomi engine
	///
	/// en: 'External runtime engine for Anime & Manga extensions'
	String get engineMangayomiDesc => 'External runtime engine for Anime & Manga extensions';

	/// Subtitle for Tachiyomi / Aniyomi engine
	///
	/// en: 'External runtime engine for Manga & Anime extensions'
	String get engineAniyomiDesc => 'External runtime engine for Manga & Anime extensions';

	/// Subtitle for CloudStream engine
	///
	/// en: 'External runtime engine for Video streaming extensions'
	String get engineCloudStreamDesc => 'External runtime engine for Video streaming extensions';

	/// Subtitle for Kotatsu engine
	///
	/// en: 'External runtime engine for Manga reading extensions'
	String get engineKotatsuDesc => 'External runtime engine for Manga reading extensions';

	/// Subtitle for Sora engine
	///
	/// en: 'External runtime engine for Novel & Anime extensions'
	String get engineSoraDesc => 'External runtime engine for Novel & Anime extensions';
}

// Path: troubleshoot
class Translations$troubleshoot$en {
	Translations$troubleshoot$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Introductory text on troubleshoot screen
	///
	/// en: 'Use these options if you encounter broken playback, frozen scrapers, desynced tracking, or corrupted settings.'
	String get intro => 'Use these options if you encounter broken playback, frozen scrapers, desynced tracking, or corrupted settings.';

	/// Section title for storage & cache in troubleshoot
	///
	/// en: 'Storage & Cache'
	String get storageCacheSection => 'Storage & Cache';

	/// Tile title to clean incomplete downloads
	///
	/// en: 'Clean Incomplete Downloads'
	String get cleanIncompleteDownloads => 'Clean Incomplete Downloads';

	/// Tile subtitle for cleaning incomplete downloads
	///
	/// en: 'Review and purge {count: String} unfinished tasks & orphaned temp files'
	String cleanIncompleteDownloadsSubtitle({required String count}) => 'Review and purge ${count} unfinished tasks & orphaned temp files';

	/// Snackbar when no unfinished downloads found
	///
	/// en: 'No unfinished downloads or orphaned temp files found.'
	String get noUnfinishedDownloads => 'No unfinished downloads or orphaned temp files found.';

	/// Sheet title to review unfinished downloads
	///
	/// en: 'Review Unfinished Downloads'
	String get reviewUnfinishedTitle => 'Review Unfinished Downloads';

	/// Sheet description for reviewing unfinished downloads
	///
	/// en: 'Select unfinished queue tasks or incomplete temporary folders to permanently remove.'
	String get reviewUnfinishedDesc => 'Select unfinished queue tasks or incomplete temporary folders to permanently remove.';

	/// Button label to clean up selected items
	///
	/// en: 'Clean Up ({count: String})'
	String cleanUpBtn({required String count}) => 'Clean Up (${count})';

	/// Snackbar after cleaning up items
	///
	/// en: 'Cleaned up {count: String} item(s).'
	String cleanedUpSnack({required String count}) => 'Cleaned up ${count} item(s).';

	/// Tile title to clear image and poster cache
	///
	/// en: 'Clear Image & Poster Cache'
	String get clearImageCache => 'Clear Image & Poster Cache';

	/// Tile subtitle to clear image and poster cache
	///
	/// en: 'Purge loaded cover art thumbnails and temp files from memory & disk'
	String get clearImageCacheSubtitle => 'Purge loaded cover art thumbnails and temp files from memory & disk';

	/// Snackbar when image cache is purged
	///
	/// en: 'Image & poster cache purged from memory and disk.'
	String get imageCachePurged => 'Image & poster cache purged from memory and disk.';

	/// Tile title to flush scraper cache
	///
	/// en: 'Flush Scraper Cache'
	String get flushScraperCache => 'Flush Scraper Cache';

	/// Tile subtitle to flush scraper cache
	///
	/// en: 'Clear {count: String} temporary scraper responses and stream links'
	String flushScraperCacheSubtitle({required String count}) => 'Clear ${count} temporary scraper responses and stream links';

	/// Snackbar when scraper cache is flushed
	///
	/// en: 'Scraper cache flushed.'
	String get scraperCacheFlushed => 'Scraper cache flushed.';

	/// Section title for matching & scrapers
	///
	/// en: 'Matching & Scrapers'
	String get matchingScrapersSection => 'Matching & Scrapers';

	/// Tile title to clear all media mappings
	///
	/// en: 'Clear All Media Mappings'
	String get clearMediaMappings => 'Clear All Media Mappings';

	/// Tile subtitle to clear media mappings
	///
	/// en: 'Reset {count: String} preferred sources and manual matches'
	String clearMediaMappingsSubtitle({required String count}) => 'Reset ${count} preferred sources and manual matches';

	/// Footnote under clear media mappings
	///
	/// en: 'Fixes "Episodes Not Found" after extension updates. Forces automatic re-matching on your next visit.'
	String get clearMediaMappingsNote => 'Fixes "Episodes Not Found" after extension updates. Forces automatic re-matching on your next visit.';

	/// Dialog title to clear media mappings
	///
	/// en: 'Clear Media Mappings?'
	String get clearMediaMappingsDialogTitle => 'Clear Media Mappings?';

	/// Dialog body to clear media mappings
	///
	/// en: 'This will clear {count: String} saved preferred sources and manual matches.'
	String clearMediaMappingsDialogBody({required String count}) => 'This will clear ${count} saved preferred sources and manual matches.';

	/// Reassurance text that library, history, tracking are unaffected
	///
	/// en: 'Your library bookmarks, watch history, and tracking progression will not be affected.'
	String get libraryNotAffected => 'Your library bookmarks, watch history, and tracking progression will not be affected.';

	/// Snackbar when media mappings are cleared
	///
	/// en: 'Media mappings cleared.'
	String get mappingsCleared => 'Media mappings cleared.';

	/// Section title for extensions & repositories
	///
	/// en: 'Extensions & Repositories'
	String get extensionsReposSection => 'Extensions & Repositories';

	/// Tile title to clear all extension repos
	///
	/// en: 'Clear All Extension Repositories'
	String get clearAllReposTitle => 'Clear All Extension Repositories';

	/// Tile subtitle to clear all extension repos
	///
	/// en: 'Wipe all repository URLs across Aniyomi, Mangayomi, CloudStream, Kotatsu, and Sora'
	String get clearAllReposSubtitle => 'Wipe all repository URLs across Aniyomi, Mangayomi, CloudStream, Kotatsu, and Sora';

	/// Dialog title to clear all repos
	///
	/// en: 'Clear All Repositories?'
	String get clearAllReposDialogTitle => 'Clear All Repositories?';

	/// Dialog body to clear all repos
	///
	/// en: 'This will remove all added extension repository URLs across Aniyomi, Mangayomi, CloudStream, Kotatsu, and Sora. Installed extensions will remain until uninstalled.'
	String get clearAllReposDialogBody => 'This will remove all added extension repository URLs across Aniyomi, Mangayomi, CloudStream, Kotatsu, and Sora.\n\nInstalled extensions will remain until uninstalled.';

	/// Button label Clear All
	///
	/// en: 'Clear All'
	String get clearAllBtn => 'Clear All';

	/// Snackbar when all extension repos are cleared
	///
	/// en: 'All extension repositories cleared.'
	String get allReposCleared => 'All extension repositories cleared.';

	/// Tile title to uninstall all extensions
	///
	/// en: 'Uninstall All Extensions'
	String get uninstallAllExtTitle => 'Uninstall All Extensions';

	/// Tile subtitle to uninstall all extensions
	///
	/// en: 'Uninstall all extension plugins across all engines to fix corrupted builds'
	String get uninstallAllExtSubtitle => 'Uninstall all extension plugins across all engines to fix corrupted builds';

	/// Dialog title to uninstall all extensions
	///
	/// en: 'Uninstall All Extensions?'
	String get uninstallAllExtDialogTitle => 'Uninstall All Extensions?';

	/// Dialog body to uninstall all extensions
	///
	/// en: 'This will remove all installed extension plugins across all engines. Fixes crashes or broken sources caused by outdated/corrupted extension installs.'
	String get uninstallAllExtDialogBody => 'This will remove all installed extension plugins across all engines.\n\nFixes crashes or broken sources caused by outdated/corrupted extension installs.';

	/// Button label Uninstall All
	///
	/// en: 'Uninstall All'
	String get uninstallAllBtn => 'Uninstall All';

	/// Snackbar when all extensions are uninstalled
	///
	/// en: 'All installed extensions uninstalled.'
	String get allExtUninstalled => 'All installed extensions uninstalled.';

	/// Tile title to reset extension cache & preferences
	///
	/// en: 'Reset Extension Cache & Preferences'
	String get resetExtCacheTitle => 'Reset Extension Cache & Preferences';

	/// Tile subtitle to reset extension cache & preferences
	///
	/// en: 'Clear custom source preferences, cached metadata, and refresh engines'
	String get resetExtCacheSubtitle => 'Clear custom source preferences, cached metadata, and refresh engines';

	/// Dialog title to reset extension cache & preferences
	///
	/// en: 'Reset Extension Cache & Preferences?'
	String get resetExtCacheDialogTitle => 'Reset Extension Cache & Preferences?';

	/// Dialog body to reset extension cache & preferences
	///
	/// en: 'This will reset extension-specific settings, source preferences, and cached metadata, then reload active extension managers.'
	String get resetExtCacheDialogBody => 'This will reset extension-specific settings, source preferences, and cached metadata, then reload active extension managers.';

	/// Snackbar when extension cache & preferences are reset
	///
	/// en: 'Extension cache and preferences reset.'
	String get extCacheResetSnack => 'Extension cache and preferences reset.';

	/// Section title for sync & tracking
	///
	/// en: 'Sync & Tracking'
	String get syncTrackingSection => 'Sync & Tracking';

	/// Tile title to reset tracker bridges
	///
	/// en: 'Reset Tracker Bridges'
	String get resetTrackerBridges => 'Reset Tracker Bridges';

	/// Tile subtitle to reset tracker bridges
	///
	/// en: 'Clear {count: String} cached AniList to MAL ID pairings'
	String resetTrackerBridgesSubtitle({required String count}) => 'Clear ${count} cached AniList to MAL ID pairings';

	/// Dialog title to clear tracker bridges
	///
	/// en: 'Clear Tracker Bridges?'
	String get clearTrackerBridgesDialogTitle => 'Clear Tracker Bridges?';

	/// Snackbar when tracker bridges are cleared
	///
	/// en: 'Tracker bridges cleared.'
	String get trackerBridgesCleared => 'Tracker bridges cleared.';

	/// Section title for authentication & accounts
	///
	/// en: 'Authentication & Accounts'
	String get authAccountsSection => 'Authentication & Accounts';

	/// Tile title to reset authentication data
	///
	/// en: 'Reset Authentication Data'
	String get resetAuthTitle => 'Reset Authentication Data';

	/// Tile subtitle to reset authentication data
	///
	/// en: 'Log out and erase all saved credentials (AniList, MAL, Kitsu, SIMKL, Discord, Commentum)'
	String get resetAuthSubtitle => 'Log out and erase all saved credentials (AniList, MAL, Kitsu, SIMKL, Discord, Commentum)';

	/// Dialog title to reset auth data
	///
	/// en: 'Reset Authentication Data?'
	String get resetAuthDialogTitle => 'Reset Authentication Data?';

	/// Dialog lead text for resetting auth data
	///
	/// en: 'This will sign out of all linked accounts and erase saved tokens:'
	String get resetAuthDialogLead => 'This will sign out of all linked accounts and erase saved tokens:';

	/// Bullet list of services signed out
	///
	/// en: '• Tracker accounts (AniList, MyAnimeList, Kitsu, SIMKL) • Discord Rich Presence integration • Commentum discussions session'
	String get resetAuthDialogList => '• Tracker accounts (AniList, MyAnimeList, Kitsu, SIMKL)\n• Discord Rich Presence integration\n• Commentum discussions session';

	/// Note that local bookmarks, history, and downloads are safe
	///
	/// en: 'Your local bookmarks, watch history, and downloads will NOT be affected.'
	String get localDataSafeNote => 'Your local bookmarks, watch history, and downloads will NOT be affected.';

	/// Button label Reset Auth
	///
	/// en: 'Reset Auth'
	String get resetAuthBtn => 'Reset Auth';

	/// Snackbar when auth tokens are cleared
	///
	/// en: 'All authentication tokens cleared and accounts signed out.'
	String get authClearedSnack => 'All authentication tokens cleared and accounts signed out.';

	/// Section title for data management & reset
	///
	/// en: 'Data Management & Reset'
	String get dataMgmtSection => 'Data Management & Reset';

	/// Tile & sheet title for selective data clear
	///
	/// en: 'Clear App Data (Selective)'
	String get clearDataSelectiveTitle => 'Clear App Data (Selective)';

	/// Tile subtitle for selective data clear
	///
	/// en: 'Selectively wipe history, bookmarks, caches, mappings, or perform a full wipe'
	String get clearDataSelectiveSubtitle => 'Selectively wipe history, bookmarks, caches, mappings, or perform a full wipe';

	/// Label in selective clear sheet
	///
	/// en: 'Select data categories to purge:'
	String get selectCategoriesToPurge => 'Select data categories to purge:';

	/// Dialog title to confirm selective data wipe
	///
	/// en: 'Confirm Data Wipe?'
	String get confirmDataWipeTitle => 'Confirm Data Wipe?';

	/// Dialog body to confirm selective data wipe
	///
	/// en: 'This will permanently delete the {count: String} selected categories. This action cannot be undone.'
	String confirmDataWipeBody({required String count}) => 'This will permanently delete the ${count} selected categories. This action cannot be undone.';

	/// Button label Wipe Selected
	///
	/// en: 'Wipe Selected'
	String get wipeSelectedBtn => 'Wipe Selected';

	/// Button label Wipe Selected with count
	///
	/// en: 'Wipe Selected ({count: String})'
	String wipeSelectedCountBtn({required String count}) => 'Wipe Selected (${count})';

	/// Snackbar after purging selected categories
	///
	/// en: 'Purged {count: String} selected data categories.'
	String purgedCategoriesSnack({required String count}) => 'Purged ${count} selected data categories.';

	/// Tile title to reset app settings to default
	///
	/// en: 'Reset App Settings to Default'
	String get resetAppSettingsTitle => 'Reset App Settings to Default';

	/// Tile subtitle to reset app settings
	///
	/// en: 'Restore all player, UI, and extension preferences without affecting saved data'
	String get resetAppSettingsSubtitle => 'Restore all player, UI, and extension preferences without affecting saved data';

	/// Dialog title to reset app settings
	///
	/// en: 'Reset App Settings?'
	String get resetAppSettingsDialogTitle => 'Reset App Settings?';

	/// Dialog body to reset app settings
	///
	/// en: 'This will revert all player, UI theme, extension, and content settings back to factory defaults. Your library bookmarks, history, and downloads will remain intact.'
	String get resetAppSettingsDialogBody => 'This will revert all player, UI theme, extension, and content settings back to factory defaults.\n\nYour library bookmarks, history, and downloads will remain intact.';

	/// Button label Reset Settings
	///
	/// en: 'Reset Settings'
	String get resetSettingsBtn => 'Reset Settings';

	/// Snackbar when app settings are restored
	///
	/// en: 'App settings restored to defaults.'
	String get settingsRestoredSnack => 'App settings restored to defaults.';

	/// Category title for watch & read history
	///
	/// en: 'Watch & Read History'
	String get catHistory => 'Watch & Read History';

	/// Category subtitle for history count
	///
	/// en: '{count: String} history entries'
	String catHistorySub({required String count}) => '${count} history entries';

	/// Category title for library & bookmarks
	///
	/// en: 'Library & Bookmarks'
	String get catLibrary => 'Library & Bookmarks';

	/// Category subtitle for library count
	///
	/// en: '{count: String} saved titles in your library'
	String catLibrarySub({required String count}) => '${count} saved titles in your library';

	/// Category title for scraper & network cache
	///
	/// en: 'Scraper & Network Cache'
	String get catCache => 'Scraper & Network Cache';

	/// Category subtitle for cache count
	///
	/// en: '{count: String} cached API responses and stream links'
	String catCacheSub({required String count}) => '${count} cached API responses and stream links';

	/// Category title for media & source mappings
	///
	/// en: 'Media & Source Mappings'
	String get catMappings => 'Media & Source Mappings';

	/// Category subtitle for mappings count
	///
	/// en: '{count: String} preferred sources and manual matches'
	String catMappingsSub({required String count}) => '${count} preferred sources and manual matches';

	/// Category title for tracker bridges
	///
	/// en: 'Tracker Bridges'
	String get catBridges => 'Tracker Bridges';

	/// Category subtitle for tracker bridges count
	///
	/// en: '{count: String} AniList to MAL ID mapping links'
	String catBridgesSub({required String count}) => '${count} AniList to MAL ID mapping links';

	/// Category title for incomplete downloads & temp files
	///
	/// en: 'Incomplete Downloads & Temp Files'
	String get catDownloads => 'Incomplete Downloads & Temp Files';

	/// Category subtitle for incomplete downloads count
	///
	/// en: '{count: String} pending download tasks and temp files'
	String catDownloadsSub({required String count}) => '${count} pending download tasks and temp files';

	/// Category subtitle for saved auth tokens count
	///
	/// en: '{count: String} saved tokens (AniList, MAL, Kitsu, Discord)'
	String catAuthSub({required String count}) => '${count} saved tokens (AniList, MAL, Kitsu, Discord)';

	/// Category title for app preferences & settings
	///
	/// en: 'App Preferences & Settings'
	String get catSettings => 'App Preferences & Settings';

	/// Category subtitle for app preferences & settings
	///
	/// en: 'Reset all player, UI, and extension settings to defaults'
	String get catSettingsSub => 'Reset all player, UI, and extension settings to defaults';
}

// Path: appearance
class Translations$appearance$en {
	Translations$appearance$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Sheet title for global UI customization
	///
	/// en: 'Global UI Customization'
	String get globalUiTitle => 'Global UI Customization';

	/// Slider title for border roundness
	///
	/// en: 'Border Roundness'
	String get borderRoundness => 'Border Roundness';

	/// Slider subtitle for border roundness
	///
	/// en: 'Corner roundness across the app'
	String get borderRoundnessSubtitle => 'Corner roundness across the app';

	/// Slider title for font scale
	///
	/// en: 'Font Scale'
	String get fontScale => 'Font Scale';

	/// Slider subtitle for font scale
	///
	/// en: 'Scale text size globally'
	String get fontScaleSubtitle => 'Scale text size globally';

	/// Slider title for widget scale
	///
	/// en: 'Widget Scale'
	String get widgetScale => 'Widget Scale';

	/// Slider subtitle for widget scale
	///
	/// en: 'Scale media cards & navigation bar'
	String get widgetScaleSubtitle => 'Scale media cards & navigation bar';

	/// Preview primary text
	///
	/// en: 'Primary text'
	String get primaryText => 'Primary text';

	/// Preview secondary text
	///
	/// en: 'Secondary text'
	String get secondaryText => 'Secondary text';
}

// Path: picker
class Translations$picker$en {
	Translations$picker$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Default toggles title in picker sheet shell
	///
	/// en: 'Display Options'
	String get displayOptions => 'Display Options';

	/// Options title for card style picker
	///
	/// en: 'Card Style Preset'
	String get cardStylePreset => 'Card Style Preset';

	/// Options title for continue watching style picker
	///
	/// en: 'Continue Watching Style Preset'
	String get continueWatchingPreset => 'Continue Watching Style Preset';

	/// Options title for continue reading style picker
	///
	/// en: 'Continue Reading Style Preset'
	String get continueReadingPreset => 'Continue Reading Style Preset';

	/// FilterChip label for ratings
	///
	/// en: 'Ratings'
	String get ratingsChip => 'Ratings';

	/// FilterChip label for release year
	///
	/// en: 'Release Year'
	String get releaseYearChip => 'Release Year';

	/// FilterChip label for wide mode
	///
	/// en: 'Wide Mode'
	String get wideModeChip => 'Wide Mode';

	/// FilterChip label for portrait mode
	///
	/// en: 'Portrait Mode'
	String get portraitModeChip => 'Portrait Mode';
}

// Path: card
class Translations$card$en {
	Translations$card$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Description for classic card style
	///
	/// en: 'Classic poster layout with metadata overlay'
	String get styleClassicDesc => 'Classic poster layout with metadata overlay';

	/// Description for minimal card style
	///
	/// en: 'Clean border-free poster card'
	String get styleMinimalDesc => 'Clean border-free poster card';

	/// Description for expressive card style
	///
	/// en: 'Spacious container with bold badges'
	String get styleExpressiveDesc => 'Spacious container with bold badges';

	/// Description for material card style
	///
	/// en: 'Rounded Material card styling'
	String get styleMaterialDesc => 'Rounded Material card styling';

	/// Description for cinematic card style
	///
	/// en: 'Full-bleed cinematic landscape view'
	String get styleCinematicDesc => 'Full-bleed cinematic landscape view';

	/// Description for neon card style
	///
	/// en: 'Glowing vibrant accent borders'
	String get styleNeonDesc => 'Glowing vibrant accent borders';

	/// Description for compact card style
	///
	/// en: 'Dense compact layout for high density'
	String get styleCompactDesc => 'Dense compact layout for high density';

	/// Description for editorial card style
	///
	/// en: 'High-whitespace magazine design'
	String get styleEditorialDesc => 'High-whitespace magazine design';

	/// Description for wide banner card style
	///
	/// en: 'Wide horizontal banner card'
	String get styleWideBannerDesc => 'Wide horizontal banner card';
}

// Path: episode
class Translations$episode$en {
	Translations$episode$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Sheet title for episode view mode
	///
	/// en: 'Episode View Mode'
	String get modeTitle => 'Episode View Mode';

	/// Options title for episode view mode
	///
	/// en: 'Episode View Mode Preset'
	String get modePreset => 'Episode View Mode Preset';

	/// Description for classic episode mode
	///
	/// en: 'Detailed list with episode art and title'
	String get modeClassicDesc => 'Detailed list with episode art and title';

	/// Description for grid episode mode
	///
	/// en: 'Thumbnail grid with episode numbers'
	String get modeGridDesc => 'Thumbnail grid with episode numbers';

	/// Description for box episode mode
	///
	/// en: 'Compact numbered boxes — great for long anime'
	String get modeBoxDesc => 'Compact numbered boxes — great for long anime';

	/// Description for compact episode mode
	///
	/// en: 'Clean text rows without thumbnails for fast browsing'
	String get modeCompactDesc => 'Clean text rows without thumbnails for fast browsing';

	/// Description for cover episode mode
	///
	/// en: 'Wide landscape cards with thumbnail preview and details'
	String get modeCoverDesc => 'Wide landscape cards with thumbnail preview and details';
}

// Path: header
class Translations$header$en {
	Translations$header$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Sheet title for home header style
	///
	/// en: 'Home Header Style'
	String get styleTitle => 'Home Header Style';

	/// Options title for home header style
	///
	/// en: 'Header Layout Preset'
	String get stylePreset => 'Header Layout Preset';

	/// Description for classic header style
	///
	/// en: 'Balanced avatar and greeting'
	String get styleClassicDesc => 'Balanced avatar and greeting';

	/// Description for minimal header style
	///
	/// en: 'Compact single-line row'
	String get styleMinimalDesc => 'Compact single-line row';

	/// Description for material header style
	///
	/// en: 'Segmented pill layout'
	String get styleMaterialDesc => 'Segmented pill layout';

	/// Description for prominent header style
	///
	/// en: 'Expressive hero layout'
	String get styleProminentDesc => 'Expressive hero layout';

	/// Description for docked header style
	///
	/// en: 'Seamless side-by-side tv layout'
	String get styleDockedDesc => 'Seamless side-by-side tv layout';
}

// Path: presets
class Translations$presets$en {
	Translations$presets$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Sheet title for preset gallery
	///
	/// en: 'Preset Gallery'
	String get galleryTitle => 'Preset Gallery';

	/// Chip label for curated presets count
	///
	/// en: 'Curated ({count: String})'
	String curatedCount({required String count}) => 'Curated (${count})';

	/// Chip label for custom presets count
	///
	/// en: 'Custom ({count: String})'
	String customCount({required String count}) => 'Custom (${count})';

	/// Header for built-in themes
	///
	/// en: 'BUILT-IN THEMES'
	String get builtInHeader => 'BUILT-IN THEMES';

	/// Header for user custom themes
	///
	/// en: 'YOUR CUSTOM THEMES'
	String get customHeader => 'YOUR CUSTOM THEMES';

	/// Snackbar when a preset is loaded
	///
	/// en: 'Loaded preset: {name: String}'
	String loadedSnack({required String name}) => 'Loaded preset: ${name}';

	/// Empty state title for custom presets
	///
	/// en: 'No custom presets yet'
	String get noCustomTitle => 'No custom presets yet';

	/// Empty state subtitle for custom presets
	///
	/// en: 'Use "Create Theme" above or import a .json theme from the community.'
	String get noCustomSubtitle => 'Use "Create Theme" above or import a .json theme from the community.';

	/// Button label to snapshot current theme
	///
	/// en: 'Snapshot Current'
	String get snapshotCurrent => 'Snapshot Current';

	/// Button label to import JSON preset
	///
	/// en: 'Import JSON'
	String get importJson => 'Import JSON';

	/// Button label to export preset
	///
	/// en: 'Export'
	String get exportTheme => 'Export';

	/// Sheet title to export preset JSON
	///
	/// en: 'Export Preset JSON'
	String get exportPresetTitle => 'Export Preset JSON';

	/// Sheet title to export current theme
	///
	/// en: 'Export Current Theme'
	String get exportCurrentTitle => 'Export Current Theme';

	/// Prompt text when exporting a named preset
	///
	/// en: 'Customize the metadata before exporting "{name: String}" to clipboard:'
	String exportPresetPrompt({required String name}) => 'Customize the metadata before exporting "${name}" to clipboard:';

	/// Prompt text when exporting current theme
	///
	/// en: 'Customize the metadata before exporting your current theme settings to clipboard:'
	String get exportCurrentPrompt => 'Customize the metadata before exporting your current theme settings to clipboard:';

	/// TextField label for preset name
	///
	/// en: 'Preset Name'
	String get presetName => 'Preset Name';

	/// TextField label for author/creator
	///
	/// en: 'Author / Creator'
	String get authorCreator => 'Author / Creator';

	/// TextField label for preset description
	///
	/// en: 'Description'
	String get description => 'Description';

	/// Button label to copy JSON
	///
	/// en: 'Copy JSON'
	String get copyJson => 'Copy JSON';

	/// Snackbar when preset JSON is copied
	///
	/// en: 'Copied "{name: String}" JSON by {author: String} to clipboard!'
	String copiedSnack({required String name, required String author}) => 'Copied "${name}" JSON by ${author} to clipboard!';

	/// Sheet title to import theme JSON
	///
	/// en: 'Import Theme (.json)'
	String get importTitle => 'Import Theme (.json)';

	/// Prompt to paste theme JSON
	///
	/// en: 'Paste a ShonenX Theme JSON code below:'
	String get pasteBelow => 'Paste a ShonenX Theme JSON code below:';

	/// Button label to paste from clipboard
	///
	/// en: 'Paste Clipboard'
	String get pasteClipboard => 'Paste Clipboard';

	/// Button label to save imported preset without applying
	///
	/// en: 'Save Only'
	String get saveOnly => 'Save Only';

	/// Button label to install and apply imported preset
	///
	/// en: 'Install & Apply'
	String get installApply => 'Install & Apply';

	/// Snackbar when preset is saved without applying
	///
	/// en: 'Saved "{name: String}" to Custom Themes (not applied).'
	String savedNotApplied({required String name}) => 'Saved "${name}" to Custom Themes (not applied).';

	/// Snackbar when preset is installed and applied
	///
	/// en: 'Successfully installed & applied "{name: String}"!'
	String installedApplied({required String name}) => 'Successfully installed & applied "${name}"!';

	/// Snackbar when imported JSON is invalid
	///
	/// en: 'Invalid JSON format: {error: String}'
	String invalidJson({required String error}) => 'Invalid JSON format: ${error}';

	/// Sheet title to snapshot current theme
	///
	/// en: 'Snapshot Current Theme'
	String get snapshotTitle => 'Snapshot Current Theme';

	/// Button label to save snapshot
	///
	/// en: 'Save Snapshot'
	String get saveSnapshot => 'Save Snapshot';

	/// Snackbar when snapshot is saved
	///
	/// en: 'Saved "{name: String}" to your presets!'
	String savedSnapshotSnack({required String name}) => 'Saved "${name}" to your presets!';

	/// Tooltip for exporting/sharing preset
	///
	/// en: 'Export / Share JSON'
	String get exportShareTooltip => 'Export / Share JSON';

	/// Tooltip for deleting custom preset
	///
	/// en: 'Delete Preset'
	String get deleteTooltip => 'Delete Preset';
}

// Path: subtitle
class Translations$subtitle$en {
	Translations$subtitle$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// ExpansionTile title for advanced subtitle settings
	///
	/// en: 'Advanced Settings'
	String get advancedSettings => 'Advanced Settings';

	/// Switch title for custom engine overlay
	///
	/// en: 'Custom Engine Overlay'
	String get customEngineOverlay => 'Custom Engine Overlay';

	/// Warning when native subtitles are active
	///
	/// en: 'Native subtitles active. Some appearance settings may be ignored.'
	String get nativeActiveWarning => 'Native subtitles active. Some appearance settings may be ignored.';

	/// Dropdown title for subtitle font family
	///
	/// en: 'Font Family'
	String get fontFamily => 'Font Family';

	/// Slider title for subtitle size scale
	///
	/// en: 'Size Scale'
	String get sizeScale => 'Size Scale';

	/// Tile title for subtitle font color
	///
	/// en: 'Font Color'
	String get fontColor => 'Font Color';

	/// Switch title for bold subtitle text
	///
	/// en: 'Bold Text'
	String get boldText => 'Bold Text';

	/// Slider title for subtitle line height
	///
	/// en: 'Line Height'
	String get lineHeight => 'Line Height';

	/// Tile title for subtitle outline color
	///
	/// en: 'Outline Color'
	String get outlineColor => 'Outline Color';

	/// Slider title for subtitle outline size
	///
	/// en: 'Outline Size'
	String get outlineSize => 'Outline Size';

	/// Tile title for subtitle shadow color
	///
	/// en: 'Shadow Color'
	String get shadowColor => 'Shadow Color';

	/// Slider title for subtitle shadow blur
	///
	/// en: 'Shadow Blur'
	String get shadowBlur => 'Shadow Blur';

	/// Slider title for subtitle bottom padding
	///
	/// en: 'Bottom Padding'
	String get bottomPadding => 'Bottom Padding';

	/// Slider title for subtitle background padding
	///
	/// en: 'Background Padding'
	String get bgPadding => 'Background Padding';

	/// Slider title for subtitle letter spacing
	///
	/// en: 'Letter Spacing'
	String get letterSpacing => 'Letter Spacing';

	/// Slider title for subtitle word spacing
	///
	/// en: 'Word Spacing'
	String get wordSpacing => 'Word Spacing';

	/// TextField label for hex color code
	///
	/// en: 'Hex Code (AARRGGBB)'
	String get hexCodeLabel => 'Hex Code (AARRGGBB)';

	/// Switch title to enable subtitle translation
	///
	/// en: 'Enable Translation'
	String get transEnable => 'Enable Translation';

	/// Switch title for auto-translate
	///
	/// en: 'Auto-Translate'
	String get transAuto => 'Auto-Translate';

	/// Switch subtitle for auto-translate
	///
	/// en: 'Translate when preferred subtitle language is missing'
	String get transAutoSubtitle => 'Translate when preferred subtitle language is missing';

	/// Dropdown title for translation strategy
	///
	/// en: 'Strategy'
	String get transStrategy => 'Strategy';

	/// Dropdown item for bulk translation
	///
	/// en: 'Bulk (Pre-load full episode)'
	String get transStrategyBulk => 'Bulk (Pre-load full episode)';

	/// Dropdown item for on-demand translation
	///
	/// en: 'On-Demand (Live chunks)'
	String get transStrategyOnDemand => 'On-Demand (Live chunks)';

	/// Section title for translation provider priority
	///
	/// en: 'Provider Priority'
	String get transProviderPriority => 'Provider Priority';

	/// Section title for API keys
	///
	/// en: 'API Keys'
	String get transApiKeys => 'API Keys';

	/// Subtitle when provider is configured
	///
	/// en: 'Configured ({detail: String})'
	String transConfigured({required String detail}) => 'Configured (${detail})';

	/// Subtitle to set API key
	///
	/// en: 'Set API Key'
	String get transSetApiKey => 'Set API Key';

	/// Subtitle to set DeepL auth key
	///
	/// en: 'Set Auth Key'
	String get transSetAuthKey => 'Set Auth Key';

	/// Subtitle to set OpenAI API key and URL
	///
	/// en: 'Set API Key & URL'
	String get transSetApiKeyUrl => 'Set API Key & URL';

	/// Label while calculating cache size
	///
	/// en: 'Calculating...'
	String get transCalculating => 'Calculating...';

	/// Subtitle for free Google translate provider
	///
	/// en: 'Free (No key needed)'
	String get transFreeNoKey => 'Free (No key needed)';

	/// Subtitle when API key is missing
	///
	/// en: 'Key missing'
	String get transKeyMissing => 'Key missing';

	/// TextField label for API Key
	///
	/// en: 'API Key'
	String get transApiKeyLabel => 'API Key';

	/// TextField label for AI model
	///
	/// en: 'Model'
	String get transModelLabel => 'Model';

	/// TextField label for DeepL Auth Key
	///
	/// en: 'Auth Key'
	String get transAuthKeyLabel => 'Auth Key';

	/// Switch title for DeepL Pro API
	///
	/// en: 'Use DeepL Pro API'
	String get transUseDeepLPro => 'Use DeepL Pro API';

	/// TextField label for OpenAI Base URL
	///
	/// en: 'Base URL'
	String get transBaseUrlLabel => 'Base URL';

	/// Dialog body to confirm clearing subtitle translation cache
	///
	/// en: 'Delete all saved offline translations?'
	String get transDeleteAllConfirm => 'Delete all saved offline translations?';
}

// Path: theme
class Translations$theme$en {
	Translations$theme$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// Section title for surface styling
	///
	/// en: 'Surface Styling'
	String get effectsSurfaceStyling => 'Surface Styling';

	/// Slider title for blend level
	///
	/// en: 'Blend Level'
	String get effectsBlendLevel => 'Blend Level';

	/// Slider subtitle for blend level
	///
	/// en: 'Color infusion intensity'
	String get effectsBlendLevelSubtitle => 'Color infusion intensity';

	/// Switch title for gradient surfaces
	///
	/// en: 'Gradient Surfaces'
	String get effectsGradientSurfaces => 'Gradient Surfaces';

	/// Subtitle when effect is disabled with Pure Black
	///
	/// en: 'Disabled with Pure Black'
	String get effectsDisabledWithPureBlack => 'Disabled with Pure Black';

	/// Switch subtitle for gradient surfaces
	///
	/// en: 'Subtle gradients instead of flat fills'
	String get effectsGradientSurfacesSubtitle => 'Subtle gradients instead of flat fills';

	/// Dropdown title for gradient shape
	///
	/// en: 'Gradient Shape'
	String get effectsGradientShape => 'Gradient Shape';

	/// Dropdown title for gradient angle
	///
	/// en: 'Gradient Angle'
	String get effectsGradientAngle => 'Gradient Angle';

	/// Dropdown title for gradient palette
	///
	/// en: 'Gradient Palette'
	String get effectsGradientPalette => 'Gradient Palette';

	/// Slider title for gradient intensity
	///
	/// en: 'Gradient Intensity'
	String get effectsGradientIntensity => 'Gradient Intensity';

	/// Slider subtitle for gradient intensity
	///
	/// en: 'Color vibrancy over background'
	String get effectsGradientIntensitySubtitle => 'Color vibrancy over background';

	/// Section title for texture
	///
	/// en: 'Texture'
	String get effectsTextureSection => 'Texture';

	/// Switch title for noise overlay
	///
	/// en: 'Noise Overlay'
	String get effectsNoiseOverlay => 'Noise Overlay';

	/// Switch subtitle for noise overlay
	///
	/// en: 'Overlay a subtle textured grain grid'
	String get effectsNoiseOverlaySubtitle => 'Overlay a subtle textured grain grid';

	/// Slider title for noise intensity
	///
	/// en: 'Noise Intensity'
	String get effectsNoiseIntensity => 'Noise Intensity';

	/// Slider subtitle for noise intensity
	///
	/// en: 'Textured grain strength'
	String get effectsNoiseIntensitySubtitle => 'Textured grain strength';

	/// Tile title for custom wallpaper
	///
	/// en: 'Custom Wallpaper'
	String get wallpaperCustomTitle => 'Custom Wallpaper';

	/// Subtitle to change custom background image
	///
	/// en: 'Change custom background image'
	String get wallpaperChangeSubtitle => 'Change custom background image';

	/// Subtitle to select custom background image
	///
	/// en: 'Select a custom background image'
	String get wallpaperSelectSubtitle => 'Select a custom background image';

	/// Tile title to customize wallpaper
	///
	/// en: 'Customize Wallpaper'
	String get wallpaperCustomizeTitle => 'Customize Wallpaper';

	/// Tile subtitle to customize wallpaper
	///
	/// en: 'Adjust blur, opacity, saturation, and brightness'
	String get wallpaperCustomizeSubtitle => 'Adjust blur, opacity, saturation, and brightness';

	/// Switch title to use wallpaper colors
	///
	/// en: 'Use Wallpaper Colors'
	String get wallpaperUseColors => 'Use Wallpaper Colors';

	/// Switch subtitle to generate theme colors from wallpaper
	///
	/// en: 'Generate theme colors from the wallpaper'
	String get wallpaperUseColorsSubtitle => 'Generate theme colors from the wallpaper';

	/// Tile title to remove wallpaper
	///
	/// en: 'Remove Wallpaper'
	String get wallpaperRemoveTitle => 'Remove Wallpaper';

	/// Tile subtitle to remove wallpaper
	///
	/// en: 'Clear custom background image'
	String get wallpaperRemoveSubtitle => 'Clear custom background image';

	/// Button label to apply wallpaper
	///
	/// en: 'Apply Wallpaper'
	String get wallpaperApplyBtn => 'Apply Wallpaper';

	/// Badge label showing count of themes
	///
	/// en: '{count: String} Themes'
	String countThemes({required String count}) => '${count} Themes';

	/// Badge label showing count of palettes
	///
	/// en: '{count: String} Palettes'
	String countPalettes({required String count}) => '${count} Palettes';
}

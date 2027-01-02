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
class TranslationsBn extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsBn({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.bn,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver);

	/// Metadata for the translations of <bn>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	late final TranslationsBn _root = this; // ignore: unused_field

	@override 
	TranslationsBn $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsBn(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$nav$bn nav = _Translations$nav$bn._(_root);
	@override late final _Translations$common$bn common = _Translations$common$bn._(_root);
	@override late final _Translations$home$bn home = _Translations$home$bn._(_root);
	@override late final _Translations$discovery$bn discovery = _Translations$discovery$bn._(_root);
	@override late final _Translations$details$bn details = _Translations$details$bn._(_root);
	@override late final _Translations$player$bn player = _Translations$player$bn._(_root);
	@override late final _Translations$reader$bn reader = _Translations$reader$bn._(_root);
	@override late final _Translations$library$bn library = _Translations$library$bn._(_root);
	@override late final _Translations$tracking$bn tracking = _Translations$tracking$bn._(_root);
	@override late final _Translations$downloads$bn downloads = _Translations$downloads$bn._(_root);
	@override late final _Translations$settings$bn settings = _Translations$settings$bn._(_root);
	@override late final _Translations$tv$bn tv = _Translations$tv$bn._(_root);
	@override late final _Translations$episodes$bn episodes = _Translations$episodes$bn._(_root);
	@override late final _Translations$chapters$bn chapters = _Translations$chapters$bn._(_root);
	@override late final _Translations$results$bn results = _Translations$results$bn._(_root);
	@override late final _Translations$notifications$bn notifications = _Translations$notifications$bn._(_root);
	@override late final _Translations$items$bn items = _Translations$items$bn._(_root);
	@override late final _Translations$history$bn history = _Translations$history$bn._(_root);
	@override late final _Translations$ui$bn ui = _Translations$ui$bn._(_root);
	@override late final _Translations$about$bn about = _Translations$about$bn._(_root);
	@override late final _Translations$addons$bn addons = _Translations$addons$bn._(_root);
	@override late final _Translations$cache$bn cache = _Translations$cache$bn._(_root);
	@override late final _Translations$content$bn content = _Translations$content$bn._(_root);
	@override late final _Translations$permissions$bn permissions = _Translations$permissions$bn._(_root);
	@override late final _Translations$source$bn source = _Translations$source$bn._(_root);
	@override late final _Translations$updates$bn updates = _Translations$updates$bn._(_root);
	@override late final _Translations$backup$bn backup = _Translations$backup$bn._(_root);
	@override late final _Translations$download$bn download = _Translations$download$bn._(_root);
	@override late final _Translations$security$bn security = _Translations$security$bn._(_root);
	@override late final _Translations$discord$bn discord = _Translations$discord$bn._(_root);
	@override late final _Translations$extensions$bn extensions = _Translations$extensions$bn._(_root);
	@override late final _Translations$troubleshoot$bn troubleshoot = _Translations$troubleshoot$bn._(_root);
	@override late final _Translations$appearance$bn appearance = _Translations$appearance$bn._(_root);
	@override late final _Translations$picker$bn picker = _Translations$picker$bn._(_root);
	@override late final _Translations$card$bn card = _Translations$card$bn._(_root);
	@override late final _Translations$episode$bn episode = _Translations$episode$bn._(_root);
	@override late final _Translations$header$bn header = _Translations$header$bn._(_root);
	@override late final _Translations$presets$bn presets = _Translations$presets$bn._(_root);
	@override late final _Translations$subtitle$bn subtitle = _Translations$subtitle$bn._(_root);
	@override late final _Translations$theme$bn theme = _Translations$theme$bn._(_root);
	@override late final _Translations$onboarding$bn onboarding = _Translations$onboarding$bn._(_root);
	@override late final _Translations$calendar$bn calendar = _Translations$calendar$bn._(_root);
	@override late final _Translations$comments$bn comments = _Translations$comments$bn._(_root);
}

// Path: nav
class _Translations$nav$bn extends Translations$nav$en {
	_Translations$nav$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get home => 'হোম';
	@override String get search => 'অনুসন্ধান';
	@override String get library => 'লাইব্রেরি';
	@override String get downloads => 'ডাউনলোড';
	@override String get settings => 'সেটিংস';
	@override String get discover => 'অন্বেষণ';
	@override String get barStylePreset => 'নেভিগেশন বার প্রিসেট';
	@override String get barClassicDesc => 'আধুনিক ব্যাকড্রপ ব্লারসহ ভাসমান কন্টেইনার';
	@override String get barMinimalDesc => 'মসৃণ, স্বচ্ছ ভাসমান গ্লাস ডক স্টাইল';
	@override String get barFrostedDesc => 'অতি-স্বচ্ছ ফ্রস্টেড গ্লাসমরফিজম লেআউট';
	@override String get barMaterialDesc => 'নেভিগেশন ইন্ডিকেটরসহ Material You গোলাকার ক্যাপসুল';
	@override String get barDockedDesc => 'স্ক্রিনের নিচে সংযুক্ত সলিড এজ-টু-এজ লেআউট';
}

// Path: common
class _Translations$common$bn extends Translations$common$en {
	_Translations$common$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get cancel => 'বাতিল';
	@override String get save => 'সংরক্ষণ';
	@override String get confirm => 'নিশ্চিত করুন';
	@override String get delete => 'মুছুন';
	@override String get retry => 'পুনরায় চেষ্টা';
	@override String get close => 'বন্ধ করুন';
	@override String get done => 'সম্পন্ন';
	@override String get error => 'ত্রুটি';
	@override String get loading => 'লোড হচ্ছে...';
	@override String get none => 'কোনটিই নয়';
	@override String get unknown => 'অজানা';
	@override String get search => 'অনুসন্ধান';
	@override String get filter => 'ফিল্টার';
	@override String get clear => 'মুছে ফেলুন';
	@override String get back => 'ফিরে যান';
	@override String get apply => 'প্রয়োগ করুন';
	@override String get reset => 'রিসেট';
	@override String get edit => 'সম্পাদনা';
	@override String get share => 'শেয়ার করুন';
	@override String get copy => 'কপি করুন';
	@override String get copied => 'ক্লিপবোর্ডে কপি করা হয়েছে';
	@override String get refresh => 'রিফ্রেশ করুন';
	@override String get success => 'সফল';
	@override String get warning => 'সতর্কতা';
	@override String get failed => 'ব্যর্থ হয়েছে';
	@override String get remove => 'অপসারণ';
	@override String get all => 'সব';
	@override String get install => 'ইনস্টল করুন';
	@override String get uninstall => 'আনইনস্টল করুন';
	@override String get update => 'আপডেট করুন';
	@override String get installed => 'ইনস্টল করা';
	@override String get enabled => 'চালু';
	@override String get disabled => 'বন্ধ';
	@override String get defaultValue => 'ডিফল্ট';
	@override String get selectAll => 'সব নির্বাচন করুন';
	@override String get clearAll => 'সব মুছুন';
	@override String get resetFilters => 'ফিল্টার রিসেট করুন';
	@override String get viewAll => 'সব দেখুন';
	@override String get moreActions => 'আরও কার্যকলাপ';
	@override String get reload => 'আবার লোড করুন';
	@override String get openInBrowser => 'ব্রাউজারে খুলুন';
	@override String get forward => 'সামনে';
	@override String get importFile => 'ফাইল ইমপোর্ট করুন';
	@override String get importAction => 'ইমপোর্ট';
	@override String get exportAction => 'এক্সপোর্ট';
	@override String get dismiss => 'বন্ধ করুন';
	@override String get signIn => 'সাইন ইন';
	@override String get next => 'পরবর্তী';
	@override String get previous => 'পূর্ববর্তী';
	@override String get continueAction => 'চালিয়ে যান';
	@override String get skip => 'এড়িয়ে যান';
	@override String get noResults => 'কোনো ফলাফল পাওয়া যায়নি';
	@override String get add => 'যোগ করুন';
	@override String get more => 'আরও';
	@override String get options => 'বিকল্প';
	@override String get moreOptions => 'আরও বিকল্প';
	@override String get manage => 'পরিচালনা';
	@override String get switchAction => 'বদলান';
	@override String get loadMore => 'আরও লোড করুন';
	@override String get resume => 'আবার শুরু করুন';
	@override String get setup => 'সেটআপ';
	@override String get deleteAll => 'সব মুছুন';
	@override String get copyUrl => 'URL কপি করুন';
	@override String get recheck => 'আবার পরীক্ষা করুন';
	@override String get clearAllLower => 'সব মুছুন';
	@override String get resetAll => 'সব রিসেট করুন';
	@override String get download => 'ডাউনলোড';
	@override String get audio => 'অডিও';
	@override String get details => 'বিস্তারিত';
	@override String get comments => 'মন্তব্য';
	@override String get screenshot => 'স্ক্রিনশট';
	@override String get logOut => 'লগ আউট';
	@override String get privacyPolicy => 'গোপনীয়তা নীতি';
	@override String get acceptContinue => 'স্বীকার করুন এবং চালিয়ে যান';
	@override String get notNow => 'এখন না';
	@override String get whyWeNeedThis => 'এর কারণ কী?';
}

// Path: home
class _Translations$home$bn extends Translations$home$en {
	_Translations$home$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get continueWatching => 'দেখা চালিয়ে যান';
	@override String get continueReading => 'পড়া চালিয়ে যান';
	@override String get trendingAnime => 'জনপ্রিয় অ্যানিমে';
	@override String get trendingManga => 'জনপ্রিয় মাঙ্গা';
	@override String get topRatedAnime => 'শীর্ষ রেটেড অ্যানিমে';
	@override String get topRatedManga => 'শীর্ষ রেটেড মাঙ্গা';
	@override String get popularAnime => 'জনপ্রিয় অ্যানিমে';
	@override String get popularManga => 'জনপ্রিয় মাঙ্গা';
	@override String get airingToday => 'আজ প্রচারিত হচ্ছে';
	@override String get recentlyUpdated => 'সম্প্রতি আপডেট করা হয়েছে';
	@override String get recentEpisodes => 'সাম্প্রতিক পর্ব';
	@override String get recentChapters => 'সাম্প্রতিক অধ্যায়';
	@override String get viewAll => 'সব দেখুন';
	@override String get goodMorning => 'সুপ্রভাত';
	@override String get goodAfternoon => 'শুভ অপরাহ্ন';
	@override String get goodEvening => 'শুভ সন্ধ্যা';
	@override String get noActiveSections => 'কোনো সক্রিয় বিভাগ বা উৎস নেই';
	@override String get settingsTitle => 'হোম বিভাগ';
	@override String get sourceModeActive => 'সোর্স ডিসকভারি মোড সক্রিয়';
	@override String get sourceModeBannerDesc => 'কন্টেন্ট এক্সটেনশন শুধুমাত্র একটি ট্রেন্ডিং ফিড সমর্থন করে। কাস্টম বিভাগ আনলক করতে ট্র্যাকার ডিসকভারি মোডে স্যুইচ করুন।';
	@override String continueProgressSubtitle({required String mediaType}) => '${mediaType} • অগ্রগতি চালিয়ে যান';
	@override String get autoSource => 'অটো সোর্স';
	@override String get addSection => 'বিভাগ যোগ করুন';
	@override String get editSection => 'বিভাগ সম্পাদনা করুন';
	@override String get sectionOptions => 'বিভাগের বিকল্প';
	@override String get sectionType => 'বিভাগের ধরন';
	@override String get discoveryFeed => 'ডিসকভারি ফিড';
	@override String get continueProgress => 'অগ্রগতি চালিয়ে যান';
	@override String get libraryList => 'লাইব্রেরি তালিকা';
	@override String get allAdded => ' (সব যোগ করা হয়েছে)';
	@override String get alreadyAdded => ' (ইতিমধ্যে যোগ করা হয়েছে)';
	@override String get mediaType => 'মিডিয়ার ধরন';
	@override String get category => 'বিভাগ';
	@override String get categoriesLockedHelper => 'সোর্স ডিসকভারি মোডে বিভাগগুলো ট্রেন্ডিং-এ লক করা আছে।';
	@override String get listToDisplay => 'প্রদর্শনের জন্য তালিকা';
	@override String get dataSource => 'ডেটা সোর্স';
	@override String get autoDefault => 'স্বয়ংক্রিয় (ডিফল্ট)';
	@override String get sectionTitle => 'বিভাগের শিরোনাম';
	@override String myStatusPrefix({required String status}) => 'আমার ${status}';
}

// Path: discovery
class _Translations$discovery$bn extends Translations$discovery$en {
	_Translations$discovery$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get searchHint => 'অ্যানিমে, মাঙ্গা, চরিত্র অনুসন্ধান করুন...';
	@override String get noResults => 'কোনো ফলাফল পাওয়া যায়নি';
	@override String get genres => 'ধরণ';
	@override String get seasons => 'মৌসুম';
	@override String get year => 'বছর';
	@override String get format => 'ফরম্যাট';
	@override String get status => 'অবস্থা';
	@override String get noSupportedMediaTypes => 'কোনো সমর্থিত মিডিয়া ধরন নেই';
	@override String get enableCompatibleMedia => 'একটি সামঞ্জস্যপূর্ণ মিডিয়া ধরন চালু করুন বা ডিসকভারি প্রোভাইডার বদলান।';
	@override String get failedLoadSearch => 'অনুসন্ধানের ফলাফল লোড করা যায়নি';
	@override String get changeMediaType => 'মিডিয়া ধরন বদলান';
	@override String get chooseMediaType => 'মিডিয়া ধরন নির্বাচন করুন';
	@override String get failedLoadResults => 'ফলাফল লোড করা যায়নি';
	@override String get tryDifferentSearch => 'অন্য অনুসন্ধান শব্দ চেষ্টা করুন বা সক্রিয় ফিল্টার মুছুন।';
	@override String get applyFilters => 'ফিল্টার প্রয়োগ করুন';
	@override String get switchSource => 'সোর্স বদলান';
	@override String get categories => 'বিভাগসমূহ';
}

// Path: details
class _Translations$details$bn extends Translations$details$en {
	_Translations$details$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get episodes => 'পর্বসমূহ';
	@override String get chapters => 'অধ্যায়সমূহ';
	@override String get synopsis => 'সারাংশ';
	@override String get genres => 'ধরণসমূহ';
	@override String get status => 'অবস্থা';
	@override String get airingDate => 'সম্প্রচারের তারিখ';
	@override String get score => 'স্কোর';
	@override String get rank => 'র‍্যাংক';
	@override String get studios => 'স্টুডিও';
	@override String get author => 'লেখক';
	@override String get watchNow => 'এখনই দেখুন';
	@override String get readNow => 'এখনই পড়ুন';
	@override String get addToLibrary => 'লাইব্রেরিতে যোগ করুন';
	@override String get inLibrary => 'লাইব্রেরিতে সংরক্ষিত';
	@override String get shareMedia => 'মিডিয়া শেয়ার করুন';
	@override String get characters => 'চরিত্রসমূহ';
	@override String get staff => 'কর্মী';
	@override String get trailers => 'ট্রেলার';
	@override String get relations => 'সম্পর্কিত মিডিয়া';
	@override String get recommendations => 'সুপারিশসমূহ';
	@override String get noEpisodesFound => 'এই উৎসে কোনো পর্ব পাওয়া যায়নি';
	@override String get noChaptersFound => 'এই উৎসে কোনো অধ্যায় পাওয়া যায়নি';
	@override String get about => 'পরিচিতি';
	@override String get discussion => 'আলোচনা';
	@override String get information => 'তথ্য';
	@override String get studio => 'স্টুডিও';
	@override String get duration => 'সময়কাল';
	@override String minutes({required int count}) => '${count} মিনিট';
	@override String get volumes => 'ভলিউম';
	@override String get favorites => 'প্রিয়';
	@override String get popularity => 'জনপ্রিয়তা';
	@override String get alternativeTitles => 'বিকল্প শিরোনাম';
	@override String get tags => 'ট্যাগ';
	@override String get externalLinks => 'বহিরাগত লিঙ্ক';
	@override String get addTracker => 'ট্র্যাকার যোগ করুন';
	@override String get manageTrackers => 'ট্র্যাকার পরিচালনা করুন';
	@override String get syncError => 'সিঙ্ক ত্রুটি';
	@override String get manualMatch => 'ম্যানুয়াল ম্যাচ';
	@override String get retrySearch => 'পুনরায় সন্ধান করুন';
	@override String get english => 'ইংরেজি';
	@override String get romaji => 'রোমাজি';
	@override String get native => 'মূল ভাষা';
	@override String get synonyms => 'প্রতিশব্দ';
	@override String get notReleased => 'এখনও প্রকাশিত হয়নি';
}

// Path: player
class _Translations$player$bn extends Translations$player$en {
	_Translations$player$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get quality => 'গুণমান';
	@override String get server => 'সার্ভার';
	@override String get speed => 'গতি';
	@override String get audioTrack => 'অডিও ট্র্যাক';
	@override String get subtitleTrack => 'সাবটাইটেল';
	@override String get autoPlay => 'স্বয়ংক্রিয় প্লে';
	@override String get autoSkipIntro => 'ইন্ট্রো এড়িয়ে যান';
	@override String get autoSkipOutro => 'আউট্রো এড়িয়ে যান';
	@override String get nextEpisode => 'পরবর্তী পর্ব';
	@override String get previousEpisode => 'পূর্ববর্তী পর্ব';
	@override String get lockControls => 'লক করুন';
	@override String get unlockControls => 'আনলক করুন';
	@override String get aspectRatio => 'অনুপাত';
	@override String get fitToScreen => 'স্ক্রিনে মানানসই';
	@override String get playbackError => 'প্লেব্যাক ত্রুটি';
	@override String get sourceUnavailable => 'উৎস অনুপলব্ধ, অনুগ্রহ করে অন্য সার্ভার চেষ্টা করুন';
	@override String get buffering => 'বাফার হচ্ছে...';
	@override String get subtitleTranslation => 'সাবটাইটেল অনুবাদ';
	@override String get subtitleTargetLanguage => 'অনুবাদ ভাষা';
	@override String get videoEngineSection => 'ভিডিও ইঞ্জিন ও পছন্দসমূহ';
	@override String get mediaKitTitle => 'Media Kit (MPV)';
	@override String get mediaKitSubtitle => 'উন্নত সাবটাইটেল ও শেডার সমর্থনসহ স্বতন্ত্র প্লেয়ার ইঞ্জিন';
	@override String get betterPlayerTitle => 'Better Player (ExoPlayer)';
	@override String get betterPlayerSubtitle => 'অফিশিয়াল Android নেটিভ ভিডিও রেন্ডারিং ইঞ্জিন';
	@override String get playbackDefaultsSection => 'প্লেব্যাক ডিফল্ট';
	@override String get defaultServerType => 'ডিফল্ট সার্ভার ধরন (Sub / Dub)';
	@override String get serverAny => 'যেকোনো';
	@override String get defaultVideoQuality => 'ডিফল্ট ভিডিও কোয়ালিটি';
	@override String get customOption => 'কাস্টম...';
	@override String get customVideoQualityTitle => 'কাস্টম ভিডিও কোয়ালিটি';
	@override String get customVideoQualityHint => 'যেমন 4K, 2160p, 1440p, 1080p';
	@override String get defaultAudioLang => 'ডিফল্ট অডিও ভাষা';
	@override String get customAudioLangTitle => 'কাস্টম অডিও ভাষা';
	@override String get customAudioLangHint => 'যেমন jpn, eng, spa, de';
	@override String get defaultSubtitleLang => 'ডিফল্ট সাবটাইটেল ভাষা';
	@override String get customSubtitleLangTitle => 'কাস্টম সাবটাইটেল ভাষা';
	@override String get customSubtitleLangHint => 'যেমন eng, spa, ger, ja';
	@override String get autoNextQuickSkipSection => 'অটো-নেক্সট ও কুইক স্কিপ';
	@override String get autoSwitchNextEpisode => 'স্বয়ংক্রিয়ভাবে পরবর্তী এপিসোডে যান';
	@override String get autoSwitchNextEpisodeSubtitle => 'কাউন্টডাউন শেষ হলে বা ভিডিও শেষ হলে স্বয়ংক্রিয়ভাবে পরবর্তী এপিসোড লোড করুন';
	@override String get nextEpisodePromptThreshold => 'পরবর্তী এপিসোড প্রম্পট সময়সীমা';
	@override String secondsBeforeEnd({required String seconds}) => 'শেষের ${seconds} সেকেন্ড আগে';
	@override String get showQuickSkip => 'কুইক স্কিপ বাটন দেখান';
	@override String get showQuickSkipSubtitle => 'প্লেব্যাকের সময় কুইক সিক বাটন (+Xs) দেখান';
	@override String get quickSkipDuration => 'কুইক স্কিপের সময়কাল';
	@override String get subtitlesGesturesSection => 'সাবটাইটেল ও জেসচার';
	@override String get subtitlePreferences => 'সাবটাইটেল পছন্দসমূহ';
	@override String get subtitlePreferencesSubtitle => 'সাবটাইটেলের চেহারা ও রেন্ডারিং ইঞ্জিন কাস্টমাইজ করুন';
	@override String get subtitleTranslationSubtitle => 'AI অনুবাদ প্রদানকারী, API কী এবং অটো-অনুবাদ কনফিগার করুন';
	@override String get gestureArea => 'জেসচার এলাকা';
	@override String get gestureAreaSubtitle => 'ভলিউম ও উজ্জ্বলতার জন্য সক্রিয় জোন কাস্টমাইজ করুন';
	@override String get enableGestures => 'জেসচার সক্রিয় করুন';
	@override String get enableGesturesSubtitle => 'সিক করতে, ভলিউম এবং উজ্জ্বলতা পরিবর্তন করতে সোয়াইপ করার অনুমতি দিন';
	@override String get swapVolumeBrightness => 'ভলিউম ও উজ্জ্বলতা অদলবদল করুন';
	@override String get swapVolumeBrightnessSubtitle => 'বামে ভলিউম এবং ডানে উজ্জ্বলতা রাখুন';
	@override String get pipTitle => 'পিকচার-ইন-পিকচার';
	@override String get pipBehavior => 'পিকচার-ইন-পিকচার আচরণ';
	@override String get pauseOnInactive => 'নোটিফিকেশন বা কন্ট্রোল প্যানেল খুললে বিরতি';
	@override String get pauseOnInactiveSubtitle => 'নোটিফিকেশন বা কন্ট্রোল প্যানেল নামালে স্বয়ংক্রিয়ভাবে প্লেব্যাক বিরতি';
	@override String get playback => 'প্লেব্যাক';
	@override String get selectQuality => 'কোয়ালিটি নির্বাচন করুন';
	@override String get playbackSpeed => 'প্লেব্যাকের গতি';
	@override String get videoQuality => 'ভিডিও কোয়ালিটি';
	@override String get playerSettings => 'প্লেয়ার সেটিংস';
	@override String get keyboardShortcuts => 'কীবোর্ড শর্টকাট';
	@override String get noServers => 'কোনো সার্ভার উপলব্ধ নেই';
}

// Path: reader
class _Translations$reader$bn extends Translations$reader$en {
	_Translations$reader$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get mode => 'পড়ার মোড';
	@override String get modeWebtoon => 'ওয়েবটুন (উল্লম্ব)';
	@override String get modePaged => 'পৃষ্ঠাভিত্তিক';
	@override String get modeContinuous => 'ধারাবাহিক';
	@override String get readingDirection => 'পড়ার দিক';
	@override String get leftToRight => 'বাম থেকে ডানে';
	@override String get rightToLeft => 'ডান থেকে বামে (মাঙ্গা)';
	@override String get vertical => 'উল্লম্ব';
	@override String get backgroundColor => 'পটভূমির রঙ';
	@override String get fitWidth => 'প্রস্থে মানানসই';
	@override String get fitHeight => 'উচ্চতায় মানানসই';
	@override String get zoom => 'জুম';
	@override String pageNumber({required int total, required int current}) => '${total} এর মধ্যে ${current} পৃষ্ঠা';
	@override String get previousChapter => 'পূর্ববর্তী অধ্যায়';
	@override String get nextChapter => 'পরবর্তী অধ্যায়';
	@override String get previousPage => 'পূর্ববর্তী পৃষ্ঠা';
	@override String get nextPage => 'পরবর্তী পৃষ্ঠা';
	@override String get chaptersList => 'অধ্যায়ের তালিকা';
	@override String get settings => 'রিডার সেটিংস';
	@override String get bgBlack => 'কালো';
	@override String get bgDarkGrey => 'গাঢ় ধূসর';
	@override String get bgWhite => 'সাদা';
	@override String get pageTransition => 'পৃষ্ঠা রূপান্তর';
	@override String get controlsBehavior => 'নিয়ন্ত্রণ ও আচরণ';
	@override String get miniStatusPill => 'মিনি স্ট্যাটাস পিল';
	@override String get miniStatusPillSubtitle => 'নিয়ন্ত্রণ লুকানো থাকলে পৃষ্ঠা নম্বর ও অগ্রগতি দেখান';
	@override String get tapToTurnPages => 'পৃষ্ঠা উল্টাতে ট্যাপ করুন';
	@override String get tapToTurnPagesSubtitle => 'পৃষ্ঠা উল্টাতে স্ক্রিনের প্রান্তে ট্যাপ করুন, নিয়ন্ত্রণ দেখতে কেন্দ্রে ট্যাপ করুন';
	@override String get keepScreenAwake => 'স্ক্রিন চালু রাখুন';
	@override String get keepScreenAwakeSubtitle => 'পড়ার সময় ডিসপ্লে বন্ধ হওয়া রোধ করুন';
	@override String get failedLoadChapters => 'অধ্যায় লোড করা যায়নি';
	@override String get failedLoadPages => 'পৃষ্ঠা লোড করা যায়নি';
	@override String get emptyChapter => 'খালি অধ্যায়';
	@override String get noReadableText => 'পড়ার মতো কোনো লেখা পাওয়া যায়নি।';
	@override String get autoScroll => 'স্বয়ংক্রিয় স্ক্রল';
	@override String get stopAutoScroll => 'স্বয়ংক্রিয় স্ক্রল বন্ধ করুন';
}

// Path: library
class _Translations$library$bn extends Translations$library$en {
	_Translations$library$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get animeTab => 'অ্যানিমে';
	@override String get mangaTab => 'মাঙ্গা';
	@override String get empty => 'আপনার লাইব্রেরি খালি';
	@override String get emptyDescription => 'আপনার প্রিয় অ্যানিমে এবং মাঙ্গা এখানে সংরক্ষণ করুন';
	@override String get fromLibrary => 'লাইব্রেরি থেকে';
	@override String get cloud => 'ক্লাউড লাইব্রেরি';
	@override String get local => 'লোকাল লাইব্রেরি';
	@override String get emptyList => 'খালি তালিকা';
	@override String get failedLoad => 'লাইব্রেরি লোড করা যায়নি';
}

// Path: tracking
class _Translations$tracking$bn extends Translations$tracking$en {
	_Translations$tracking$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get title => 'ট্র্যাকিং';
	@override String connectedAs({required String username}) => '${username} হিসেবে সংযুক্ত';
	@override String get notConnected => 'সংযুক্ত নয়';
	@override String get connectAnilist => 'AniList সংযুক্ত করুন';
	@override String get connectMal => 'MyAnimeList সংযুক্ত করুন';
	@override String get statusWatching => 'দেখছি';
	@override String get statusReading => 'পড়ছি';
	@override String get statusCompleted => 'সম্পন্ন';
	@override String get statusPlanToWatch => 'দেখার পরিকল্পনা';
	@override String get statusPlanToRead => 'পড়ার পরিকল্পনা';
	@override String get statusOnHold => 'স্থগিত';
	@override String get statusDropped => 'বাতিল';
	@override String get updateProgress => 'অগ্রগতি আপডেট করুন';
	@override String get score => 'স্কোর';
	@override String get syncTitle => 'ট্র্যাকিং ও সিঙ্ক';
	@override String credentialsTitle({required String tracker}) => '${tracker} ক্রেডেনশিয়াল';
	@override String get credentialsBody => 'আপনার নিজস্ব API Client ID এবং Secret দিন। এটি ডিফল্ট ক্রেডেনশিয়াল ওভাররাইড করবে।\nডিফল্ট ব্যবহার করতে খালি রাখুন বা রিসেট ক্লিক করুন।';
	@override String activeRedirectUri({required String mode}) => 'সক্রিয় রিডাইরেক্ট URI (${mode} মোড):';
	@override String get clientId => 'Client ID';
	@override String get clientSecret => 'Client Secret';
	@override String get leaveEmptyDefault => 'ডিফল্টের জন্য খালি রাখুন';
	@override String credentialsResetSnack({required String tracker}) => '${tracker} ক্রেডেনশিয়াল ডিফল্টে রিসেট হয়েছে';
	@override String get oAuthMethod => 'OAuth প্রমাণীকরণ পদ্ধতি';
	@override String get authAuto => 'অটো';
	@override String get authBrowser => 'ব্রাউজার';
	@override String get authWebview => 'WebView';
	@override String get syncThreshold => 'সিঙ্ক থ্রেশহোল্ড';
	@override String syncThresholdSubtitle({required String percent}) => '${percent}% চলার পর এপিসোড দেখা হয়েছে হিসেবে চিহ্নিত করুন';
	@override String get automationSection => 'অটোমেশন';
	@override String get autoLink => 'অটো-লিংক ট্র্যাকার';
	@override String get autoLinkSubtitle => 'ম্যাচিং ID পাওয়া গেলে সক্রিয় ট্র্যাকারের সাথে স্বয়ংক্রিয়ভাবে ম্যাপিং তৈরি করুন';
	@override String get autoLinkSheetHeading => 'স্বয়ংক্রিয়ভাবে ট্র্যাকার এন্ট্রি সংযুক্ত করুন';
	@override String get autoLinkSheetBody => 'সাধারণত আপনাকে ম্যানুয়ালি অ্যানিমে এবং মাঙ্গা ট্র্যাকারের সাথে লিঙ্ক করতে হয়। অটো-লিংক চালু থাকলে ShonenX স্বয়ংক্রিয়ভাবে ম্যাপিং তৈরি করে।';
	@override String get autoLinkSheetHighlight => 'কোনো মিডিয়া ইতিমধ্যে ক্লাউড ট্র্যাকার লাইব্রেরিতে থাকলে, তার অবস্থা ও অগ্রগতি সাথে সাথে দেখা যাবে এবং স্বয়ংক্রিয়ভাবে সিঙ্ক হবে।';
	@override String get bestResultsPrefix => 'সেরা ফলাফলের জন্য: ';
	@override String get bestResultsBody => 'আপনার ডিসকভারি সোর্স এবং প্রাইমারি ট্র্যাকার উভয়ের জন্য একই পরিষেবা ব্যবহার করুন (যেমন AniList + AniList)।';
	@override String get autoLinkFooter => 'নিষ্ক্রিয় থাকলে, ট্র্যাকার ম্যাপিং স্বয়ংক্রিয়ভাবে তৈরি হবে না এবং আনলিঙ্কড মিডিয়া সিঙ্ক হবে না।';
	@override String get trackersSection => 'ট্র্যাকারসমূহ';
	@override String get guest => 'অতিথি';
	@override String get primaryBadge => ' (প্রাথমিক)';
	@override String get loggingIn => 'লগ ইন হচ্ছে...';
	@override String loggedInAs({required String username}) => '${username} হিসেবে লগ ইন করা হয়েছে';
	@override String get missingApiCreds => 'API ক্রেডেনশিয়াল অনুপস্থিত';
	@override String get notLoggedIn => 'লগ ইন করা নেই';
	@override String get customApiCredsTooltip => 'কাস্টম API ক্রেডেনশিয়াল';
	@override String get addCredentials => 'ক্রেডেনশিয়াল যোগ করুন';
	@override String get login => 'লগইন';
	@override String get manageTrackers => 'ট্র্যাকার পরিচালনা করুন';
	@override String get refreshProfile => 'প্রোফাইল রিফ্রেশ করুন';
	@override String get saveChanges => 'পরিবর্তন সংরক্ষণ করুন';
	@override String get about => 'সম্পর্কে';
}

// Path: downloads
class _Translations$downloads$bn extends Translations$downloads$en {
	_Translations$downloads$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get title => 'ডাউনলোডসমূহ';
	@override String get active => 'সক্রিয়';
	@override String get completed => 'সম্পন্ন';
	@override String get pauseAll => 'সব বিরতি দিন';
	@override String get resumeAll => 'সব চালু করুন';
	@override String get cancelAll => 'সব বাতিল করুন';
	@override String get noDownloads => 'এখনও কোনো ডাউনলোড নেই';
	@override String get deleteConfirm => 'আপনি কি নিশ্চিতভাবে এই ডাউনলোডটি মুছে ফেলতে চান?';
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('bn'))(count,
		zero: 'কোনো ডাউনলোড নেই',
		one: '১টি ডাউনলোড',
		other: '${count}টি ডাউনলোড',
	);
	@override String get queue => 'সারি';
	@override String get offlineFiles => 'অফলাইন ফাইল';
	@override String get queueEmpty => 'সারি খালি';
	@override String get queueEmptySubtitle => 'সক্রিয় ডাউনলোডগুলো এখানে প্রদর্শিত হবে';
	@override String get clearCompleted => 'সম্পন্নগুলো মুছুন';
	@override String get failedLoadQueue => 'ডাউনলোড সারি লোড করা যায়নি';
	@override String get noFiles => 'কোনো ডাউনলোড করা ফাইল নেই';
	@override String get noMatchingFiles => 'মিলে যাওয়া কোনো ডাউনলোড নেই';
	@override String get deleteFolder => 'ফোল্ডার মুছুন';
	@override String get emptyFolder => 'ফোল্ডার খালি';
	@override String get batchDownload => 'ব্যাচ ডাউনলোড';
	@override String get downloadChapter => 'অধ্যায় ডাউনলোড করুন';
	@override String get downloadStarted => 'ডাউনলোড শুরু হয়েছে';
	@override String get deleteDownload => 'ডাউনলোড মুছুন';
	@override String get downloadedFilesSubtitle => 'ডাউনলোড করা পর্ব ও অধ্যায় এখানে দেখা যাবে।';
	@override String get couldNotLoadFiles => 'ডাউনলোড করা ফাইল লোড করা যায়নি';
}

// Path: settings
class _Translations$settings$bn extends Translations$settings$en {
	_Translations$settings$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get title => 'সেটিংস';
	@override String get general => 'সাধারণ';
	@override String get appearance => 'উপস্থিতি';
	@override String get appearanceSubtitle => 'থিম, খাঁটি কালো, অ্যাকসেন্ট রঙ';
	@override String get player => 'প্লেয়ার';
	@override String get playerSubtitle => 'ইঙ্গিত, ডিফল্ট মান, স্কিপ';
	@override String get reader => 'রিডার';
	@override String get readerSubtitle => 'পড়ার মোড, পটভূমি, স্কেল';
	@override String get extensions => 'এক্সটেনশন';
	@override String get extensionsSubtitle => 'বাহ্যিক রানটাইম ইঞ্জিন এবং উৎস';
	@override String get addons => 'অ্যাড-অনসমূহ';
	@override String get addonsSubtitle => 'টরেন্ট ইঞ্জিন ও স্ট্রিমিং সহায়ক';
	@override String get downloads => 'ডাউনলোড';
	@override String get downloadsSubtitle => 'ডাউনলোড অবস্থান, ফাইলের নামকরণ';
	@override String get content => 'বিষয়বস্তু';
	@override String get contentSubtitle => 'বিষয়বস্তু ফিল্টার, ১৮+ টগল';
	@override String get security => 'নিরাপত্তা ও গোপনীয়তা';
	@override String get securitySubtitle => 'পিন লক, বায়োমেট্রিক, সুরক্ষা';
	@override String get tracking => 'ট্র্যাকিং';
	@override String get trackingSubtitle => 'AniList, MyAnimeList সংযোগ';
	@override String get backup => 'ব্যাকআপ ও পুনরুদ্ধার';
	@override String get backupSubtitle => 'আপনার তথ্য রপ্তানি বা আমদানি করুন';
	@override String get ui => 'ইউজার ইন্টারফেস';
	@override String get uiSubtitle => 'ইউআই স্টাইল, লেআউট';
	@override String get home => 'হোম স্ক্রিন';
	@override String get homeSubtitle => 'হোম স্ক্রিন সেটিংস';
	@override String get notifications => 'বিজ্ঞপ্তি';
	@override String get notificationsSubtitle => 'সাবস্ক্রিপশন এবং অনুস্মারক পরিচালনা';
	@override String get cache => 'ক্যাশ ম্যানেজার';
	@override String get cacheSubtitle => 'ক্যাশ ও থাম্বনেইল মুছুন';
	@override String get updates => 'আপডেটসমূহ';
	@override String get updatesSubtitle => 'আপডেট চেক করুন';
	@override String get about => 'সম্পর্কে';
	@override String get aboutSubtitle => 'সংস্করণ, বিকাশকারী ও লিঙ্ক';
	@override String get discordRpc => 'Discord RPC';
	@override String get discordRpcSubtitle => 'ডিসকর্ড স্ট্যাটাস শেয়ার করুন';
	@override String get troubleshoot => 'সমস্যা সমাধান ও মেরামত';
	@override String get troubleshootSubtitle => 'অনুপস্থিত পর্ব মেরামত করুন';
	@override String get debug => 'ডিবাগ';
	@override String get debugSubtitle => 'বিজ্ঞপ্তি এবং উপাদান পরীক্ষা করুন';
	@override String get logs => 'লগসমূহ';
	@override String get logsSubtitle => 'অ্যাপ লগ দেখুন ও কপি করুন';
	@override String get permissions => 'অনুমতিসমূহ';
	@override String get permissionsSubtitle => 'অ্যাপের অনুমতি পরিচালনা করুন';
	@override String get support => 'সমর্থন';
	@override String get dataSync => 'তথ্য ও সিঙ্ক';
	@override String get misc => 'বিবিধ';
	@override String get integrations => 'একত্রীকরণ';
	@override String get advanced => 'উন্নত সেটিংস';
	@override String get language => 'ভাষা';
	@override String get languageSubtitle => 'অ্যাপ্লিকেশনের ভাষা পরিবর্তন করুন (বাংলা)';
	@override String get systemDefault => 'সিস্টেম ডিফল্ট';
	@override String get themeMode => 'থিম মোড';
	@override String get themeSystem => 'সিস্টেম';
	@override String get themeLight => 'হালকা';
	@override String get themeDark => 'গাঢ়';
	@override String get amoled => 'অ্যামোলেড (খাঁটি কালো)';
	@override String get dynamicColor => 'ডাইনামিক রঙ';
	@override String get accentColor => 'অ্যাকসেন্ট রঙ';
	@override String get uiScaling => 'ইউআই স্কেলিং';
	@override String get roundness => 'কোণার বক্রতা';
	@override String get adultContent => '১৮+ প্রাপ্তবয়স্ক বিষয়বস্তু';
	@override String get titleLanguage => 'পছন্দের শিরোনাম ভাষা';
	@override String get clearCache => 'ক্যাশ মুছুন';
	@override String get cacheCleared => 'ক্যাশ সফলভাবে মুছে ফেলা হয়েছে';
	@override String get checkUpdates => 'আপডেট চেক করুন';
	@override String version({required String version}) => 'সংস্করণ ${version}';
	@override String get themes => 'থিম';
	@override String get effects => 'প্রভাব';
	@override String get wallpaper => 'ওয়ালপেপার';
	@override String get resetDefaults => 'ডিফল্টে রিসেট করুন';
	@override String get themeResetSuccess => 'থিম সেটিংস ডিফল্টে রিসেট করা হয়েছে';
	@override String get mode => 'মোড';
	@override String get display => 'প্রদর্শন';
	@override String get storage => 'স্টোরেজ';
	@override String get location => 'ডাউনলোড অবস্থান';
	@override String get filters => 'ফিল্টার';
	@override String get safe => 'নিরাপদ';
	@override String get mixed => 'মিশ্র';
	@override String get adultOnly => 'কেবল ১৮+';
	@override String get links => 'লিঙ্ক';
	@override String get reportIssue => 'সমস্যার প্রতিবেদন দিন';
	@override String get developer => 'বিকাশকারী';
	@override String get contributors => 'অবদানকারী';
	@override String get maxCacheSize => 'সর্বোচ্চ ক্যাশে আকার';
	@override String get clearEntireCache => 'সম্পূর্ণ ক্যাশে মুছুন';
	@override String get supportDevelopment => 'উন্নয়নে সহায়তা';
	@override String get supportDevelopmentSubtitle => 'প্রকল্পটিকে জীবিত ও বিজ্ঞাপনমুক্ত রাখতে আমাকে একটি কফি কিনুন!';
	@override String get info => 'তথ্য';
	@override String get customize => 'কাস্টমাইজ';
	@override String get advancedSettings => 'সেটিংস';
	@override String get colorSource => 'রঙের উৎস';
	@override String get colorSourceDynamicNote => 'রঙের স্কিম ডাইনামিক রঙ দ্বারা পরিচালিত হয়।';
	@override String get colorTweaks => 'রঙের সমন্বয়';
	@override String get dynamicColorSubtitle => 'ওয়ালপেপারের রঙ ব্যবহার করে';
	@override String get amoledSubtitle => 'OLED স্ক্রিনে ব্যাটারি বাঁচায়';
	@override String get amoledDisabledWithWallpaper => 'ব্যাকগ্রাউন্ড ইমেজ সেট থাকলে নিষ্ক্রিয়';
	@override String get themeVariantTitle => 'রঙের মিশ্রণ';
	@override String get themeVariantSubtitle => 'সিস্টেমের রঙ কীভাবে প্যালেটে মেশানো হয়';
	@override String get themeStyle => 'রঙের মিশ্রণের শৈলী';
	@override String get swapColors => 'রঙ বিনিময়';
	@override String get swapColorsSubtitle => 'প্রাথমিক ও মাধ্যমিক রঙ বিনিময় করুন';
	@override String get presets => 'প্রিসেট';
	@override String get themePresetsTitle => 'থিম প্রিসেট ও গ্যালারি';
	@override String get themePresetsSubtitle => 'থিম অন্বেষণ করুন এবং JSON প্রিসেট আমদানি/রপ্তানি করুন';
	@override String get exclusiveThemes => 'এক্সক্লুসিভ থিম';
	@override String get standardSchemes => 'স্ট্যান্ডার্ড রঙের স্কিম';
	@override String get exclusiveSchemes => 'এক্সক্লুসিভ রঙের স্কিম';
	@override String get topGeneratedSchemes => 'শীর্ষ উত্পন্ন স্কিম';
	@override String get followSystemLanguage => 'ডিভাইসের সিস্টেম ভাষা অনুসরণ করুন';
	@override String translationCoverage({required Object percent, required Object translated, required Object total}) => '${percent}% অনূদিত · ${translated}/${total}';
	@override String get translationCoverageNote => 'নিবন্ধিত ইন্টারফেস লেখার অনুবাদ। অনুপস্থিত অনুবাদ ইংরেজিতে দেখানো হয়। কিছু স্ক্রিনে এখনও অনূদিত না হওয়া লেখা থাকতে পারে।';
	@override String get immersiveMode => 'ইমারসিভ মোড';
	@override String get shellCustomizer => 'শেল কাস্টমাইজার';
	@override String get style => 'স্টাইল';
	@override String get layout => 'লেআউট';
	@override String get lineHeight => 'লাইন উচ্চতা';
}

// Path: tv
class _Translations$tv$bn extends Translations$tv$en {
	_Translations$tv$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get title => 'ShonenX টিভি';
	@override String get home => 'হোম';
	@override String get discover => 'অন্বেষণ';
	@override String get library => 'লাইব্রেরি';
	@override String get settings => 'সেটিংস';
}

// Path: episodes
class _Translations$episodes$bn extends Translations$episodes$en {
	_Translations$episodes$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('bn'))(count,
		zero: 'কোনো পর্ব নেই',
		one: '১টি পর্ব',
		other: '${count}টি পর্ব',
	);
}

// Path: chapters
class _Translations$chapters$bn extends Translations$chapters$en {
	_Translations$chapters$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('bn'))(count,
		zero: 'কোনো অধ্যায় নেই',
		one: '১টি অধ্যায়',
		other: '${count}টি অধ্যায়',
	);
}

// Path: results
class _Translations$results$bn extends Translations$results$en {
	_Translations$results$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('bn'))(count,
		zero: 'কোনো ফলাফল পাওয়া যায়নি',
		one: '১টি ফলাফল',
		other: '${count}টি ফলাফল',
	);
}

// Path: notifications
class _Translations$notifications$bn extends Translations$notifications$en {
	_Translations$notifications$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('bn'))(count,
		zero: 'কোনো বিজ্ঞপ্তি নেই',
		one: '১টি বিজ্ঞপ্তি',
		other: '${count}টি বিজ্ঞপ্তি',
	);
	@override String get manageTitle => 'অ্যানিমে নোটিফিকেশন পরিচালনা';
	@override String get emptyTitle => 'এখনো কোনো সাবস্ক্রিপশন নেই';
	@override String get emptySubtitle => 'আপনি অ্যানিমে বিস্তারিত পৃষ্ঠা থেকে সরাসরি আসন্ন এপিসোডের নোটিফিকেশন চালু করতে পারেন।';
	@override String get upcoming => 'আসন্ন';
	@override String get allSubscriptions => 'সব সাবস্ক্রিপশন';
	@override String get followingSeason => 'পুরো সিজন অনুসরণ করা হচ্ছে';
	@override String get followingNextEp => 'পরবর্তী এপিসোড অনুসরণ করা হচ্ছে';
	@override String nextReminder({required String time}) => 'পরবর্তী রিমাইন্ডার: ${time}';
}

// Path: items
class _Translations$items$bn extends Translations$items$en {
	_Translations$items$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String selected({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('bn'))(count,
		one: '১টি আইটেম নির্বাচিত',
		other: '${count}টি আইটেম নির্বাচিত',
	);
}

// Path: history
class _Translations$history$bn extends Translations$history$en {
	_Translations$history$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get searchHint => 'ইতিহাস অনুসন্ধান করুন...';
	@override String get empty => 'কোনো ইতিহাস পাওয়া যায়নি';
	@override String get selectItems => 'আইটেম নির্বাচন করুন';
	@override String get selectAll => 'সব নির্বাচন করুন';
	@override String get deselectAll => 'নির্বাচন বাতিল করুন';
	@override String get pickUpWhereYouLeftOff => 'যেখান থেকে শেষ করেছিলেন সেখান থেকে শুরু করুন';
	@override String get selectItemsToDelete => 'মুছে ফেলার জন্য আইটেম নির্বাচন করুন';
	@override String get deleteSelected => 'নির্বাচিতগুলো মুছুন';
	@override String get cancelSelection => 'নির্বাচন বাতিল';
	@override String deletedCount({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('bn'))(count,
		one: 'ইতিহাস থেকে ১টি আইটেম মোছা হয়েছে',
		other: 'ইতিহাস থেকে ${count}টি আইটেম মোছা হয়েছে',
	);
	@override String get removed => 'ইতিহাস থেকে সরানো হয়েছে';
	@override String get openDetails => 'বিস্তারিত দেখুন (চালু না করে)';
	@override String get failedLoad => 'ইতিহাস লোড করা যায়নি';
	@override String get noMatchingItems => 'মিলে যাওয়া কোনো ইতিহাস নেই';
}

// Path: ui
class _Translations$ui$bn extends Translations$ui$en {
	_Translations$ui$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get settingsExperimental => 'পরীক্ষামূলক';
	@override String get settingsLayoutMotion => 'লেআউট ও গতি';
	@override String get settingsLayoutMotionSubtitle => 'সামগ্রিক আকার ও শিটের গতি — থিমের রঙ \'উপস্থিতি\'-তে আছে';
	@override String get settingsHomeScreen => 'হোম স্ক্রিন';
	@override String get settingsMediaCards => 'মিডিয়া কার্ড';
	@override String get settingsEpisodes => 'পর্বসমূহ';
	@override String get settingsNavigationBar => 'নেভিগেশন বার';
	@override String get settingsExperimentalTvTitle => 'পরীক্ষামূলক টিভি / নতুন ইন্টারফেস';
	@override String get settingsExperimentalTvSubtitle => 'D-pad, রিমোট ও কীবোর্ড নেভিগেশনের জন্য তৈরি একটি সিনেমাটিক, স্থানিক ইন্টারফেস';
	@override String get settingsSizingTitle => 'আকার ও কোণ';
	@override String get settingsSizingSubtitle => 'কোণের ব্যাসার্ধ, উইজেট স্কেল এবং টেক্সট স্কেল সামঞ্জস্য করুন';
	@override String get settingsSheetPhysicsTitle => 'শিট ফিজিক্স';
	@override String get settingsSheetPhysicsSubtitle => 'নিচের শিটের গতির ধর্ম সামঞ্জস্য করুন';
	@override String get settingsSheetPhysicsHammer => 'হাতুড়ি';
	@override String get settingsSheetPhysicsSlideUp => 'উপরে স্লাইড';
	@override String get settingsHeaderStyleTitle => 'হেডার স্টাইল';
	@override String get settingsHeaderStyleSubtitle => 'হোম হেডারের লেআউট বেছে নিন';
	@override String get settingsCardStyleTitle => 'কার্ড স্টাইল';
	@override String get settingsCardStyleSubtitle => 'হোম ও আবিষ্কারে মিডিয়া কার্ডের স্টাইল';
	@override String get settingsContinueWatchingTitle => 'দেখা চালিয়ে যান স্টাইল';
	@override String get settingsContinueWatchingSubtitle => 'দেখা চালিয়ে যান সারির কার্ডের স্টাইল';
	@override String get settingsContinueReadingTitle => 'পড়া চালিয়ে যান স্টাইল';
	@override String get settingsContinueReadingSubtitle => 'পড়া চালিয়ে যান সারির কার্ডের স্টাইল';
	@override String get settingsEpisodeViewTitle => 'পর্ব / অধ্যায় বিন্যাস';
	@override String get settingsEpisodeViewSubtitle => 'পর্ব তালিকার জন্য ডিফল্ট ভিউ মোড';
	@override String get settingsNavBarTitle => 'নেভিগেশন বার স্টাইল';
	@override String get settingsNavBarSubtitle => 'নিচের নেভিগেশন বারের স্টাইল';
}

// Path: about
class _Translations$about$bn extends Translations$about$en {
	_Translations$about$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get checkUpdatesSubtitle => 'আপডেট সেটিংস এবং প্রি-রিলিজ বিকল্প';
	@override String get githubSubtitle => 'সোর্স কোড এবং রিলিজ';
	@override String get discordSubtitle => 'কমিউনিটিতে যোগ দিন';
	@override String get reportIssueSubtitle => 'বাগ পেয়েছেন? আমাদের জানান';
	@override String get loadingContributors => 'অবদানকারীদের লোড করা হচ্ছে...';
	@override String get failedContributors => 'অবদানকারীদের লোড করতে ব্যর্থ';
	@override String contributionsCount({required String count}) => '${count}টি অবদান';
}

// Path: addons
class _Translations$addons$bn extends Translations$addons$en {
	_Translations$addons$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get updatesAvailable => 'অ্যাডঅনগুলোর জন্য আপডেট উপলব্ধ।';
	@override String get upToDate => 'সব অ্যাডঅন আপ টু ডেট আছে।';
	@override String checkFailed({required String error}) => 'আপডেট পরীক্ষা করতে ব্যর্থ: ${error}';
	@override String get downloadInProgress => 'ডাউনলোড চলছে...';
	@override String installFailed({required String name, required String error}) => '${name} ইনস্টল করতে ব্যর্থ: ${error}';
	@override String updateAvailableDialog({required String name}) => '${name}-এর জন্য একটি আপডেট উপলব্ধ।';
	@override String installedActiveDialog({required String name}) => '${name} ইনস্টল এবং সক্রিয় আছে।';
	@override String get actionUpdate => 'আপডেট';
	@override String get actionUninstall => 'আনইনস্টল';
	@override String get actionInstall => 'ইনস্টল';
	@override String get actionInstalled => 'ইনস্টল করা হয়েছে';
	@override String updateFailed({required String name, required String error}) => '${name} আপডেট করতে ব্যর্থ: ${error}';
	@override String uninstalled({required String name}) => '${name} আনইনস্টল করা হয়েছে';
	@override String uninstallFailed({required String name, required String error}) => '${name} আনইনস্টল করতে ব্যর্থ: ${error}';
	@override String get availableSection => 'উপলব্ধ অ্যাডঅনসমূহ';
	@override String get noneRegistered => 'কোনো অ্যাডঅন নিবন্ধিত নেই।';
	@override String get maintenanceSection => 'রক্ষণাবেক্ষণ';
	@override String get checkUpdatesSubtitle => 'ইনস্টল করা অ্যাডঅনগুলোর নতুন সংস্করণ খুঁজুন';
}

// Path: cache
class _Translations$cache$bn extends Translations$cache$en {
	_Translations$cache$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get storageUsage => 'স্টোরেজ ব্যবহার';
	@override String usedOutOf({required String total, required String used}) => '${total}-এর মধ্যে ${used} MB ব্যবহৃত';
	@override String get isarActive => 'Isar ডাটাবেজ স্টোরেজ সক্রিয়';
	@override String get sectionTitle => 'ক্যাশিং সেটিংস';
	@override String get enableHttp => 'HTTP ক্যাশিং সক্রিয় করুন';
	@override String get enableHttpSubtitle => 'পেজ দ্রুত লোড করতে এবং ডেটা বাঁচাতে নেটওয়ার্ক রেসপন্স ক্যাশ করুন।';
	@override String get bypassTitle => 'ক্যাশ বাইপাস করুন (ফোর্স রিফ্রেশ)';
	@override String get bypassSubtitle => 'ক্যাশ করা ফলাফল এড়িয়ে সরাসরি নেটওয়ার্ক থেকে ডেটা আনে।';
	@override String get globalActions => 'গ্লোবাল অ্যাকশন';
	@override String get clearEntireSubtitle => 'সব ক্যাশ করা ফাইল এবং নেটওয়ার্ক লগ মুছে ফেলুন।';
}

// Path: content
class _Translations$content$bn extends Translations$content$en {
	_Translations$content$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get episodeMetadata => 'এপিসোড মেটাডেটা';
	@override String get episodeMetadataProvider => 'এপিসোড মেটাডেটা প্রদানকারী';
	@override String get availableProviders => 'উপলব্ধ প্রদানকারী';
	@override String get availableProvidersSubtitle => 'কোন প্রদানকারী এপিসোডের শিরোনাম ও থাম্বনেইল সমৃদ্ধ করবে তা নির্বাচন করুন।';
	@override String get providerAutoTitle => 'স্বয়ংক্রিয় (প্রস্তাবিত)';
	@override String get providerTenraiSubtitle => 'MyAnimeList থেকে অফিসিয়াল শিরোনাম, সম্প্রচারের তারিখ ও থাম্বনেইল';
	@override String get providerKitsuSubtitle => 'কমিউনিটি শিরোনাম, সারসংক্ষেপ ও প্রিভিউ থাম্বনেইল';
	@override String get providerAnizipSubtitle => 'AniList / MAL থেকে দ্রুত শিরোনাম ও সারসংক্ষেপ';
	@override String get providerDisabled => 'নিষ্ক্রিয়';
	@override String get providerDisabledSubtitle => 'বাহ্যিক মেটাডেটা ছাড়া মূল স্ট্রিম শিরোনাম';
}

// Path: permissions
class _Translations$permissions$bn extends Translations$permissions$en {
	_Translations$permissions$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get systemSection => 'সিস্টেম অনুমতি';
	@override String get checking => 'পরীক্ষা করা হচ্ছে...';
	@override String get granted => 'অনুমোদিত';
	@override String get denied => 'প্রত্যাখ্যাত';
	@override String get deniedLocked => 'প্রত্যাখ্যাত (লক করা)';
	@override String get restricted => 'সীমাবদ্ধ';
	@override String get notifSubtitle => 'পুশ নোটিফিকেশন এবং এপিসোড রিলিজ রিমাইন্ডার';
	@override String get batteryTitle => 'ব্যাটারি অপটিমাইজেশন উপেক্ষা করুন';
	@override String get batterySubtitle => 'অ্যাপ ব্যাকগ্রাউন্ডে থাকলেও ডাউনলোড চালু রাখুন';
	@override String get exactAlarmsTitle => 'সঠিক অ্যালার্ম (Android 12+)';
	@override String get exactAlarmsSubtitle => 'সিস্টেমের বিলম্ব ছাড়াই সঠিক সম্প্রচার রিমাইন্ডার নির্ধারণ করুন';
	@override String get storageLegacyTitle => 'স্টোরেজ (Android 10 এবং তার নিচে)';
	@override String get storageLegacySubtitle => 'পুরোনো Android সংস্করণে ডাউনলোড সংরক্ষণ করুন';
	@override String get manageStorageTitle => 'বাহ্যিক স্টোরেজ পরিচালনা (Android 11+)';
	@override String get manageStorageSubtitle => 'ডিভাইসের কাস্টম ডিরেক্টরিতে ডাউনলোড সংরক্ষণ করুন';
	@override String get permanentlyDeniedNote => 'কোনো অনুমতি স্থায়ীভাবে প্রত্যাখ্যাত হলে, তাতে ট্যাপ করলে অ্যাপ সেটিংস খুলবে যেখানে আপনি ম্যানুয়ালি অনুমতি দিতে পারবেন।';
}

// Path: source
class _Translations$source$bn extends Translations$source$en {
	_Translations$source$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String settingsTitle({required String name}) => '${name} সেটিংস';
	@override String get settingsCfInactive => 'নিষ্ক্রিয় (ইন-অ্যাপ Cloudflare বাইপাস সক্রিয় আছে)';
	@override String get settingsDefault => 'ডিফল্ট';
	@override String get settingsCfDisableHint => 'কাস্টম প্রক্সি ব্যবহার করতে "ইন-অ্যাপ Cloudflare বাইপাস" নিষ্ক্রিয় করুন।';
	@override String get settingsMinOneOption => 'অন্তত একটি বিকল্প নির্বাচন করতে হবে।';
	@override String get noSources => 'কোনো সোর্স উপলব্ধ নেই';
	@override String get switchSource => 'সোর্স বদলান';
	@override String get changeSource => 'সোর্স পরিবর্তন করুন';
	@override String get fixMatch => 'মিল ঠিক করুন';
	@override String get noMatches => 'কোনো মিল পাওয়া যায়নি।';
	@override String get unableOpenWebsite => 'ওয়েবসাইট খোলা যায়নি';
	@override String get retrySource => 'সোর্স আবার চেষ্টা করুন';
	@override String get searchSource => 'সোর্সে খুঁজুন';
	@override String get failedLoadSources => 'সোর্স লোড করা যায়নি';
	@override String get selectSource => 'সোর্স নির্বাচন করুন';
	@override String get selectSources => 'সোর্সগুলো নির্বাচন করুন';
	@override String get loadingSources => 'সোর্স লোড হচ্ছে...';
	@override String get searchSources => 'সোর্স খুঁজুন...';
}

// Path: updates
class _Translations$updates$bn extends Translations$updates$en {
	_Translations$updates$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get latestVersion => 'আপনি সর্বশেষ সংস্করণ ব্যবহার করছেন!';
	@override String get linuxSection => 'Linux ইনস্টলেশন ও আপডেটার';
	@override String get linuxOpenTitle => 'Linux আপডেট ম্যানেজার খুলুন';
	@override String get linuxOpenSubtitle => 'ইন্টারেক্টিভ ইনস্টলার, কাস্টম রেপো/আইকন কনফিগ এবং লাইভ টার্মিনাল আউটপুট';
	@override String get checkNow => 'এখনই পরীক্ষা করুন';
	@override String get checkNowSubtitle => 'সরাসরি GitHub থেকে সর্বশেষ রিলিজ আনুন';
	@override String get checkButton => 'পরীক্ষা';
	@override String get preferences => 'পছন্দসমূহ';
	@override String get includePrerelease => 'প্রি-রিলিজ অন্তর্ভুক্ত করুন';
	@override String get includePrereleaseSubtitle => 'GitHub-এ প্রি-রিলিজ হিসেবে চিহ্নিত প্রাথমিক বিল্ড পান';
	@override String get autoCheck => 'স্টার্টআপে স্বয়ংক্রিয় পরীক্ষা';
	@override String get autoCheckSubtitle => 'অ্যাপ্লিকেশন চালু হলে স্বয়ংক্রিয়ভাবে আপডেট পরীক্ষা করুন';
	@override String get browseReleases => 'রিলিজ ব্রাউজ করুন';
	@override String get browseReleasesSubtitle => 'সম্পূর্ণ চেঞ্জলগ ও ডাউনলোড বিকল্প দেখতে একটি রিলিজে ট্যাপ করুন';
	@override String get loadFailed => 'রিলিজ লোড করতে ব্যর্থ।';
	@override String get noneFound => 'কোনো রিলিজ পাওয়া যায়নি।';
}

// Path: backup
class _Translations$backup$bn extends Translations$backup$en {
	_Translations$backup$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get selectAtLeastOne => 'এক্সপোর্ট করতে অন্তত একটি বিভাগ নির্বাচন করুন';
	@override String get saveDialogTitle => 'ব্যাকআপ সংরক্ষণ করুন';
	@override String get saved => 'ব্যাকআপ সংরক্ষিত হয়েছে';
	@override String exportFailed({required String error}) => 'এক্সপোর্ট ব্যর্থ হয়েছে: ${error}';
	@override String get fileEmpty => 'ব্যাকআপ ফাইল খালি';
	@override String get noValidData => 'ফাইলে কোনো বৈধ ব্যাকআপ ডেটা পাওয়া যায়নি';
	@override String invalidFile({required String error}) => 'অবৈধ ব্যাকআপ ফাইল: ${error}';
	@override String get restoreSection => 'পুনরুদ্ধার';
	@override String get restoreSectionSubtitle => 'আগে এক্সপোর্ট করা ব্যাকআপ ফাইল থেকে ডেটা ইমপোর্ট করুন';
	@override String get restoreFromFile => 'ফাইল থেকে পুনরুদ্ধার করুন';
	@override String get restoreFromFileSubtitle => 'পরীক্ষা ও পুনরুদ্ধার করতে একটি .json ব্যাকআপ ফাইল নির্বাচন করুন';
	@override String get exportSection => 'এক্সপোর্ট';
	@override String get exportSectionSubtitle => 'আপনার ব্যাকআপ ফাইলে কী অন্তর্ভুক্ত করবেন তা চয়ন করুন';
	@override String localRecordsCount({required String count}) => '${count}টি স্থানীয় রেকর্ড';
	@override String get exporting => 'এক্সপোর্ট হচ্ছে…';
	@override String get saveBackup => 'ব্যাকআপ সংরক্ষণ';
	@override String get shareBackup => 'ব্যাকআপ শেয়ার করুন';
	@override String get importPreviewTitle => 'ইমপোর্ট প্রিভিউ';
	@override String get restoredSuccess => 'ব্যাকআপ সফলভাবে পুনরুদ্ধার হয়েছে';
	@override String importFailed({required String error}) => 'ইমপোর্ট ব্যর্থ হয়েছে: ${error}';
	@override String get importWarning => 'ইমপোর্ট করলে নির্বাচিত বিভাগগুলোর বর্তমান ডেটা প্রতিস্থাপিত হবে।';
	@override String get categoriesSection => 'বিভাগসমূহ';
	@override String get confirmImport => 'ইমপোর্ট নিশ্চিত করুন';
	@override String get importing => 'ইমপোর্ট হচ্ছে…';
	@override String categoriesSelected({required String count}) => '${count}টি বিভাগ নির্বাচিত';
	@override String itemsReplace({required String incoming, required String existing}) => '${incoming}টি আইটেম → বিদ্যমান ${existing}টি প্রতিস্থাপন করবে';
	@override String itemsCount({required String count}) => '${count}টি আইটেম';
}

// Path: download
class _Translations$download$bn extends Translations$download$en {
	_Translations$download$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get organizationSection => 'সংগঠন';
	@override String get createSubfolders => 'অ্যানিমে ফোল্ডার তৈরি করুন';
	@override String get createSubfoldersSubtitle => 'অ্যানিমের শিরোনাম অনুযায়ী ফোল্ডারে এপিসোডগুলো গ্রুপ করে';
	@override String get fileNameFormat => 'ফাইল নামের ফরম্যাট';
	@override String previewFormat({required String preview}) => '↳ প্রিভিউ: ${preview}';
	@override String get networkSection => 'নেটওয়ার্ক ও ইন্টিগ্রেশন';
	@override String get wifiOnly => 'শুধুমাত্র Wi-Fi-তে ডাউনলোড';
	@override String get wifiOnlySubtitle => 'মোবাইল ডেটাতে সংযুক্ত থাকলে ডাউনলোড বিরতি দিন';
	@override String get useOneDm => 'বাহ্যিক ডাউনলোডার ব্যবহার করুন (1DM)';
	@override String get useOneDmSubtitle => 'বিল্ট-ইন ইঞ্জিনের পরিবর্তে বাহ্যিক অ্যাপে লিঙ্ক পাঠান';
	@override String get oneDmNotInstalled => 'আপনার ডিভাইসে 1DM ইনস্টল করা নেই। Android-এর জন্য উচ্চগতির মাল্টি-থ্রেডেড ডাউনলোডার।';
	@override String get whatIsOneDm => '1DM কী?';
	@override String get aboutOneDmTitle => '1DM ডাউনলোডার সম্পর্কে';
	@override String get aboutOneDmBody => '1DM হলো Android-এর একটি জনপ্রিয় থার্ড-পার্টি ডাউনলোড ম্যানেজার। এটি ৩২টি পর্যন্ত সমান্তরাল সংযোগ, ব্যাকগ্রাউন্ড ডাউনলোড এবং স্মার্ট এরর রিকভারি সমর্থন করে।\n\nইনস্টল করা থাকলে, ShonenX সরাসরি 1DM-এ এপিসোড ডাউনলোড লিঙ্ক পাঠাতে পারে।';
	@override String get getOnPlayStore => 'Play Store থেকে পান';
	@override String get performanceSection => 'পারফরম্যান্স টিউইক';
	@override String get maxQueue => 'সর্বোচ্চ কিউ (একসাথে ডাউনলোড)';
	@override String get maxQueueSubtitle => 'একসাথে সর্বোচ্চ সক্রিয় ডাউনলোড';
	@override String get maxSegments => 'সর্বোচ্চ সমান্তরাল সেগমেন্ট (HLS)';
	@override String get maxSegmentsSubtitle => 'স্ট্রিম সেগমেন্টের জন্য সমান্তরাল থ্রেড';
	@override String get remuxerPref => 'HLS রিমাক্সার পছন্দ';
	@override String get locationChanged => 'ডাউনলোডের অবস্থান সফলভাবে পরিবর্তন হয়েছে।';
	@override String get reviewFilesTitle => 'স্থানান্তরের জন্য ফাইল পর্যালোচনা করুন';
	@override String movingTo({required String path}) => 'স্থানান্তর করা হচ্ছে:\n${path}';
	@override String selectedOfTotal({required String total, required String selected}) => '${total}-টির মধ্যে ${selected}-টি নির্বাচিত';
	@override String movedFiles({required String count}) => '${count}টি ফাইল সরানো হয়েছে এবং অবস্থান আপডেট করা হয়েছে।';
	@override String moveSelectedBtn({required String count}) => 'নির্বাচিত (${count}) সরান ও অবস্থান পরিবর্তন করুন';
	@override String get changedLocationOnly => 'ফাইল না সরিয়েই অবস্থান পরিবর্তন করা হয়েছে।';
	@override String get changeLocationOnlyBtn => 'শুধুমাত্র অবস্থান পরিবর্তন করুন (কোনোটি সরাবেন না)';
}

// Path: security
class _Translations$security$bn extends Translations$security$en {
	_Translations$security$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get appLockActive => 'অ্যাপ লক সক্রিয় আছে';
	@override String get appLockDisabled => 'অ্যাপ লক নিষ্ক্রিয় আছে';
	@override String get protectedPinBio => 'PIN ও বায়োমেট্রিক্স দ্বারা সুরক্ষিত';
	@override String get protectedPin => '৪-সংখ্যার PIN দ্বারা সুরক্ষিত';
	@override String get setupPinPrompt => 'আপনার ডেটা সুরক্ষিত করতে একটি PIN সেট করুন।';
	@override String get appLockSection => 'অ্যাপ লক';
	@override String get enableAppLock => 'অ্যাপ লক সক্রিয় করুন';
	@override String get enableAppLockSubtitle => 'ShonenX খুলতে প্রমাণীকরণ প্রয়োজন';
	@override String get disableAppLock => 'অ্যাপ লক নিষ্ক্রিয় করুন';
	@override String get disableAppLockSubtitle => 'অ্যাপ লক বন্ধ করতে আপনার PIN লিখুন';
	@override String get changePin => 'PIN পরিবর্তন করুন';
	@override String get changePinSubtitle => 'আপনার ৪-সংখ্যার নিরাপত্তা PIN আপডেট করুন';
	@override String get pinUpdated => 'PIN সফলভাবে আপডেট হয়েছে';
	@override String get biometricUnlock => 'বায়োমেট্রিক আনলক';
	@override String get confirmBiometricsReason => 'আনলক সক্রিয় করতে বায়োমেট্রিক্স নিশ্চিত করুন';
	@override String get autoPromptBiometrics => 'স্বয়ংক্রিয় বায়োমেট্রিক প্রম্পট';
	@override String get autoPromptBiometricsSubtitle => 'অ্যাপ খোলার সাথে সাথে প্রম্পট দেখান';
	@override String get autoLockTimeout => 'অটো-লক টাইমআউট';
	@override String get privacySection => 'গোপনীয়তা';
	@override String get incognitoMode => 'ইনকগনিটো মোড';
	@override String get incognitoSubtitle => 'দেখার ইতিহাস, পড়ার ইতিহাস ও ক্লাউড ট্র্যাকিং বিরতি দিন';
	@override String get incognitoSheetHeading => 'ব্যক্তিগত দেখা ও পড়া';
	@override String get incognitoSheetBody => 'ইনকগনিটো মোড ShonenX-কে আপনার দেখার অগ্রগতি, পড়ার ইতিহাস সংরক্ষণ বা সংযুক্ত ট্র্যাকারে সিঙ্ক করা থেকে বিরত রাখে।';
	@override String get incognitoSheetPauseNote => 'বন্ধ না করা পর্যন্ত দেখার ইতিহাস, পড়া অধ্যায় এবং ক্লাউড ট্র্যাকার আপডেট বিরতি থাকবে।';
	@override String get incognitoSheetFooter => 'আপনার ট্র্যাকার অ্যাকাউন্ট ও বিদ্যমান ইতিহাস অক্ষত থাকবে। ইনকগনিটো মোড বন্ধ করলে স্বাভাবিক সিঙ্কিং পুনরায় শুরু হবে।';
	@override String get networkDnsSection => 'নেটওয়ার্ক ও DNS';
	@override String get dohTitle => 'DNS over HTTPS (DoH)';
	@override String get actionsSection => 'অ্যাকশন';
	@override String get lockNow => 'এখনই অ্যাপ লক করুন';
	@override String get lockNowSubtitle => 'নিরাপত্তা পরীক্ষা করতে তাৎক্ষণিকভাবে অ্যাপ লক করুন';
	@override String get resetTitle => 'নিরাপত্তা সেটিংস রিসেট করুন';
	@override String get resetSubtitle => 'PIN মুছুন এবং সব লক পছন্দ সরান';
	@override String get resetConfirmMessage => 'এটি আপনার PIN মুছে ফেলবে এবং অ্যাপ লক নিষ্ক্রিয় করবে। আপনি কি নিশ্চিত?';
	@override String get settingsResetSnack => 'নিরাপত্তা সেটিংস রিসেট হয়েছে';
	@override String get dohSheetHeading => 'এনক্রিপ্টেড DNS লুকআপ';
	@override String get dohSheetBody => 'DNS over HTTPS (DoH) ISP নজরদারি এবং সেন্সরশিপ রোধ করতে HTTPS-এর মাধ্যমে সব ডোমেইন কোয়েরি এনক্রিপ্ট করে। ডিফল্টভাবে ShonenX Cloudflare DNS (1.1.1.1) ব্যবহার করে।';
	@override String get dohCloudflareNote => '• Cloudflare: দ্রুত, জিরো-লগিং DNS (1.1.1.1 & 1.0.0.1)';
	@override String get dohGoogleNote => '• Google: অত্যন্ত নির্ভরযোগ্য গ্লোবাল রিজলভার (8.8.8.8 & 8.8.4.4)';
	@override String get dohSystemNote => '• সিস্টেম: DoH এড়িয়ে ডিভাইসের সাধারণ DNS ব্যবহার করে';
	@override String get dnsCacheFlushed => 'DNS ক্যাশ সফলভাবে পরিষ্কার হয়েছে';
	@override String get testingDns => 'পরীক্ষা চলছে...';
	@override String get testDns => 'DNS রেজোলিউশন পরীক্ষা করুন';
	@override String get flushDnsCache => 'DNS ক্যাশ ফ্লাশ করুন';
	@override String get testFailed => 'পরীক্ষা ব্যর্থ';
	@override String resolvedTo({required String addresses}) => 'রেজোল্ভ হয়েছে: ${addresses}';
}

// Path: discord
class _Translations$discord$bn extends Translations$discord$en {
	_Translations$discord$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get editIdleTitle => 'আইডল RPC স্ট্যাটাস কাস্টমাইজ করুন';
	@override String get activityName => 'অ্যাক্টিভিটির নাম';
	@override String get detailsSubtitle => 'বিস্তারিত / সাবটাইটেল';
	@override String get saveChanges => 'পরিবর্তন সংরক্ষণ করুন';
	@override String get disconnectTitle => 'Discord অ্যাকাউন্ট সংযোগ বিচ্ছিন্ন করুন';
	@override String get disconnectMessage => 'আপনি কি আপনার Discord অ্যাকাউন্ট সংযোগ বিচ্ছিন্ন করতে চান? সংরক্ষিত টোকেন মুছে ফেলা হবে।';
	@override String get disconnectAction => 'সংযোগ বিচ্ছিন্ন';
	@override String get userFallback => 'Discord ব্যবহারকারী';
	@override String get activeSynced => 'সক্রিয় ও সিঙ্ক করা';
	@override String get connected => 'সংযুক্ত';
	@override String get refreshProfile => 'প্রোফাইল রিফ্রেশ করুন';
	@override String get richPresenceTitle => 'Discord রিচ প্রেজেন্স';
	@override String get shareActivity => 'আপনার দেখা ও পড়ার অ্যাক্টিভিটি শেয়ার করুন';
	@override String get desktopAutoConnectNote => 'ডেস্কটপ ব্যবহারকারীরা চলমান Discord অ্যাপের মাধ্যমে স্বয়ংক্রিয়ভাবে সংযুক্ত হন। টোকেন দিয়ে সাইন ইন করা ঐচ্ছিক (মোবাইলের জন্য)।';
	@override String get signInButton => 'Discord অ্যাকাউন্ট দিয়ে সাইন ইন করুন';
	@override String get presenceControl => 'প্রেজেন্স নিয়ন্ত্রণ';
	@override String get enableRpc => 'Discord RPC সক্রিয় করুন';
	@override String get enableRpcSubtitle => 'অ্যানিমে দেখা ও মাঙ্গা পড়ার অ্যাক্টিভিটি সম্প্রচার করুন';
	@override String get activityBroadcasting => 'অ্যাক্টিভিটি ব্রডকাস্টিং';
	@override String get showDetailsActivity => 'বিস্তারিত স্ক্রিন অ্যাক্টিভিটি দেখান';
	@override String showDetailsActivitySubtitle({required String title}) => 'অ্যানিমে/মাঙ্গা দেখার সময় "Viewing ${title}" প্রদর্শন করুন';
	@override String get showPlayerActivity => 'ভিডিও প্লেয়ার অ্যাক্টিভিটি দেখান';
	@override String get showPlayerActivitySubtitle => 'অ্যানিমে চালানোর সময় "Watching Episode X" প্রদর্শন করুন';
	@override String get showReaderActivity => 'মাঙ্গা রিডার অ্যাক্টিভিটি দেখান';
	@override String get showReaderActivitySubtitle => 'মাঙ্গা পড়ার সময় "Reading Chapter X" প্রদর্শন করুন';
	@override String get presenceCustomization => 'প্রেজেন্স কাস্টমাইজেশন';
	@override String get idleActivityStatus => 'আইডল অ্যাক্টিভিটি স্ট্যাটাস';
	@override String get showEpisodeNumbers => 'এপিসোড/অধ্যায় নম্বর দেখান';
	@override String get showEpisodeNumbersSubtitle => 'বর্তমান এপিসোড বা অধ্যায়ের নম্বর অন্তর্ভুক্ত করুন';
	@override String get showProgress => 'দেখা/পড়ার অগ্রগতি দেখান';
	@override String get showProgressSubtitle => 'অতিবাহিত সময় ও পৃষ্ঠার অগ্রগতি দেখান';
	@override String get showMediaImages => 'মিডিয়া কভার ছবি দেখান';
	@override String get showMediaImagesSubtitle => 'Discord-এ অ্যানিমে/মাঙ্গার পোস্টার দেখান';
	@override String get showViewButtons => 'ভিউ বাটন দেখান';
	@override String get showViewButtonsSubtitle => 'AniList পৃষ্ঠায় একটি ক্লিকযোগ্য বাটন যোগ করুন';
}

// Path: extensions
class _Translations$extensions$bn extends Translations$extensions$en {
	_Translations$extensions$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get sourcesTitle => 'উৎসসমূহ';
	@override String get catalogsSubtitle => 'এক্সটেনশন ও ক্যাটালগ';
	@override String get allEngines => 'সব ইঞ্জিন';
	@override String get allLanguages => 'সব ভাষা';
	@override String installedCount({required String count}) => 'ইনস্টল করা (${count})';
	@override String getExtensionsCount({required String count}) => 'এক্সটেনশন পান (${count})';
	@override String get addonsTooltip => 'অ্যাডঅন (TorrServer)';
	@override String get testTooltip => 'এক্সটেনশন পরীক্ষা';
	@override String get guideTooltip => 'এক্সটেনশন গাইড';
	@override String get searchHint => 'এক্সটেনশন খুঁজুন...';
	@override String get manageEngines => 'ইঞ্জিন পরিচালনা';
	@override String get manageRepos => 'রেপো পরিচালনা';
	@override String get manageEnginesTitle => 'এক্সটেনশন ইঞ্জিন পরিচালনা';
	@override String get manageEnginesDesc => 'বাহ্যিক এক্সটেনশন রানটাইম ইঞ্জিন সক্রিয় বা নিষ্ক্রিয় করুন। সক্রিয় ইঞ্জিনগুলো আপনার ক্যাটালগ ও ফিডে দেখা যাবে।';
	@override String get engineMangayomiDesc => 'অ্যানিমে ও মাঙ্গা এক্সটেনশনের জন্য বাহ্যিক রানটাইম ইঞ্জিন';
	@override String get engineAniyomiDesc => 'মাঙ্গা ও অ্যানিমে এক্সটেনশনের জন্য বাহ্যিক রানটাইম ইঞ্জিন';
	@override String get engineCloudStreamDesc => 'ভিডিও স্ট্রিমিং এক্সটেনশনের জন্য বাহ্যিক রানটাইম ইঞ্জিন';
	@override String get engineKotatsuDesc => 'মাঙ্গা পড়ার এক্সটেনশনের জন্য বাহ্যিক রানটাইম ইঞ্জিন';
	@override String get engineSoraDesc => 'নভেল ও অ্যানিমে এক্সটেনশনের জন্য বাহ্যিক রানটাইম ইঞ্জিন';
	@override String get setupRuntime => 'রানটাইম সেটআপ';
	@override String get filterExtensions => 'এক্সটেনশন ফিল্টার করুন';
	@override String get allRepositories => 'সব রিপোজিটরি';
	@override String get addRepository => 'রিপোজিটরি যোগ করুন';
	@override String get removeRepository => 'রিপোজিটরি সরান';
	@override String get refreshRepository => 'রিপোজিটরি রিফ্রেশ করুন';
	@override String get failedLoad => 'এক্সটেনশন লোড করা যায়নি';
	@override String get sourceSettings => 'সোর্স সেটিংস';
	@override String get updateAll => 'সব আপডেট করুন';
	@override String get installAll => 'সব ইনস্টল করুন';
	@override String get manageExtensions => 'এক্সটেনশন পরিচালনা করুন';
	@override String get noInstalled => 'কোনো এক্সটেনশন ইনস্টল করা নেই';
	@override String get extensionRuntime => 'এক্সটেনশন রানটাইম';
	@override String get language => 'ভাষা';
	@override String get checkForUpdates => 'আপডেট চেক করুন';
}

// Path: troubleshoot
class _Translations$troubleshoot$bn extends Translations$troubleshoot$en {
	_Translations$troubleshoot$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get intro => 'প্লেব্যাক সমস্যা, স্ক্র্যাপার ফ্রিজ, ট্র্যাকিং ডিসিঙ্ক বা নষ্ট সেটিংস ঠিক করতে এই বিকল্পগুলো ব্যবহার করুন।';
	@override String get storageCacheSection => 'স্টোরেজ ও ক্যাশ';
	@override String get cleanIncompleteDownloads => 'অসম্পূর্ণ ডাউনলোড পরিষ্কার করুন';
	@override String cleanIncompleteDownloadsSubtitle({required String count}) => '${count}টি অসম্পূর্ণ কাজ এবং অরফানড টেম্প ফাইল পর্যালোচনা ও মুছুন';
	@override String get noUnfinishedDownloads => 'কোনো অসম্পূর্ণ ডাউনলোড বা অরফানড টেম্প ফাইল পাওয়া যায়নি।';
	@override String get reviewUnfinishedTitle => 'অসম্পূর্ণ ডাউনলোড পর্যালোচনা করুন';
	@override String get reviewUnfinishedDesc => 'স্থায়ীভাবে মুছে ফেলার জন্য অসম্পূর্ণ কিউ টাস্ক বা টেম্প ফোল্ডার নির্বাচন করুন।';
	@override String cleanUpBtn({required String count}) => 'পরিষ্কার করুন (${count})';
	@override String cleanedUpSnack({required String count}) => '${count}টি আইটেম পরিষ্কার করা হয়েছে।';
	@override String get clearImageCache => 'ছবি ও পোস্টার ক্যাশ মুছুন';
	@override String get clearImageCacheSubtitle => 'মেমরি ও ডিস্ক থেকে কভার আর্ট থাম্বনেইল এবং টেম্প ফাইল মুছুন';
	@override String get imageCachePurged => 'মেমরি ও ডিস্ক থেকে ছবি ও পোস্টার ক্যাশ মুছে ফেলা হয়েছে।';
	@override String get flushScraperCache => 'স্ক্র্যাপার ক্যাশ ফ্লাশ করুন';
	@override String flushScraperCacheSubtitle({required String count}) => '${count}টি অস্থায়ী স্ক্র্যাপার রেসপন্স ও স্ট্রিম লিঙ্ক মুছুন';
	@override String get scraperCacheFlushed => 'স্ক্র্যাপার ক্যাশ ফ্লাশ করা হয়েছে।';
	@override String get matchingScrapersSection => 'ম্যাচিং ও স্ক্র্যাপার';
	@override String get clearMediaMappings => 'সব মিডিয়া ম্যাপিং মুছুন';
	@override String clearMediaMappingsSubtitle({required String count}) => '${count}টি পছন্দের সোর্স এবং ম্যানুয়াল ম্যাচ রিসেট করুন';
	@override String get clearMediaMappingsNote => 'এক্সটেনশন আপডেটের পর "Episodes Not Found" সমস্যা সমাধান করে। পরবর্তী ভিজিটে অটো রিম্যাচ করবে।';
	@override String get clearMediaMappingsDialogTitle => 'মিডিয়া ম্যাপিং মুছবেন?';
	@override String clearMediaMappingsDialogBody({required String count}) => 'এটি ${count}টি সংরক্ষিত পছন্দের সোর্স ও ম্যানুয়াল ম্যাচ মুছে ফেলবে।';
	@override String get libraryNotAffected => 'আপনার লাইব্রেরি বুকমার্ক, দেখার ইতিহাস ও ট্র্যাকিং অগ্রগতি প্রভাবিত হবে না।';
	@override String get mappingsCleared => 'মিডিয়া ম্যাপিং মুছে ফেলা হয়েছে।';
	@override String get extensionsReposSection => 'এক্সটেনশন ও রিপোজিটরি';
	@override String get clearAllReposTitle => 'সব এক্সটেনশন রিপোজিটরি মুছুন';
	@override String get clearAllReposSubtitle => 'Aniyomi, Mangayomi, CloudStream, Kotatsu এবং Sora-র সব রিপোজিটরি URL মুছুন';
	@override String get clearAllReposDialogTitle => 'সব রিপোজিটরি মুছবেন?';
	@override String get clearAllReposDialogBody => 'এটি যোগ করা সব এক্সটেনশন রিপোজিটরি URL মুছে ফেলবে।\n\nইনস্টল করা এক্সটেনশনগুলো আনইনস্টল না করা পর্যন্ত থাকবে।';
	@override String get clearAllBtn => 'সব মুছুন';
	@override String get allReposCleared => 'সব এক্সটেনশন রিপোজিটরি মুছে ফেলা হয়েছে।';
	@override String get uninstallAllExtTitle => 'সব এক্সটেনশন আনইনস্টল করুন';
	@override String get uninstallAllExtSubtitle => 'নষ্ট বিল্ড ঠিক করতে সব ইঞ্জিনের এক্সটেনশন প্লাগইন আনইনস্টল করুন';
	@override String get uninstallAllExtDialogTitle => 'সব এক্সটেনশন আনইনস্টল করবেন?';
	@override String get uninstallAllExtDialogBody => 'এটি সব ইঞ্জিনের ইনস্টল করা এক্সটেনশন প্লাগইন মুছে ফেলবে।\n\nপুরোনো বা নষ্ট এক্সটেনশনের কারণে হওয়া ক্র্যাশ ঠিক করে।';
	@override String get uninstallAllBtn => 'সব আনইনস্টল';
	@override String get allExtUninstalled => 'সব ইনস্টল করা এক্সটেনশন আনইনস্টল হয়েছে।';
	@override String get resetExtCacheTitle => 'এক্সটেনশন ক্যাশ ও পছন্দ রিসেট করুন';
	@override String get resetExtCacheSubtitle => 'কাস্টম সোর্স পছন্দ, ক্যাশড মেটাডেটা মুছুন এবং ইঞ্জিন রিফ্রেশ করুন';
	@override String get resetExtCacheDialogTitle => 'এক্সটেনশন ক্যাশ ও পছন্দ রিসেট করবেন?';
	@override String get resetExtCacheDialogBody => 'এটি এক্সটেনশন-নির্দিষ্ট সেটিংস, সোর্স পছন্দ এবং ক্যাশড মেটাডেটা রিসেট করে ম্যানেজার রিলোড করবে।';
	@override String get extCacheResetSnack => 'এক্সটেনশন ক্যাশ ও পছন্দ রিসেট হয়েছে।';
	@override String get syncTrackingSection => 'সিঙ্ক ও ট্র্যাকিং';
	@override String get resetTrackerBridges => 'ট্র্যাকার ব্রিজ রিসেট করুন';
	@override String resetTrackerBridgesSubtitle({required String count}) => '${count}টি ক্যাশড AniList থেকে MAL ID পেয়ারিং মুছুন';
	@override String get clearTrackerBridgesDialogTitle => 'ট্র্যাকার ব্রিজ মুছবেন?';
	@override String get trackerBridgesCleared => 'ট্র্যাকার ব্রিজ মুছে ফেলা হয়েছে।';
	@override String get authAccountsSection => 'প্রমাণীকরণ ও অ্যাকাউন্ট';
	@override String get resetAuthTitle => 'প্রমাণীকরণ ডেটা রিসেট করুন';
	@override String get resetAuthSubtitle => 'লগ আউট করুন এবং সংরক্ষিত সব ক্রেডেনশিয়াল মুছুন';
	@override String get resetAuthDialogTitle => 'প্রমাণীকরণ ডেটা রিসেট করবেন?';
	@override String get resetAuthDialogLead => 'এটি সব লিঙ্ক করা অ্যাকাউন্ট থেকে সাইন আউট করবে এবং সংরক্ষিত টোকেন মুছবে:';
	@override String get resetAuthDialogList => '• ট্র্যাকার অ্যাকাউন্ট (AniList, MyAnimeList, Kitsu, SIMKL)\n• Discord Rich Presence ইন্টিগ্রেশন\n• Commentum আলোচনা সেশন';
	@override String get localDataSafeNote => 'আপনার স্থানীয় বুকমার্ক, দেখার ইতিহাস এবং ডাউনলোড প্রভাবিত হবে না।';
	@override String get resetAuthBtn => 'অথ রিসেট';
	@override String get authClearedSnack => 'সব প্রমাণীকরণ টোকেন মুছে ফেলা হয়েছে এবং অ্যাকাউন্ট সাইন আউট হয়েছে।';
	@override String get dataMgmtSection => 'ডেটা ম্যানেজমেন্ট ও রিসেট';
	@override String get clearDataSelectiveTitle => 'অ্যাপ ডেটা মুছুন (নির্বাচনী)';
	@override String get clearDataSelectiveSubtitle => 'ইতিহাস, বুকমার্ক, ক্যাশ, ম্যাপিং বেছে মুছুন অথবা সম্পূর্ণ মুছুন';
	@override String get selectCategoriesToPurge => 'মুছে ফেলার জন্য ডেটা বিভাগ নির্বাচন করুন:';
	@override String get confirmDataWipeTitle => 'ডেটা মুছে ফেলা নিশ্চিত করবেন?';
	@override String confirmDataWipeBody({required String count}) => 'এটি নির্বাচিত ${count}টি বিভাগ স্থায়ীভাবে মুছে ফেলবে। এটি পূর্বাবস্থায় ফেরানো যাবে না।';
	@override String get wipeSelectedBtn => 'নির্বাচিত মুছুন';
	@override String wipeSelectedCountBtn({required String count}) => 'নির্বাচিত মুছুন (${count})';
	@override String purgedCategoriesSnack({required String count}) => 'নির্বাচিত ${count}টি ডেটা বিভাগ মুছে ফেলা হয়েছে।';
	@override String get resetAppSettingsTitle => 'অ্যাপ সেটিংস ডিফল্টে রিসেট করুন';
	@override String get resetAppSettingsSubtitle => 'সংরক্ষিত ডেটা প্রভাবিত না করে সব প্লেয়ার, UI ও এক্সটেনশন পছন্দ পুনরুদ্ধার করুন';
	@override String get resetAppSettingsDialogTitle => 'অ্যাপ সেটিংস রিসেট করবেন?';
	@override String get resetAppSettingsDialogBody => 'এটি সব প্লেয়ার, UI থিম, এক্সটেনশন এবং কন্টেন্ট সেটিংস ডিফল্টে ফিরিয়ে আনবে।\n\nআপনার বুকমার্ক, ইতিহাস এবং ডাউনলোড অক্ষত থাকবে।';
	@override String get resetSettingsBtn => 'সেটিংস রিসেট';
	@override String get settingsRestoredSnack => 'অ্যাপ সেটিংস ডিফল্টে পুনরুদ্ধার করা হয়েছে।';
	@override String get catHistory => 'দেখা ও পড়ার ইতিহাস';
	@override String catHistorySub({required String count}) => '${count}টি ইতিহাস এন্ট্রি';
	@override String get catLibrary => 'লাইব্রেরি ও বুকমার্ক';
	@override String catLibrarySub({required String count}) => 'আপনার লাইব্রেরিতে ${count}টি সংরক্ষিত শিরোনাম';
	@override String get catCache => 'স্ক্র্যাপার ও নেটওয়ার্ক ক্যাশ';
	@override String catCacheSub({required String count}) => '${count}টি ক্যাশড API রেসপন্স ও স্ট্রিম লিঙ্ক';
	@override String get catMappings => 'মিডিয়া ও সোর্স ম্যাপিং';
	@override String catMappingsSub({required String count}) => '${count}টি পছন্দের সোর্স ও ম্যানুয়াল ম্যাচ';
	@override String get catBridges => 'ট্র্যাকার ব্রিজ';
	@override String catBridgesSub({required String count}) => '${count}টি AniList থেকে MAL ID ম্যাপিং লিঙ্ক';
	@override String get catDownloads => 'অসম্পূর্ণ ডাউনলোড ও টেম্প ফাইল';
	@override String catDownloadsSub({required String count}) => '${count}টি অপেক্ষমাণ ডাউনলোড ও টেম্প ফাইল';
	@override String catAuthSub({required String count}) => '${count}টি সংরক্ষিত টোকেন (AniList, MAL, Kitsu, Discord)';
	@override String get catSettings => 'অ্যাপ পছন্দ ও সেটিংস';
	@override String get catSettingsSub => 'সব প্লেয়ার, UI এবং এক্সটেনশন সেটিংস ডিফল্টে রিসেট করুন';
}

// Path: appearance
class _Translations$appearance$bn extends Translations$appearance$en {
	_Translations$appearance$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get globalUiTitle => 'গ্লোবাল UI কাস্টমাইজেশন';
	@override String get borderRoundness => 'বর্ডার রাউন্ডনেস';
	@override String get borderRoundnessSubtitle => 'অ্যাপ জুড়ে কোণার গোলাকার ভাব';
	@override String get fontScale => 'ফন্ট স্কেল';
	@override String get fontScaleSubtitle => 'গ্লোবালি টেক্সট সাইজ স্কেল করুন';
	@override String get widgetScale => 'উইজেট স্কেল';
	@override String get widgetScaleSubtitle => 'মিডিয়া কার্ড ও নেভিগেশন বার স্কেল করুন';
	@override String get primaryText => 'প্রাথমিক টেক্সট';
	@override String get secondaryText => 'দ্বিতীয় টেক্সট';
}

// Path: picker
class _Translations$picker$bn extends Translations$picker$en {
	_Translations$picker$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get displayOptions => 'ডিসপ্লে বিকল্প';
	@override String get cardStylePreset => 'কার্ড স্টাইল প্রিসেট';
	@override String get continueWatchingPreset => 'দেখা চালিয়ে যান স্টাইল প্রিসেট';
	@override String get continueReadingPreset => 'পড়া চালিয়ে যান স্টাইল প্রিসেট';
	@override String get ratingsChip => 'রেটিং';
	@override String get releaseYearChip => 'প্রকাশের বছর';
	@override String get wideModeChip => 'ওয়াইড মোড';
	@override String get portraitModeChip => 'পোর্ট্রেট মোড';
}

// Path: card
class _Translations$card$bn extends Translations$card$en {
	_Translations$card$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get styleClassicDesc => 'মেটাডেটা ওভারলেসহ ক্লাসিক পোস্টার লেআউট';
	@override String get styleMinimalDesc => 'পরিষ্কার বর্ডার-মুক্ত পোস্টার কার্ড';
	@override String get styleExpressiveDesc => 'বোল্ড ব্যাজসহ প্রশস্ত কন্টেইনার';
	@override String get styleMaterialDesc => 'গোলাকার Material কার্ড স্টাইল';
	@override String get styleCinematicDesc => 'ফুল-ব্লিড সিনেমাটিক ল্যান্ডস্কেপ ভিউ';
	@override String get styleNeonDesc => 'উজ্জ্বল গ্লোয়িং অ্যাকসেন্ট বর্ডার';
	@override String get styleCompactDesc => 'উচ্চ ঘনত্বের জন্য কম্প্যাক্ট লেআউট';
	@override String get styleEditorialDesc => 'প্রশস্ত হোয়াইটস্পেসসহ ম্যাগাজিন ডিজাইন';
	@override String get styleWideBannerDesc => 'প্রশস্ত অনুভূমিক ব্যানার কার্ড';
}

// Path: episode
class _Translations$episode$bn extends Translations$episode$en {
	_Translations$episode$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get modeTitle => 'এপিসোড ভিউ মোড';
	@override String get modePreset => 'এপিসোড ভিউ মোড প্রিসেট';
	@override String get modeClassicDesc => 'এপিসোডের ছবি ও শিরোনামসহ বিস্তারিত তালিকা';
	@override String get modeGridDesc => 'এপিসোড নম্বরসহ থাম্বনেইল গ্রিড';
	@override String get modeBoxDesc => 'ছোট নম্বরযুক্ত বক্স — দীর্ঘ অ্যানিমের জন্য দারুণ';
	@override String get modeCompactDesc => 'দ্রুত ব্রাউজিংয়ের জন্য থাম্বনেইল ছাড়া পরিষ্কার টেক্সট সারি';
	@override String get modeCoverDesc => 'থাম্বনেইল প্রিভিউ ও বিস্তারিতসহ প্রশস্ত ল্যান্ডস্কেপ কার্ড';
}

// Path: header
class _Translations$header$bn extends Translations$header$en {
	_Translations$header$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get styleTitle => 'হোম হেডার স্টাইল';
	@override String get stylePreset => 'হেডার লেআউট প্রিসেট';
	@override String get styleClassicDesc => 'সুষম অবতার ও অভিবাদন';
	@override String get styleMinimalDesc => 'এক লাইনের কম্প্যাক্ট সারি';
	@override String get styleMaterialDesc => 'সেগমেন্টেড পিল লেআউট';
	@override String get styleProminentDesc => 'এক্সপ্রেসিভ হিরো লেআউট';
	@override String get styleDockedDesc => 'নিরবচ্ছিন্ন পাশাপাশি টিভি লেআউট';
}

// Path: presets
class _Translations$presets$bn extends Translations$presets$en {
	_Translations$presets$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get galleryTitle => 'প্রিসেট গ্যালারি';
	@override String curatedCount({required String count}) => 'নির্বাচিত (${count})';
	@override String customCount({required String count}) => 'কাস্টম (${count})';
	@override String get builtInHeader => 'বিল্ট-ইন থিম';
	@override String get customHeader => 'আপনার কাস্টম থিম';
	@override String loadedSnack({required String name}) => 'প্রিসেট লোড হয়েছে: ${name}';
	@override String get noCustomTitle => 'এখনো কোনো কাস্টম প্রিসেট নেই';
	@override String get noCustomSubtitle => 'উপরে "স্ন্যাপশট" ব্যবহার করুন অথবা কমিউনিটি থেকে .json থিম ইমপোর্ট করুন।';
	@override String get snapshotCurrent => 'বর্তমান স্ন্যাপশট';
	@override String get importJson => 'JSON ইমপোর্ট';
	@override String get exportTheme => 'এক্সপোর্ট';
	@override String get exportPresetTitle => 'প্রিসেট JSON এক্সপোর্ট';
	@override String get exportCurrentTitle => 'বর্তমান থিম এক্সপোর্ট';
	@override String exportPresetPrompt({required String name}) => 'ক্লিপবোর্ডে "${name}" এক্সপোর্ট করার আগে মেটাডেটা কাস্টমাইজ করুন:';
	@override String get exportCurrentPrompt => 'ক্লিপবোর্ডে বর্তমান থিম সেটিংস এক্সপোর্ট করার আগে মেটাডেটা কাস্টমাইজ করুন:';
	@override String get presetName => 'প্রিসেটের নাম';
	@override String get authorCreator => 'লেখক / নির্মাতা';
	@override String get description => 'বিবরণ';
	@override String get copyJson => 'JSON কপি করুন';
	@override String copiedSnack({required String author, required String name}) => '${author}-এর "${name}" JSON ক্লিপবোর্ডে কপি হয়েছে!';
	@override String get importTitle => 'থিম ইমপোর্ট করুন (.json)';
	@override String get pasteBelow => 'নিচে ShonenX থিম JSON কোড পেস্ট করুন:';
	@override String get pasteClipboard => 'ক্লিপবোর্ড পেস্ট';
	@override String get saveOnly => 'শুধুমাত্র সংরক্ষণ';
	@override String get installApply => 'ইনস্টল ও প্রয়োগ';
	@override String savedNotApplied({required String name}) => '"${name}" কাস্টম থিমে সংরক্ষিত হয়েছে (প্রয়োগ করা হয়নি)।';
	@override String installedApplied({required String name}) => '"${name}" সফলভাবে ইনস্টল ও প্রয়োগ হয়েছে!';
	@override String invalidJson({required String error}) => 'অবৈধ JSON ফরম্যাট: ${error}';
	@override String get snapshotTitle => 'বর্তমান থিম স্ন্যাপশট';
	@override String get saveSnapshot => 'স্ন্যাপশট সংরক্ষণ';
	@override String savedSnapshotSnack({required String name}) => '"${name}" আপনার প্রিসেটে সংরক্ষিত হয়েছে!';
	@override String get exportShareTooltip => 'JSON এক্সপোর্ট / শেয়ার';
	@override String get deleteTooltip => 'প্রিসেট মুছুন';
}

// Path: subtitle
class _Translations$subtitle$bn extends Translations$subtitle$en {
	_Translations$subtitle$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get advancedSettings => 'উন্নত সেটিংস';
	@override String get customEngineOverlay => 'কাস্টম ইঞ্জিন ওভারলে';
	@override String get nativeActiveWarning => 'নেটিভ সাবটাইটেল সক্রিয়। কিছু চেহারা সেটিংস উপেক্ষিত হতে পারে।';
	@override String get fontFamily => 'ফন্ট ফ্যামিলি';
	@override String get sizeScale => 'সাইজ স্কেল';
	@override String get fontColor => 'ফন্টের রঙ';
	@override String get boldText => 'বোল্ড টেক্সট';
	@override String get lineHeight => 'লাইন উচ্চতা';
	@override String get outlineColor => 'আউটলাইন রঙ';
	@override String get outlineSize => 'আউটলাইন সাইজ';
	@override String get shadowColor => 'ছায়ার রঙ';
	@override String get shadowBlur => 'শ্যাডো ব্লার';
	@override String get bottomPadding => 'নিচের প্যাডিং';
	@override String get bgPadding => 'ব্যাকগ্রাউন্ড প্যাডিং';
	@override String get letterSpacing => 'অক্ষরের ব্যবধান';
	@override String get wordSpacing => 'শব্দের ব্যবধান';
	@override String get hexCodeLabel => 'হেক্স কোড (AARRGGBB)';
	@override String get transEnable => 'অনুবাদ সক্রিয় করুন';
	@override String get transAuto => 'অটো-অনুবাদ';
	@override String get transAutoSubtitle => 'পছন্দের সাবটাইটেল ভাষা না থাকলে অনুবাদ করুন';
	@override String get transStrategy => 'কৌশল';
	@override String get transStrategyBulk => 'বাল্ক (সম্পূর্ণ এপিসোড প্রি-লোড)';
	@override String get transStrategyOnDemand => 'অন-ডিমান্ড (লাইভ অংশ)';
	@override String get transProviderPriority => 'প্রদানকারীর অগ্রাধিকার';
	@override String get transApiKeys => 'API কী';
	@override String transConfigured({required String detail}) => 'কনফিগার করা (${detail})';
	@override String get transSetApiKey => 'API কী সেট করুন';
	@override String get transSetAuthKey => 'অথ কী সেট করুন';
	@override String get transSetApiKeyUrl => 'API কী ও URL সেট করুন';
	@override String get transCalculating => 'হিসাব করা হচ্ছে...';
	@override String get transFreeNoKey => 'বিনামূল্যে (কোনো কী প্রয়োজন নেই)';
	@override String get transKeyMissing => 'কী অনুপস্থিত';
	@override String get transApiKeyLabel => 'API কী';
	@override String get transModelLabel => 'মডেল';
	@override String get transAuthKeyLabel => 'অথ কী';
	@override String get transUseDeepLPro => 'DeepL Pro API ব্যবহার করুন';
	@override String get transBaseUrlLabel => 'বেস URL';
	@override String get transDeleteAllConfirm => 'সংরক্ষিত সব অফলাইন অনুবাদ মুছবেন?';
}

// Path: theme
class _Translations$theme$bn extends Translations$theme$en {
	_Translations$theme$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get effectsSurfaceStyling => 'সারফেস স্টাইলিং';
	@override String get effectsBlendLevel => 'ব্লেন্ড লেভেল';
	@override String get effectsBlendLevelSubtitle => 'রঙ মিশ্রণের তীব্রতা';
	@override String get effectsGradientSurfaces => 'গ্রেডিয়েন্ট সারফেস';
	@override String get effectsDisabledWithPureBlack => 'পিওর ব্ল্যাকের সাথে নিষ্ক্রিয়';
	@override String get effectsGradientSurfacesSubtitle => 'সমতল রঙের পরিবর্তে সূক্ষ্ম গ্রেডিয়েন্ট';
	@override String get effectsGradientShape => 'গ্রেডিয়েন্ট আকৃতি';
	@override String get effectsGradientAngle => 'গ্রেডিয়েন্ট কোণ';
	@override String get effectsGradientPalette => 'গ্রেডিয়েন্ট প্যালেট';
	@override String get effectsGradientIntensity => 'গ্রেডিয়েন্ট তীব্রতা';
	@override String get effectsGradientIntensitySubtitle => 'ব্যাকগ্রাউন্ডের উপর রঙের উজ্জ্বলতা';
	@override String get effectsTextureSection => 'টেক্সচার';
	@override String get effectsNoiseOverlay => 'নয়েজ ওভারলে';
	@override String get effectsNoiseOverlaySubtitle => 'সূক্ষ্ম টেক্সচার্ড গ্রেইন গ্রিড ওভারলে করুন';
	@override String get effectsNoiseIntensity => 'নয়েজ তীব্রতা';
	@override String get effectsNoiseIntensitySubtitle => 'টেক্সচার্ড গ্রেইনের শক্তি';
	@override String get wallpaperCustomTitle => 'কাস্টম ওয়ালপেপার';
	@override String get wallpaperChangeSubtitle => 'কাস্টম ব্যাকগ্রাউন্ড ছবি পরিবর্তন করুন';
	@override String get wallpaperSelectSubtitle => 'একটি কাস্টম ব্যাকগ্রাউন্ড ছবি নির্বাচন করুন';
	@override String get wallpaperCustomizeTitle => 'ওয়ালপেপার কাস্টমাইজ করুন';
	@override String get wallpaperCustomizeSubtitle => 'ব্লার, অস্বচ্ছতা, স্যাচুরেশন ও উজ্জ্বলতা সামঞ্জস্য করুন';
	@override String get wallpaperUseColors => 'ওয়ালপেপারের রঙ ব্যবহার করুন';
	@override String get wallpaperUseColorsSubtitle => 'ওয়ালপেপার থেকে থিমের রঙ তৈরি করুন';
	@override String get wallpaperRemoveTitle => 'ওয়ালপেপার সরান';
	@override String get wallpaperRemoveSubtitle => 'কাস্টম ব্যাকগ্রাউন্ড ছবি মুছুন';
	@override String get wallpaperApplyBtn => 'ওয়ালপেপার প্রয়োগ করুন';
	@override String countThemes({required String count}) => '${count}টি থিম';
	@override String countPalettes({required String count}) => '${count}টি প্যালেট';
}

// Path: onboarding
class _Translations$onboarding$bn extends Translations$onboarding$en {
	_Translations$onboarding$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get skipSetup => 'সেটআপ এড়িয়ে যান';
	@override String get welcomeToShonenX => 'ShonenX-এ স্বাগতম';
	@override String get whatAreYouExploring => 'কী অন্বেষণ করছেন?';
	@override String get community => 'কমিউনিটি';
	@override String get accentPalette => 'অ্যাকসেন্ট প্যালেট';
	@override String get pureBlackAmoled => 'বিশুদ্ধ কালো (AMOLED)';
	@override String get browseThemePresets => 'থিম প্রিসেট ব্রাউজ করুন';
	@override String get navigationShell => 'নেভিগেশন ও শেল';
	@override String get layout => 'লেআউট';
	@override String get style => 'স্টাইল';
	@override String get largeScreenTv => 'বড় স্ক্রিন ও টিভি';
	@override String get experimentalTvUi => 'পরীক্ষামূলক টিভি UI';
	@override String get optimizedForTvDesktopLargeDisplays => 'টিভি, ডেস্কটপ ও বড় ডিসপ্লের জন্য অপ্টিমাইজ করা';
	@override String get cardPresentationStyle => 'কার্ড প্রদর্শনের ধরন';
	@override String get browse => 'ব্রাউজ করুন';
	@override String get homeFeed => 'হোম ফিড';
	@override String get libraryRows => 'লাইব্রেরি সারি';
	@override String get homeDiscovery => 'হোম ও ডিসকভারি';
	@override String get discoveryEngine => 'ডিসকভারি ইঞ্জিন';
	@override String get trackerFeeds => 'ট্র্যাকার ফিড';
	@override String get sourceMode => 'সোর্স মোড';
	@override String get syncSources => 'সিঙ্ক ও সোর্স';
	@override String get extensionsRuntime => 'এক্সটেনশন ও রানটাইম';
	@override String get integrationsAlerts => 'ইন্টিগ্রেশন ও সতর্কতা';
	@override String get connectedForGatewaySync => 'গেটওয়ে সিঙ্কের জন্য সংযুক্ত';
	@override String get autoDetectsRunningDiscordApp => 'চলমান Discord অ্যাপ স্বয়ংক্রিয়ভাবে শনাক্ত করে';
	@override String get tokenSignInIsOptionalOnDesktop => 'ডেস্কটপে টোকেন সাইন-ইন ঐচ্ছিক।';
	@override String get tokenSignIn => 'টোকেন সাইন-ইন';
	@override String get signInWithDiscordToken => 'Discord টোকেন দিয়ে সাইন ইন';
	@override String get presencePrivacy => 'প্রেজেন্স গোপনীয়তা';
	@override String get releaseDownloadAlerts => 'রিলিজ ও ডাউনলোড সতর্কতা';
	@override String get allowNotifications => 'বিজ্ঞপ্তি অনুমতি দিন';
	@override String get exactAlarms => 'নির্ভুল অ্যালার্ম';
	@override String get youReAllSet => 'সব প্রস্তুত';
	@override String get themeMode => 'থিম মোড';
	@override String get presets => 'প্রিসেট';
	@override String get trackers => 'ট্র্যাকারসমূহ';
	@override String get discordRichPresence => 'DISCORD রিচ প্রেজেন্স';
	@override String get discoverStreamReadTrackAnime => 'অ্যানিমে, মাঙ্গা, উপন্যাস, সিনেমা ও টিভি আবিষ্কার, স্ট্রিম, পড়ুন এবং ট্র্যাক করুন।';
	@override String get fineTuneThemeModeAccent => 'থিম মোড, অ্যাকসেন্ট প্যালেট ও বাছাই করা প্রিসেট নিজের মতো সাজান।';
	@override String get deepPitchBlackBackgroundsOled => 'OLED ডিসপ্লের জন্য গভীর কালো ব্যাকগ্রাউন্ড';
	@override String get pickPresetCustomizeHowNavigation => 'একটি প্রিসেট বেছে নিন বা অ্যাপের নেভিগেশন বার ও রেল কাস্টমাইজ করুন।';
	@override String get discoveryRowsLoadDynamicallyActive => 'সক্রিয় এক্সটেনশন থেকে ডিসকভারি সারি গতিশীলভাবে লোড হয়।';
	@override String get chooseMetadataEngineToggleWhich => 'মেটাডেটা ইঞ্জিন বেছে নিন এবং হোম ফিডে কোন সেকশন থাকবে তা ঠিক করুন।';
	@override String get connectTrackingAccountsSetUp => 'ট্র্যাকিং অ্যাকাউন্ট সংযোগ করুন এবং স্ট্রিমিং ও পড়ার জন্য এক্সটেনশন রানটাইম সেটআপ করুন।';
	@override String get getNotifiedExactMinuteNew => 'নতুন পর্ব প্রকাশের সময়ই বিজ্ঞপ্তি পান এবং ব্যাকগ্রাউন্ড ডাউনলোড ট্র্যাক করুন।';
	@override String get shonenxNeedsNotificationAccessKeep => 'আপনাকে আপডেট রাখতে ShonenX-এর বিজ্ঞপ্তির অনুমতি প্রয়োজন।';
	@override String get allowShonenxSchedulePreciseNotifications => 'রিলিজ রিমাইন্ডারের নির্ভুল বিজ্ঞপ্তি নির্ধারণের অনুমতি ShonenX-কে দিন।';
	@override String get everythingConfiguredAlwaysFineTune => 'সবকিছু কনফিগার করা হয়েছে। পরে সেটিংস থেকে পছন্দগুলো ঠিক করতে পারবেন।';
}

// Path: calendar
class _Translations$calendar$bn extends Translations$calendar$en {
	_Translations$calendar$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get filters => 'ফিল্টার';
	@override String get next => 'পরবর্তী';
	@override String get today2 => 'আজ';
	@override String get airing => 'এয়ারিং হচ্ছে';
	@override String get nextWeek => 'পরের সপ্তাহ';
	@override String get previousWeek => 'গত সপ্তাহ';
	@override String get noReleasesScheduled => 'কোনো রিলিজ নির্ধারিত নেই';
	@override String get calendarSource => 'ক্যালেন্ডার উৎস';
	@override String get airingCalendar => 'এয়ারিং ক্যালেন্ডার';
	@override String get thisWeek2 => 'এই সপ্তাহ';
	@override String get hideAired => 'বত্ন করা লুকান';
	@override String get failedToLoadSchedule => 'সূচি লোড ব্যর্থ';
	@override String get noCompatibleMediaTypes => 'কোন সামঞ্জস্যপূর্ণ মিডিয়া ধরন নেই';
	@override String get searchAnimeRelease => 'অ্যানিমে রিলিজ খুঁজুন...';
	@override String get nothingMatchesCurrentFiltersDay => 'আজকের জন্য আপনার বর্তমান ফিল্টারের সাথে কিছু মেলেনি। অন্য দিন চেষ্টা করুন বা ফিল্টার বদলান।';
	@override String get chooseAnotherCalendarProviderEnable => 'অন্য ক্যালেন্ডার প্রদানকারী বাছুন অথবা একটি সাপোর্টেড মিডিয়া ধরন চালু করুন।';
	@override String get countdownNow => 'এখন';
	@override String get countdownAired => 'বত্ন হয়েছে';
	@override String countdownInDays({required Object d}) => '${d} দিনের মধ্যে';
	@override String countdownInHoursMinutes({required Object h, required Object m}) => '${h} ঘণ্টা ${m} মিনিটের মধ্যে';
	@override String countdownInMinutes({required Object m}) => '${m} মিনিটের মধ্যে';
	@override String countdownMinutesAgo({required Object m}) => '${m} মিনিট আগে';
	@override String countdownHoursAgo({required Object h}) => '${h} ঘণ্টা আগে';
}

// Path: comments
class _Translations$comments$bn extends Translations$comments$en {
	_Translations$comments$bn._(TranslationsBn root) : this._root = root, super.internal(root);

	final TranslationsBn _root; // ignore: unused_field

	// Translations
	@override String get loadMore => 'আরও লোড করুন';
	@override String get signIn => 'সাইন ইন';
}

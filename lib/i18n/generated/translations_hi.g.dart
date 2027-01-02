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
class TranslationsHi extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsHi({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.hi,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver);

	/// Metadata for the translations of <hi>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	late final TranslationsHi _root = this; // ignore: unused_field

	@override 
	TranslationsHi $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsHi(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$nav$hi nav = _Translations$nav$hi._(_root);
	@override late final _Translations$common$hi common = _Translations$common$hi._(_root);
	@override late final _Translations$home$hi home = _Translations$home$hi._(_root);
	@override late final _Translations$discovery$hi discovery = _Translations$discovery$hi._(_root);
	@override late final _Translations$details$hi details = _Translations$details$hi._(_root);
	@override late final _Translations$player$hi player = _Translations$player$hi._(_root);
	@override late final _Translations$reader$hi reader = _Translations$reader$hi._(_root);
	@override late final _Translations$library$hi library = _Translations$library$hi._(_root);
	@override late final _Translations$tracking$hi tracking = _Translations$tracking$hi._(_root);
	@override late final _Translations$downloads$hi downloads = _Translations$downloads$hi._(_root);
	@override late final _Translations$settings$hi settings = _Translations$settings$hi._(_root);
	@override late final _Translations$tv$hi tv = _Translations$tv$hi._(_root);
	@override late final _Translations$episodes$hi episodes = _Translations$episodes$hi._(_root);
	@override late final _Translations$chapters$hi chapters = _Translations$chapters$hi._(_root);
	@override late final _Translations$results$hi results = _Translations$results$hi._(_root);
	@override late final _Translations$notifications$hi notifications = _Translations$notifications$hi._(_root);
	@override late final _Translations$items$hi items = _Translations$items$hi._(_root);
	@override late final _Translations$history$hi history = _Translations$history$hi._(_root);
	@override late final _Translations$ui$hi ui = _Translations$ui$hi._(_root);
	@override late final _Translations$about$hi about = _Translations$about$hi._(_root);
	@override late final _Translations$addons$hi addons = _Translations$addons$hi._(_root);
	@override late final _Translations$cache$hi cache = _Translations$cache$hi._(_root);
	@override late final _Translations$content$hi content = _Translations$content$hi._(_root);
	@override late final _Translations$permissions$hi permissions = _Translations$permissions$hi._(_root);
	@override late final _Translations$source$hi source = _Translations$source$hi._(_root);
	@override late final _Translations$updates$hi updates = _Translations$updates$hi._(_root);
	@override late final _Translations$backup$hi backup = _Translations$backup$hi._(_root);
	@override late final _Translations$download$hi download = _Translations$download$hi._(_root);
	@override late final _Translations$security$hi security = _Translations$security$hi._(_root);
	@override late final _Translations$discord$hi discord = _Translations$discord$hi._(_root);
	@override late final _Translations$extensions$hi extensions = _Translations$extensions$hi._(_root);
	@override late final _Translations$troubleshoot$hi troubleshoot = _Translations$troubleshoot$hi._(_root);
	@override late final _Translations$appearance$hi appearance = _Translations$appearance$hi._(_root);
	@override late final _Translations$picker$hi picker = _Translations$picker$hi._(_root);
	@override late final _Translations$card$hi card = _Translations$card$hi._(_root);
	@override late final _Translations$episode$hi episode = _Translations$episode$hi._(_root);
	@override late final _Translations$header$hi header = _Translations$header$hi._(_root);
	@override late final _Translations$presets$hi presets = _Translations$presets$hi._(_root);
	@override late final _Translations$subtitle$hi subtitle = _Translations$subtitle$hi._(_root);
	@override late final _Translations$theme$hi theme = _Translations$theme$hi._(_root);
	@override late final _Translations$onboarding$hi onboarding = _Translations$onboarding$hi._(_root);
	@override late final _Translations$calendar$hi calendar = _Translations$calendar$hi._(_root);
	@override late final _Translations$comments$hi comments = _Translations$comments$hi._(_root);
}

// Path: nav
class _Translations$nav$hi extends Translations$nav$en {
	_Translations$nav$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get home => 'होम';
	@override String get search => 'खोजें';
	@override String get library => 'लाइब्रेरी';
	@override String get downloads => 'डाउनलोड';
	@override String get settings => 'सेटिंग्स';
	@override String get discover => 'डिस्कवर';
	@override String get barStylePreset => 'नेविगेशन बार प्रीसेट';
	@override String get barClassicDesc => 'आधुनिक बैकड्रॉप ब्लर के साथ फ्लोटिंग कंटेनर';
	@override String get barMinimalDesc => 'स्लीक, पारदर्शी फ्लोटिंग ग्लास डॉक स्टाइल';
	@override String get barFrostedDesc => 'अत्यधिक पारदर्शी फ्रॉस्टेड ग्लासमॉर्फिज़्म लेआउट';
	@override String get barMaterialDesc => 'नेविगेशन संकेतक के साथ Material You गोल कैप्सूल';
	@override String get barDockedDesc => 'स्क्रीन के नीचे जुड़ा सॉलिड एज-टू-एज लेआउट';
}

// Path: common
class _Translations$common$hi extends Translations$common$en {
	_Translations$common$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get cancel => 'रद्द करें';
	@override String get save => 'सहेजें';
	@override String get confirm => 'पुष्टि करें';
	@override String get delete => 'हटाएं';
	@override String get retry => 'पुनः प्रयास करें';
	@override String get close => 'बंद करें';
	@override String get done => 'पूर्ण';
	@override String get error => 'त्रुटि';
	@override String get loading => 'लोड हो रहा है...';
	@override String get none => 'कोई नहीं';
	@override String get unknown => 'अज्ञात';
	@override String get search => 'खोजें';
	@override String get filter => 'फ़िल्टर';
	@override String get clear => 'साफ़ करें';
	@override String get back => 'वापस';
	@override String get apply => 'लागू करें';
	@override String get reset => 'रीसेट करें';
	@override String get edit => 'संपादित करें';
	@override String get share => 'साझा करें';
	@override String get copy => 'कॉपी करें';
	@override String get copied => 'क्लिपबोर्ड पर कॉपी किया गया';
	@override String get refresh => 'ताज़ा करें';
	@override String get success => 'सफल';
	@override String get warning => 'चेतावनी';
	@override String get failed => 'विफल';
	@override String get remove => 'हटाएं';
	@override String get all => 'सभी';
	@override String get install => 'इंस्टॉल करें';
	@override String get uninstall => 'अनइंस्टॉल करें';
	@override String get update => 'अपडेट करें';
	@override String get installed => 'इंस्टॉल किया गया';
	@override String get enabled => 'सक्षम';
	@override String get disabled => 'अक्षम';
	@override String get defaultValue => 'डिफ़ॉल्ट';
	@override String get selectAll => 'सभी चुनें';
	@override String get clearAll => 'सब साफ़ करें';
	@override String get resetFilters => 'फ़िल्टर रीसेट करें';
	@override String get viewAll => 'सभी देखें';
	@override String get moreActions => 'और कार्रवाइयाँ';
	@override String get reload => 'फिर लोड करें';
	@override String get openInBrowser => 'ब्राउज़र में खोलें';
	@override String get forward => 'आगे';
	@override String get importFile => 'फ़ाइल आयात करें';
	@override String get importAction => 'आयात करें';
	@override String get exportAction => 'निर्यात करें';
	@override String get dismiss => 'खारिज करें';
	@override String get signIn => 'साइन इन करें';
	@override String get next => 'आगे';
	@override String get previous => 'पिछला';
	@override String get continueAction => 'जारी रखें';
	@override String get skip => 'छोड़ें';
	@override String get noResults => 'कोई परिणाम नहीं मिला';
	@override String get add => 'जोड़ें';
	@override String get more => 'और';
	@override String get options => 'विकल्प';
	@override String get moreOptions => 'और विकल्प';
	@override String get manage => 'प्रबंधित करें';
	@override String get switchAction => 'बदलें';
	@override String get loadMore => 'और लोड करें';
	@override String get resume => 'फिर शुरू करें';
	@override String get setup => 'सेटअप';
	@override String get deleteAll => 'सभी हटाएँ';
	@override String get copyUrl => 'URL कॉपी करें';
	@override String get recheck => 'फिर जाँचें';
	@override String get clearAllLower => 'सब साफ़ करें';
	@override String get resetAll => 'सब रीसेट करें';
	@override String get download => 'डाउनलोड करें';
	@override String get audio => 'ऑडियो';
	@override String get details => 'विवरण';
	@override String get comments => 'टिप्पणियाँ';
	@override String get screenshot => 'स्क्रीनशॉट';
	@override String get logOut => 'लॉग आउट';
	@override String get privacyPolicy => 'गोपनीयता नीति';
	@override String get acceptContinue => 'स्वीकार करें और आगे बढ़ें';
	@override String get notNow => 'अभी नहीं';
	@override String get whyWeNeedThis => 'हमें इसकी ज़रूरत क्यों है?';
}

// Path: home
class _Translations$home$hi extends Translations$home$en {
	_Translations$home$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get continueWatching => 'देखना जारी रखें';
	@override String get continueReading => 'पढ़ना जारी रखें';
	@override String get trendingAnime => 'ट्रेंडिंग एनीमे';
	@override String get trendingManga => 'ट्रेंडिंग मंगा';
	@override String get topRatedAnime => 'शीर्ष रेटेड एनीमे';
	@override String get topRatedManga => 'शीर्ष रेटेड मंगा';
	@override String get popularAnime => 'लोकप्रिय एनीमे';
	@override String get popularManga => 'लोकप्रिय मंगा';
	@override String get airingToday => 'आज प्रसारित हो रहा है';
	@override String get recentlyUpdated => 'हाल ही में अपडेट किया गया';
	@override String get recentEpisodes => 'हाल के एपिसोड';
	@override String get recentChapters => 'हाल के अध्याय';
	@override String get viewAll => 'सभी देखें';
	@override String get goodMorning => 'सुप्रभात';
	@override String get goodAfternoon => 'शुभ दोपहर';
	@override String get goodEvening => 'शुभ संध्या';
	@override String get noActiveSections => 'कोई सक्रिय अनुभाग या स्रोत नहीं';
	@override String get settingsTitle => 'होम सेक्शन';
	@override String get sourceModeActive => 'स्रोत खोज मोड सक्रिय है';
	@override String get sourceModeBannerDesc => 'सामग्री एक्सटेंशन केवल एक ट्रेंडिंग फ़ीड का समर्थन करते हैं। कस्टम श्रेणियां अनलॉक करने के लिए ट्रैकर खोज मोड पर स्विच करें।';
	@override String continueProgressSubtitle({required String mediaType}) => '${mediaType} • प्रगति जारी रखें';
	@override String get autoSource => 'ऑटो स्रोत';
	@override String get addSection => 'अनुभाग जोड़ें';
	@override String get editSection => 'अनुभाग संपादित करें';
	@override String get sectionOptions => 'अनुभाग विकल्प';
	@override String get sectionType => 'अनुभाग प्रकार';
	@override String get discoveryFeed => 'खोज फ़ीड';
	@override String get continueProgress => 'प्रगति जारी रखें';
	@override String get libraryList => 'लाइब्रेरी सूची';
	@override String get allAdded => ' (सभी जोड़े गए)';
	@override String get alreadyAdded => ' (पहले ही जोड़ा गया)';
	@override String get mediaType => 'मीडिया प्रकार';
	@override String get category => 'श्रेणी';
	@override String get categoriesLockedHelper => 'स्रोत खोज मोड में श्रेणियां ट्रेंडिंग पर लॉक हैं।';
	@override String get listToDisplay => 'प्रदर्शित करने के लिए सूची';
	@override String get dataSource => 'डेटा स्रोत';
	@override String get autoDefault => 'ऑटो (डिफ़ॉल्ट)';
	@override String get sectionTitle => 'अनुभाग शीर्षक';
	@override String myStatusPrefix({required String status}) => 'मेरा ${status}';
}

// Path: discovery
class _Translations$discovery$hi extends Translations$discovery$en {
	_Translations$discovery$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get searchHint => 'एनीमे, मंगा, पात्र खोजें...';
	@override String get noResults => 'कोई परिणाम नहीं मिला';
	@override String get genres => 'शैलियां';
	@override String get seasons => 'मौसम';
	@override String get year => 'वर्ष';
	@override String get format => 'प्रारूप';
	@override String get status => 'स्थिति';
	@override String get noSupportedMediaTypes => 'कोई समर्थित मीडिया प्रकार नहीं';
	@override String get enableCompatibleMedia => 'संगत मीडिया प्रकार सक्षम करें या डिस्कवरी प्रदाता बदलें।';
	@override String get failedLoadSearch => 'खोज परिणाम लोड नहीं हो सके';
	@override String get changeMediaType => 'मीडिया प्रकार बदलें';
	@override String get chooseMediaType => 'मीडिया प्रकार चुनें';
	@override String get failedLoadResults => 'परिणाम लोड नहीं हो सके';
	@override String get tryDifferentSearch => 'दूसरा खोज शब्द आज़माएँ या सक्रिय फ़िल्टर हटाएँ।';
	@override String get applyFilters => 'फ़िल्टर लागू करें';
	@override String get switchSource => 'स्रोत बदलें';
	@override String get categories => 'श्रेणियाँ';
}

// Path: details
class _Translations$details$hi extends Translations$details$en {
	_Translations$details$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get episodes => 'एपिसोड';
	@override String get chapters => 'अध्याय';
	@override String get synopsis => 'सारांश';
	@override String get genres => 'शैलियां';
	@override String get status => 'स्थिति';
	@override String get airingDate => 'प्रसारण तिथि';
	@override String get score => 'स्कोर';
	@override String get rank => 'रैंक';
	@override String get studios => 'स्टूडियो';
	@override String get author => 'लेखक';
	@override String get watchNow => 'अभी देखें';
	@override String get readNow => 'अभी पढ़ें';
	@override String get addToLibrary => 'लाइब्रेरी में जोड़ें';
	@override String get inLibrary => 'लाइब्रेरी में सहेजा गया';
	@override String get shareMedia => 'मीडिया साझा करें';
	@override String get characters => 'पात्र';
	@override String get staff => 'स्टाफ';
	@override String get trailers => 'ट्रेलर';
	@override String get relations => 'संबंधित मीडिया';
	@override String get recommendations => 'सिफ़ारिशें';
	@override String get noEpisodesFound => 'इस स्रोत के लिए कोई एपिसोड नहीं मिला';
	@override String get noChaptersFound => 'इस स्रोत के लिए कोई अध्याय नहीं मिला';
	@override String get about => 'विवरण';
	@override String get discussion => 'चर्चा';
	@override String get information => 'जानकारी';
	@override String get studio => 'स्टूडियो';
	@override String get duration => 'अवधि';
	@override String minutes({required int count}) => '${count} मिनट';
	@override String get volumes => 'वॉल्यूम';
	@override String get favorites => 'पसंदीदा';
	@override String get popularity => 'लोकप्रियता';
	@override String get alternativeTitles => 'वैकल्पिक शीर्षक';
	@override String get tags => 'टैग';
	@override String get externalLinks => 'बाहरी लिंक';
	@override String get addTracker => 'ट्रैकर जोड़ें';
	@override String get manageTrackers => 'ट्रैकर प्रबंधित करें';
	@override String get syncError => 'सिंक त्रुटि';
	@override String get manualMatch => 'मैन्युअल मिलान';
	@override String get retrySearch => 'पुनः खोजें';
	@override String get english => 'अंग्रेज़ी';
	@override String get romaji => 'रोमाजी';
	@override String get native => 'मूल भाषा';
	@override String get synonyms => 'समानार्थी';
	@override String get notReleased => 'अभी रिलीज़ नहीं हुआ';
}

// Path: player
class _Translations$player$hi extends Translations$player$en {
	_Translations$player$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get quality => 'गुणवत्ता';
	@override String get server => 'सर्वर';
	@override String get speed => 'गति';
	@override String get audioTrack => 'ऑडियो ट्रैक';
	@override String get subtitleTrack => 'उपशीर्षक';
	@override String get autoPlay => 'ऑटो प्ले';
	@override String get autoSkipIntro => 'इंट्रो छोड़ें';
	@override String get autoSkipOutro => 'आउट्रो छोड़ें';
	@override String get nextEpisode => 'अगला एपिसोड';
	@override String get previousEpisode => 'पिछला एपिसोड';
	@override String get lockControls => 'नियंत्रण लॉक करें';
	@override String get unlockControls => 'नियंत्रण अनलॉक करें';
	@override String get aspectRatio => 'पहलू अनुपात';
	@override String get fitToScreen => 'स्क्रीन में फ़िट करें';
	@override String get playbackError => 'प्लेबैक त्रुटि';
	@override String get sourceUnavailable => 'स्रोत अनुपलब्ध है, कृपया दूसरा सर्वर आज़माएं';
	@override String get buffering => 'बफ़र हो रहा है...';
	@override String get subtitleTranslation => 'उपशीर्षक अनुवाद';
	@override String get subtitleTargetLanguage => 'अनुवाद की भाषा';
	@override String get videoEngineSection => 'वीडियो इंजन और प्राथमिकताएं';
	@override String get mediaKitTitle => 'Media Kit (MPV)';
	@override String get mediaKitSubtitle => 'उन्नत सबटाइटल और शेडर सपोर्ट वाला स्टैंडअलोन प्लेयर इंजन';
	@override String get betterPlayerTitle => 'Better Player (ExoPlayer)';
	@override String get betterPlayerSubtitle => 'आधिकारिक Android नेटिव वीडियो रेंडरिंग इंजन';
	@override String get playbackDefaultsSection => 'प्लेबैक डिफ़ॉल्ट';
	@override String get defaultServerType => 'डिफ़ॉल्ट सर्वर प्रकार (Sub / Dub)';
	@override String get serverAny => 'कोई भी';
	@override String get defaultVideoQuality => 'डिफ़ॉल्ट वीडियो गुणवत्ता';
	@override String get customOption => 'कस्टम...';
	@override String get customVideoQualityTitle => 'कस्टम वीडियो गुणवत्ता';
	@override String get customVideoQualityHint => 'जैसे 4K, 2160p, 1440p, 1080p';
	@override String get defaultAudioLang => 'डिफ़ॉल्ट ऑडियो भाषा';
	@override String get customAudioLangTitle => 'कस्टम ऑडियो भाषा';
	@override String get customAudioLangHint => 'जैसे jpn, eng, spa, de';
	@override String get defaultSubtitleLang => 'डिफ़ॉल्ट सबटाइटल भाषा';
	@override String get customSubtitleLangTitle => 'कस्टम सबटाइटल भाषा';
	@override String get customSubtitleLangHint => 'जैसे eng, spa, ger, ja';
	@override String get autoNextQuickSkipSection => 'ऑटो-नेक्स्ट और त्वरित स्किप';
	@override String get autoSwitchNextEpisode => 'अगले एपिसोड पर ऑटो-स्विच करें';
	@override String get autoSwitchNextEpisodeSubtitle => 'काउंटडाउन या वीडियो समाप्त होने पर अगला एपिसोड स्वचालित रूप से लोड करें';
	@override String get nextEpisodePromptThreshold => 'अगला एपिसोड प्रॉम्प्ट समय';
	@override String secondsBeforeEnd({required String seconds}) => 'समाप्ति से ${seconds} सेकंड पहले';
	@override String get showQuickSkip => 'त्वरित स्किप बटन दिखाएं';
	@override String get showQuickSkipSubtitle => 'प्लेबैक के दौरान त्वरित सीक बटन (+Xs) दिखाएं';
	@override String get quickSkipDuration => 'त्वरित स्किप अवधि';
	@override String get subtitlesGesturesSection => 'सबटाइटल और जेस्चर';
	@override String get subtitlePreferences => 'सबटाइटल प्राथमिकताएं';
	@override String get subtitlePreferencesSubtitle => 'सबटाइटल का रूप और रेंडरिंग इंजन कस्टमाइज़ करें';
	@override String get subtitleTranslationSubtitle => 'AI अनुवाद प्रदाता, API कुंजी और ऑटो-अनुवाद कॉन्फ़िगर करें';
	@override String get gestureArea => 'जेस्चर क्षेत्र';
	@override String get gestureAreaSubtitle => 'वॉल्यूम और ब्राइटनेस के लिए सक्रिय क्षेत्र कस्टमाइज़ करें';
	@override String get enableGestures => 'जेस्चर सक्षम करें';
	@override String get enableGesturesSubtitle => 'सीक करने, वॉल्यूम और ब्राइटनेस बदलने के लिए स्वाइप की अनुमति दें';
	@override String get swapVolumeBrightness => 'वॉल्यूम और ब्राइटनेस स्वैप करें';
	@override String get swapVolumeBrightnessSubtitle => 'बाएं वॉल्यूम और दाएं ब्राइटनेस रखें';
	@override String get pipTitle => 'पिक्चर-इन-पिक्चर';
	@override String get pipBehavior => 'PiP व्यवहार';
	@override String get pauseOnInactive => 'सूचना या कंट्रोल पैनल पर रोकें';
	@override String get pauseOnInactiveSubtitle => 'सूचना या कंट्रोल पैनल नीचे खींचने पर प्लेबैक स्वतः रोकें';
	@override String get playback => 'प्लेबैक';
	@override String get selectQuality => 'गुणवत्ता चुनें';
	@override String get playbackSpeed => 'प्लेबैक गति';
	@override String get videoQuality => 'वीडियो गुणवत्ता';
	@override String get playerSettings => 'प्लेयर सेटिंग्स';
	@override String get keyboardShortcuts => 'कीबोर्ड शॉर्टकट';
	@override String get noServers => 'कोई सर्वर उपलब्ध नहीं';
}

// Path: reader
class _Translations$reader$hi extends Translations$reader$en {
	_Translations$reader$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get mode => 'रीडिंग मोड';
	@override String get modeWebtoon => 'वेबटून';
	@override String get modePaged => 'पृष्ठवार';
	@override String get modeContinuous => 'सतत';
	@override String get readingDirection => 'पढ़ने की दिशा';
	@override String get leftToRight => 'बाएं से दाएं';
	@override String get rightToLeft => 'दाएं से बाएं (मंगा)';
	@override String get vertical => 'लंबवत';
	@override String get backgroundColor => 'पृष्ठभूमि का रंग';
	@override String get fitWidth => 'चौड़ाई में फ़िट करें';
	@override String get fitHeight => 'ऊंचाई में फ़िट करें';
	@override String get zoom => 'ज़ूम';
	@override String pageNumber({required int current, required int total}) => 'पृष्ठ ${current} / ${total}';
	@override String get previousChapter => 'पिछला अध्याय';
	@override String get nextChapter => 'अगला अध्याय';
	@override String get previousPage => 'पिछला पृष्ठ';
	@override String get nextPage => 'अगला पृष्ठ';
	@override String get chaptersList => 'अध्याय सूची';
	@override String get settings => 'रीडर सेटिंग्स';
	@override String get bgBlack => 'काला';
	@override String get bgDarkGrey => 'गहरा स्लेटी';
	@override String get bgWhite => 'सफ़ेद';
	@override String get pageTransition => 'पेज ट्रांज़िशन';
	@override String get controlsBehavior => 'नियंत्रण और व्यवहार';
	@override String get miniStatusPill => 'मिनी स्टेटस पिल';
	@override String get miniStatusPillSubtitle => 'नियंत्रण छिपे होने पर पृष्ठ संख्या और प्रगति दिखाएं';
	@override String get tapToTurnPages => 'पेज पलटने के लिए टैप करें';
	@override String get tapToTurnPagesSubtitle => 'पेज पलटने के लिए किनारों पर और नियंत्रण के लिए बीच में टैप करें';
	@override String get keepScreenAwake => 'स्क्रीन चालू रखें';
	@override String get keepScreenAwakeSubtitle => 'पढ़ते समय स्क्रीन को बंद होने से रोकें';
	@override String get failedLoadChapters => 'अध्याय लोड नहीं हो सके';
	@override String get failedLoadPages => 'पृष्ठ लोड नहीं हो सके';
	@override String get emptyChapter => 'खाली अध्याय';
	@override String get noReadableText => 'पढ़ने योग्य कोई टेक्स्ट नहीं मिला।';
	@override String get autoScroll => 'ऑटो स्क्रॉल';
	@override String get stopAutoScroll => 'ऑटो स्क्रॉल रोकें';
}

// Path: library
class _Translations$library$hi extends Translations$library$en {
	_Translations$library$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get animeTab => 'एनीमे';
	@override String get mangaTab => 'मंगा';
	@override String get empty => 'आपकी लाइब्रेरी खाली है';
	@override String get emptyDescription => 'अपने पसंदीदा एनीमे और मंगा को यहाँ ट्रैक करें';
	@override String get fromLibrary => 'लाइब्रेरी से';
	@override String get cloud => 'क्लाउड लाइब्रेरी';
	@override String get local => 'लोकल लाइब्रेरी';
	@override String get emptyList => 'सूची खाली है';
	@override String get failedLoad => 'लाइब्रेरी लोड नहीं हो सकी';
}

// Path: tracking
class _Translations$tracking$hi extends Translations$tracking$en {
	_Translations$tracking$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get title => 'ट्रैकिंग';
	@override String connectedAs({required String username}) => '${username} के रूप में कनेक्टेड';
	@override String get notConnected => 'कनेक्ट नहीं है';
	@override String get connectAnilist => 'AniList कनेक्ट करें';
	@override String get connectMal => 'MyAnimeList कनेक्ट करें';
	@override String get statusWatching => 'देख रहे हैं';
	@override String get statusReading => 'पढ़ रहे हैं';
	@override String get statusCompleted => 'पूर्ण';
	@override String get statusPlanToWatch => 'देखने की योजना';
	@override String get statusPlanToRead => 'पढ़ने की योजना';
	@override String get statusOnHold => 'रोका गया';
	@override String get statusDropped => 'छोड़ दिया';
	@override String get updateProgress => 'प्रगति अपडेट करें';
	@override String get score => 'स्कोर';
	@override String get syncTitle => 'ट्रैकिंग और सिंक';
	@override String credentialsTitle({required String tracker}) => '${tracker} क्रेडेंशियल';
	@override String get credentialsBody => 'अपना API Client ID और Secret दर्ज करें। यह डिफ़ॉल्ट क्रेडेंशियल को ओवरराइड करता है।\nडिफ़ॉल्ट उपयोग करने के लिए खाली छोड़ें या रीसेट पर क्लिक करें।';
	@override String activeRedirectUri({required String mode}) => 'सक्रिय रीडायरेक्ट URI (${mode} मोड):';
	@override String get clientId => 'क्लाइंट ID';
	@override String get clientSecret => 'क्लाइंट सीक्रेट';
	@override String get leaveEmptyDefault => 'डिफ़ॉल्ट के लिए खाली छोड़ें';
	@override String credentialsResetSnack({required String tracker}) => '${tracker} क्रेडेंशियल डिफ़ॉल्ट पर रीसेट किए गए';
	@override String get oAuthMethod => 'OAuth प्रमाणीकरण विधि';
	@override String get authAuto => 'ऑटो';
	@override String get authBrowser => 'ब्राउज़र';
	@override String get authWebview => 'WebView';
	@override String get syncThreshold => 'सिंक सीमा';
	@override String syncThresholdSubtitle({required String percent}) => '${percent}% देखने के बाद एपिसोड को देखा गया चिह्नित करें';
	@override String get automationSection => 'स्वचालन';
	@override String get autoLink => 'ऑटो-लिंक ट्रैकर्स';
	@override String get autoLinkSubtitle => 'मेल खाने वाली ID मिलने पर सक्रिय ट्रैकर्स के साथ स्वचालित रूप से मैपिंग बनाएं';
	@override String get autoLinkSheetHeading => 'ट्रैकर प्रविष्टियाँ स्वचालित रूप से कनेक्ट करें';
	@override String get autoLinkSheetBody => 'सामान्यतः आपको एनीमे और मंगा को मैन्युअल रूप से लिंक करना होता है। ऑटो-लिंक सक्षम होने पर ShonenX स्वचालित रूप से मैपिंग बनाता है।';
	@override String get autoLinkSheetHighlight => 'यदि कोई मीडिया पहले से आपकी क्लाउड लाइब्रेरी में है, तो उसकी स्थिति और प्रगति तुरंत दिखेगी और अपने आप सिंक होगी।';
	@override String get bestResultsPrefix => 'सर्वोत्तम परिणाम: ';
	@override String get bestResultsBody => 'अपने खोज स्रोत और प्राथमिक ट्रैकर दोनों के लिए एक ही सेवा का उपयोग करें (जैसे AniList + AniList)।';
	@override String get autoLinkFooter => 'अक्षम होने पर, ट्रैकर मैपिंग स्वचालित रूप से नहीं बनेंगी और अनलिंक मीडिया सिंक नहीं होगा।';
	@override String get trackersSection => 'ट्रैकर्स';
	@override String get guest => 'अतिथि';
	@override String get primaryBadge => ' (प्राथमिक)';
	@override String get loggingIn => 'लॉग इन हो रहा है...';
	@override String loggedInAs({required String username}) => '${username} के रूप में लॉग इन';
	@override String get missingApiCreds => 'API क्रेडेंशियल अनुपस्थित हैं';
	@override String get notLoggedIn => 'लॉग इन नहीं है';
	@override String get customApiCredsTooltip => 'कस्टम API क्रेडेंशियल';
	@override String get addCredentials => 'क्रेडेंशियल जोड़ें';
	@override String get login => 'लॉगिन';
	@override String get manageTrackers => 'ट्रैकर प्रबंधित करें';
	@override String get refreshProfile => 'प्रोफ़ाइल रीफ़्रेश करें';
	@override String get saveChanges => 'परिवर्तन सहेजें';
	@override String get about => 'के बारे में';
}

// Path: downloads
class _Translations$downloads$hi extends Translations$downloads$en {
	_Translations$downloads$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get title => 'डाउनलोड';
	@override String get active => 'सक्रिय';
	@override String get completed => 'पूर्ण';
	@override String get pauseAll => 'सभी रोकें';
	@override String get resumeAll => 'सभी पुनः शुरू करें';
	@override String get cancelAll => 'सभी रद्द करें';
	@override String get noDownloads => 'अभी कोई डाउनलोड नहीं है';
	@override String get deleteConfirm => 'क्या आप वाकई इस डाउनलोड को हटाना चाहते हैं?';
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hi'))(count,
		zero: 'कोई डाउनलोड नहीं',
		one: '1 डाउनलोड',
		other: '${count} डाउनलोड',
	);
	@override String get queue => 'कतार';
	@override String get offlineFiles => 'ऑफलाइन फ़ाइलें';
	@override String get queueEmpty => 'कतार खाली है';
	@override String get queueEmptySubtitle => 'सक्रिय डाउनलोड यहाँ दिखाई देंगे';
	@override String get clearCompleted => 'पूरे हुए हटाएँ';
	@override String get failedLoadQueue => 'डाउनलोड कतार लोड नहीं हो सकी';
	@override String get noFiles => 'कोई डाउनलोड की गई फ़ाइल नहीं';
	@override String get noMatchingFiles => 'कोई मेल खाता डाउनलोड नहीं';
	@override String get deleteFolder => 'फ़ोल्डर हटाएँ';
	@override String get emptyFolder => 'फ़ोल्डर खाली है';
	@override String get batchDownload => 'बैच डाउनलोड';
	@override String get downloadChapter => 'अध्याय डाउनलोड करें';
	@override String get downloadStarted => 'डाउनलोड शुरू हुआ';
	@override String get deleteDownload => 'डाउनलोड हटाएँ';
	@override String get downloadedFilesSubtitle => 'डाउनलोड किए गए एपिसोड और अध्याय यहाँ दिखेंगे।';
	@override String get couldNotLoadFiles => 'डाउनलोड की गई फ़ाइलें लोड नहीं हो सकीं';
}

// Path: settings
class _Translations$settings$hi extends Translations$settings$en {
	_Translations$settings$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get title => 'सेटिंग्स';
	@override String get general => 'सामान्य';
	@override String get appearance => 'दिखावट';
	@override String get appearanceSubtitle => 'थीम, शुद्ध काला, एक्सेंट रंग';
	@override String get player => 'प्लेयर';
	@override String get playerSubtitle => 'इशारे, डिफ़ॉल्ट गुणवत्ता, स्किप';
	@override String get reader => 'रीडर';
	@override String get readerSubtitle => 'रीडिंग मोड, बैकग्राउंड, स्केल';
	@override String get extensions => 'एक्सटेंशन';
	@override String get extensionsSubtitle => 'बाहरी रनटाइम इंजन और स्रोत';
	@override String get addons => 'ऐड-ऑन';
	@override String get addonsSubtitle => 'टोरेंट इंजन और स्ट्रीमिंग सहायक';
	@override String get downloads => 'डाउनलोड';
	@override String get downloadsSubtitle => 'डाउनलोड स्थान, फ़ाइल नामकरण';
	@override String get content => 'सामग्री';
	@override String get contentSubtitle => 'सामग्री फ़िल्टर, 18+ सामग्री';
	@override String get security => 'सुरक्षा और गोपनीयता';
	@override String get securitySubtitle => 'पिन लॉक, बायोमेट्रिक्स, सुरक्षा';
	@override String get tracking => 'ट्रैकिंग';
	@override String get trackingSubtitle => 'AniList, MyAnimeList कनेक्शन';
	@override String get backup => 'बैकअप और पुनर्स्थापना';
	@override String get backupSubtitle => 'अपना डेटा निर्यात या आयात करें';
	@override String get ui => 'यूआई';
	@override String get uiSubtitle => 'कार्ड शैलियाँ, लेआउट';
	@override String get home => 'होम स्क्रीन';
	@override String get homeSubtitle => 'होम स्क्रीन सेटिंग्स और अनुभाग';
	@override String get notifications => 'सूचनाएं';
	@override String get notificationsSubtitle => 'सक्रिय सदस्यताएँ और अनुस्मारक प्रबंधित करें';
	@override String get cache => 'कैश प्रबंधक';
	@override String get cacheSubtitle => 'कैश और थंबनेल साफ़ करें';
	@override String get updates => 'अपडेट';
	@override String get updatesSubtitle => 'अपडेट और रिलीज़ जांचें';
	@override String get about => 'के बारे में';
	@override String get aboutSubtitle => 'संस्करण, डेवलपर और लिंक';
	@override String get discordRpc => 'Discord RPC';
	@override String get discordRpcSubtitle => 'डिस्कॉर्ड पर उपस्थिति स्थिति भेजें';
	@override String get troubleshoot => 'समस्या निवारण';
	@override String get troubleshootSubtitle => 'लापता एपिसोड और लिंक की मरम्मत करें';
	@override String get debug => 'डीबग';
	@override String get debugSubtitle => 'सूचनाएं और यूआई घटक जांचें';
	@override String get logs => 'लॉग';
	@override String get logsSubtitle => 'ऐप लॉग देखें और कॉपी करें';
	@override String get permissions => 'अनुमतियाँ';
	@override String get permissionsSubtitle => 'ऐप अनुमतियाँ प्रबंधित करें';
	@override String get support => 'समर्थन';
	@override String get dataSync => 'डेटा और सिंक';
	@override String get misc => 'विविध';
	@override String get integrations => 'एकीकरण';
	@override String get advanced => 'उन्नत';
	@override String get language => 'भाषा';
	@override String get languageSubtitle => 'एप्लिकेशन की भाषा चुनें (हिन्दी)';
	@override String get systemDefault => 'सिस्टम डिफ़ॉल्ट';
	@override String get themeMode => 'थीम मोड';
	@override String get themeSystem => 'सिस्टम';
	@override String get themeLight => 'हल्का';
	@override String get themeDark => 'गहरा';
	@override String get amoled => 'AMOLED (शुद्ध काला)';
	@override String get dynamicColor => 'डायनामिक रंग';
	@override String get accentColor => 'एक्सेंट रंग';
	@override String get uiScaling => 'यूआई पैमाना';
	@override String get roundness => 'कोने की गोलाई';
	@override String get adultContent => '18+ वयस्क सामग्री';
	@override String get titleLanguage => 'पसंदीदा शीर्षक भाषा';
	@override String get clearCache => 'कैश साफ़ करें';
	@override String get cacheCleared => 'कैश सफलतापूर्वक साफ़ किया गया';
	@override String get checkUpdates => 'अपडेट के लिए जांचें';
	@override String version({required String version}) => 'संस्करण ${version}';
	@override String get themes => 'थीम्स';
	@override String get effects => 'प्रभाव';
	@override String get wallpaper => 'वॉलपेपर';
	@override String get resetDefaults => 'डिफ़ॉल्ट पर रीसेट करें';
	@override String get themeResetSuccess => 'थीम सेटिंग्स डिफ़ॉल्ट पर रीसेट की गईं';
	@override String get mode => 'मोड';
	@override String get display => 'डिस्प्ले';
	@override String get storage => 'स्टोरेज';
	@override String get location => 'डाउनलोड स्थान';
	@override String get filters => 'फ़िल्टर';
	@override String get safe => 'सुरक्षित';
	@override String get mixed => 'मिश्रित';
	@override String get adultOnly => 'केवल 18+';
	@override String get links => 'लिंक्स';
	@override String get reportIssue => 'समस्या की रिपोर्ट करें';
	@override String get developer => 'डेवलपर';
	@override String get contributors => 'योगदानकर्ता';
	@override String get maxCacheSize => 'अधिकतम कैश आकार';
	@override String get clearEntireCache => 'संपूर्ण कैश साफ़ करें';
	@override String get supportDevelopment => 'विकास को समर्थन दें';
	@override String get supportDevelopmentSubtitle => 'परियोजना को जीवित और विज्ञापन-मुक्त रखने के लिए मुझे एक कॉफ़ी खरीदें!';
	@override String get info => 'जानकारी';
	@override String get customize => 'कस्टमाइज़ करें';
	@override String get advancedSettings => 'सेटिंग्स';
	@override String get colorSource => 'रंग स्रोत';
	@override String get colorSourceDynamicNote => 'रंग योजना डायनामिक रंग द्वारा प्रबंधित है।';
	@override String get colorTweaks => 'रंग समायोजन';
	@override String get dynamicColorSubtitle => 'वॉलपेपर के रंगों का उपयोग करता है';
	@override String get amoledSubtitle => 'OLED स्क्रीन पर बैटरी बचाता है';
	@override String get amoledDisabledWithWallpaper => 'बैकग्राउंड छवि सेट होने पर अक्षम';
	@override String get themeVariantTitle => 'रंग मिश्रण';
	@override String get themeVariantSubtitle => 'सिस्टम के रंग पैलेट में कैसे मिलाए जाते हैं';
	@override String get themeStyle => 'रंग मिश्रण शैली';
	@override String get swapColors => 'रंग बदलें';
	@override String get swapColorsSubtitle => 'प्राथमिक और द्वितीयक रंग बदलें';
	@override String get presets => 'प्रिसेट';
	@override String get themePresetsTitle => 'थीम प्रिसेट और गैलरी';
	@override String get themePresetsSubtitle => 'थीम देखें और JSON प्रिसेट आयात/निर्यात करें';
	@override String get exclusiveThemes => 'विशेष थीम';
	@override String get standardSchemes => 'मानक रंग योजनाएँ';
	@override String get exclusiveSchemes => 'विशेष रंग योजनाएँ';
	@override String get topGeneratedSchemes => 'शीर्ष उत्पन्न योजनाएँ';
	@override String get followSystemLanguage => 'डिवाइस की सिस्टम भाषा का उपयोग करें';
	@override String translationCoverage({required Object percent, required Object translated, required Object total}) => '${percent}% अनुवादित · ${translated}/${total}';
	@override String get translationCoverageNote => 'पंजीकृत इंटरफ़ेस टेक्स्ट का कवरेज। अनुपलब्ध अनुवाद अंग्रेज़ी में दिखते हैं। कुछ स्क्रीन में अभी भी अनुवाद न किया गया टेक्स्ट हो सकता है।';
	@override String get immersiveMode => 'इमर्सिव मोड';
	@override String get shellCustomizer => 'इंटरफ़ेस कस्टमाइज़र';
	@override String get style => 'स्टाइल';
	@override String get layout => 'लेआउट';
	@override String get lineHeight => 'लाइन ऊंचाई';
}

// Path: tv
class _Translations$tv$hi extends Translations$tv$en {
	_Translations$tv$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get title => 'ShonenX टीवी';
	@override String get home => 'होम';
	@override String get discover => 'डिस्कवर';
	@override String get library => 'लाइब्रेरी';
	@override String get settings => 'सेटिंग्स';
}

// Path: episodes
class _Translations$episodes$hi extends Translations$episodes$en {
	_Translations$episodes$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hi'))(count,
		zero: 'कोई एपिसोड नहीं',
		one: '1 एपिसोड',
		other: '${count} एपिसोड',
	);
}

// Path: chapters
class _Translations$chapters$hi extends Translations$chapters$en {
	_Translations$chapters$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hi'))(count,
		zero: 'कोई अध्याय नहीं',
		one: '1 अध्याय',
		other: '${count} अध्याय',
	);
}

// Path: results
class _Translations$results$hi extends Translations$results$en {
	_Translations$results$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hi'))(count,
		zero: 'कोई परिणाम नहीं',
		one: '1 परिणाम',
		other: '${count} परिणाम',
	);
}

// Path: notifications
class _Translations$notifications$hi extends Translations$notifications$en {
	_Translations$notifications$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hi'))(count,
		zero: 'कोई सूचना नहीं',
		one: '1 सूचना',
		other: '${count} सूचनाएं',
	);
	@override String get manageTitle => 'एनीमे सूचनाएं प्रबंधित करें';
	@override String get emptyTitle => 'अभी तक कोई सब्सक्रिप्शन नहीं';
	@override String get emptySubtitle => 'आप एनीमे विवरण पृष्ठ से सीधे आगामी एपिसोड की सूचनाएं सक्षम कर सकते हैं।';
	@override String get upcoming => 'आगामी';
	@override String get allSubscriptions => 'सभी सब्सक्रिप्शन';
	@override String get followingSeason => 'पूरा सीज़न फ़ॉलो किया जा रहा है';
	@override String get followingNextEp => 'अगला एपिसोड फ़ॉलो किया जा रहा है';
	@override String nextReminder({required String time}) => 'अगला रिमाइंडर: ${time}';
}

// Path: items
class _Translations$items$hi extends Translations$items$en {
	_Translations$items$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String selected({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hi'))(count,
		one: '1 आइटम चयनित',
		other: '${count} आइटम चयनित',
	);
}

// Path: history
class _Translations$history$hi extends Translations$history$en {
	_Translations$history$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get searchHint => 'इतिहास खोजें...';
	@override String get empty => 'कोई इतिहास नहीं मिला';
	@override String get selectItems => 'आइटम चुनें';
	@override String get selectAll => 'सभी चुनें';
	@override String get deselectAll => 'सभी अचयनित करें';
	@override String get pickUpWhereYouLeftOff => 'जहाँ छोड़ा था वहीं से शुरू करें';
	@override String get selectItemsToDelete => 'हटाने के लिए आइटम चुनें';
	@override String get deleteSelected => 'चुने हुए हटाएं';
	@override String get cancelSelection => 'चयन रद्द करें';
	@override String deletedCount({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hi'))(count,
		one: 'इतिहास से 1 आइटम हटा दिया गया',
		other: 'इतिहास से ${count} आइटम हटा दिए गए',
	);
	@override String get removed => 'इतिहास से हटाया गया';
	@override String get openDetails => 'विवरण देखें (चलाएं नहीं)';
	@override String get failedLoad => 'इतिहास लोड नहीं हो सका';
	@override String get noMatchingItems => 'कोई मेल खाता इतिहास आइटम नहीं';
}

// Path: ui
class _Translations$ui$hi extends Translations$ui$en {
	_Translations$ui$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get settingsExperimental => 'प्रयोगात्मक';
	@override String get settingsLayoutMotion => 'लेआउट और गति';
	@override String get settingsLayoutMotionSubtitle => 'वैश्विक आकार और शीट गति — थीम के रंग \'दिखावट\' में हैं';
	@override String get settingsHomeScreen => 'होम स्क्रीन';
	@override String get settingsMediaCards => 'मीडिया कार्ड';
	@override String get settingsEpisodes => 'एपिसोड';
	@override String get settingsNavigationBar => 'नेविगेशन बार';
	@override String get settingsExperimentalTvTitle => 'प्रयोगात्मक टीवी / नया इंटरफ़ेस';
	@override String get settingsExperimentalTvSubtitle => 'D-pad, रिमोट और कीबोर्ड नेविगेशन के लिए बनाया गया एक सिनेमाई, स्थानिक इंटरफ़ेस';
	@override String get settingsSizingTitle => 'आकार और कोने';
	@override String get settingsSizingSubtitle => 'कोने की त्रिज्या, विजेट स्केल और टेक्स्ट स्केल समायोजित करें';
	@override String get settingsSheetPhysicsTitle => 'शीट भौतिकी';
	@override String get settingsSheetPhysicsSubtitle => 'निचली शीट की गति भौतिकी समायोजित करें';
	@override String get settingsSheetPhysicsHammer => 'हथौड़ा';
	@override String get settingsSheetPhysicsSlideUp => 'ऊपर की ओर स्लाइड';
	@override String get settingsHeaderStyleTitle => 'हेडर स्टाइल';
	@override String get settingsHeaderStyleSubtitle => 'होम हेडर का लेआउट चुनें';
	@override String get settingsCardStyleTitle => 'कार्ड स्टाइल';
	@override String get settingsCardStyleSubtitle => 'होम और खोज पर मीडिया कार्डों की शैली';
	@override String get settingsContinueWatchingTitle => 'देखना जारी रखें शैली';
	@override String get settingsContinueWatchingSubtitle => 'देखना जारी रखें पंक्ति के कार्डों की शैली';
	@override String get settingsContinueReadingTitle => 'पढ़ना जारी रखें शैली';
	@override String get settingsContinueReadingSubtitle => 'पढ़ना जारी रखें पंक्ति के कार्डों की शैली';
	@override String get settingsEpisodeViewTitle => 'एपिसोड / अध्याय लेआउट';
	@override String get settingsEpisodeViewSubtitle => 'एपिसोड सूचियों के लिए डिफ़ॉल्ट दृश्य मोड';
	@override String get settingsNavBarTitle => 'नेविगेशन बार स्टाइल';
	@override String get settingsNavBarSubtitle => 'निचली नेविगेशन बार की शैली';
}

// Path: about
class _Translations$about$hi extends Translations$about$en {
	_Translations$about$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get checkUpdatesSubtitle => 'अपडेट सेटिंग्स और प्री-रिलीज़ विकल्प';
	@override String get githubSubtitle => 'सोर्स कोड और रिलीज़';
	@override String get discordSubtitle => 'समुदाय से जुड़ें';
	@override String get reportIssueSubtitle => 'कोई बग मिला? हमें बताएं';
	@override String get loadingContributors => 'योगदानकर्ता लोड हो रहे हैं...';
	@override String get failedContributors => 'योगदानकर्ता लोड करने में विफल';
	@override String contributionsCount({required String count}) => '${count} योगदान';
}

// Path: addons
class _Translations$addons$hi extends Translations$addons$en {
	_Translations$addons$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get updatesAvailable => 'ऐडऑन के लिए अपडेट उपलब्ध हैं।';
	@override String get upToDate => 'सभी ऐडऑन अप टू डेट हैं।';
	@override String checkFailed({required String error}) => 'अपडेट जांचने में विफल: ${error}';
	@override String get downloadInProgress => 'डाउनलोड जारी है...';
	@override String installFailed({required String name, required String error}) => '${name} इंस्टॉल करने में विफल: ${error}';
	@override String updateAvailableDialog({required String name}) => '${name} के लिए एक अपडेट उपलब्ध है।';
	@override String installedActiveDialog({required String name}) => '${name} इंस्टॉल और सक्रिय है।';
	@override String get actionUpdate => 'अपडेट करें';
	@override String get actionUninstall => 'अनइंस्टॉल करें';
	@override String get actionInstall => 'इंस्टॉल करें';
	@override String get actionInstalled => 'इंस्टॉल किया गया';
	@override String updateFailed({required String name, required String error}) => '${name} अपडेट करने में विफल: ${error}';
	@override String uninstalled({required String name}) => '${name} अनइंस्टॉल हो गया';
	@override String uninstallFailed({required String name, required String error}) => '${name} अनइंस्टॉल करने में विफल: ${error}';
	@override String get availableSection => 'उपलब्ध ऐडऑन';
	@override String get noneRegistered => 'कोई ऐडऑन पंजीकृत नहीं है।';
	@override String get maintenanceSection => 'रखरखाव';
	@override String get checkUpdatesSubtitle => 'इंस्टॉल किए गए ऐडऑन के नए संस्करण खोजें';
}

// Path: cache
class _Translations$cache$hi extends Translations$cache$en {
	_Translations$cache$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get storageUsage => 'स्टोरेज उपयोग';
	@override String usedOutOf({required String total, required String used}) => '${total} में से ${used} MB उपयोग किया गया';
	@override String get isarActive => 'Isar डेटाबेस स्टोरेज सक्रिय है';
	@override String get sectionTitle => 'कैशिंग सेटिंग्स';
	@override String get enableHttp => 'HTTP कैशिंग सक्षम करें';
	@override String get enableHttpSubtitle => 'पेज तेज़ी से लोड करने और डेटा बचाने के लिए नेटवर्क प्रतिक्रियाएं कैश करें।';
	@override String get bypassTitle => 'कैश बायपास करें (फ़ोर्स रिफ़्रेश)';
	@override String get bypassSubtitle => 'कैश किए गए परिणामों को छोड़कर सीधे नेटवर्क से डेटा लाता है।';
	@override String get globalActions => 'ग्लोबल कार्रवाइयां';
	@override String get clearEntireSubtitle => 'सभी कैश की गई फ़ाइलें और नेटवर्क लॉग हटाएं।';
}

// Path: content
class _Translations$content$hi extends Translations$content$en {
	_Translations$content$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get episodeMetadata => 'एपिसोड मेटाडेटा';
	@override String get episodeMetadataProvider => 'एपिसोड मेटाडेटा प्रदाता';
	@override String get availableProviders => 'उपलब्ध प्रदाता';
	@override String get availableProvidersSubtitle => 'चुनें कि कौन सा प्रदाता एपिसोड शीर्षक और थंबनेल समृद्ध करेगा।';
	@override String get providerAutoTitle => 'ऑटो (अनुशंसित)';
	@override String get providerTenraiSubtitle => 'MyAnimeList से आधिकारिक शीर्षक, प्रसारण तिथियां और थंबनेल';
	@override String get providerKitsuSubtitle => 'कम्युनिटी शीर्षक, सारांश और प्रीव्यू थंबनेल';
	@override String get providerAnizipSubtitle => 'AniList / MAL से तेज़ शीर्षक और सारांश';
	@override String get providerDisabled => 'अक्षम';
	@override String get providerDisabledSubtitle => 'बाहरी मेटाडेटा के बिना कच्चे स्ट्रीम शीर्षक';
}

// Path: permissions
class _Translations$permissions$hi extends Translations$permissions$en {
	_Translations$permissions$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get systemSection => 'सिस्टम अनुमतियाँ';
	@override String get checking => 'जाँच हो रही है...';
	@override String get granted => 'अनुमत';
	@override String get denied => 'अस्वीकृत';
	@override String get deniedLocked => 'अस्वीकृत (लॉक)';
	@override String get restricted => 'प्रतिबंधित';
	@override String get notifSubtitle => 'पुश सूचनाएं और एपिसोड रिलीज़ रिमाइंडर';
	@override String get batteryTitle => 'बैटरी अनुकूलन अनदेखा करें';
	@override String get batterySubtitle => 'ऐप बैकग्राउंड में होने पर भी डाउनलोड चालू रखें';
	@override String get exactAlarmsTitle => 'सटीक अलार्म (Android 12+)';
	@override String get exactAlarmsSubtitle => 'सिस्टम देरी के बिना सटीक प्रसारण रिमाइंडर शेड्यूल करें';
	@override String get storageLegacyTitle => 'स्टोरेज (Android 10 और नीचे)';
	@override String get storageLegacySubtitle => 'पुराने Android संस्करणों पर डाउनलोड सहेजें';
	@override String get manageStorageTitle => 'बाहरी स्टोरेज प्रबंधित करें (Android 11+)';
	@override String get manageStorageSubtitle => 'डिवाइस पर कस्टम फ़ोल्डर में डाउनलोड सहेजें';
	@override String get permanentlyDeniedNote => 'यदि कोई अनुमति स्थायी रूप से अस्वीकृत है, तो उस पर टैप करने से ऐप सेटिंग्स खुलेंगी जहाँ आप इसे मैन्युअल रूप से दे सकते हैं।';
}

// Path: source
class _Translations$source$hi extends Translations$source$en {
	_Translations$source$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String settingsTitle({required String name}) => '${name} सेटिंग्स';
	@override String get settingsCfInactive => 'निष्क्रिय (इन-ऐप Cloudflare बायपास सक्षम है)';
	@override String get settingsDefault => 'डिफ़ॉल्ट';
	@override String get settingsCfDisableHint => 'कस्टम प्रॉक्सी उपयोग करने के लिए "इन-ऐप Cloudflare बायपास" अक्षम करें।';
	@override String get settingsMinOneOption => 'कम से कम एक विकल्प चुना जाना चाहिए।';
	@override String get noSources => 'कोई स्रोत उपलब्ध नहीं';
	@override String get switchSource => 'स्रोत बदलें';
	@override String get changeSource => 'स्रोत बदलें';
	@override String get fixMatch => 'मिलान ठीक करें';
	@override String get noMatches => 'कोई मिलान नहीं मिला।';
	@override String get unableOpenWebsite => 'वेबसाइट नहीं खुल सकी';
	@override String get retrySource => 'स्रोत फिर आज़माएँ';
	@override String get searchSource => 'स्रोत में खोजें';
	@override String get failedLoadSources => 'स्रोत लोड नहीं हो सके';
	@override String get selectSource => 'स्रोत चुनें';
	@override String get selectSources => 'स्रोत चुनें';
	@override String get loadingSources => 'स्रोत लोड हो रहे हैं...';
	@override String get searchSources => 'स्रोत खोजें...';
}

// Path: updates
class _Translations$updates$hi extends Translations$updates$en {
	_Translations$updates$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get latestVersion => 'आप नवीनतम संस्करण का उपयोग कर रहे हैं!';
	@override String get linuxSection => 'Linux इंस्टॉलेशन और अपडेटर';
	@override String get linuxOpenTitle => 'Linux अपडेट मैनेजर खोलें';
	@override String get linuxOpenSubtitle => 'इंटरैक्टिव इंस्टॉलर, कस्टम रेपो/आइकन कॉन्फ़िग और लाइव टर्मिनल आउटपुट';
	@override String get checkNow => 'अभी जांचें';
	@override String get checkNowSubtitle => 'सीधे GitHub से नवीनतम रिलीज़ प्राप्त करें';
	@override String get checkButton => 'जांचें';
	@override String get preferences => 'प्राथमिकताएं';
	@override String get includePrerelease => 'प्री-रिलीज़ शामिल करें';
	@override String get includePrereleaseSubtitle => 'GitHub पर प्री-रिलीज़ के रूप में चिह्नित शुरुआती बिल्ड प्राप्त करें';
	@override String get autoCheck => 'स्टार्टअप पर ऑटो जांचें';
	@override String get autoCheckSubtitle => 'ऐप लॉन्च होने पर स्वचालित रूप से अपडेट जांचें';
	@override String get browseReleases => 'रिलीज़ ब्राउज़ करें';
	@override String get browseReleasesSubtitle => 'पूरा चेंजलॉग और डाउनलोड विकल्प देखने के लिए रिलीज़ पर टैप करें';
	@override String get loadFailed => 'रिलीज़ लोड करने में विफल।';
	@override String get noneFound => 'कोई रिलीज़ नहीं मिली।';
}

// Path: backup
class _Translations$backup$hi extends Translations$backup$en {
	_Translations$backup$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get selectAtLeastOne => 'निर्यात करने के लिए कम से कम एक श्रेणी चुनें';
	@override String get saveDialogTitle => 'बैकअप सहेजें';
	@override String get saved => 'बैकअप सहेजा गया';
	@override String exportFailed({required String error}) => 'निर्यात विफल: ${error}';
	@override String get fileEmpty => 'बैकअप फ़ाइल खाली है';
	@override String get noValidData => 'फ़ाइल में कोई मान्य बैकअप डेटा नहीं मिला';
	@override String invalidFile({required String error}) => 'अमान्य बैकअप फ़ाइल: ${error}';
	@override String get restoreSection => 'पुनर्स्थापित करें';
	@override String get restoreSectionSubtitle => 'पहले निर्यात की गई बैकअप फ़ाइल से डेटा आयात करें';
	@override String get restoreFromFile => 'फ़ाइल से पुनर्स्थापित करें';
	@override String get restoreFromFileSubtitle => 'जांचने और पुनर्स्थापित करने के लिए .json बैकअप फ़ाइल चुनें';
	@override String get exportSection => 'निर्यात करें';
	@override String get exportSectionSubtitle => 'चुनें कि आपकी बैकअप फ़ाइल में क्या शामिल हो';
	@override String localRecordsCount({required String count}) => '${count} स्थानीय रिकॉर्ड';
	@override String get exporting => 'निर्यात हो रहा है…';
	@override String get saveBackup => 'बैकअप सहेजें';
	@override String get shareBackup => 'बैकअप साझा करें';
	@override String get importPreviewTitle => 'आयात पूर्वावलोकन';
	@override String get restoredSuccess => 'बैकअप सफलतापूर्वक पुनर्स्थापित हुआ';
	@override String importFailed({required String error}) => 'आयात विफल: ${error}';
	@override String get importWarning => 'आयात करने से चयनित श्रेणियों का मौजूदा डेटा बदल जाएगा।';
	@override String get categoriesSection => 'श्रेणियाँ';
	@override String get confirmImport => 'आयात की पुष्टि करें';
	@override String get importing => 'आयात हो रहा है…';
	@override String categoriesSelected({required String count}) => '${count} श्रेणियाँ चयनित';
	@override String itemsReplace({required String incoming, required String existing}) => '${incoming} आइटम → मौजूदा ${existing} को बदलेगा';
	@override String itemsCount({required String count}) => '${count} आइटम';
}

// Path: download
class _Translations$download$hi extends Translations$download$en {
	_Translations$download$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get organizationSection => 'व्यवस्थित करें';
	@override String get createSubfolders => 'एनीमे फ़ोल्डर बनाएं';
	@override String get createSubfoldersSubtitle => 'एपिसोड को एनीमे के नाम वाले फ़ोल्डर में समूहित करता है';
	@override String get fileNameFormat => 'फ़ाइल नाम प्रारूप';
	@override String previewFormat({required String preview}) => '↳ पूर्वावलोकन: ${preview}';
	@override String get networkSection => 'नेटवर्क और एकीकरण';
	@override String get wifiOnly => 'केवल Wi-Fi पर डाउनलोड करें';
	@override String get wifiOnlySubtitle => 'मोबाइल डेटा से कनेक्ट होने पर डाउनलोड रोकें';
	@override String get useOneDm => 'बाहरी डाउनलोडर उपयोग करें (1DM)';
	@override String get useOneDmSubtitle => 'बिल्ट-इन इंजन के बजाय बाहरी ऐप्स पर लिंक भेजें';
	@override String get oneDmNotInstalled => 'आपके डिवाइस पर 1DM इंस्टॉल नहीं है। Android के लिए तेज़ मल्टी-थ्रेडेड डाउनलोडर।';
	@override String get whatIsOneDm => '1DM क्या है?';
	@override String get aboutOneDmTitle => '1DM डाउनलोडर के बारे में';
	@override String get aboutOneDmBody => '1DM Android के लिए एक लोकप्रिय डाउनलोड मैनेजर ऐप है। यह 32 समानांतर कनेक्शन, बैकग्राउंड डाउनलोड और स्मार्ट एरर रिकवरी का समर्थन करता है।\n\nयदि इंस्टॉल हो, तो ShonenX सीधे 1DM को डाउनलोड लिंक भेज सकता है।';
	@override String get getOnPlayStore => 'Play Store से प्राप्त करें';
	@override String get performanceSection => 'प्रदर्शन सुधार';
	@override String get maxQueue => 'अधिकतम कतार (एक साथ डाउनलोड)';
	@override String get maxQueueSubtitle => 'एक समय में अधिकतम सक्रिय डाउनलोड';
	@override String get maxSegments => 'अधिकतम समानांतर सेगमेंट (HLS)';
	@override String get maxSegmentsSubtitle => 'स्ट्रीम सेगमेंट के लिए समानांतर थ्रेड्स';
	@override String get remuxerPref => 'HLS रीमक्सर प्राथमिकता';
	@override String get locationChanged => 'डाउनलोड स्थान सफलतापूर्वक बदला गया।';
	@override String get reviewFilesTitle => 'स्थानांतरित करने के लिए फ़ाइलों की समीक्षा करें';
	@override String movingTo({required String path}) => 'यहाँ ले जाया जा रहा है:\n${path}';
	@override String selectedOfTotal({required String total, required String selected}) => '${total} में से ${selected} चयनित';
	@override String movedFiles({required String count}) => '${count} फ़ाइलें स्थानांतरित की गईं और स्थान अपडेट किया गया।';
	@override String moveSelectedBtn({required String count}) => 'चयनित (${count}) ले जाएं और स्थान बदलें';
	@override String get changedLocationOnly => 'फ़ाइलों को ले जाए बिना स्थान बदला गया।';
	@override String get changeLocationOnlyBtn => 'केवल स्थान बदलें (कुछ भी न ले जाएं)';
}

// Path: security
class _Translations$security$hi extends Translations$security$en {
	_Translations$security$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get appLockActive => 'ऐप लॉक सक्रिय है';
	@override String get appLockDisabled => 'ऐप लॉक अक्षम है';
	@override String get protectedPinBio => 'PIN और बायोमेट्रिक्स से सुरक्षित';
	@override String get protectedPin => '4-अंकीय PIN से सुरक्षित';
	@override String get setupPinPrompt => 'अपने डेटा की सुरक्षा के लिए PIN सेट करें।';
	@override String get appLockSection => 'ऐप लॉक';
	@override String get enableAppLock => 'ऐप लॉक सक्षम करें';
	@override String get enableAppLockSubtitle => 'ShonenX खोलने के लिए प्रमाणीकरण आवश्यक';
	@override String get disableAppLock => 'ऐप लॉक अक्षम करें';
	@override String get disableAppLockSubtitle => 'ऐप लॉक बंद करने के लिए अपना PIN दर्ज करें';
	@override String get changePin => 'PIN बदलें';
	@override String get changePinSubtitle => 'अपना 4-अंकीय सुरक्षा PIN अपडेट करें';
	@override String get pinUpdated => 'PIN सफलतापूर्वक अपडेट हो गया';
	@override String get biometricUnlock => 'बायोमेट्रिक अनलॉक';
	@override String get confirmBiometricsReason => 'अनलॉक सक्षम करने के लिए बायोमेट्रिक्स की पुष्टि करें';
	@override String get autoPromptBiometrics => 'ऑटो-प्रॉम्प्ट बायोमेट्रिक्स';
	@override String get autoPromptBiometricsSubtitle => 'ऐप खोलते ही तुरंत प्रॉम्प्ट दिखाएं';
	@override String get autoLockTimeout => 'ऑटो-लॉक टाइमआउट';
	@override String get privacySection => 'गोपनीयता';
	@override String get incognitoMode => 'गुप्त मोड';
	@override String get incognitoSubtitle => 'वॉच हिस्ट्री, रीड हिस्ट्री और क्लाउड ट्रैकिंग रोकें';
	@override String get incognitoSheetHeading => 'निजी देखना और पढ़ना';
	@override String get incognitoSheetBody => 'गुप्त मोड ShonenX को आपकी प्रगति, पठन इतिहास सहेजने या कनेक्टेड ट्रैकर्स से सिंक करने से रोकता है।';
	@override String get incognitoSheetPauseNote => 'अक्षम होने तक वॉच हिस्ट्री, पढ़े गए अध्याय और क्लाउड ट्रैकर अपडेट रुके रहेंगे।';
	@override String get incognitoSheetFooter => 'आपके ट्रैकर खाते और मौजूदा इतिहास सुरक्षित रहेंगे। गुप्त मोड बंद करने पर सामान्य सिंक फिर से शुरू हो जाएगा।';
	@override String get networkDnsSection => 'नेटवर्क और DNS';
	@override String get dohTitle => 'DNS ओवर HTTPS (DoH)';
	@override String get actionsSection => 'कार्रवाइयां';
	@override String get lockNow => 'ऐप अभी लॉक करें';
	@override String get lockNowSubtitle => 'सुरक्षा जांचने के लिए ऐप को तुरंत लॉक करें';
	@override String get resetTitle => 'सुरक्षा सेटिंग्स रीसेट करें';
	@override String get resetSubtitle => 'PIN साफ़ करें और सभी लॉक प्राथमिकताएं हटाएं';
	@override String get resetConfirmMessage => 'इससे आपका PIN हट जाएगा और ऐप लॉक अक्षम हो जाएगा। क्या आप निश्चित हैं?';
	@override String get settingsResetSnack => 'सुरक्षा सेटिंग्स रीसेट हो गईं';
	@override String get dohSheetHeading => 'एन्क्रिप्टेड DNS लुकअप';
	@override String get dohSheetBody => 'DNS over HTTPS (DoH) ISP निगरानी और सेंसरशिप को रोकने के लिए HTTPS के ज़रिए सभी डोमेन क्वेरी एन्क्रिप्ट करता है। डिफ़ॉल्ट रूप से ShonenX Cloudflare DNS (1.1.1.1) उपयोग करता है।';
	@override String get dohCloudflareNote => '• Cloudflare: तेज़, ज़ीरो-लॉगिंग DNS (1.1.1.1 और 1.0.0.1)';
	@override String get dohGoogleNote => '• Google: अत्यधिक विश्वसनीय ग्लोबल रिज़ॉल्वर (8.8.8.8 और 8.8.4.4)';
	@override String get dohSystemNote => '• सिस्टम: DoH को बायपास कर डिवाइस के मानक DNS का उपयोग करता है';
	@override String get dnsCacheFlushed => 'DNS कैश सफलतापूर्वक साफ़ हो गया';
	@override String get testingDns => 'परीक्षण हो रहा है...';
	@override String get testDns => 'DNS रिज़ॉल्यूशन जांचें';
	@override String get flushDnsCache => 'DNS कैश साफ़ करें';
	@override String get testFailed => 'परीक्षण विफल';
	@override String resolvedTo({required String addresses}) => 'रिज़ॉल्व हुआ: ${addresses}';
}

// Path: discord
class _Translations$discord$hi extends Translations$discord$en {
	_Translations$discord$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get editIdleTitle => 'निष्क्रिय RPC स्थिति कस्टमाइज़ करें';
	@override String get activityName => 'गतिविधि का नाम';
	@override String get detailsSubtitle => 'विवरण / उपशीर्षक';
	@override String get saveChanges => 'परिवर्तन सहेजें';
	@override String get disconnectTitle => 'Discord खाता डिस्कनेक्ट करें';
	@override String get disconnectMessage => 'क्या आप वाकई अपना Discord खाता डिस्कनेक्ट करना चाहते हैं? आपका सहेजा गया टोकन हटा दिया जाएगा।';
	@override String get disconnectAction => 'डिस्कनेक्ट करें';
	@override String get userFallback => 'Discord उपयोगकर्ता';
	@override String get activeSynced => 'सक्रिय और सिंक किया गया';
	@override String get connected => 'कनेक्टेड';
	@override String get refreshProfile => 'प्रोफ़ाइल रीफ़्रेश करें';
	@override String get richPresenceTitle => 'Discord रिच प्रेज़ेंस';
	@override String get shareActivity => 'अपनी देखने और पढ़ने की गतिविधि साझा करें';
	@override String get desktopAutoConnectNote => 'डेस्कटॉप उपयोगकर्ता चल रहे Discord ऐप से स्वचालित रूप से जुड़ते हैं। टोकन से साइन इन वैकल्पिक है (मोबाइल के लिए)।';
	@override String get signInButton => 'Discord खाते से साइन इन करें';
	@override String get presenceControl => 'प्रेज़ेंस नियंत्रण';
	@override String get enableRpc => 'Discord RPC सक्षम करें';
	@override String get enableRpcSubtitle => 'एनीमे देखने और मंगा पढ़ने की गतिविधि प्रसारित करें';
	@override String get activityBroadcasting => 'गतिविधि प्रसारण';
	@override String get showDetailsActivity => 'विवरण स्क्रीन गतिविधि दिखाएं';
	@override String showDetailsActivitySubtitle({required String title}) => 'एनीमे/मंगा देखते समय "Viewing ${title}" दिखाएं';
	@override String get showPlayerActivity => 'वीडियो प्लेयर गतिविधि दिखाएं';
	@override String get showPlayerActivitySubtitle => 'एनीमे चलाते समय "Watching Episode X" दिखाएं';
	@override String get showReaderActivity => 'मंगा रीडर गतिविधि दिखाएं';
	@override String get showReaderActivitySubtitle => 'मंगा पढ़ते समय "Reading Chapter X" दिखाएं';
	@override String get presenceCustomization => 'प्रेज़ेंस कस्टमाइज़ेशन';
	@override String get idleActivityStatus => 'निष्क्रिय गतिविधि स्थिति';
	@override String get showEpisodeNumbers => 'एपिसोड/अध्याय संख्या दिखाएं';
	@override String get showEpisodeNumbersSubtitle => 'वर्तमान एपिसोड या अध्याय संख्या शामिल करें';
	@override String get showProgress => 'देखने/पढ़ने की प्रगति दिखाएं';
	@override String get showProgressSubtitle => 'बीता हुआ समय और पृष्ठ प्रगति दिखाएं';
	@override String get showMediaImages => 'मीडिया कवर छवियां दिखाएं';
	@override String get showMediaImagesSubtitle => 'Discord में एनीमे/मंगा पोस्टर दिखाएं';
	@override String get showViewButtons => 'व्यू बटन दिखाएं';
	@override String get showViewButtonsSubtitle => 'AniList पृष्ठ पर क्लिक करने योग्य बटन जोड़ें';
}

// Path: extensions
class _Translations$extensions$hi extends Translations$extensions$en {
	_Translations$extensions$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get sourcesTitle => 'स्रोत';
	@override String get catalogsSubtitle => 'एक्सटेंशन और कैटलॉग';
	@override String get allEngines => 'सभी इंजन';
	@override String get allLanguages => 'सभी भाषाएं';
	@override String installedCount({required String count}) => 'इंस्टॉल (${count})';
	@override String getExtensionsCount({required String count}) => 'एक्सटेंशन प्राप्त करें (${count})';
	@override String get addonsTooltip => 'ऐडऑन (TorrServer)';
	@override String get testTooltip => 'एक्सटेंशन जांचें';
	@override String get guideTooltip => 'एक्सटेंशन गाइड';
	@override String get searchHint => 'एक्सटेंशन खोजें...';
	@override String get manageEngines => 'इंजन प्रबंधित करें';
	@override String get manageRepos => 'रेपो प्रबंधित करें';
	@override String get manageEnginesTitle => 'एक्सटेंशन इंजन प्रबंधित करें';
	@override String get manageEnginesDesc => 'बाहरी एक्सटेंशन रनटाइम इंजन सक्षम या अक्षम करें। सक्षम इंजन आपके कैटलॉग में दिखाई देंगे।';
	@override String get engineMangayomiDesc => 'एनीमे और मंगा एक्सटेंशन के लिए बाहरी रनटाइम इंजन';
	@override String get engineAniyomiDesc => 'मंगा और एनीमे एक्सटेंशन के लिए बाहरी रनटाइम इंजन';
	@override String get engineCloudStreamDesc => 'वीडियो स्ट्रीमिंग एक्सटेंशन के लिए बाहरी रनटाइम इंजन';
	@override String get engineKotatsuDesc => 'मंगा पढ़ने के एक्सटेंशन के लिए बाहरी रनटाइम इंजन';
	@override String get engineSoraDesc => 'उपन्यास और एनीमे एक्सटेंशन के लिए बाहरी रनटाइम इंजन';
	@override String get setupRuntime => 'रनटाइम सेटअप';
	@override String get filterExtensions => 'एक्सटेंशन फ़िल्टर करें';
	@override String get allRepositories => 'सभी रिपॉज़िटरी';
	@override String get addRepository => 'रिपॉज़िटरी जोड़ें';
	@override String get removeRepository => 'रिपॉज़िटरी हटाएँ';
	@override String get refreshRepository => 'रिपॉज़िटरी रीफ़्रेश करें';
	@override String get failedLoad => 'एक्सटेंशन लोड नहीं हो सके';
	@override String get sourceSettings => 'स्रोत सेटिंग्स';
	@override String get updateAll => 'सभी अपडेट करें';
	@override String get installAll => 'सभी इंस्टॉल करें';
	@override String get manageExtensions => 'एक्सटेंशन प्रबंधित करें';
	@override String get noInstalled => 'कोई एक्सटेंशन इंस्टॉल नहीं है';
	@override String get extensionRuntime => 'एक्सटेंशन रनटाइम';
	@override String get language => 'भाषा';
	@override String get checkForUpdates => 'अपडेट के लिए जांचें';
}

// Path: troubleshoot
class _Translations$troubleshoot$hi extends Translations$troubleshoot$en {
	_Translations$troubleshoot$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get intro => 'यदि आपको टूटे हुए प्लेबैक, फ़्रीज़ स्क्रैपर, या दूषित सेटिंग्स की समस्या हो तो इन विकल्पों का उपयोग करें।';
	@override String get storageCacheSection => 'स्टोरेज और कैश';
	@override String get cleanIncompleteDownloads => 'अधूरे डाउनलोड साफ़ करें';
	@override String cleanIncompleteDownloadsSubtitle({required String count}) => '${count} अधूरे कार्य और अस्थायी फ़ाइलें जांचें और हटाएं';
	@override String get noUnfinishedDownloads => 'कोई अधूरा डाउनलोड या अस्थायी फ़ाइल नहीं मिली।';
	@override String get reviewUnfinishedTitle => 'अधूरे डाउनलोड की समीक्षा करें';
	@override String get reviewUnfinishedDesc => 'स्थायी रूप से हटाने के लिए अधूरे कार्य या अस्थायी फ़ोल्डर चुनें।';
	@override String cleanUpBtn({required String count}) => 'साफ़ करें (${count})';
	@override String cleanedUpSnack({required String count}) => '${count} आइटम साफ़ किए गए।';
	@override String get clearImageCache => 'छवि और पोस्टर कैश साफ़ करें';
	@override String get clearImageCacheSubtitle => 'मेमोरी और डिस्क से कवर आर्ट थंबनेल और अस्थायी फ़ाइलें हटाएं';
	@override String get imageCachePurged => 'मेमोरी और डिस्क से छवि कैश हटा दिया गया।';
	@override String get flushScraperCache => 'स्क्रैपर कैश साफ़ करें';
	@override String flushScraperCacheSubtitle({required String count}) => '${count} अस्थायी स्क्रैपर प्रतिक्रियाएं और स्ट्रीम लिंक हटाएं';
	@override String get scraperCacheFlushed => 'स्क्रैपर कैश साफ़ हो गया।';
	@override String get matchingScrapersSection => 'मिलान और स्क्रैपर';
	@override String get clearMediaMappings => 'सभी मीडिया मैपिंग साफ़ करें';
	@override String clearMediaMappingsSubtitle({required String count}) => '${count} पसंदीदा स्रोत और मैनुअल मिलान रीसेट करें';
	@override String get clearMediaMappingsNote => 'एक्सटेंशन अपडेट के बाद "Episodes Not Found" ठीक करता है। अगली बार स्वतः पुनः मिलान करेगा।';
	@override String get clearMediaMappingsDialogTitle => 'मीडिया मैपिंग साफ़ करें?';
	@override String clearMediaMappingsDialogBody({required String count}) => 'इससे ${count} सहेजे गए पसंदीदा स्रोत और मैनुअल मिलान हट जाएंगे।';
	@override String get libraryNotAffected => 'आपके लाइब्रेरी बुकमार्क, वॉच हिस्ट्री और ट्रैकिंग प्रगति प्रभावित नहीं होंगे।';
	@override String get mappingsCleared => 'मीडिया मैपिंग साफ़ हो गईं।';
	@override String get extensionsReposSection => 'एक्सटेंशन और रिपॉजिटरी';
	@override String get clearAllReposTitle => 'सभी एक्सटेंशन रिपॉजिटरी साफ़ करें';
	@override String get clearAllReposSubtitle => 'Aniyomi, Mangayomi, CloudStream, Kotatsu और Sora के सभी रिपॉजिटरी URL हटाएं';
	@override String get clearAllReposDialogTitle => 'सभी रिपॉजिटरी साफ़ करें?';
	@override String get clearAllReposDialogBody => 'इससे सभी जोड़े गए रिपॉजिटरी URL हट जाएंगे।\n\nइंस्टॉल किए गए एक्सटेंशन अनइंस्टॉल होने तक बने रहेंगे।';
	@override String get clearAllBtn => 'सभी साफ़ करें';
	@override String get allReposCleared => 'सभी एक्सटेंशन रिपॉजिटरी साफ़ हो गईं।';
	@override String get uninstallAllExtTitle => 'सभी एक्सटेंशन अनइंस्टॉल करें';
	@override String get uninstallAllExtSubtitle => 'खराब बिल्ड ठीक करने के लिए सभी इंजन के एक्सटेंशन प्लगइन अनइंस्टॉल करें';
	@override String get uninstallAllExtDialogTitle => 'सभी एक्सटेंशन अनइंस्टॉल करें?';
	@override String get uninstallAllExtDialogBody => 'इससे सभी इंस्टॉल किए गए एक्सटेंशन प्लगइन हट जाएंगे।\n\nखराब एक्सटेंशन से होने वाले क्रैश को ठीक करता है।';
	@override String get uninstallAllBtn => 'सभी अनइंस्टॉल करें';
	@override String get allExtUninstalled => 'सभी इंस्टॉल किए गए एक्सटेंशन अनइंस्टॉल हो गए।';
	@override String get resetExtCacheTitle => 'एक्सटेंशन कैश और प्राथमिकताएं रीसेट करें';
	@override String get resetExtCacheSubtitle => 'कस्टम स्रोत प्राथमिकताएं, कैश्ड मेटाडेटा साफ़ करें और इंजन रीफ़्रेश करें';
	@override String get resetExtCacheDialogTitle => 'एक्सटेंशन कैश और प्राथमिकताएं रीसेट करें?';
	@override String get resetExtCacheDialogBody => 'यह एक्सटेंशन-विशिष्ट सेटिंग्स, स्रोत प्राथमिकताओं और कैश्ड मेटाडेटा को रीसेट करेगा।';
	@override String get extCacheResetSnack => 'एक्सटेंशन कैश और प्राथमिकताएं रीसेट हो गईं।';
	@override String get syncTrackingSection => 'सिंक और ट्रैकिंग';
	@override String get resetTrackerBridges => 'ट्रैकर ब्रिज रीसेट करें';
	@override String resetTrackerBridgesSubtitle({required String count}) => '${count} कैश्ड AniList से MAL ID पेयरिंग साफ़ करें';
	@override String get clearTrackerBridgesDialogTitle => 'ट्रैकर ब्रिज साफ़ करें?';
	@override String get trackerBridgesCleared => 'ट्रैकर ब्रिज साफ़ हो गए।';
	@override String get authAccountsSection => 'प्रमाणीकरण और खाते';
	@override String get resetAuthTitle => 'प्रमाणीकरण डेटा रीसेट करें';
	@override String get resetAuthSubtitle => 'लॉग आउट करें और सभी सहेजे गए क्रेडेंशियल मिटाएं';
	@override String get resetAuthDialogTitle => 'प्रमाणीकरण डेटा रीसेट करें?';
	@override String get resetAuthDialogLead => 'यह सभी लिंक किए गए खातों से साइन आउट कर देगा और टोकन मिटा देगा:';
	@override String get resetAuthDialogList => '• ट्रैकर खाते (AniList, MyAnimeList, Kitsu, SIMKL)\n• Discord Rich Presence एकीकरण\n• Commentum चर्चा सत्र';
	@override String get localDataSafeNote => 'आपके स्थानीय बुकमार्क, वॉच हिस्ट्री और डाउनलोड प्रभावित नहीं होंगे।';
	@override String get resetAuthBtn => 'ऑथ रीसेट करें';
	@override String get authClearedSnack => 'सभी प्रमाणीकरण टोकन साफ़ हो गए और खाते साइन आउट हो गए।';
	@override String get dataMgmtSection => 'डेटा प्रबंधन और रीसेट';
	@override String get clearDataSelectiveTitle => 'ऐप डेटा साफ़ करें (चयनित)';
	@override String get clearDataSelectiveSubtitle => 'हिस्ट्री, बुकमार्क, कैश, मैपिंग चुनकर मिटाएं या पूरा डेटा साफ़ करें';
	@override String get selectCategoriesToPurge => 'हटाने के लिए डेटा श्रेणियां चुनें:';
	@override String get confirmDataWipeTitle => 'डेटा वाइप की पुष्टि करें?';
	@override String confirmDataWipeBody({required String count}) => 'इससे चयनित ${count} श्रेणियां स्थायी रूप से हट जाएंगी। इसे पूर्ववत नहीं किया जा सकता।';
	@override String get wipeSelectedBtn => 'चयनित मिटाएं';
	@override String wipeSelectedCountBtn({required String count}) => 'चयनित मिटाएं (${count})';
	@override String purgedCategoriesSnack({required String count}) => 'चयनित ${count} डेटा श्रेणियां हटा दी गईं।';
	@override String get resetAppSettingsTitle => 'ऐप सेटिंग्स डिफ़ॉल्ट पर रीसेट करें';
	@override String get resetAppSettingsSubtitle => 'सहेजे गए डेटा को प्रभावित किए बिना सभी प्लेयर, UI और एक्सटेंशन प्राथमिकताएं पुनर्स्थापित करें';
	@override String get resetAppSettingsDialogTitle => 'ऐप सेटिंग्स रीसेट करें?';
	@override String get resetAppSettingsDialogBody => 'यह सभी प्लेयर, थीम, एक्सटेंशन और सामग्री सेटिंग्स को डिफ़ॉल्ट पर वापस कर देगा।\n\nआपके बुकमार्क, हिस्ट्री और डाउनलोड सुरक्षित रहेंगे।';
	@override String get resetSettingsBtn => 'सेटिंग्स रीसेट करें';
	@override String get settingsRestoredSnack => 'ऐप सेटिंग्स डिफ़ॉल्ट पर पुनर्स्थापित हो गईं।';
	@override String get catHistory => 'देखने और पढ़ने का इतिहास';
	@override String catHistorySub({required String count}) => '${count} इतिहास प्रविष्टियाँ';
	@override String get catLibrary => 'लाइब्रेरी और बुकमार्क';
	@override String catLibrarySub({required String count}) => 'आपकी लाइब्रेरी में ${count} सहेजे गए शीर्षक';
	@override String get catCache => 'स्क्रैपर और नेटवर्क कैश';
	@override String catCacheSub({required String count}) => '${count} कैश्ड API प्रतिक्रियाएं और स्ट्रीम लिंक';
	@override String get catMappings => 'मीडिया और स्रोत मैपिंग';
	@override String catMappingsSub({required String count}) => '${count} पसंदीदा स्रोत और मैनुअल मिलान';
	@override String get catBridges => 'ट्रैकर ब्रिज';
	@override String catBridgesSub({required String count}) => '${count} AniList से MAL ID मैपिंग लिंक';
	@override String get catDownloads => 'अधूरे डाउनलोड और अस्थायी फ़ाइलें';
	@override String catDownloadsSub({required String count}) => '${count} लंबित डाउनलोड कार्य और अस्थायी फ़ाइलें';
	@override String catAuthSub({required String count}) => '${count} सहेजे गए टोकन (AniList, MAL, Kitsu, Discord)';
	@override String get catSettings => 'ऐप प्राथमिकताएं और सेटिंग्स';
	@override String get catSettingsSub => 'सभी प्लेयर, UI और एक्सटेंशन सेटिंग्स को डिफ़ॉल्ट पर रीसेट करें';
}

// Path: appearance
class _Translations$appearance$hi extends Translations$appearance$en {
	_Translations$appearance$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get globalUiTitle => 'ग्लोबल UI कस्टमाइज़ेशन';
	@override String get borderRoundness => 'बॉर्डर राउंडनेस';
	@override String get borderRoundnessSubtitle => 'पूरे ऐप में कोनों की गोलाई';
	@override String get fontScale => 'फ़ॉन्ट स्केल';
	@override String get fontScaleSubtitle => 'पूरे ऐप में टेक्स्ट का आकार बदलें';
	@override String get widgetScale => 'विजेट स्केल';
	@override String get widgetScaleSubtitle => 'मीडिया कार्ड और नेविगेशन बार स्केल करें';
	@override String get primaryText => 'प्राथमिक टेक्स्ट';
	@override String get secondaryText => 'द्वितीयक टेक्स्ट';
}

// Path: picker
class _Translations$picker$hi extends Translations$picker$en {
	_Translations$picker$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get displayOptions => 'डिस्प्ले विकल्प';
	@override String get cardStylePreset => 'कार्ड स्टाइल प्रीसेट';
	@override String get continueWatchingPreset => 'देखना जारी रखें स्टाइल प्रीसेट';
	@override String get continueReadingPreset => 'पढ़ना जारी रखें स्टाइल प्रीसेट';
	@override String get ratingsChip => 'रेटिंग';
	@override String get releaseYearChip => 'रिलीज़ वर्ष';
	@override String get wideModeChip => 'वाइड मोड';
	@override String get portraitModeChip => 'पोर्ट्रेट मोड';
}

// Path: card
class _Translations$card$hi extends Translations$card$en {
	_Translations$card$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get styleClassicDesc => 'मेटाडेटा ओवरले के साथ क्लासिक पोस्टर लेआउट';
	@override String get styleMinimalDesc => 'बिना बॉर्डर वाला साफ पोस्टर कार्ड';
	@override String get styleExpressiveDesc => 'बोल्ड बैज के साथ बड़ा कंटेनर';
	@override String get styleMaterialDesc => 'गोल Material कार्ड स्टाइलिंग';
	@override String get styleCinematicDesc => 'फुल-ब्लीड सिनेमैटिक लैंडस्केप व्यू';
	@override String get styleNeonDesc => 'चमकदार जीवंत एक्सेंट बॉर्डर';
	@override String get styleCompactDesc => 'अधिक सामग्री के लिए सघन कॉम्पैक्ट लेआउट';
	@override String get styleEditorialDesc => 'अधिक व्हाइटस्पेस वाला मैगज़ीन डिज़ाइन';
	@override String get styleWideBannerDesc => 'चौड़ा क्षैतिज बैनर कार्ड';
}

// Path: episode
class _Translations$episode$hi extends Translations$episode$en {
	_Translations$episode$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get modeTitle => 'एपिसोड व्यू मोड';
	@override String get modePreset => 'एपिसोड व्यू मोड प्रीसेट';
	@override String get modeClassicDesc => 'एपिसोड आर्ट और शीर्षक के साथ विस्तृत सूची';
	@override String get modeGridDesc => 'एपिसोड नंबरों के साथ थंबनेल ग्रिड';
	@override String get modeBoxDesc => 'कॉम्पैक्ट नंबर वाले बॉक्स — लंबे एनीमे के लिए बेहतरीन';
	@override String get modeCompactDesc => 'तेज़ ब्राउज़िंग के लिए थंबनेल के बिना साफ टेक्स्ट पंक्तियाँ';
	@override String get modeCoverDesc => 'थंबनेल प्रीव्यू और विवरण के साथ चौड़े लैंडस्केप कार्ड';
}

// Path: header
class _Translations$header$hi extends Translations$header$en {
	_Translations$header$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get styleTitle => 'होम हेडर स्टाइल';
	@override String get stylePreset => 'हेडर लेआउट प्रीसेट';
	@override String get styleClassicDesc => 'संतुलित अवतार और अभिवादन';
	@override String get styleMinimalDesc => 'एक पंक्ति की कॉम्पैक्ट रो';
	@override String get styleMaterialDesc => 'सेगमेंटेड पिल लेआउट';
	@override String get styleProminentDesc => 'एक्सप्रेसिव हीरो लेआउट';
	@override String get styleDockedDesc => 'सहज साइड-बाय-साइड टीवी लेआउट';
}

// Path: presets
class _Translations$presets$hi extends Translations$presets$en {
	_Translations$presets$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get galleryTitle => 'प्रीसेट गैलरी';
	@override String curatedCount({required String count}) => 'क्यूरेटेड (${count})';
	@override String customCount({required String count}) => 'कस्टम (${count})';
	@override String get builtInHeader => 'बिल्ट-इन थीम';
	@override String get customHeader => 'आपकी कस्टम थीम';
	@override String loadedSnack({required String name}) => 'प्रीसेट लोड हुआ: ${name}';
	@override String get noCustomTitle => 'अभी तक कोई कस्टम प्रीसेट नहीं';
	@override String get noCustomSubtitle => 'ऊपर "वर्तमान सहेजें" उपयोग करें या समुदाय से .json थीम आयात करें।';
	@override String get snapshotCurrent => 'वर्तमान सहेजें';
	@override String get importJson => 'JSON आयात करें';
	@override String get exportTheme => 'निर्यात';
	@override String get exportPresetTitle => 'प्रीसेट JSON निर्यात करें';
	@override String get exportCurrentTitle => 'वर्तमान थीम निर्यात करें';
	@override String exportPresetPrompt({required String name}) => '"${name}" को क्लिपबोर्ड पर निर्यात करने से पहले मेटाडेटा कस्टमाइज़ करें:';
	@override String get exportCurrentPrompt => 'वर्तमान थीम सेटिंग्स निर्यात करने से पहले मेटाडेटा कस्टमाइज़ करें:';
	@override String get presetName => 'प्रीसेट का नाम';
	@override String get authorCreator => 'लेखक / निर्माता';
	@override String get description => 'विवरण';
	@override String get copyJson => 'JSON कॉपी करें';
	@override String copiedSnack({required String author, required String name}) => '${author} द्वारा "${name}" JSON क्लिपबोर्ड पर कॉपी किया गया!';
	@override String get importTitle => 'थीम आयात करें (.json)';
	@override String get pasteBelow => 'नीचे ShonenX थीम JSON कोड पेस्ट करें:';
	@override String get pasteClipboard => 'क्लिपबोर्ड पेस्ट करें';
	@override String get saveOnly => 'केवल सहेजें';
	@override String get installApply => 'इंस्टॉल और लागू करें';
	@override String savedNotApplied({required String name}) => '"${name}" कस्टम थीम में सहेजा गया (लागू नहीं)।';
	@override String installedApplied({required String name}) => '"${name}" सफलतापूर्वक इंस्टॉल और लागू हो गया!';
	@override String invalidJson({required String error}) => 'अमान्य JSON प्रारूप: ${error}';
	@override String get snapshotTitle => 'वर्तमान थीम सहेजें';
	@override String get saveSnapshot => 'सहेजें';
	@override String savedSnapshotSnack({required String name}) => '"${name}" आपके प्रीसेट में सहेजा गया!';
	@override String get exportShareTooltip => 'JSON निर्यात / साझा करें';
	@override String get deleteTooltip => 'प्रीसेट हटाएं';
}

// Path: subtitle
class _Translations$subtitle$hi extends Translations$subtitle$en {
	_Translations$subtitle$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get advancedSettings => 'उन्नत सेटिंग्स';
	@override String get customEngineOverlay => 'कस्टम इंजन ओवरले';
	@override String get nativeActiveWarning => 'नेटिव सबटाइटल सक्रिय हैं। कुछ रूप सेटिंग्स अनदेखी की जा सकती हैं।';
	@override String get fontFamily => 'फ़ॉन्ट फ़ैमिली';
	@override String get sizeScale => 'आकार स्केल';
	@override String get fontColor => 'फ़ॉन्ट रंग';
	@override String get boldText => 'बोल्ड टेक्स्ट';
	@override String get lineHeight => 'लाइन ऊंचाई';
	@override String get outlineColor => 'आउटलाइन रंग';
	@override String get outlineSize => 'आउटलाइन आकार';
	@override String get shadowColor => 'छाया रंग';
	@override String get shadowBlur => 'छाया धुंधलापन';
	@override String get bottomPadding => 'निचला पैडिंग';
	@override String get bgPadding => 'पृष्ठभूमि पैडिंग';
	@override String get letterSpacing => 'अक्षर रिक्ति';
	@override String get wordSpacing => 'शब्द रिक्ति';
	@override String get hexCodeLabel => 'हेक्स कोड (AARRGGBB)';
	@override String get transEnable => 'अनुवाद सक्षम करें';
	@override String get transAuto => 'ऑटो-अनुवाद';
	@override String get transAutoSubtitle => 'पसंदीदा सबटाइटल भाषा न होने पर अनुवाद करें';
	@override String get transStrategy => 'रणनीति';
	@override String get transStrategyBulk => 'बल्क (पूरा एपिसोड प्री-लोड करें)';
	@override String get transStrategyOnDemand => 'ऑन-डिमांड (लाइव चंक्स)';
	@override String get transProviderPriority => 'प्रदाता प्राथमिकता';
	@override String get transApiKeys => 'API कुंजियाँ';
	@override String transConfigured({required String detail}) => 'कॉन्फ़िगर (${detail})';
	@override String get transSetApiKey => 'API कुंजी सेट करें';
	@override String get transSetAuthKey => 'ऑथ कुंजी सेट करें';
	@override String get transSetApiKeyUrl => 'API कुंजी और URL सेट करें';
	@override String get transCalculating => 'गणना हो रही है...';
	@override String get transFreeNoKey => 'मुफ़्त (किसी कुंजी की आवश्यकता नहीं)';
	@override String get transKeyMissing => 'कुंजी अनुपस्थित';
	@override String get transApiKeyLabel => 'API कुंजी';
	@override String get transModelLabel => 'मॉडल';
	@override String get transAuthKeyLabel => 'ऑथ कुंजी';
	@override String get transUseDeepLPro => 'DeepL Pro API उपयोग करें';
	@override String get transBaseUrlLabel => 'बेस URL';
	@override String get transDeleteAllConfirm => 'सभी सहेजे गए ऑफ़लाइन अनुवाद हटाएं?';
}

// Path: theme
class _Translations$theme$hi extends Translations$theme$en {
	_Translations$theme$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get effectsSurfaceStyling => 'सतह स्टाइलिंग';
	@override String get effectsBlendLevel => 'ब्लेंड स्तर';
	@override String get effectsBlendLevelSubtitle => 'रंग मिश्रण की तीव्रता';
	@override String get effectsGradientSurfaces => 'ग्रेडिएंट सतहें';
	@override String get effectsDisabledWithPureBlack => 'प्योर ब्लैक के साथ अक्षम';
	@override String get effectsGradientSurfacesSubtitle => 'सपाट रंगों के बजाय सूक्ष्म ग्रेडिएंट';
	@override String get effectsGradientShape => 'ग्रेडिएंट आकार';
	@override String get effectsGradientAngle => 'ग्रेडिएंट कोण';
	@override String get effectsGradientPalette => 'ग्रेडिएंट पैलेट';
	@override String get effectsGradientIntensity => 'ग्रेडिएंट तीव्रता';
	@override String get effectsGradientIntensitySubtitle => 'पृष्ठभूमि पर रंगों की जीवंतता';
	@override String get effectsTextureSection => 'टेक्सचर';
	@override String get effectsNoiseOverlay => 'नॉइज़ ओवरले';
	@override String get effectsNoiseOverlaySubtitle => 'एक सूक्ष्म बनावट वाला ग्रेन ग्रिड ओवरले करें';
	@override String get effectsNoiseIntensity => 'नॉइज़ तीव्रता';
	@override String get effectsNoiseIntensitySubtitle => 'टेक्सचर्ड ग्रेन की ताकत';
	@override String get wallpaperCustomTitle => 'कस्टम वॉलपेपर';
	@override String get wallpaperChangeSubtitle => 'कस्टम पृष्ठभूमि छवि बदलें';
	@override String get wallpaperSelectSubtitle => 'कस्टम पृष्ठभूमि छवि चुनें';
	@override String get wallpaperCustomizeTitle => 'वॉलपेपर कस्टमाइज़ करें';
	@override String get wallpaperCustomizeSubtitle => 'ब्लर, अपारदर्शिता, संतृप्ति और चमक समायोजित करें';
	@override String get wallpaperUseColors => 'वॉलपेपर के रंग उपयोग करें';
	@override String get wallpaperUseColorsSubtitle => 'वॉलपेपर से थीम के रंग बनाएं';
	@override String get wallpaperRemoveTitle => 'वॉलपेपर हटाएं';
	@override String get wallpaperRemoveSubtitle => 'कस्टम पृष्ठभूमि छवि हटाएं';
	@override String get wallpaperApplyBtn => 'वॉलपेपर लागू करें';
	@override String countThemes({required String count}) => '${count} थीम';
	@override String countPalettes({required String count}) => '${count} पैलेट';
}

// Path: onboarding
class _Translations$onboarding$hi extends Translations$onboarding$en {
	_Translations$onboarding$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get skipSetup => 'सेटअप छोड़ें';
	@override String get welcomeToShonenX => 'ShonenX में आपका स्वागत है';
	@override String get whatAreYouExploring => 'आप क्या खोजना चाहते हैं?';
	@override String get community => 'समुदाय';
	@override String get accentPalette => 'एक्सेंट पैलेट';
	@override String get pureBlackAmoled => 'शुद्ध काला (AMOLED)';
	@override String get browseThemePresets => 'थीम प्रीसेट ब्राउज़ करें';
	@override String get navigationShell => 'नेविगेशन और इंटरफ़ेस';
	@override String get layout => 'लेआउट';
	@override String get style => 'स्टाइल';
	@override String get largeScreenTv => 'बड़ी स्क्रीन और टीवी';
	@override String get experimentalTvUi => 'प्रयोगात्मक टीवी UI';
	@override String get optimizedForTvDesktopLargeDisplays => 'टीवी, डेस्कटॉप और बड़ी स्क्रीन के लिए अनुकूलित';
	@override String get cardPresentationStyle => 'कार्ड प्रस्तुति शैली';
	@override String get browse => 'ब्राउज़ करें';
	@override String get homeFeed => 'होम फ़ीड';
	@override String get libraryRows => 'लाइब्रेरी पंक्तियाँ';
	@override String get homeDiscovery => 'होम और डिस्कवरी';
	@override String get discoveryEngine => 'डिस्कवरी इंजन';
	@override String get trackerFeeds => 'ट्रैकर फ़ीड';
	@override String get sourceMode => 'स्रोत मोड';
	@override String get syncSources => 'सिंक और स्रोत';
	@override String get extensionsRuntime => 'एक्सटेंशन और रनटाइम';
	@override String get integrationsAlerts => 'इंटीग्रेशन और अलर्ट';
	@override String get connectedForGatewaySync => 'गेटवे सिंक के लिए कनेक्टेड';
	@override String get autoDetectsRunningDiscordApp => 'चल रहे Discord ऐप का स्वतः पता लगाता है';
	@override String get tokenSignInIsOptionalOnDesktop => 'डेस्कटॉप पर टोकन साइन इन वैकल्पिक है।';
	@override String get tokenSignIn => 'टोकन साइन इन';
	@override String get signInWithDiscordToken => 'Discord टोकन से साइन इन';
	@override String get presencePrivacy => 'प्रेज़ेंस गोपनीयता';
	@override String get releaseDownloadAlerts => 'रिलीज़ और डाउनलोड अलर्ट';
	@override String get allowNotifications => 'सूचनाएँ अनुमति दें';
	@override String get exactAlarms => 'सटीक अलार्म';
	@override String get youReAllSet => 'सब तैयार है';
	@override String get themeMode => 'थीम मोड';
	@override String get presets => 'प्रिसेट';
	@override String get trackers => 'ट्रैकर्स';
	@override String get discordRichPresence => 'DISCORD रिच प्रेज़ेंस';
	@override String get discoverStreamReadTrackAnime => 'एनीमे, मांगा, उपन्यास, फ़िल्में और टीवी खोजें, स्ट्रीम करें, पढ़ें और ट्रैक करें।';
	@override String get fineTuneThemeModeAccent => 'थीम मोड, एक्सेंट पैलेट और चुने हुए प्रीसेट अपनी पसंद के अनुसार सेट करें।';
	@override String get deepPitchBlackBackgroundsOled => 'OLED डिस्प्ले के लिए गहरे काले बैकग्राउंड';
	@override String get pickPresetCustomizeHowNavigation => 'प्रीसेट चुनें या ऐप में नेविगेशन बार और रेल का रूप बदलें।';
	@override String get discoveryRowsLoadDynamicallyActive => 'डिस्कवरी पंक्तियाँ सक्रिय एक्सटेंशन से डायनैमिक रूप से लोड होती हैं।';
	@override String get chooseMetadataEngineToggleWhich => 'मेटाडेटा इंजन चुनें और होम फ़ीड में दिखने वाले अनुभाग तय करें।';
	@override String get connectTrackingAccountsSetUp => 'ट्रैकिंग खाते जोड़ें और स्ट्रीमिंग व पढ़ने के लिए एक्सटेंशन रनटाइम सेट करें।';
	@override String get getNotifiedExactMinuteNew => 'नए एपिसोड प्रसारित होते ही सूचना पाएँ और बैकग्राउंड डाउनलोड ट्रैक करें।';
	@override String get shonenxNeedsNotificationAccessKeep => 'आपको अपडेट रखने के लिए ShonenX को सूचनाओं की अनुमति चाहिए।';
	@override String get allowShonenxSchedulePreciseNotifications => 'ShonenX को रिलीज़ रिमाइंडर के लिए सटीक सूचनाएँ शेड्यूल करने दें।';
	@override String get everythingConfiguredAlwaysFineTune => 'सब कॉन्फ़िगर हो गया है। बाद में सेटिंग्स में इन प्राथमिकताओं को बदल सकते हैं।';
}

// Path: calendar
class _Translations$calendar$hi extends Translations$calendar$en {
	_Translations$calendar$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get filters => 'फ़िल्टर';
	@override String get next => 'आगे';
	@override String get today2 => 'आज';
	@override String get airing => 'लाइव';
	@override String get nextWeek => 'अगला हफ़्ता';
	@override String get previousWeek => 'पिछला हफ़्ता';
	@override String get noReleasesScheduled => 'कोई रिलीज़ निर्धारित नहीं';
	@override String get calendarSource => 'कैलेंडर स्रोत';
	@override String get airingCalendar => 'एयरिंग कैलेंडर';
	@override String get thisWeek2 => 'इस हफ़्ते';
	@override String get hideAired => 'चालू बत छुपाएँ';
	@override String get failedToLoadSchedule => 'सूची लोड नहीं हो सकी';
	@override String get noCompatibleMediaTypes => 'कोई संगत मीडिया प्रकार नहीं';
	@override String get searchAnimeRelease => 'एनिमे रिलीज़ खोजें...';
	@override String get nothingMatchesCurrentFiltersDay => 'इस दिन के लिए आपके वर्तमान फ़िल्टर से कुछ भी मेल नहीं खाता। दूसरा दिन आज़माएँ या फ़िल्टर बदलें।';
	@override String get chooseAnotherCalendarProviderEnable => 'दूसरा कैलेंडर प्रदाता चुनें या किसी समर्थित मीडिया प्रकार को सक्षम करें।';
	@override String get countdownNow => 'अभी';
	@override String get countdownAired => 'बत हो चुका';
	@override String countdownInDays({required Object d}) => '${d} दिनों में';
	@override String countdownInHoursMinutes({required Object h, required Object m}) => '${h} घंटे ${m} मिनट में';
	@override String countdownInMinutes({required Object m}) => '${m} मिनट में';
	@override String countdownMinutesAgo({required Object m}) => '${m} मिनट पहले';
	@override String countdownHoursAgo({required Object h}) => '${h} घंटे पहले';
}

// Path: comments
class _Translations$comments$hi extends Translations$comments$en {
	_Translations$comments$hi._(TranslationsHi root) : this._root = root, super.internal(root);

	final TranslationsHi _root; // ignore: unused_field

	// Translations
	@override String get loadMore => 'और लोड करें';
	@override String get signIn => 'साइन इन करें';
}

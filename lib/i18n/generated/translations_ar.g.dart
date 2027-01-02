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
class TranslationsAr extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsAr({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.ar,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver);

	/// Metadata for the translations of <ar>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	late final TranslationsAr _root = this; // ignore: unused_field

	@override 
	TranslationsAr $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsAr(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$nav$ar nav = _Translations$nav$ar._(_root);
	@override late final _Translations$common$ar common = _Translations$common$ar._(_root);
	@override late final _Translations$home$ar home = _Translations$home$ar._(_root);
	@override late final _Translations$discovery$ar discovery = _Translations$discovery$ar._(_root);
	@override late final _Translations$details$ar details = _Translations$details$ar._(_root);
	@override late final _Translations$player$ar player = _Translations$player$ar._(_root);
	@override late final _Translations$reader$ar reader = _Translations$reader$ar._(_root);
	@override late final _Translations$library$ar library = _Translations$library$ar._(_root);
	@override late final _Translations$tracking$ar tracking = _Translations$tracking$ar._(_root);
	@override late final _Translations$downloads$ar downloads = _Translations$downloads$ar._(_root);
	@override late final _Translations$settings$ar settings = _Translations$settings$ar._(_root);
	@override late final _Translations$tv$ar tv = _Translations$tv$ar._(_root);
	@override late final _Translations$episodes$ar episodes = _Translations$episodes$ar._(_root);
	@override late final _Translations$chapters$ar chapters = _Translations$chapters$ar._(_root);
	@override late final _Translations$results$ar results = _Translations$results$ar._(_root);
	@override late final _Translations$notifications$ar notifications = _Translations$notifications$ar._(_root);
	@override late final _Translations$items$ar items = _Translations$items$ar._(_root);
	@override late final _Translations$history$ar history = _Translations$history$ar._(_root);
	@override late final _Translations$ui$ar ui = _Translations$ui$ar._(_root);
	@override late final _Translations$about$ar about = _Translations$about$ar._(_root);
	@override late final _Translations$addons$ar addons = _Translations$addons$ar._(_root);
	@override late final _Translations$cache$ar cache = _Translations$cache$ar._(_root);
	@override late final _Translations$content$ar content = _Translations$content$ar._(_root);
	@override late final _Translations$permissions$ar permissions = _Translations$permissions$ar._(_root);
	@override late final _Translations$source$ar source = _Translations$source$ar._(_root);
	@override late final _Translations$updates$ar updates = _Translations$updates$ar._(_root);
	@override late final _Translations$backup$ar backup = _Translations$backup$ar._(_root);
	@override late final _Translations$download$ar download = _Translations$download$ar._(_root);
	@override late final _Translations$security$ar security = _Translations$security$ar._(_root);
	@override late final _Translations$discord$ar discord = _Translations$discord$ar._(_root);
	@override late final _Translations$extensions$ar extensions = _Translations$extensions$ar._(_root);
	@override late final _Translations$troubleshoot$ar troubleshoot = _Translations$troubleshoot$ar._(_root);
	@override late final _Translations$appearance$ar appearance = _Translations$appearance$ar._(_root);
	@override late final _Translations$picker$ar picker = _Translations$picker$ar._(_root);
	@override late final _Translations$card$ar card = _Translations$card$ar._(_root);
	@override late final _Translations$episode$ar episode = _Translations$episode$ar._(_root);
	@override late final _Translations$header$ar header = _Translations$header$ar._(_root);
	@override late final _Translations$presets$ar presets = _Translations$presets$ar._(_root);
	@override late final _Translations$subtitle$ar subtitle = _Translations$subtitle$ar._(_root);
	@override late final _Translations$theme$ar theme = _Translations$theme$ar._(_root);
	@override late final _Translations$onboarding$ar onboarding = _Translations$onboarding$ar._(_root);
	@override late final _Translations$calendar$ar calendar = _Translations$calendar$ar._(_root);
	@override late final _Translations$comments$ar comments = _Translations$comments$ar._(_root);
}

// Path: nav
class _Translations$nav$ar extends Translations$nav$en {
	_Translations$nav$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get home => 'الرئيسية';
	@override String get search => 'بحث';
	@override String get library => 'المكتبة';
	@override String get downloads => 'التنزيلات';
	@override String get settings => 'الإعدادات';
	@override String get discover => 'استكشاف';
	@override String get barStylePreset => 'نمط شريط التنقل المسبق';
	@override String get barClassicDesc => 'حاوية عائمة مع تمويه خلفي حديث';
	@override String get barMinimalDesc => 'تصميم زجاجي عائم أنيق وشفاف';
	@override String get barFrostedDesc => 'تصميم زجاجي مصنفر فائق الشفافية';
	@override String get barMaterialDesc => 'كبسولات Material You مستديرة مع مؤشرات تنقل';
	@override String get barDockedDesc => 'تصميم صلب من الحافة إلى الحافة متصل بأسفل الشاشة';
}

// Path: common
class _Translations$common$ar extends Translations$common$en {
	_Translations$common$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get cancel => 'إلغاء';
	@override String get save => 'حفظ';
	@override String get confirm => 'تأكيد';
	@override String get delete => 'حذف';
	@override String get retry => 'إعادة المحاولة';
	@override String get close => 'إغلاق';
	@override String get done => 'تم';
	@override String get error => 'خطأ';
	@override String get loading => 'جارٍ التحميل...';
	@override String get none => 'لا يوجد';
	@override String get unknown => 'غير معروف';
	@override String get search => 'بحث';
	@override String get filter => 'تصفية';
	@override String get clear => 'مسح';
	@override String get back => 'رجوع';
	@override String get apply => 'تطبيق';
	@override String get reset => 'إعادة ضبط';
	@override String get edit => 'تعديل';
	@override String get share => 'مشاركة';
	@override String get copy => 'نسخ';
	@override String get copied => 'تم النسخ إلى الحافظة';
	@override String get refresh => 'تحديث';
	@override String get success => 'نجاح';
	@override String get warning => 'تحذير';
	@override String get failed => 'فشل';
	@override String get remove => 'إزالة';
	@override String get all => 'الكل';
	@override String get install => 'تثبيت';
	@override String get uninstall => 'إلغاء التثبيت';
	@override String get update => 'تحديث';
	@override String get installed => 'مثبّت';
	@override String get enabled => 'مفعّل';
	@override String get disabled => 'معطّل';
	@override String get defaultValue => 'افتراضي';
	@override String get selectAll => 'تحديد الكل';
	@override String get clearAll => 'مسح الكل';
	@override String get resetFilters => 'إعادة ضبط عوامل التصفية';
	@override String get viewAll => 'عرض الكل';
	@override String get moreActions => 'المزيد من الإجراءات';
	@override String get reload => 'إعادة التحميل';
	@override String get openInBrowser => 'فتح في المتصفح';
	@override String get forward => 'للأمام';
	@override String get importFile => 'استيراد ملف';
	@override String get importAction => 'استيراد';
	@override String get exportAction => 'تصدير';
	@override String get dismiss => 'تجاهل';
	@override String get signIn => 'تسجيل الدخول';
	@override String get next => 'التالي';
	@override String get previous => 'السابق';
	@override String get continueAction => 'متابعة';
	@override String get skip => 'تخطي';
	@override String get noResults => 'لم يتم العثور على نتائج';
	@override String get add => 'إضافة';
	@override String get more => 'المزيد';
	@override String get options => 'خيارات';
	@override String get moreOptions => 'المزيد من الخيارات';
	@override String get manage => 'إدارة';
	@override String get switchAction => 'تبديل';
	@override String get loadMore => 'تحميل المزيد';
	@override String get resume => 'استئناف';
	@override String get setup => 'إعداد';
	@override String get deleteAll => 'حذف الكل';
	@override String get copyUrl => 'نسخ الرابط';
	@override String get recheck => 'إعادة التحقق';
	@override String get clearAllLower => 'مسح الكل';
	@override String get resetAll => 'إعادة ضبط الكل';
	@override String get download => 'تنزيل';
	@override String get audio => 'الصوت';
	@override String get details => 'التفاصيل';
	@override String get comments => 'التعليقات';
	@override String get screenshot => 'لقطة شاشة';
	@override String get logOut => 'تسجيل الخروج';
	@override String get privacyPolicy => 'سياسة الخصوصية';
	@override String get acceptContinue => 'قبول ومتابعة';
	@override String get notNow => 'ليس الآن';
	@override String get whyWeNeedThis => 'لماذا نحتاج إلى هذا؟';
}

// Path: home
class _Translations$home$ar extends Translations$home$en {
	_Translations$home$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get continueWatching => 'متابعة المشاهدة';
	@override String get continueReading => 'متابعة القراءة';
	@override String get trendingAnime => 'الأنمي الرائج';
	@override String get trendingManga => 'المانجا الرائجة';
	@override String get topRatedAnime => 'الأعلى تقييماً (أنمي)';
	@override String get topRatedManga => 'الأعلى تقييماً (مانجا)';
	@override String get popularAnime => 'الأنمي الأكثر شعبية';
	@override String get popularManga => 'المانجا الأكثر شعبية';
	@override String get airingToday => 'يُعرض اليوم';
	@override String get recentlyUpdated => 'المُحدث مؤخراً';
	@override String get recentEpisodes => 'أحدث الحلقات';
	@override String get recentChapters => 'أحدث الفصول';
	@override String get viewAll => 'عرض الكل';
	@override String get goodMorning => 'صباح الخير';
	@override String get goodAfternoon => 'طاب مساؤك';
	@override String get goodEvening => 'مساء الخير';
	@override String get noActiveSections => 'لا توجد أقسام أو مصادر نشطة';
	@override String get settingsTitle => 'أقسام الصفحة الرئيسية';
	@override String get sourceModeActive => 'وضع استكشاف المصادر نشط';
	@override String get sourceModeBannerDesc => 'تدعم إضافات المحتوى خلاصة رائجة واحدة فقط. بدّل إلى وضع استكشاف المتتبع لفتح الفئات المخصصة.';
	@override String continueProgressSubtitle({required String mediaType}) => '${mediaType} • متابعة التقدم';
	@override String get autoSource => 'مصدر تلقائي';
	@override String get addSection => 'إضافة قسم';
	@override String get editSection => 'تعديل القسم';
	@override String get sectionOptions => 'خيارات القسم';
	@override String get sectionType => 'نوع القسم';
	@override String get discoveryFeed => 'خلاصة الاستكشاف';
	@override String get continueProgress => 'متابعة التقدم';
	@override String get libraryList => 'قائمة المكتبة';
	@override String get allAdded => ' (تمت إضافة الكل)';
	@override String get alreadyAdded => ' (مضاف بالفعل)';
	@override String get mediaType => 'نوع الوسائط';
	@override String get category => 'الفئة';
	@override String get categoriesLockedHelper => 'الفئات مقفلة على الرائج في وضع استكشاف المصادر.';
	@override String get listToDisplay => 'القائمة للعرض';
	@override String get dataSource => 'مصدر البيانات';
	@override String get autoDefault => 'تلقائي (افتراضي)';
	@override String get sectionTitle => 'عنوان القسم';
	@override String myStatusPrefix({required String status}) => '${status} الخاصة بي';
}

// Path: discovery
class _Translations$discovery$ar extends Translations$discovery$en {
	_Translations$discovery$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get searchHint => 'ابحث عن أنمي، مانجا، شخصيات...';
	@override String get noResults => 'لم يتم العثور على نتائج';
	@override String get genres => 'التصنيفات';
	@override String get seasons => 'المواسم';
	@override String get year => 'السنة';
	@override String get format => 'الصيغة';
	@override String get status => 'الحالة';
	@override String get noSupportedMediaTypes => 'لا توجد أنواع وسائط مدعومة';
	@override String get enableCompatibleMedia => 'فعّل نوع وسائط متوافقًا أو غيّر مزوّد الاستكشاف.';
	@override String get failedLoadSearch => 'تعذّر تحميل نتائج البحث';
	@override String get changeMediaType => 'تغيير نوع الوسائط';
	@override String get chooseMediaType => 'اختيار نوع الوسائط';
	@override String get failedLoadResults => 'تعذّر تحميل النتائج';
	@override String get tryDifferentSearch => 'جرّب عبارة بحث أخرى أو امسح عوامل التصفية النشطة.';
	@override String get applyFilters => 'تطبيق عوامل التصفية';
	@override String get switchSource => 'تبديل المصدر';
	@override String get categories => 'الفئات';
}

// Path: details
class _Translations$details$ar extends Translations$details$en {
	_Translations$details$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get episodes => 'الحلقات';
	@override String get chapters => 'الفصول';
	@override String get synopsis => 'القصة';
	@override String get genres => 'التصنيفات';
	@override String get status => 'الحالة';
	@override String get airingDate => 'تاريخ العرض';
	@override String get score => 'التقييم';
	@override String get rank => 'الترتيب';
	@override String get studios => 'الاستوديو';
	@override String get author => 'المؤلف';
	@override String get watchNow => 'شاهد الآن';
	@override String get readNow => 'اقرأ الآن';
	@override String get addToLibrary => 'إضافة إلى المكتبة';
	@override String get inLibrary => 'في المكتبة';
	@override String get shareMedia => 'مشاركة العمل';
	@override String get characters => 'الشخصيات';
	@override String get staff => 'طاقم العمل';
	@override String get trailers => 'العروض الترويجية';
	@override String get relations => 'الأعمال المرتبطة';
	@override String get recommendations => 'اقتراحات مشابهة';
	@override String get noEpisodesFound => 'لم يتم العثور على حلقات لهذا المصدر';
	@override String get noChaptersFound => 'لم يتم العثور على فصول لهذا المصدر';
	@override String get about => 'حول';
	@override String get discussion => 'مناقشة';
	@override String get information => 'معلومات';
	@override String get studio => 'الاستوديو';
	@override String get duration => 'المدة';
	@override String minutes({required int count}) => '${count} دقيقة';
	@override String get volumes => 'المجلدات';
	@override String get favorites => 'المفضلة';
	@override String get popularity => 'الشعبية';
	@override String get alternativeTitles => 'عناوين بديلة';
	@override String get tags => 'الوسوم';
	@override String get externalLinks => 'روابط خارجية';
	@override String get addTracker => 'إضافة متتبع';
	@override String get manageTrackers => 'إدارة المتتبعات';
	@override String get syncError => 'خطأ في المزامنة';
	@override String get manualMatch => 'مطابقة يدوية';
	@override String get retrySearch => 'إعادة البحث';
	@override String get english => 'الإنجليزية';
	@override String get romaji => 'روماجي';
	@override String get native => 'اللغة الأصلية';
	@override String get synonyms => 'مرادفات';
	@override String get notReleased => 'لم يُصدر بعد';
}

// Path: player
class _Translations$player$ar extends Translations$player$en {
	_Translations$player$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get quality => 'الجودة';
	@override String get server => 'السيرفر';
	@override String get speed => 'سرعة التشغيل';
	@override String get audioTrack => 'المسار الصوتي';
	@override String get subtitleTrack => 'الترجمة';
	@override String get autoPlay => 'تشغيل تلقائي';
	@override String get autoSkipIntro => 'تخطي البداية تلقائياً';
	@override String get autoSkipOutro => 'تخطي النهاية تلقائياً';
	@override String get nextEpisode => 'الحلقة التالية';
	@override String get previousEpisode => 'الحلقة السابقة';
	@override String get lockControls => 'قفل الشاشة';
	@override String get unlockControls => 'إلغاء القفل';
	@override String get aspectRatio => 'نسبة الأبعاد';
	@override String get fitToScreen => 'ملء الشاشة';
	@override String get playbackError => 'خطأ في التشغيل';
	@override String get sourceUnavailable => 'المصدر غير متاح، يرجى تجربة سيرفر آخر';
	@override String get buffering => 'جارٍ التحميل المؤقت...';
	@override String get subtitleTranslation => 'ترجمة الترجمات';
	@override String get subtitleTargetLanguage => 'لغة الترجمة المطلوبة';
	@override String get videoEngineSection => 'محرك الفيديو والتفضيلات';
	@override String get mediaKitTitle => 'Media Kit (MPV)';
	@override String get mediaKitSubtitle => 'محرك تشغيل مستقل مع دعم متقدم للترجمة والمظللات';
	@override String get betterPlayerTitle => 'Better Player (ExoPlayer)';
	@override String get betterPlayerSubtitle => 'محرك عرض الفيديو الأصلي الرسمي لنظام Android';
	@override String get playbackDefaultsSection => 'إعدادات التشغيل الافتراضية';
	@override String get defaultServerType => 'نوع الخادم الافتراضي (مترجم / مدبلج)';
	@override String get serverAny => 'أي';
	@override String get defaultVideoQuality => 'جودة الفيديو الافتراضية';
	@override String get customOption => 'مخصص...';
	@override String get customVideoQualityTitle => 'جودة فيديو مخصصة';
	@override String get customVideoQualityHint => 'مثال: 4K, 2160p, 1440p, 1080p';
	@override String get defaultAudioLang => 'لغة الصوت الافتراضية';
	@override String get customAudioLangTitle => 'لغة صوت مخصصة';
	@override String get customAudioLangHint => 'مثال: jpn, eng, spa, de';
	@override String get defaultSubtitleLang => 'لغة الترجمة الافتراضية';
	@override String get customSubtitleLangTitle => 'لغة ترجمة مخصصة';
	@override String get customSubtitleLangHint => 'مثال: eng, spa, ger, ja';
	@override String get autoNextQuickSkipSection => 'التالي التلقائي والتخطي السريع';
	@override String get autoSwitchNextEpisode => 'التبديل التلقائي للحلقة التالية';
	@override String get autoSwitchNextEpisodeSubtitle => 'تحميل الحلقة التالية تلقائيًا عند انتهاء العد التنازلي أو الفيديو';
	@override String get nextEpisodePromptThreshold => 'توقيت إشعار الحلقة التالية';
	@override String secondsBeforeEnd({required String seconds}) => 'قبل النهاية بـ ${seconds} ثانية';
	@override String get showQuickSkip => 'إظهار زر التخطي السريع';
	@override String get showQuickSkipSubtitle => 'عرض زر التقديم السريع (+X ث) أثناء التشغيل';
	@override String get quickSkipDuration => 'مدة التخطي السريع';
	@override String get subtitlesGesturesSection => 'الترجمة والإيماءات';
	@override String get subtitlePreferences => 'تفضيلات الترجمة';
	@override String get subtitlePreferencesSubtitle => 'تخصيص مظهر الترجمة ومحرك العرض';
	@override String get subtitleTranslationSubtitle => 'إعداد مزودي الترجمة بالذكاء الاصطناعي ومفاتيح API والترجمة التلقائية';
	@override String get gestureArea => 'منطقة الإيماءات';
	@override String get gestureAreaSubtitle => 'تخصيص المناطق النشطة للصوت والسطوع';
	@override String get enableGestures => 'تفعيل الإيماءات';
	@override String get enableGesturesSubtitle => 'السماح بالسحب للتقديم وتغيير الصوت والسطوع';
	@override String get swapVolumeBrightness => 'تبديل الصوت والسطوع';
	@override String get swapVolumeBrightnessSubtitle => 'وضع الصوت على اليسار والسطوع على اليمين';
	@override String get pipTitle => 'صورة داخل صورة';
	@override String get pipBehavior => 'سلوك صورة داخل صورة';
	@override String get pauseOnInactive => 'الإيقاف المؤقت عند فتح لوحة الإشعارات أو التحكم';
	@override String get pauseOnInactiveSubtitle => 'إيقاف التشغيل مؤقتًا تلقائيًا عند سحب لوحة الإشعارات أو التحكم';
	@override String get playback => 'تشغيل';
	@override String get selectQuality => 'اختيار الجودة';
	@override String get playbackSpeed => 'سرعة التشغيل';
	@override String get videoQuality => 'جودة الفيديو';
	@override String get playerSettings => 'إعدادات المشغّل';
	@override String get keyboardShortcuts => 'اختصارات لوحة المفاتيح';
	@override String get noServers => 'لا توجد خوادم متاحة';
}

// Path: reader
class _Translations$reader$ar extends Translations$reader$en {
	_Translations$reader$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get mode => 'وضع القراءة';
	@override String get modeWebtoon => 'ويبتون (رأسي مستمر)';
	@override String get modePaged => 'صفحات منفصلة';
	@override String get modeContinuous => 'أفقي مستمر';
	@override String get readingDirection => 'اتجاه القراءة';
	@override String get leftToRight => 'من اليسار إلى اليمين';
	@override String get rightToLeft => 'من اليمين إلى اليسار (مانجا)';
	@override String get vertical => 'رأسي';
	@override String get backgroundColor => 'لون الخلفية';
	@override String get fitWidth => 'ملاءمة العرض';
	@override String get fitHeight => 'ملاءمة الارتفاع';
	@override String get zoom => 'تكبير';
	@override String pageNumber({required int current, required int total}) => 'صفحة ${current} من ${total}';
	@override String get previousChapter => 'الفصل السابق';
	@override String get nextChapter => 'الفصل التالي';
	@override String get previousPage => 'الصفحة السابقة';
	@override String get nextPage => 'الصفحة التالية';
	@override String get chaptersList => 'قائمة الفصول';
	@override String get settings => 'إعدادات القارئ';
	@override String get bgBlack => 'أسود';
	@override String get bgDarkGrey => 'رمادي داكن';
	@override String get bgWhite => 'أبيض';
	@override String get pageTransition => 'انتقال الصفحة';
	@override String get controlsBehavior => 'التحكم والسلوك';
	@override String get miniStatusPill => 'شريط الحالة المصغر';
	@override String get miniStatusPillSubtitle => 'إظهار رقم الصفحة والتقدم عند إخفاء عناصر التحكم';
	@override String get tapToTurnPages => 'انقر لقلب الصفحات';
	@override String get tapToTurnPagesSubtitle => 'انقر على حواف الشاشة لقلب الصفحات، والوسط لإظهار عناصر التحكم';
	@override String get keepScreenAwake => 'إبقاء الشاشة مضاءة';
	@override String get keepScreenAwakeSubtitle => 'منع إطفاء الشاشة أثناء القراءة';
	@override String get failedLoadChapters => 'تعذّر تحميل الفصول';
	@override String get failedLoadPages => 'تعذّر تحميل الصفحات';
	@override String get emptyChapter => 'فصل فارغ';
	@override String get noReadableText => 'لم يتم العثور على نص قابل للقراءة.';
	@override String get autoScroll => 'تمرير تلقائي';
	@override String get stopAutoScroll => 'إيقاف التمرير التلقائي';
}

// Path: library
class _Translations$library$ar extends Translations$library$en {
	_Translations$library$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get animeTab => 'أنمي';
	@override String get mangaTab => 'مانجا';
	@override String get empty => 'مكتبتك فارغة';
	@override String get emptyDescription => 'أضف أعمال الأنمي والمانجا المفضلة لديك هنا';
	@override String get fromLibrary => 'من المكتبة';
	@override String get cloud => 'المكتبة السحابية';
	@override String get local => 'المكتبة المحلية';
	@override String get emptyList => 'القائمة فارغة';
	@override String get failedLoad => 'تعذّر تحميل المكتبة';
}

// Path: tracking
class _Translations$tracking$ar extends Translations$tracking$en {
	_Translations$tracking$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'مزامنة التتبع';
	@override String connectedAs({required String username}) => 'متصل كـ ${username}';
	@override String get notConnected => 'غير متصل';
	@override String get connectAnilist => 'ربط AniList';
	@override String get connectMal => 'ربط MyAnimeList';
	@override String get statusWatching => 'أشاهده حالياً';
	@override String get statusReading => 'أقرأه حالياً';
	@override String get statusCompleted => 'مكتمل';
	@override String get statusPlanToWatch => 'مخطط لمشاهدته';
	@override String get statusPlanToRead => 'مخطط لقراءته';
	@override String get statusOnHold => 'معلق';
	@override String get statusDropped => 'متروك';
	@override String get updateProgress => 'تحديث التقدم';
	@override String get score => 'التقييم';
	@override String get syncTitle => 'التتبع والمزامنة';
	@override String credentialsTitle({required String tracker}) => 'بيانات اعتماد ${tracker}';
	@override String get credentialsBody => 'أدخل معرف العميل والسر الخاصين بك لتجاوز بيانات الاعتماد الافتراضية.\nاتركه فارغًا أو انقر على إعادة تعيين لاستخدام الافتراضي.';
	@override String activeRedirectUri({required String mode}) => 'عنوان إعادة التوجيه النشط (وضع ${mode}):';
	@override String get clientId => 'معرف العميل';
	@override String get clientSecret => 'سر العميل';
	@override String get leaveEmptyDefault => 'اتركه فارغًا للافتراضي';
	@override String credentialsResetSnack({required String tracker}) => 'تمت إعادة تعيين بيانات اعتماد ${tracker} إلى الافتراضي';
	@override String get oAuthMethod => 'طريقة مصادقة OAuth';
	@override String get authAuto => 'تلقائي';
	@override String get authBrowser => 'المتصفح';
	@override String get authWebview => 'WebView';
	@override String get syncThreshold => 'عتبة المزامنة';
	@override String syncThresholdSubtitle({required String percent}) => 'تحديد الحلقة كمشاهدة بعد ${percent}% من المدة';
	@override String get automationSection => 'الأتمتة';
	@override String get autoLink => 'ربط المتتبعات تلقائيًا';
	@override String get autoLinkSubtitle => 'إنشاء ارتباطات تلقائيًا مع المتتبعات النشطة عند العثور على معرفات مطابقة';
	@override String get autoLinkSheetHeading => 'ربط إدخالات المتتبع تلقائيًا';
	@override String get autoLinkSheetBody => 'عادةً ما تحتاج إلى ربط الأنمي والمانجا يدويًا. عند تفعيل الربط التلقائي، ينشئ ShonenX ارتباطات تلقائيًا عند العثور على معرفات مطابقة.';
	@override String get autoLinkSheetHighlight => 'إذا كان العمل موجودًا بالفعل في مكتبة المتتبع السحابي، فستظهر حالته وتقدمه فورًا وتتم مزامنة الحلقات والفصول تلقائيًا.';
	@override String get bestResultsPrefix => 'لأفضل النتائج: ';
	@override String get bestResultsBody => 'استخدم نفس الخدمة لكل من مصدر الاستكشاف والمتتبع الأساسي (مثل AniList + AniList).';
	@override String get autoLinkFooter => 'عند التعطيل، لن يتم إنشاء ارتباطات تلقائيًا ولن تتم مزامنة الوسائط غير المرتبطة.';
	@override String get trackersSection => 'المتتبعات';
	@override String get guest => 'ضيف';
	@override String get primaryBadge => ' (أساسي)';
	@override String get loggingIn => 'جارٍ تسجيل الدخول...';
	@override String loggedInAs({required String username}) => 'تم تسجيل الدخول باسم ${username}';
	@override String get missingApiCreds => 'بيانات اعتماد API مفقودة';
	@override String get notLoggedIn => 'غير مسجل الدخول';
	@override String get customApiCredsTooltip => 'بيانات اعتماد API مخصصة';
	@override String get addCredentials => 'إضافة بيانات الاعتماد';
	@override String get login => 'تسجيل الدخول';
	@override String get manageTrackers => 'إدارة المتتبعات';
	@override String get refreshProfile => 'تحديث الملف الشخصي';
	@override String get saveChanges => 'حفظ التغييرات';
	@override String get about => 'حول التطبيق';
}

// Path: downloads
class _Translations$downloads$ar extends Translations$downloads$en {
	_Translations$downloads$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'التنزيلات';
	@override String get active => 'قيد التنزيل';
	@override String get completed => 'مكتملة';
	@override String get pauseAll => 'إيقاف الكل مؤقتاً';
	@override String get resumeAll => 'استئناف الكل';
	@override String get cancelAll => 'إلغاء الكل';
	@override String get noDownloads => 'لا توجد تنزيلات حتى الآن';
	@override String get deleteConfirm => 'هل أنت متأكد من حذف هذا التنزيل؟';
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count,
		zero: 'لا توجد تنزيلات',
		one: 'تنزيل واحد',
		two: 'تنزيلان',
		few: '${count} تنزيلات',
		many: '${count} تنزيلاً',
		other: '${count} تنزيل',
	);
	@override String get queue => 'قائمة الانتظار';
	@override String get offlineFiles => 'الملفات دون اتصال';
	@override String get queueEmpty => 'قائمة الانتظار فارغة';
	@override String get queueEmptySubtitle => 'ستظهر التنزيلات النشطة هنا';
	@override String get clearCompleted => 'مسح المكتمل';
	@override String get failedLoadQueue => 'تعذّر تحميل قائمة التنزيلات';
	@override String get noFiles => 'لا توجد ملفات منزّلة';
	@override String get noMatchingFiles => 'لا توجد تنزيلات مطابقة';
	@override String get deleteFolder => 'حذف المجلد';
	@override String get emptyFolder => 'المجلد فارغ';
	@override String get batchDownload => 'تنزيل دفعة واحدة';
	@override String get downloadChapter => 'تنزيل الفصل';
	@override String get downloadStarted => 'بدأ التنزيل';
	@override String get deleteDownload => 'حذف التنزيل';
	@override String get downloadedFilesSubtitle => 'ستظهر الحلقات والفصول المنزّلة هنا.';
	@override String get couldNotLoadFiles => 'تعذّر تحميل الملفات المنزّلة';
}

// Path: settings
class _Translations$settings$ar extends Translations$settings$en {
	_Translations$settings$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'الإعدادات';
	@override String get general => 'عام';
	@override String get appearance => 'المظهر';
	@override String get appearanceSubtitle => 'السمة، أسود داكن، ألوان التمييز';
	@override String get player => 'المشغل';
	@override String get playerSubtitle => 'الإيماءات، الجودة الافتراضية، التخطي';
	@override String get reader => 'القارئ';
	@override String get readerSubtitle => 'وضع القراءة، الخلفية، المقياس';
	@override String get extensions => 'الإضافات';
	@override String get extensionsSubtitle => 'محركات التشغيل والمصادر الخارجية';
	@override String get addons => 'الملحقات';
	@override String get addonsSubtitle => 'محركات التورنت وخوادم البث المباشر';
	@override String get downloads => 'التنزيلات';
	@override String get downloadsSubtitle => 'مسار التنزيل، تسمية الملفات';
	@override String get content => 'المحتوى';
	@override String get contentSubtitle => 'عوامل التصفية، تبديل محتوى البالغين 18+';
	@override String get security => 'الأمان والخصوصية';
	@override String get securitySubtitle => 'قفل برمز PIN، البصمة، حماية التطبيق';
	@override String get tracking => 'المزامنة والتتبع';
	@override String get trackingSubtitle => 'ربط حسابات AniList و MyAnimeList';
	@override String get backup => 'النسخ الاحتياطي والاستعادة';
	@override String get backupSubtitle => 'تصدير أو استيراد بياناتك';
	@override String get ui => 'واجهة المستخدم';
	@override String get uiSubtitle => 'نمط البطاقات، التخطيط';
	@override String get home => 'الشاشة الرئيسية';
	@override String get homeSubtitle => 'إعدادات أقسام الشاشة الرئيسية';
	@override String get notifications => 'الإشعارات';
	@override String get notificationsSubtitle => 'إدارة الاشتراكات والتنبيهات';
	@override String get cache => 'إدارة الذاكرة المؤقتة';
	@override String get cacheSubtitle => 'مسح الصور والملفات المؤقتة';
	@override String get updates => 'التحديثات';
	@override String get updatesSubtitle => 'التحقق من التحديثات وإصدارات التطبيق';
	@override String get about => 'حول التطبيق';
	@override String get aboutSubtitle => 'الإصدار، المطور، والروابط';
	@override String get discordRpc => 'Discord Rich Presence';
	@override String get discordRpcSubtitle => 'مشاركة حالة المشاهدة على ديسكورد';
	@override String get troubleshoot => 'استكشاف الأخطاء وإصلاحها';
	@override String get troubleshootSubtitle => 'إصلاح الحلقات المفقودة والمطابقات';
	@override String get debug => 'التصحيح';
	@override String get debugSubtitle => 'اختبار الإشعارات ومكونات الواجهة';
	@override String get logs => 'السجلات';
	@override String get logsSubtitle => 'عرض، نسخ، وتصدير سجلات التطبيق';
	@override String get permissions => 'الأذونات';
	@override String get permissionsSubtitle => 'إدارة أذونات النظام';
	@override String get support => 'الدعم';
	@override String get dataSync => 'البيانات والمزامنة';
	@override String get misc => 'متنوع';
	@override String get integrations => 'التكاملات الخارجية';
	@override String get advanced => 'متقدم';
	@override String get language => 'اللغة';
	@override String get languageSubtitle => 'اختيار لغة واجهة التطبيق (العربية)';
	@override String get systemDefault => 'حسب النظام الافتراضي';
	@override String get themeMode => 'نمط السمة';
	@override String get themeSystem => 'النظام';
	@override String get themeLight => 'فاتح';
	@override String get themeDark => 'داكن';
	@override String get amoled => 'AMOLED (أسود نقي)';
	@override String get dynamicColor => 'ألوان ديناميكية';
	@override String get accentColor => 'لون التمييز';
	@override String get uiScaling => 'مقياس الواجهة';
	@override String get roundness => 'استدارة الحواف';
	@override String get adultContent => 'محتوى البالغين +18';
	@override String get titleLanguage => 'لغة عناوين الأعمال المفضلة';
	@override String get clearCache => 'مسح الذاكرة المؤقتة';
	@override String get cacheCleared => 'تم مسح الذاكرة المؤقتة بنجاح';
	@override String get checkUpdates => 'التحقق من وجود تحديثات';
	@override String version({required String version}) => 'الإصدار ${version}';
	@override String get themes => 'السمات';
	@override String get effects => 'التأثيرات';
	@override String get wallpaper => 'الخلفية';
	@override String get resetDefaults => 'استعادة الافتراضيات';
	@override String get themeResetSuccess => 'تم استعادة إعدادات السمة الافتراضية';
	@override String get mode => 'الوضع';
	@override String get display => 'العرض';
	@override String get storage => 'التخزين';
	@override String get location => 'موقع التنزيل';
	@override String get filters => 'عوامل التصفية';
	@override String get safe => 'آمن';
	@override String get mixed => 'مختلط';
	@override String get adultOnly => 'للبالغين فقط (+18)';
	@override String get links => 'الروابط';
	@override String get reportIssue => 'الإبلاغ عن مشكلة';
	@override String get developer => 'المطور';
	@override String get contributors => 'المساهمون';
	@override String get maxCacheSize => 'الحد الأقصى لحجم التخزين المؤقت';
	@override String get clearEntireCache => 'مسح التخزين المؤقت بالكامل';
	@override String get supportDevelopment => 'دعم التطوير';
	@override String get supportDevelopmentSubtitle => 'اشترِ لي قهوةً لإبقاء المشروع حيًّا وخالٍ من الإعلانات!';
	@override String get info => 'معلومات';
	@override String get customize => 'تخصيص';
	@override String get advancedSettings => 'الإعدادات';
	@override String get colorSource => 'مصدر الألوان';
	@override String get colorSourceDynamicNote => 'يتم إدارة مخطط الألوان بواسطة الألوان الديناميكية.';
	@override String get colorTweaks => 'تعديلات الألوان';
	@override String get dynamicColorSubtitle => 'يستخدم ألوان الخلفية';
	@override String get amoledSubtitle => 'يوفر البطارية على شاشات OLED';
	@override String get amoledDisabledWithWallpaper => 'معطل عند تعيين صورة خلفية';
	@override String get themeVariantTitle => 'مزج الألوان';
	@override String get themeVariantSubtitle => 'كيفية مزج ألوان النظام في لوحة الألوان';
	@override String get themeStyle => 'نمط مزج الألوان';
	@override String get swapColors => 'تبديل الألوان';
	@override String get swapColorsSubtitle => 'تبديل الألوان الأساسية والثانوية';
	@override String get presets => 'الإعدادات المسبقة';
	@override String get themePresetsTitle => 'إعدادات السمة والمعرض';
	@override String get themePresetsSubtitle => 'استكشف السمات واستورد/صدّر إعدادات JSON';
	@override String get exclusiveThemes => 'السمات الحصرية';
	@override String get standardSchemes => 'مخططات الألوان القياسية';
	@override String get exclusiveSchemes => 'مخططات الألوان الحصرية';
	@override String get topGeneratedSchemes => 'أفضل المخططات المولدة';
	@override String get followSystemLanguage => 'اتبع لغة النظام';
	@override String translationCoverage({required Object percent, required Object translated, required Object total}) => '${percent}% مترجمة · ${translated}/${total}';
	@override String get translationCoverageNote => 'تغطية نصوص الواجهة المسجّلة. تُعرض الترجمات الناقصة بالإنجليزية. قد تتضمن بعض الشاشات نصوصًا غير مترجمة.';
	@override String get immersiveMode => 'وضع ملء الشاشة';
	@override String get shellCustomizer => 'تخصيص واجهة التطبيق';
	@override String get style => 'النمط';
	@override String get layout => 'التخطيط';
	@override String get lineHeight => 'ارتفاع السطر';
}

// Path: tv
class _Translations$tv$ar extends Translations$tv$en {
	_Translations$tv$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'ShonenX تلفاز';
	@override String get home => 'الرئيسية';
	@override String get discover => 'استكشاف';
	@override String get library => 'المكتبة';
	@override String get settings => 'الإعدادات';
}

// Path: episodes
class _Translations$episodes$ar extends Translations$episodes$en {
	_Translations$episodes$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count,
		zero: 'لا توجد حلقات',
		one: 'حلقة واحدة',
		two: 'حلقتان',
		few: '${count} حلقات',
		many: '${count} حلقة',
		other: '${count} حلقة',
	);
}

// Path: chapters
class _Translations$chapters$ar extends Translations$chapters$en {
	_Translations$chapters$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count,
		zero: 'لا توجد فصول',
		one: 'فصل واحد',
		two: 'فصلان',
		few: '${count} فصول',
		many: '${count} فصلاً',
		other: '${count} فصل',
	);
}

// Path: results
class _Translations$results$ar extends Translations$results$en {
	_Translations$results$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count,
		zero: 'لا توجد نتائج',
		one: 'نتيجة واحدة',
		two: 'نتيجتان',
		few: '${count} نتائج',
		many: '${count} نتيجة',
		other: '${count} نتيجة',
	);
}

// Path: notifications
class _Translations$notifications$ar extends Translations$notifications$en {
	_Translations$notifications$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count,
		zero: 'لا توجد إشعارات',
		one: 'إشعار واحد',
		two: 'إشعاران',
		few: '${count} إشعارات',
		many: '${count} إشعاراً',
		other: '${count} إشعار',
	);
	@override String get manageTitle => 'إدارة إشعارات الأنمي';
	@override String get emptyTitle => 'لا توجد اشتراكات بعد';
	@override String get emptySubtitle => 'يمكنك تفعيل إشعارات الحلقات القادمة مباشرة من صفحة تفاصيل الأنمي.';
	@override String get upcoming => 'القادمة';
	@override String get allSubscriptions => 'جميع الاشتراكات';
	@override String get followingSeason => 'متابعة الموسم';
	@override String get followingNextEp => 'متابعة الحلقة القادمة';
	@override String nextReminder({required String time}) => 'التذكير التالي: ${time}';
}

// Path: items
class _Translations$items$ar extends Translations$items$en {
	_Translations$items$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String selected({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count,
		one: 'تم تحديد عنصر واحد',
		two: 'تم تحديد عنصرين',
		few: 'تم تحديد ${count} عناصر',
		many: 'تم تحديد ${count} عنصراً',
		other: 'تم تحديد ${count} عنصر',
	);
}

// Path: history
class _Translations$history$ar extends Translations$history$en {
	_Translations$history$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get searchHint => 'البحث في السجل...';
	@override String get empty => 'لم يتم العثور على سجل';
	@override String get selectItems => 'تحديد العناصر';
	@override String get selectAll => 'تحديد الكل';
	@override String get deselectAll => 'إلغاء تحديد الكل';
	@override String get pickUpWhereYouLeftOff => 'تابع من حيث توقفت';
	@override String get selectItemsToDelete => 'حدد العناصر المراد حذفها';
	@override String get deleteSelected => 'حذف المحدد';
	@override String get cancelSelection => 'إلغاء التحديد';
	@override String deletedCount({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count,
		zero: 'لم يتم حذف أي عنصر من السجل',
		one: 'تم حذف عنصر واحد من السجل',
		two: 'تم حذف عنصرين من السجل',
		few: 'تم حذف ${count} عناصر من السجل',
		many: 'تم حذف ${count} عنصرًا من السجل',
		other: 'تم حذف ${count} عنصر من السجل',
	);
	@override String get removed => 'تمت الإزالة من السجل';
	@override String get openDetails => 'عرض التفاصيل (بدون تشغيل)';
	@override String get failedLoad => 'تعذّر تحميل السجل';
	@override String get noMatchingItems => 'لا توجد عناصر سجل مطابقة';
}

// Path: ui
class _Translations$ui$ar extends Translations$ui$en {
	_Translations$ui$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get settingsExperimental => 'تجريبي';
	@override String get settingsLayoutMotion => 'التخطيط والحركة';
	@override String get settingsLayoutMotionSubtitle => 'تحجيم عام وحركة الأوراق — ألوان السمات موجودة تحت المظهر';
	@override String get settingsHomeScreen => 'الشاشة الرئيسية';
	@override String get settingsMediaCards => 'بطاقات الوسائط';
	@override String get settingsEpisodes => 'الحلقات';
	@override String get settingsNavigationBar => 'شريط التنقل';
	@override String get settingsExperimentalTvTitle => 'تلفاز تجريبي / واجهة جديدة';
	@override String get settingsExperimentalTvSubtitle => 'واجهة سينمائية مكانية مصممة للتحكم عبر D-pad وجهاز التحكم عن بُعد ولوحة المفاتيح';
	@override String get settingsSizingTitle => 'الحجم والزوايا';
	@override String get settingsSizingSubtitle => 'ضبط نصف قطر الزوايا ومقياس العناصر ومقياس النص';
	@override String get settingsSheetPhysicsTitle => 'فيزياء الأوراق';
	@override String get settingsSheetPhysicsSubtitle => 'ضبط فيزياء حركة الأوراق السفلية';
	@override String get settingsSheetPhysicsHammer => 'مطرقة';
	@override String get settingsSheetPhysicsSlideUp => 'انزلاق للأعلى';
	@override String get settingsHeaderStyleTitle => 'نمط الترويسة';
	@override String get settingsHeaderStyleSubtitle => 'اختر تخطيط ترويسة الشاشة الرئيسية';
	@override String get settingsCardStyleTitle => 'نمط البطاقة';
	@override String get settingsCardStyleSubtitle => 'نمط بطاقات الوسائط في الرئيسية والاستكشاف';
	@override String get settingsContinueWatchingTitle => 'نمط متابعة المشاهدة';
	@override String get settingsContinueWatchingSubtitle => 'نمط البطاقات في صف متابعة المشاهدة';
	@override String get settingsContinueReadingTitle => 'نمط متابعة القراءة';
	@override String get settingsContinueReadingSubtitle => 'نمط البطاقات في صف متابعة القراءة';
	@override String get settingsEpisodeViewTitle => 'تخطيط الحلقات / الفصول';
	@override String get settingsEpisodeViewSubtitle => 'وضع العرض الافتراضي لقوائم الحلقات';
	@override String get settingsNavBarTitle => 'نمط شريط التنقل';
	@override String get settingsNavBarSubtitle => 'نمط شريط التنقل السفلي';
}

// Path: about
class _Translations$about$ar extends Translations$about$en {
	_Translations$about$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get checkUpdatesSubtitle => 'إعدادات التحديث وخيارات الإصدارات التجريبية';
	@override String get githubSubtitle => 'الكود المصدري والإصدارات';
	@override String get discordSubtitle => 'انضم إلى المجتمع';
	@override String get reportIssueSubtitle => 'هل وجدت خطأً؟ أخبرنا';
	@override String get loadingContributors => 'جارٍ تحميل المساهمين...';
	@override String get failedContributors => 'فشل تحميل المساهمين';
	@override String contributionsCount({required String count}) => '${count} مساهمة';
}

// Path: addons
class _Translations$addons$ar extends Translations$addons$en {
	_Translations$addons$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get updatesAvailable => 'تحديثات متوفرة للإضافات.';
	@override String get upToDate => 'جميع الإضافات محدثة.';
	@override String checkFailed({required String error}) => 'فشل التحقق من التحديثات: ${error}';
	@override String get downloadInProgress => 'التنزيل قيد التقدم...';
	@override String installFailed({required String name, required String error}) => 'فشل تثبيت ${name}: ${error}';
	@override String updateAvailableDialog({required String name}) => 'يتوفر تحديث لـ ${name}.';
	@override String installedActiveDialog({required String name}) => '${name} مثبت ونشط.';
	@override String get actionUpdate => 'تحديث';
	@override String get actionUninstall => 'إلغاء التثبيت';
	@override String get actionInstall => 'تثبيت';
	@override String get actionInstalled => 'مثبت';
	@override String updateFailed({required String name, required String error}) => 'فشل تحديث ${name}: ${error}';
	@override String uninstalled({required String name}) => 'تم إلغاء تثبيت ${name}';
	@override String uninstallFailed({required String name, required String error}) => 'فشل إلغاء تثبيت ${name}: ${error}';
	@override String get availableSection => 'الإضافات المتوفرة';
	@override String get noneRegistered => 'لا توجد إضافات مسجلة.';
	@override String get maintenanceSection => 'الصيانة';
	@override String get checkUpdatesSubtitle => 'البحث عن إصدارات جديدة للإضافات المثبتة';
}

// Path: cache
class _Translations$cache$ar extends Translations$cache$en {
	_Translations$cache$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get storageUsage => 'استخدام التخزين';
	@override String usedOutOf({required String used, required String total}) => 'تم استخدام ${used} ميجابايت من ${total}';
	@override String get isarActive => 'تخزين قاعدة بيانات Isar نشط';
	@override String get sectionTitle => 'إعدادات التخزين المؤقت';
	@override String get enableHttp => 'تفعيل التخزين المؤقت لـ HTTP';
	@override String get enableHttpSubtitle => 'تخزين استجابات الشبكة مؤقتًا لتحميل الصفحات بشكل أسرع وتوفير البيانات.';
	@override String get bypassTitle => 'تجاوز التخزين المؤقت (تحديث إجباري)';
	@override String get bypassSubtitle => 'يجبر الجلب من الشبكة متجاوزًا النتائج المخزنة مؤقتًا.';
	@override String get globalActions => 'إجراءات عامة';
	@override String get clearEntireSubtitle => 'حذف جميع الملفات المخزنة مؤقتًا وسجلات الشبكة.';
}

// Path: content
class _Translations$content$ar extends Translations$content$en {
	_Translations$content$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get episodeMetadata => 'بيانات الحلقات';
	@override String get episodeMetadataProvider => 'مزود بيانات الحلقات';
	@override String get availableProviders => 'المزودون المتاحون';
	@override String get availableProvidersSubtitle => 'اختر المزود الذي يثري عناوين الحلقات والصور المصغرة.';
	@override String get providerAutoTitle => 'تلقائي (موصى به)';
	@override String get providerTenraiSubtitle => 'عناوين رسمية وتواريخ عرض وصور مصغرة من MyAnimeList';
	@override String get providerKitsuSubtitle => 'عناوين المجتمع والملخصات والصور المصغرة';
	@override String get providerAnizipSubtitle => 'عناوين وملخصات سريعة من AniList / MAL';
	@override String get providerDisabled => 'معطل';
	@override String get providerDisabledSubtitle => 'عناوين البث الخام بدون بيانات وصفية خارجية';
}

// Path: permissions
class _Translations$permissions$ar extends Translations$permissions$en {
	_Translations$permissions$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get systemSection => 'أذونات النظام';
	@override String get checking => 'جارٍ التحقق...';
	@override String get granted => 'ممنوح';
	@override String get denied => 'مرفوض';
	@override String get deniedLocked => 'مرفوض (مقفل)';
	@override String get restricted => 'مقيد';
	@override String get notifSubtitle => 'الإشعارات الفورية وتنبيهات إصدار الحلقات';
	@override String get batteryTitle => 'تجاهل تحسينات البطارية';
	@override String get batterySubtitle => 'إبقاء التنزيلات قيد التشغيل في الخلفية';
	@override String get exactAlarmsTitle => 'التنبيهات الدقيقة (Android 12+)';
	@override String get exactAlarmsSubtitle => 'جدولة تنبيهات البث بدقة دون تأخير من النظام';
	@override String get storageLegacyTitle => 'التخزين (Android 10 وما دون)';
	@override String get storageLegacySubtitle => 'حفظ التنزيلات على إصدارات Android الأقدم';
	@override String get manageStorageTitle => 'إدارة التخزين الخارجي (Android 11+)';
	@override String get manageStorageSubtitle => 'حفظ التنزيلات في مجلدات مخصصة على الجهاز';
	@override String get permanentlyDeniedNote => 'إذا تم رفض الإذن نهائيًا، فسيؤدي النقر عليه إلى فتح إعدادات التطبيق لمنحه يدويًا.';
}

// Path: source
class _Translations$source$ar extends Translations$source$en {
	_Translations$source$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String settingsTitle({required String name}) => 'إعدادات ${name}';
	@override String get settingsCfInactive => 'غير نشط (تجاوز Cloudflare المدمج مفعل)';
	@override String get settingsDefault => 'افتراضي';
	@override String get settingsCfDisableHint => 'عطّل "تجاوز Cloudflare المدمج" لاستخدام وكيل مخصص.';
	@override String get settingsMinOneOption => 'يجب تحديد خيار واحد على الأقل.';
	@override String get noSources => 'لا توجد مصادر متاحة';
	@override String get switchSource => 'تبديل المصدر';
	@override String get changeSource => 'تغيير المصدر';
	@override String get fixMatch => 'تصحيح المطابقة';
	@override String get noMatches => 'لم يتم العثور على تطابقات.';
	@override String get unableOpenWebsite => 'تعذّر فتح الموقع';
	@override String get retrySource => 'إعادة محاولة المصدر';
	@override String get searchSource => 'بحث في المصدر';
	@override String get failedLoadSources => 'تعذّر تحميل المصادر';
	@override String get selectSource => 'اختيار المصدر';
	@override String get selectSources => 'اختيار المصادر';
	@override String get loadingSources => 'جارٍ تحميل المصادر...';
	@override String get searchSources => 'البحث عن مصادر...';
}

// Path: updates
class _Translations$updates$ar extends Translations$updates$en {
	_Translations$updates$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get latestVersion => 'أنت تستخدم أحدث إصدار!';
	@override String get linuxSection => 'تثبيت وتحديث Linux';
	@override String get linuxOpenTitle => 'فتح مدير تحديثات Linux';
	@override String get linuxOpenSubtitle => 'مثبت تفاعلي، وإعدادات مستودع/أيقونة مخصصة، ومخرجات طرفية مباشرة';
	@override String get checkNow => 'التحقق الآن';
	@override String get checkNowSubtitle => 'جلب أحدث الإصدارات مباشرة من GitHub';
	@override String get checkButton => 'تحقق';
	@override String get preferences => 'التفضيلات';
	@override String get includePrerelease => 'تضمين الإصدارات التجريبية';
	@override String get includePrereleaseSubtitle => 'استلام الإصدارات المبكرة المميزة كإصدارات تجريبية على GitHub';
	@override String get autoCheck => 'التحقق التلقائي عند بدء التشغيل';
	@override String get autoCheckSubtitle => 'التحقق تلقائيًا من التحديثات عند تشغيل التطبيق';
	@override String get browseReleases => 'تصفح الإصدارات';
	@override String get browseReleasesSubtitle => 'انقر على إصدار لعرض سجل التغييرات الكامل وخيارات التنزيل';
	@override String get loadFailed => 'فشل تحميل الإصدارات.';
	@override String get noneFound => 'لم يتم العثور على إصدارات.';
}

// Path: backup
class _Translations$backup$ar extends Translations$backup$en {
	_Translations$backup$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get selectAtLeastOne => 'حدد فئة واحدة على الأقل للتصدير';
	@override String get saveDialogTitle => 'حفظ النسخة الاحتياطية';
	@override String get saved => 'تم حفظ النسخة الاحتياطية';
	@override String exportFailed({required String error}) => 'فشل التصدير: ${error}';
	@override String get fileEmpty => 'ملف النسخة الاحتياطية فارغ';
	@override String get noValidData => 'لم يتم العثور على بيانات صالحة في الملف';
	@override String invalidFile({required String error}) => 'ملف نسخة احتياطية غير صالح: ${error}';
	@override String get restoreSection => 'استعادة';
	@override String get restoreSectionSubtitle => 'استيراد البيانات من ملف نسخة احتياطية تم تصديرها مسبقًا';
	@override String get restoreFromFile => 'الاستعادة من ملف';
	@override String get restoreFromFileSubtitle => 'اختر ملف نسخة احتياطية .json لفحصه واستعادته';
	@override String get exportSection => 'تصدير';
	@override String get exportSectionSubtitle => 'اختر ما تريد تضمينه في ملف النسخة الاحتياطية';
	@override String localRecordsCount({required String count}) => '${count} سجل محلي';
	@override String get exporting => 'جارٍ التصدير…';
	@override String get saveBackup => 'حفظ النسخة الاحتياطية';
	@override String get shareBackup => 'مشاركة النسخة الاحتياطية';
	@override String get importPreviewTitle => 'معاينة الاستيراد';
	@override String get restoredSuccess => 'تمت استعادة النسخة الاحتياطية بنجاح';
	@override String importFailed({required String error}) => 'فشل الاستيراد: ${error}';
	@override String get importWarning => 'سيؤدي الاستيراد إلى استبدال البيانات الحالية للفئات المحددة.';
	@override String get categoriesSection => 'الفئات';
	@override String get confirmImport => 'تأكيد الاستيراد';
	@override String get importing => 'جارٍ الاستيراد…';
	@override String categoriesSelected({required String count}) => 'تم تحديد ${count} فئات';
	@override String itemsReplace({required String incoming, required String existing}) => '${incoming} عنصر ← يستبدل ${existing} موجود';
	@override String itemsCount({required String count}) => '${count} عنصر';
}

// Path: download
class _Translations$download$ar extends Translations$download$en {
	_Translations$download$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get organizationSection => 'التنظيم';
	@override String get createSubfolders => 'إنشاء مجلدات للأنمي';
	@override String get createSubfoldersSubtitle => 'تجميع الحلقات داخل مجلد باسم الأنمي';
	@override String get fileNameFormat => 'تنسيق اسم الملف';
	@override String previewFormat({required String preview}) => '↳ معاينة: ${preview}';
	@override String get networkSection => 'الشبكة والتكامل';
	@override String get wifiOnly => 'التنزيل عبر Wi-Fi فقط';
	@override String get wifiOnlySubtitle => 'إيقاف التنزيلات مؤقتًا عند الاتصال ببيانات الجوال';
	@override String get useOneDm => 'استخدام أداة التنزيل الخارجية (1DM)';
	@override String get useOneDmSubtitle => 'إرسال الروابط إلى تطبيقات خارجية بدلاً من المحرك المدمج';
	@override String get oneDmNotInstalled => 'تطبيق 1DM غير مثبت على جهازك. أداة تنزيل سريعة متعددة الخيوط لنظام Android.';
	@override String get whatIsOneDm => 'ما هو 1DM؟';
	@override String get aboutOneDmTitle => 'حول أداة التنزيل 1DM';
	@override String get aboutOneDmBody => '1DM هو تطبيق إدارة تنزيلات شهير لنظام Android يدعم حتى 32 اتصالاً متوازياً، والتنزيل في الخلفية، واستعادة الأخطاء الذكية.\n\nإذا كان مثبتًا، يمكن لـ ShonenX إرسال روابط تنزيل الحلقات مباشرة إلى 1DM.';
	@override String get getOnPlayStore => 'احصل عليه من Play Store';
	@override String get performanceSection => 'تحسينات الأداء';
	@override String get maxQueue => 'الحد الأقصى لقائمة الانتظار (التنزيلات المتزامنة)';
	@override String get maxQueueSubtitle => 'الحد الأقصى للتنزيلات النشطة في وقت واحد';
	@override String get maxSegments => 'الحد الأقصى للأجزاء المتزامنة (HLS)';
	@override String get maxSegmentsSubtitle => 'خيوط متوازية لأجزاء البث';
	@override String get remuxerPref => 'تفضيل أداة دمج HLS';
	@override String get locationChanged => 'تم تغيير موقع التنزيل بنجاح.';
	@override String get reviewFilesTitle => 'مراجعة الملفات للنقل';
	@override String movingTo({required String path}) => 'النقل إلى:\n${path}';
	@override String selectedOfTotal({required String selected, required String total}) => 'تم تحديد ${selected} من ${total}';
	@override String movedFiles({required String count}) => 'تم نقل ${count} ملفات وتحديث الموقع.';
	@override String moveSelectedBtn({required String count}) => 'نقل المحدد (${count}) وتغيير الموقع';
	@override String get changedLocationOnly => 'تم تغيير الموقع دون نقل الملفات.';
	@override String get changeLocationOnlyBtn => 'تغيير الموقع فقط (عدم نقل أي ملف)';
}

// Path: security
class _Translations$security$ar extends Translations$security$en {
	_Translations$security$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get appLockActive => 'قفل التطبيق نشط';
	@override String get appLockDisabled => 'قفل التطبيق معطل';
	@override String get protectedPinBio => 'محمي برمز PIN والقياسات الحيوية';
	@override String get protectedPin => 'محمي برمز PIN من 4 أرقام';
	@override String get setupPinPrompt => 'قم بإعداد رمز PIN لحماية بياناتك.';
	@override String get appLockSection => 'قفل التطبيق';
	@override String get enableAppLock => 'تفعيل قفل التطبيق';
	@override String get enableAppLockSubtitle => 'طلب المصادقة لفتح ShonenX';
	@override String get disableAppLock => 'تعطيل قفل التطبيق';
	@override String get disableAppLockSubtitle => 'أدخل رمز PIN لإيقاف قفل التطبيق';
	@override String get changePin => 'تغيير رمز PIN';
	@override String get changePinSubtitle => 'تحديث رمز PIN المكون من 4 أرقام';
	@override String get pinUpdated => 'تم تحديث رمز PIN بنجاح';
	@override String get biometricUnlock => 'الفتح بالقياسات الحيوية';
	@override String get confirmBiometricsReason => 'تأكيد القياسات الحيوية لتفعيل الفتح';
	@override String get autoPromptBiometrics => 'طلب القياسات الحيوية تلقائيًا';
	@override String get autoPromptBiometricsSubtitle => 'إظهار المطالبة فورًا عند فتح التطبيق';
	@override String get autoLockTimeout => 'مهلة القفل التلقائي';
	@override String get privacySection => 'الخصوصية';
	@override String get incognitoMode => 'الوضع المتخفي';
	@override String get incognitoSubtitle => 'إيقاف سجل المشاهدة والقراءة والتتبع السحابي مؤقتًا';
	@override String get incognitoSheetHeading => 'مشاهدة وقراءة خاصة';
	@override String get incognitoSheetBody => 'يمنع الوضع المتخفي ShonenX من حفظ تقدم المشاهدة أو سجل القراءة أو مزامنة النشاط مع المتتبعات المتصلة.';
	@override String get incognitoSheetPauseNote => 'يتم إيقاف سجل المشاهدة والفصول المقروءة وتحديثات المتتبع مؤقتًا حتى التعطيل.';
	@override String get incognitoSheetFooter => 'تبقى حسابات التتبع وسجلك الحالي كما هي. تُستأنف المزامنة الطبيعية عند إيقاف الوضع المتخفي.';
	@override String get networkDnsSection => 'الشبكة و DNS';
	@override String get dohTitle => 'DNS عبر HTTPS (DoH)';
	@override String get actionsSection => 'الإجراءات';
	@override String get lockNow => 'قفل التطبيق الآن';
	@override String get lockNowSubtitle => 'قفل التطبيق فورًا لاختبار الأمان';
	@override String get resetTitle => 'إعادة تعيين إعدادات الأمان';
	@override String get resetSubtitle => 'مسح رمز PIN وإزالة جميع تفضيلات القفل';
	@override String get resetConfirmMessage => 'سيؤدي هذا إلى إزالة رمز PIN وتعطيل قفل التطبيق. هل أنت متأكد؟';
	@override String get settingsResetSnack => 'تمت إعادة تعيين إعدادات الأمان';
	@override String get dohSheetHeading => 'استعلامات DNS المشفرة';
	@override String get dohSheetBody => 'يشفر DoH جميع استعلامات أسماء النطاقات عبر HTTPS لمنع تتبع مزود الخدمة والرقابة. يستخدم ShonenX افتراضيًا Cloudflare DNS (1.1.1.1).';
	@override String get dohCloudflareNote => '• Cloudflare: خادم DNS سريع بدون سجلات (1.1.1.1 & 1.0.0.1)';
	@override String get dohGoogleNote => '• Google: محلل عالمي موثوق للغاية (8.8.8.8 & 8.8.4.4)';
	@override String get dohSystemNote => '• النظام: يتجاوز DoH ويستخدم DNS القياسي للجهاز';
	@override String get dnsCacheFlushed => 'تم مسح ذاكرة التخزين المؤقت لـ DNS بنجاح';
	@override String get testingDns => 'جارٍ الاختبار...';
	@override String get testDns => 'اختبار دقة DNS';
	@override String get flushDnsCache => 'مسح ذاكرة DNS المؤقتة';
	@override String get testFailed => 'فشل الاختبار';
	@override String resolvedTo({required String addresses}) => 'تم الحل إلى: ${addresses}';
}

// Path: discord
class _Translations$discord$ar extends Translations$discord$en {
	_Translations$discord$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get editIdleTitle => 'تخصيص حالة الخمول في RPC';
	@override String get activityName => 'اسم النشاط';
	@override String get detailsSubtitle => 'التفاصيل / العنوان الفرعي';
	@override String get saveChanges => 'حفظ التغييرات';
	@override String get disconnectTitle => 'فصل حساب Discord';
	@override String get disconnectMessage => 'هل أنت متأكد من فصل حساب Discord؟ سيتم إزالة رمز الحساب المحفوظ.';
	@override String get disconnectAction => 'فصل الاتصال';
	@override String get userFallback => 'مستخدم Discord';
	@override String get activeSynced => 'نشط ومتزامن';
	@override String get connected => 'متصل';
	@override String get refreshProfile => 'تحديث الملف الشخصي';
	@override String get richPresenceTitle => 'حالة Discord الغنية';
	@override String get shareActivity => 'شارك نشاط المشاهدة والقراءة';
	@override String get desktopAutoConnectNote => 'يتصل مستخدمو سطح المكتب تلقائيًا عبر تطبيق Discord. تسجيل الدخول بالرمز اختياري (للجوال).';
	@override String get signInButton => 'تسجيل الدخول بحساب Discord';
	@override String get presenceControl => 'التحكم في الظهور';
	@override String get enableRpc => 'تفعيل Discord RPC';
	@override String get enableRpcSubtitle => 'بث نشاط مشاهدة الأنمي وقراءة المانجا';
	@override String get activityBroadcasting => 'بث النشاط';
	@override String get showDetailsActivity => 'إظهار نشاط شاشة التفاصيل';
	@override String showDetailsActivitySubtitle({required String title}) => 'عرض "يشاهد تفاصيل ${title}" عند تصفح الأنمي/المانجا';
	@override String get showPlayerActivity => 'إظهار نشاط مشغل الفيديو';
	@override String get showPlayerActivitySubtitle => 'عرض "يشاهد الحلقة X" أثناء تشغيل الأنمي';
	@override String get showReaderActivity => 'إظهار نشاط قارئ المانجا';
	@override String get showReaderActivitySubtitle => 'عرض "يقرأ الفصل X" أثناء قراءة المانجا';
	@override String get presenceCustomization => 'تخصيص الحالة';
	@override String get idleActivityStatus => 'حالة نشاط الخمول';
	@override String get showEpisodeNumbers => 'إظهار أرقام الحلقات/الفصول';
	@override String get showEpisodeNumbersSubtitle => 'تضمين رقم الحلقة أو الفصل الحالي';
	@override String get showProgress => 'إظهار تقدم المشاهدة/القراءة';
	@override String get showProgressSubtitle => 'عرض الوقت المنقضي وتقدم الصفحات';
	@override String get showMediaImages => 'إظهار صور أغلفة الوسائط';
	@override String get showMediaImagesSubtitle => 'عرض ملصق الأنمي/المانجا في Discord';
	@override String get showViewButtons => 'إظهار أزرار العرض';
	@override String get showViewButtonsSubtitle => 'إضافة زر قابل للنقر لصفحة AniList';
}

// Path: extensions
class _Translations$extensions$ar extends Translations$extensions$en {
	_Translations$extensions$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get sourcesTitle => 'المصادر';
	@override String get catalogsSubtitle => 'الإضافات والفهارس';
	@override String get allEngines => 'جميع المحركات';
	@override String get allLanguages => 'جميع اللغات';
	@override String installedCount({required String count}) => 'المثبتة (${count})';
	@override String getExtensionsCount({required String count}) => 'الحصول على إضافات (${count})';
	@override String get addonsTooltip => 'الإضافات (TorrServer)';
	@override String get testTooltip => 'اختبار الإضافات';
	@override String get guideTooltip => 'دليل الإضافات';
	@override String get searchHint => 'البحث عن إضافات...';
	@override String get manageEngines => 'إدارة المحركات';
	@override String get manageRepos => 'إدارة المستودعات';
	@override String get manageEnginesTitle => 'إدارة محركات الإضافات';
	@override String get manageEnginesDesc => 'تفعيل أو تعطيل محركات تشغيل الإضافات الخارجية. ستظهر المحركات المفعلة في الفهارس بجانب المصادر المدمجة.';
	@override String get engineMangayomiDesc => 'محرك تشغيل خارجي لإضافات الأنمي والمانجا';
	@override String get engineAniyomiDesc => 'محرك تشغيل خارجي لإضافات المانجا والأنمي';
	@override String get engineCloudStreamDesc => 'محرك تشغيل خارجي لإضافات بث الفيديو';
	@override String get engineKotatsuDesc => 'محرك تشغيل خارجي لإضافات قراءة المانجا';
	@override String get engineSoraDesc => 'محرك تشغيل خارجي لإضافات الروايات والأنمي';
	@override String get setupRuntime => 'إعداد بيئة التشغيل';
	@override String get filterExtensions => 'تصفية الإضافات';
	@override String get allRepositories => 'كل المستودعات';
	@override String get addRepository => 'إضافة مستودع';
	@override String get removeRepository => 'إزالة مستودع';
	@override String get refreshRepository => 'تحديث المستودع';
	@override String get failedLoad => 'تعذّر تحميل الإضافات';
	@override String get sourceSettings => 'إعدادات المصدر';
	@override String get updateAll => 'تحديث الكل';
	@override String get installAll => 'تثبيت الكل';
	@override String get manageExtensions => 'إدارة الإضافات';
	@override String get noInstalled => 'لا توجد إضافات مثبتة';
	@override String get extensionRuntime => 'بيئة تشغيل الإضافات';
	@override String get language => 'اللغة';
	@override String get checkForUpdates => 'التحقق من وجود تحديثات';
}

// Path: troubleshoot
class _Translations$troubleshoot$ar extends Translations$troubleshoot$en {
	_Translations$troubleshoot$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get intro => 'استخدم هذه الخيارات إذا واجهت مشاكل في التشغيل أو تعطل المصادر أو عدم مزامنة التتبع أو تلف الإعدادات.';
	@override String get storageCacheSection => 'التخزين والذاكرة المؤقتة';
	@override String get cleanIncompleteDownloads => 'تنظيف التنزيلات غير المكتملة';
	@override String cleanIncompleteDownloadsSubtitle({required String count}) => 'مراجعة وإزالة ${count} مهام غير مكتملة وملفات مؤقتة';
	@override String get noUnfinishedDownloads => 'لم يتم العثور على تنزيلات غير مكتملة أو ملفات مؤقتة.';
	@override String get reviewUnfinishedTitle => 'مراجعة التنزيلات غير المكتملة';
	@override String get reviewUnfinishedDesc => 'حدد مهام الانتظار غير المكتملة أو المجلدات المؤقتة لإزالتها نهائيًا.';
	@override String cleanUpBtn({required String count}) => 'تنظيف (${count})';
	@override String cleanedUpSnack({required String count}) => 'تم تنظيف ${count} عنصر.';
	@override String get clearImageCache => 'مسح ذاكرة الصور والملصقات';
	@override String get clearImageCacheSubtitle => 'إزالة صور الأغلفة والملفات المؤقتة من الذاكرة والقرص';
	@override String get imageCachePurged => 'تم مسح ذاكرة الصور والملصقات من الذاكرة والقرص.';
	@override String get flushScraperCache => 'مسح ذاكرة المصادر المؤقتة';
	@override String flushScraperCacheSubtitle({required String count}) => 'مسح ${count} استجابة مصدر مؤقتة وروابط بث';
	@override String get scraperCacheFlushed => 'تم مسح ذاكرة المصادر المؤقتة.';
	@override String get matchingScrapersSection => 'المطابقة والمصادر';
	@override String get clearMediaMappings => 'مسح جميع ارتباطات الوسائط';
	@override String clearMediaMappingsSubtitle({required String count}) => 'إعادة تعيين ${count} مصدر مفضل ومطابقة يدوية';
	@override String get clearMediaMappingsNote => 'يصلح مشكلة "لم يتم العثور على الحلقات" بعد تحديث الإضافات، ويجبر إعادة المطابقة تلقائيًا.';
	@override String get clearMediaMappingsDialogTitle => 'مسح ارتباطات الوسائط؟';
	@override String clearMediaMappingsDialogBody({required String count}) => 'سيؤدي هذا إلى مسح ${count} من المصادر المفضلة والمطابقات اليدوية المحفوظة.';
	@override String get libraryNotAffected => 'لن تتأثر إشارات المكتبة وسجل المشاهدة وتقدم التتبع.';
	@override String get mappingsCleared => 'تم مسح ارتباطات الوسائط.';
	@override String get extensionsReposSection => 'الإضافات والمستودعات';
	@override String get clearAllReposTitle => 'مسح جميع مستودعات الإضافات';
	@override String get clearAllReposSubtitle => 'مسح جميع روابط المستودعات عبر Aniyomi و Mangayomi و CloudStream و Kotatsu و Sora';
	@override String get clearAllReposDialogTitle => 'مسح جميع المستودعات؟';
	@override String get clearAllReposDialogBody => 'سيؤدي هذا إلى إزالة جميع روابط المستودعات المضافة.\n\nستبقى الإضافات المثبتة حتى تقوم بإلغاء تثبيتها.';
	@override String get clearAllBtn => 'مسح الكل';
	@override String get allReposCleared => 'تم مسح جميع مستودعات الإضافات.';
	@override String get uninstallAllExtTitle => 'إلغاء تثبيت جميع الإضافات';
	@override String get uninstallAllExtSubtitle => 'إلغاء تثبيت جميع الإضافات لإصلاح الإصدارات التالفة';
	@override String get uninstallAllExtDialogTitle => 'إلغاء تثبيت جميع الإضافات؟';
	@override String get uninstallAllExtDialogBody => 'سيؤدي هذا إلى إزالة جميع الإضافات المثبتة.\n\nيصلح الأعطال أو المصادر المعطلة بسبب الإضافات التالفة.';
	@override String get uninstallAllBtn => 'إلغاء تثبيت الكل';
	@override String get allExtUninstalled => 'تم إلغاء تثبيت جميع الإضافات.';
	@override String get resetExtCacheTitle => 'إعادة تعيين ذاكرة وتفضيلات الإضافات';
	@override String get resetExtCacheSubtitle => 'مسح تفضيلات المصادر والبيانات المخزنة مؤقتًا وتحديث المحركات';
	@override String get resetExtCacheDialogTitle => 'إعادة تعيين ذاكرة وتفضيلات الإضافات؟';
	@override String get resetExtCacheDialogBody => 'سيؤدي هذا إلى إعادة تعيين إعدادات الإضافات وتفضيلات المصادر والبيانات المخزنة مؤقتًا.';
	@override String get extCacheResetSnack => 'تمت إعادة تعيين ذاكرة وتفضيلات الإضافات.';
	@override String get syncTrackingSection => 'المزامنة والتتبع';
	@override String get resetTrackerBridges => 'إعادة تعيين جسور المتتبع';
	@override String resetTrackerBridgesSubtitle({required String count}) => 'مسح ${count} ارتباط معرفات مخزن بين AniList و MAL';
	@override String get clearTrackerBridgesDialogTitle => 'مسح جسور المتتبع؟';
	@override String get trackerBridgesCleared => 'تم مسح جسور المتتبع.';
	@override String get authAccountsSection => 'المصادقة والحسابات';
	@override String get resetAuthTitle => 'إعادة تعيين بيانات المصادقة';
	@override String get resetAuthSubtitle => 'تسجيل الخروج ومسح جميع بيانات الاعتماد المحفوظة';
	@override String get resetAuthDialogTitle => 'إعادة تعيين بيانات المصادقة؟';
	@override String get resetAuthDialogLead => 'سيؤدي هذا إلى تسجيل الخروج من جميع الحسابات المرتبطة ومسح الرموز المحفوظة:';
	@override String get resetAuthDialogList => '• حسابات التتبع (AniList, MyAnimeList, Kitsu, SIMKL)\n• تكامل Discord Rich Presence\n• جلسة نقاشات Commentum';
	@override String get localDataSafeNote => 'لن تتأثر إشاراتك المحلية وسجل المشاهدة والتنزيلات.';
	@override String get resetAuthBtn => 'إعادة تعيين المصادقة';
	@override String get authClearedSnack => 'تم مسح جميع رموز المصادقة وتسجيل الخروج من الحسابات.';
	@override String get dataMgmtSection => 'إدارة البيانات وإعادة التعيين';
	@override String get clearDataSelectiveTitle => 'مسح بيانات التطبيق (انتقائي)';
	@override String get clearDataSelectiveSubtitle => 'مسح السجل أو الإشارات أو الذاكرة المؤقتة أو الارتباطات بشكل انتقائي';
	@override String get selectCategoriesToPurge => 'حدد فئات البيانات المراد مسحها:';
	@override String get confirmDataWipeTitle => 'تأكيد مسح البيانات؟';
	@override String confirmDataWipeBody({required String count}) => 'سيؤدي هذا إلى حذف الفئات الـ ${count} المحددة نهائيًا. لا يمكن التراجع عن هذا الإجراء.';
	@override String get wipeSelectedBtn => 'مسح المحدد';
	@override String wipeSelectedCountBtn({required String count}) => 'مسح المحدد (${count})';
	@override String purgedCategoriesSnack({required String count}) => 'تم مسح ${count} فئات بيانات محددة.';
	@override String get resetAppSettingsTitle => 'إعادة تعيين إعدادات التطبيق إلى الافتراضي';
	@override String get resetAppSettingsSubtitle => 'استعادة تفضيلات المشغل والواجهة والإضافات دون التأثير على البيانات المحفوظة';
	@override String get resetAppSettingsDialogTitle => 'إعادة تعيين إعدادات التطبيق؟';
	@override String get resetAppSettingsDialogBody => 'سيؤدي هذا إلى إعادة جميع إعدادات المشغل والمظهر والإضافات والمحتوى إلى الوضع الافتراضي.\n\nستبقى إشاراتك وسجلك وتنزيلاتك سليمة.';
	@override String get resetSettingsBtn => 'إعادة تعيين الإعدادات';
	@override String get settingsRestoredSnack => 'تمت استعادة إعدادات التطبيق إلى الوضع الافتراضي.';
	@override String get catHistory => 'سجل المشاهدة والقراءة';
	@override String catHistorySub({required String count}) => '${count} إدخال في السجل';
	@override String get catLibrary => 'المكتبة والإشارات';
	@override String catLibrarySub({required String count}) => '${count} عنوان محفوظ في مكتبتك';
	@override String get catCache => 'ذاكرة المصادر والشبكة المؤقتة';
	@override String catCacheSub({required String count}) => '${count} استجابة API وروابط بث مخزنة';
	@override String get catMappings => 'ارتباطات الوسائط والمصادر';
	@override String catMappingsSub({required String count}) => '${count} مصدر مفضل ومطابقة يدوية';
	@override String get catBridges => 'جسور المتتبع';
	@override String catBridgesSub({required String count}) => '${count} رابط ربط معرفات AniList إلى MAL';
	@override String get catDownloads => 'التنزيلات غير المكتملة والملفات المؤقتة';
	@override String catDownloadsSub({required String count}) => '${count} مهمة تنزيل معلقة وملفات مؤقتة';
	@override String catAuthSub({required String count}) => '${count} رمز محفوظ (AniList, MAL, Kitsu, Discord)';
	@override String get catSettings => 'تفضيلات وإعدادات التطبيق';
	@override String get catSettingsSub => 'إعادة تعيين جميع إعدادات المشغل والواجهة والإضافات إلى الافتراضي';
}

// Path: appearance
class _Translations$appearance$ar extends Translations$appearance$en {
	_Translations$appearance$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get globalUiTitle => 'تخصيص الواجهة العام';
	@override String get borderRoundness => 'استدارة الحواف';
	@override String get borderRoundnessSubtitle => 'استدارة الزوايا في جميع أنحاء التطبيق';
	@override String get fontScale => 'حجم الخط';
	@override String get fontScaleSubtitle => 'تغيير حجم النص بشكل عام';
	@override String get widgetScale => 'حجم العناصر';
	@override String get widgetScaleSubtitle => 'تغيير حجم بطاقات الوسائط وشريط التنقل';
	@override String get primaryText => 'نص أساسي';
	@override String get secondaryText => 'نص ثانوي';
}

// Path: picker
class _Translations$picker$ar extends Translations$picker$en {
	_Translations$picker$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get displayOptions => 'خيارات العرض';
	@override String get cardStylePreset => 'نمط البطاقة المسبق';
	@override String get continueWatchingPreset => 'نمط متابعة المشاهدة المسبق';
	@override String get continueReadingPreset => 'نمط متابعة القراءة المسبق';
	@override String get ratingsChip => 'التقييمات';
	@override String get releaseYearChip => 'سنة الإصدار';
	@override String get wideModeChip => 'الوضع العريض';
	@override String get portraitModeChip => 'الوضع العمودي';
}

// Path: card
class _Translations$card$ar extends Translations$card$en {
	_Translations$card$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get styleClassicDesc => 'تصميم ملصق كلاسيكي مع تراكب البيانات';
	@override String get styleMinimalDesc => 'بطاقة ملصق نظيفة بدون حدود';
	@override String get styleExpressiveDesc => 'حاوية واسعة مع شارات بارزة';
	@override String get styleMaterialDesc => 'تصميم بطاقة Material مستديرة';
	@override String get styleCinematicDesc => 'عرض أفقي سينمائي كامل';
	@override String get styleNeonDesc => 'حدود مضيئة بألوان زاهية';
	@override String get styleCompactDesc => 'تصميم مدمج لكثافة عرض عالية';
	@override String get styleEditorialDesc => 'تصميم مجلات بمساحات بيضاء واسعة';
	@override String get styleWideBannerDesc => 'بطاقة لافتة أفقية عريضة';
}

// Path: episode
class _Translations$episode$ar extends Translations$episode$en {
	_Translations$episode$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get modeTitle => 'وضع عرض الحلقات';
	@override String get modePreset => 'نمط عرض الحلقات المسبق';
	@override String get modeClassicDesc => 'قائمة مفصلة مع صورة الحلقة وعنوانها';
	@override String get modeGridDesc => 'شبكة صور مصغرة مع أرقام الحلقات';
	@override String get modeBoxDesc => 'مربعات مرقمة مدمجة — رائعة للأنمي الطويل';
	@override String get modeCompactDesc => 'صفوف نصية نظيفة بدون صور مصغرة للتصفح السريع';
	@override String get modeCoverDesc => 'بطاقات أفقية عريضة مع معاينة مصغرة وتفاصيل';
}

// Path: header
class _Translations$header$ar extends Translations$header$en {
	_Translations$header$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get styleTitle => 'نمط ترويسة الرئيسية';
	@override String get stylePreset => 'نمط تخطيط الترويسة';
	@override String get styleClassicDesc => 'صورة رمزية وتحية متوازنة';
	@override String get styleMinimalDesc => 'صف مدمج من سطر واحد';
	@override String get styleMaterialDesc => 'تخطيط كبسولي مقسم';
	@override String get styleProminentDesc => 'تخطيط بارز معبر';
	@override String get styleDockedDesc => 'تخطيط تلفاز جانبي سلس';
}

// Path: presets
class _Translations$presets$ar extends Translations$presets$en {
	_Translations$presets$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get galleryTitle => 'معرض القوالب';
	@override String curatedCount({required String count}) => 'مختارة (${count})';
	@override String customCount({required String count}) => 'مخصصة (${count})';
	@override String get builtInHeader => 'سمات مدمجة';
	@override String get customHeader => 'سماتك المخصصة';
	@override String loadedSnack({required String name}) => 'تم تحميل القالب: ${name}';
	@override String get noCustomTitle => 'لا توجد قوالب مخصصة بعد';
	@override String get noCustomSubtitle => 'استخدم "التقاط الحالي" أعلاه أو استورد سمة .json من المجتمع.';
	@override String get snapshotCurrent => 'حفظ الحالي';
	@override String get importJson => 'استيراد JSON';
	@override String get exportTheme => 'تصدير';
	@override String get exportPresetTitle => 'تصدير قالب JSON';
	@override String get exportCurrentTitle => 'تصدير السمة الحالية';
	@override String exportPresetPrompt({required String name}) => 'خصّص البيانات الوصفية قبل نسخ "${name}" إلى الحافظة:';
	@override String get exportCurrentPrompt => 'خصّص البيانات الوصفية قبل نسخ إعدادات السمة الحالية إلى الحافظة:';
	@override String get presetName => 'اسم القالب';
	@override String get authorCreator => 'المؤلف / المنشئ';
	@override String get description => 'الوصف';
	@override String get copyJson => 'نسخ JSON';
	@override String copiedSnack({required String name, required String author}) => 'تم نسخ JSON لـ "${name}" بواسطة ${author} إلى الحافظة!';
	@override String get importTitle => 'استيراد سمة (.json)';
	@override String get pasteBelow => 'الصق كود JSON لسمة ShonenX أدناه:';
	@override String get pasteClipboard => 'لصق من الحافظة';
	@override String get saveOnly => 'حفظ فقط';
	@override String get installApply => 'تثبيت وتطبيق';
	@override String savedNotApplied({required String name}) => 'تم حفظ "${name}" في السمات المخصصة (غير مطبق).';
	@override String installedApplied({required String name}) => 'تم تثبيت وتطبيق "${name}" بنجاح!';
	@override String invalidJson({required String error}) => 'تنسيق JSON غير صالح: ${error}';
	@override String get snapshotTitle => 'حفظ السمة الحالية';
	@override String get saveSnapshot => 'حفظ اللقطة';
	@override String savedSnapshotSnack({required String name}) => 'تم حفظ "${name}" في قوالبك!';
	@override String get exportShareTooltip => 'تصدير / مشاركة JSON';
	@override String get deleteTooltip => 'حذف القالب';
}

// Path: subtitle
class _Translations$subtitle$ar extends Translations$subtitle$en {
	_Translations$subtitle$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get advancedSettings => 'إعدادات متقدمة';
	@override String get customEngineOverlay => 'تراكب محرك مخصص';
	@override String get nativeActiveWarning => 'الترجمة الأصلية نشطة. قد يتم تجاهل بعض إعدادات المظهر.';
	@override String get fontFamily => 'نوع الخط';
	@override String get sizeScale => 'مقياس الحجم';
	@override String get fontColor => 'لون الخط';
	@override String get boldText => 'نص عريض';
	@override String get lineHeight => 'ارتفاع السطر';
	@override String get outlineColor => 'لون الحدود';
	@override String get outlineSize => 'حجم الحدود';
	@override String get shadowColor => 'لون الظل';
	@override String get shadowBlur => 'تمويه الظل';
	@override String get bottomPadding => 'الحشو السفلي';
	@override String get bgPadding => 'حشو الخلفية';
	@override String get letterSpacing => 'تباعد الأحرف';
	@override String get wordSpacing => 'تباعد الكلمات';
	@override String get hexCodeLabel => 'رمز Hex (AARRGGBB)';
	@override String get transEnable => 'تفعيل الترجمة';
	@override String get transAuto => 'ترجمة تلقائية';
	@override String get transAutoSubtitle => 'الترجمة عند فقدان لغة الترجمة المفضلة';
	@override String get transStrategy => 'الاستراتيجية';
	@override String get transStrategyBulk => 'مجمع (تحميل الحلقة كاملة مسبقًا)';
	@override String get transStrategyOnDemand => 'عند الطلب (مقاطع مباشرة)';
	@override String get transProviderPriority => 'أولوية المزودين';
	@override String get transApiKeys => 'مفاتيح API';
	@override String transConfigured({required String detail}) => 'مُعد (${detail})';
	@override String get transSetApiKey => 'تعيين مفتاح API';
	@override String get transSetAuthKey => 'تعيين مفتاح المصادقة';
	@override String get transSetApiKeyUrl => 'تعيين مفتاح API والرابط';
	@override String get transCalculating => 'جارٍ الحساب...';
	@override String get transFreeNoKey => 'مجاني (لا يتطلب مفتاحًا)';
	@override String get transKeyMissing => 'المفتاح مفقود';
	@override String get transApiKeyLabel => 'مفتاح API';
	@override String get transModelLabel => 'النموذج';
	@override String get transAuthKeyLabel => 'مفتاح المصادقة';
	@override String get transUseDeepLPro => 'استخدام DeepL Pro API';
	@override String get transBaseUrlLabel => 'الرابط الأساسي';
	@override String get transDeleteAllConfirm => 'حذف جميع الترجمات المحفوظة دون اتصال؟';
}

// Path: theme
class _Translations$theme$ar extends Translations$theme$en {
	_Translations$theme$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get effectsSurfaceStyling => 'تنسيق الأسطح';
	@override String get effectsBlendLevel => 'مستوى المزج';
	@override String get effectsBlendLevelSubtitle => 'كثافة دمج الألوان';
	@override String get effectsGradientSurfaces => 'أسطح متدرجة';
	@override String get effectsDisabledWithPureBlack => 'معطل مع الأسود النقي';
	@override String get effectsGradientSurfacesSubtitle => 'تدرجات لطيفة بدلاً من الألوان المسطحة';
	@override String get effectsGradientShape => 'شكل التدرج';
	@override String get effectsGradientAngle => 'زاوية التدرج';
	@override String get effectsGradientPalette => 'لوحة التدرج';
	@override String get effectsGradientIntensity => 'شدة التدرج';
	@override String get effectsGradientIntensitySubtitle => 'حيوية الألوان فوق الخلفية';
	@override String get effectsTextureSection => 'الملمس';
	@override String get effectsNoiseOverlay => 'تراكب التحبيب';
	@override String get effectsNoiseOverlaySubtitle => 'تراكب شبكة حبيبات ذات ملمس لطيف';
	@override String get effectsNoiseIntensity => 'شدة التحبيب';
	@override String get effectsNoiseIntensitySubtitle => 'قوة الملمس الحبيبي';
	@override String get wallpaperCustomTitle => 'خلفية مخصصة';
	@override String get wallpaperChangeSubtitle => 'تغيير صورة الخلفية المخصصة';
	@override String get wallpaperSelectSubtitle => 'اختر صورة خلفية مخصصة';
	@override String get wallpaperCustomizeTitle => 'تخصيص الخلفية';
	@override String get wallpaperCustomizeSubtitle => 'ضبط التمويه والشفافية والتشبع والسطوع';
	@override String get wallpaperUseColors => 'استخدام ألوان الخلفية';
	@override String get wallpaperUseColorsSubtitle => 'توليد ألوان السمة من الخلفية';
	@override String get wallpaperRemoveTitle => 'إزالة الخلفية';
	@override String get wallpaperRemoveSubtitle => 'مسح صورة الخلفية المخصصة';
	@override String get wallpaperApplyBtn => 'تطبيق الخلفية';
	@override String countThemes({required String count}) => '${count} سمة';
	@override String countPalettes({required String count}) => '${count} لوحة';
}

// Path: onboarding
class _Translations$onboarding$ar extends Translations$onboarding$en {
	_Translations$onboarding$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get skipSetup => 'تخطي الإعداد';
	@override String get welcomeToShonenX => 'مرحبًا بك في ShonenX';
	@override String get whatAreYouExploring => 'ماذا تستكشف؟';
	@override String get community => 'المجتمع';
	@override String get accentPalette => 'لوحة الألوان المميّزة';
	@override String get pureBlackAmoled => 'أسود نقي (AMOLED)';
	@override String get browseThemePresets => 'تصفح السمات المسبقة';
	@override String get navigationShell => 'التنقل والواجهة';
	@override String get layout => 'التخطيط';
	@override String get style => 'النمط';
	@override String get largeScreenTv => 'الشاشات الكبيرة والتلفاز';
	@override String get experimentalTvUi => 'واجهة تلفاز تجريبية';
	@override String get optimizedForTvDesktopLargeDisplays => 'محسّن للتلفاز وسطح المكتب والشاشات الكبيرة';
	@override String get cardPresentationStyle => 'نمط عرض البطاقات';
	@override String get browse => 'تصفح';
	@override String get homeFeed => 'الصفحة الرئيسية';
	@override String get libraryRows => 'صفوف المكتبة';
	@override String get homeDiscovery => 'الرئيسية والاستكشاف';
	@override String get discoveryEngine => 'محرك الاستكشاف';
	@override String get trackerFeeds => 'خلاصات التتبع';
	@override String get sourceMode => 'وضع المصدر';
	@override String get syncSources => 'المزامنة والمصادر';
	@override String get extensionsRuntime => 'الإضافات وبيئة التشغيل';
	@override String get integrationsAlerts => 'التكاملات والتنبيهات';
	@override String get connectedForGatewaySync => 'متصل لمزامنة البوابة';
	@override String get autoDetectsRunningDiscordApp => 'يكتشف تطبيق Discord قيد التشغيل تلقائيًا';
	@override String get tokenSignInIsOptionalOnDesktop => 'تسجيل الدخول بالرمز اختياري على سطح المكتب.';
	@override String get tokenSignIn => 'تسجيل الدخول بالرمز';
	@override String get signInWithDiscordToken => 'تسجيل الدخول برمز Discord';
	@override String get presencePrivacy => 'خصوصية الحضور';
	@override String get releaseDownloadAlerts => 'تنبيهات الإصدارات والتنزيلات';
	@override String get allowNotifications => 'السماح بالإشعارات';
	@override String get exactAlarms => 'تنبيهات دقيقة';
	@override String get youReAllSet => 'أنت جاهز الآن';
	@override String get themeMode => 'نمط السمة';
	@override String get presets => 'الإعدادات المسبقة';
	@override String get trackers => 'المتتبعات';
	@override String get discordRichPresence => 'حالة DISCORD الغنية';
	@override String get discoverStreamReadTrackAnime => 'اكتشف الأنمي والمانغا والروايات والأفلام والمسلسلات وتابعها وشاهدها واقرأها.';
	@override String get fineTuneThemeModeAccent => 'اضبط وضع السمة ولوحة الألوان والإعدادات المسبقة لتناسب ذوقك.';
	@override String get deepPitchBlackBackgroundsOled => 'خلفيات سوداء قاتمة لشاشات OLED';
	@override String get pickPresetCustomizeHowNavigation => 'اختر إعدادًا مسبقًا أو خصّص مظهر أشرطة التنقل في التطبيق.';
	@override String get discoveryRowsLoadDynamicallyActive => 'تُحمّل صفوف الاستكشاف ديناميكيًا من إضافاتك النشطة.';
	@override String get chooseMetadataEngineToggleWhich => 'اختر محرك البيانات الوصفية وحدّد الأقسام التي تظهر في الصفحة الرئيسية.';
	@override String get connectTrackingAccountsSetUp => 'اربط حسابات التتبع وأعدّ بيئات تشغيل الإضافات للمشاهدة والقراءة.';
	@override String get getNotifiedExactMinuteNew => 'تلقّ إشعارات فور صدور الحلقات الجديدة وتابع التنزيلات في الخلفية.';
	@override String get shonenxNeedsNotificationAccessKeep => 'يحتاج ShonenX إلى إذن الإشعارات لإبقائك على اطلاع.';
	@override String get allowShonenxSchedulePreciseNotifications => 'اسمح لـ ShonenX بجدولة إشعارات دقيقة لتذكيرات الإصدارات.';
	@override String get everythingConfiguredAlwaysFineTune => 'تم إعداد كل شيء. يمكنك ضبط هذه التفضيلات لاحقًا في الإعدادات.';
}

// Path: calendar
class _Translations$calendar$ar extends Translations$calendar$en {
	_Translations$calendar$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get filters => 'عوامل التصفية';
	@override String get next => 'التالي';
	@override String get today2 => 'اليوم';
	@override String get airing => 'جارٍ البث';
	@override String get nextWeek => 'الأسبوع القادم';
	@override String get previousWeek => 'الأسبوع الماضي';
	@override String get noReleasesScheduled => 'لا توجد إصدارات مجدولة';
	@override String get calendarSource => 'مصدر التقويم';
	@override String get airingCalendar => 'تقويم البث';
	@override String get thisWeek2 => 'هذا الأسبوع';
	@override String get hideAired => 'إخفاء المُذاع';
	@override String get failedToLoadSchedule => 'فشل تحميل الجدول';
	@override String get noCompatibleMediaTypes => 'لا توجد أنواع وسائط متوافقة';
	@override String get searchAnimeRelease => 'بحث عن إصدار أنمي...';
	@override String get nothingMatchesCurrentFiltersDay => 'لا شيء يطابق الفلاتر الحالية لهذا اليوم. جرّب يومًا آخر أو عدّل الفلاتر.';
	@override String get chooseAnotherCalendarProviderEnable => 'اختر مزوّد تقويم آخر أو فعّل نوع وسائط مدعوم.';
	@override String get countdownNow => 'الآن';
	@override String get countdownAired => 'مُذاع سابقًا';
	@override String countdownInDays({required Object d}) => 'بعد ${d} يوم';
	@override String countdownInHoursMinutes({required Object h, required Object m}) => 'بعد ${h} س و${m} د';
	@override String countdownInMinutes({required Object m}) => 'بعد ${m} د';
	@override String countdownMinutesAgo({required Object m}) => 'منذ ${m} د';
	@override String countdownHoursAgo({required Object h}) => 'منذ ${h} س';
}

// Path: comments
class _Translations$comments$ar extends Translations$comments$en {
	_Translations$comments$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get loadMore => 'تحميل المزيد';
	@override String get signIn => 'تسجيل الدخول';
}

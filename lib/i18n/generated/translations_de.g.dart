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
class TranslationsDe extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsDe({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.de,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver);

	/// Metadata for the translations of <de>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	late final TranslationsDe _root = this; // ignore: unused_field

	@override 
	TranslationsDe $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsDe(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$nav$de nav = _Translations$nav$de._(_root);
	@override late final _Translations$common$de common = _Translations$common$de._(_root);
	@override late final _Translations$home$de home = _Translations$home$de._(_root);
	@override late final _Translations$discovery$de discovery = _Translations$discovery$de._(_root);
	@override late final _Translations$details$de details = _Translations$details$de._(_root);
	@override late final _Translations$player$de player = _Translations$player$de._(_root);
	@override late final _Translations$reader$de reader = _Translations$reader$de._(_root);
	@override late final _Translations$library$de library = _Translations$library$de._(_root);
	@override late final _Translations$tracking$de tracking = _Translations$tracking$de._(_root);
	@override late final _Translations$downloads$de downloads = _Translations$downloads$de._(_root);
	@override late final _Translations$settings$de settings = _Translations$settings$de._(_root);
	@override late final _Translations$tv$de tv = _Translations$tv$de._(_root);
	@override late final _Translations$episodes$de episodes = _Translations$episodes$de._(_root);
	@override late final _Translations$chapters$de chapters = _Translations$chapters$de._(_root);
	@override late final _Translations$results$de results = _Translations$results$de._(_root);
	@override late final _Translations$notifications$de notifications = _Translations$notifications$de._(_root);
	@override late final _Translations$items$de items = _Translations$items$de._(_root);
	@override late final _Translations$history$de history = _Translations$history$de._(_root);
	@override late final _Translations$ui$de ui = _Translations$ui$de._(_root);
	@override late final _Translations$about$de about = _Translations$about$de._(_root);
	@override late final _Translations$addons$de addons = _Translations$addons$de._(_root);
	@override late final _Translations$cache$de cache = _Translations$cache$de._(_root);
	@override late final _Translations$content$de content = _Translations$content$de._(_root);
	@override late final _Translations$permissions$de permissions = _Translations$permissions$de._(_root);
	@override late final _Translations$source$de source = _Translations$source$de._(_root);
	@override late final _Translations$updates$de updates = _Translations$updates$de._(_root);
	@override late final _Translations$backup$de backup = _Translations$backup$de._(_root);
	@override late final _Translations$download$de download = _Translations$download$de._(_root);
	@override late final _Translations$security$de security = _Translations$security$de._(_root);
	@override late final _Translations$discord$de discord = _Translations$discord$de._(_root);
	@override late final _Translations$extensions$de extensions = _Translations$extensions$de._(_root);
	@override late final _Translations$troubleshoot$de troubleshoot = _Translations$troubleshoot$de._(_root);
	@override late final _Translations$appearance$de appearance = _Translations$appearance$de._(_root);
	@override late final _Translations$picker$de picker = _Translations$picker$de._(_root);
	@override late final _Translations$card$de card = _Translations$card$de._(_root);
	@override late final _Translations$episode$de episode = _Translations$episode$de._(_root);
	@override late final _Translations$header$de header = _Translations$header$de._(_root);
	@override late final _Translations$presets$de presets = _Translations$presets$de._(_root);
	@override late final _Translations$subtitle$de subtitle = _Translations$subtitle$de._(_root);
	@override late final _Translations$theme$de theme = _Translations$theme$de._(_root);
	@override late final _Translations$onboarding$de onboarding = _Translations$onboarding$de._(_root);
	@override late final _Translations$calendar$de calendar = _Translations$calendar$de._(_root);
	@override late final _Translations$comments$de comments = _Translations$comments$de._(_root);
}

// Path: nav
class _Translations$nav$de extends Translations$nav$en {
	_Translations$nav$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get home => 'Startseite';
	@override String get search => 'Suche';
	@override String get library => 'Bibliothek';
	@override String get downloads => 'Downloads';
	@override String get settings => 'Einstellungen';
	@override String get discover => 'Entdecken';
	@override String get barStylePreset => 'Navigationsleisten-Vorlage';
	@override String get barClassicDesc => 'Schwebender Container mit modernem Weichzeichner';
	@override String get barMinimalDesc => 'Schlanker, transparenter Glass-Dock-Stil';
	@override String get barFrostedDesc => 'Stark transluzentes Milchglas-Design';
	@override String get barMaterialDesc => 'Abgerundete Material You-Kapseln mit Indikatoren';
	@override String get barDockedDesc => 'Solides Edge-to-Edge-Layout am unteren Bildschirmrand';
}

// Path: common
class _Translations$common$de extends Translations$common$en {
	_Translations$common$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get cancel => 'Abbrechen';
	@override String get save => 'Speichern';
	@override String get confirm => 'Bestätigen';
	@override String get delete => 'Löschen';
	@override String get retry => 'Wiederholen';
	@override String get close => 'Schließen';
	@override String get done => 'Fertig';
	@override String get error => 'Fehler';
	@override String get loading => 'Wird geladen...';
	@override String get none => 'Keine';
	@override String get unknown => 'Unbekannt';
	@override String get search => 'Suchen';
	@override String get filter => 'Filtern';
	@override String get clear => 'Löschen';
	@override String get back => 'Zurück';
	@override String get apply => 'Anwenden';
	@override String get reset => 'Zurücksetzen';
	@override String get edit => 'Bearbeiten';
	@override String get share => 'Teilen';
	@override String get copy => 'Kopieren';
	@override String get copied => 'In die Zwischenablage kopiert';
	@override String get refresh => 'Aktualisieren';
	@override String get success => 'Erfolg';
	@override String get warning => 'Warnung';
	@override String get failed => 'Fehlgeschlagen';
	@override String get remove => 'Entfernen';
	@override String get all => 'Alle';
	@override String get install => 'Installieren';
	@override String get uninstall => 'Deinstallieren';
	@override String get update => 'Aktualisieren';
	@override String get installed => 'Installiert';
	@override String get enabled => 'Aktiviert';
	@override String get disabled => 'Deaktiviert';
	@override String get defaultValue => 'Standard';
	@override String get selectAll => 'Alle auswählen';
	@override String get clearAll => 'Alles löschen';
	@override String get resetFilters => 'Filter zurücksetzen';
	@override String get viewAll => 'Alle anzeigen';
	@override String get moreActions => 'Weitere Aktionen';
	@override String get reload => 'Neu laden';
	@override String get openInBrowser => 'Im Browser öffnen';
	@override String get forward => 'Vorwärts';
	@override String get importFile => 'Datei importieren';
	@override String get importAction => 'Importieren';
	@override String get exportAction => 'Exportieren';
	@override String get dismiss => 'Schließen';
	@override String get signIn => 'Anmelden';
	@override String get next => 'Weiter';
	@override String get previous => 'Zurück';
	@override String get continueAction => 'Fortfahren';
	@override String get skip => 'Überspringen';
	@override String get noResults => 'Keine Ergebnisse gefunden';
	@override String get add => 'Hinzufügen';
	@override String get more => 'Mehr';
	@override String get options => 'Optionen';
	@override String get moreOptions => 'Weitere Optionen';
	@override String get manage => 'Verwalten';
	@override String get switchAction => 'Wechseln';
	@override String get loadMore => 'Mehr laden';
	@override String get resume => 'Fortsetzen';
	@override String get setup => 'Einrichtung';
	@override String get deleteAll => 'Alle löschen';
	@override String get copyUrl => 'URL kopieren';
	@override String get recheck => 'Erneut prüfen';
	@override String get clearAllLower => 'Alles löschen';
	@override String get resetAll => 'Alles zurücksetzen';
	@override String get download => 'Herunterladen';
	@override String get audio => 'Audio';
	@override String get details => 'Details';
	@override String get comments => 'Kommentare';
	@override String get screenshot => 'Screenshot';
	@override String get logOut => 'Abmelden';
	@override String get privacyPolicy => 'Datenschutzrichtlinie';
	@override String get acceptContinue => 'Akzeptieren & fortfahren';
	@override String get notNow => 'Später';
	@override String get whyWeNeedThis => 'Warum wir das brauchen';
}

// Path: home
class _Translations$home$de extends Translations$home$en {
	_Translations$home$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get continueWatching => 'Weiterschauen';
	@override String get continueReading => 'Weiterlesen';
	@override String get trendingAnime => 'Beliebte Animes';
	@override String get trendingManga => 'Beliebte Mangas';
	@override String get topRatedAnime => 'Bestbewertete Animes';
	@override String get topRatedManga => 'Bestbewertete Mangas';
	@override String get popularAnime => 'Populäre Animes';
	@override String get popularManga => 'Populäre Mangas';
	@override String get airingToday => 'Heute ausgestrahlt';
	@override String get recentlyUpdated => 'Kürzlich aktualisiert';
	@override String get recentEpisodes => 'Neueste Episoden';
	@override String get recentChapters => 'Neueste Kapitel';
	@override String get viewAll => 'Alle anzeigen';
	@override String get goodMorning => 'Guten Morgen';
	@override String get goodAfternoon => 'Guten Tag';
	@override String get goodEvening => 'Guten Abend';
	@override String get noActiveSections => 'Keine aktiven Abschnitte oder Quellen';
	@override String get settingsTitle => 'Startseitenbereiche';
	@override String get sourceModeActive => 'Quellen-Entdeckungsmodus aktiv';
	@override String get sourceModeBannerDesc => 'Inhaltserweiterungen unterstützen nur einen Trending-Feed. Wechsle zum Tracker-Entdeckungsmodus für benutzerdefinierte Kategorien.';
	@override String continueProgressSubtitle({required String mediaType}) => '${mediaType} • Fortschritt fortsetzen';
	@override String get autoSource => 'Automatische Quelle';
	@override String get addSection => 'Bereich hinzufügen';
	@override String get editSection => 'Bereich bearbeiten';
	@override String get sectionOptions => 'Bereichsoptionen';
	@override String get sectionType => 'Bereichstyp';
	@override String get discoveryFeed => 'Entdeckungs-Feed';
	@override String get continueProgress => 'Fortschritt fortsetzen';
	@override String get libraryList => 'Bibliotheksliste';
	@override String get allAdded => ' (Alle hinzugefügt)';
	@override String get alreadyAdded => ' (Bereits hinzugefügt)';
	@override String get mediaType => 'Medientyp';
	@override String get category => 'Kategorie';
	@override String get categoriesLockedHelper => 'Kategorien sind im Quellen-Modus auf Trending festgelegt.';
	@override String get listToDisplay => 'Anzuzeigende Liste';
	@override String get dataSource => 'Datenquelle';
	@override String get autoDefault => 'Auto (Standard)';
	@override String get sectionTitle => 'Bereichstitel';
	@override String myStatusPrefix({required String status}) => 'Meine ${status}';
}

// Path: discovery
class _Translations$discovery$de extends Translations$discovery$en {
	_Translations$discovery$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get searchHint => 'Animes, Mangas, Charaktere suchen...';
	@override String get noResults => 'Keine Ergebnisse gefunden';
	@override String get genres => 'Genres';
	@override String get seasons => 'Staffeln';
	@override String get year => 'Jahr';
	@override String get format => 'Format';
	@override String get status => 'Status';
	@override String get noSupportedMediaTypes => 'Keine unterstützten Medientypen';
	@override String get enableCompatibleMedia => 'Aktiviere einen kompatiblen Medientyp oder wechsle den Entdeckungsanbieter.';
	@override String get failedLoadSearch => 'Suchergebnisse konnten nicht geladen werden';
	@override String get changeMediaType => 'Medientyp ändern';
	@override String get chooseMediaType => 'Medientyp wählen';
	@override String get failedLoadResults => 'Ergebnisse konnten nicht geladen werden';
	@override String get tryDifferentSearch => 'Versuche einen anderen Suchbegriff oder entferne aktive Filter.';
	@override String get applyFilters => 'Filter anwenden';
	@override String get switchSource => 'QUELLE WECHSELN';
	@override String get categories => 'KATEGORIEN';
}

// Path: details
class _Translations$details$de extends Translations$details$en {
	_Translations$details$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get episodes => 'Episoden';
	@override String get chapters => 'Kapitel';
	@override String get synopsis => 'Handlung';
	@override String get genres => 'Genres';
	@override String get status => 'Status';
	@override String get airingDate => 'Ausstrahlungsdatum';
	@override String get score => 'Bewertung';
	@override String get rank => 'Rang';
	@override String get studios => 'Studios';
	@override String get author => 'Autor';
	@override String get watchNow => 'Jetzt ansehen';
	@override String get readNow => 'Jetzt lesen';
	@override String get addToLibrary => 'Zur Bibliothek hinzufügen';
	@override String get inLibrary => 'In der Bibliothek';
	@override String get shareMedia => 'Teilen';
	@override String get characters => 'Charaktere';
	@override String get staff => 'Mitwirkende';
	@override String get trailers => 'Trailer';
	@override String get relations => 'Verwandte Werke';
	@override String get recommendations => 'Empfehlungen';
	@override String get noEpisodesFound => 'Keine Episoden für diese Quelle gefunden';
	@override String get noChaptersFound => 'Keine Kapitel für diese Quelle gefunden';
	@override String get about => 'Info';
	@override String get discussion => 'Diskussion';
	@override String get information => 'Informationen';
	@override String get studio => 'Studio';
	@override String get duration => 'Dauer';
	@override String minutes({required int count}) => '${count} Min.';
	@override String get volumes => 'Bände';
	@override String get favorites => 'Favoriten';
	@override String get popularity => 'Beliebtheit';
	@override String get alternativeTitles => 'Alternative Titel';
	@override String get tags => 'Tags';
	@override String get externalLinks => 'Externe Links';
	@override String get addTracker => 'Tracker hinzufügen';
	@override String get manageTrackers => 'Tracker verwalten';
	@override String get syncError => 'Synchronisierungsfehler';
	@override String get manualMatch => 'Manueller Abgleich';
	@override String get retrySearch => 'Suche wiederholen';
	@override String get english => 'Englisch';
	@override String get romaji => 'Romaji';
	@override String get native => 'Originalsprache';
	@override String get synonyms => 'Synonyme';
	@override String get notReleased => 'Noch nicht veröffentlicht';
}

// Path: player
class _Translations$player$de extends Translations$player$en {
	_Translations$player$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get quality => 'Qualität';
	@override String get server => 'Server';
	@override String get speed => 'Geschwindigkeit';
	@override String get audioTrack => 'Tonspur';
	@override String get subtitleTrack => 'Untertitel';
	@override String get autoPlay => 'Automatische Wiedergabe';
	@override String get autoSkipIntro => 'Intro automatisch überspringen';
	@override String get autoSkipOutro => 'Outro automatisch überspringen';
	@override String get nextEpisode => 'Nächste Episode';
	@override String get previousEpisode => 'Vorherige Episode';
	@override String get lockControls => 'Steuerelemente sperren';
	@override String get unlockControls => 'Steuerelemente entsperren';
	@override String get aspectRatio => 'Seitenverhältnis';
	@override String get fitToScreen => 'An Bildschirm anpassen';
	@override String get playbackError => 'Wiedergabefehler';
	@override String get sourceUnavailable => 'Quelle nicht verfügbar, bitte anderen Server wählen';
	@override String get buffering => 'Wird gepuffert...';
	@override String get subtitleTranslation => 'Untertitel-Übersetzung';
	@override String get subtitleTargetLanguage => 'Zielsprache';
	@override String get videoEngineSection => 'Video-Engine & Einstellungen';
	@override String get mediaKitTitle => 'Media Kit (MPV)';
	@override String get mediaKitSubtitle => 'Eigenständige Player-Engine mit erweiterter Untertitel- & Shader-Unterstützung';
	@override String get betterPlayerTitle => 'Better Player (ExoPlayer)';
	@override String get betterPlayerSubtitle => 'Offizielle native Android-Video-Rendering-Engine';
	@override String get playbackDefaultsSection => 'Wiedergabe-Standards';
	@override String get defaultServerType => 'Standard-Servertyp (Sub / Dub)';
	@override String get serverAny => 'Beliebig';
	@override String get defaultVideoQuality => 'Standard-Videoqualität';
	@override String get customOption => 'Benutzerdefiniert...';
	@override String get customVideoQualityTitle => 'Benutzerdefinierte Videoqualität';
	@override String get customVideoQualityHint => 'z. B. 4K, 2160p, 1440p, 1080p';
	@override String get defaultAudioLang => 'Standard-Audiosprache';
	@override String get customAudioLangTitle => 'Benutzerdefinierte Audiosprache';
	@override String get customAudioLangHint => 'z. B. jpn, eng, spa, de';
	@override String get defaultSubtitleLang => 'Standard-Untertitelsprache';
	@override String get customSubtitleLangTitle => 'Benutzerdefinierte Untertitelsprache';
	@override String get customSubtitleLangHint => 'z. B. eng, spa, ger, ja';
	@override String get autoNextQuickSkipSection => 'Auto-Weiter & Schnell-Skip';
	@override String get autoSwitchNextEpisode => 'Automatisch zur nächsten Episode wechseln';
	@override String get autoSwitchNextEpisodeSubtitle => 'Nächste Episode automatisch laden, wenn Countdown oder Video endet';
	@override String get nextEpisodePromptThreshold => 'Schwelle für Nächste-Episode-Hinweis';
	@override String secondsBeforeEnd({required String seconds}) => '${seconds}s vor Ende';
	@override String get showQuickSkip => 'Schnell-Skip-Button anzeigen';
	@override String get showQuickSkipSubtitle => 'Schnellsuch-Button (+Xs) während der Wiedergabe anzeigen';
	@override String get quickSkipDuration => 'Schnell-Skip-Dauer';
	@override String get subtitlesGesturesSection => 'Untertitel & Gesten';
	@override String get subtitlePreferences => 'Untertitel-Einstellungen';
	@override String get subtitlePreferencesSubtitle => 'Aussehen der Untertitel und Rendering-Engine anpassen';
	@override String get subtitleTranslationSubtitle => 'KI-Übersetzungsanbieter, API-Schlüssel und Auto-Übersetzung einrichten';
	@override String get gestureArea => 'Gestenbereich';
	@override String get gestureAreaSubtitle => 'Aktive Bereiche für Lautstärke und Helligkeit anpassen';
	@override String get enableGestures => 'Gesten aktivieren';
	@override String get enableGesturesSubtitle => 'Wischen zum Spulen, für Lautstärke und Helligkeit erlauben';
	@override String get swapVolumeBrightness => 'Lautstärke & Helligkeit tauschen';
	@override String get swapVolumeBrightnessSubtitle => 'Lautstärke links und Helligkeit rechts platzieren';
	@override String get pipTitle => 'Bild-in-Bild';
	@override String get pipBehavior => 'Bild-in-Bild-Verhalten';
	@override String get pauseOnInactive => 'Bei Benachrichtigungs- oder Kontrollleiste pausieren';
	@override String get pauseOnInactiveSubtitle => 'Die Wiedergabe beim Öffnen der Benachrichtigungs- oder Kontrollleiste automatisch pausieren';
	@override String get playback => 'Wiedergabe';
	@override String get selectQuality => 'Qualität auswählen';
	@override String get playbackSpeed => 'Wiedergabegeschwindigkeit';
	@override String get videoQuality => 'Videoqualität';
	@override String get playerSettings => 'Playereinstellungen';
	@override String get keyboardShortcuts => 'Tastenkombinationen';
	@override String get noServers => 'Keine Server verfügbar';
}

// Path: reader
class _Translations$reader$de extends Translations$reader$en {
	_Translations$reader$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get mode => 'Lesemodus';
	@override String get modeWebtoon => 'Webtoon (vertikal fortlaufend)';
	@override String get modePaged => 'Seitenweise';
	@override String get modeContinuous => 'Horizontal fortlaufend';
	@override String get readingDirection => 'Leserichtung';
	@override String get leftToRight => 'Von links nach rechts';
	@override String get rightToLeft => 'Von rechts nach links (Manga)';
	@override String get vertical => 'Vertikal';
	@override String get backgroundColor => 'Hintergrundfarbe';
	@override String get fitWidth => 'An Breite anpassen';
	@override String get fitHeight => 'An Höhe anpassen';
	@override String get zoom => 'Zoom';
	@override String pageNumber({required int current, required int total}) => 'Seite ${current} von ${total}';
	@override String get previousChapter => 'Vorheriges Kapitel';
	@override String get nextChapter => 'Nächstes Kapitel';
	@override String get previousPage => 'Vorherige Seite';
	@override String get nextPage => 'Nächste Seite';
	@override String get chaptersList => 'Kapitelliste';
	@override String get settings => 'Reader-Einstellungen';
	@override String get bgBlack => 'Schwarz';
	@override String get bgDarkGrey => 'Dunkelgrau';
	@override String get bgWhite => 'Weiß';
	@override String get pageTransition => 'Seitenübergang';
	@override String get controlsBehavior => 'Steuerung & Verhalten';
	@override String get miniStatusPill => 'Mini-Statusleiste';
	@override String get miniStatusPillSubtitle => 'Seitenzahl & Fortschritt anzeigen, wenn Steuerung ausgeblendet ist';
	@override String get tapToTurnPages => 'Tippen zum Umblättern';
	@override String get tapToTurnPagesSubtitle => 'Bildschirmränder antippen zum Blättern, Mitte für Steuerung';
	@override String get keepScreenAwake => 'Bildschirm wach halten';
	@override String get keepScreenAwakeSubtitle => 'Verhindern, dass sich der Bildschirm beim Lesen abschaltet';
	@override String get failedLoadChapters => 'Kapitel konnten nicht geladen werden';
	@override String get failedLoadPages => 'Seiten konnten nicht geladen werden';
	@override String get emptyChapter => 'Leeres Kapitel';
	@override String get noReadableText => 'Kein lesbarer Text gefunden.';
	@override String get autoScroll => 'Automatisch scrollen';
	@override String get stopAutoScroll => 'Automatisches Scrollen stoppen';
}

// Path: library
class _Translations$library$de extends Translations$library$en {
	_Translations$library$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get animeTab => 'Animes';
	@override String get mangaTab => 'Mangas';
	@override String get empty => 'Deine Bibliothek ist leer';
	@override String get emptyDescription => 'Verfolge hier deine Lieblings-Animes und -Mangas';
	@override String get fromLibrary => 'Aus der Bibliothek';
	@override String get cloud => 'Cloud-Bibliothek';
	@override String get local => 'Lokale Bibliothek';
	@override String get emptyList => 'Leere Liste';
	@override String get failedLoad => 'Bibliothek konnte nicht geladen werden';
}

// Path: tracking
class _Translations$tracking$de extends Translations$tracking$en {
	_Translations$tracking$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Synchronisation & Tracking';
	@override String connectedAs({required String username}) => 'Verbunden als ${username}';
	@override String get notConnected => 'Nicht verbunden';
	@override String get connectAnilist => 'Mit AniList verbinden';
	@override String get connectMal => 'Mit MyAnimeList verbinden';
	@override String get statusWatching => 'Am Schauen';
	@override String get statusReading => 'Am Lesen';
	@override String get statusCompleted => 'Abgeschlossen';
	@override String get statusPlanToWatch => 'Geplant zum Schauen';
	@override String get statusPlanToRead => 'Geplant zum Lesen';
	@override String get statusOnHold => 'Pausiert';
	@override String get statusDropped => 'Abgebrochen';
	@override String get updateProgress => 'Fortschritt aktualisieren';
	@override String get score => 'Bewertung';
	@override String get syncTitle => 'Tracking & Synchronisierung';
	@override String credentialsTitle({required String tracker}) => '${tracker}-Zugangsdaten';
	@override String get credentialsBody => 'Gib deine eigene API-Client-ID und Secret ein, um die Standarddaten zu überschreiben.\nLeer lassen oder Zurücksetzen wählen für Standarddaten.';
	@override String activeRedirectUri({required String mode}) => 'Aktive Weiterleitungs-URI (${mode}-Modus):';
	@override String get clientId => 'Client-ID';
	@override String get clientSecret => 'Client-Secret';
	@override String get leaveEmptyDefault => 'Für Standard leer lassen';
	@override String credentialsResetSnack({required String tracker}) => '${tracker}-Zugangsdaten auf Standard zurückgesetzt';
	@override String get oAuthMethod => 'OAuth-Authentifizierungsmethode';
	@override String get authAuto => 'Auto';
	@override String get authBrowser => 'Browser';
	@override String get authWebview => 'WebView';
	@override String get syncThreshold => 'Synchronisationsschwelle';
	@override String syncThresholdSubtitle({required String percent}) => 'Episode nach ${percent}% Laufzeit als gesehen markieren';
	@override String get automationSection => 'Automatisierung';
	@override String get autoLink => 'Tracker automatisch verknüpfen';
	@override String get autoLinkSubtitle => 'Automatisch Zuordnungen mit aktiven Trackern erstellen, wenn passende IDs gefunden werden';
	@override String get autoLinkSheetHeading => 'Tracker-Einträge automatisch verbinden';
	@override String get autoLinkSheetBody => 'Normalerweise musst du Anime und Manga manuell verknüpfen. Mit Auto-Link erstellt ShonenX automatisch Zuordnungen bei passenden IDs.';
	@override String get autoLinkSheetHighlight => 'Ist ein Titel bereits in deiner Cloud-Bibliothek, erscheinen Status und Fortschritt sofort und werden automatisch synchronisiert.';
	@override String get bestResultsPrefix => 'Beste Ergebnisse: ';
	@override String get bestResultsBody => 'Nutze denselben Dienst für Entdeckungsquelle und Primär-Tracker (z. B. AniList + AniList).';
	@override String get autoLinkFooter => 'Wenn deaktiviert, werden keine automatischen Zuordnungen erstellt und nicht verknüpfte Medien nicht synchronisiert.';
	@override String get trackersSection => 'Tracker';
	@override String get guest => 'Gast';
	@override String get primaryBadge => ' (Primär)';
	@override String get loggingIn => 'Anmelden...';
	@override String loggedInAs({required String username}) => 'Angemeldet als ${username}';
	@override String get missingApiCreds => 'Fehlende API-Zugangsdaten';
	@override String get notLoggedIn => 'Nicht angemeldet';
	@override String get customApiCredsTooltip => 'Benutzerdefinierte API-Zugangsdaten';
	@override String get addCredentials => 'Zugangsdaten hinzufügen';
	@override String get login => 'Anmelden';
	@override String get manageTrackers => 'Tracker verwalten';
	@override String get refreshProfile => 'Profil aktualisieren';
	@override String get saveChanges => 'Änderungen speichern';
	@override String get about => 'ÜBER SHONENX';
}

// Path: downloads
class _Translations$downloads$de extends Translations$downloads$en {
	_Translations$downloads$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Downloads';
	@override String get active => 'Aktiv';
	@override String get completed => 'Abgeschlossen';
	@override String get pauseAll => 'Alle pausieren';
	@override String get resumeAll => 'Alle fortsetzen';
	@override String get cancelAll => 'Alle abbrechen';
	@override String get noDownloads => 'Noch keine Downloads vorhanden';
	@override String get deleteConfirm => 'Möchtest du diesen Download wirklich löschen?';
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count,
		zero: 'Keine Downloads',
		one: '1 Download',
		other: '${count} Downloads',
	);
	@override String get queue => 'Warteschlange';
	@override String get offlineFiles => 'Offline-Dateien';
	@override String get queueEmpty => 'Warteschlange ist leer';
	@override String get queueEmptySubtitle => 'Aktive Downloads werden hier angezeigt';
	@override String get clearCompleted => 'Abgeschlossene entfernen';
	@override String get failedLoadQueue => 'Downloadwarteschlange konnte nicht geladen werden';
	@override String get noFiles => 'Keine heruntergeladenen Dateien';
	@override String get noMatchingFiles => 'Keine passenden Downloads';
	@override String get deleteFolder => 'Ordner löschen';
	@override String get emptyFolder => 'Ordner ist leer';
	@override String get batchDownload => 'Stapel-Download';
	@override String get downloadChapter => 'Kapitel herunterladen';
	@override String get downloadStarted => 'Download gestartet';
	@override String get deleteDownload => 'Download löschen';
	@override String get downloadedFilesSubtitle => 'Heruntergeladene Folgen und Kapitel werden hier angezeigt.';
	@override String get couldNotLoadFiles => 'Heruntergeladene Dateien konnten nicht geladen werden';
}

// Path: settings
class _Translations$settings$de extends Translations$settings$en {
	_Translations$settings$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Einstellungen';
	@override String get general => 'Allgemein';
	@override String get appearance => 'Erscheinungsbild';
	@override String get appearanceSubtitle => 'Theme, reines Schwarz (AMOLED), Akzentfarben';
	@override String get player => 'Player';
	@override String get playerSubtitle => 'Gesten, Standardqualität, Intro überspringen';
	@override String get reader => 'Reader';
	@override String get readerSubtitle => 'Lesemodus, Hintergrund, Skalierung';
	@override String get extensions => 'Erweiterungen';
	@override String get extensionsSubtitle => 'Externe Laufzeit-Engines und Quell-Plugins';
	@override String get addons => 'Add-ons';
	@override String get addonsSubtitle => 'Torrent-Engines und Streaming-Dienste';
	@override String get downloads => 'Downloads';
	@override String get downloadsSubtitle => 'Download-Pfad, Dateibenennung';
	@override String get content => 'Inhalt';
	@override String get contentSubtitle => 'Inhaltsfilter, 18+ Inhalte umschalten';
	@override String get security => 'Sicherheit & Datenschutz';
	@override String get securitySubtitle => 'PIN-Sperre, Biometrie, App-Schutz';
	@override String get tracking => 'Tracking & Konten';
	@override String get trackingSubtitle => 'AniList- und MyAnimeList-Verbindungen';
	@override String get backup => 'Sicherung & Wiederherstellung';
	@override String get backupSubtitle => 'Eigene Daten exportieren oder importieren';
	@override String get ui => 'Benutzeroberfläche';
	@override String get uiSubtitle => 'Kartenstile, Layouts';
	@override String get home => 'Startbildschirm';
	@override String get homeSubtitle => 'Abschnitte und Layout der Startseite';
	@override String get notifications => 'Benachrichtigungen';
	@override String get notificationsSubtitle => 'Abonnements und Benachrichtigungen verwalten';
	@override String get cache => 'Cache-Verwaltung';
	@override String get cacheSubtitle => 'Cache und Miniaturbilder leeren';
	@override String get updates => 'Updates';
	@override String get updatesSubtitle => 'Nach Updates für ShonenX suchen';
	@override String get about => 'Über ShonenX';
	@override String get aboutSubtitle => 'Version, Entwickler und Links';
	@override String get discordRpc => 'Discord Rich Presence';
	@override String get discordRpcSubtitle => 'Wiedergabestatus an Discord senden';
	@override String get troubleshoot => 'Fehlerbehebung & Reparatur';
	@override String get troubleshootSubtitle => 'Fehlende Episoden und Verknüpfungen reparieren';
	@override String get debug => 'Debug-Modus';
	@override String get debugSubtitle => 'Benachrichtigungen und UI-Komponenten testen';
	@override String get logs => 'Protokolle';
	@override String get logsSubtitle => 'App-Protokolle einsehen, kopieren und exportieren';
	@override String get permissions => 'Berechtigungen';
	@override String get permissionsSubtitle => 'App-Berechtigungen verwalten';
	@override String get support => 'Unterstützung';
	@override String get dataSync => 'Daten & Synchronisation';
	@override String get misc => 'Sonstiges';
	@override String get integrations => 'Integrationen';
	@override String get advanced => 'Erweitert';
	@override String get language => 'Sprache';
	@override String get languageSubtitle => 'Oberflächensprache auswählen (Deutsch)';
	@override String get systemDefault => 'Systemstandard';
	@override String get themeMode => 'Design-Modus';
	@override String get themeSystem => 'System';
	@override String get themeLight => 'Hell';
	@override String get themeDark => 'Dunkel';
	@override String get amoled => 'AMOLED (Reines Schwarz)';
	@override String get dynamicColor => 'Dynamische Farben';
	@override String get accentColor => 'Akzentfarbe';
	@override String get uiScaling => 'UI-Skalierung';
	@override String get roundness => 'Eckenabrundung';
	@override String get adultContent => '18+ Inhalte für Erwachsene';
	@override String get titleLanguage => 'Bevorzugte Titelsprache';
	@override String get clearCache => 'Cache leeren';
	@override String get cacheCleared => 'Cache erfolgreich geleert';
	@override String get checkUpdates => 'Nach Updates suchen';
	@override String version({required String version}) => 'Version ${version}';
	@override String get themes => 'Designs';
	@override String get effects => 'Effekte';
	@override String get wallpaper => 'Hintergrundbild';
	@override String get resetDefaults => 'Auf Standard zurücksetzen';
	@override String get themeResetSuccess => 'Design-Einstellungen zurückgesetzt';
	@override String get mode => 'Modus';
	@override String get display => 'Anzeige';
	@override String get storage => 'Speicher';
	@override String get location => 'Download-Pfad';
	@override String get filters => 'Filter';
	@override String get safe => 'Sicher';
	@override String get mixed => 'Gemischt';
	@override String get adultOnly => 'Nur 18+';
	@override String get links => 'Links';
	@override String get reportIssue => 'Problem melden';
	@override String get developer => 'Entwickler';
	@override String get contributors => 'Mitwirkende';
	@override String get maxCacheSize => 'Maximale Cache-Größe';
	@override String get clearEntireCache => 'Gesamten Cache leeren';
	@override String get supportDevelopment => 'Entwicklung unterstützen';
	@override String get supportDevelopmentSubtitle => 'Kauf mir einen Kaffee, um das Projekt am Leben und werbefrei zu halten!';
	@override String get info => 'Info';
	@override String get customize => 'Anpassen';
	@override String get advancedSettings => 'Einstellungen';
	@override String get colorSource => 'Farbquelle';
	@override String get colorSourceDynamicNote => 'Das Farbschema wird von Dynamische Farben verwaltet.';
	@override String get colorTweaks => 'Farbanpassungen';
	@override String get dynamicColorSubtitle => 'Verwendet Farben des Hintergrundbilds';
	@override String get amoledSubtitle => 'Spart Akku auf OLED-Bildschirmen';
	@override String get amoledDisabledWithWallpaper => 'Deaktiviert, solange ein Hintergrundbild festgelegt ist';
	@override String get themeVariantTitle => 'Farbmischung';
	@override String get themeVariantSubtitle => 'Wie Systemfarben in die Palette gemischt werden';
	@override String get themeStyle => 'Stil der Farbmischung';
	@override String get swapColors => 'Farben tauschen';
	@override String get swapColorsSubtitle => 'Primär- und Sekundärfarben tauschen';
	@override String get presets => 'Voreinstellungen';
	@override String get themePresetsTitle => 'Design-Voreinstellungen & Galerie';
	@override String get themePresetsSubtitle => 'Designs entdecken & JSON-Voreinstellungen importieren/exportieren';
	@override String get exclusiveThemes => 'Exklusive Designs';
	@override String get standardSchemes => 'Standard-Farbschemata';
	@override String get exclusiveSchemes => 'Exklusive Farbschemata';
	@override String get topGeneratedSchemes => 'Top-generierte Farbschemata';
	@override String get followSystemLanguage => 'Systemsprache des Geräts verwenden';
	@override String translationCoverage({required Object percent, required Object translated, required Object total}) => '${percent}% übersetzt · ${translated}/${total}';
	@override String get translationCoverageNote => 'Abdeckung der erfassten Oberflächentexte. Fehlende Übersetzungen werden auf Englisch angezeigt. Manche Ansichten können noch unübersetzte Texte enthalten.';
	@override String get immersiveMode => 'Immersiver Modus';
	@override String get shellCustomizer => 'Oberfläche anpassen';
	@override String get style => 'STIL';
	@override String get layout => 'LAYOUT';
	@override String get lineHeight => 'Zeilenhöhe';
}

// Path: tv
class _Translations$tv$de extends Translations$tv$en {
	_Translations$tv$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'ShonenX TV';
	@override String get home => 'Startseite';
	@override String get discover => 'Entdecken';
	@override String get library => 'Bibliothek';
	@override String get settings => 'Einstellungen';
}

// Path: episodes
class _Translations$episodes$de extends Translations$episodes$en {
	_Translations$episodes$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count,
		zero: 'Keine Episoden',
		one: '1 Episode',
		other: '${count} Episoden',
	);
}

// Path: chapters
class _Translations$chapters$de extends Translations$chapters$en {
	_Translations$chapters$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count,
		zero: 'Keine Kapitel',
		one: '1 Kapitel',
		other: '${count} Kapitel',
	);
}

// Path: results
class _Translations$results$de extends Translations$results$en {
	_Translations$results$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count,
		zero: 'Keine Ergebnisse',
		one: '1 Ergebnis',
		other: '${count} Ergebnisse',
	);
}

// Path: notifications
class _Translations$notifications$de extends Translations$notifications$en {
	_Translations$notifications$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count,
		zero: 'Keine Benachrichtigungen',
		one: '1 Benachrichtigung',
		other: '${count} Benachrichtigungen',
	);
	@override String get manageTitle => 'Anime-Benachrichtigungen verwalten';
	@override String get emptyTitle => 'Noch keine Abonnements';
	@override String get emptySubtitle => 'Du kannst Benachrichtigungen für kommende Episoden direkt auf der Anime-Detailseite aktivieren.';
	@override String get upcoming => 'Bevorstehend';
	@override String get allSubscriptions => 'Alle Abonnements';
	@override String get followingSeason => 'Ganze Staffel verfolgt';
	@override String get followingNextEp => 'Nächste Episode verfolgt';
	@override String nextReminder({required String time}) => 'Nächste Erinnerung: ${time}';
}

// Path: items
class _Translations$items$de extends Translations$items$en {
	_Translations$items$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String selected({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count,
		one: '1 Element ausgewählt',
		other: '${count} Elemente ausgewählt',
	);
}

// Path: history
class _Translations$history$de extends Translations$history$en {
	_Translations$history$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get searchHint => 'Verlauf durchsuchen...';
	@override String get empty => 'Kein Verlauf gefunden';
	@override String get selectItems => 'Elemente auswählen';
	@override String get selectAll => 'Alle auswählen';
	@override String get deselectAll => 'Alle abwählen';
	@override String get pickUpWhereYouLeftOff => 'Weiterschauen, wo du aufgehört hast';
	@override String get selectItemsToDelete => 'Zu löschende Elemente auswählen';
	@override String get deleteSelected => 'Auswahl löschen';
	@override String get cancelSelection => 'Auswahl abbrechen';
	@override String deletedCount({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count,
		one: '1 Eintrag aus dem Verlauf gelöscht',
		other: '${count} Einträge aus dem Verlauf gelöscht',
	);
	@override String get removed => 'Aus dem Verlauf entfernt';
	@override String get openDetails => 'Details öffnen (ohne Wiedergabe)';
	@override String get failedLoad => 'Verlauf konnte nicht geladen werden';
	@override String get noMatchingItems => 'Keine passenden Verlaufseinträge';
}

// Path: ui
class _Translations$ui$de extends Translations$ui$en {
	_Translations$ui$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get settingsExperimental => 'Experimentell';
	@override String get settingsLayoutMotion => 'Layout & Bewegung';
	@override String get settingsLayoutMotionSubtitle => 'Globale Größenanpassung und Sheet-Bewegung — Theme-Farben befinden sich unter Darstellung';
	@override String get settingsHomeScreen => 'Startbildschirm';
	@override String get settingsMediaCards => 'Medienkarten';
	@override String get settingsEpisodes => 'Episoden';
	@override String get settingsNavigationBar => 'Navigationsleiste';
	@override String get settingsExperimentalTvTitle => 'Experimentelles TV / Neue Oberfläche';
	@override String get settingsExperimentalTvSubtitle => 'Eine cinematische, räumliche Oberfläche für D-Pad, Fernbedienung und Tastaturnavigation';
	@override String get settingsSizingTitle => 'Größe & Ecken';
	@override String get settingsSizingSubtitle => 'Eckenradius, Widget-Skala und Textskala anpassen';
	@override String get settingsSheetPhysicsTitle => 'Sheet-Physik';
	@override String get settingsSheetPhysicsSubtitle => 'Bewegungsphysik der unteren Sheets anpassen';
	@override String get settingsSheetPhysicsHammer => 'Hammer';
	@override String get settingsSheetPhysicsSlideUp => 'Nach oben gleiten';
	@override String get settingsHeaderStyleTitle => 'Header-Stil';
	@override String get settingsHeaderStyleSubtitle => 'Layout des Startbildschirm-Headers wählen';
	@override String get settingsCardStyleTitle => 'Kartenstil';
	@override String get settingsCardStyleSubtitle => 'Stil der Medienkarten auf Start & Entdecken';
	@override String get settingsContinueWatchingTitle => 'Weiterschauen-Stil';
	@override String get settingsContinueWatchingSubtitle => 'Stil der Karten in der Weiterschauen-Reihe';
	@override String get settingsContinueReadingTitle => 'Weiterlesen-Stil';
	@override String get settingsContinueReadingSubtitle => 'Stil der Karten in der Weiterlesen-Reihe';
	@override String get settingsEpisodeViewTitle => 'Episoden- / Kapitellayout';
	@override String get settingsEpisodeViewSubtitle => 'Standardansicht für Episodenlisten';
	@override String get settingsNavBarTitle => 'Navigationsleisten-Stil';
	@override String get settingsNavBarSubtitle => 'Stil der unteren Navigationsleiste';
}

// Path: about
class _Translations$about$de extends Translations$about$en {
	_Translations$about$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get checkUpdatesSubtitle => 'Update-Einstellungen und Vorabversionsoptionen';
	@override String get githubSubtitle => 'Quellcode und Releases';
	@override String get discordSubtitle => 'Tritt der Community bei';
	@override String get reportIssueSubtitle => 'Fehler gefunden? Sag uns Bescheid';
	@override String get loadingContributors => 'Mitwirkende werden geladen...';
	@override String get failedContributors => 'Mitwirkende konnten nicht geladen werden';
	@override String contributionsCount({required String count}) => '${count} Beiträge';
}

// Path: addons
class _Translations$addons$de extends Translations$addons$en {
	_Translations$addons$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get updatesAvailable => 'Updates für Add-ons verfügbar.';
	@override String get upToDate => 'Alle Add-ons sind aktuell.';
	@override String checkFailed({required String error}) => 'Update-Prüfung fehlgeschlagen: ${error}';
	@override String get downloadInProgress => 'Download läuft...';
	@override String installFailed({required String name, required String error}) => 'Installation von ${name} fehlgeschlagen: ${error}';
	@override String updateAvailableDialog({required String name}) => 'Ein Update für ${name} ist verfügbar.';
	@override String installedActiveDialog({required String name}) => '${name} ist installiert und aktiv.';
	@override String get actionUpdate => 'Aktualisieren';
	@override String get actionUninstall => 'Deinstallieren';
	@override String get actionInstall => 'Installieren';
	@override String get actionInstalled => 'Installiert';
	@override String updateFailed({required String name, required String error}) => 'Update von ${name} fehlgeschlagen: ${error}';
	@override String uninstalled({required String name}) => '${name} deinstalliert';
	@override String uninstallFailed({required String name, required String error}) => 'Deinstallation von ${name} fehlgeschlagen: ${error}';
	@override String get availableSection => 'Verfügbare Add-ons';
	@override String get noneRegistered => 'Keine Add-ons registriert.';
	@override String get maintenanceSection => 'Wartung';
	@override String get checkUpdatesSubtitle => 'Nach neuen Versionen installierter Add-ons suchen';
}

// Path: cache
class _Translations$cache$de extends Translations$cache$en {
	_Translations$cache$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get storageUsage => 'Speichernutzung';
	@override String usedOutOf({required String used, required String total}) => '${used} MB von ${total} verwendet';
	@override String get isarActive => 'Isar-Datenbankspeicher aktiv';
	@override String get sectionTitle => 'Caching-Einstellungen';
	@override String get enableHttp => 'HTTP-Caching aktivieren';
	@override String get enableHttpSubtitle => 'Netzwerkantworten zwischenspeichern, um Seiten schneller zu laden und Daten zu sparen.';
	@override String get bypassTitle => 'Cache umgehen (Aktualisierung erzwingen)';
	@override String get bypassSubtitle => 'Erzwingt Netzwerkanfragen und umgeht zwischengespeicherte Ergebnisse.';
	@override String get globalActions => 'Globale Aktionen';
	@override String get clearEntireSubtitle => 'Alle zwischengespeicherten Dateien und Netzwerkprotokolle löschen.';
}

// Path: content
class _Translations$content$de extends Translations$content$en {
	_Translations$content$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get episodeMetadata => 'Episoden-Metadaten';
	@override String get episodeMetadataProvider => 'Anbieter für Episoden-Metadaten';
	@override String get availableProviders => 'Verfügbare Anbieter';
	@override String get availableProvidersSubtitle => 'Wähle aus, welcher Anbieter Episodentitel und Vorschaubilder anreichert.';
	@override String get providerAutoTitle => 'Automatisch (Empfohlen)';
	@override String get providerTenraiSubtitle => 'Offizielle Titel, Ausstrahlungsdaten & Vorschaubilder von MyAnimeList';
	@override String get providerKitsuSubtitle => 'Community-Titel, Zusammenfassungen & Vorschaubilder';
	@override String get providerAnizipSubtitle => 'Schnelle Titel & Zusammenfassungen von AniList / MAL';
	@override String get providerDisabled => 'Deaktiviert';
	@override String get providerDisabledSubtitle => 'Rohe Stream-Titel ohne externe Metadaten';
}

// Path: permissions
class _Translations$permissions$de extends Translations$permissions$en {
	_Translations$permissions$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get systemSection => 'Systemberechtigungen';
	@override String get checking => 'Wird geprüft...';
	@override String get granted => 'Erteilt';
	@override String get denied => 'Verweigert';
	@override String get deniedLocked => 'Verweigert (Gesperrt)';
	@override String get restricted => 'Eingeschränkt';
	@override String get notifSubtitle => 'Push-Benachrichtigungen und Episoden-Erinnerungen';
	@override String get batteryTitle => 'Akku-Optimierung ignorieren';
	@override String get batterySubtitle => 'Downloads im Hintergrund weiterlaufen lassen';
	@override String get exactAlarmsTitle => 'Genaue Alarme (Android 12+)';
	@override String get exactAlarmsSubtitle => 'Präzise Ausstrahlungserinnerungen ohne Systemverzögerung planen';
	@override String get storageLegacyTitle => 'Speicher (Android 10 und niedriger)';
	@override String get storageLegacySubtitle => 'Downloads auf älteren Android-Versionen speichern';
	@override String get manageStorageTitle => 'Externen Speicher verwalten (Android 11+)';
	@override String get manageStorageSubtitle => 'Downloads in benutzerdefinierten Verzeichnissen speichern';
	@override String get permanentlyDeniedNote => 'Wenn eine Berechtigung dauerhaft verweigert wurde, öffnet ein Tippen die App-Einstellungen zur manuellen Freigabe.';
}

// Path: source
class _Translations$source$de extends Translations$source$en {
	_Translations$source$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String settingsTitle({required String name}) => '${name}-Einstellungen';
	@override String get settingsCfInactive => 'Inaktiv (In-App Cloudflare-Bypass ist aktiviert)';
	@override String get settingsDefault => 'Standard';
	@override String get settingsCfDisableHint => 'Deaktiviere "In-App Cloudflare-Bypass", um einen benutzerdefinierten Proxy zu verwenden.';
	@override String get settingsMinOneOption => 'Mindestens eine Option muss ausgewählt sein.';
	@override String get noSources => 'Keine Quellen verfügbar';
	@override String get switchSource => 'Quelle wechseln';
	@override String get changeSource => 'Quelle ändern';
	@override String get fixMatch => 'Zuordnung korrigieren';
	@override String get noMatches => 'Keine Übereinstimmungen gefunden.';
	@override String get unableOpenWebsite => 'Website kann nicht geöffnet werden';
	@override String get retrySource => 'Quelle erneut versuchen';
	@override String get searchSource => 'Quelle durchsuchen';
	@override String get failedLoadSources => 'Quellen konnten nicht geladen werden';
	@override String get selectSource => 'Quelle auswählen';
	@override String get selectSources => 'Quellen auswählen';
	@override String get loadingSources => 'Quellen werden geladen...';
	@override String get searchSources => 'Quellen suchen...';
}

// Path: updates
class _Translations$updates$de extends Translations$updates$en {
	_Translations$updates$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get latestVersion => 'Du verwendest die neueste Version!';
	@override String get linuxSection => 'Linux-Installation & Updater';
	@override String get linuxOpenTitle => 'Linux-Update-Manager öffnen';
	@override String get linuxOpenSubtitle => 'Interaktiver Installer, Repo-/Icon-Konfiguration und Live-Terminalausgabe';
	@override String get checkNow => 'Jetzt prüfen';
	@override String get checkNowSubtitle => 'Neueste Releases direkt von GitHub abrufen';
	@override String get checkButton => 'Prüfen';
	@override String get preferences => 'Einstellungen';
	@override String get includePrerelease => 'Vorabversionen einschließen';
	@override String get includePrereleaseSubtitle => 'Frühe Builds erhalten, die auf GitHub als Pre-Release markiert sind';
	@override String get autoCheck => 'Beim Start automatisch prüfen';
	@override String get autoCheckSubtitle => 'Beim Start der Anwendung automatisch nach Updates suchen';
	@override String get browseReleases => 'Releases durchsuchen';
	@override String get browseReleasesSubtitle => 'Tippe auf ein Release für das vollständige Changelog und Download-Optionen';
	@override String get loadFailed => 'Releases konnten nicht geladen werden.';
	@override String get noneFound => 'Keine Releases gefunden.';
}

// Path: backup
class _Translations$backup$de extends Translations$backup$en {
	_Translations$backup$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get selectAtLeastOne => 'Wähle mindestens eine Kategorie zum Exportieren';
	@override String get saveDialogTitle => 'Backup speichern';
	@override String get saved => 'Backup gespeichert';
	@override String exportFailed({required String error}) => 'Export fehlgeschlagen: ${error}';
	@override String get fileEmpty => 'Backup-Datei ist leer';
	@override String get noValidData => 'Keine gültigen Backup-Daten in der Datei gefunden';
	@override String invalidFile({required String error}) => 'Ungültige Backup-Datei: ${error}';
	@override String get restoreSection => 'Wiederherstellen';
	@override String get restoreSectionSubtitle => 'Daten aus einer zuvor exportierten Backup-Datei importieren';
	@override String get restoreFromFile => 'Aus Datei wiederherstellen';
	@override String get restoreFromFileSubtitle => 'Wähle eine .json-Backup-Datei zum Prüfen und Wiederherstellen';
	@override String get exportSection => 'Exportieren';
	@override String get exportSectionSubtitle => 'Wähle aus, was in deiner Backup-Datei enthalten sein soll';
	@override String localRecordsCount({required String count}) => '${count} lokale Einträge';
	@override String get exporting => 'Exportiere…';
	@override String get saveBackup => 'Backup speichern';
	@override String get shareBackup => 'Backup teilen';
	@override String get importPreviewTitle => 'Import-Vorschau';
	@override String get restoredSuccess => 'Backup erfolgreich wiederhergestellt';
	@override String importFailed({required String error}) => 'Import fehlgeschlagen: ${error}';
	@override String get importWarning => 'Beim Import werden vorhandene Daten der ausgewählten Kategorien ersetzt.';
	@override String get categoriesSection => 'Kategorien';
	@override String get confirmImport => 'Import bestätigen';
	@override String get importing => 'Importiere…';
	@override String categoriesSelected({required String count}) => '${count} Kategorien ausgewählt';
	@override String itemsReplace({required String incoming, required String existing}) => '${incoming} Elemente → ersetzt ${existing} vorhandene';
	@override String itemsCount({required String count}) => '${count} Elemente';
}

// Path: download
class _Translations$download$de extends Translations$download$en {
	_Translations$download$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get organizationSection => 'Organisation';
	@override String get createSubfolders => 'Anime-Ordner erstellen';
	@override String get createSubfoldersSubtitle => 'Gruppiert Episoden in einem Ordner mit dem Anime-Titel';
	@override String get fileNameFormat => 'Dateinamensformat';
	@override String previewFormat({required String preview}) => '↳ Vorschau: ${preview}';
	@override String get networkSection => 'Netzwerk & Integration';
	@override String get wifiOnly => 'Nur über WLAN herunterladen';
	@override String get wifiOnlySubtitle => 'Downloads bei mobiler Datenverbindung pausieren';
	@override String get useOneDm => 'Externen Downloader verwenden (1DM)';
	@override String get useOneDmSubtitle => 'Links an externe Apps statt der integrierten Engine senden';
	@override String get oneDmNotInstalled => '1DM ist nicht auf deinem Gerät installiert. Schneller Multi-Thread-Downloader für Android.';
	@override String get whatIsOneDm => 'Was ist 1DM?';
	@override String get aboutOneDmTitle => 'Über 1DM Downloader';
	@override String get aboutOneDmBody => '1DM ist ein beliebter Android-Download-Manager mit bis zu 32 parallelen Verbindungen, Hintergrund-Downloads und intelligenter Fehlerbehebung.\n\nWenn installiert, kann ShonenX Episoden-Streams direkt an 1DM senden.';
	@override String get getOnPlayStore => 'Im Play Store holen';
	@override String get performanceSection => 'Leistungsoptimierungen';
	@override String get maxQueue => 'Max. Warteschlange (Gleichzeitige Downloads)';
	@override String get maxQueueSubtitle => 'Maximale gleichzeitige aktive Downloads';
	@override String get maxSegments => 'Max. gleichzeitige Segmente (HLS)';
	@override String get maxSegmentsSubtitle => 'Parallele Threads für Stream-Segmente';
	@override String get remuxerPref => 'HLS-Remuxer-Einstellung';
	@override String get locationChanged => 'Download-Speicherort erfolgreich geändert.';
	@override String get reviewFilesTitle => 'Zu verschiebende Dateien prüfen';
	@override String movingTo({required String path}) => 'Verschieben nach:\n${path}';
	@override String selectedOfTotal({required String selected, required String total}) => '${selected} von ${total} ausgewählt';
	@override String movedFiles({required String count}) => '${count} Dateien verschoben und Speicherort aktualisiert.';
	@override String moveSelectedBtn({required String count}) => 'Ausgewählte verschieben (${count}) & Ort ändern';
	@override String get changedLocationOnly => 'Speicherort geändert, ohne Dateien zu verschieben.';
	@override String get changeLocationOnlyBtn => 'Nur Speicherort ändern (Nichts verschieben)';
}

// Path: security
class _Translations$security$de extends Translations$security$en {
	_Translations$security$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get appLockActive => 'App-Sperre ist aktiv';
	@override String get appLockDisabled => 'App-Sperre ist deaktiviert';
	@override String get protectedPinBio => 'Geschützt mit PIN & Biometrie';
	@override String get protectedPin => 'Geschützt mit 4-stelliger PIN';
	@override String get setupPinPrompt => 'Richte eine PIN ein, um deine Daten zu schützen.';
	@override String get appLockSection => 'App-Sperre';
	@override String get enableAppLock => 'App-Sperre aktivieren';
	@override String get enableAppLockSubtitle => 'Authentifizierung zum Öffnen von ShonenX erforderlich';
	@override String get disableAppLock => 'App-Sperre deaktivieren';
	@override String get disableAppLockSubtitle => 'PIN eingeben, um App-Sperre auszuschalten';
	@override String get changePin => 'PIN ändern';
	@override String get changePinSubtitle => 'Deine 4-stellige Sicherheits-PIN aktualisieren';
	@override String get pinUpdated => 'PIN erfolgreich aktualisiert';
	@override String get biometricUnlock => 'Biometrische Entsperrung';
	@override String get confirmBiometricsReason => 'Biometrie bestätigen, um Entsperrung zu aktivieren';
	@override String get autoPromptBiometrics => 'Biometrie automatisch abfragen';
	@override String get autoPromptBiometricsSubtitle => 'Abfrage sofort beim Öffnen der App anzeigen';
	@override String get autoLockTimeout => 'Auto-Sperre-Zeitlimit';
	@override String get privacySection => 'Datenschutz';
	@override String get incognitoMode => 'Inkognito-Modus';
	@override String get incognitoSubtitle => 'Wiedergabe-, Leseverlauf und Cloud-Tracking pausieren';
	@override String get incognitoSheetHeading => 'Privates Ansehen & Lesen';
	@override String get incognitoSheetBody => 'Der Inkognito-Modus verhindert, dass ShonenX deinen Fortschritt, Leseverlauf speichert oder mit Trackern synchronisiert.';
	@override String get incognitoSheetPauseNote => 'Verlauf und Cloud-Tracker-Updates sind pausiert, bis der Modus deaktiviert wird.';
	@override String get incognitoSheetFooter => 'Deine Tracker-Konten und der bestehende Verlauf bleiben erhalten. Nach dem Deaktivieren läuft alles normal weiter.';
	@override String get networkDnsSection => 'Netzwerk & DNS';
	@override String get dohTitle => 'DNS over HTTPS (DoH)';
	@override String get actionsSection => 'Aktionen';
	@override String get lockNow => 'App jetzt sperren';
	@override String get lockNowSubtitle => 'App sofort sperren, um die Sicherheit zu testen';
	@override String get resetTitle => 'Sicherheitseinstellungen zurücksetzen';
	@override String get resetSubtitle => 'PIN löschen und alle Sperreinstellungen entfernen';
	@override String get resetConfirmMessage => 'Dadurch wird deine PIN entfernt und die App-Sperre deaktiviert. Bist du sicher?';
	@override String get settingsResetSnack => 'Sicherheitseinstellungen zurückgesetzt';
	@override String get dohSheetHeading => 'Verschlüsselte DNS-Abfragen';
	@override String get dohSheetBody => 'DNS over HTTPS (DoH) verschlüsselt alle DNS-Abfragen über HTTPS gegen Überwachung und Zensur. Standardmäßig nutzt ShonenX Cloudflare DNS (1.1.1.1).';
	@override String get dohCloudflareNote => '• Cloudflare: Schnelles DNS ohne Protokollierung (1.1.1.1 & 1.0.0.1)';
	@override String get dohGoogleNote => '• Google: Sehr zuverlässiger globaler Resolver (8.8.8.8 & 8.8.4.4)';
	@override String get dohSystemNote => '• System: Umgeht DoH und nutzt das Standard-Geräte-DNS';
	@override String get dnsCacheFlushed => 'DNS-Cache erfolgreich geleert';
	@override String get testingDns => 'Teste...';
	@override String get testDns => 'DNS-Auflösung testen';
	@override String get flushDnsCache => 'DNS-Cache leeren';
	@override String get testFailed => 'Test fehlgeschlagen';
	@override String resolvedTo({required String addresses}) => 'Aufgelöst zu: ${addresses}';
}

// Path: discord
class _Translations$discord$de extends Translations$discord$en {
	_Translations$discord$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get editIdleTitle => 'Inaktiven RPC-Status anpassen';
	@override String get activityName => 'Aktivitätsname';
	@override String get detailsSubtitle => 'Details / Untertitel';
	@override String get saveChanges => 'Änderungen speichern';
	@override String get disconnectTitle => 'Discord-Konto trennen';
	@override String get disconnectMessage => 'Möchtest du dein Discord-Konto wirklich trennen? Dein gespeichertes Token wird entfernt.';
	@override String get disconnectAction => 'Trennen';
	@override String get userFallback => 'Discord-Benutzer';
	@override String get activeSynced => 'Aktiv & Synchronisiert';
	@override String get connected => 'Verbunden';
	@override String get refreshProfile => 'Profil aktualisieren';
	@override String get richPresenceTitle => 'Discord Rich Presence';
	@override String get shareActivity => 'Teile deine Seh- und Leseaktivität';
	@override String get desktopAutoConnectNote => 'Desktop-Nutzer verbinden sich automatisch über die laufende Discord-App. Token-Anmeldung ist optional (für Mobilgeräte).';
	@override String get signInButton => 'Mit Discord-Konto anmelden';
	@override String get presenceControl => 'Präsenzsteuerung';
	@override String get enableRpc => 'Discord RPC aktivieren';
	@override String get enableRpcSubtitle => 'Anime- und Manga-Aktivität übertragen';
	@override String get activityBroadcasting => 'Aktivitätsübertragung';
	@override String get showDetailsActivity => 'Aktivität auf Detailseite anzeigen';
	@override String showDetailsActivitySubtitle({required String title}) => 'Zeige "Sieht sich ${title} an" beim Durchsuchen';
	@override String get showPlayerActivity => 'Videoplayer-Aktivität anzeigen';
	@override String get showPlayerActivitySubtitle => 'Zeige "Schaut Episode X" während der Wiedergabe';
	@override String get showReaderActivity => 'Manga-Reader-Aktivität anzeigen';
	@override String get showReaderActivitySubtitle => 'Zeige "Liest Kapitel X" beim Lesen';
	@override String get presenceCustomization => 'Präsenz-Anpassung';
	@override String get idleActivityStatus => 'Inaktiver Aktivitätsstatus';
	@override String get showEpisodeNumbers => 'Episoden-/Kapitelnummern anzeigen';
	@override String get showEpisodeNumbersSubtitle => 'Aktuelle Episoden- oder Kapitelnummer einbeziehen';
	@override String get showProgress => 'Wiedergabe-/Lesefortschritt anzeigen';
	@override String get showProgressSubtitle => 'Verstrichene Zeit und Seitenfortschritt anzeigen';
	@override String get showMediaImages => 'Medien-Coverbilder anzeigen';
	@override String get showMediaImagesSubtitle => 'Anime-/Manga-Poster in Discord anzeigen';
	@override String get showViewButtons => 'Ansehen-Schaltflächen anzeigen';
	@override String get showViewButtonsSubtitle => 'Klickbaren Button zur AniList-Seite hinzufügen';
}

// Path: extensions
class _Translations$extensions$de extends Translations$extensions$en {
	_Translations$extensions$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get sourcesTitle => 'Quellen';
	@override String get catalogsSubtitle => 'Erweiterungen & Kataloge';
	@override String get allEngines => 'Alle Engines';
	@override String get allLanguages => 'Alle Sprachen';
	@override String installedCount({required String count}) => 'Installiert (${count})';
	@override String getExtensionsCount({required String count}) => 'Erweiterungen holen (${count})';
	@override String get addonsTooltip => 'Add-ons (TorrServer)';
	@override String get testTooltip => 'Erweiterungen testen';
	@override String get guideTooltip => 'Erweiterungs-Anleitung';
	@override String get searchHint => 'Erweiterungen suchen...';
	@override String get manageEngines => 'Engines verwalten';
	@override String get manageRepos => 'Repos verwalten';
	@override String get manageEnginesTitle => 'Erweiterungs-Engines verwalten';
	@override String get manageEnginesDesc => 'Externe Erweiterungs-Engines aktivieren oder deaktivieren. Aktivierte Engines erscheinen in deinen Katalogen.';
	@override String get engineMangayomiDesc => 'Externe Laufzeit-Engine für Anime- & Manga-Erweiterungen';
	@override String get engineAniyomiDesc => 'Externe Laufzeit-Engine für Manga- & Anime-Erweiterungen';
	@override String get engineCloudStreamDesc => 'Externe Laufzeit-Engine für Video-Streaming-Erweiterungen';
	@override String get engineKotatsuDesc => 'Externe Laufzeit-Engine für Manga-Lese-Erweiterungen';
	@override String get engineSoraDesc => 'Externe Laufzeit-Engine für Novel- & Anime-Erweiterungen';
	@override String get setupRuntime => 'Runtime einrichten';
	@override String get filterExtensions => 'Erweiterungen filtern';
	@override String get allRepositories => 'Alle Repositorien';
	@override String get addRepository => 'Repository hinzufügen';
	@override String get removeRepository => 'Repository entfernen';
	@override String get refreshRepository => 'Repository aktualisieren';
	@override String get failedLoad => 'Erweiterungen konnten nicht geladen werden';
	@override String get sourceSettings => 'Quelleneinstellungen';
	@override String get updateAll => 'Alle aktualisieren';
	@override String get installAll => 'Alle installieren';
	@override String get manageExtensions => 'Erweiterungen verwalten';
	@override String get noInstalled => 'Keine Erweiterungen installiert';
	@override String get extensionRuntime => 'Erweiterungslaufzeit';
	@override String get language => 'SPRACHE';
	@override String get checkForUpdates => 'Nach Updates suchen';
}

// Path: troubleshoot
class _Translations$troubleshoot$de extends Translations$troubleshoot$en {
	_Translations$troubleshoot$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get intro => 'Nutze diese Optionen bei defekter Wiedergabe, hängenden Scrapern, desynchronisiertem Tracking oder beschädigten Einstellungen.';
	@override String get storageCacheSection => 'Speicher & Cache';
	@override String get cleanIncompleteDownloads => 'Unvollständige Downloads bereinigen';
	@override String cleanIncompleteDownloadsSubtitle({required String count}) => '${count} unvollständige Aufgaben & verwaiste temporäre Dateien prüfen und löschen';
	@override String get noUnfinishedDownloads => 'Keine unvollständigen Downloads oder verwaisten Dateien gefunden.';
	@override String get reviewUnfinishedTitle => 'Unvollständige Downloads prüfen';
	@override String get reviewUnfinishedDesc => 'Wähle unvollständige Aufgaben oder temporäre Ordner zum endgültigen Entfernen.';
	@override String cleanUpBtn({required String count}) => 'Bereinigen (${count})';
	@override String cleanedUpSnack({required String count}) => '${count} Element(e) bereinigt.';
	@override String get clearImageCache => 'Bild- & Poster-Cache leeren';
	@override String get clearImageCacheSubtitle => 'Geladene Cover-Vorschaubilder und temporäre Dateien aus Speicher & Disk entfernen';
	@override String get imageCachePurged => 'Bild- & Poster-Cache aus Speicher und Disk entfernt.';
	@override String get flushScraperCache => 'Scraper-Cache leeren';
	@override String flushScraperCacheSubtitle({required String count}) => '${count} temporäre Scraper-Antworten und Stream-Links löschen';
	@override String get scraperCacheFlushed => 'Scraper-Cache geleert.';
	@override String get matchingScrapersSection => 'Zuordnung & Scraper';
	@override String get clearMediaMappings => 'Alle Medien-Zuordnungen löschen';
	@override String clearMediaMappingsSubtitle({required String count}) => '${count} bevorzugte Quellen und manuelle Zuordnungen zurücksetzen';
	@override String get clearMediaMappingsNote => 'Behebt "Episoden nicht gefunden" nach Erweiterungsupdates und erzwingt automatische Neuzuordnung.';
	@override String get clearMediaMappingsDialogTitle => 'Medien-Zuordnungen löschen?';
	@override String clearMediaMappingsDialogBody({required String count}) => 'Dadurch werden ${count} gespeicherte bevorzugte Quellen und manuelle Zuordnungen gelöscht.';
	@override String get libraryNotAffected => 'Deine Lesezeichen, der Wiedergabeverlauf und der Tracking-Fortschritt bleiben unberührt.';
	@override String get mappingsCleared => 'Medien-Zuordnungen gelöscht.';
	@override String get extensionsReposSection => 'Erweiterungen & Repositories';
	@override String get clearAllReposTitle => 'Alle Erweiterungs-Repositories löschen';
	@override String get clearAllReposSubtitle => 'Alle Repository-URLs für Aniyomi, Mangayomi, CloudStream, Kotatsu und Sora löschen';
	@override String get clearAllReposDialogTitle => 'Alle Repositories löschen?';
	@override String get clearAllReposDialogBody => 'Dadurch werden alle hinzugefügten Repository-URLs entfernt.\n\nInstallierte Erweiterungen bleiben bis zur Deinstallation erhalten.';
	@override String get clearAllBtn => 'Alle löschen';
	@override String get allReposCleared => 'Alle Erweiterungs-Repositories gelöscht.';
	@override String get uninstallAllExtTitle => 'Alle Erweiterungen deinstallieren';
	@override String get uninstallAllExtSubtitle => 'Alle Erweiterungs-Plugins über alle Engines hinweg deinstallieren';
	@override String get uninstallAllExtDialogTitle => 'Alle Erweiterungen deinstallieren?';
	@override String get uninstallAllExtDialogBody => 'Dadurch werden alle installierten Erweiterungen entfernt.\n\nBehebt Abstürze durch veraltete oder beschädigte Erweiterungen.';
	@override String get uninstallAllBtn => 'Alle deinstallieren';
	@override String get allExtUninstalled => 'Alle installierten Erweiterungen deinstalliert.';
	@override String get resetExtCacheTitle => 'Erweiterungs-Cache & Einstellungen zurücksetzen';
	@override String get resetExtCacheSubtitle => 'Quelleneinstellungen und Cache löschen sowie Engines aktualisieren';
	@override String get resetExtCacheDialogTitle => 'Erweiterungs-Cache & Einstellungen zurücksetzen?';
	@override String get resetExtCacheDialogBody => 'Dadurch werden erweiterungsspezifische Einstellungen, Quellenpräferenzen und Metadaten zurückgesetzt.';
	@override String get extCacheResetSnack => 'Erweiterungs-Cache und Einstellungen zurückgesetzt.';
	@override String get syncTrackingSection => 'Sync & Tracking';
	@override String get resetTrackerBridges => 'Tracker-Verbindungen zurücksetzen';
	@override String resetTrackerBridgesSubtitle({required String count}) => '${count} zwischengespeicherte AniList-zu-MAL-Zuordnungen löschen';
	@override String get clearTrackerBridgesDialogTitle => 'Tracker-Verbindungen löschen?';
	@override String get trackerBridgesCleared => 'Tracker-Verbindungen gelöscht.';
	@override String get authAccountsSection => 'Authentifizierung & Konten';
	@override String get resetAuthTitle => 'Authentifizierungsdaten zurücksetzen';
	@override String get resetAuthSubtitle => 'Abmelden und alle gespeicherten Zugangsdaten löschen';
	@override String get resetAuthDialogTitle => 'Authentifizierungsdaten zurücksetzen?';
	@override String get resetAuthDialogLead => 'Dadurch wirst du von allen verknüpften Konten abgemeldet und Tokens gelöscht:';
	@override String get resetAuthDialogList => '• Tracker-Konten (AniList, MyAnimeList, Kitsu, SIMKL)\n• Discord Rich Presence-Integration\n• Commentum-Diskussionssitzung';
	@override String get localDataSafeNote => 'Deine lokalen Lesezeichen, der Verlauf und Downloads bleiben unberührt.';
	@override String get resetAuthBtn => 'Auth zurücksetzen';
	@override String get authClearedSnack => 'Alle Auth-Tokens gelöscht und Konten abgemeldet.';
	@override String get dataMgmtSection => 'Datenverwaltung & Zurücksetzen';
	@override String get clearDataSelectiveTitle => 'App-Daten löschen (Selektiv)';
	@override String get clearDataSelectiveSubtitle => 'Verlauf, Lesezeichen, Caches, Zuordnungen selektiv löschen oder alles zurücksetzen';
	@override String get selectCategoriesToPurge => 'Zu löschende Datenkategorien auswählen:';
	@override String get confirmDataWipeTitle => 'Datenlöschung bestätigen?';
	@override String confirmDataWipeBody({required String count}) => 'Dadurch werden die ${count} ausgewählten Kategorien endgültig gelöscht.';
	@override String get wipeSelectedBtn => 'Ausgewählte löschen';
	@override String wipeSelectedCountBtn({required String count}) => 'Ausgewählte löschen (${count})';
	@override String purgedCategoriesSnack({required String count}) => '${count} ausgewählte Datenkategorien gelöscht.';
	@override String get resetAppSettingsTitle => 'App-Einstellungen zurücksetzen';
	@override String get resetAppSettingsSubtitle => 'Alle Player-, UI- und Erweiterungseinstellungen wiederherstellen';
	@override String get resetAppSettingsDialogTitle => 'App-Einstellungen zurücksetzen?';
	@override String get resetAppSettingsDialogBody => 'Dadurch werden alle Player-, Theme-, Erweiterungs- und Inhaltseinstellungen zurückgesetzt.\n\nLesezeichen, Verlauf und Downloads bleiben erhalten.';
	@override String get resetSettingsBtn => 'Einstellungen zurücksetzen';
	@override String get settingsRestoredSnack => 'App-Einstellungen auf Standard zurückgesetzt.';
	@override String get catHistory => 'Wiedergabe- & Leseverlauf';
	@override String catHistorySub({required String count}) => '${count} Verlaufseinträge';
	@override String get catLibrary => 'Bibliothek & Lesezeichen';
	@override String catLibrarySub({required String count}) => '${count} gespeicherte Titel in deiner Bibliothek';
	@override String get catCache => 'Scraper- & Netzwerk-Cache';
	@override String catCacheSub({required String count}) => '${count} zwischengespeicherte API-Antworten & Links';
	@override String get catMappings => 'Medien- & Quellenzuordnungen';
	@override String catMappingsSub({required String count}) => '${count} bevorzugte Quellen & manuelle Zuordnungen';
	@override String get catBridges => 'Tracker-Verbindungen';
	@override String catBridgesSub({required String count}) => '${count} AniList-zu-MAL-ID-Verknüpfungen';
	@override String get catDownloads => 'Unvollständige Downloads & Temp-Dateien';
	@override String catDownloadsSub({required String count}) => '${count} ausstehende Download-Aufgaben & Temp-Dateien';
	@override String catAuthSub({required String count}) => '${count} gespeicherte Tokens (AniList, MAL, Kitsu, Discord)';
	@override String get catSettings => 'App-Einstellungen & Präferenzen';
	@override String get catSettingsSub => 'Alle Player-, UI- und Erweiterungseinstellungen zurücksetzen';
}

// Path: appearance
class _Translations$appearance$de extends Translations$appearance$en {
	_Translations$appearance$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get globalUiTitle => 'Globale UI-Anpassung';
	@override String get borderRoundness => 'Eckenrundung';
	@override String get borderRoundnessSubtitle => 'Eckenrundung in der gesamten App';
	@override String get fontScale => 'Schriftskalierung';
	@override String get fontScaleSubtitle => 'Textgröße global skalieren';
	@override String get widgetScale => 'Widget-Skalierung';
	@override String get widgetScaleSubtitle => 'Medienkarten & Navigationsleiste skalieren';
	@override String get primaryText => 'Primärer Text';
	@override String get secondaryText => 'Sekundärer Text';
}

// Path: picker
class _Translations$picker$de extends Translations$picker$en {
	_Translations$picker$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get displayOptions => 'Anzeigeoptionen';
	@override String get cardStylePreset => 'Kartenstil-Vorlage';
	@override String get continueWatchingPreset => 'Weiterschauen-Stilvorlage';
	@override String get continueReadingPreset => 'Weiterlesen-Stilvorlage';
	@override String get ratingsChip => 'Bewertungen';
	@override String get releaseYearChip => 'Erscheinungsjahr';
	@override String get wideModeChip => 'Breitmodus';
	@override String get portraitModeChip => 'Hochformat';
}

// Path: card
class _Translations$card$de extends Translations$card$en {
	_Translations$card$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get styleClassicDesc => 'Klassisches Poster-Layout mit Metadaten-Overlay';
	@override String get styleMinimalDesc => 'Schlichte rahmenlose Posterkarte';
	@override String get styleExpressiveDesc => 'Geräumiger Container mit markanten Badges';
	@override String get styleMaterialDesc => 'Abgerundetes Material-Kartendesign';
	@override String get styleCinematicDesc => 'Randlose kinoreife Querformatansicht';
	@override String get styleNeonDesc => 'Leuchtende, lebendige Akzentränder';
	@override String get styleCompactDesc => 'Kompaktes Layout für hohe Informationsdichte';
	@override String get styleEditorialDesc => 'Magazin-Design mit viel Weißraum';
	@override String get styleWideBannerDesc => 'Breite horizontale Banner-Karte';
}

// Path: episode
class _Translations$episode$de extends Translations$episode$en {
	_Translations$episode$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get modeTitle => 'Episoden-Ansichtsmodus';
	@override String get modePreset => 'Episoden-Ansichtsvorlage';
	@override String get modeClassicDesc => 'Detaillierte Liste mit Episodenbild und Titel';
	@override String get modeGridDesc => 'Vorschaubild-Raster mit Episodennummern';
	@override String get modeBoxDesc => 'Kompakte nummerierte Boxen — ideal für lange Anime';
	@override String get modeCompactDesc => 'Klare Textzeilen ohne Vorschaubilder für schnelles Stöbern';
	@override String get modeCoverDesc => 'Breite Querformat-Karten mit Vorschau und Details';
}

// Path: header
class _Translations$header$de extends Translations$header$en {
	_Translations$header$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get styleTitle => 'Startseiten-Header-Stil';
	@override String get stylePreset => 'Header-Layout-Vorlage';
	@override String get styleClassicDesc => 'Ausgewogener Avatar und Begrüßung';
	@override String get styleMinimalDesc => 'Kompakte einzeilige Leiste';
	@override String get styleMaterialDesc => 'Segmentiertes Pill-Layout';
	@override String get styleProminentDesc => 'Ausdrucksstarkes Hero-Layout';
	@override String get styleDockedDesc => 'Nahtloses Nebeneinander-TV-Layout';
}

// Path: presets
class _Translations$presets$de extends Translations$presets$en {
	_Translations$presets$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get galleryTitle => 'Preset-Galerie';
	@override String curatedCount({required String count}) => 'Kuratiert (${count})';
	@override String customCount({required String count}) => 'Eigene (${count})';
	@override String get builtInHeader => 'INTEGRIERTE DESIGNS';
	@override String get customHeader => 'DEINE EIGENEN DESIGNS';
	@override String loadedSnack({required String name}) => 'Preset geladen: ${name}';
	@override String get noCustomTitle => 'Noch keine eigenen Presets';
	@override String get noCustomSubtitle => 'Nutze "Aktuelles speichern" oben oder importiere ein .json-Design.';
	@override String get snapshotCurrent => 'Aktuelles speichern';
	@override String get importJson => 'JSON importieren';
	@override String get exportTheme => 'Exportieren';
	@override String get exportPresetTitle => 'Preset-JSON exportieren';
	@override String get exportCurrentTitle => 'Aktuelles Design exportieren';
	@override String exportPresetPrompt({required String name}) => 'Passe die Metadaten vor dem Export von "${name}" an:';
	@override String get exportCurrentPrompt => 'Passe die Metadaten vor dem Export deines aktuellen Designs an:';
	@override String get presetName => 'Preset-Name';
	@override String get authorCreator => 'Autor / Ersteller';
	@override String get description => 'Beschreibung';
	@override String get copyJson => 'JSON kopieren';
	@override String copiedSnack({required String name, required String author}) => 'JSON für "${name}" von ${author} in die Zwischenablage kopiert!';
	@override String get importTitle => 'Design importieren (.json)';
	@override String get pasteBelow => 'Füge unten einen ShonenX-Design-JSON-Code ein:';
	@override String get pasteClipboard => 'Einfügen';
	@override String get saveOnly => 'Nur speichern';
	@override String get installApply => 'Installieren & Anwenden';
	@override String savedNotApplied({required String name}) => '"${name}" unter Eigene Designs gespeichert (nicht angewendet).';
	@override String installedApplied({required String name}) => '"${name}" erfolgreich installiert & angewendet!';
	@override String invalidJson({required String error}) => 'Ungültiges JSON-Format: ${error}';
	@override String get snapshotTitle => 'Aktuelles Design speichern';
	@override String get saveSnapshot => 'Speichern';
	@override String savedSnapshotSnack({required String name}) => '"${name}" in deinen Presets gespeichert!';
	@override String get exportShareTooltip => 'JSON exportieren / teilen';
	@override String get deleteTooltip => 'Preset löschen';
}

// Path: subtitle
class _Translations$subtitle$de extends Translations$subtitle$en {
	_Translations$subtitle$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get advancedSettings => 'Erweiterte Einstellungen';
	@override String get customEngineOverlay => 'Benutzerdefiniertes Engine-Overlay';
	@override String get nativeActiveWarning => 'Native Untertitel aktiv. Einige Darstellungseinstellungen werden ignoriert.';
	@override String get fontFamily => 'Schriftart';
	@override String get sizeScale => 'Größenskalierung';
	@override String get fontColor => 'Schriftfarbe';
	@override String get boldText => 'Fetter Text';
	@override String get lineHeight => 'Zeilenhöhe';
	@override String get outlineColor => 'Umrissfarbe';
	@override String get outlineSize => 'Umrissgröße';
	@override String get shadowColor => 'Schattenfarbe';
	@override String get shadowBlur => 'Schattenunschärfe';
	@override String get bottomPadding => 'Unterer Abstand';
	@override String get bgPadding => 'Hintergrundabstand';
	@override String get letterSpacing => 'Zeichenabstand';
	@override String get wordSpacing => 'Wortabstand';
	@override String get hexCodeLabel => 'Hex-Code (AARRGGBB)';
	@override String get transEnable => 'Übersetzung aktivieren';
	@override String get transAuto => 'Auto-Übersetzung';
	@override String get transAutoSubtitle => 'Übersetzen, wenn bevorzugte Untertitelsprache fehlt';
	@override String get transStrategy => 'Strategie';
	@override String get transStrategyBulk => 'Stapel (Ganze Episode vorladen)';
	@override String get transStrategyOnDemand => 'Bei Bedarf (Live-Abschnitte)';
	@override String get transProviderPriority => 'Anbieter-Priorität';
	@override String get transApiKeys => 'API-Schlüssel';
	@override String transConfigured({required String detail}) => 'Konfiguriert (${detail})';
	@override String get transSetApiKey => 'API-Schlüssel festlegen';
	@override String get transSetAuthKey => 'Auth-Schlüssel festlegen';
	@override String get transSetApiKeyUrl => 'API-Schlüssel & URL festlegen';
	@override String get transCalculating => 'Berechne...';
	@override String get transFreeNoKey => 'Kostenlos (Kein Schlüssel nötig)';
	@override String get transKeyMissing => 'Schlüssel fehlt';
	@override String get transApiKeyLabel => 'API-Schlüssel';
	@override String get transModelLabel => 'Modell';
	@override String get transAuthKeyLabel => 'Auth-Schlüssel';
	@override String get transUseDeepLPro => 'DeepL Pro API verwenden';
	@override String get transBaseUrlLabel => 'Basis-URL';
	@override String get transDeleteAllConfirm => 'Alle gespeicherten Offline-Übersetzungen löschen?';
}

// Path: theme
class _Translations$theme$de extends Translations$theme$en {
	_Translations$theme$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get effectsSurfaceStyling => 'Oberflächen-Styling';
	@override String get effectsBlendLevel => 'Mischstufe';
	@override String get effectsBlendLevelSubtitle => 'Intensität der Farbmischung';
	@override String get effectsGradientSurfaces => 'Farbverlauf-Oberflächen';
	@override String get effectsDisabledWithPureBlack => 'Mit reinem Schwarz deaktiviert';
	@override String get effectsGradientSurfacesSubtitle => 'Dezente Farbverläufe statt flacher Füllungen';
	@override String get effectsGradientShape => 'Verlaufsform';
	@override String get effectsGradientAngle => 'Verlaufswinkel';
	@override String get effectsGradientPalette => 'Verlaufspalette';
	@override String get effectsGradientIntensity => 'Verlaufsintensität';
	@override String get effectsGradientIntensitySubtitle => 'Farbintensität über dem Hintergrund';
	@override String get effectsTextureSection => 'Textur';
	@override String get effectsNoiseOverlay => 'Rausch-Overlay';
	@override String get effectsNoiseOverlaySubtitle => 'Dezente gekörnte Textur überlagern';
	@override String get effectsNoiseIntensity => 'Rauschintensität';
	@override String get effectsNoiseIntensitySubtitle => 'Stärke der Körnung';
	@override String get wallpaperCustomTitle => 'Benutzerdefiniertes Hintergrundbild';
	@override String get wallpaperChangeSubtitle => 'Benutzerdefiniertes Hintergrundbild ändern';
	@override String get wallpaperSelectSubtitle => 'Benutzerdefiniertes Hintergrundbild auswählen';
	@override String get wallpaperCustomizeTitle => 'Hintergrundbild anpassen';
	@override String get wallpaperCustomizeSubtitle => 'Unschärfe, Deckkraft, Sättigung und Helligkeit anpassen';
	@override String get wallpaperUseColors => 'Hintergrundfarben verwenden';
	@override String get wallpaperUseColorsSubtitle => 'Designfarben aus dem Hintergrundbild generieren';
	@override String get wallpaperRemoveTitle => 'Hintergrundbild entfernen';
	@override String get wallpaperRemoveSubtitle => 'Benutzerdefiniertes Hintergrundbild löschen';
	@override String get wallpaperApplyBtn => 'Hintergrundbild anwenden';
	@override String countThemes({required String count}) => '${count} Designs';
	@override String countPalettes({required String count}) => '${count} Paletten';
}

// Path: onboarding
class _Translations$onboarding$de extends Translations$onboarding$en {
	_Translations$onboarding$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get skipSetup => 'Einrichtung überspringen';
	@override String get welcomeToShonenX => 'Willkommen bei ShonenX';
	@override String get whatAreYouExploring => 'WAS MÖCHTEST DU ENTDECKEN?';
	@override String get community => 'COMMUNITY';
	@override String get accentPalette => 'AKZENTFARBEN';
	@override String get pureBlackAmoled => 'Reines Schwarz (AMOLED)';
	@override String get browseThemePresets => 'Themenvorlagen durchsuchen';
	@override String get navigationShell => 'Navigation und Oberfläche';
	@override String get layout => 'LAYOUT';
	@override String get style => 'STIL';
	@override String get largeScreenTv => 'GROSSE BILDSCHIRME UND TV';
	@override String get experimentalTvUi => 'Experimentelle TV-Oberfläche';
	@override String get optimizedForTvDesktopLargeDisplays => 'Optimiert für TV, Desktop und große Bildschirme';
	@override String get cardPresentationStyle => 'Kartenansicht';
	@override String get browse => 'Durchsuchen';
	@override String get homeFeed => 'STARTSEITEN-FEED';
	@override String get libraryRows => 'BIBLIOTHEKSREIHEN';
	@override String get homeDiscovery => 'Startseite und Entdecken';
	@override String get discoveryEngine => 'ENTDECKUNGSQUELLE';
	@override String get trackerFeeds => 'Tracker-Feeds';
	@override String get sourceMode => 'Quellenmodus';
	@override String get syncSources => 'Synchronisierung und Quellen';
	@override String get extensionsRuntime => 'ERWEITERUNGEN UND LAUFZEIT';
	@override String get integrationsAlerts => 'Integrationen und Benachrichtigungen';
	@override String get connectedForGatewaySync => 'Für Gateway-Synchronisierung verbunden';
	@override String get autoDetectsRunningDiscordApp => 'Erkennt laufende Discord-App automatisch';
	@override String get tokenSignInIsOptionalOnDesktop => 'Token-Anmeldung ist auf dem Desktop optional.';
	@override String get tokenSignIn => 'Token-Anmeldung';
	@override String get signInWithDiscordToken => 'Mit Discord-Token anmelden';
	@override String get presencePrivacy => 'PRÄSENZ-DATENSCHUTZ';
	@override String get releaseDownloadAlerts => 'VERÖFFENTLICHUNGS- UND DOWNLOAD-HINWEISE';
	@override String get allowNotifications => 'Benachrichtigungen erlauben';
	@override String get exactAlarms => 'Exakte Alarme';
	@override String get youReAllSet => 'Jetzt bist du startklar';
	@override String get themeMode => 'DESIGN-MODUS';
	@override String get presets => 'VOREINSTELLUNGEN';
	@override String get trackers => 'TRACKER';
	@override String get discordRichPresence => 'DISCORD RICH PRESENCE';
	@override String get discoverStreamReadTrackAnime => 'Entdecke, streame, lies und verfolge Anime, Manga, Romane, Filme und Serien.';
	@override String get fineTuneThemeModeAccent => 'Passe Themenmodus, Akzentfarben und ausgewählte Vorlagen an deine Einrichtung an.';
	@override String get deepPitchBlackBackgroundsOled => 'Tiefschwarze Hintergründe für OLED-Displays';
	@override String get pickPresetCustomizeHowNavigation => 'Wähle eine Vorlage oder passe Navigationsleisten und -schienen in der App an.';
	@override String get discoveryRowsLoadDynamicallyActive => 'Entdeckungsreihen werden dynamisch aus deinen aktiven Erweiterungen geladen.';
	@override String get chooseMetadataEngineToggleWhich => 'Wähle deine Metadatenquelle und die Bereiche auf der Startseite.';
	@override String get connectTrackingAccountsSetUp => 'Verbinde deine Tracker-Konten und richte Erweiterungslaufzeiten fürs Streamen und Lesen ein.';
	@override String get getNotifiedExactMinuteNew => 'Erhalte Benachrichtigungen zur Ausstrahlung neuer Folgen und verfolge Hintergrund-Downloads.';
	@override String get shonenxNeedsNotificationAccessKeep => 'ShonenX benötigt Benachrichtigungszugriff, um dich auf dem Laufenden zu halten.';
	@override String get allowShonenxSchedulePreciseNotifications => 'Erlaube ShonenX, genaue Benachrichtigungen für Veröffentlichungen zu planen.';
	@override String get everythingConfiguredAlwaysFineTune => 'Alles ist eingerichtet. Du kannst diese Einstellungen später jederzeit anpassen.';
}

// Path: calendar
class _Translations$calendar$de extends Translations$calendar$en {
	_Translations$calendar$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get filters => 'FILTER';
	@override String get next => 'WEITER';
	@override String get today2 => 'HEUTE';
	@override String get airing => 'LÄUFT';
	@override String get nextWeek => 'Nächste Woche';
	@override String get previousWeek => 'Vorherige Woche';
	@override String get noReleasesScheduled => 'Keine geplanten Releases';
	@override String get calendarSource => 'Kalenderquelle';
	@override String get airingCalendar => 'Sende-Kalender';
	@override String get thisWeek2 => 'Diese Woche';
	@override String get hideAired => 'Gesendetes ausblenden';
	@override String get failedToLoadSchedule => 'Kalender konnte nicht geladen werden';
	@override String get noCompatibleMediaTypes => 'Keine kompatiblen Medientypen';
	@override String get searchAnimeRelease => 'Anime-Release suchen...';
	@override String get nothingMatchesCurrentFiltersDay => 'Für diesen Tag gibt es nichts, das deinen aktuellen Filtern entspricht. Wähle einen anderen Tag oder passe die Filter an.';
	@override String get chooseAnotherCalendarProviderEnable => 'Wähle einen anderen Kalenderanbieter oder aktiviere einen unterstützten Medientyp.';
	@override String get countdownNow => 'Jetzt';
	@override String get countdownAired => 'Zuvor gesendet';
	@override String countdownInDays({required Object d}) => 'in ${d} T';
	@override String countdownInHoursMinutes({required Object h, required Object m}) => 'in ${h} h ${m} min';
	@override String countdownInMinutes({required Object m}) => 'in ${m} min';
	@override String countdownMinutesAgo({required Object m}) => 'vor ${m} min';
	@override String countdownHoursAgo({required Object h}) => 'vor ${h} h';
}

// Path: comments
class _Translations$comments$de extends Translations$comments$en {
	_Translations$comments$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get loadMore => 'Mehr laden';
	@override String get signIn => 'Anmelden';
}

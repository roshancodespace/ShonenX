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
class TranslationsFr extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsFr({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.fr,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver);

	/// Metadata for the translations of <fr>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	late final TranslationsFr _root = this; // ignore: unused_field

	@override 
	TranslationsFr $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsFr(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$nav$fr nav = _Translations$nav$fr._(_root);
	@override late final _Translations$common$fr common = _Translations$common$fr._(_root);
	@override late final _Translations$home$fr home = _Translations$home$fr._(_root);
	@override late final _Translations$discovery$fr discovery = _Translations$discovery$fr._(_root);
	@override late final _Translations$details$fr details = _Translations$details$fr._(_root);
	@override late final _Translations$player$fr player = _Translations$player$fr._(_root);
	@override late final _Translations$reader$fr reader = _Translations$reader$fr._(_root);
	@override late final _Translations$library$fr library = _Translations$library$fr._(_root);
	@override late final _Translations$tracking$fr tracking = _Translations$tracking$fr._(_root);
	@override late final _Translations$downloads$fr downloads = _Translations$downloads$fr._(_root);
	@override late final _Translations$settings$fr settings = _Translations$settings$fr._(_root);
	@override late final _Translations$tv$fr tv = _Translations$tv$fr._(_root);
	@override late final _Translations$episodes$fr episodes = _Translations$episodes$fr._(_root);
	@override late final _Translations$chapters$fr chapters = _Translations$chapters$fr._(_root);
	@override late final _Translations$results$fr results = _Translations$results$fr._(_root);
	@override late final _Translations$notifications$fr notifications = _Translations$notifications$fr._(_root);
	@override late final _Translations$items$fr items = _Translations$items$fr._(_root);
	@override late final _Translations$history$fr history = _Translations$history$fr._(_root);
	@override late final _Translations$ui$fr ui = _Translations$ui$fr._(_root);
	@override late final _Translations$about$fr about = _Translations$about$fr._(_root);
	@override late final _Translations$addons$fr addons = _Translations$addons$fr._(_root);
	@override late final _Translations$cache$fr cache = _Translations$cache$fr._(_root);
	@override late final _Translations$content$fr content = _Translations$content$fr._(_root);
	@override late final _Translations$permissions$fr permissions = _Translations$permissions$fr._(_root);
	@override late final _Translations$source$fr source = _Translations$source$fr._(_root);
	@override late final _Translations$updates$fr updates = _Translations$updates$fr._(_root);
	@override late final _Translations$backup$fr backup = _Translations$backup$fr._(_root);
	@override late final _Translations$download$fr download = _Translations$download$fr._(_root);
	@override late final _Translations$security$fr security = _Translations$security$fr._(_root);
	@override late final _Translations$discord$fr discord = _Translations$discord$fr._(_root);
	@override late final _Translations$extensions$fr extensions = _Translations$extensions$fr._(_root);
	@override late final _Translations$troubleshoot$fr troubleshoot = _Translations$troubleshoot$fr._(_root);
	@override late final _Translations$appearance$fr appearance = _Translations$appearance$fr._(_root);
	@override late final _Translations$picker$fr picker = _Translations$picker$fr._(_root);
	@override late final _Translations$card$fr card = _Translations$card$fr._(_root);
	@override late final _Translations$episode$fr episode = _Translations$episode$fr._(_root);
	@override late final _Translations$header$fr header = _Translations$header$fr._(_root);
	@override late final _Translations$presets$fr presets = _Translations$presets$fr._(_root);
	@override late final _Translations$subtitle$fr subtitle = _Translations$subtitle$fr._(_root);
	@override late final _Translations$theme$fr theme = _Translations$theme$fr._(_root);
	@override late final _Translations$onboarding$fr onboarding = _Translations$onboarding$fr._(_root);
	@override late final _Translations$calendar$fr calendar = _Translations$calendar$fr._(_root);
	@override late final _Translations$comments$fr comments = _Translations$comments$fr._(_root);
}

// Path: nav
class _Translations$nav$fr extends Translations$nav$en {
	_Translations$nav$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get home => 'Accueil';
	@override String get search => 'Recherche';
	@override String get library => 'Bibliothèque';
	@override String get downloads => 'Téléchargements';
	@override String get settings => 'Paramètres';
	@override String get discover => 'Découvrir';
	@override String get barStylePreset => 'Préréglage de barre de navigation';
	@override String get barClassicDesc => 'Conteneur flottant avec flou d\'arrière-plan moderne';
	@override String get barMinimalDesc => 'Style dock en verre flottant et transparent';
	@override String get barFrostedDesc => 'Disposition glassmorphisme givré super-translucide';
	@override String get barMaterialDesc => 'Capsules arrondies Material You avec indicateurs';
	@override String get barDockedDesc => 'Disposition solide bord à bord fixée en bas';
}

// Path: common
class _Translations$common$fr extends Translations$common$en {
	_Translations$common$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get cancel => 'Annuler';
	@override String get save => 'Enregistrer';
	@override String get confirm => 'Confirmer';
	@override String get delete => 'Supprimer';
	@override String get retry => 'Réessayer';
	@override String get close => 'Fermer';
	@override String get done => 'Terminé';
	@override String get error => 'Erreur';
	@override String get loading => 'Chargement...';
	@override String get none => 'Aucun';
	@override String get unknown => 'Inconnu';
	@override String get search => 'Rechercher';
	@override String get filter => 'Filtrer';
	@override String get clear => 'Effacer';
	@override String get back => 'Retour';
	@override String get apply => 'Appliquer';
	@override String get reset => 'Réinitialiser';
	@override String get edit => 'Modifier';
	@override String get share => 'Partager';
	@override String get copy => 'Copier';
	@override String get copied => 'Copié dans le presse-papiers';
	@override String get refresh => 'Actualiser';
	@override String get success => 'Succès';
	@override String get warning => 'Avertissement';
	@override String get failed => 'Échec';
	@override String get remove => 'Retirer';
	@override String get all => 'Tout';
	@override String get install => 'Installer';
	@override String get uninstall => 'Désinstaller';
	@override String get update => 'Mettre à jour';
	@override String get installed => 'Installé';
	@override String get enabled => 'Activé';
	@override String get disabled => 'Désactivé';
	@override String get defaultValue => 'Par défaut';
	@override String get selectAll => 'Tout sélectionner';
	@override String get clearAll => 'Tout effacer';
	@override String get resetFilters => 'Réinitialiser les filtres';
	@override String get viewAll => 'Tout afficher';
	@override String get moreActions => 'Plus d’actions';
	@override String get reload => 'Recharger';
	@override String get openInBrowser => 'Ouvrir dans le navigateur';
	@override String get forward => 'Avancer';
	@override String get importFile => 'Importer un fichier';
	@override String get importAction => 'Importer';
	@override String get exportAction => 'Exporter';
	@override String get dismiss => 'Ignorer';
	@override String get signIn => 'Se connecter';
	@override String get next => 'Suivant';
	@override String get previous => 'Précédent';
	@override String get continueAction => 'Continuer';
	@override String get skip => 'Passer';
	@override String get noResults => 'Aucun résultat trouvé';
	@override String get add => 'Ajouter';
	@override String get more => 'Plus';
	@override String get options => 'Options';
	@override String get moreOptions => 'Plus d’options';
	@override String get manage => 'Gérer';
	@override String get switchAction => 'Changer';
	@override String get loadMore => 'Charger plus';
	@override String get resume => 'Reprendre';
	@override String get setup => 'Configuration';
	@override String get deleteAll => 'Tout supprimer';
	@override String get copyUrl => 'Copier l’URL';
	@override String get recheck => 'Vérifier à nouveau';
	@override String get clearAllLower => 'Tout effacer';
	@override String get resetAll => 'Tout réinitialiser';
	@override String get download => 'Télécharger';
	@override String get audio => 'Audio';
	@override String get details => 'Détails';
	@override String get comments => 'Commentaires';
	@override String get screenshot => 'Capture d’écran';
	@override String get logOut => 'Se déconnecter';
	@override String get privacyPolicy => 'Politique de confidentialité';
	@override String get acceptContinue => 'Accepter et continuer';
	@override String get notNow => 'Pas maintenant';
	@override String get whyWeNeedThis => 'Pourquoi en avons-nous besoin';
}

// Path: home
class _Translations$home$fr extends Translations$home$en {
	_Translations$home$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get continueWatching => 'Reprendre la lecture';
	@override String get continueReading => 'Reprendre la lecture';
	@override String get trendingAnime => 'Animes tendance';
	@override String get trendingManga => 'Mangas tendance';
	@override String get topRatedAnime => 'Animes les mieux notés';
	@override String get topRatedManga => 'Mangas les mieux notés';
	@override String get popularAnime => 'Animes populaires';
	@override String get popularManga => 'Mangas populaires';
	@override String get airingToday => 'Diffusés aujourd\'\'hui';
	@override String get recentlyUpdated => 'Récemment mis à jour';
	@override String get recentEpisodes => 'Épisodes récents';
	@override String get recentChapters => 'Chapitres récents';
	@override String get viewAll => 'Tout voir';
	@override String get goodMorning => 'Bonjour';
	@override String get goodAfternoon => 'Bon après-midi';
	@override String get goodEvening => 'Bonsoir';
	@override String get noActiveSections => 'Aucune section ou source active';
	@override String get settingsTitle => 'Sections d’accueil';
	@override String get sourceModeActive => 'Mode découverte par source actif';
	@override String get sourceModeBannerDesc => 'Les extensions ne prennent en charge qu\'un seul flux Tendances. Passez en mode Tracker pour débloquer les catégories personnalisées.';
	@override String continueProgressSubtitle({required String mediaType}) => '${mediaType} • Reprendre la progression';
	@override String get autoSource => 'Source automatique';
	@override String get addSection => 'Ajouter une section';
	@override String get editSection => 'Modifier la section';
	@override String get sectionOptions => 'Options de section';
	@override String get sectionType => 'Type de section';
	@override String get discoveryFeed => 'Flux de découverte';
	@override String get continueProgress => 'Reprendre la progression';
	@override String get libraryList => 'Liste de bibliothèque';
	@override String get allAdded => ' (Tout ajouté)';
	@override String get alreadyAdded => ' (Déjà ajouté)';
	@override String get mediaType => 'Type de média';
	@override String get category => 'Catégorie';
	@override String get categoriesLockedHelper => 'Les catégories sont verrouillées sur Tendances en mode source.';
	@override String get listToDisplay => 'Liste à afficher';
	@override String get dataSource => 'Source de données';
	@override String get autoDefault => 'Auto (Par défaut)';
	@override String get sectionTitle => 'Titre de la section';
	@override String myStatusPrefix({required String status}) => 'Mon ${status}';
}

// Path: discovery
class _Translations$discovery$fr extends Translations$discovery$en {
	_Translations$discovery$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get searchHint => 'Rechercher des animes, mangas, personnages...';
	@override String get noResults => 'Aucun résultat trouvé';
	@override String get genres => 'Genres';
	@override String get seasons => 'Saisons';
	@override String get year => 'Année';
	@override String get format => 'Format';
	@override String get status => 'Statut';
	@override String get noSupportedMediaTypes => 'Aucun type de média pris en charge';
	@override String get enableCompatibleMedia => 'Activez un type de média compatible ou changez de fournisseur de découverte.';
	@override String get failedLoadSearch => 'Impossible de charger les résultats de recherche';
	@override String get changeMediaType => 'Changer le type de média';
	@override String get chooseMediaType => 'Choisir le type de média';
	@override String get failedLoadResults => 'Impossible de charger les résultats';
	@override String get tryDifferentSearch => 'Essayez un autre terme de recherche ou effacez les filtres actifs.';
	@override String get applyFilters => 'Appliquer les filtres';
	@override String get switchSource => 'CHANGER DE SOURCE';
	@override String get categories => 'CATÉGORIES';
}

// Path: details
class _Translations$details$fr extends Translations$details$en {
	_Translations$details$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get episodes => 'Épisodes';
	@override String get chapters => 'Chapitres';
	@override String get synopsis => 'Synopsis';
	@override String get genres => 'Genres';
	@override String get status => 'Statut';
	@override String get airingDate => 'Date de diffusion';
	@override String get score => 'Note';
	@override String get rank => 'Rang';
	@override String get studios => 'Studios';
	@override String get author => 'Auteur';
	@override String get watchNow => 'Regarder';
	@override String get readNow => 'Lire';
	@override String get addToLibrary => 'Ajouter à la bibliothèque';
	@override String get inLibrary => 'Dans la bibliothèque';
	@override String get shareMedia => 'Partager';
	@override String get characters => 'Personnages';
	@override String get staff => 'Équipe';
	@override String get trailers => 'Bandes-annonces';
	@override String get relations => 'Titres associés';
	@override String get recommendations => 'Recommandations';
	@override String get noEpisodesFound => 'Aucun épisode trouvé pour cette source';
	@override String get noChaptersFound => 'Aucun chapitre trouvé pour cette source';
	@override String get about => 'À propos';
	@override String get discussion => 'Discussion';
	@override String get information => 'Informations';
	@override String get studio => 'Studio';
	@override String get duration => 'Durée';
	@override String minutes({required int count}) => '${count} min';
	@override String get volumes => 'Volumes';
	@override String get favorites => 'Favoris';
	@override String get popularity => 'Popularité';
	@override String get alternativeTitles => 'Titres alternatifs';
	@override String get tags => 'Tags';
	@override String get externalLinks => 'Liens externes';
	@override String get addTracker => 'Ajouter un suivi';
	@override String get manageTrackers => 'Gérer les suivis';
	@override String get syncError => 'Erreur de synchronisation';
	@override String get manualMatch => 'Correspondance manuelle';
	@override String get retrySearch => 'Réessayer la recherche';
	@override String get english => 'Anglais';
	@override String get romaji => 'Romaji';
	@override String get native => 'Langue originale';
	@override String get synonyms => 'Synonymes';
	@override String get notReleased => 'Pas encore sorti';
}

// Path: player
class _Translations$player$fr extends Translations$player$en {
	_Translations$player$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get quality => 'Qualité';
	@override String get server => 'Serveur';
	@override String get speed => 'Vitesse';
	@override String get audioTrack => 'Piste audio';
	@override String get subtitleTrack => 'Sous-titres';
	@override String get autoPlay => 'Lecture automatique';
	@override String get autoSkipIntro => 'Passer l\'\'intro automatiquement';
	@override String get autoSkipOutro => 'Passer l\'\'outro automatiquement';
	@override String get nextEpisode => 'Épisode suivant';
	@override String get previousEpisode => 'Épisode précédent';
	@override String get lockControls => 'Verrouiller l\'\'écran';
	@override String get unlockControls => 'Déverrouiller l\'\'écran';
	@override String get aspectRatio => 'Format d\'\'image';
	@override String get fitToScreen => 'Ajuster à l\'\'écran';
	@override String get playbackError => 'Erreur de lecture';
	@override String get sourceUnavailable => 'Source indisponible, veuillez essayer un autre serveur';
	@override String get buffering => 'Mise en mémoire tampon...';
	@override String get subtitleTranslation => 'Traduction des sous-titres';
	@override String get subtitleTargetLanguage => 'Langue cible';
	@override String get videoEngineSection => 'Moteur vidéo et préférences';
	@override String get mediaKitTitle => 'Media Kit (MPV)';
	@override String get mediaKitSubtitle => 'Moteur de lecture autonome avec support avancé des sous-titres et shaders';
	@override String get betterPlayerTitle => 'Better Player (ExoPlayer)';
	@override String get betterPlayerSubtitle => 'Moteur de rendu vidéo natif officiel d\'Android';
	@override String get playbackDefaultsSection => 'Paramètres de lecture par défaut';
	@override String get defaultServerType => 'Type de serveur par défaut (Sub / Dub)';
	@override String get serverAny => 'Tous';
	@override String get defaultVideoQuality => 'Qualité vidéo par défaut';
	@override String get customOption => 'Personnalisé...';
	@override String get customVideoQualityTitle => 'Qualité vidéo personnalisée';
	@override String get customVideoQualityHint => 'ex. 4K, 2160p, 1440p, 1080p';
	@override String get defaultAudioLang => 'Langue audio par défaut';
	@override String get customAudioLangTitle => 'Langue audio personnalisée';
	@override String get customAudioLangHint => 'ex. jpn, eng, spa, de';
	@override String get defaultSubtitleLang => 'Langue des sous-titres par défaut';
	@override String get customSubtitleLangTitle => 'Langue de sous-titres personnalisée';
	@override String get customSubtitleLangHint => 'ex. eng, spa, ger, ja';
	@override String get autoNextQuickSkipSection => 'Suivant auto et saut rapide';
	@override String get autoSwitchNextEpisode => 'Passer automatiquement à l\'épisode suivant';
	@override String get autoSwitchNextEpisodeSubtitle => 'Charger automatiquement l\'épisode suivant à la fin du compte à rebours ou de la vidéo';
	@override String get nextEpisodePromptThreshold => 'Seuil d\'invite d\'épisode suivant';
	@override String secondsBeforeEnd({required String seconds}) => '${seconds}s avant la fin';
	@override String get showQuickSkip => 'Afficher le bouton de saut rapide';
	@override String get showQuickSkipSubtitle => 'Afficher le bouton d\'avance rapide (+Xs) pendant la lecture';
	@override String get quickSkipDuration => 'Durée du saut rapide';
	@override String get subtitlesGesturesSection => 'Sous-titres et gestes';
	@override String get subtitlePreferences => 'Préférences de sous-titres';
	@override String get subtitlePreferencesSubtitle => 'Personnaliser l\'apparence des sous-titres et le moteur';
	@override String get subtitleTranslationSubtitle => 'Configurer les fournisseurs IA, clés API et traduction auto';
	@override String get gestureArea => 'Zone de gestes';
	@override String get gestureAreaSubtitle => 'Personnaliser les zones actives pour le volume et la luminosité';
	@override String get enableGestures => 'Activer les gestes';
	@override String get enableGesturesSubtitle => 'Autoriser le balayage pour naviguer, régler le volume et la luminosité';
	@override String get swapVolumeBrightness => 'Inverser volume et luminosité';
	@override String get swapVolumeBrightnessSubtitle => 'Placer le volume à gauche et la luminosité à droite';
	@override String get pipTitle => 'Image dans l’image';
	@override String get pipBehavior => 'Comportement de l’image dans l’image';
	@override String get pauseOnInactive => 'Mettre en pause à l’ouverture du panneau de notifications ou de contrôle';
	@override String get pauseOnInactiveSubtitle => 'Met en pause automatiquement la lecture à l’ouverture du panneau de notifications ou de contrôle';
	@override String get playback => 'Lecture';
	@override String get selectQuality => 'Sélectionner la qualité';
	@override String get playbackSpeed => 'Vitesse de lecture';
	@override String get videoQuality => 'Qualité vidéo';
	@override String get playerSettings => 'Paramètres du lecteur';
	@override String get keyboardShortcuts => 'Raccourcis clavier';
	@override String get noServers => 'Aucun serveur disponible';
}

// Path: reader
class _Translations$reader$fr extends Translations$reader$en {
	_Translations$reader$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get mode => 'Mode de lecture';
	@override String get modeWebtoon => 'Webtoon (vertical continu)';
	@override String get modePaged => 'Par page';
	@override String get modeContinuous => 'Horizontal continu';
	@override String get readingDirection => 'Sens de lecture';
	@override String get leftToRight => 'De gauche à droite';
	@override String get rightToLeft => 'De droite à gauche (manga)';
	@override String get vertical => 'Vertical';
	@override String get backgroundColor => 'Couleur d\'\'arrière-plan';
	@override String get fitWidth => 'Ajuster à la largeur';
	@override String get fitHeight => 'Ajuster à la hauteur';
	@override String get zoom => 'Zoom';
	@override String pageNumber({required int current, required int total}) => 'Page ${current} sur ${total}';
	@override String get previousChapter => 'Chapitre précédent';
	@override String get nextChapter => 'Chapitre suivant';
	@override String get previousPage => 'Page précédente';
	@override String get nextPage => 'Page suivante';
	@override String get chaptersList => 'Liste des chapitres';
	@override String get settings => 'Paramètres du lecteur';
	@override String get bgBlack => 'Noir';
	@override String get bgDarkGrey => 'Gris foncé';
	@override String get bgWhite => 'Blanc';
	@override String get pageTransition => 'Transition de page';
	@override String get controlsBehavior => 'Contrôles et comportement';
	@override String get miniStatusPill => 'Mini barre d\'état';
	@override String get miniStatusPillSubtitle => 'Afficher le numéro de page et la progression lorsque les contrôles sont masqués';
	@override String get tapToTurnPages => 'Appuyer pour tourner les pages';
	@override String get tapToTurnPagesSubtitle => 'Touchez les bords pour tourner les pages, le centre pour les contrôles';
	@override String get keepScreenAwake => 'Garder l\'écran allumé';
	@override String get keepScreenAwakeSubtitle => 'Empêcher l\'écran de se mettre en veille pendant la lecture';
	@override String get failedLoadChapters => 'Impossible de charger les chapitres';
	@override String get failedLoadPages => 'Impossible de charger les pages';
	@override String get emptyChapter => 'Chapitre vide';
	@override String get noReadableText => 'Aucun texte lisible trouvé.';
	@override String get autoScroll => 'Défilement automatique';
	@override String get stopAutoScroll => 'Arrêter le défilement automatique';
}

// Path: library
class _Translations$library$fr extends Translations$library$en {
	_Translations$library$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get animeTab => 'Animes';
	@override String get mangaTab => 'Mangas';
	@override String get empty => 'Votre bibliothèque est vide';
	@override String get emptyDescription => 'Suivez vos animes et mangas préférés ici';
	@override String get fromLibrary => 'De la bibliothèque';
	@override String get cloud => 'Bibliothèque cloud';
	@override String get local => 'Bibliothèque locale';
	@override String get emptyList => 'Liste vide';
	@override String get failedLoad => 'Impossible de charger la bibliothèque';
}

// Path: tracking
class _Translations$tracking$fr extends Translations$tracking$en {
	_Translations$tracking$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Suivi et comptes';
	@override String connectedAs({required String username}) => 'Connecté en tant que ${username}';
	@override String get notConnected => 'Non connecté';
	@override String get connectAnilist => 'Connecter AniList';
	@override String get connectMal => 'Connecter MyAnimeList';
	@override String get statusWatching => 'En cours';
	@override String get statusReading => 'En cours de lecture';
	@override String get statusCompleted => 'Terminé';
	@override String get statusPlanToWatch => 'À regarder';
	@override String get statusPlanToRead => 'À lire';
	@override String get statusOnHold => 'En pause';
	@override String get statusDropped => 'Abandonné';
	@override String get updateProgress => 'Mettre à jour la progression';
	@override String get score => 'Note';
	@override String get syncTitle => 'Suivi et synchronisation';
	@override String credentialsTitle({required String tracker}) => 'Identifiants ${tracker}';
	@override String get credentialsBody => 'Fournissez votre propre Client ID et Secret API. Cela remplace les identifiants par défaut.\nLaissez vide ou cliquez sur Réinitialiser pour utiliser ceux par défaut.';
	@override String activeRedirectUri({required String mode}) => 'URI de redirection active (mode ${mode}) :';
	@override String get clientId => 'ID client';
	@override String get clientSecret => 'Secret client';
	@override String get leaveEmptyDefault => 'Laisser vide par défaut';
	@override String credentialsResetSnack({required String tracker}) => 'Identifiants ${tracker} réinitialisés';
	@override String get oAuthMethod => 'Méthode d\'authentification OAuth';
	@override String get authAuto => 'Auto';
	@override String get authBrowser => 'Navigateur';
	@override String get authWebview => 'WebView';
	@override String get syncThreshold => 'Seuil de synchronisation';
	@override String syncThresholdSubtitle({required String percent}) => 'Marquer l\'épisode comme vu après ${percent}% de lecture';
	@override String get automationSection => 'Automatisation';
	@override String get autoLink => 'Lier automatiquement les trackers';
	@override String get autoLinkSubtitle => 'Créer automatiquement des associations avec les trackers actifs lors de correspondances';
	@override String get autoLinkSheetHeading => 'Connecter automatiquement les entrées de tracker';
	@override String get autoLinkSheetBody => 'Normalement, vous devez lier manuellement vos titres. Avec la liaison auto, ShonenX crée automatiquement les correspondances.';
	@override String get autoLinkSheetHighlight => 'Si un titre est déjà dans votre bibliothèque cloud, son statut et sa progression s\'affichent et se synchronisent automatiquement.';
	@override String get bestResultsPrefix => 'Meilleurs résultats : ';
	@override String get bestResultsBody => 'Utilisez le même service pour la source de découverte et le tracker principal (ex. AniList + AniList).';
	@override String get autoLinkFooter => 'Si désactivé, aucune association automatique ne sera créée et les médias non liés ne se synchroniseront pas.';
	@override String get trackersSection => 'Trackers';
	@override String get guest => 'Invité';
	@override String get primaryBadge => ' (Principal)';
	@override String get loggingIn => 'Connexion...';
	@override String loggedInAs({required String username}) => 'Connecté en tant que ${username}';
	@override String get missingApiCreds => 'Identifiants API manquants';
	@override String get notLoggedIn => 'Non connecté';
	@override String get customApiCredsTooltip => 'Identifiants API personnalisés';
	@override String get addCredentials => 'Ajouter des identifiants';
	@override String get login => 'Connexion';
	@override String get manageTrackers => 'Gérer les suivis';
	@override String get refreshProfile => 'Actualiser le profil';
	@override String get saveChanges => 'Enregistrer les modifications';
	@override String get about => 'À PROPOS';
}

// Path: downloads
class _Translations$downloads$fr extends Translations$downloads$en {
	_Translations$downloads$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Téléchargements';
	@override String get active => 'En cours';
	@override String get completed => 'Terminés';
	@override String get pauseAll => 'Tout mettre en pause';
	@override String get resumeAll => 'Tout reprendre';
	@override String get cancelAll => 'Tout annuler';
	@override String get noDownloads => 'Aucun téléchargement pour le moment';
	@override String get deleteConfirm => 'Êtes-vous sûr de vouloir supprimer ce téléchargement ?';
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count,
		zero: 'Aucun téléchargement',
		one: '1 téléchargement',
		other: '${count} téléchargements',
	);
	@override String get queue => 'File d\'\'attente';
	@override String get offlineFiles => 'Fichiers hors ligne';
	@override String get queueEmpty => 'La file d\'\'attente est vide';
	@override String get queueEmptySubtitle => 'Les téléchargements actifs apparaîtront ici';
	@override String get clearCompleted => 'Effacer les téléchargements terminés';
	@override String get failedLoadQueue => 'Impossible de charger la file de téléchargements';
	@override String get noFiles => 'Aucun fichier téléchargé';
	@override String get noMatchingFiles => 'Aucun téléchargement correspondant';
	@override String get deleteFolder => 'Supprimer le dossier';
	@override String get emptyFolder => 'Le dossier est vide';
	@override String get batchDownload => 'Téléchargement par lot';
	@override String get downloadChapter => 'Télécharger le chapitre';
	@override String get downloadStarted => 'Téléchargement démarré';
	@override String get deleteDownload => 'Supprimer le téléchargement';
	@override String get downloadedFilesSubtitle => 'Les épisodes et chapitres téléchargés apparaîtront ici.';
	@override String get couldNotLoadFiles => 'Impossible de charger les fichiers téléchargés';
}

// Path: settings
class _Translations$settings$fr extends Translations$settings$en {
	_Translations$settings$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Paramètres';
	@override String get general => 'Général';
	@override String get appearance => 'Apparence';
	@override String get appearanceSubtitle => 'Thème, noir absolu AMOLED, couleurs d\'\'accent';
	@override String get player => 'Lecteur vidéo';
	@override String get playerSubtitle => 'Gestes, qualité par défaut, passages automatiques';
	@override String get reader => 'Lecteur manga';
	@override String get readerSubtitle => 'Mode de lecture, arrière-plan, échelle';
	@override String get extensions => 'Extensions';
	@override String get extensionsSubtitle => 'Moteurs d\'\'exécution et sources natives';
	@override String get addons => 'Modules complémentaires';
	@override String get addonsSubtitle => 'Moteurs torrent et serveurs de streaming';
	@override String get downloads => 'Téléchargements';
	@override String get downloadsSubtitle => 'Dossier de téléchargement, nommage des fichiers';
	@override String get content => 'Contenu';
	@override String get contentSubtitle => 'Filtres de contenu, contenus pour adultes 18+';
	@override String get security => 'Sécurité et confidentialité';
	@override String get securitySubtitle => 'Verrouillage PIN, biométrie, protection';
	@override String get tracking => 'Synchronisation et comptes';
	@override String get trackingSubtitle => 'Connexions AniList et MyAnimeList';
	@override String get backup => 'Sauvegarde et restauration';
	@override String get backupSubtitle => 'Exporter ou importer vos données';
	@override String get ui => 'Interface utilisateur';
	@override String get uiSubtitle => 'Styles de cartes, disposition';
	@override String get home => 'Écran d\'\'accueil';
	@override String get homeSubtitle => 'Paramètres des sections de l\'\'accueil';
	@override String get notifications => 'Notifications';
	@override String get notificationsSubtitle => 'Gérer les abonnements et les alertes';
	@override String get cache => 'Gestionnaire de cache';
	@override String get cacheSubtitle => 'Vider le cache et les miniatures';
	@override String get updates => 'Mises à jour';
	@override String get updatesSubtitle => 'Vérifier les mises à jour de l\'\'application';
	@override String get about => 'À propos';
	@override String get aboutSubtitle => 'Version, développeur et liens';
	@override String get discordRpc => 'Discord Rich Presence';
	@override String get discordRpcSubtitle => 'Afficher votre activité sur Discord';
	@override String get troubleshoot => 'Dépannage et réparation';
	@override String get troubleshootSubtitle => 'Réparer les épisodes manquants et les liens';
	@override String get debug => 'Débogage';
	@override String get debugSubtitle => 'Tester les notifications et composants d\'\'interface';
	@override String get logs => 'Journaux';
	@override String get logsSubtitle => 'Consulter, copier et exporter les journaux';
	@override String get permissions => 'Autorisations';
	@override String get permissionsSubtitle => 'Gérer les autorisations de l\'\'application';
	@override String get support => 'Soutien';
	@override String get dataSync => 'Données et synchronisation';
	@override String get misc => 'Divers';
	@override String get integrations => 'Intégrations';
	@override String get advanced => 'Avancé';
	@override String get language => 'Langue';
	@override String get languageSubtitle => 'Sélectionner la langue de l\'\'interface (Français)';
	@override String get systemDefault => 'Par défaut du système';
	@override String get themeMode => 'Mode de thème';
	@override String get themeSystem => 'Système';
	@override String get themeLight => 'Clair';
	@override String get themeDark => 'Sombre';
	@override String get amoled => 'AMOLED (Noir pur)';
	@override String get dynamicColor => 'Couleurs dynamiques';
	@override String get accentColor => 'Couleur d\'\'accentuation';
	@override String get uiScaling => 'Échelle de l\'\'interface';
	@override String get roundness => 'Arrondi des angles';
	@override String get adultContent => 'Contenu adulte (+18)';
	@override String get titleLanguage => 'Langue préférée des titres';
	@override String get clearCache => 'Vider le cache';
	@override String get cacheCleared => 'Cache vidé avec succès';
	@override String get checkUpdates => 'Vérifier les mises à jour';
	@override String version({required String version}) => 'Version ${version}';
	@override String get themes => 'Thèmes';
	@override String get effects => 'Effets';
	@override String get wallpaper => 'Fond d\'\'écran';
	@override String get resetDefaults => 'Réinitialiser par défaut';
	@override String get themeResetSuccess => 'Paramètres du thème réinitialisés';
	@override String get mode => 'Mode';
	@override String get display => 'Affichage';
	@override String get storage => 'Stockage';
	@override String get location => 'Emplacement de téléchargement';
	@override String get filters => 'Filtres';
	@override String get safe => 'Sûr';
	@override String get mixed => 'Mixte';
	@override String get adultOnly => '18+ uniquement';
	@override String get links => 'Liens';
	@override String get reportIssue => 'Signaler un problème';
	@override String get developer => 'Développeur';
	@override String get contributors => 'Contributeurs';
	@override String get maxCacheSize => 'Taille maximale du cache';
	@override String get clearEntireCache => 'Vider tout le cache';
	@override String get supportDevelopment => 'Soutenir le développement';
	@override String get supportDevelopmentSubtitle => 'Achetez-moi un café pour garder le projet en vie et sans publicité !';
	@override String get info => 'Informations';
	@override String get customize => 'Personnaliser';
	@override String get advancedSettings => 'Paramètres';
	@override String get colorSource => 'Source des couleurs';
	@override String get colorSourceDynamicNote => 'Le schéma de couleurs est géré par Couleurs dynamiques.';
	@override String get colorTweaks => 'Ajustements des couleurs';
	@override String get dynamicColorSubtitle => 'Utilise les couleurs du fond d’écran';
	@override String get amoledSubtitle => 'Économise la batterie sur les écrans OLED';
	@override String get amoledDisabledWithWallpaper => 'Désactivé lorsqu’une image de fond est définie';
	@override String get themeVariantTitle => 'Mélange des couleurs';
	@override String get themeVariantSubtitle => 'Comment les couleurs du système sont mélangées dans la palette';
	@override String get themeStyle => 'Style de mélange des couleurs';
	@override String get swapColors => 'Inverser les couleurs';
	@override String get swapColorsSubtitle => 'Inverser les couleurs primaire et secondaire';
	@override String get presets => 'Préréglages';
	@override String get themePresetsTitle => 'Préréglages de thème et galerie';
	@override String get themePresetsSubtitle => 'Explorez les thèmes et importez/exportez des préréglages JSON';
	@override String get exclusiveThemes => 'Thèmes exclusifs';
	@override String get standardSchemes => 'Schémas de couleurs standard';
	@override String get exclusiveSchemes => 'Schémas de couleurs exclusifs';
	@override String get topGeneratedSchemes => 'Meilleurs schémas générés';
	@override String get followSystemLanguage => 'Suivre la langue du système';
	@override String translationCoverage({required Object percent, required Object translated, required Object total}) => '${percent}% traduit · ${translated}/${total}';
	@override String get translationCoverageNote => 'Couverture des textes répertoriés de l’interface. Les traductions manquantes sont affichées en anglais. Certains écrans peuvent encore contenir du texte non traduit.';
	@override String get immersiveMode => 'Mode immersif';
	@override String get shellCustomizer => 'Personnaliser l’interface';
	@override String get style => 'STYLE';
	@override String get layout => 'MISE EN PAGE';
	@override String get lineHeight => 'Hauteur de ligne';
}

// Path: tv
class _Translations$tv$fr extends Translations$tv$en {
	_Translations$tv$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'ShonenX TV';
	@override String get home => 'Accueil';
	@override String get discover => 'Découvrir';
	@override String get library => 'Bibliothèque';
	@override String get settings => 'Paramètres';
}

// Path: episodes
class _Translations$episodes$fr extends Translations$episodes$en {
	_Translations$episodes$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count,
		zero: 'Aucun épisode',
		one: '1 épisode',
		other: '${count} épisodes',
	);
}

// Path: chapters
class _Translations$chapters$fr extends Translations$chapters$en {
	_Translations$chapters$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count,
		zero: 'Aucun chapitre',
		one: '1 chapitre',
		other: '${count} chapitres',
	);
}

// Path: results
class _Translations$results$fr extends Translations$results$en {
	_Translations$results$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count,
		zero: 'Aucun résultat',
		one: '1 résultat',
		other: '${count} résultats',
	);
}

// Path: notifications
class _Translations$notifications$fr extends Translations$notifications$en {
	_Translations$notifications$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count,
		zero: 'Aucune notification',
		one: '1 notification',
		other: '${count} notifications',
	);
	@override String get manageTitle => 'Gérer les notifications d\'anime';
	@override String get emptyTitle => 'Aucun abonnement pour le moment';
	@override String get emptySubtitle => 'Vous pouvez activer les notifications pour les prochains épisodes depuis la page de détails de l\'anime.';
	@override String get upcoming => 'À venir';
	@override String get allSubscriptions => 'Tous les abonnements';
	@override String get followingSeason => 'Saison suivie';
	@override String get followingNextEp => 'Prochain épisode suivi';
	@override String nextReminder({required String time}) => 'Prochain rappel : ${time}';
}

// Path: items
class _Translations$items$fr extends Translations$items$en {
	_Translations$items$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String selected({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count,
		one: '1 élément sélectionné',
		other: '${count} éléments sélectionnés',
	);
}

// Path: history
class _Translations$history$fr extends Translations$history$en {
	_Translations$history$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get searchHint => 'Rechercher dans l\'\'historique...';
	@override String get empty => 'Aucun historique trouvé';
	@override String get selectItems => 'Sélectionner des éléments';
	@override String get selectAll => 'Tout sélectionner';
	@override String get deselectAll => 'Tout désélectionner';
	@override String get pickUpWhereYouLeftOff => 'Reprendre là où vous vous êtes arrêté';
	@override String get selectItemsToDelete => 'Sélectionner les éléments à supprimer';
	@override String get deleteSelected => 'Supprimer la sélection';
	@override String get cancelSelection => 'Annuler la sélection';
	@override String deletedCount({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count,
		one: '1 élément supprimé de l\'\'historique',
		other: '${count} éléments supprimés de l\'\'historique',
	);
	@override String get removed => 'Retiré de l\'\'historique';
	@override String get openDetails => 'Ouvrir les détails (sans lecture)';
	@override String get failedLoad => 'Impossible de charger l’historique';
	@override String get noMatchingItems => 'Aucun élément d’historique correspondant';
}

// Path: ui
class _Translations$ui$fr extends Translations$ui$en {
	_Translations$ui$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get settingsExperimental => 'Expérimental';
	@override String get settingsLayoutMotion => 'Disposition et mouvement';
	@override String get settingsLayoutMotionSubtitle => 'Taille globale et mouvement des feuilles — les couleurs du thème se trouvent dans Apparence';
	@override String get settingsHomeScreen => 'Écran d\'accueil';
	@override String get settingsMediaCards => 'Cartes multimédias';
	@override String get settingsEpisodes => 'Épisodes';
	@override String get settingsNavigationBar => 'Barre de navigation';
	@override String get settingsExperimentalTvTitle => 'TV expérimentale / Nouvelle interface';
	@override String get settingsExperimentalTvSubtitle => 'Une interface cinématographique et spatiale conçue pour la navigation avec D-pad, télécommande et clavier';
	@override String get settingsSizingTitle => 'Taille et coins';
	@override String get settingsSizingSubtitle => 'Ajustez le rayon des coins, l\'échelle des widgets et l\'échelle du texte';
	@override String get settingsSheetPhysicsTitle => 'Physique des feuilles';
	@override String get settingsSheetPhysicsSubtitle => 'Ajustez la physique du mouvement des feuilles inférieures';
	@override String get settingsSheetPhysicsHammer => 'Marteau';
	@override String get settingsSheetPhysicsSlideUp => 'Glisser vers le haut';
	@override String get settingsHeaderStyleTitle => 'Style d\'en-tête';
	@override String get settingsHeaderStyleSubtitle => 'Choisissez la disposition de l\'en-tête d\'accueil';
	@override String get settingsCardStyleTitle => 'Style de carte';
	@override String get settingsCardStyleSubtitle => 'Style des cartes multimédias sur Accueil et Découvrir';
	@override String get settingsContinueWatchingTitle => 'Style de Reprendre la lecture';
	@override String get settingsContinueWatchingSubtitle => 'Style des cartes de la rangée Reprendre la lecture';
	@override String get settingsContinueReadingTitle => 'Style de lecture en cours';
	@override String get settingsContinueReadingSubtitle => 'Style des cartes de la rangée de lecture en cours';
	@override String get settingsEpisodeViewTitle => 'Disposition des épisodes / chapitres';
	@override String get settingsEpisodeViewSubtitle => 'Mode d\'affichage par défaut des listes d\'épisodes';
	@override String get settingsNavBarTitle => 'Style de la barre de navigation';
	@override String get settingsNavBarSubtitle => 'Style de la barre de navigation inférieure';
}

// Path: about
class _Translations$about$fr extends Translations$about$en {
	_Translations$about$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get checkUpdatesSubtitle => 'Paramètres de mise à jour et options préliminaires';
	@override String get githubSubtitle => 'Code source et versions';
	@override String get discordSubtitle => 'Rejoindre la communauté';
	@override String get reportIssueSubtitle => 'Un bug trouvé ? Dites-le-nous';
	@override String get loadingContributors => 'Chargement des contributeurs...';
	@override String get failedContributors => 'Échec du chargement des contributeurs';
	@override String contributionsCount({required String count}) => '${count} contributions';
}

// Path: addons
class _Translations$addons$fr extends Translations$addons$en {
	_Translations$addons$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get updatesAvailable => 'Mises à jour disponibles pour les modules.';
	@override String get upToDate => 'Tous les modules sont à jour.';
	@override String checkFailed({required String error}) => 'Échec de la vérification des mises à jour : ${error}';
	@override String get downloadInProgress => 'Téléchargement en cours...';
	@override String installFailed({required String name, required String error}) => 'Échec de l\'installation de ${name} : ${error}';
	@override String updateAvailableDialog({required String name}) => 'Une mise à jour est disponible pour ${name}.';
	@override String installedActiveDialog({required String name}) => '${name} est installé et actif.';
	@override String get actionUpdate => 'Mettre à jour';
	@override String get actionUninstall => 'Désinstaller';
	@override String get actionInstall => 'Installer';
	@override String get actionInstalled => 'Installé';
	@override String updateFailed({required String name, required String error}) => 'Échec de la mise à jour de ${name} : ${error}';
	@override String uninstalled({required String name}) => '${name} désinstallé';
	@override String uninstallFailed({required String name, required String error}) => 'Échec de la désinstallation de ${name} : ${error}';
	@override String get availableSection => 'Modules disponibles';
	@override String get noneRegistered => 'Aucun module enregistré.';
	@override String get maintenanceSection => 'Maintenance';
	@override String get checkUpdatesSubtitle => 'Rechercher de nouvelles versions des modules installés';
}

// Path: cache
class _Translations$cache$fr extends Translations$cache$en {
	_Translations$cache$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get storageUsage => 'Utilisation du stockage';
	@override String usedOutOf({required String used, required String total}) => '${used} Mo utilisés sur ${total}';
	@override String get isarActive => 'Stockage de base de données Isar actif';
	@override String get sectionTitle => 'Paramètres du cache';
	@override String get enableHttp => 'Activer le cache HTTP';
	@override String get enableHttpSubtitle => 'Mettre en cache les réponses réseau pour charger plus vite et économiser des données.';
	@override String get bypassTitle => 'Ignorer le cache (actualisation forcée)';
	@override String get bypassSubtitle => 'Force la récupération réseau en ignorant les résultats en cache.';
	@override String get globalActions => 'Actions globales';
	@override String get clearEntireSubtitle => 'Supprimer tous les fichiers en cache et journaux réseau.';
}

// Path: content
class _Translations$content$fr extends Translations$content$en {
	_Translations$content$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get episodeMetadata => 'Métadonnées des épisodes';
	@override String get episodeMetadataProvider => 'Fournisseur de métadonnées d\'épisodes';
	@override String get availableProviders => 'Fournisseurs disponibles';
	@override String get availableProvidersSubtitle => 'Choisissez le fournisseur qui enrichit les titres et miniatures des épisodes.';
	@override String get providerAutoTitle => 'Auto (Recommandé)';
	@override String get providerTenraiSubtitle => 'Titres officiels, dates de diffusion et miniatures de MyAnimeList';
	@override String get providerKitsuSubtitle => 'Titres communautaires, synopsis et miniatures d\'aperçu';
	@override String get providerAnizipSubtitle => 'Titres et synopsis rapides depuis AniList / MAL';
	@override String get providerDisabled => 'Désactivé';
	@override String get providerDisabledSubtitle => 'Titres bruts du flux sans métadonnées externes';
}

// Path: permissions
class _Translations$permissions$fr extends Translations$permissions$en {
	_Translations$permissions$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get systemSection => 'Autorisations système';
	@override String get checking => 'Vérification...';
	@override String get granted => 'Accordée';
	@override String get denied => 'Refusée';
	@override String get deniedLocked => 'Refusée (Bloquée)';
	@override String get restricted => 'Restreinte';
	@override String get notifSubtitle => 'Notifications push et rappels de sortie d\'épisodes';
	@override String get batteryTitle => 'Ignorer les optimisations de batterie';
	@override String get batterySubtitle => 'Maintenir les téléchargements en arrière-plan';
	@override String get exactAlarmsTitle => 'Alarmes exactes (Android 12+)';
	@override String get exactAlarmsSubtitle => 'Planifier des rappels de diffusion précis sans délai système';
	@override String get storageLegacyTitle => 'Stockage (Android 10 et inférieur)';
	@override String get storageLegacySubtitle => 'Enregistrer les téléchargements sur d\'anciennes versions d\'Android';
	@override String get manageStorageTitle => 'Gérer le stockage externe (Android 11+)';
	@override String get manageStorageSubtitle => 'Enregistrer les téléchargements dans des dossiers personnalisés';
	@override String get permanentlyDeniedNote => 'Si une autorisation est définitivement refusée, appuyer dessus ouvrira les paramètres pour l\'accorder manuellement.';
}

// Path: source
class _Translations$source$fr extends Translations$source$en {
	_Translations$source$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String settingsTitle({required String name}) => 'Paramètres de ${name}';
	@override String get settingsCfInactive => 'Inactif (Contournement Cloudflare intégré activé)';
	@override String get settingsDefault => 'Par défaut';
	@override String get settingsCfDisableHint => 'Désactivez « Contournement Cloudflare intégré » pour utiliser un proxy personnalisé.';
	@override String get settingsMinOneOption => 'Au moins une option doit être sélectionnée.';
	@override String get noSources => 'Aucune source disponible';
	@override String get switchSource => 'Changer de source';
	@override String get changeSource => 'Changer de source';
	@override String get fixMatch => 'Corriger la correspondance';
	@override String get noMatches => 'Aucune correspondance trouvée.';
	@override String get unableOpenWebsite => 'Impossible d’ouvrir le site web';
	@override String get retrySource => 'Réessayer la source';
	@override String get searchSource => 'Rechercher dans la source';
	@override String get failedLoadSources => 'Impossible de charger les sources';
	@override String get selectSource => 'Sélectionner une source';
	@override String get selectSources => 'Sélectionner des sources';
	@override String get loadingSources => 'Chargement des sources…';
	@override String get searchSources => 'Rechercher des sources…';
}

// Path: updates
class _Translations$updates$fr extends Translations$updates$en {
	_Translations$updates$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get latestVersion => 'Vous utilisez la dernière version !';
	@override String get linuxSection => 'Installation et mise à jour Linux';
	@override String get linuxOpenTitle => 'Ouvrir le gestionnaire de mises à jour Linux';
	@override String get linuxOpenSubtitle => 'Installateur interactif, config dépôt/icône personnalisée et sortie terminal en direct';
	@override String get checkNow => 'Vérifier maintenant';
	@override String get checkNowSubtitle => 'Récupérer les dernières versions directement depuis GitHub';
	@override String get checkButton => 'Vérifier';
	@override String get preferences => 'Préférences';
	@override String get includePrerelease => 'Inclure les préversions';
	@override String get includePrereleaseSubtitle => 'Recevoir les versions anticipées marquées comme préversion sur GitHub';
	@override String get autoCheck => 'Vérification automatique au démarrage';
	@override String get autoCheckSubtitle => 'Rechercher automatiquement les mises à jour au lancement de l\'application';
	@override String get browseReleases => 'Parcourir les versions';
	@override String get browseReleasesSubtitle => 'Appuyez sur une version pour voir le changelog complet et les téléchargements';
	@override String get loadFailed => 'Échec du chargement des versions.';
	@override String get noneFound => 'Aucune version trouvée.';
}

// Path: backup
class _Translations$backup$fr extends Translations$backup$en {
	_Translations$backup$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get selectAtLeastOne => 'Sélectionnez au moins une catégorie à exporter';
	@override String get saveDialogTitle => 'Enregistrer la sauvegarde';
	@override String get saved => 'Sauvegarde enregistrée';
	@override String exportFailed({required String error}) => 'Échec de l\'exportation : ${error}';
	@override String get fileEmpty => 'Le fichier de sauvegarde est vide';
	@override String get noValidData => 'Aucune donnée de sauvegarde valide trouvée';
	@override String invalidFile({required String error}) => 'Fichier de sauvegarde invalide : ${error}';
	@override String get restoreSection => 'Restaurer';
	@override String get restoreSectionSubtitle => 'Importer des données depuis un fichier de sauvegarde exporté';
	@override String get restoreFromFile => 'Restaurer depuis un fichier';
	@override String get restoreFromFileSubtitle => 'Sélectionnez un fichier .json à inspecter et restaurer';
	@override String get exportSection => 'Exporter';
	@override String get exportSectionSubtitle => 'Choisissez quoi inclure dans votre fichier de sauvegarde';
	@override String localRecordsCount({required String count}) => '${count} enregistrements locaux';
	@override String get exporting => 'Exportation…';
	@override String get saveBackup => 'Enregistrer la sauvegarde';
	@override String get shareBackup => 'Partager la sauvegarde';
	@override String get importPreviewTitle => 'Aperçu de l\'importation';
	@override String get restoredSuccess => 'Sauvegarde restaurée avec succès';
	@override String importFailed({required String error}) => 'Échec de l\'importation : ${error}';
	@override String get importWarning => 'L\'importation remplacera les données existantes des catégories sélectionnées.';
	@override String get categoriesSection => 'Catégories';
	@override String get confirmImport => 'Confirmer l\'importation';
	@override String get importing => 'Importation…';
	@override String categoriesSelected({required String count}) => '${count} catégories sélectionnées';
	@override String itemsReplace({required String incoming, required String existing}) => '${incoming} éléments → remplace ${existing} existants';
	@override String itemsCount({required String count}) => '${count} éléments';
}

// Path: download
class _Translations$download$fr extends Translations$download$en {
	_Translations$download$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get organizationSection => 'Organisation';
	@override String get createSubfolders => 'Créer des dossiers d\'anime';
	@override String get createSubfoldersSubtitle => 'Regroupe les épisodes dans un dossier portant le nom de l\'anime';
	@override String get fileNameFormat => 'Format du nom de fichier';
	@override String previewFormat({required String preview}) => '↳ Aperçu : ${preview}';
	@override String get networkSection => 'Réseau et intégration';
	@override String get wifiOnly => 'Télécharger uniquement en Wi-Fi';
	@override String get wifiOnlySubtitle => 'Mettre en pause les téléchargements sur données mobiles';
	@override String get useOneDm => 'Utiliser un téléchargeur externe (1DM)';
	@override String get useOneDmSubtitle => 'Envoyer les liens vers des apps externes au lieu du moteur intégré';
	@override String get oneDmNotInstalled => '1DM n\'est pas installé sur votre appareil. Téléchargeur rapide pour Android.';
	@override String get whatIsOneDm => 'Qu\'est-ce que 1DM ?';
	@override String get aboutOneDmTitle => 'À propos de 1DM Downloader';
	@override String get aboutOneDmBody => '1DM est un gestionnaire de téléchargement Android prenant en charge jusqu\'à 32 connexions parallèles, les téléchargements en arrière-plan et la reprise d\'erreur.\n\nS\'il est installé, ShonenX peut envoyer les flux directement à 1DM.';
	@override String get getOnPlayStore => 'Télécharger sur Play Store';
	@override String get performanceSection => 'Optimisations des performances';
	@override String get maxQueue => 'File maximale (Téléchargements simultanés)';
	@override String get maxQueueSubtitle => 'Nombre maximal de téléchargements actifs simultanés';
	@override String get maxSegments => 'Segments simultanés max. (HLS)';
	@override String get maxSegmentsSubtitle => 'Fils parallèles pour les segments de flux';
	@override String get remuxerPref => 'Préférence de remuxer HLS';
	@override String get locationChanged => 'Emplacement de téléchargement modifié avec succès.';
	@override String get reviewFilesTitle => 'Vérifier les fichiers à déplacer';
	@override String movingTo({required String path}) => 'Déplacement vers :\n${path}';
	@override String selectedOfTotal({required String selected, required String total}) => '${selected} sur ${total} sélectionnés';
	@override String movedFiles({required String count}) => '${count} fichiers déplacés et emplacement mis à jour.';
	@override String moveSelectedBtn({required String count}) => 'Déplacer la sélection (${count}) et changer l\'emplacement';
	@override String get changedLocationOnly => 'Emplacement modifié sans déplacer les fichiers.';
	@override String get changeLocationOnlyBtn => 'Changer l\'emplacement uniquement (Ne rien déplacer)';
}

// Path: security
class _Translations$security$fr extends Translations$security$en {
	_Translations$security$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get appLockActive => 'Le verrouillage de l\'application est actif';
	@override String get appLockDisabled => 'Le verrouillage de l\'application est désactivé';
	@override String get protectedPinBio => 'Protégé par code PIN et biométrie';
	@override String get protectedPin => 'Protégé par code PIN à 4 chiffres';
	@override String get setupPinPrompt => 'Configurez un code PIN pour protéger vos données.';
	@override String get appLockSection => 'Verrouillage de l\'application';
	@override String get enableAppLock => 'Activer le verrouillage';
	@override String get enableAppLockSubtitle => 'Exiger une authentification pour ouvrir ShonenX';
	@override String get disableAppLock => 'Désactiver le verrouillage';
	@override String get disableAppLockSubtitle => 'Entrez votre code PIN pour désactiver le verrouillage';
	@override String get changePin => 'Changer le code PIN';
	@override String get changePinSubtitle => 'Mettre à jour votre code PIN à 4 chiffres';
	@override String get pinUpdated => 'Code PIN mis à jour avec succès';
	@override String get biometricUnlock => 'Déverrouillage biométrique';
	@override String get confirmBiometricsReason => 'Confirmez la biométrie pour activer le déverrouillage';
	@override String get autoPromptBiometrics => 'Demander la biométrie automatiquement';
	@override String get autoPromptBiometricsSubtitle => 'Afficher l\'invite immédiatement à l\'ouverture';
	@override String get autoLockTimeout => 'Délai de verrouillage automatique';
	@override String get privacySection => 'Confidentialité';
	@override String get incognitoMode => 'Mode navigation privée';
	@override String get incognitoSubtitle => 'Mettre en pause l\'historique et le suivi cloud';
	@override String get incognitoSheetHeading => 'Visionnage et lecture privés';
	@override String get incognitoSheetBody => 'Le mode navigation privée empêche ShonenX d\'enregistrer votre progression ou de synchroniser votre activité.';
	@override String get incognitoSheetPauseNote => 'L\'historique et les mises à jour des trackers sont suspendus jusqu\'à désactivation.';
	@override String get incognitoSheetFooter => 'Vos comptes et votre historique existant restent intacts. La synchronisation reprend à la désactivation.';
	@override String get networkDnsSection => 'Réseau et DNS';
	@override String get dohTitle => 'DNS sur HTTPS (DoH)';
	@override String get actionsSection => 'Actions';
	@override String get lockNow => 'Verrouiller maintenant';
	@override String get lockNowSubtitle => 'Verrouiller immédiatement pour tester la sécurité';
	@override String get resetTitle => 'Réinitialiser les paramètres de sécurité';
	@override String get resetSubtitle => 'Effacer le PIN et supprimer les préférences de verrouillage';
	@override String get resetConfirmMessage => 'Cela supprimera votre PIN et désactivera le verrouillage. Continuer ?';
	@override String get settingsResetSnack => 'Paramètres de sécurité réinitialisés';
	@override String get dohSheetHeading => 'Requêtes DNS chiffrées';
	@override String get dohSheetBody => 'DNS sur HTTPS (DoH) chiffre toutes les requêtes DNS via HTTPS pour éviter l\'espionnage et la censure. Par défaut, ShonenX utilise Cloudflare DNS (1.1.1.1).';
	@override String get dohCloudflareNote => '• Cloudflare : DNS rapide sans journalisation (1.1.1.1 & 1.0.0.1)';
	@override String get dohGoogleNote => '• Google : Résolveur mondial très fiable (8.8.8.8 & 8.8.4.4)';
	@override String get dohSystemNote => '• Système : Contourne DoH et utilise le DNS standard de l\'appareil';
	@override String get dnsCacheFlushed => 'Cache DNS vidé avec succès';
	@override String get testingDns => 'Test en cours...';
	@override String get testDns => 'Tester la résolution DNS';
	@override String get flushDnsCache => 'Vider le cache DNS';
	@override String get testFailed => 'Échec du test';
	@override String resolvedTo({required String addresses}) => 'Résolu vers : ${addresses}';
}

// Path: discord
class _Translations$discord$fr extends Translations$discord$en {
	_Translations$discord$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get editIdleTitle => 'Personnaliser le statut RPC inactif';
	@override String get activityName => 'Nom de l\'activité';
	@override String get detailsSubtitle => 'Détails / Sous-titre';
	@override String get saveChanges => 'Enregistrer les modifications';
	@override String get disconnectTitle => 'Déconnecter le compte Discord';
	@override String get disconnectMessage => 'Voulez-vous vraiment déconnecter votre compte Discord ? Votre jeton enregistré sera supprimé.';
	@override String get disconnectAction => 'Déconnecter';
	@override String get userFallback => 'Utilisateur Discord';
	@override String get activeSynced => 'Actif et synchronisé';
	@override String get connected => 'Connecté';
	@override String get refreshProfile => 'Actualiser le profil';
	@override String get richPresenceTitle => 'Discord Rich Presence';
	@override String get shareActivity => 'Partagez votre activité de visionnage et de lecture';
	@override String get desktopAutoConnectNote => 'Sur ordinateur, la connexion est automatique via l\'application Discord. La connexion par jeton est facultative (pour mobile).';
	@override String get signInButton => 'Se connecter avec Discord';
	@override String get presenceControl => 'Contrôle de présence';
	@override String get enableRpc => 'Activer Discord RPC';
	@override String get enableRpcSubtitle => 'Diffuser l\'activité de visionnage et lecture';
	@override String get activityBroadcasting => 'Diffusion d\'activité';
	@override String get showDetailsActivity => 'Afficher l\'activité de l\'écran de détails';
	@override String showDetailsActivitySubtitle({required String title}) => 'Afficher « Consulte ${title} » lors de l\'inspection';
	@override String get showPlayerActivity => 'Afficher l\'activité du lecteur vidéo';
	@override String get showPlayerActivitySubtitle => 'Afficher « Regarde l\'épisode X » pendant la lecture';
	@override String get showReaderActivity => 'Afficher l\'activité du lecteur de manga';
	@override String get showReaderActivitySubtitle => 'Afficher « Lit le chapitre X » pendant la lecture';
	@override String get presenceCustomization => 'Personnalisation de présence';
	@override String get idleActivityStatus => 'Statut d\'activité inactif';
	@override String get showEpisodeNumbers => 'Afficher les numéros d\'épisode/chapitre';
	@override String get showEpisodeNumbersSubtitle => 'Inclure le numéro de l\'épisode ou du chapitre actuel';
	@override String get showProgress => 'Afficher la progression';
	@override String get showProgressSubtitle => 'Afficher le temps écoulé et la progression des pages';
	@override String get showMediaImages => 'Afficher les images de couverture';
	@override String get showMediaImagesSubtitle => 'Afficher l\'affiche de l\'anime/manga sur Discord';
	@override String get showViewButtons => 'Afficher les boutons de vue';
	@override String get showViewButtonsSubtitle => 'Ajouter un bouton cliquable vers la page AniList';
}

// Path: extensions
class _Translations$extensions$fr extends Translations$extensions$en {
	_Translations$extensions$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get sourcesTitle => 'Sources';
	@override String get catalogsSubtitle => 'Extensions et catalogues';
	@override String get allEngines => 'Tous les moteurs';
	@override String get allLanguages => 'Toutes les langues';
	@override String installedCount({required String count}) => 'Installées (${count})';
	@override String getExtensionsCount({required String count}) => 'Obtenir des extensions (${count})';
	@override String get addonsTooltip => 'Modules (TorrServer)';
	@override String get testTooltip => 'Tester les extensions';
	@override String get guideTooltip => 'Guide des extensions';
	@override String get searchHint => 'Rechercher des extensions...';
	@override String get manageEngines => 'Gérer les moteurs';
	@override String get manageRepos => 'Gérer les dépôts';
	@override String get manageEnginesTitle => 'Gérer les moteurs d\'extensions';
	@override String get manageEnginesDesc => 'Activez ou désactivez les moteurs d\'extensions externes. Les moteurs activés apparaîtront dans vos catalogues.';
	@override String get engineMangayomiDesc => 'Moteur externe pour les extensions d\'anime et manga';
	@override String get engineAniyomiDesc => 'Moteur externe pour les extensions de manga et anime';
	@override String get engineCloudStreamDesc => 'Moteur externe pour les extensions de streaming vidéo';
	@override String get engineKotatsuDesc => 'Moteur externe pour les extensions de lecture de manga';
	@override String get engineSoraDesc => 'Moteur externe pour les extensions de romans et anime';
	@override String get setupRuntime => 'Configurer l’environnement d’exécution';
	@override String get filterExtensions => 'Filtrer les extensions';
	@override String get allRepositories => 'Tous les dépôts';
	@override String get addRepository => 'Ajouter un dépôt';
	@override String get removeRepository => 'Supprimer le dépôt';
	@override String get refreshRepository => 'Actualiser le dépôt';
	@override String get failedLoad => 'Impossible de charger les extensions';
	@override String get sourceSettings => 'Paramètres de la source';
	@override String get updateAll => 'Tout mettre à jour';
	@override String get installAll => 'Tout installer';
	@override String get manageExtensions => 'Gérer les extensions';
	@override String get noInstalled => 'Aucune extension installée';
	@override String get extensionRuntime => 'Environnement d’exécution des extensions';
	@override String get language => 'LANGUE';
	@override String get checkForUpdates => 'Vérifier les mises à jour';
}

// Path: troubleshoot
class _Translations$troubleshoot$fr extends Translations$troubleshoot$en {
	_Translations$troubleshoot$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get intro => 'Utilisez ces options en cas de lecture cassée, scrapers bloqués, suivi désynchronisé ou paramètres corrompus.';
	@override String get storageCacheSection => 'Stockage et cache';
	@override String get cleanIncompleteDownloads => 'Nettoyer les téléchargements incomplets';
	@override String cleanIncompleteDownloadsSubtitle({required String count}) => 'Vérifier et purger ${count} tâches inachevées et fichiers temporaires';
	@override String get noUnfinishedDownloads => 'Aucun téléchargement inachevé ni fichier temporaire trouvé.';
	@override String get reviewUnfinishedTitle => 'Vérifier les téléchargements incomplets';
	@override String get reviewUnfinishedDesc => 'Sélectionnez les tâches inachevées ou dossiers temporaires à supprimer définitivement.';
	@override String cleanUpBtn({required String count}) => 'Nettoyer (${count})';
	@override String cleanedUpSnack({required String count}) => '${count} élément(s) nettoyé(s).';
	@override String get clearImageCache => 'Vider le cache d\'images et affiches';
	@override String get clearImageCacheSubtitle => 'Purger les miniatures de couvertures et fichiers temporaires de la mémoire et du disque';
	@override String get imageCachePurged => 'Cache d\'images purgé de la mémoire et du disque.';
	@override String get flushScraperCache => 'Vider le cache des scrapers';
	@override String flushScraperCacheSubtitle({required String count}) => 'Effacer ${count} réponses temporaires et liens de flux';
	@override String get scraperCacheFlushed => 'Cache des scrapers vidé.';
	@override String get matchingScrapersSection => 'Correspondances et scrapers';
	@override String get clearMediaMappings => 'Effacer toutes les correspondances';
	@override String clearMediaMappingsSubtitle({required String count}) => 'Réinitialiser ${count} sources préférées et correspondances manuelles';
	@override String get clearMediaMappingsNote => 'Corrige « Épisodes introuvables » après mise à jour des extensions. Force le réappariement automatique.';
	@override String get clearMediaMappingsDialogTitle => 'Effacer les correspondances ?';
	@override String clearMediaMappingsDialogBody({required String count}) => 'Cela effacera ${count} sources préférées et correspondances manuelles enregistrées.';
	@override String get libraryNotAffected => 'Vos favoris, historique et progression de suivi ne seront pas affectés.';
	@override String get mappingsCleared => 'Correspondances effacées.';
	@override String get extensionsReposSection => 'Extensions et dépôts';
	@override String get clearAllReposTitle => 'Effacer tous les dépôts d\'extensions';
	@override String get clearAllReposSubtitle => 'Effacer toutes les URL de dépôts Aniyomi, Mangayomi, CloudStream, Kotatsu et Sora';
	@override String get clearAllReposDialogTitle => 'Effacer tous les dépôts ?';
	@override String get clearAllReposDialogBody => 'Cela supprimera toutes les URL de dépôts ajoutées.\n\nLes extensions installées resteront jusqu\'à leur désinstallation.';
	@override String get clearAllBtn => 'Tout effacer';
	@override String get allReposCleared => 'Tous les dépôts d\'extensions effacés.';
	@override String get uninstallAllExtTitle => 'Désinstaller toutes les extensions';
	@override String get uninstallAllExtSubtitle => 'Désinstaller tous les plugins d\'extensions pour corriger les installations corrompues';
	@override String get uninstallAllExtDialogTitle => 'Désinstaller toutes les extensions ?';
	@override String get uninstallAllExtDialogBody => 'Cela supprimera tous les plugins installés.\n\nCorrige les plantages causés par des extensions corrompues.';
	@override String get uninstallAllBtn => 'Tout désinstaller';
	@override String get allExtUninstalled => 'Toutes les extensions désinstallées.';
	@override String get resetExtCacheTitle => 'Réinitialiser le cache et préférences des extensions';
	@override String get resetExtCacheSubtitle => 'Effacer les préférences de source, métadonnées en cache et actualiser les moteurs';
	@override String get resetExtCacheDialogTitle => 'Réinitialiser le cache et préférences ?';
	@override String get resetExtCacheDialogBody => 'Cela réinitialisera les paramètres d\'extensions, préférences de sources et métadonnées en cache.';
	@override String get extCacheResetSnack => 'Cache et préférences des extensions réinitialisés.';
	@override String get syncTrackingSection => 'Sync et suivi';
	@override String get resetTrackerBridges => 'Réinitialiser les ponts de trackers';
	@override String resetTrackerBridgesSubtitle({required String count}) => 'Effacer ${count} associations en cache AniList vers MAL';
	@override String get clearTrackerBridgesDialogTitle => 'Effacer les ponts de trackers ?';
	@override String get trackerBridgesCleared => 'Ponts de trackers effacés.';
	@override String get authAccountsSection => 'Authentification et comptes';
	@override String get resetAuthTitle => 'Réinitialiser les données d\'authentification';
	@override String get resetAuthSubtitle => 'Se déconnecter et effacer tous les identifiants enregistrés';
	@override String get resetAuthDialogTitle => 'Réinitialiser les données d\'authentification ?';
	@override String get resetAuthDialogLead => 'Cela déconnectera tous les comptes liés et effacera les jetons :';
	@override String get resetAuthDialogList => '• Comptes trackers (AniList, MyAnimeList, Kitsu, SIMKL)\n• Intégration Discord Rich Presence\n• Session Commentum';
	@override String get localDataSafeNote => 'Vos favoris locaux, historique et téléchargements ne seront PAS affectés.';
	@override String get resetAuthBtn => 'Réinitialiser Auth';
	@override String get authClearedSnack => 'Tous les jetons effacés et comptes déconnectés.';
	@override String get dataMgmtSection => 'Gestion des données et réinitialisation';
	@override String get clearDataSelectiveTitle => 'Effacer les données (Sélectif)';
	@override String get clearDataSelectiveSubtitle => 'Effacer sélectivement l\'historique, favoris, caches, correspondances ou tout effacer';
	@override String get selectCategoriesToPurge => 'Sélectionnez les catégories à purger :';
	@override String get confirmDataWipeTitle => 'Confirmer l\'effacement des données ?';
	@override String confirmDataWipeBody({required String count}) => 'Cela supprimera définitivement les ${count} catégories sélectionnées. Action irréversible.';
	@override String get wipeSelectedBtn => 'Effacer la sélection';
	@override String wipeSelectedCountBtn({required String count}) => 'Effacer la sélection (${count})';
	@override String purgedCategoriesSnack({required String count}) => '${count} catégories de données purgées.';
	@override String get resetAppSettingsTitle => 'Réinitialiser les paramètres de l\'app';
	@override String get resetAppSettingsSubtitle => 'Restaurer toutes les préférences sans affecter vos données enregistrées';
	@override String get resetAppSettingsDialogTitle => 'Réinitialiser les paramètres ?';
	@override String get resetAppSettingsDialogBody => 'Cela réinitialisera tous les paramètres de lecteur, thème, extensions et contenu.\n\nVos favoris, historique et téléchargements resteront intacts.';
	@override String get resetSettingsBtn => 'Réinitialiser';
	@override String get settingsRestoredSnack => 'Paramètres de l\'application restaurés.';
	@override String get catHistory => 'Historique de lecture';
	@override String catHistorySub({required String count}) => '${count} entrées d\'historique';
	@override String get catLibrary => 'Bibliothèque et favoris';
	@override String catLibrarySub({required String count}) => '${count} titres enregistrés dans votre bibliothèque';
	@override String get catCache => 'Cache des scrapers et réseau';
	@override String catCacheSub({required String count}) => '${count} réponses API et liens en cache';
	@override String get catMappings => 'Correspondances médias et sources';
	@override String catMappingsSub({required String count}) => '${count} sources préférées et correspondances manuelles';
	@override String get catBridges => 'Ponts de trackers';
	@override String catBridgesSub({required String count}) => '${count} liens de correspondance AniList vers MAL';
	@override String get catDownloads => 'Téléchargements incomplets et fichiers temp';
	@override String catDownloadsSub({required String count}) => '${count} téléchargements en attente et fichiers temp';
	@override String catAuthSub({required String count}) => '${count} jetons enregistrés (AniList, MAL, Kitsu, Discord)';
	@override String get catSettings => 'Préférences et paramètres de l\'app';
	@override String get catSettingsSub => 'Réinitialiser tous les paramètres de lecteur, interface et extensions';
}

// Path: appearance
class _Translations$appearance$fr extends Translations$appearance$en {
	_Translations$appearance$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get globalUiTitle => 'Personnalisation globale de l\'interface';
	@override String get borderRoundness => 'Arrondi des bordures';
	@override String get borderRoundnessSubtitle => 'Arrondi des coins dans toute l\'application';
	@override String get fontScale => 'Échelle de police';
	@override String get fontScaleSubtitle => 'Adapter la taille du texte globalement';
	@override String get widgetScale => 'Échelle des widgets';
	@override String get widgetScaleSubtitle => 'Adapter les cartes médias et la barre de navigation';
	@override String get primaryText => 'Texte principal';
	@override String get secondaryText => 'Texte secondaire';
}

// Path: picker
class _Translations$picker$fr extends Translations$picker$en {
	_Translations$picker$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get displayOptions => 'Options d\'affichage';
	@override String get cardStylePreset => 'Préréglage de style de carte';
	@override String get continueWatchingPreset => 'Préréglage Reprendre le visionnage';
	@override String get continueReadingPreset => 'Préréglage Reprendre la lecture';
	@override String get ratingsChip => 'Notes';
	@override String get releaseYearChip => 'Année de sortie';
	@override String get wideModeChip => 'Mode large';
	@override String get portraitModeChip => 'Mode portrait';
}

// Path: card
class _Translations$card$fr extends Translations$card$en {
	_Translations$card$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get styleClassicDesc => 'Disposition affiche classique avec métadonnées superposées';
	@override String get styleMinimalDesc => 'Carte affiche épurée sans bordure';
	@override String get styleExpressiveDesc => 'Conteneur spacieux avec badges marqués';
	@override String get styleMaterialDesc => 'Style de carte Material arrondi';
	@override String get styleCinematicDesc => 'Vue paysage cinématographique plein cadre';
	@override String get styleNeonDesc => 'Bordures d\'accent lumineuses et vibrantes';
	@override String get styleCompactDesc => 'Disposition compacte haute densité';
	@override String get styleEditorialDesc => 'Design magazine épuré et aéré';
	@override String get styleWideBannerDesc => 'Carte bannière horizontale large';
}

// Path: episode
class _Translations$episode$fr extends Translations$episode$en {
	_Translations$episode$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get modeTitle => 'Mode d\'affichage des épisodes';
	@override String get modePreset => 'Préréglage d\'affichage des épisodes';
	@override String get modeClassicDesc => 'Liste détaillée avec image et titre d\'épisode';
	@override String get modeGridDesc => 'Grille de miniatures avec numéros d\'épisode';
	@override String get modeBoxDesc => 'Boîtes numérotées compactes — idéal pour les longs animés';
	@override String get modeCompactDesc => 'Lignes de texte épurées sans miniatures pour naviguer vite';
	@override String get modeCoverDesc => 'Cartes paysage larges avec aperçu et détails';
}

// Path: header
class _Translations$header$fr extends Translations$header$en {
	_Translations$header$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get styleTitle => 'Style d\'en-tête d\'accueil';
	@override String get stylePreset => 'Préréglage de mise en page d\'en-tête';
	@override String get styleClassicDesc => 'Avatar et salutation équilibrés';
	@override String get styleMinimalDesc => 'Ligne compacte sur une rangée';
	@override String get styleMaterialDesc => 'Disposition en pilules segmentées';
	@override String get styleProminentDesc => 'Mise en page héro expressive';
	@override String get styleDockedDesc => 'Disposition TV côte à côte fluide';
}

// Path: presets
class _Translations$presets$fr extends Translations$presets$en {
	_Translations$presets$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get galleryTitle => 'Galerie de préréglages';
	@override String curatedCount({required String count}) => 'Sélection (${count})';
	@override String customCount({required String count}) => 'Personnalisés (${count})';
	@override String get builtInHeader => 'THÈMES INTÉGRÉS';
	@override String get customHeader => 'VOS THÈMES PERSONNALISÉS';
	@override String loadedSnack({required String name}) => 'Préréglage chargé : ${name}';
	@override String get noCustomTitle => 'Aucun préréglage personnalisé';
	@override String get noCustomSubtitle => 'Utilisez « Capturer actuel » ci-dessus ou importez un thème .json.';
	@override String get snapshotCurrent => 'Capturer l\'actuel';
	@override String get importJson => 'Importer JSON';
	@override String get exportTheme => 'Exporter';
	@override String get exportPresetTitle => 'Exporter le préréglage JSON';
	@override String get exportCurrentTitle => 'Exporter le thème actuel';
	@override String exportPresetPrompt({required String name}) => 'Personnalisez les métadonnées avant d\'exporter « ${name} » :';
	@override String get exportCurrentPrompt => 'Personnalisez les métadonnées avant d\'exporter votre thème actuel :';
	@override String get presetName => 'Nom du préréglage';
	@override String get authorCreator => 'Auteur / Créateur';
	@override String get description => 'Description';
	@override String get copyJson => 'Copier JSON';
	@override String copiedSnack({required String name, required String author}) => 'JSON de « ${name} » par ${author} copié !';
	@override String get importTitle => 'Importer un thème (.json)';
	@override String get pasteBelow => 'Collez un code JSON de thème ShonenX ci-dessous :';
	@override String get pasteClipboard => 'Coller';
	@override String get saveOnly => 'Enregistrer seulement';
	@override String get installApply => 'Installer et appliquer';
	@override String savedNotApplied({required String name}) => '« ${name} » enregistré dans vos thèmes (non appliqué).';
	@override String installedApplied({required String name}) => '« ${name} » installé et appliqué avec succès !';
	@override String invalidJson({required String error}) => 'Format JSON invalide : ${error}';
	@override String get snapshotTitle => 'Capturer le thème actuel';
	@override String get saveSnapshot => 'Enregistrer';
	@override String savedSnapshotSnack({required String name}) => '« ${name} » enregistré dans vos préréglages !';
	@override String get exportShareTooltip => 'Exporter / Partager JSON';
	@override String get deleteTooltip => 'Supprimer le préréglage';
}

// Path: subtitle
class _Translations$subtitle$fr extends Translations$subtitle$en {
	_Translations$subtitle$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get advancedSettings => 'Paramètres avancés';
	@override String get customEngineOverlay => 'Superposition de moteur personnalisé';
	@override String get nativeActiveWarning => 'Sous-titres natifs actifs. Certains réglages d\'apparence peuvent être ignorés.';
	@override String get fontFamily => 'Police';
	@override String get sizeScale => 'Échelle de taille';
	@override String get fontColor => 'Couleur de police';
	@override String get boldText => 'Texte en gras';
	@override String get lineHeight => 'Hauteur de ligne';
	@override String get outlineColor => 'Couleur du contour';
	@override String get outlineSize => 'Taille du contour';
	@override String get shadowColor => 'Couleur de l\'ombre';
	@override String get shadowBlur => 'Flou de l\'ombre';
	@override String get bottomPadding => 'Marge inférieure';
	@override String get bgPadding => 'Marge d\'arrière-plan';
	@override String get letterSpacing => 'Espacement des lettres';
	@override String get wordSpacing => 'Espacement des mots';
	@override String get hexCodeLabel => 'Code Hex (AARRGGBB)';
	@override String get transEnable => 'Activer la traduction';
	@override String get transAuto => 'Traduction automatique';
	@override String get transAutoSubtitle => 'Traduire lorsque la langue de sous-titres préférée est absente';
	@override String get transStrategy => 'Stratégie';
	@override String get transStrategyBulk => 'En bloc (Précharger l\'épisode)';
	@override String get transStrategyOnDemand => 'À la demande (Segments en direct)';
	@override String get transProviderPriority => 'Priorité des fournisseurs';
	@override String get transApiKeys => 'Clés API';
	@override String transConfigured({required String detail}) => 'Configuré (${detail})';
	@override String get transSetApiKey => 'Définir la clé API';
	@override String get transSetAuthKey => 'Définir la clé d\'authentification';
	@override String get transSetApiKeyUrl => 'Définir la clé API et l\'URL';
	@override String get transCalculating => 'Calcul...';
	@override String get transFreeNoKey => 'Gratuit (Aucune clé requise)';
	@override String get transKeyMissing => 'Clé manquante';
	@override String get transApiKeyLabel => 'Clé API';
	@override String get transModelLabel => 'Modèle';
	@override String get transAuthKeyLabel => 'Clé d\'authentification';
	@override String get transUseDeepLPro => 'Utiliser l\'API DeepL Pro';
	@override String get transBaseUrlLabel => 'URL de base';
	@override String get transDeleteAllConfirm => 'Supprimer toutes les traductions hors ligne enregistrées ?';
}

// Path: theme
class _Translations$theme$fr extends Translations$theme$en {
	_Translations$theme$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get effectsSurfaceStyling => 'Style de surface';
	@override String get effectsBlendLevel => 'Niveau de mélange';
	@override String get effectsBlendLevelSubtitle => 'Intensité d\'infusion de couleur';
	@override String get effectsGradientSurfaces => 'Surfaces dégradées';
	@override String get effectsDisabledWithPureBlack => 'Désactivé avec Noir Pur';
	@override String get effectsGradientSurfacesSubtitle => 'Dégradés subtils au lieu de remplissages plats';
	@override String get effectsGradientShape => 'Forme du dégradé';
	@override String get effectsGradientAngle => 'Angle du dégradé';
	@override String get effectsGradientPalette => 'Palette du dégradé';
	@override String get effectsGradientIntensity => 'Intensité du dégradé';
	@override String get effectsGradientIntensitySubtitle => 'Éclat des couleurs sur l\'arrière-plan';
	@override String get effectsTextureSection => 'Texture';
	@override String get effectsNoiseOverlay => 'Superposition de grain';
	@override String get effectsNoiseOverlaySubtitle => 'Superposer un léger grain texturé';
	@override String get effectsNoiseIntensity => 'Intensité du grain';
	@override String get effectsNoiseIntensitySubtitle => 'Force du grain texturé';
	@override String get wallpaperCustomTitle => 'Fond d\'écran personnalisé';
	@override String get wallpaperChangeSubtitle => 'Changer l\'image de fond personnalisée';
	@override String get wallpaperSelectSubtitle => 'Sélectionner une image de fond personnalisée';
	@override String get wallpaperCustomizeTitle => 'Personnaliser le fond d\'écran';
	@override String get wallpaperCustomizeSubtitle => 'Ajuster le flou, l\'opacité, la saturation et la luminosité';
	@override String get wallpaperUseColors => 'Utiliser les couleurs du fond';
	@override String get wallpaperUseColorsSubtitle => 'Générer les couleurs du thème depuis le fond';
	@override String get wallpaperRemoveTitle => 'Supprimer le fond d\'écran';
	@override String get wallpaperRemoveSubtitle => 'Effacer l\'image de fond personnalisée';
	@override String get wallpaperApplyBtn => 'Appliquer le fond';
	@override String countThemes({required String count}) => '${count} thèmes';
	@override String countPalettes({required String count}) => '${count} palettes';
}

// Path: onboarding
class _Translations$onboarding$fr extends Translations$onboarding$en {
	_Translations$onboarding$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get skipSetup => 'Ignorer la configuration';
	@override String get welcomeToShonenX => 'Bienvenue dans ShonenX';
	@override String get whatAreYouExploring => 'QUE VOULEZ-VOUS EXPLORER ?';
	@override String get community => 'COMMUNAUTÉ';
	@override String get accentPalette => 'PALETTE D’ACCENTUATION';
	@override String get pureBlackAmoled => 'Noir pur (AMOLED)';
	@override String get browseThemePresets => 'Parcourir les thèmes prédéfinis';
	@override String get navigationShell => 'Navigation et interface';
	@override String get layout => 'MISE EN PAGE';
	@override String get style => 'STYLE';
	@override String get largeScreenTv => 'GRANDS ÉCRANS ET TV';
	@override String get experimentalTvUi => 'Interface TV expérimentale';
	@override String get optimizedForTvDesktopLargeDisplays => 'Optimisé pour TV, ordinateur et grands écrans';
	@override String get cardPresentationStyle => 'Style de présentation des cartes';
	@override String get browse => 'Parcourir';
	@override String get homeFeed => 'FLUX D’ACCUEIL';
	@override String get libraryRows => 'RANGÉES DE BIBLIOTHÈQUE';
	@override String get homeDiscovery => 'Accueil et découverte';
	@override String get discoveryEngine => 'MOTEUR DE DÉCOUVERTE';
	@override String get trackerFeeds => 'Flux de suivi';
	@override String get sourceMode => 'Mode source';
	@override String get syncSources => 'Synchronisation et sources';
	@override String get extensionsRuntime => 'EXTENSIONS ET ENVIRONNEMENT';
	@override String get integrationsAlerts => 'Intégrations et alertes';
	@override String get connectedForGatewaySync => 'Connecté pour la synchronisation via la passerelle';
	@override String get autoDetectsRunningDiscordApp => 'Détecte automatiquement Discord en cours d’exécution';
	@override String get tokenSignInIsOptionalOnDesktop => 'La connexion par jeton est facultative sur ordinateur.';
	@override String get tokenSignIn => 'Connexion par jeton';
	@override String get signInWithDiscordToken => 'Se connecter avec un jeton Discord';
	@override String get presencePrivacy => 'CONFIDENTIALITÉ DE PRÉSENCE';
	@override String get releaseDownloadAlerts => 'ALERTES DE SORTIE ET DE TÉLÉCHARGEMENT';
	@override String get allowNotifications => 'Autoriser les notifications';
	@override String get exactAlarms => 'Alarmes exactes';
	@override String get youReAllSet => 'Tout est prêt !';
	@override String get themeMode => 'MODE DE THÈME';
	@override String get presets => 'PRÉRÉGLAGES';
	@override String get trackers => 'TRACKERS';
	@override String get discordRichPresence => 'DISCORD RICH PRESENCE';
	@override String get discoverStreamReadTrackAnime => 'Découvrez, regardez, lisez et suivez des animés, mangas, romans, films et séries.';
	@override String get fineTuneThemeModeAccent => 'Ajustez le mode de thème, les couleurs d’accentuation et les préréglages à votre goût.';
	@override String get deepPitchBlackBackgroundsOled => 'Arrière-plans noirs profonds pour écrans OLED';
	@override String get pickPresetCustomizeHowNavigation => 'Choisissez un préréglage ou personnalisez les barres de navigation de l’application.';
	@override String get discoveryRowsLoadDynamicallyActive => 'Les rangées de découverte sont chargées dynamiquement depuis vos extensions actives.';
	@override String get chooseMetadataEngineToggleWhich => 'Choisissez votre moteur de métadonnées et les sections qui apparaissent sur l’accueil.';
	@override String get connectTrackingAccountsSetUp => 'Connectez vos comptes de suivi et configurez les environnements d’extensions pour regarder et lire.';
	@override String get getNotifiedExactMinuteNew => 'Recevez une notification dès la diffusion de nouveaux épisodes et suivez les téléchargements en arrière-plan.';
	@override String get shonenxNeedsNotificationAccessKeep => 'ShonenX a besoin de l’autorisation de notification pour vous tenir informé.';
	@override String get allowShonenxSchedulePreciseNotifications => 'Autorisez ShonenX à programmer des notifications précises pour les rappels de sortie.';
	@override String get everythingConfiguredAlwaysFineTune => 'Tout est configuré. Vous pouvez modifier ces préférences plus tard dans les paramètres.';
}

// Path: calendar
class _Translations$calendar$fr extends Translations$calendar$en {
	_Translations$calendar$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get filters => 'FILTRES';
	@override String get next => 'SUIVANT';
	@override String get today2 => 'AUJOURD\'HUI';
	@override String get airing => 'EN DIFFUSION';
	@override String get nextWeek => 'Semaine prochaine';
	@override String get previousWeek => 'Semaine précédente';
	@override String get noReleasesScheduled => 'Aucune sortie programmée';
	@override String get calendarSource => 'Source du calendrier';
	@override String get airingCalendar => 'Calendrier de diffusion';
	@override String get thisWeek2 => 'Cette semaine';
	@override String get hideAired => 'Masquer les diffusées';
	@override String get failedToLoadSchedule => 'Échec du chargement de l\'horaire';
	@override String get noCompatibleMediaTypes => 'Aucun type de média compatible';
	@override String get searchAnimeRelease => 'Rechercher un anime...';
	@override String get nothingMatchesCurrentFiltersDay => 'Rien ne correspond à vos filtres actuels pour ce jour. Essayez un autre jour ou ajustez les filtres.';
	@override String get chooseAnotherCalendarProviderEnable => 'Choisissez un autre fournisseur de calendrier ou activez un type de média pris en charge.';
	@override String get countdownNow => 'Maintenant';
	@override String get countdownAired => 'Diffusé précédemment';
	@override String countdownInDays({required Object d}) => 'dans ${d} j';
	@override String countdownInHoursMinutes({required Object h, required Object m}) => 'dans ${h} h ${m} min';
	@override String countdownInMinutes({required Object m}) => 'dans ${m} min';
	@override String countdownMinutesAgo({required Object m}) => 'il y a ${m} min';
	@override String countdownHoursAgo({required Object h}) => 'il y a ${h} h';
}

// Path: comments
class _Translations$comments$fr extends Translations$comments$en {
	_Translations$comments$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get loadMore => 'Charger plus';
	@override String get signIn => 'Se connecter';
}

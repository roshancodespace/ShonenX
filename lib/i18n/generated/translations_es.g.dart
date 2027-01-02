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
class TranslationsEs extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsEs({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.es,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver);

	/// Metadata for the translations of <es>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	late final TranslationsEs _root = this; // ignore: unused_field

	@override 
	TranslationsEs $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsEs(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$nav$es nav = _Translations$nav$es._(_root);
	@override late final _Translations$common$es common = _Translations$common$es._(_root);
	@override late final _Translations$home$es home = _Translations$home$es._(_root);
	@override late final _Translations$discovery$es discovery = _Translations$discovery$es._(_root);
	@override late final _Translations$details$es details = _Translations$details$es._(_root);
	@override late final _Translations$player$es player = _Translations$player$es._(_root);
	@override late final _Translations$reader$es reader = _Translations$reader$es._(_root);
	@override late final _Translations$library$es library = _Translations$library$es._(_root);
	@override late final _Translations$tracking$es tracking = _Translations$tracking$es._(_root);
	@override late final _Translations$downloads$es downloads = _Translations$downloads$es._(_root);
	@override late final _Translations$settings$es settings = _Translations$settings$es._(_root);
	@override late final _Translations$tv$es tv = _Translations$tv$es._(_root);
	@override late final _Translations$episodes$es episodes = _Translations$episodes$es._(_root);
	@override late final _Translations$chapters$es chapters = _Translations$chapters$es._(_root);
	@override late final _Translations$results$es results = _Translations$results$es._(_root);
	@override late final _Translations$notifications$es notifications = _Translations$notifications$es._(_root);
	@override late final _Translations$items$es items = _Translations$items$es._(_root);
	@override late final _Translations$history$es history = _Translations$history$es._(_root);
	@override late final _Translations$ui$es ui = _Translations$ui$es._(_root);
	@override late final _Translations$about$es about = _Translations$about$es._(_root);
	@override late final _Translations$addons$es addons = _Translations$addons$es._(_root);
	@override late final _Translations$cache$es cache = _Translations$cache$es._(_root);
	@override late final _Translations$content$es content = _Translations$content$es._(_root);
	@override late final _Translations$permissions$es permissions = _Translations$permissions$es._(_root);
	@override late final _Translations$source$es source = _Translations$source$es._(_root);
	@override late final _Translations$updates$es updates = _Translations$updates$es._(_root);
	@override late final _Translations$backup$es backup = _Translations$backup$es._(_root);
	@override late final _Translations$download$es download = _Translations$download$es._(_root);
	@override late final _Translations$security$es security = _Translations$security$es._(_root);
	@override late final _Translations$discord$es discord = _Translations$discord$es._(_root);
	@override late final _Translations$extensions$es extensions = _Translations$extensions$es._(_root);
	@override late final _Translations$troubleshoot$es troubleshoot = _Translations$troubleshoot$es._(_root);
	@override late final _Translations$appearance$es appearance = _Translations$appearance$es._(_root);
	@override late final _Translations$picker$es picker = _Translations$picker$es._(_root);
	@override late final _Translations$card$es card = _Translations$card$es._(_root);
	@override late final _Translations$episode$es episode = _Translations$episode$es._(_root);
	@override late final _Translations$header$es header = _Translations$header$es._(_root);
	@override late final _Translations$presets$es presets = _Translations$presets$es._(_root);
	@override late final _Translations$subtitle$es subtitle = _Translations$subtitle$es._(_root);
	@override late final _Translations$theme$es theme = _Translations$theme$es._(_root);
	@override late final _Translations$onboarding$es onboarding = _Translations$onboarding$es._(_root);
	@override late final _Translations$calendar$es calendar = _Translations$calendar$es._(_root);
	@override late final _Translations$comments$es comments = _Translations$comments$es._(_root);
}

// Path: nav
class _Translations$nav$es extends Translations$nav$en {
	_Translations$nav$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get home => 'Inicio';
	@override String get search => 'Buscar';
	@override String get library => 'Biblioteca';
	@override String get downloads => 'Descargas';
	@override String get settings => 'Ajustes';
	@override String get discover => 'Descubrir';
	@override String get barStylePreset => 'Preajuste de barra de navegación';
	@override String get barClassicDesc => 'Contenedor flotante con desenfoque moderno';
	@override String get barMinimalDesc => 'Estilo dock de cristal flotante y transparente';
	@override String get barFrostedDesc => 'Diseño de vidrio esmerilado supertranslúcido';
	@override String get barMaterialDesc => 'Cápsulas redondeadas Material You con indicadores';
	@override String get barDockedDesc => 'Diseño sólido de borde a borde conectado abajo';
}

// Path: common
class _Translations$common$es extends Translations$common$en {
	_Translations$common$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get cancel => 'Cancelar';
	@override String get save => 'Guardar';
	@override String get confirm => 'Confirmar';
	@override String get delete => 'Eliminar';
	@override String get retry => 'Reintentar';
	@override String get close => 'Cerrar';
	@override String get done => 'Hecho';
	@override String get error => 'Error';
	@override String get loading => 'Cargando...';
	@override String get none => 'Ninguno';
	@override String get unknown => 'Desconocido';
	@override String get search => 'Buscar';
	@override String get filter => 'Filtrar';
	@override String get clear => 'Limpiar';
	@override String get back => 'Atrás';
	@override String get apply => 'Aplicar';
	@override String get reset => 'Restablecer';
	@override String get edit => 'Editar';
	@override String get share => 'Compartir';
	@override String get copy => 'Copiar';
	@override String get copied => 'Copiado al portapapeles';
	@override String get refresh => 'Actualizar';
	@override String get success => 'Éxito';
	@override String get warning => 'Advertencia';
	@override String get failed => 'Fallido';
	@override String get remove => 'Quitar';
	@override String get all => 'Todo';
	@override String get install => 'Instalar';
	@override String get uninstall => 'Desinstalar';
	@override String get update => 'Actualizar';
	@override String get installed => 'Instalado';
	@override String get enabled => 'Activado';
	@override String get disabled => 'Desactivado';
	@override String get defaultValue => 'Predeterminado';
	@override String get selectAll => 'Seleccionar todo';
	@override String get clearAll => 'Borrar todo';
	@override String get resetFilters => 'Restablecer filtros';
	@override String get viewAll => 'Ver todo';
	@override String get moreActions => 'Más acciones';
	@override String get reload => 'Recargar';
	@override String get openInBrowser => 'Abrir en el navegador';
	@override String get forward => 'Adelante';
	@override String get importFile => 'Importar archivo';
	@override String get importAction => 'Importar';
	@override String get exportAction => 'Exportar';
	@override String get dismiss => 'Descartar';
	@override String get signIn => 'Iniciar sesión';
	@override String get next => 'Siguiente';
	@override String get previous => 'Anterior';
	@override String get continueAction => 'Continuar';
	@override String get skip => 'Omitir';
	@override String get noResults => 'No se encontraron resultados';
	@override String get add => 'Añadir';
	@override String get more => 'Más';
	@override String get options => 'Opciones';
	@override String get moreOptions => 'Más opciones';
	@override String get manage => 'Gestionar';
	@override String get switchAction => 'Cambiar';
	@override String get loadMore => 'Cargar más';
	@override String get resume => 'Reanudar';
	@override String get setup => 'Configuración';
	@override String get deleteAll => 'Eliminar todo';
	@override String get copyUrl => 'Copiar URL';
	@override String get recheck => 'Volver a comprobar';
	@override String get clearAllLower => 'Borrar todo';
	@override String get resetAll => 'Restablecer todo';
	@override String get download => 'Descargar';
	@override String get audio => 'Audio';
	@override String get details => 'Detalles';
	@override String get comments => 'Comentarios';
	@override String get screenshot => 'Captura de pantalla';
	@override String get logOut => 'Cerrar sesión';
	@override String get privacyPolicy => 'Política de privacidad';
	@override String get acceptContinue => 'Aceptar y continuar';
	@override String get notNow => 'Ahora no';
	@override String get whyWeNeedThis => 'Por qué lo necesitamos';
}

// Path: home
class _Translations$home$es extends Translations$home$en {
	_Translations$home$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get continueWatching => 'Continuar viendo';
	@override String get continueReading => 'Continuar leyendo';
	@override String get trendingAnime => 'Anime en tendencia';
	@override String get trendingManga => 'Manga en tendencia';
	@override String get topRatedAnime => 'Anime mejor valorado';
	@override String get topRatedManga => 'Manga mejor valorado';
	@override String get popularAnime => 'Anime popular';
	@override String get popularManga => 'Manga popular';
	@override String get airingToday => 'En emisión hoy';
	@override String get recentlyUpdated => 'Actualizado recientemente';
	@override String get recentEpisodes => 'Episodios recientes';
	@override String get recentChapters => 'Capítulos recientes';
	@override String get viewAll => 'Ver todo';
	@override String get goodMorning => 'Buenos días';
	@override String get goodAfternoon => 'Buenas tardes';
	@override String get goodEvening => 'Buenas noches';
	@override String get noActiveSections => 'No hay secciones ni fuentes activas';
	@override String get settingsTitle => 'Secciones de inicio';
	@override String get sourceModeActive => 'Modo de descubrimiento por fuente activo';
	@override String get sourceModeBannerDesc => 'Las extensiones solo admiten un feed de Tendencias. Cambia al modo de rastreador para desbloquear categorías personalizadas.';
	@override String continueProgressSubtitle({required String mediaType}) => '${mediaType} • Continuar progreso';
	@override String get autoSource => 'Fuente automática';
	@override String get addSection => 'Añadir sección';
	@override String get editSection => 'Editar sección';
	@override String get sectionOptions => 'Opciones de sección';
	@override String get sectionType => 'Tipo de sección';
	@override String get discoveryFeed => 'Feed de descubrimiento';
	@override String get continueProgress => 'Continuar progreso';
	@override String get libraryList => 'Lista de biblioteca';
	@override String get allAdded => ' (Todo añadido)';
	@override String get alreadyAdded => ' (Ya añadido)';
	@override String get mediaType => 'Tipo de medio';
	@override String get category => 'Categoría';
	@override String get categoriesLockedHelper => 'Las categorías están fijadas en Tendencias en el modo de fuente.';
	@override String get listToDisplay => 'Lista a mostrar';
	@override String get dataSource => 'Fuente de datos';
	@override String get autoDefault => 'Automático (Predeterminado)';
	@override String get sectionTitle => 'Título de la sección';
	@override String myStatusPrefix({required String status}) => 'Mi ${status}';
}

// Path: discovery
class _Translations$discovery$es extends Translations$discovery$en {
	_Translations$discovery$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get searchHint => 'Buscar anime, manga, personajes...';
	@override String get noResults => 'No se encontraron resultados';
	@override String get genres => 'Géneros';
	@override String get seasons => 'Temporadas';
	@override String get year => 'Año';
	@override String get format => 'Formato';
	@override String get status => 'Estado';
	@override String get noSupportedMediaTypes => 'No hay tipos de medios compatibles';
	@override String get enableCompatibleMedia => 'Activa un tipo de medio compatible o cambia el proveedor de descubrimiento.';
	@override String get failedLoadSearch => 'No se pudieron cargar los resultados de búsqueda';
	@override String get changeMediaType => 'Cambiar tipo de medio';
	@override String get chooseMediaType => 'Elegir tipo de medio';
	@override String get failedLoadResults => 'No se pudieron cargar los resultados';
	@override String get tryDifferentSearch => 'Prueba otro término de búsqueda o borra los filtros activos.';
	@override String get applyFilters => 'Aplicar filtros';
	@override String get switchSource => 'CAMBIAR FUENTE';
	@override String get categories => 'CATEGORÍAS';
}

// Path: details
class _Translations$details$es extends Translations$details$en {
	_Translations$details$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get episodes => 'Episodios';
	@override String get chapters => 'Capítulos';
	@override String get synopsis => 'Sinopsis';
	@override String get genres => 'Géneros';
	@override String get status => 'Estado';
	@override String get airingDate => 'Fecha de emisión';
	@override String get score => 'Puntuación';
	@override String get rank => 'Rango';
	@override String get studios => 'Estudios';
	@override String get author => 'Autor';
	@override String get watchNow => 'Ver ahora';
	@override String get readNow => 'Leer ahora';
	@override String get addToLibrary => 'Añadir a biblioteca';
	@override String get inLibrary => 'En biblioteca';
	@override String get shareMedia => 'Compartir';
	@override String get characters => 'Personajes';
	@override String get staff => 'Equipo';
	@override String get trailers => 'Tráilers';
	@override String get relations => 'Relacionados';
	@override String get recommendations => 'Recomendaciones';
	@override String get noEpisodesFound => 'No se encontraron episodios para esta fuente';
	@override String get noChaptersFound => 'No se encontraron capítulos para esta fuente';
	@override String get about => 'Información';
	@override String get discussion => 'Discusión';
	@override String get information => 'Información';
	@override String get studio => 'Estudio';
	@override String get duration => 'Duración';
	@override String minutes({required int count}) => '${count} min';
	@override String get volumes => 'Volúmenes';
	@override String get favorites => 'Favoritos';
	@override String get popularity => 'Popularidad';
	@override String get alternativeTitles => 'Títulos alternativos';
	@override String get tags => 'Etiquetas';
	@override String get externalLinks => 'Enlaces externos';
	@override String get addTracker => 'Añadir seguimiento';
	@override String get manageTrackers => 'Administrar seguimientos';
	@override String get syncError => 'Error de sincronización';
	@override String get manualMatch => 'Coincidencia manual';
	@override String get retrySearch => 'Reintentar búsqueda';
	@override String get english => 'Inglés';
	@override String get romaji => 'Romaji';
	@override String get native => 'Nativo';
	@override String get synonyms => 'Sinónimos';
	@override String get notReleased => 'Aún no publicado';
}

// Path: player
class _Translations$player$es extends Translations$player$en {
	_Translations$player$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get quality => 'Calidad';
	@override String get server => 'Servidor';
	@override String get speed => 'Velocidad';
	@override String get audioTrack => 'Pista de audio';
	@override String get subtitleTrack => 'Subtítulos';
	@override String get autoPlay => 'Reproducción automática';
	@override String get autoSkipIntro => 'Saltar intro automáticamente';
	@override String get autoSkipOutro => 'Saltar outro automáticamente';
	@override String get nextEpisode => 'Siguiente episodio';
	@override String get previousEpisode => 'Episodio anterior';
	@override String get lockControls => 'Bloquear pantalla';
	@override String get unlockControls => 'Desbloquear pantalla';
	@override String get aspectRatio => 'Relación de aspecto';
	@override String get fitToScreen => 'Ajustar a pantalla';
	@override String get playbackError => 'Error de reproducción';
	@override String get sourceUnavailable => 'Fuente no disponible, prueba con otro servidor';
	@override String get buffering => 'Almacenando en búfer...';
	@override String get subtitleTranslation => 'Traducción de subtítulos';
	@override String get subtitleTargetLanguage => 'Idioma de destino';
	@override String get videoEngineSection => 'Motor de video y preferencias';
	@override String get mediaKitTitle => 'Media Kit (MPV)';
	@override String get mediaKitSubtitle => 'Motor de reproducción independiente con soporte avanzado de subtítulos y shaders';
	@override String get betterPlayerTitle => 'Better Player (ExoPlayer)';
	@override String get betterPlayerSubtitle => 'Motor oficial de renderizado de video nativo para Android';
	@override String get playbackDefaultsSection => 'Valores predeterminados de reproducción';
	@override String get defaultServerType => 'Tipo de servidor predeterminado (Sub / Dub)';
	@override String get serverAny => 'Cualquiera';
	@override String get defaultVideoQuality => 'Calidad de video predeterminada';
	@override String get customOption => 'Personalizado...';
	@override String get customVideoQualityTitle => 'Calidad de video personalizada';
	@override String get customVideoQualityHint => 'ej. 4K, 2160p, 1440p, 1080p';
	@override String get defaultAudioLang => 'Idioma de audio predeterminado';
	@override String get customAudioLangTitle => 'Idioma de audio personalizado';
	@override String get customAudioLangHint => 'ej. jpn, eng, spa, de';
	@override String get defaultSubtitleLang => 'Idioma de subtítulos predeterminado';
	@override String get customSubtitleLangTitle => 'Idioma de subtítulos personalizado';
	@override String get customSubtitleLangHint => 'ej. eng, spa, ger, ja';
	@override String get autoNextQuickSkipSection => 'Siguiente automático y salto rápido';
	@override String get autoSwitchNextEpisode => 'Cambiar automáticamente al siguiente episodio';
	@override String get autoSwitchNextEpisodeSubtitle => 'Cargar automáticamente el siguiente episodio al terminar el conteo o video';
	@override String get nextEpisodePromptThreshold => 'Umbral de aviso de siguiente episodio';
	@override String secondsBeforeEnd({required String seconds}) => '${seconds}s antes del final';
	@override String get showQuickSkip => 'Mostrar botón de salto rápido';
	@override String get showQuickSkipSubtitle => 'Mostrar botón de avance rápido (+Xs) durante la reproducción';
	@override String get quickSkipDuration => 'Duración del salto rápido';
	@override String get subtitlesGesturesSection => 'Subtítulos y gestos';
	@override String get subtitlePreferences => 'Preferencias de subtítulos';
	@override String get subtitlePreferencesSubtitle => 'Personalizar apariencia de subtítulos y motor de renderizado';
	@override String get subtitleTranslationSubtitle => 'Configurar proveedores de traducción IA, claves API y auto-traducción';
	@override String get gestureArea => 'Área de gestos';
	@override String get gestureAreaSubtitle => 'Personalizar zonas activas para volumen y brillo';
	@override String get enableGestures => 'Activar gestos';
	@override String get enableGesturesSubtitle => 'Permitir deslizar para buscar, cambiar volumen y brillo';
	@override String get swapVolumeBrightness => 'Intercambiar volumen y brillo';
	@override String get swapVolumeBrightnessSubtitle => 'Colocar volumen a la izquierda y brillo a la derecha';
	@override String get pipTitle => 'Imagen en imagen';
	@override String get pipBehavior => 'Comportamiento de PiP';
	@override String get pauseOnInactive => 'Pausar al abrir el panel de notificaciones o control';
	@override String get pauseOnInactiveSubtitle => 'Pausa automáticamente la reproducción al abrir el panel de notificaciones o control';
	@override String get playback => 'Reproducción';
	@override String get selectQuality => 'Seleccionar calidad';
	@override String get playbackSpeed => 'Velocidad de reproducción';
	@override String get videoQuality => 'Calidad de vídeo';
	@override String get playerSettings => 'Ajustes del reproductor';
	@override String get keyboardShortcuts => 'Atajos de teclado';
	@override String get noServers => 'No hay servidores disponibles';
}

// Path: reader
class _Translations$reader$es extends Translations$reader$en {
	_Translations$reader$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get mode => 'Modo de lectura';
	@override String get modeWebtoon => 'Webtoon (vertical continuo)';
	@override String get modePaged => 'Por páginas';
	@override String get modeContinuous => 'Horizontal continuo';
	@override String get readingDirection => 'Dirección de lectura';
	@override String get leftToRight => 'De izquierda a derecha';
	@override String get rightToLeft => 'De derecha a izquierda (manga)';
	@override String get vertical => 'Vertical';
	@override String get backgroundColor => 'Color de fondo';
	@override String get fitWidth => 'Ajustar al ancho';
	@override String get fitHeight => 'Ajustar al alto';
	@override String get zoom => 'Zoom';
	@override String pageNumber({required int current, required int total}) => 'Página ${current} de ${total}';
	@override String get previousChapter => 'Capítulo anterior';
	@override String get nextChapter => 'Capítulo siguiente';
	@override String get previousPage => 'Página anterior';
	@override String get nextPage => 'Página siguiente';
	@override String get chaptersList => 'Lista de capítulos';
	@override String get settings => 'Ajustes del lector';
	@override String get bgBlack => 'Negro';
	@override String get bgDarkGrey => 'Gris oscuro';
	@override String get bgWhite => 'Blanco';
	@override String get pageTransition => 'Transición de página';
	@override String get controlsBehavior => 'Controles y comportamiento';
	@override String get miniStatusPill => 'Píldora de estado mini';
	@override String get miniStatusPillSubtitle => 'Mostrar número de página y progreso cuando los controles están ocultos';
	@override String get tapToTurnPages => 'Tocar para pasar página';
	@override String get tapToTurnPagesSubtitle => 'Toca los bordes para pasar páginas, el centro para mostrar controles';
	@override String get keepScreenAwake => 'Mantener pantalla encendida';
	@override String get keepScreenAwakeSubtitle => 'Evitar que la pantalla se apague mientras lees';
	@override String get failedLoadChapters => 'No se pudieron cargar los capítulos';
	@override String get failedLoadPages => 'No se pudieron cargar las páginas';
	@override String get emptyChapter => 'Capítulo vacío';
	@override String get noReadableText => 'No se encontró texto legible.';
	@override String get autoScroll => 'Desplazamiento automático';
	@override String get stopAutoScroll => 'Detener desplazamiento automático';
}

// Path: library
class _Translations$library$es extends Translations$library$en {
	_Translations$library$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get animeTab => 'Anime';
	@override String get mangaTab => 'Manga';
	@override String get empty => 'Tu biblioteca está vacía';
	@override String get emptyDescription => 'Guarda y sigue tus animes y mangas favoritos aquí';
	@override String get fromLibrary => 'De la biblioteca';
	@override String get cloud => 'Biblioteca en la nube';
	@override String get local => 'Biblioteca local';
	@override String get emptyList => 'Lista vacía';
	@override String get failedLoad => 'No se pudo cargar la biblioteca';
}

// Path: tracking
class _Translations$tracking$es extends Translations$tracking$en {
	_Translations$tracking$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Seguimiento';
	@override String connectedAs({required String username}) => 'Conectado como ${username}';
	@override String get notConnected => 'No conectado';
	@override String get connectAnilist => 'Conectar AniList';
	@override String get connectMal => 'Conectar MyAnimeList';
	@override String get statusWatching => 'Viendo';
	@override String get statusReading => 'Leyendo';
	@override String get statusCompleted => 'Completado';
	@override String get statusPlanToWatch => 'Planeo ver';
	@override String get statusPlanToRead => 'Planeo leer';
	@override String get statusOnHold => 'En pausa';
	@override String get statusDropped => 'Abandonado';
	@override String get updateProgress => 'Actualizar progreso';
	@override String get score => 'Puntuación';
	@override String get syncTitle => 'Seguimiento y sincronización';
	@override String credentialsTitle({required String tracker}) => 'Credenciales de ${tracker}';
	@override String get credentialsBody => 'Proporciona tu propio Client ID y Secret de API. Esto sobrescribe las credenciales predeterminadas.\nDéjalo vacío o pulsa Restablecer para usar las predeterminadas.';
	@override String activeRedirectUri({required String mode}) => 'URI de redirección activa (modo ${mode}):';
	@override String get clientId => 'Client ID';
	@override String get clientSecret => 'Client Secret';
	@override String get leaveEmptyDefault => 'Dejar vacío para usar predeterminado';
	@override String credentialsResetSnack({required String tracker}) => 'Credenciales de ${tracker} restablecidas';
	@override String get oAuthMethod => 'Método de autenticación OAuth';
	@override String get authAuto => 'Auto';
	@override String get authBrowser => 'Navegador';
	@override String get authWebview => 'WebView';
	@override String get syncThreshold => 'Umbral de sincronización';
	@override String syncThresholdSubtitle({required String percent}) => 'Marcar episodio como visto tras ${percent}% de duración';
	@override String get automationSection => 'Automatización';
	@override String get autoLink => 'Vincular rastreadores automáticamente';
	@override String get autoLinkSubtitle => 'Crear asignaciones automáticamente con rastreadores activos cuando coincidan los IDs';
	@override String get autoLinkSheetHeading => 'Conectar entradas de rastreador automáticamente';
	@override String get autoLinkSheetBody => 'Normalmente debes vincular manualmente el anime y manga. Con Auto-Link activado, ShonenX crea asignaciones automáticamente.';
	@override String get autoLinkSheetHighlight => 'Si un título ya está en tu biblioteca en la nube, su estado y progreso aparecerán al instante y se sincronizarán automáticamente.';
	@override String get bestResultsPrefix => 'Mejores resultados: ';
	@override String get bestResultsBody => 'Usa el mismo servicio para tu fuente de descubrimiento y rastreador principal (ej. AniList + AniList).';
	@override String get autoLinkFooter => 'Al desactivarlo, no se crearán asignaciones automáticas y los medios no vinculados no se sincronizarán.';
	@override String get trackersSection => 'Rastreadores';
	@override String get guest => 'Invitado';
	@override String get primaryBadge => ' (Principal)';
	@override String get loggingIn => 'Iniciando sesión...';
	@override String loggedInAs({required String username}) => 'Sesión iniciada como ${username}';
	@override String get missingApiCreds => 'Faltan credenciales de API';
	@override String get notLoggedIn => 'No has iniciado sesión';
	@override String get customApiCredsTooltip => 'Credenciales de API personalizadas';
	@override String get addCredentials => 'Añadir credenciales';
	@override String get login => 'Iniciar sesión';
	@override String get manageTrackers => 'Administrar seguimientos';
	@override String get refreshProfile => 'Actualizar perfil';
	@override String get saveChanges => 'Guardar cambios';
	@override String get about => 'ACERCA DE';
}

// Path: downloads
class _Translations$downloads$es extends Translations$downloads$en {
	_Translations$downloads$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Descargas';
	@override String get active => 'Activas';
	@override String get completed => 'Completadas';
	@override String get pauseAll => 'Pausar todo';
	@override String get resumeAll => 'Reanudar todo';
	@override String get cancelAll => 'Cancelar todo';
	@override String get noDownloads => 'No hay descargas aún';
	@override String get deleteConfirm => '¿Seguro que deseas eliminar esta descarga?';
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count,
		zero: 'Sin descargas',
		one: '1 descarga',
		other: '${count} descargas',
	);
	@override String get queue => 'Cola';
	@override String get offlineFiles => 'Archivos sin conexión';
	@override String get queueEmpty => 'La cola está vacía';
	@override String get queueEmptySubtitle => 'Las descargas activas aparecerán aquí';
	@override String get clearCompleted => 'Borrar completados';
	@override String get failedLoadQueue => 'No se pudo cargar la cola de descargas';
	@override String get noFiles => 'No hay archivos descargados';
	@override String get noMatchingFiles => 'No hay descargas coincidentes';
	@override String get deleteFolder => 'Eliminar carpeta';
	@override String get emptyFolder => 'La carpeta está vacía';
	@override String get batchDownload => 'Descarga por lotes';
	@override String get downloadChapter => 'Descargar capítulo';
	@override String get downloadStarted => 'Descarga iniciada';
	@override String get deleteDownload => 'Eliminar descarga';
	@override String get downloadedFilesSubtitle => 'Los episodios y capítulos descargados aparecerán aquí.';
	@override String get couldNotLoadFiles => 'No se pudieron cargar los archivos descargados';
}

// Path: settings
class _Translations$settings$es extends Translations$settings$en {
	_Translations$settings$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Ajustes';
	@override String get general => 'General';
	@override String get appearance => 'Apariencia';
	@override String get appearanceSubtitle => 'Tema, negro puro, colores de acento';
	@override String get player => 'Reproductor';
	@override String get playerSubtitle => 'Gestos, calidad predeterminada, saltos';
	@override String get reader => 'Lector';
	@override String get readerSubtitle => 'Modo de lectura, fondo, escala';
	@override String get extensions => 'Extensiones';
	@override String get extensionsSubtitle => 'Motores de ejecución y fuentes nativas';
	@override String get addons => 'Complementos';
	@override String get addonsSubtitle => 'Motores torrent y servidores de streaming';
	@override String get downloads => 'Descargas';
	@override String get downloadsSubtitle => 'Ubicación de descarga, nombrado de archivos';
	@override String get content => 'Contenido';
	@override String get contentSubtitle => 'Filtros de contenido, contenido 18+';
	@override String get security => 'Seguridad y privacidad';
	@override String get securitySubtitle => 'Bloqueo por PIN, biometría, protección';
	@override String get tracking => 'Sincronización y cuentas';
	@override String get trackingSubtitle => 'Conexión con AniList y MyAnimeList';
	@override String get backup => 'Copia de seguridad y restauración';
	@override String get backupSubtitle => 'Exporta o importa tus datos';
	@override String get ui => 'Interfaz de usuario';
	@override String get uiSubtitle => 'Estilos de tarjeta, diseño';
	@override String get home => 'Pantalla de inicio';
	@override String get homeSubtitle => 'Ajustes de secciones de inicio';
	@override String get notifications => 'Notificaciones';
	@override String get notificationsSubtitle => 'Gestiona suscripciones activas y avisos';
	@override String get cache => 'Administrador de caché';
	@override String get cacheSubtitle => 'Limpiar caché y miniaturas';
	@override String get updates => 'Actualizaciones';
	@override String get updatesSubtitle => 'Buscar actualizaciones de la aplicación';
	@override String get about => 'Acerca de';
	@override String get aboutSubtitle => 'Versión, desarrollador y enlaces';
	@override String get discordRpc => 'Discord Rich Presence';
	@override String get discordRpcSubtitle => 'Enviar estado de reproducción a Discord';
	@override String get troubleshoot => 'Solución de problemas';
	@override String get troubleshootSubtitle => 'Reparar episodios faltantes y enlaces rotos';
	@override String get debug => 'Depuración';
	@override String get debugSubtitle => 'Probar notificaciones y componentes de UI';
	@override String get logs => 'Registros';
	@override String get logsSubtitle => 'Ver, copiar y exportar registros de la app';
	@override String get permissions => 'Permisos';
	@override String get permissionsSubtitle => 'Gestionar permisos de la aplicación';
	@override String get support => 'Soporte';
	@override String get dataSync => 'Datos y sincronización';
	@override String get misc => 'Varios';
	@override String get integrations => 'Integraciones';
	@override String get advanced => 'Avanzado';
	@override String get language => 'Idioma';
	@override String get languageSubtitle => 'Seleccionar idioma de la interfaz (Español)';
	@override String get systemDefault => 'Predeterminado del sistema';
	@override String get themeMode => 'Modo de tema';
	@override String get themeSystem => 'Sistema';
	@override String get themeLight => 'Claro';
	@override String get themeDark => 'Oscuro';
	@override String get amoled => 'AMOLED (Negro puro)';
	@override String get dynamicColor => 'Colores dinámicos';
	@override String get accentColor => 'Color de acento';
	@override String get uiScaling => 'Escala de interfaz';
	@override String get roundness => 'Redondez de esquinas';
	@override String get adultContent => 'Contenido para adultos (+18)';
	@override String get titleLanguage => 'Idioma preferido de títulos';
	@override String get clearCache => 'Limpiar caché';
	@override String get cacheCleared => 'Caché limpiada con éxito';
	@override String get checkUpdates => 'Buscar actualizaciones';
	@override String version({required String version}) => 'Versión ${version}';
	@override String get themes => 'Temas';
	@override String get effects => 'Efectos';
	@override String get wallpaper => 'Fondo de pantalla';
	@override String get resetDefaults => 'Restablecer valores predeterminados';
	@override String get themeResetSuccess => 'Ajustes de tema restablecidos';
	@override String get mode => 'Modo';
	@override String get display => 'Pantalla';
	@override String get storage => 'Almacenamiento';
	@override String get location => 'Ubicación de descarga';
	@override String get filters => 'Filtros';
	@override String get safe => 'Seguro';
	@override String get mixed => 'Mixto';
	@override String get adultOnly => 'Solo +18';
	@override String get links => 'Enlaces';
	@override String get reportIssue => 'Informar de un error';
	@override String get developer => 'Desarrollador';
	@override String get contributors => 'Colaboradores';
	@override String get maxCacheSize => 'Tamaño máximo de caché';
	@override String get clearEntireCache => 'Borrar toda la caché';
	@override String get supportDevelopment => 'Apoyar el desarrollo';
	@override String get supportDevelopmentSubtitle => '¡Cómprame un café para mantener el proyecto vivo y sin anuncios!';
	@override String get info => 'Información';
	@override String get customize => 'Personalizar';
	@override String get advancedSettings => 'Ajustes';
	@override String get colorSource => 'Fuente de color';
	@override String get colorSourceDynamicNote => 'El esquema de colores se gestiona con Colores dinámicos.';
	@override String get colorTweaks => 'Ajustes de color';
	@override String get dynamicColorSubtitle => 'Usa los colores del fondo de pantalla';
	@override String get amoledSubtitle => 'Ahorra batería en pantallas OLED';
	@override String get amoledDisabledWithWallpaper => 'Desactivado mientras haya una imagen de fondo';
	@override String get themeVariantTitle => 'Mezcla de colores';
	@override String get themeVariantSubtitle => 'Cómo se mezclan los colores del sistema en la paleta';
	@override String get themeStyle => 'Estilo de mezcla de colores';
	@override String get swapColors => 'Intercambiar colores';
	@override String get swapColorsSubtitle => 'Intercambiar colores primario y secundario';
	@override String get presets => 'Preajustes';
	@override String get themePresetsTitle => 'Preajustes de tema y galería';
	@override String get themePresetsSubtitle => 'Explora temas e importa/exporta preajustes JSON';
	@override String get exclusiveThemes => 'Temas exclusivos';
	@override String get standardSchemes => 'Esquemas de color estándar';
	@override String get exclusiveSchemes => 'Esquemas de color exclusivos';
	@override String get topGeneratedSchemes => 'Mejores esquemas generados';
	@override String get followSystemLanguage => 'Usar el idioma del sistema';
	@override String translationCoverage({required Object percent, required Object translated, required Object total}) => '${percent}% traducido · ${translated}/${total}';
	@override String get translationCoverageNote => 'Cobertura de textos registrados de la interfaz. Las traducciones que faltan se muestran en inglés. Algunas pantallas aún pueden contener texto sin traducir.';
	@override String get immersiveMode => 'Modo inmersivo';
	@override String get shellCustomizer => 'Personalizar interfaz';
	@override String get style => 'ESTILO';
	@override String get layout => 'DISEÑO';
	@override String get lineHeight => 'Altura de línea';
}

// Path: tv
class _Translations$tv$es extends Translations$tv$en {
	_Translations$tv$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'ShonenX TV';
	@override String get home => 'Inicio';
	@override String get discover => 'Descubrir';
	@override String get library => 'Biblioteca';
	@override String get settings => 'Ajustes';
}

// Path: episodes
class _Translations$episodes$es extends Translations$episodes$en {
	_Translations$episodes$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count,
		zero: 'Sin episodios',
		one: '1 episodio',
		other: '${count} episodios',
	);
}

// Path: chapters
class _Translations$chapters$es extends Translations$chapters$en {
	_Translations$chapters$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count,
		zero: 'Sin capítulos',
		one: '1 capítulo',
		other: '${count} capítulos',
	);
}

// Path: results
class _Translations$results$es extends Translations$results$en {
	_Translations$results$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count,
		zero: 'Sin resultados',
		one: '1 resultado',
		other: '${count} resultados',
	);
}

// Path: notifications
class _Translations$notifications$es extends Translations$notifications$en {
	_Translations$notifications$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count,
		zero: 'Sin notificaciones',
		one: '1 notificación',
		other: '${count} notificaciones',
	);
	@override String get manageTitle => 'Gestionar notificaciones de anime';
	@override String get emptyTitle => 'Sin suscripciones aún';
	@override String get emptySubtitle => 'Puedes activar notificaciones para próximos episodios desde la página de detalles del anime.';
	@override String get upcoming => 'Próximos';
	@override String get allSubscriptions => 'Todas las suscripciones';
	@override String get followingSeason => 'Siguiendo temporada';
	@override String get followingNextEp => 'Siguiendo próximo episodio';
	@override String nextReminder({required String time}) => 'Próximo recordatorio: ${time}';
}

// Path: items
class _Translations$items$es extends Translations$items$en {
	_Translations$items$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String selected({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count,
		one: '1 elemento seleccionado',
		other: '${count} elementos seleccionados',
	);
}

// Path: history
class _Translations$history$es extends Translations$history$en {
	_Translations$history$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get searchHint => 'Buscar en el historial...';
	@override String get empty => 'No se encontró historial';
	@override String get selectItems => 'Seleccionar elementos';
	@override String get selectAll => 'Seleccionar todo';
	@override String get deselectAll => 'Deseleccionar todo';
	@override String get pickUpWhereYouLeftOff => 'Continúa donde lo dejaste';
	@override String get selectItemsToDelete => 'Selecciona los elementos para eliminar';
	@override String get deleteSelected => 'Eliminar seleccionados';
	@override String get cancelSelection => 'Cancelar selección';
	@override String deletedCount({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count,
		one: 'Se eliminó 1 elemento del historial',
		other: 'Se eliminaron ${count} elementos del historial',
	);
	@override String get removed => 'Eliminado del historial';
	@override String get openDetails => 'Ver detalles (sin reproducir)';
	@override String get failedLoad => 'No se pudo cargar el historial';
	@override String get noMatchingItems => 'No hay elementos de historial coincidentes';
}

// Path: ui
class _Translations$ui$es extends Translations$ui$en {
	_Translations$ui$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get settingsExperimental => 'Experimental';
	@override String get settingsLayoutMotion => 'Diseño y movimiento';
	@override String get settingsLayoutMotionSubtitle => 'Tamaño global y movimiento de hojas — los colores del tema están en Apariencia';
	@override String get settingsHomeScreen => 'Pantalla de inicio';
	@override String get settingsMediaCards => 'Tarjetas de medios';
	@override String get settingsEpisodes => 'Episodios';
	@override String get settingsNavigationBar => 'Barra de navegación';
	@override String get settingsExperimentalTvTitle => 'TV experimental / Interfaz nueva';
	@override String get settingsExperimentalTvSubtitle => 'Una interfaz cinematográfica y espacial diseñada para navegar con D-pad, mando a distancia y teclado';
	@override String get settingsSizingTitle => 'Tamaño y esquinas';
	@override String get settingsSizingSubtitle => 'Ajusta el radio de las esquinas, la escala de widgets y la escala del texto';
	@override String get settingsSheetPhysicsTitle => 'Física de hojas';
	@override String get settingsSheetPhysicsSubtitle => 'Ajusta la física del movimiento de las hojas inferiores';
	@override String get settingsSheetPhysicsHammer => 'Martillo';
	@override String get settingsSheetPhysicsSlideUp => 'Deslizar hacia arriba';
	@override String get settingsHeaderStyleTitle => 'Estilo de cabecera';
	@override String get settingsHeaderStyleSubtitle => 'Elige el diseño de la cabecera de inicio';
	@override String get settingsCardStyleTitle => 'Estilo de tarjeta';
	@override String get settingsCardStyleSubtitle => 'Estilo de las tarjetas de medios en Inicio y Descubrir';
	@override String get settingsContinueWatchingTitle => 'Estilo de Continuar viendo';
	@override String get settingsContinueWatchingSubtitle => 'Estilo de las tarjetas de la fila Continuar viendo';
	@override String get settingsContinueReadingTitle => 'Estilo de Continuar leyendo';
	@override String get settingsContinueReadingSubtitle => 'Estilo de las tarjetas de la fila Continuar leyendo';
	@override String get settingsEpisodeViewTitle => 'Diseño de episodios / capítulos';
	@override String get settingsEpisodeViewSubtitle => 'Modo de vista predeterminado para listas de episodios';
	@override String get settingsNavBarTitle => 'Estilo de barra de navegación';
	@override String get settingsNavBarSubtitle => 'Estilo de la barra de navegación inferior';
}

// Path: about
class _Translations$about$es extends Translations$about$en {
	_Translations$about$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get checkUpdatesSubtitle => 'Ajustes de actualización y opciones preliminares';
	@override String get githubSubtitle => 'Código fuente y lanzamientos';
	@override String get discordSubtitle => 'Únete a la comunidad';
	@override String get reportIssueSubtitle => '¿Encontraste un error? Avísanos';
	@override String get loadingContributors => 'Cargando colaboradores...';
	@override String get failedContributors => 'Error al cargar colaboradores';
	@override String contributionsCount({required String count}) => '${count} contribuciones';
}

// Path: addons
class _Translations$addons$es extends Translations$addons$en {
	_Translations$addons$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get updatesAvailable => 'Actualizaciones disponibles para complementos.';
	@override String get upToDate => 'Todos los complementos están actualizados.';
	@override String checkFailed({required String error}) => 'Error al buscar actualizaciones: ${error}';
	@override String get downloadInProgress => 'Descarga en progreso...';
	@override String installFailed({required String name, required String error}) => 'Error al instalar ${name}: ${error}';
	@override String updateAvailableDialog({required String name}) => 'Hay una actualización disponible para ${name}.';
	@override String installedActiveDialog({required String name}) => '${name} está instalado y activo.';
	@override String get actionUpdate => 'Actualizar';
	@override String get actionUninstall => 'Desinstalar';
	@override String get actionInstall => 'Instalar';
	@override String get actionInstalled => 'Instalado';
	@override String updateFailed({required String name, required String error}) => 'Error al actualizar ${name}: ${error}';
	@override String uninstalled({required String name}) => '${name} desinstalado';
	@override String uninstallFailed({required String name, required String error}) => 'Error al desinstalar ${name}: ${error}';
	@override String get availableSection => 'Complementos disponibles';
	@override String get noneRegistered => 'No hay complementos registrados.';
	@override String get maintenanceSection => 'Mantenimiento';
	@override String get checkUpdatesSubtitle => 'Buscar nuevas versiones de los complementos instalados';
}

// Path: cache
class _Translations$cache$es extends Translations$cache$en {
	_Translations$cache$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get storageUsage => 'Uso de almacenamiento';
	@override String usedOutOf({required String used, required String total}) => '${used} MB usados de ${total}';
	@override String get isarActive => 'Almacenamiento de base de datos Isar activo';
	@override String get sectionTitle => 'Ajustes de caché';
	@override String get enableHttp => 'Activar caché HTTP';
	@override String get enableHttpSubtitle => 'Almacena respuestas de red en caché para cargar páginas más rápido y ahorrar datos.';
	@override String get bypassTitle => 'Omitir caché (forzar actualización)';
	@override String get bypassSubtitle => 'Fuerza la obtención de red, omitiendo los resultados en caché.';
	@override String get globalActions => 'Acciones globales';
	@override String get clearEntireSubtitle => 'Eliminar todos los archivos en caché y registros de red.';
}

// Path: content
class _Translations$content$es extends Translations$content$en {
	_Translations$content$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get episodeMetadata => 'Metadatos de episodios';
	@override String get episodeMetadataProvider => 'Proveedor de metadatos de episodios';
	@override String get availableProviders => 'Proveedores disponibles';
	@override String get availableProvidersSubtitle => 'Selecciona qué proveedor enriquece los títulos y miniaturas de los episodios.';
	@override String get providerAutoTitle => 'Automático (Recomendado)';
	@override String get providerTenraiSubtitle => 'Títulos oficiales, fechas de emisión y miniaturas de MyAnimeList';
	@override String get providerKitsuSubtitle => 'Títulos de la comunidad, sinopsis y miniaturas de vista previa';
	@override String get providerAnizipSubtitle => 'Títulos y sinopsis rápidos de AniList / MAL';
	@override String get providerDisabled => 'Desactivado';
	@override String get providerDisabledSubtitle => 'Títulos de transmisión sin procesar sin metadatos externos';
}

// Path: permissions
class _Translations$permissions$es extends Translations$permissions$en {
	_Translations$permissions$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get systemSection => 'Permisos del sistema';
	@override String get checking => 'Comprobando...';
	@override String get granted => 'Concedido';
	@override String get denied => 'Denegado';
	@override String get deniedLocked => 'Denegado (Bloqueado)';
	@override String get restricted => 'Restringido';
	@override String get notifSubtitle => 'Notificaciones push y recordatorios de estreno de episodios';
	@override String get batteryTitle => 'Ignorar optimizaciones de batería';
	@override String get batterySubtitle => 'Mantener descargas activas en segundo plano';
	@override String get exactAlarmsTitle => 'Alarmas exactas (Android 12+)';
	@override String get exactAlarmsSubtitle => 'Programar recordatorios de emisión precisos sin retrasos del sistema';
	@override String get storageLegacyTitle => 'Almacenamiento (Android 10 e inferior)';
	@override String get storageLegacySubtitle => 'Guardar descargas en versiones anteriores de Android';
	@override String get manageStorageTitle => 'Administrar almacenamiento externo (Android 11+)';
	@override String get manageStorageSubtitle => 'Guardar descargas en directorios personalizados del dispositivo';
	@override String get permanentlyDeniedNote => 'Si un permiso se deniega permanentemente, tocarlo abrirá los ajustes de la app para otorgarlo manualmente.';
}

// Path: source
class _Translations$source$es extends Translations$source$en {
	_Translations$source$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String settingsTitle({required String name}) => 'Ajustes de ${name}';
	@override String get settingsCfInactive => 'Inactivo (Omisión de Cloudflare integrada activada)';
	@override String get settingsDefault => 'Predeterminado';
	@override String get settingsCfDisableHint => 'Desactiva "Omisión de Cloudflare integrada" para usar un proxy personalizado.';
	@override String get settingsMinOneOption => 'Debe seleccionarse al menos una opción.';
	@override String get noSources => 'No hay fuentes disponibles';
	@override String get switchSource => 'Cambiar fuente';
	@override String get changeSource => 'Cambiar fuente';
	@override String get fixMatch => 'Corregir coincidencia';
	@override String get noMatches => 'No se encontraron coincidencias.';
	@override String get unableOpenWebsite => 'No se puede abrir el sitio web';
	@override String get retrySource => 'Reintentar fuente';
	@override String get searchSource => 'Buscar en la fuente';
	@override String get failedLoadSources => 'No se pudieron cargar las fuentes';
	@override String get selectSource => 'Seleccionar fuente';
	@override String get selectSources => 'Seleccionar fuentes';
	@override String get loadingSources => 'Cargando fuentes...';
	@override String get searchSources => 'Buscar fuentes...';
}

// Path: updates
class _Translations$updates$es extends Translations$updates$en {
	_Translations$updates$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get latestVersion => '¡Estás usando la última versión!';
	@override String get linuxSection => 'Instalación y actualizador de Linux';
	@override String get linuxOpenTitle => 'Abrir gestor de actualizaciones de Linux';
	@override String get linuxOpenSubtitle => 'Instalador interactivo, configuración personalizada de repo/icono y salida en vivo';
	@override String get checkNow => 'Comprobar ahora';
	@override String get checkNowSubtitle => 'Obtener los últimos lanzamientos directamente desde GitHub';
	@override String get checkButton => 'Comprobar';
	@override String get preferences => 'Preferencias';
	@override String get includePrerelease => 'Incluir versiones preliminares';
	@override String get includePrereleaseSubtitle => 'Recibir compilaciones tempranas marcadas como pre-release en GitHub';
	@override String get autoCheck => 'Comprobar automáticamente al iniciar';
	@override String get autoCheckSubtitle => 'Buscar actualizaciones automáticamente al iniciar la aplicación';
	@override String get browseReleases => 'Explorar lanzamientos';
	@override String get browseReleasesSubtitle => 'Toca un lanzamiento para ver el registro de cambios y opciones de descarga';
	@override String get loadFailed => 'Error al cargar los lanzamientos.';
	@override String get noneFound => 'No se encontraron lanzamientos.';
}

// Path: backup
class _Translations$backup$es extends Translations$backup$en {
	_Translations$backup$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get selectAtLeastOne => 'Selecciona al menos una categoría para exportar';
	@override String get saveDialogTitle => 'Guardar copia de seguridad';
	@override String get saved => 'Copia de seguridad guardada';
	@override String exportFailed({required String error}) => 'Error al exportar: ${error}';
	@override String get fileEmpty => 'El archivo de copia de seguridad está vacío';
	@override String get noValidData => 'No se encontraron datos válidos en el archivo';
	@override String invalidFile({required String error}) => 'Archivo de respaldo inválido: ${error}';
	@override String get restoreSection => 'Restaurar';
	@override String get restoreSectionSubtitle => 'Importar datos de un archivo de respaldo exportado previamente';
	@override String get restoreFromFile => 'Restaurar desde archivo';
	@override String get restoreFromFileSubtitle => 'Selecciona un archivo .json para inspeccionar y restaurar';
	@override String get exportSection => 'Exportar';
	@override String get exportSectionSubtitle => 'Elige qué incluir en tu archivo de respaldo';
	@override String localRecordsCount({required String count}) => '${count} registros locales';
	@override String get exporting => 'Exportando…';
	@override String get saveBackup => 'Guardar respaldo';
	@override String get shareBackup => 'Compartir respaldo';
	@override String get importPreviewTitle => 'Vista previa de importación';
	@override String get restoredSuccess => 'Copia de seguridad restaurada correctamente';
	@override String importFailed({required String error}) => 'Error al importar: ${error}';
	@override String get importWarning => 'Al importar se reemplazarán los datos existentes de las categorías seleccionadas.';
	@override String get categoriesSection => 'Categorías';
	@override String get confirmImport => 'Confirmar importación';
	@override String get importing => 'Importando…';
	@override String categoriesSelected({required String count}) => '${count} categorías seleccionadas';
	@override String itemsReplace({required String incoming, required String existing}) => '${incoming} elementos → reemplaza ${existing} existentes';
	@override String itemsCount({required String count}) => '${count} elementos';
}

// Path: download
class _Translations$download$es extends Translations$download$en {
	_Translations$download$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get organizationSection => 'Organización';
	@override String get createSubfolders => 'Crear carpetas de anime';
	@override String get createSubfoldersSubtitle => 'Agrupa los episodios dentro de una carpeta con el nombre del anime';
	@override String get fileNameFormat => 'Formato de nombre de archivo';
	@override String previewFormat({required String preview}) => '↳ Vista previa: ${preview}';
	@override String get networkSection => 'Red e integración';
	@override String get wifiOnly => 'Descargar solo por Wi-Fi';
	@override String get wifiOnlySubtitle => 'Pausar descargas cuando estés conectado a datos móviles';
	@override String get useOneDm => 'Usar gestor externo (1DM)';
	@override String get useOneDmSubtitle => 'Enviar enlaces a apps externas en lugar del motor integrado';
	@override String get oneDmNotInstalled => '1DM no está instalado en tu dispositivo. Gestor de descargas rápido para Android.';
	@override String get whatIsOneDm => '¿Qué es 1DM?';
	@override String get aboutOneDmTitle => 'Acerca de 1DM Downloader';
	@override String get aboutOneDmBody => '1DM es un popular gestor de descargas para Android con hasta 32 conexiones paralelas, descargas en segundo plano y recuperación de errores.\n\nSi está instalado, ShonenX puede enviar las descargas directamente a 1DM.';
	@override String get getOnPlayStore => 'Obtener en Play Store';
	@override String get performanceSection => 'Ajustes de rendimiento';
	@override String get maxQueue => 'Cola máxima (Descargas simultáneas)';
	@override String get maxQueueSubtitle => 'Máximo de descargas activas a la vez';
	@override String get maxSegments => 'Segmentos simultáneos máx. (HLS)';
	@override String get maxSegmentsSubtitle => 'Hilos paralelos para segmentos de transmisión';
	@override String get remuxerPref => 'Preferencia de remuxer HLS';
	@override String get locationChanged => 'Ubicación de descarga cambiada correctamente.';
	@override String get reviewFilesTitle => 'Revisar archivos para mover';
	@override String movingTo({required String path}) => 'Moviendo a:\n${path}';
	@override String selectedOfTotal({required String selected, required String total}) => '${selected} de ${total} seleccionados';
	@override String movedFiles({required String count}) => 'Se movieron ${count} archivos y se actualizó la ubicación.';
	@override String moveSelectedBtn({required String count}) => 'Mover seleccionados (${count}) y cambiar ubicación';
	@override String get changedLocationOnly => 'Ubicación cambiada sin mover los archivos.';
	@override String get changeLocationOnlyBtn => 'Cambiar solo ubicación (No mover nada)';
}

// Path: security
class _Translations$security$es extends Translations$security$en {
	_Translations$security$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get appLockActive => 'El bloqueo de app está activo';
	@override String get appLockDisabled => 'El bloqueo de app está desactivado';
	@override String get protectedPinBio => 'Protegido con PIN y biometría';
	@override String get protectedPin => 'Protegido con PIN de 4 dígitos';
	@override String get setupPinPrompt => 'Configura un PIN para proteger tus datos.';
	@override String get appLockSection => 'Bloqueo de app';
	@override String get enableAppLock => 'Activar bloqueo de app';
	@override String get enableAppLockSubtitle => 'Requerir autenticación para abrir ShonenX';
	@override String get disableAppLock => 'Desactivar bloqueo de app';
	@override String get disableAppLockSubtitle => 'Ingresa tu PIN para desactivar el bloqueo';
	@override String get changePin => 'Cambiar PIN';
	@override String get changePinSubtitle => 'Actualiza tu PIN de seguridad de 4 dígitos';
	@override String get pinUpdated => 'PIN actualizado correctamente';
	@override String get biometricUnlock => 'Desbloqueo biométrico';
	@override String get confirmBiometricsReason => 'Confirma la biometría para activar el desbloqueo';
	@override String get autoPromptBiometrics => 'Solicitar biometría automáticamente';
	@override String get autoPromptBiometricsSubtitle => 'Mostrar aviso inmediatamente al abrir la app';
	@override String get autoLockTimeout => 'Tiempo de bloqueo automático';
	@override String get privacySection => 'Privacidad';
	@override String get incognitoMode => 'Modo incógnito';
	@override String get incognitoSubtitle => 'Pausar historial de reproducción, lectura y seguimiento en la nube';
	@override String get incognitoSheetHeading => 'Visualización y lectura privada';
	@override String get incognitoSheetBody => 'El modo incógnito evita que ShonenX guarde tu progreso, historial o sincronice actividad con tus rastreadores.';
	@override String get incognitoSheetPauseNote => 'El historial y las actualizaciones de rastreadores se pausan hasta desactivarlo.';
	@override String get incognitoSheetFooter => 'Tus cuentas e historial existente permanecen intactos. La sincronización normal se reanuda al desactivarlo.';
	@override String get networkDnsSection => 'Red y DNS';
	@override String get dohTitle => 'DNS sobre HTTPS (DoH)';
	@override String get actionsSection => 'Acciones';
	@override String get lockNow => 'Bloquear app ahora';
	@override String get lockNowSubtitle => 'Bloquea la app al instante para probar la seguridad';
	@override String get resetTitle => 'Restablecer ajustes de seguridad';
	@override String get resetSubtitle => 'Borrar PIN y eliminar preferencias de bloqueo';
	@override String get resetConfirmMessage => 'Esto eliminará tu PIN y desactivará el bloqueo de la app. ¿Estás seguro?';
	@override String get settingsResetSnack => 'Ajustes de seguridad restablecidos';
	@override String get dohSheetHeading => 'Consultas DNS cifradas';
	@override String get dohSheetBody => 'DNS sobre HTTPS (DoH) cifra las consultas de dominio mediante HTTPS para evitar el espionaje y la censura del ISP. Por defecto usa Cloudflare DNS (1.1.1.1).';
	@override String get dohCloudflareNote => '• Cloudflare: DNS rápido y sin registros (1.1.1.1 y 1.0.0.1)';
	@override String get dohGoogleNote => '• Google: Resolvedor global altamente fiable (8.8.8.8 y 8.8.4.4)';
	@override String get dohSystemNote => '• Sistema: Omite DoH y usa el DNS estándar del dispositivo';
	@override String get dnsCacheFlushed => 'Caché DNS vaciada correctamente';
	@override String get testingDns => 'Probando...';
	@override String get testDns => 'Probar resolución DNS';
	@override String get flushDnsCache => 'Vaciar caché DNS';
	@override String get testFailed => 'Prueba fallida';
	@override String resolvedTo({required String addresses}) => 'Resuelto a: ${addresses}';
}

// Path: discord
class _Translations$discord$es extends Translations$discord$en {
	_Translations$discord$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get editIdleTitle => 'Personalizar estado RPC inactivo';
	@override String get activityName => 'Nombre de actividad';
	@override String get detailsSubtitle => 'Detalles / Subtítulo';
	@override String get saveChanges => 'Guardar cambios';
	@override String get disconnectTitle => 'Desconectar cuenta de Discord';
	@override String get disconnectMessage => '¿Seguro que quieres desconectar tu cuenta de Discord? Se eliminará tu token guardado.';
	@override String get disconnectAction => 'Desconectar';
	@override String get userFallback => 'Usuario de Discord';
	@override String get activeSynced => 'Activo y sincronizado';
	@override String get connected => 'Conectado';
	@override String get refreshProfile => 'Actualizar perfil';
	@override String get richPresenceTitle => 'Discord Rich Presence';
	@override String get shareActivity => 'Comparte tu actividad de visualización y lectura';
	@override String get desktopAutoConnectNote => 'En escritorio se conecta automáticamente con la app de Discord. Iniciar sesión con token es opcional (para móvil).';
	@override String get signInButton => 'Iniciar sesión con Discord';
	@override String get presenceControl => 'Control de presencia';
	@override String get enableRpc => 'Activar Discord RPC';
	@override String get enableRpcSubtitle => 'Transmitir actividad de anime y manga';
	@override String get activityBroadcasting => 'Transmisión de actividad';
	@override String get showDetailsActivity => 'Mostrar actividad en pantalla de detalles';
	@override String showDetailsActivitySubtitle({required String title}) => 'Mostrar "Viendo ${title}" al inspeccionar anime/manga';
	@override String get showPlayerActivity => 'Mostrar actividad del reproductor de video';
	@override String get showPlayerActivitySubtitle => 'Mostrar "Viendo Episodio X" al reproducir anime';
	@override String get showReaderActivity => 'Mostrar actividad del lector de manga';
	@override String get showReaderActivitySubtitle => 'Mostrar "Leyendo Capítulo X" al leer manga';
	@override String get presenceCustomization => 'Personalización de presencia';
	@override String get idleActivityStatus => 'Estado de actividad inactiva';
	@override String get showEpisodeNumbers => 'Mostrar números de episodio/capítulo';
	@override String get showEpisodeNumbersSubtitle => 'Incluir el número de episodio o capítulo actual';
	@override String get showProgress => 'Mostrar progreso de visualización/lectura';
	@override String get showProgressSubtitle => 'Mostrar tiempo transcurrido y progreso de páginas';
	@override String get showMediaImages => 'Mostrar imágenes de portada';
	@override String get showMediaImagesSubtitle => 'Mostrar el póster del anime/manga en Discord';
	@override String get showViewButtons => 'Mostrar botones de vista';
	@override String get showViewButtonsSubtitle => 'Añadir un botón a la página de AniList';
}

// Path: extensions
class _Translations$extensions$es extends Translations$extensions$en {
	_Translations$extensions$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get sourcesTitle => 'Fuentes';
	@override String get catalogsSubtitle => 'Extensiones y catálogos';
	@override String get allEngines => 'Todos los motores';
	@override String get allLanguages => 'Todos los idiomas';
	@override String installedCount({required String count}) => 'Instaladas (${count})';
	@override String getExtensionsCount({required String count}) => 'Obtener extensiones (${count})';
	@override String get addonsTooltip => 'Complementos (TorrServer)';
	@override String get testTooltip => 'Probar extensiones';
	@override String get guideTooltip => 'Guía de extensiones';
	@override String get searchHint => 'Buscar extensiones...';
	@override String get manageEngines => 'Gestionar motores';
	@override String get manageRepos => 'Gestionar repos';
	@override String get manageEnginesTitle => 'Gestionar motores de extensiones';
	@override String get manageEnginesDesc => 'Activa o desactiva motores externos de extensiones. Los habilitados aparecerán en tus catálogos junto a las fuentes integradas.';
	@override String get engineMangayomiDesc => 'Motor externo para extensiones de anime y manga';
	@override String get engineAniyomiDesc => 'Motor externo para extensiones de manga y anime';
	@override String get engineCloudStreamDesc => 'Motor externo para extensiones de streaming de video';
	@override String get engineKotatsuDesc => 'Motor externo para extensiones de lectura de manga';
	@override String get engineSoraDesc => 'Motor externo para extensiones de novelas y anime';
	@override String get setupRuntime => 'Configurar entorno de ejecución';
	@override String get filterExtensions => 'Filtrar extensiones';
	@override String get allRepositories => 'Todos los repositorios';
	@override String get addRepository => 'Añadir repositorio';
	@override String get removeRepository => 'Eliminar repositorio';
	@override String get refreshRepository => 'Actualizar repositorio';
	@override String get failedLoad => 'No se pudieron cargar las extensiones';
	@override String get sourceSettings => 'Ajustes de la fuente';
	@override String get updateAll => 'Actualizar todo';
	@override String get installAll => 'Instalar todo';
	@override String get manageExtensions => 'Gestionar extensiones';
	@override String get noInstalled => 'No hay extensiones instaladas';
	@override String get extensionRuntime => 'Entorno de ejecución de extensiones';
	@override String get language => 'IDIOMA';
	@override String get checkForUpdates => 'Buscar actualizaciones';
}

// Path: troubleshoot
class _Translations$troubleshoot$es extends Translations$troubleshoot$en {
	_Translations$troubleshoot$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get intro => 'Usa estas opciones si tienes problemas de reproducción, scrapers congelados, desincronización o ajustes dañados.';
	@override String get storageCacheSection => 'Almacenamiento y caché';
	@override String get cleanIncompleteDownloads => 'Limpiar descargas incompletas';
	@override String cleanIncompleteDownloadsSubtitle({required String count}) => 'Revisar y purgar ${count} tareas sin terminar y archivos temporales';
	@override String get noUnfinishedDownloads => 'No se encontraron descargas sin terminar ni archivos temporales.';
	@override String get reviewUnfinishedTitle => 'Revisar descargas incompletas';
	@override String get reviewUnfinishedDesc => 'Selecciona tareas sin terminar o carpetas temporales para eliminarlas permanentemente.';
	@override String cleanUpBtn({required String count}) => 'Limpiar (${count})';
	@override String cleanedUpSnack({required String count}) => 'Se limpiaron ${count} elemento(s).';
	@override String get clearImageCache => 'Limpiar caché de imágenes y pósters';
	@override String get clearImageCacheSubtitle => 'Purgar miniaturas de portadas y archivos temporales de memoria y disco';
	@override String get imageCachePurged => 'Caché de imágenes purgada de memoria y disco.';
	@override String get flushScraperCache => 'Vaciar caché de scrapers';
	@override String flushScraperCacheSubtitle({required String count}) => 'Borrar ${count} respuestas temporales y enlaces de transmisión';
	@override String get scraperCacheFlushed => 'Caché de scrapers vaciada.';
	@override String get matchingScrapersSection => 'Emparejamiento y scrapers';
	@override String get clearMediaMappings => 'Borrar todas las asignaciones';
	@override String clearMediaMappingsSubtitle({required String count}) => 'Restablecer ${count} fuentes preferidas y coincidencias manuales';
	@override String get clearMediaMappingsNote => 'Soluciona "Episodios no encontrados" tras actualizar extensiones. Fuerza el re-emparejamiento automático.';
	@override String get clearMediaMappingsDialogTitle => '¿Borrar asignaciones de medios?';
	@override String clearMediaMappingsDialogBody({required String count}) => 'Esto borrará ${count} fuentes preferidas y coincidencias manuales guardadas.';
	@override String get libraryNotAffected => 'Tus marcadores, historial y progreso de seguimiento no se verán afectados.';
	@override String get mappingsCleared => 'Asignaciones de medios borradas.';
	@override String get extensionsReposSection => 'Extensiones y repositorios';
	@override String get clearAllReposTitle => 'Borrar todos los repositorios';
	@override String get clearAllReposSubtitle => 'Borrar todas las URLs de repositorios de Aniyomi, Mangayomi, CloudStream, Kotatsu y Sora';
	@override String get clearAllReposDialogTitle => '¿Borrar todos los repositorios?';
	@override String get clearAllReposDialogBody => 'Esto eliminará todas las URLs de repositorios añadidas.\n\nLas extensiones instaladas permanecerán hasta desinstalarlas.';
	@override String get clearAllBtn => 'Borrar todo';
	@override String get allReposCleared => 'Todos los repositorios borrados.';
	@override String get uninstallAllExtTitle => 'Desinstalar todas las extensiones';
	@override String get uninstallAllExtSubtitle => 'Desinstalar todos los plugins en todos los motores para corregir errores';
	@override String get uninstallAllExtDialogTitle => '¿Desinstalar todas las extensiones?';
	@override String get uninstallAllExtDialogBody => 'Esto eliminará todos los plugins instalados.\n\nSoluciona cierres o fuentes rotas por extensiones dañadas.';
	@override String get uninstallAllBtn => 'Desinstalar todo';
	@override String get allExtUninstalled => 'Todas las extensiones desinstaladas.';
	@override String get resetExtCacheTitle => 'Restablecer caché y preferencias de extensiones';
	@override String get resetExtCacheSubtitle => 'Borrar preferencias de fuentes, metadatos en caché y recargar motores';
	@override String get resetExtCacheDialogTitle => '¿Restablecer caché y preferencias?';
	@override String get resetExtCacheDialogBody => 'Esto restablecerá los ajustes de extensiones, preferencias de fuentes y metadatos en caché.';
	@override String get extCacheResetSnack => 'Caché y preferencias de extensiones restablecidas.';
	@override String get syncTrackingSection => 'Sincronización y seguimiento';
	@override String get resetTrackerBridges => 'Restablecer puentes de rastreadores';
	@override String resetTrackerBridgesSubtitle({required String count}) => 'Borrar ${count} emparejamientos en caché de AniList a MAL';
	@override String get clearTrackerBridgesDialogTitle => '¿Borrar puentes de rastreadores?';
	@override String get trackerBridgesCleared => 'Puentes de rastreadores borrados.';
	@override String get authAccountsSection => 'Autenticación y cuentas';
	@override String get resetAuthTitle => 'Restablecer datos de autenticación';
	@override String get resetAuthSubtitle => 'Cerrar sesión y borrar todas las credenciales guardadas';
	@override String get resetAuthDialogTitle => '¿Restablecer datos de autenticación?';
	@override String get resetAuthDialogLead => 'Esto cerrará sesión en todas las cuentas vinculadas y borrará los tokens:';
	@override String get resetAuthDialogList => '• Cuentas de rastreadores (AniList, MyAnimeList, Kitsu, SIMKL)\n• Integración Discord Rich Presence\n• Sesión de Commentum';
	@override String get localDataSafeNote => 'Tus marcadores locales, historial y descargas NO se verán afectados.';
	@override String get resetAuthBtn => 'Restablecer Auth';
	@override String get authClearedSnack => 'Todos los tokens borrados y cuentas desconectadas.';
	@override String get dataMgmtSection => 'Gestión de datos y restablecimiento';
	@override String get clearDataSelectiveTitle => 'Borrar datos de la app (Selectivo)';
	@override String get clearDataSelectiveSubtitle => 'Borrar selectivamente historial, marcadores, cachés, asignaciones o todo';
	@override String get selectCategoriesToPurge => 'Selecciona categorías de datos para purgar:';
	@override String get confirmDataWipeTitle => '¿Confirmar borrado de datos?';
	@override String confirmDataWipeBody({required String count}) => 'Esto eliminará permanentemente las ${count} categorías seleccionadas. No se puede deshacer.';
	@override String get wipeSelectedBtn => 'Borrar seleccionados';
	@override String wipeSelectedCountBtn({required String count}) => 'Borrar seleccionados (${count})';
	@override String purgedCategoriesSnack({required String count}) => 'Se purgaron ${count} categorías de datos seleccionadas.';
	@override String get resetAppSettingsTitle => 'Restablecer ajustes de la app';
	@override String get resetAppSettingsSubtitle => 'Restaurar preferencias de reproductor, interfaz y extensiones sin afectar tus datos';
	@override String get resetAppSettingsDialogTitle => '¿Restablecer ajustes de la app?';
	@override String get resetAppSettingsDialogBody => 'Esto revertirá todos los ajustes de reproductor, tema, extensiones y contenido.\n\nTus marcadores, historial y descargas permanecerán intactos.';
	@override String get resetSettingsBtn => 'Restablecer ajustes';
	@override String get settingsRestoredSnack => 'Ajustes de la app restablecidos.';
	@override String get catHistory => 'Historial de reproducción y lectura';
	@override String catHistorySub({required String count}) => '${count} entradas de historial';
	@override String get catLibrary => 'Biblioteca y marcadores';
	@override String catLibrarySub({required String count}) => '${count} títulos guardados en tu biblioteca';
	@override String get catCache => 'Caché de scrapers y red';
	@override String catCacheSub({required String count}) => '${count} respuestas API y enlaces en caché';
	@override String get catMappings => 'Asignaciones de medios y fuentes';
	@override String catMappingsSub({required String count}) => '${count} fuentes preferidas y coincidencias manuales';
	@override String get catBridges => 'Puentes de rastreadores';
	@override String catBridgesSub({required String count}) => '${count} enlaces de mapeo AniList a MAL';
	@override String get catDownloads => 'Descargas incompletas y archivos temporales';
	@override String catDownloadsSub({required String count}) => '${count} tareas de descarga pendientes y archivos temp';
	@override String catAuthSub({required String count}) => '${count} tokens guardados (AniList, MAL, Kitsu, Discord)';
	@override String get catSettings => 'Preferencias y ajustes de la app';
	@override String get catSettingsSub => 'Restablecer todos los ajustes de reproductor, interfaz y extensiones';
}

// Path: appearance
class _Translations$appearance$es extends Translations$appearance$en {
	_Translations$appearance$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get globalUiTitle => 'Personalización global de interfaz';
	@override String get borderRoundness => 'Redondeo de bordes';
	@override String get borderRoundnessSubtitle => 'Redondeo de esquinas en toda la app';
	@override String get fontScale => 'Escala de fuente';
	@override String get fontScaleSubtitle => 'Escalar tamaño de texto globalmente';
	@override String get widgetScale => 'Escala de widgets';
	@override String get widgetScaleSubtitle => 'Escalar tarjetas y barra de navegación';
	@override String get primaryText => 'Texto principal';
	@override String get secondaryText => 'Texto secundario';
}

// Path: picker
class _Translations$picker$es extends Translations$picker$en {
	_Translations$picker$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get displayOptions => 'Opciones de visualización';
	@override String get cardStylePreset => 'Preajuste de estilo de tarjeta';
	@override String get continueWatchingPreset => 'Preajuste de Seguir viendo';
	@override String get continueReadingPreset => 'Preajuste de Seguir leyendo';
	@override String get ratingsChip => 'Calificaciones';
	@override String get releaseYearChip => 'Año de estreno';
	@override String get wideModeChip => 'Modo ancho';
	@override String get portraitModeChip => 'Modo vertical';
}

// Path: card
class _Translations$card$es extends Translations$card$en {
	_Translations$card$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get styleClassicDesc => 'Diseño clásico de póster con metadatos superpuestos';
	@override String get styleMinimalDesc => 'Tarjeta de póster limpia sin bordes';
	@override String get styleExpressiveDesc => 'Contenedor amplio con insignias llamativas';
	@override String get styleMaterialDesc => 'Estilo de tarjeta Material redondeada';
	@override String get styleCinematicDesc => 'Vista horizontal cinematográfica completa';
	@override String get styleNeonDesc => 'Bordes brillantes con acento vibrante';
	@override String get styleCompactDesc => 'Diseño compacto para alta densidad';
	@override String get styleEditorialDesc => 'Diseño de revista con amplios espacios';
	@override String get styleWideBannerDesc => 'Tarjeta de banner horizontal ancho';
}

// Path: episode
class _Translations$episode$es extends Translations$episode$en {
	_Translations$episode$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get modeTitle => 'Modo de vista de episodios';
	@override String get modePreset => 'Preajuste de vista de episodios';
	@override String get modeClassicDesc => 'Lista detallada con imagen y título del episodio';
	@override String get modeGridDesc => 'Cuadrícula de miniaturas con números de episodio';
	@override String get modeBoxDesc => 'Cajas numeradas compactas — ideal para animes largos';
	@override String get modeCompactDesc => 'Filas de texto limpias sin miniaturas para navegar rápido';
	@override String get modeCoverDesc => 'Tarjetas horizontales anchas con vista previa y detalles';
}

// Path: header
class _Translations$header$es extends Translations$header$en {
	_Translations$header$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get styleTitle => 'Estilo de cabecera de inicio';
	@override String get stylePreset => 'Preajuste de cabecera';
	@override String get styleClassicDesc => 'Avatar y saludo equilibrados';
	@override String get styleMinimalDesc => 'Fila compacta de una línea';
	@override String get styleMaterialDesc => 'Diseño de píldora segmentada';
	@override String get styleProminentDesc => 'Diseño hero expresivo';
	@override String get styleDockedDesc => 'Diseño de TV lado a lado';
}

// Path: presets
class _Translations$presets$es extends Translations$presets$en {
	_Translations$presets$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get galleryTitle => 'Galería de preajustes';
	@override String curatedCount({required String count}) => 'Seleccionados (${count})';
	@override String customCount({required String count}) => 'Personalizados (${count})';
	@override String get builtInHeader => 'TEMAS INTEGRADOS';
	@override String get customHeader => 'TUS TEMAS PERSONALIZADOS';
	@override String loadedSnack({required String name}) => 'Preajuste cargado: ${name}';
	@override String get noCustomTitle => 'Sin preajustes personalizados aún';
	@override String get noCustomSubtitle => 'Usa "Capturar actual" arriba o importa un tema .json de la comunidad.';
	@override String get snapshotCurrent => 'Capturar actual';
	@override String get importJson => 'Importar JSON';
	@override String get exportTheme => 'Exportar';
	@override String get exportPresetTitle => 'Exportar preajuste JSON';
	@override String get exportCurrentTitle => 'Exportar tema actual';
	@override String exportPresetPrompt({required String name}) => 'Personaliza los metadatos antes de exportar "${name}" al portapapeles:';
	@override String get exportCurrentPrompt => 'Personaliza los metadatos antes de exportar tu tema actual al portapapeles:';
	@override String get presetName => 'Nombre del preajuste';
	@override String get authorCreator => 'Autor / Creador';
	@override String get description => 'Descripción';
	@override String get copyJson => 'Copiar JSON';
	@override String copiedSnack({required String name, required String author}) => '¡JSON de "${name}" por ${author} copiado al portapapeles!';
	@override String get importTitle => 'Importar tema (.json)';
	@override String get pasteBelow => 'Pega un código JSON de tema ShonenX abajo:';
	@override String get pasteClipboard => 'Pegar portapapeles';
	@override String get saveOnly => 'Solo guardar';
	@override String get installApply => 'Instalar y aplicar';
	@override String savedNotApplied({required String name}) => '"${name}" guardado en Temas personalizados (sin aplicar).';
	@override String installedApplied({required String name}) => '¡"${name}" instalado y aplicado correctamente!';
	@override String invalidJson({required String error}) => 'Formato JSON inválido: ${error}';
	@override String get snapshotTitle => 'Guardar tema actual';
	@override String get saveSnapshot => 'Guardar captura';
	@override String savedSnapshotSnack({required String name}) => '¡"${name}" guardado en tus preajustes!';
	@override String get exportShareTooltip => 'Exportar / Compartir JSON';
	@override String get deleteTooltip => 'Eliminar preajuste';
}

// Path: subtitle
class _Translations$subtitle$es extends Translations$subtitle$en {
	_Translations$subtitle$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get advancedSettings => 'Ajustes avanzados';
	@override String get customEngineOverlay => 'Superposición de motor personalizado';
	@override String get nativeActiveWarning => 'Subtítulos nativos activos. Algunos ajustes pueden ignorarse.';
	@override String get fontFamily => 'Fuente';
	@override String get sizeScale => 'Escala de tamaño';
	@override String get fontColor => 'Color de fuente';
	@override String get boldText => 'Texto en negrita';
	@override String get lineHeight => 'Altura de línea';
	@override String get outlineColor => 'Color del contorno';
	@override String get outlineSize => 'Tamaño del contorno';
	@override String get shadowColor => 'Color de sombra';
	@override String get shadowBlur => 'Desenfoque de sombra';
	@override String get bottomPadding => 'Margen inferior';
	@override String get bgPadding => 'Relleno de fondo';
	@override String get letterSpacing => 'Espaciado entre letras';
	@override String get wordSpacing => 'Espaciado entre palabras';
	@override String get hexCodeLabel => 'Código Hex (AARRGGBB)';
	@override String get transEnable => 'Activar traducción';
	@override String get transAuto => 'Auto-traducir';
	@override String get transAutoSubtitle => 'Traducir cuando falte el idioma de subtítulos preferido';
	@override String get transStrategy => 'Estrategia';
	@override String get transStrategyBulk => 'En lote (Precargar episodio completo)';
	@override String get transStrategyOnDemand => 'Bajo demanda (Fragmentos en vivo)';
	@override String get transProviderPriority => 'Prioridad de proveedores';
	@override String get transApiKeys => 'Claves API';
	@override String transConfigured({required String detail}) => 'Configurado (${detail})';
	@override String get transSetApiKey => 'Configurar clave API';
	@override String get transSetAuthKey => 'Configurar clave de acceso';
	@override String get transSetApiKeyUrl => 'Configurar clave API y URL';
	@override String get transCalculating => 'Calculando...';
	@override String get transFreeNoKey => 'Gratis (No requiere clave)';
	@override String get transKeyMissing => 'Falta la clave';
	@override String get transApiKeyLabel => 'Clave API';
	@override String get transModelLabel => 'Modelo';
	@override String get transAuthKeyLabel => 'Clave de acceso';
	@override String get transUseDeepLPro => 'Usar DeepL Pro API';
	@override String get transBaseUrlLabel => 'URL base';
	@override String get transDeleteAllConfirm => '¿Eliminar todas las traducciones sin conexión guardadas?';
}

// Path: theme
class _Translations$theme$es extends Translations$theme$en {
	_Translations$theme$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get effectsSurfaceStyling => 'Estilo de superficie';
	@override String get effectsBlendLevel => 'Nivel de mezcla';
	@override String get effectsBlendLevelSubtitle => 'Intensidad de infusión de color';
	@override String get effectsGradientSurfaces => 'Superficies con degradado';
	@override String get effectsDisabledWithPureBlack => 'Desactivado con Negro Puro';
	@override String get effectsGradientSurfacesSubtitle => 'Degradados sutiles en lugar de rellenos planos';
	@override String get effectsGradientShape => 'Forma del degradado';
	@override String get effectsGradientAngle => 'Ángulo del degradado';
	@override String get effectsGradientPalette => 'Paleta del degradado';
	@override String get effectsGradientIntensity => 'Intensidad del degradado';
	@override String get effectsGradientIntensitySubtitle => 'Viveza del color sobre el fondo';
	@override String get effectsTextureSection => 'Textura';
	@override String get effectsNoiseOverlay => 'Superposición de ruido';
	@override String get effectsNoiseOverlaySubtitle => 'Superponer una sutil textura granulada';
	@override String get effectsNoiseIntensity => 'Intensidad de ruido';
	@override String get effectsNoiseIntensitySubtitle => 'Fuerza del grano texturizado';
	@override String get wallpaperCustomTitle => 'Fondo personalizado';
	@override String get wallpaperChangeSubtitle => 'Cambiar imagen de fondo personalizada';
	@override String get wallpaperSelectSubtitle => 'Seleccionar una imagen de fondo personalizada';
	@override String get wallpaperCustomizeTitle => 'Personalizar fondo';
	@override String get wallpaperCustomizeSubtitle => 'Ajustar desenfoque, opacidad, saturación y brillo';
	@override String get wallpaperUseColors => 'Usar colores del fondo';
	@override String get wallpaperUseColorsSubtitle => 'Generar colores del tema desde el fondo';
	@override String get wallpaperRemoveTitle => 'Eliminar fondo';
	@override String get wallpaperRemoveSubtitle => 'Borrar imagen de fondo personalizada';
	@override String get wallpaperApplyBtn => 'Aplicar fondo';
	@override String countThemes({required String count}) => '${count} temas';
	@override String countPalettes({required String count}) => '${count} paletas';
}

// Path: onboarding
class _Translations$onboarding$es extends Translations$onboarding$en {
	_Translations$onboarding$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get skipSetup => 'Omitir configuración';
	@override String get welcomeToShonenX => 'Bienvenido a ShonenX';
	@override String get whatAreYouExploring => '¿QUÉ QUIERES EXPLORAR?';
	@override String get community => 'COMUNIDAD';
	@override String get accentPalette => 'PALETA DE ACENTOS';
	@override String get pureBlackAmoled => 'Negro puro (AMOLED)';
	@override String get browseThemePresets => 'Explorar temas predefinidos';
	@override String get navigationShell => 'Navegación e interfaz';
	@override String get layout => 'DISEÑO';
	@override String get style => 'ESTILO';
	@override String get largeScreenTv => 'PANTALLAS GRANDES Y TV';
	@override String get experimentalTvUi => 'Interfaz de TV experimental';
	@override String get optimizedForTvDesktopLargeDisplays => 'Optimizado para TV, escritorio y pantallas grandes';
	@override String get cardPresentationStyle => 'Estilo de presentación de tarjetas';
	@override String get browse => 'Explorar';
	@override String get homeFeed => 'FEED DE INICIO';
	@override String get libraryRows => 'FILAS DE BIBLIOTECA';
	@override String get homeDiscovery => 'Inicio y descubrimiento';
	@override String get discoveryEngine => 'MOTOR DE DESCUBRIMIENTO';
	@override String get trackerFeeds => 'Feeds de seguimiento';
	@override String get sourceMode => 'Modo de fuentes';
	@override String get syncSources => 'Sincronización y fuentes';
	@override String get extensionsRuntime => 'EXTENSIONES Y ENTORNO';
	@override String get integrationsAlerts => 'Integraciones y alertas';
	@override String get connectedForGatewaySync => 'Conectado para sincronización con la puerta de enlace';
	@override String get autoDetectsRunningDiscordApp => 'Detecta automáticamente la aplicación Discord en ejecución';
	@override String get tokenSignInIsOptionalOnDesktop => 'El inicio de sesión con token es opcional en escritorio.';
	@override String get tokenSignIn => 'Inicio de sesión con token';
	@override String get signInWithDiscordToken => 'Iniciar sesión con token de Discord';
	@override String get presencePrivacy => 'PRIVACIDAD DE PRESENCIA';
	@override String get releaseDownloadAlerts => 'ALERTAS DE ESTRENOS Y DESCARGAS';
	@override String get allowNotifications => 'Permitir notificaciones';
	@override String get exactAlarms => 'Alarmas exactas';
	@override String get youReAllSet => '¡Todo listo!';
	@override String get themeMode => 'MODO DE TEMA';
	@override String get presets => 'PREAJUSTES';
	@override String get trackers => 'RASTREADORES';
	@override String get discordRichPresence => 'DISCORD RICH PRESENCE';
	@override String get discoverStreamReadTrackAnime => 'Descubre, reproduce, lee y sigue anime, manga, novelas, películas y series.';
	@override String get fineTuneThemeModeAccent => 'Ajusta el modo de tema, la paleta de acentos y los ajustes predefinidos a tu gusto.';
	@override String get deepPitchBlackBackgroundsOled => 'Fondos totalmente negros para pantallas OLED';
	@override String get pickPresetCustomizeHowNavigation => 'Elige un ajuste predefinido o personaliza las barras y paneles de navegación de la app.';
	@override String get discoveryRowsLoadDynamicallyActive => 'Las filas de descubrimiento se cargan dinámicamente desde tus extensiones activas.';
	@override String get chooseMetadataEngineToggleWhich => 'Elige el motor de metadatos y las secciones que aparecen en Inicio.';
	@override String get connectTrackingAccountsSetUp => 'Conecta tus cuentas de seguimiento y configura los entornos de extensiones para reproducir y leer.';
	@override String get getNotifiedExactMinuteNew => 'Recibe avisos justo cuando se estrenen nuevos episodios y sigue las descargas en segundo plano.';
	@override String get shonenxNeedsNotificationAccessKeep => 'ShonenX necesita acceso a las notificaciones para mantenerte al día.';
	@override String get allowShonenxSchedulePreciseNotifications => 'Permite que ShonenX programe notificaciones precisas para recordatorios de estrenos.';
	@override String get everythingConfiguredAlwaysFineTune => 'Todo está configurado. Puedes ajustar estas preferencias más tarde en Ajustes.';
}

// Path: calendar
class _Translations$calendar$es extends Translations$calendar$en {
	_Translations$calendar$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get filters => 'FILTROS';
	@override String get next => 'SIGUIENTE';
	@override String get today2 => 'HOY';
	@override String get airing => 'AL AIRE';
	@override String get nextWeek => 'Semana próxima';
	@override String get previousWeek => 'Semana anterior';
	@override String get noReleasesScheduled => 'Sin programaciones';
	@override String get calendarSource => 'Fuente del calendario';
	@override String get airingCalendar => 'Calendario de emisión';
	@override String get thisWeek2 => 'Esta semana';
	@override String get hideAired => 'Ocultar emitidos';
	@override String get failedToLoadSchedule => 'No se pudo cargar el horario';
	@override String get noCompatibleMediaTypes => 'No hay tipos de medios compatibles';
	@override String get searchAnimeRelease => 'Buscar un anime...';
	@override String get nothingMatchesCurrentFiltersDay => 'Nada coincide con tus filtros actuales para este día. Prueba otro día o ajusta los filtros.';
	@override String get chooseAnotherCalendarProviderEnable => 'Elige otro proveedor de calendario o activa un tipo de medio compatible.';
	@override String get countdownNow => 'Ahora';
	@override String get countdownAired => 'Emisión anterior';
	@override String countdownInDays({required Object d}) => 'en ${d} d';
	@override String countdownInHoursMinutes({required Object h, required Object m}) => 'en ${h} h ${m} min';
	@override String countdownInMinutes({required Object m}) => 'en ${m} min';
	@override String countdownMinutesAgo({required Object m}) => 'hace ${m} min';
	@override String countdownHoursAgo({required Object h}) => 'hace ${h} h';
}

// Path: comments
class _Translations$comments$es extends Translations$comments$en {
	_Translations$comments$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get loadMore => 'Cargar más';
	@override String get signIn => 'Iniciar sesión';
}

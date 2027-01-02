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
class TranslationsPt extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsPt({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.pt,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver);

	/// Metadata for the translations of <pt>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	late final TranslationsPt _root = this; // ignore: unused_field

	@override 
	TranslationsPt $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsPt(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$nav$pt nav = _Translations$nav$pt._(_root);
	@override late final _Translations$common$pt common = _Translations$common$pt._(_root);
	@override late final _Translations$home$pt home = _Translations$home$pt._(_root);
	@override late final _Translations$discovery$pt discovery = _Translations$discovery$pt._(_root);
	@override late final _Translations$details$pt details = _Translations$details$pt._(_root);
	@override late final _Translations$player$pt player = _Translations$player$pt._(_root);
	@override late final _Translations$reader$pt reader = _Translations$reader$pt._(_root);
	@override late final _Translations$library$pt library = _Translations$library$pt._(_root);
	@override late final _Translations$tracking$pt tracking = _Translations$tracking$pt._(_root);
	@override late final _Translations$downloads$pt downloads = _Translations$downloads$pt._(_root);
	@override late final _Translations$settings$pt settings = _Translations$settings$pt._(_root);
	@override late final _Translations$tv$pt tv = _Translations$tv$pt._(_root);
	@override late final _Translations$episodes$pt episodes = _Translations$episodes$pt._(_root);
	@override late final _Translations$chapters$pt chapters = _Translations$chapters$pt._(_root);
	@override late final _Translations$results$pt results = _Translations$results$pt._(_root);
	@override late final _Translations$notifications$pt notifications = _Translations$notifications$pt._(_root);
	@override late final _Translations$items$pt items = _Translations$items$pt._(_root);
	@override late final _Translations$history$pt history = _Translations$history$pt._(_root);
	@override late final _Translations$ui$pt ui = _Translations$ui$pt._(_root);
	@override late final _Translations$about$pt about = _Translations$about$pt._(_root);
	@override late final _Translations$addons$pt addons = _Translations$addons$pt._(_root);
	@override late final _Translations$cache$pt cache = _Translations$cache$pt._(_root);
	@override late final _Translations$content$pt content = _Translations$content$pt._(_root);
	@override late final _Translations$permissions$pt permissions = _Translations$permissions$pt._(_root);
	@override late final _Translations$source$pt source = _Translations$source$pt._(_root);
	@override late final _Translations$updates$pt updates = _Translations$updates$pt._(_root);
	@override late final _Translations$backup$pt backup = _Translations$backup$pt._(_root);
	@override late final _Translations$download$pt download = _Translations$download$pt._(_root);
	@override late final _Translations$security$pt security = _Translations$security$pt._(_root);
	@override late final _Translations$discord$pt discord = _Translations$discord$pt._(_root);
	@override late final _Translations$extensions$pt extensions = _Translations$extensions$pt._(_root);
	@override late final _Translations$troubleshoot$pt troubleshoot = _Translations$troubleshoot$pt._(_root);
	@override late final _Translations$appearance$pt appearance = _Translations$appearance$pt._(_root);
	@override late final _Translations$picker$pt picker = _Translations$picker$pt._(_root);
	@override late final _Translations$card$pt card = _Translations$card$pt._(_root);
	@override late final _Translations$episode$pt episode = _Translations$episode$pt._(_root);
	@override late final _Translations$header$pt header = _Translations$header$pt._(_root);
	@override late final _Translations$presets$pt presets = _Translations$presets$pt._(_root);
	@override late final _Translations$subtitle$pt subtitle = _Translations$subtitle$pt._(_root);
	@override late final _Translations$theme$pt theme = _Translations$theme$pt._(_root);
	@override late final _Translations$onboarding$pt onboarding = _Translations$onboarding$pt._(_root);
	@override late final _Translations$calendar$pt calendar = _Translations$calendar$pt._(_root);
	@override late final _Translations$comments$pt comments = _Translations$comments$pt._(_root);
}

// Path: nav
class _Translations$nav$pt extends Translations$nav$en {
	_Translations$nav$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get home => 'Início';
	@override String get search => 'Pesquisar';
	@override String get library => 'Biblioteca';
	@override String get downloads => 'Downloads';
	@override String get settings => 'Configurações';
	@override String get discover => 'Descobrir';
	@override String get barStylePreset => 'Predefinição da barra de navegação';
	@override String get barClassicDesc => 'Contêiner flutuante com desfoque de fundo moderno';
	@override String get barMinimalDesc => 'Estilo dock de vidro flutuante transparente';
	@override String get barFrostedDesc => 'Layout glassmorphism fosco supertranslúcido';
	@override String get barMaterialDesc => 'Cápsulas arredondadas Material You com indicadores';
	@override String get barDockedDesc => 'Layout sólido ponta a ponta fixado na parte inferior';
}

// Path: common
class _Translations$common$pt extends Translations$common$en {
	_Translations$common$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get cancel => 'Cancelar';
	@override String get save => 'Salvar';
	@override String get confirm => 'Confirmar';
	@override String get delete => 'Excluir';
	@override String get retry => 'Tentar novamente';
	@override String get close => 'Fechar';
	@override String get done => 'Concluído';
	@override String get error => 'Erro';
	@override String get loading => 'Carregando...';
	@override String get none => 'Nenhum';
	@override String get unknown => 'Desconhecido';
	@override String get search => 'Pesquisar';
	@override String get filter => 'Filtrar';
	@override String get clear => 'Limpar';
	@override String get back => 'Voltar';
	@override String get apply => 'Aplicar';
	@override String get reset => 'Redefinir';
	@override String get edit => 'Editar';
	@override String get share => 'Compartilhar';
	@override String get copy => 'Copiar';
	@override String get copied => 'Copiado para a área de transferência';
	@override String get refresh => 'Atualizar';
	@override String get success => 'Sucesso';
	@override String get warning => 'Aviso';
	@override String get failed => 'Falhou';
	@override String get remove => 'Remover';
	@override String get all => 'Todos';
	@override String get install => 'Instalar';
	@override String get uninstall => 'Desinstalar';
	@override String get update => 'Atualizar';
	@override String get installed => 'Instalado';
	@override String get enabled => 'Ativado';
	@override String get disabled => 'Desativado';
	@override String get defaultValue => 'Predefinido';
	@override String get selectAll => 'Selecionar tudo';
	@override String get clearAll => 'Limpar tudo';
	@override String get resetFilters => 'Repor filtros';
	@override String get viewAll => 'Ver tudo';
	@override String get moreActions => 'Mais ações';
	@override String get reload => 'Recarregar';
	@override String get openInBrowser => 'Abrir no navegador';
	@override String get forward => 'Avançar';
	@override String get importFile => 'Importar ficheiro';
	@override String get importAction => 'Importar';
	@override String get exportAction => 'Exportar';
	@override String get dismiss => 'Dispensar';
	@override String get signIn => 'Iniciar sessão';
	@override String get next => 'Seguinte';
	@override String get previous => 'Anterior';
	@override String get continueAction => 'Continuar';
	@override String get skip => 'Ignorar';
	@override String get noResults => 'Nenhum resultado encontrado';
	@override String get add => 'Adicionar';
	@override String get more => 'Mais';
	@override String get options => 'Opções';
	@override String get moreOptions => 'Mais opções';
	@override String get manage => 'Gerir';
	@override String get switchAction => 'Mudar';
	@override String get loadMore => 'Carregar mais';
	@override String get resume => 'Retomar';
	@override String get setup => 'Configuração';
	@override String get deleteAll => 'Eliminar tudo';
	@override String get copyUrl => 'Copiar URL';
	@override String get recheck => 'Verificar novamente';
	@override String get clearAllLower => 'Limpar tudo';
	@override String get resetAll => 'Repor tudo';
	@override String get download => 'Descarregar';
	@override String get audio => 'Áudio';
	@override String get details => 'Detalhes';
	@override String get comments => 'Comentários';
	@override String get screenshot => 'Captura de ecrã';
	@override String get logOut => 'Terminar sessão';
	@override String get privacyPolicy => 'Política de privacidade';
	@override String get acceptContinue => 'Aceitar e continuar';
	@override String get notNow => 'Agora não';
	@override String get whyWeNeedThis => 'Por que precisamos disso';
}

// Path: home
class _Translations$home$pt extends Translations$home$en {
	_Translations$home$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get continueWatching => 'Continuar assistindo';
	@override String get continueReading => 'Continuar lendo';
	@override String get trendingAnime => 'Animes em alta';
	@override String get trendingManga => 'Mangás em alta';
	@override String get topRatedAnime => 'Animes mais bem avaliados';
	@override String get topRatedManga => 'Mangás mais bem avaliados';
	@override String get popularAnime => 'Animes populares';
	@override String get popularManga => 'Mangás populares';
	@override String get airingToday => 'Em exibição hoje';
	@override String get recentlyUpdated => 'Atualizados recentemente';
	@override String get recentEpisodes => 'Episódios recentes';
	@override String get recentChapters => 'Capítulos recentes';
	@override String get viewAll => 'Ver tudo';
	@override String get goodMorning => 'Bom dia';
	@override String get goodAfternoon => 'Boa tarde';
	@override String get goodEvening => 'Boa noite';
	@override String get noActiveSections => 'Nenhuma seção ou fonte ativa';
	@override String get settingsTitle => 'Seções da tela inicial';
	@override String get sourceModeActive => 'Modo de descoberta por fonte ativo';
	@override String get sourceModeBannerDesc => 'As extensões suportam apenas um feed Em Alta. Mude para o modo Rastreador para desbloquear categorias personalizadas.';
	@override String continueProgressSubtitle({required String mediaType}) => '${mediaType} • Continuar progresso';
	@override String get autoSource => 'Fonte automática';
	@override String get addSection => 'Adicionar seção';
	@override String get editSection => 'Editar seção';
	@override String get sectionOptions => 'Opções da seção';
	@override String get sectionType => 'Tipo de seção';
	@override String get discoveryFeed => 'Feed de descoberta';
	@override String get continueProgress => 'Continuar progresso';
	@override String get libraryList => 'Lista da biblioteca';
	@override String get allAdded => ' (Tudo adicionado)';
	@override String get alreadyAdded => ' (Já adicionado)';
	@override String get mediaType => 'Tipo de mídia';
	@override String get category => 'Categoria';
	@override String get categoriesLockedHelper => 'As categorias estão fixadas em Em Alta no modo fonte.';
	@override String get listToDisplay => 'Lista para exibir';
	@override String get dataSource => 'Fonte de dados';
	@override String get autoDefault => 'Automático (Padrão)';
	@override String get sectionTitle => 'Título da seção';
	@override String myStatusPrefix({required String status}) => 'Meu ${status}';
}

// Path: discovery
class _Translations$discovery$pt extends Translations$discovery$en {
	_Translations$discovery$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get searchHint => 'Pesquisar animes, mangás, personagens...';
	@override String get noResults => 'Nenhum resultado encontrado';
	@override String get genres => 'Gêneros';
	@override String get seasons => 'Temporadas';
	@override String get year => 'Ano';
	@override String get format => 'Formato';
	@override String get status => 'Status';
	@override String get noSupportedMediaTypes => 'Nenhum tipo de média suportado';
	@override String get enableCompatibleMedia => 'Ative um tipo de média compatível ou altere o fornecedor de descoberta.';
	@override String get failedLoadSearch => 'Não foi possível carregar os resultados da pesquisa';
	@override String get changeMediaType => 'Alterar tipo de média';
	@override String get chooseMediaType => 'Escolher tipo de média';
	@override String get failedLoadResults => 'Não foi possível carregar os resultados';
	@override String get tryDifferentSearch => 'Experimente outro termo de pesquisa ou limpe os filtros ativos.';
	@override String get applyFilters => 'Aplicar filtros';
	@override String get switchSource => 'MUDAR FONTE';
	@override String get categories => 'CATEGORIAS';
}

// Path: details
class _Translations$details$pt extends Translations$details$en {
	_Translations$details$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get episodes => 'Episódios';
	@override String get chapters => 'Capítulos';
	@override String get synopsis => 'Sinopse';
	@override String get genres => 'Gêneros';
	@override String get status => 'Status';
	@override String get airingDate => 'Data de exibição';
	@override String get score => 'Pontuação';
	@override String get rank => 'Classificação';
	@override String get studios => 'Estúdios';
	@override String get author => 'Autor';
	@override String get watchNow => 'Assistir agora';
	@override String get readNow => 'Ler agora';
	@override String get addToLibrary => 'Adicionar à biblioteca';
	@override String get inLibrary => 'Na biblioteca';
	@override String get shareMedia => 'Compartilhar';
	@override String get characters => 'Personagens';
	@override String get staff => 'Equipe';
	@override String get trailers => 'Trailers';
	@override String get relations => 'Relacionados';
	@override String get recommendations => 'Recomendações';
	@override String get noEpisodesFound => 'Nenhum episódio encontrado para esta fonte';
	@override String get noChaptersFound => 'Nenhum capítulo encontrado para esta fonte';
	@override String get about => 'Sobre';
	@override String get discussion => 'Discussão';
	@override String get information => 'Informações';
	@override String get studio => 'Estúdio';
	@override String get duration => 'Duração';
	@override String minutes({required int count}) => '${count} min';
	@override String get volumes => 'Volumes';
	@override String get favorites => 'Favoritos';
	@override String get popularity => 'Popularidade';
	@override String get alternativeTitles => 'Títulos alternativos';
	@override String get tags => 'Tags';
	@override String get externalLinks => 'Links externos';
	@override String get addTracker => 'Adicionar rastreador';
	@override String get manageTrackers => 'Gerenciar rastreadores';
	@override String get syncError => 'Erro de sincronização';
	@override String get manualMatch => 'Correspondência manual';
	@override String get retrySearch => 'Repetir busca';
	@override String get english => 'Inglês';
	@override String get romaji => 'Romaji';
	@override String get native => 'Nativo';
	@override String get synonyms => 'Sinônimos';
	@override String get notReleased => 'Ainda não lançado';
}

// Path: player
class _Translations$player$pt extends Translations$player$en {
	_Translations$player$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get quality => 'Qualidade';
	@override String get server => 'Servidor';
	@override String get speed => 'Velocidade';
	@override String get audioTrack => 'Faixa de áudio';
	@override String get subtitleTrack => 'Legendas';
	@override String get autoPlay => 'Reprodução automática';
	@override String get autoSkipIntro => 'Pular abertura automaticamente';
	@override String get autoSkipOutro => 'Pular encerramento automaticamente';
	@override String get nextEpisode => 'Próximo episódio';
	@override String get previousEpisode => 'Episódio anterior';
	@override String get lockControls => 'Bloquear controles';
	@override String get unlockControls => 'Desbloquear controles';
	@override String get aspectRatio => 'Proporção da tela';
	@override String get fitToScreen => 'Ajustar à tela';
	@override String get playbackError => 'Erro de reprodução';
	@override String get sourceUnavailable => 'Fonte indisponível, tente outro servidor';
	@override String get buffering => 'Armazenando em buffer...';
	@override String get subtitleTranslation => 'Tradução de legendas';
	@override String get subtitleTargetLanguage => 'Idioma de destino';
	@override String get videoEngineSection => 'Motor de vídeo e preferências';
	@override String get mediaKitTitle => 'Media Kit (MPV)';
	@override String get mediaKitSubtitle => 'Motor de reprodução independente com suporte avançado a legendas e shaders';
	@override String get betterPlayerTitle => 'Better Player (ExoPlayer)';
	@override String get betterPlayerSubtitle => 'Motor oficial de renderização de vídeo nativo do Android';
	@override String get playbackDefaultsSection => 'Padrões de reprodução';
	@override String get defaultServerType => 'Tipo de servidor padrão (Sub / Dub)';
	@override String get serverAny => 'Qualquer';
	@override String get defaultVideoQuality => 'Qualidade de vídeo padrão';
	@override String get customOption => 'Personalizado...';
	@override String get customVideoQualityTitle => 'Qualidade de vídeo personalizada';
	@override String get customVideoQualityHint => 'ex.: 4K, 2160p, 1440p, 1080p';
	@override String get defaultAudioLang => 'Idioma de áudio padrão';
	@override String get customAudioLangTitle => 'Idioma de áudio personalizado';
	@override String get customAudioLangHint => 'ex.: jpn, eng, spa, de';
	@override String get defaultSubtitleLang => 'Idioma de legenda padrão';
	@override String get customSubtitleLangTitle => 'Idioma de legenda personalizado';
	@override String get customSubtitleLangHint => 'ex.: eng, spa, ger, ja';
	@override String get autoNextQuickSkipSection => 'Próximo automático e avanço rápido';
	@override String get autoSwitchNextEpisode => 'Alternar automaticamente para o próximo episódio';
	@override String get autoSwitchNextEpisodeSubtitle => 'Carregar o próximo episódio automaticamente quando a contagem ou vídeo terminar';
	@override String get nextEpisodePromptThreshold => 'Limite de aviso do próximo episódio';
	@override String secondsBeforeEnd({required String seconds}) => '${seconds}s antes do fim';
	@override String get showQuickSkip => 'Mostrar botão de avanço rápido';
	@override String get showQuickSkipSubtitle => 'Exibir botão de avanço rápido (+Xs) durante a reprodução';
	@override String get quickSkipDuration => 'Duração do avanço rápido';
	@override String get subtitlesGesturesSection => 'Legendas e gestos';
	@override String get subtitlePreferences => 'Preferências de legenda';
	@override String get subtitlePreferencesSubtitle => 'Personalizar aparência das legendas e motor de renderização';
	@override String get subtitleTranslationSubtitle => 'Configurar provedores de tradução IA, chaves API e auto-tradução';
	@override String get gestureArea => 'Área de gestos';
	@override String get gestureAreaSubtitle => 'Personalizar zonas ativas para volume e brilho';
	@override String get enableGestures => 'Ativar gestos';
	@override String get enableGesturesSubtitle => 'Permitir deslizar para avançar, alterar volume e brilho';
	@override String get swapVolumeBrightness => 'Inverter volume e brilho';
	@override String get swapVolumeBrightnessSubtitle => 'Colocar volume à esquerda e brilho à direita';
	@override String get pipTitle => 'Imagem em imagem';
	@override String get pipBehavior => 'Comportamento de PiP';
	@override String get pauseOnInactive => 'Pausar ao abrir o painel de notificações ou controlo';
	@override String get pauseOnInactiveSubtitle => 'Pausa automaticamente a reprodução ao abrir o painel de notificações ou controlo';
	@override String get playback => 'Reprodução';
	@override String get selectQuality => 'Selecionar qualidade';
	@override String get playbackSpeed => 'Velocidade de reprodução';
	@override String get videoQuality => 'Qualidade de vídeo';
	@override String get playerSettings => 'Definições do leitor';
	@override String get keyboardShortcuts => 'Atalhos de teclado';
	@override String get noServers => 'Nenhum servidor disponível';
}

// Path: reader
class _Translations$reader$pt extends Translations$reader$en {
	_Translations$reader$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get mode => 'Modo de leitura';
	@override String get modeWebtoon => 'Webtoon (vertical contínuo)';
	@override String get modePaged => 'Paginado';
	@override String get modeContinuous => 'Horizontal contínuo';
	@override String get readingDirection => 'Direção de leitura';
	@override String get leftToRight => 'Da esquerda para a direita';
	@override String get rightToLeft => 'Da direita para a esquerda (mangá)';
	@override String get vertical => 'Vertical';
	@override String get backgroundColor => 'Cor de fundo';
	@override String get fitWidth => 'Ajustar à largura';
	@override String get fitHeight => 'Ajustar à altura';
	@override String get zoom => 'Zoom';
	@override String pageNumber({required int current, required int total}) => 'Página ${current} de ${total}';
	@override String get previousChapter => 'Capítulo anterior';
	@override String get nextChapter => 'Próximo capítulo';
	@override String get previousPage => 'Página anterior';
	@override String get nextPage => 'Próxima página';
	@override String get chaptersList => 'Lista de capítulos';
	@override String get settings => 'Configurações do leitor';
	@override String get bgBlack => 'Preto';
	@override String get bgDarkGrey => 'Cinza escuro';
	@override String get bgWhite => 'Branco';
	@override String get pageTransition => 'Transição de página';
	@override String get controlsBehavior => 'Controles e comportamento';
	@override String get miniStatusPill => 'Pílula de status mini';
	@override String get miniStatusPillSubtitle => 'Mostrar número da página e progresso quando os controles estiverem ocultos';
	@override String get tapToTurnPages => 'Toque para virar páginas';
	@override String get tapToTurnPagesSubtitle => 'Toque nas bordas para virar páginas, no centro para mostrar controles';
	@override String get keepScreenAwake => 'Manter tela ligada';
	@override String get keepScreenAwakeSubtitle => 'Impedir que a tela desligue durante a leitura';
	@override String get failedLoadChapters => 'Não foi possível carregar os capítulos';
	@override String get failedLoadPages => 'Não foi possível carregar as páginas';
	@override String get emptyChapter => 'Capítulo vazio';
	@override String get noReadableText => 'Nenhum texto legível encontrado.';
	@override String get autoScroll => 'Deslocamento automático';
	@override String get stopAutoScroll => 'Parar deslocamento automático';
}

// Path: library
class _Translations$library$pt extends Translations$library$en {
	_Translations$library$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get animeTab => 'Animes';
	@override String get mangaTab => 'Mangás';
	@override String get empty => 'Sua biblioteca está vazia';
	@override String get emptyDescription => 'Acompanhe seus animes e mangás favoritos aqui';
	@override String get fromLibrary => 'Da biblioteca';
	@override String get cloud => 'Biblioteca na nuvem';
	@override String get local => 'Biblioteca local';
	@override String get emptyList => 'Lista vazia';
	@override String get failedLoad => 'Não foi possível carregar a biblioteca';
}

// Path: tracking
class _Translations$tracking$pt extends Translations$tracking$en {
	_Translations$tracking$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Sincronização e rastreamento';
	@override String connectedAs({required String username}) => 'Conectado como ${username}';
	@override String get notConnected => 'Não conectado';
	@override String get connectAnilist => 'Conectar AniList';
	@override String get connectMal => 'Conectar MyAnimeList';
	@override String get statusWatching => 'Assistindo';
	@override String get statusReading => 'Lendo';
	@override String get statusCompleted => 'Concluído';
	@override String get statusPlanToWatch => 'Planejo assistir';
	@override String get statusPlanToRead => 'Planejo ler';
	@override String get statusOnHold => 'Em espera';
	@override String get statusDropped => 'Abandonado';
	@override String get updateProgress => 'Atualizar progresso';
	@override String get score => 'Pontuação';
	@override String get syncTitle => 'Rastreamento e sincronização';
	@override String credentialsTitle({required String tracker}) => 'Credenciais do ${tracker}';
	@override String get credentialsBody => 'Forneça seu próprio Client ID e Secret da API. Isso substitui as credenciais padrão.\nDeixe em branco ou clique em Redefinir para usar o padrão.';
	@override String activeRedirectUri({required String mode}) => 'URI de redirecionamento ativa (modo ${mode}):';
	@override String get clientId => 'Client ID';
	@override String get clientSecret => 'Client Secret';
	@override String get leaveEmptyDefault => 'Deixe vazio para padrão';
	@override String credentialsResetSnack({required String tracker}) => 'Credenciais do ${tracker} redefinidas para o padrão';
	@override String get oAuthMethod => 'Método de autenticação OAuth';
	@override String get authAuto => 'Auto';
	@override String get authBrowser => 'Navegador';
	@override String get authWebview => 'WebView';
	@override String get syncThreshold => 'Limite de sincronização';
	@override String syncThresholdSubtitle({required String percent}) => 'Marcar episódio como assistido após ${percent}% da duração';
	@override String get automationSection => 'Automação';
	@override String get autoLink => 'Vincular rastreadores automaticamente';
	@override String get autoLinkSubtitle => 'Criar mapeamentos automaticamente com rastreadores ativos ao encontrar IDs correspondentes';
	@override String get autoLinkSheetHeading => 'Conectar entradas de rastreador automaticamente';
	@override String get autoLinkSheetBody => 'Normalmente você precisa vincular manualmente. Com o Auto-Link ativado, o ShonenX cria mapeamentos automaticamente.';
	@override String get autoLinkSheetHighlight => 'Se uma mídia já estiver na sua biblioteca na nuvem, seu status e progresso aparecerão instantaneamente e serão sincronizados.';
	@override String get bestResultsPrefix => 'Melhores resultados: ';
	@override String get bestResultsBody => 'Use o mesmo serviço para a fonte de descoberta e rastreador principal (ex.: AniList + AniList).';
	@override String get autoLinkFooter => 'Quando desativado, mapeamentos automáticos não serão criados e mídias não vinculadas não sincronizarão.';
	@override String get trackersSection => 'Rastreadores';
	@override String get guest => 'Convidado';
	@override String get primaryBadge => ' (Principal)';
	@override String get loggingIn => 'Entrando...';
	@override String loggedInAs({required String username}) => 'Conectado como ${username}';
	@override String get missingApiCreds => 'Credenciais de API ausentes';
	@override String get notLoggedIn => 'Não conectado';
	@override String get customApiCredsTooltip => 'Credenciais de API personalizadas';
	@override String get addCredentials => 'Adicionar credenciais';
	@override String get login => 'Entrar';
	@override String get manageTrackers => 'Gerenciar rastreadores';
	@override String get refreshProfile => 'Atualizar perfil';
	@override String get saveChanges => 'Salvar alterações';
	@override String get about => 'SOBRE';
}

// Path: downloads
class _Translations$downloads$pt extends Translations$downloads$en {
	_Translations$downloads$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Downloads';
	@override String get active => 'Ativos';
	@override String get completed => 'Concluídos';
	@override String get pauseAll => 'Pausar todos';
	@override String get resumeAll => 'Retomar todos';
	@override String get cancelAll => 'Cancelar todos';
	@override String get noDownloads => 'Nenhum download ainda';
	@override String get deleteConfirm => 'Tem certeza de que deseja excluir este download?';
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count,
		zero: 'Nenhum download',
		one: '1 download',
		other: '${count} downloads',
	);
	@override String get queue => 'Fila';
	@override String get offlineFiles => 'Arquivos offline';
	@override String get queueEmpty => 'A fila está vazia';
	@override String get queueEmptySubtitle => 'Downloads ativos aparecerão aqui';
	@override String get clearCompleted => 'Limpar concluídos';
	@override String get failedLoadQueue => 'Não foi possível carregar a fila de downloads';
	@override String get noFiles => 'Nenhum ficheiro descarregado';
	@override String get noMatchingFiles => 'Nenhum download correspondente';
	@override String get deleteFolder => 'Eliminar pasta';
	@override String get emptyFolder => 'A pasta está vazia';
	@override String get batchDownload => 'Download em lote';
	@override String get downloadChapter => 'Descarregar capítulo';
	@override String get downloadStarted => 'Download iniciado';
	@override String get deleteDownload => 'Eliminar download';
	@override String get downloadedFilesSubtitle => 'Os episódios e capítulos descarregados aparecem aqui.';
	@override String get couldNotLoadFiles => 'Não foi possível carregar os ficheiros descarregados';
}

// Path: settings
class _Translations$settings$pt extends Translations$settings$en {
	_Translations$settings$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Configurações';
	@override String get general => 'Geral';
	@override String get appearance => 'Aparência';
	@override String get appearanceSubtitle => 'Tema, preto puro AMOLED, cores de destaque';
	@override String get player => 'Player';
	@override String get playerSubtitle => 'Gestos, qualidade padrão, pular aberturas';
	@override String get reader => 'Leitor';
	@override String get readerSubtitle => 'Modo de leitura, fundo, escala';
	@override String get extensions => 'Extensões';
	@override String get extensionsSubtitle => 'Módulos externos e fontes nativas';
	@override String get addons => 'Complementos';
	@override String get addonsSubtitle => 'Motores torrent e servidores de streaming';
	@override String get downloads => 'Downloads';
	@override String get downloadsSubtitle => 'Local de download, nomenclatura de arquivos';
	@override String get content => 'Conteúdo';
	@override String get contentSubtitle => 'Filtros de conteúdo, alternar conteúdo 18+';
	@override String get security => 'Segurança e privacidade';
	@override String get securitySubtitle => 'Bloqueio por PIN, biometria, proteção';
	@override String get tracking => 'Rastreamento e contas';
	@override String get trackingSubtitle => 'Conexões com AniList e MyAnimeList';
	@override String get backup => 'Backup e restauração';
	@override String get backupSubtitle => 'Exporte ou importe seus dados';
	@override String get ui => 'Interface do usuário';
	@override String get uiSubtitle => 'Estilos de cards, layouts';
	@override String get home => 'Tela inicial';
	@override String get homeSubtitle => 'Configurações de seções da tela inicial';
	@override String get notifications => 'Notificações';
	@override String get notificationsSubtitle => 'Gerenciar inscrições e lembretes';
	@override String get cache => 'Gerenciador de cache';
	@override String get cacheSubtitle => 'Limpar cache e miniaturas';
	@override String get updates => 'Atualizações';
	@override String get updatesSubtitle => 'Verificar atualizações do aplicativo';
	@override String get about => 'Sobre';
	@override String get aboutSubtitle => 'Versão, desenvolvedor e links';
	@override String get discordRpc => 'Discord Rich Presence';
	@override String get discordRpcSubtitle => 'Enviar status de reprodução para o Discord';
	@override String get troubleshoot => 'Solução de problemas';
	@override String get troubleshootSubtitle => 'Reparar episódios ausentes e links corrompidos';
	@override String get debug => 'Depuração';
	@override String get debugSubtitle => 'Testar notificações e componentes da interface';
	@override String get logs => 'Logs';
	@override String get logsSubtitle => 'Visualizar, copiar e exportar logs do aplicativo';
	@override String get permissions => 'Permissões';
	@override String get permissionsSubtitle => 'Gerenciar permissões do aplicativo';
	@override String get support => 'Suporte';
	@override String get dataSync => 'Dados e sincronização';
	@override String get misc => 'Diversos';
	@override String get integrations => 'Integrações';
	@override String get advanced => 'Avançado';
	@override String get language => 'Idioma';
	@override String get languageSubtitle => 'Selecionar idioma da interface (Português)';
	@override String get systemDefault => 'Padrão do sistema';
	@override String get themeMode => 'Modo de tema';
	@override String get themeSystem => 'Sistema';
	@override String get themeLight => 'Claro';
	@override String get themeDark => 'Escuro';
	@override String get amoled => 'AMOLED (Preto puro)';
	@override String get dynamicColor => 'Cores dinâmicas';
	@override String get accentColor => 'Cor de destaque';
	@override String get uiScaling => 'Escala da interface';
	@override String get roundness => 'Arredondamento de bordas';
	@override String get adultContent => 'Conteúdo adulto (+18)';
	@override String get titleLanguage => 'Idioma de preferência dos títulos';
	@override String get clearCache => 'Limpar cache';
	@override String get cacheCleared => 'Cache limpo com sucesso';
	@override String get checkUpdates => 'Verificar atualizações';
	@override String version({required String version}) => 'Versão ${version}';
	@override String get themes => 'Temas';
	@override String get effects => 'Efeitos';
	@override String get wallpaper => 'Papel de parede';
	@override String get resetDefaults => 'Restaurar padrões';
	@override String get themeResetSuccess => 'Configurações de tema restauradas';
	@override String get mode => 'Modo';
	@override String get display => 'Tela';
	@override String get storage => 'Armazenamento';
	@override String get location => 'Local de download';
	@override String get filters => 'Filtros';
	@override String get safe => 'Seguro';
	@override String get mixed => 'Misto';
	@override String get adultOnly => 'Apenas 18+';
	@override String get links => 'Links';
	@override String get reportIssue => 'Relatar um problema';
	@override String get developer => 'Desenvolvedor';
	@override String get contributors => 'Colaboradores';
	@override String get maxCacheSize => 'Tamanho máximo de cache';
	@override String get clearEntireCache => 'Limpar todo o cache';
	@override String get supportDevelopment => 'Apoiar o desenvolvimento';
	@override String get supportDevelopmentSubtitle => 'Compre-me um café para manter o projeto vivo e sem anúncios!';
	@override String get info => 'Informações';
	@override String get customize => 'Personalizar';
	@override String get advancedSettings => 'Configurações';
	@override String get colorSource => 'Fonte de cor';
	@override String get colorSourceDynamicNote => 'O esquema de cores é gerenciado por Cores dinâmicas.';
	@override String get colorTweaks => 'Ajustes de cor';
	@override String get dynamicColorSubtitle => 'Usa as cores do papel de parede';
	@override String get amoledSubtitle => 'Economiza bateria em telas OLED';
	@override String get amoledDisabledWithWallpaper => 'Desativado enquanto uma imagem de fundo estiver definida';
	@override String get themeVariantTitle => 'Mistura de cores';
	@override String get themeVariantSubtitle => 'Como as cores do sistema são misturadas na paleta';
	@override String get themeStyle => 'Estilo de mistura de cores';
	@override String get swapColors => 'Trocar cores';
	@override String get swapColorsSubtitle => 'Trocar cores primária e secundária';
	@override String get presets => 'Predefinições';
	@override String get themePresetsTitle => 'Predefinições de tema e galeria';
	@override String get themePresetsSubtitle => 'Explore temas e importe/exporte predefinições JSON';
	@override String get exclusiveThemes => 'Temas exclusivos';
	@override String get standardSchemes => 'Esquemas de cores padrão';
	@override String get exclusiveSchemes => 'Esquemas de cores exclusivos';
	@override String get topGeneratedSchemes => 'Melhores esquemas gerados';
	@override String get followSystemLanguage => 'Usar o idioma do sistema';
	@override String translationCoverage({required Object percent, required Object translated, required Object total}) => '${percent}% traduzido · ${translated}/${total}';
	@override String get translationCoverageNote => 'Cobertura dos textos registados da interface. Traduções em falta aparecem em inglês. Alguns ecrãs ainda podem conter texto não traduzido.';
	@override String get immersiveMode => 'Modo imersivo';
	@override String get shellCustomizer => 'Personalizar interface';
	@override String get style => 'ESTILO';
	@override String get layout => 'DISPOSIÇÃO';
	@override String get lineHeight => 'Altura da linha';
}

// Path: tv
class _Translations$tv$pt extends Translations$tv$en {
	_Translations$tv$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get title => 'ShonenX TV';
	@override String get home => 'Início';
	@override String get discover => 'Descobrir';
	@override String get library => 'Biblioteca';
	@override String get settings => 'Configurações';
}

// Path: episodes
class _Translations$episodes$pt extends Translations$episodes$en {
	_Translations$episodes$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count,
		zero: 'Nenhum episódio',
		one: '1 episódio',
		other: '${count} episódios',
	);
}

// Path: chapters
class _Translations$chapters$pt extends Translations$chapters$en {
	_Translations$chapters$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count,
		zero: 'Nenhum capítulo',
		one: '1 capítulo',
		other: '${count} capítulos',
	);
}

// Path: results
class _Translations$results$pt extends Translations$results$en {
	_Translations$results$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count,
		zero: 'Nenhum resultado',
		one: '1 resultado',
		other: '${count} resultados',
	);
}

// Path: notifications
class _Translations$notifications$pt extends Translations$notifications$en {
	_Translations$notifications$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String count({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count,
		zero: 'Nenhuma notificação',
		one: '1 notificação',
		other: '${count} notificações',
	);
	@override String get manageTitle => 'Gerenciar notificações de anime';
	@override String get emptyTitle => 'Nenhuma inscrição ainda';
	@override String get emptySubtitle => 'Você pode ativar notificações para próximos episódios diretamente na página de detalhes do anime.';
	@override String get upcoming => 'Em breve';
	@override String get allSubscriptions => 'Todas as inscrições';
	@override String get followingSeason => 'Seguindo temporada';
	@override String get followingNextEp => 'Seguindo próximo episódio';
	@override String nextReminder({required String time}) => 'Próximo lembrete: ${time}';
}

// Path: items
class _Translations$items$pt extends Translations$items$en {
	_Translations$items$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String selected({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count,
		one: '1 item selecionado',
		other: '${count} itens selecionados',
	);
}

// Path: history
class _Translations$history$pt extends Translations$history$en {
	_Translations$history$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get searchHint => 'Pesquisar histórico...';
	@override String get empty => 'Nenhum histórico encontrado';
	@override String get selectItems => 'Selecionar itens';
	@override String get selectAll => 'Selecionar tudo';
	@override String get deselectAll => 'Desmarcar tudo';
	@override String get pickUpWhereYouLeftOff => 'Continue de onde parou';
	@override String get selectItemsToDelete => 'Selecione itens para excluir';
	@override String get deleteSelected => 'Excluir selecionados';
	@override String get cancelSelection => 'Cancelar seleção';
	@override String deletedCount({required int count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count,
		one: '1 item excluído do histórico',
		other: '${count} itens excluídos do histórico',
	);
	@override String get removed => 'Removido do histórico';
	@override String get openDetails => 'Ver detalhes (sem reproduzir)';
	@override String get failedLoad => 'Não foi possível carregar o histórico';
	@override String get noMatchingItems => 'Nenhum item correspondente no histórico';
}

// Path: ui
class _Translations$ui$pt extends Translations$ui$en {
	_Translations$ui$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get settingsExperimental => 'Experimental';
	@override String get settingsLayoutMotion => 'Layout e movimento';
	@override String get settingsLayoutMotionSubtitle => 'Tamanho global e movimento das folhas — as cores do tema ficam em Aparência';
	@override String get settingsHomeScreen => 'Tela inicial';
	@override String get settingsMediaCards => 'Cartões de mídia';
	@override String get settingsEpisodes => 'Episódios';
	@override String get settingsNavigationBar => 'Barra de navegação';
	@override String get settingsExperimentalTvTitle => 'TV experimental / Nova interface';
	@override String get settingsExperimentalTvSubtitle => 'Uma interface cinematográfica e espacial criada para navegação com D-pad, controle remoto e teclado';
	@override String get settingsSizingTitle => 'Tamanho e cantos';
	@override String get settingsSizingSubtitle => 'Ajuste o raio dos cantos, a escala dos widgets e a escala do texto';
	@override String get settingsSheetPhysicsTitle => 'Física das folhas';
	@override String get settingsSheetPhysicsSubtitle => 'Ajuste a física do movimento das folhas inferiores';
	@override String get settingsSheetPhysicsHammer => 'Martelo';
	@override String get settingsSheetPhysicsSlideUp => 'Deslizar para cima';
	@override String get settingsHeaderStyleTitle => 'Estilo do cabeçalho';
	@override String get settingsHeaderStyleSubtitle => 'Escolha o layout do cabeçalho inicial';
	@override String get settingsCardStyleTitle => 'Estilo do cartão';
	@override String get settingsCardStyleSubtitle => 'Estilo dos cartões de mídia em Início e Descobrir';
	@override String get settingsContinueWatchingTitle => 'Estilo de Continuar assistindo';
	@override String get settingsContinueWatchingSubtitle => 'Estilo dos cartões da linha Continuar assistindo';
	@override String get settingsContinueReadingTitle => 'Estilo de Continuar lendo';
	@override String get settingsContinueReadingSubtitle => 'Estilo dos cartões da linha Continuar lendo';
	@override String get settingsEpisodeViewTitle => 'Layout de episódios / capítulos';
	@override String get settingsEpisodeViewSubtitle => 'Modo de visualização padrão para listas de episódios';
	@override String get settingsNavBarTitle => 'Estilo da barra de navegação';
	@override String get settingsNavBarSubtitle => 'Estilo da barra de navegação inferior';
}

// Path: about
class _Translations$about$pt extends Translations$about$en {
	_Translations$about$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get checkUpdatesSubtitle => 'Configurações de atualização e opções de pré-lançamento';
	@override String get githubSubtitle => 'Código-fonte e lançamentos';
	@override String get discordSubtitle => 'Junte-se à comunidade';
	@override String get reportIssueSubtitle => 'Encontrou um bug? Avise-nos';
	@override String get loadingContributors => 'Carregando colaboradores...';
	@override String get failedContributors => 'Falha ao carregar colaboradores';
	@override String contributionsCount({required String count}) => '${count} contribuições';
}

// Path: addons
class _Translations$addons$pt extends Translations$addons$en {
	_Translations$addons$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get updatesAvailable => 'Atualizações disponíveis para complementos.';
	@override String get upToDate => 'Todos os complementos estão atualizados.';
	@override String checkFailed({required String error}) => 'Falha ao verificar atualizações: ${error}';
	@override String get downloadInProgress => 'Download em andamento...';
	@override String installFailed({required String name, required String error}) => 'Falha ao instalar ${name}: ${error}';
	@override String updateAvailableDialog({required String name}) => 'Uma atualização está disponível para ${name}.';
	@override String installedActiveDialog({required String name}) => '${name} está instalado e ativo.';
	@override String get actionUpdate => 'Atualizar';
	@override String get actionUninstall => 'Desinstalar';
	@override String get actionInstall => 'Instalar';
	@override String get actionInstalled => 'Instalado';
	@override String updateFailed({required String name, required String error}) => 'Falha ao atualizar ${name}: ${error}';
	@override String uninstalled({required String name}) => '${name} desinstalado';
	@override String uninstallFailed({required String name, required String error}) => 'Falha ao desinstalar ${name}: ${error}';
	@override String get availableSection => 'Complementos disponíveis';
	@override String get noneRegistered => 'Nenhum complemento registrado.';
	@override String get maintenanceSection => 'Manutenção';
	@override String get checkUpdatesSubtitle => 'Verificar novas versões dos complementos instalados';
}

// Path: cache
class _Translations$cache$pt extends Translations$cache$en {
	_Translations$cache$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get storageUsage => 'Uso de armazenamento';
	@override String usedOutOf({required String used, required String total}) => '${used} MB usados de ${total}';
	@override String get isarActive => 'Armazenamento de banco de dados Isar ativo';
	@override String get sectionTitle => 'Configurações de cache';
	@override String get enableHttp => 'Ativar cache HTTP';
	@override String get enableHttpSubtitle => 'Armazene respostas de rede em cache para carregar mais rápido e economizar dados.';
	@override String get bypassTitle => 'Ignorar cache (forçar atualização)';
	@override String get bypassSubtitle => 'Força a busca na rede, ignorando os resultados em cache.';
	@override String get globalActions => 'Ações globais';
	@override String get clearEntireSubtitle => 'Excluir todos os arquivos em cache e registros de rede.';
}

// Path: content
class _Translations$content$pt extends Translations$content$en {
	_Translations$content$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get episodeMetadata => 'Metadados de episódios';
	@override String get episodeMetadataProvider => 'Provedor de metadados de episódios';
	@override String get availableProviders => 'Provedores disponíveis';
	@override String get availableProvidersSubtitle => 'Selecione qual provedor enriquece títulos e miniaturas dos episódios.';
	@override String get providerAutoTitle => 'Automático (Recomendado)';
	@override String get providerTenraiSubtitle => 'Títulos oficiais, datas de exibição e miniaturas do MyAnimeList';
	@override String get providerKitsuSubtitle => 'Títulos da comunidade, sinopses e miniaturas de pré-visualização';
	@override String get providerAnizipSubtitle => 'Títulos e sinopses rápidos do AniList / MAL';
	@override String get providerDisabled => 'Desativado';
	@override String get providerDisabledSubtitle => 'Títulos brutos do stream sem metadados externos';
}

// Path: permissions
class _Translations$permissions$pt extends Translations$permissions$en {
	_Translations$permissions$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get systemSection => 'Permissões do sistema';
	@override String get checking => 'Verificando...';
	@override String get granted => 'Concedida';
	@override String get denied => 'Negada';
	@override String get deniedLocked => 'Negada (Bloqueada)';
	@override String get restricted => 'Restrita';
	@override String get notifSubtitle => 'Notificações push e lembretes de lançamento de episódios';
	@override String get batteryTitle => 'Ignorar otimizações de bateria';
	@override String get batterySubtitle => 'Manter downloads ativos em segundo plano';
	@override String get exactAlarmsTitle => 'Alarmes exatos (Android 12+)';
	@override String get exactAlarmsSubtitle => 'Agendar lembretes de exibição precisos sem atrasos do sistema';
	@override String get storageLegacyTitle => 'Armazenamento (Android 10 e inferior)';
	@override String get storageLegacySubtitle => 'Salvar downloads em versões mais antigas do Android';
	@override String get manageStorageTitle => 'Gerenciar armazenamento externo (Android 11+)';
	@override String get manageStorageSubtitle => 'Salvar downloads em diretórios personalizados no dispositivo';
	@override String get permanentlyDeniedNote => 'Se uma permissão for negada permanentemente, tocar nela abrirá as configurações do app para concedê-la manualmente.';
}

// Path: source
class _Translations$source$pt extends Translations$source$en {
	_Translations$source$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String settingsTitle({required String name}) => 'Configurações de ${name}';
	@override String get settingsCfInactive => 'Inativo (Bypass do Cloudflare integrado ativado)';
	@override String get settingsDefault => 'Padrão';
	@override String get settingsCfDisableHint => 'Desative o "Bypass do Cloudflare integrado" para usar um proxy personalizado.';
	@override String get settingsMinOneOption => 'Pelo menos uma opção deve ser selecionada.';
	@override String get noSources => 'Nenhuma fonte disponível';
	@override String get switchSource => 'Mudar fonte';
	@override String get changeSource => 'Alterar fonte';
	@override String get fixMatch => 'Corrigir correspondência';
	@override String get noMatches => 'Nenhuma correspondência encontrada.';
	@override String get unableOpenWebsite => 'Não foi possível abrir o site';
	@override String get retrySource => 'Tentar a fonte novamente';
	@override String get searchSource => 'Pesquisar na fonte';
	@override String get failedLoadSources => 'Não foi possível carregar as fontes';
	@override String get selectSource => 'Selecionar fonte';
	@override String get selectSources => 'Selecionar fontes';
	@override String get loadingSources => 'A carregar fontes...';
	@override String get searchSources => 'Pesquisar fontes...';
}

// Path: updates
class _Translations$updates$pt extends Translations$updates$en {
	_Translations$updates$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get latestVersion => 'Você está usando a versão mais recente!';
	@override String get linuxSection => 'Instalação e atualizador Linux';
	@override String get linuxOpenTitle => 'Abrir gerenciador de atualizações Linux';
	@override String get linuxOpenSubtitle => 'Instalador interativo, config de repo/ícone e saída de terminal ao vivo';
	@override String get checkNow => 'Verificar agora';
	@override String get checkNowSubtitle => 'Buscar os lançamentos mais recentes diretamente do GitHub';
	@override String get checkButton => 'Verificar';
	@override String get preferences => 'Preferências';
	@override String get includePrerelease => 'Incluir pré-lançamentos';
	@override String get includePrereleaseSubtitle => 'Receber compilações antecipadas marcadas como pré-lançamento no GitHub';
	@override String get autoCheck => 'Verificar automaticamente ao iniciar';
	@override String get autoCheckSubtitle => 'Verificar atualizações automaticamente ao iniciar o aplicativo';
	@override String get browseReleases => 'Explorar lançamentos';
	@override String get browseReleasesSubtitle => 'Toque em um lançamento para ver o changelog completo e opções de download';
	@override String get loadFailed => 'Falha ao carregar lançamentos.';
	@override String get noneFound => 'Nenhum lançamento encontrado.';
}

// Path: backup
class _Translations$backup$pt extends Translations$backup$en {
	_Translations$backup$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get selectAtLeastOne => 'Selecione pelo menos uma categoria para exportar';
	@override String get saveDialogTitle => 'Salvar backup';
	@override String get saved => 'Backup salvo';
	@override String exportFailed({required String error}) => 'Falha ao exportar: ${error}';
	@override String get fileEmpty => 'O arquivo de backup está vazio';
	@override String get noValidData => 'Nenhum dado de backup válido encontrado no arquivo';
	@override String invalidFile({required String error}) => 'Arquivo de backup inválido: ${error}';
	@override String get restoreSection => 'Restaurar';
	@override String get restoreSectionSubtitle => 'Importar dados de um arquivo de backup exportado anteriormente';
	@override String get restoreFromFile => 'Restaurar de arquivo';
	@override String get restoreFromFileSubtitle => 'Selecione um arquivo .json para inspecionar e restaurar';
	@override String get exportSection => 'Exportar';
	@override String get exportSectionSubtitle => 'Escolha o que incluir no seu arquivo de backup';
	@override String localRecordsCount({required String count}) => '${count} registros locais';
	@override String get exporting => 'Exportando…';
	@override String get saveBackup => 'Salvar backup';
	@override String get shareBackup => 'Compartilhar backup';
	@override String get importPreviewTitle => 'Prévia da importação';
	@override String get restoredSuccess => 'Backup restaurado com sucesso';
	@override String importFailed({required String error}) => 'Falha ao importar: ${error}';
	@override String get importWarning => 'A importação substituirá os dados existentes das categorias selecionadas.';
	@override String get categoriesSection => 'Categorias';
	@override String get confirmImport => 'Confirmar importação';
	@override String get importing => 'Importando…';
	@override String categoriesSelected({required String count}) => '${count} categorias selecionadas';
	@override String itemsReplace({required String incoming, required String existing}) => '${incoming} itens → substitui ${existing} existentes';
	@override String itemsCount({required String count}) => '${count} itens';
}

// Path: download
class _Translations$download$pt extends Translations$download$en {
	_Translations$download$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get organizationSection => 'Organização';
	@override String get createSubfolders => 'Criar pastas de anime';
	@override String get createSubfoldersSubtitle => 'Agrupa episódios dentro de uma pasta com o título do anime';
	@override String get fileNameFormat => 'Formato do nome do arquivo';
	@override String previewFormat({required String preview}) => '↳ Prévia: ${preview}';
	@override String get networkSection => 'Rede e integração';
	@override String get wifiOnly => 'Baixar apenas via Wi-Fi';
	@override String get wifiOnlySubtitle => 'Pausar downloads quando conectado aos dados móveis';
	@override String get useOneDm => 'Usar gerenciador externo (1DM)';
	@override String get useOneDmSubtitle => 'Enviar links para apps externos em vez do motor integrado';
	@override String get oneDmNotInstalled => 'O 1DM não está instalado no dispositivo. Gerenciador rápido para Android.';
	@override String get whatIsOneDm => 'O que é 1DM?';
	@override String get aboutOneDmTitle => 'Sobre o 1DM Downloader';
	@override String get aboutOneDmBody => 'O 1DM é um gerenciador de downloads para Android com até 32 conexões paralelas, downloads em segundo plano e recuperação de erros.\n\nSe instalado, o ShonenX pode enviar os streams diretamente para o 1DM.';
	@override String get getOnPlayStore => 'Baixar na Play Store';
	@override String get performanceSection => 'Ajustes de desempenho';
	@override String get maxQueue => 'Fila máxima (Downloads simultâneos)';
	@override String get maxQueueSubtitle => 'Máximo de downloads ativos ao mesmo tempo';
	@override String get maxSegments => 'Segmentos simultâneos máx. (HLS)';
	@override String get maxSegmentsSubtitle => 'Threads paralelas para segmentos de stream';
	@override String get remuxerPref => 'Preferência de remuxer HLS';
	@override String get locationChanged => 'Local de download alterado com sucesso.';
	@override String get reviewFilesTitle => 'Revisar arquivos para mover';
	@override String movingTo({required String path}) => 'Movendo para:\n${path}';
	@override String selectedOfTotal({required String selected, required String total}) => '${selected} de ${total} selecionados';
	@override String movedFiles({required String count}) => '${count} arquivos movidos e local atualizado.';
	@override String moveSelectedBtn({required String count}) => 'Mover selecionados (${count}) e alterar local';
	@override String get changedLocationOnly => 'Local alterado sem mover os arquivos.';
	@override String get changeLocationOnlyBtn => 'Alterar apenas o local (Não mover nada)';
}

// Path: security
class _Translations$security$pt extends Translations$security$en {
	_Translations$security$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get appLockActive => 'O bloqueio do app está ativo';
	@override String get appLockDisabled => 'O bloqueio do app está desativado';
	@override String get protectedPinBio => 'Protegido com PIN e biometria';
	@override String get protectedPin => 'Protegido com PIN de 4 dígitos';
	@override String get setupPinPrompt => 'Configure um PIN para proteger seus dados.';
	@override String get appLockSection => 'Bloqueio do app';
	@override String get enableAppLock => 'Ativar bloqueio do app';
	@override String get enableAppLockSubtitle => 'Exigir autenticação para abrir o ShonenX';
	@override String get disableAppLock => 'Desativar bloqueio do app';
	@override String get disableAppLockSubtitle => 'Digite seu PIN para desativar o bloqueio';
	@override String get changePin => 'Alterar PIN';
	@override String get changePinSubtitle => 'Atualize seu PIN de segurança de 4 dígitos';
	@override String get pinUpdated => 'PIN atualizado com sucesso';
	@override String get biometricUnlock => 'Desbloqueio biométrico';
	@override String get confirmBiometricsReason => 'Confirme a biometria para ativar o desbloqueio';
	@override String get autoPromptBiometrics => 'Solicitar biometria automaticamente';
	@override String get autoPromptBiometricsSubtitle => 'Mostrar aviso imediatamente ao abrir o app';
	@override String get autoLockTimeout => 'Tempo limite de bloqueio automático';
	@override String get privacySection => 'Privacidade';
	@override String get incognitoMode => 'Modo anônimo';
	@override String get incognitoSubtitle => 'Pausar histórico de exibição, leitura e rastreamento na nuvem';
	@override String get incognitoSheetHeading => 'Visualização e leitura privada';
	@override String get incognitoSheetBody => 'O modo anônimo impede que o ShonenX salve seu progresso, histórico ou sincronize com seus rastreadores.';
	@override String get incognitoSheetPauseNote => 'O histórico e as atualizações dos rastreadores ficam pausados até desativar.';
	@override String get incognitoSheetFooter => 'Suas contas e histórico existente permanecem intactos. A sincronização normal é retomada ao desativar.';
	@override String get networkDnsSection => 'Rede e DNS';
	@override String get dohTitle => 'DNS over HTTPS (DoH)';
	@override String get actionsSection => 'Ações';
	@override String get lockNow => 'Bloquear app agora';
	@override String get lockNowSubtitle => 'Bloquear o app imediatamente para testar a segurança';
	@override String get resetTitle => 'Redefinir configurações de segurança';
	@override String get resetSubtitle => 'Limpar PIN e remover todas as preferências de bloqueio';
	@override String get resetConfirmMessage => 'Isso removerá seu PIN e desativará o bloqueio do app. Tem certeza?';
	@override String get settingsResetSnack => 'Configurações de segurança redefinidas';
	@override String get dohSheetHeading => 'Consultas DNS criptografadas';
	@override String get dohSheetBody => 'DNS over HTTPS (DoH) criptografa consultas de domínio via HTTPS para evitar espionagem e censura do provedor. Por padrão usa Cloudflare DNS (1.1.1.1).';
	@override String get dohCloudflareNote => '• Cloudflare: DNS rápido e sem registros (1.1.1.1 e 1.0.0.1)';
	@override String get dohGoogleNote => '• Google: Resolvedor global altamente confiável (8.8.8.8 e 8.8.4.4)';
	@override String get dohSystemNote => '• Sistema: Ignora o DoH e usa o DNS padrão do dispositivo';
	@override String get dnsCacheFlushed => 'Cache de DNS limpo com sucesso';
	@override String get testingDns => 'Testando...';
	@override String get testDns => 'Testar resolução DNS';
	@override String get flushDnsCache => 'Limpar cache DNS';
	@override String get testFailed => 'Teste falhou';
	@override String resolvedTo({required String addresses}) => 'Resolvido para: ${addresses}';
}

// Path: discord
class _Translations$discord$pt extends Translations$discord$en {
	_Translations$discord$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get editIdleTitle => 'Personalizar status RPC ocioso';
	@override String get activityName => 'Nome da atividade';
	@override String get detailsSubtitle => 'Detalhes / Subtítulo';
	@override String get saveChanges => 'Salvar alterações';
	@override String get disconnectTitle => 'Desconectar conta do Discord';
	@override String get disconnectMessage => 'Tem certeza que deseja desconectar sua conta do Discord? Seu token salvo será removido.';
	@override String get disconnectAction => 'Desconectar';
	@override String get userFallback => 'Usuário do Discord';
	@override String get activeSynced => 'Ativo e sincronizado';
	@override String get connected => 'Conectado';
	@override String get refreshProfile => 'Atualizar perfil';
	@override String get richPresenceTitle => 'Discord Rich Presence';
	@override String get shareActivity => 'Compartilhe sua atividade de exibição e leitura';
	@override String get desktopAutoConnectNote => 'Usuários de desktop conectam-se automaticamente pelo app Discord. Entrar com token é opcional (para celular).';
	@override String get signInButton => 'Entrar com conta do Discord';
	@override String get presenceControl => 'Controle de presença';
	@override String get enableRpc => 'Ativar Discord RPC';
	@override String get enableRpcSubtitle => 'Transmitir atividade de anime e mangá';
	@override String get activityBroadcasting => 'Transmissão de atividade';
	@override String get showDetailsActivity => 'Mostrar atividade na tela de detalhes';
	@override String showDetailsActivitySubtitle({required String title}) => 'Exibir "Vendo ${title}" ao inspecionar anime/mangá';
	@override String get showPlayerActivity => 'Mostrar atividade do player de vídeo';
	@override String get showPlayerActivitySubtitle => 'Exibir "Assistindo Episódio X" durante a reprodução';
	@override String get showReaderActivity => 'Mostrar atividade do leitor de mangá';
	@override String get showReaderActivitySubtitle => 'Exibir "Lendo Capítulo X" durante a leitura';
	@override String get presenceCustomization => 'Personalização de presença';
	@override String get idleActivityStatus => 'Status de atividade ociosa';
	@override String get showEpisodeNumbers => 'Mostrar números de episódio/capítulo';
	@override String get showEpisodeNumbersSubtitle => 'Incluir o número do episódio ou capítulo atual';
	@override String get showProgress => 'Mostrar progresso de exibição/leitura';
	@override String get showProgressSubtitle => 'Exibir tempo decorrido e progresso de páginas';
	@override String get showMediaImages => 'Mostrar imagens de capa';
	@override String get showMediaImagesSubtitle => 'Exibir o pôster do anime/mangá no Discord';
	@override String get showViewButtons => 'Mostrar botões de visualização';
	@override String get showViewButtonsSubtitle => 'Adicionar um botão clicável para a página do AniList';
}

// Path: extensions
class _Translations$extensions$pt extends Translations$extensions$en {
	_Translations$extensions$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get sourcesTitle => 'Fontes';
	@override String get catalogsSubtitle => 'Extensões e catálogos';
	@override String get allEngines => 'Todos os motores';
	@override String get allLanguages => 'Todos os idiomas';
	@override String installedCount({required String count}) => 'Instaladas (${count})';
	@override String getExtensionsCount({required String count}) => 'Obter extensões (${count})';
	@override String get addonsTooltip => 'Complementos (TorrServer)';
	@override String get testTooltip => 'Testar extensões';
	@override String get guideTooltip => 'Guia de extensões';
	@override String get searchHint => 'Buscar extensões...';
	@override String get manageEngines => 'Gerenciar motores';
	@override String get manageRepos => 'Gerenciar repositórios';
	@override String get manageEnginesTitle => 'Gerenciar motores de extensão';
	@override String get manageEnginesDesc => 'Ative ou desative motores externos de extensão. Os ativados aparecerão em seus catálogos.';
	@override String get engineMangayomiDesc => 'Motor externo para extensões de anime e mangá';
	@override String get engineAniyomiDesc => 'Motor externo para extensões de mangá e anime';
	@override String get engineCloudStreamDesc => 'Motor externo para extensões de streaming de vídeo';
	@override String get engineKotatsuDesc => 'Motor externo para extensões de leitura de mangá';
	@override String get engineSoraDesc => 'Motor externo para extensões de novels e anime';
	@override String get setupRuntime => 'Configurar runtime';
	@override String get filterExtensions => 'Filtrar extensões';
	@override String get allRepositories => 'Todos os repositórios';
	@override String get addRepository => 'Adicionar repositório';
	@override String get removeRepository => 'Remover repositório';
	@override String get refreshRepository => 'Atualizar repositório';
	@override String get failedLoad => 'Não foi possível carregar as extensões';
	@override String get sourceSettings => 'Definições da fonte';
	@override String get updateAll => 'Atualizar tudo';
	@override String get installAll => 'Instalar tudo';
	@override String get manageExtensions => 'Gerir extensões';
	@override String get noInstalled => 'Nenhuma extensão instalada';
	@override String get extensionRuntime => 'Runtime de extensões';
	@override String get language => 'IDIOMA';
	@override String get checkForUpdates => 'Verificar atualizações';
}

// Path: troubleshoot
class _Translations$troubleshoot$pt extends Translations$troubleshoot$en {
	_Translations$troubleshoot$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get intro => 'Use estas opções se enfrentar reprodução quebrada, scrapers travados, rastreamento dessincronizado ou configurações corrompidas.';
	@override String get storageCacheSection => 'Armazenamento e cache';
	@override String get cleanIncompleteDownloads => 'Limpar downloads incompletos';
	@override String cleanIncompleteDownloadsSubtitle({required String count}) => 'Revisar e limpar ${count} tarefas inacabadas e arquivos temporários';
	@override String get noUnfinishedDownloads => 'Nenhum download inacabado ou arquivo temporário encontrado.';
	@override String get reviewUnfinishedTitle => 'Revisar downloads incompletos';
	@override String get reviewUnfinishedDesc => 'Selecione tarefas inacabadas ou pastas temporárias para remover permanentemente.';
	@override String cleanUpBtn({required String count}) => 'Limpar (${count})';
	@override String cleanedUpSnack({required String count}) => '${count} item(ns) limpo(s).';
	@override String get clearImageCache => 'Limpar cache de imagens e pôsteres';
	@override String get clearImageCacheSubtitle => 'Limpar miniaturas de capas e arquivos temporários da memória e disco';
	@override String get imageCachePurged => 'Cache de imagens e pôsteres limpo da memória e disco.';
	@override String get flushScraperCache => 'Limpar cache dos scrapers';
	@override String flushScraperCacheSubtitle({required String count}) => 'Limpar ${count} respostas temporárias e links de stream';
	@override String get scraperCacheFlushed => 'Cache dos scrapers limpo.';
	@override String get matchingScrapersSection => 'Correspondência e scrapers';
	@override String get clearMediaMappings => 'Limpar todos os mapeamentos';
	@override String clearMediaMappingsSubtitle({required String count}) => 'Redefinir ${count} fontes preferidas e correspondências manuais';
	@override String get clearMediaMappingsNote => 'Corrige "Episódios não encontrados" após atualizações de extensões. Força nova correspondência automática.';
	@override String get clearMediaMappingsDialogTitle => 'Limpar mapeamentos de mídia?';
	@override String clearMediaMappingsDialogBody({required String count}) => 'Isso limpará ${count} fontes preferidas e correspondências manuais salvas.';
	@override String get libraryNotAffected => 'Seus favoritos, histórico e progresso de rastreamento não serão afetados.';
	@override String get mappingsCleared => 'Mapeamentos de mídia limpos.';
	@override String get extensionsReposSection => 'Extensões e repositórios';
	@override String get clearAllReposTitle => 'Limpar todos os repositórios';
	@override String get clearAllReposSubtitle => 'Limpar todas as URLs de repositórios do Aniyomi, Mangayomi, CloudStream, Kotatsu e Sora';
	@override String get clearAllReposDialogTitle => 'Limpar todos os repositórios?';
	@override String get clearAllReposDialogBody => 'Isso removerá todas as URLs de repositórios adicionadas.\n\nExtensões instaladas permanecerão até serem desinstaladas.';
	@override String get clearAllBtn => 'Limpar tudo';
	@override String get allReposCleared => 'Todos os repositórios de extensões limpos.';
	@override String get uninstallAllExtTitle => 'Desinstalar todas as extensões';
	@override String get uninstallAllExtSubtitle => 'Desinstalar todos os plugins de extensão em todos os motores';
	@override String get uninstallAllExtDialogTitle => 'Desinstalar todas as extensões?';
	@override String get uninstallAllExtDialogBody => 'Isso removerá todos os plugins instalados.\n\nCorrige travamentos causados por extensões corrompidas.';
	@override String get uninstallAllBtn => 'Desinstalar tudo';
	@override String get allExtUninstalled => 'Todas as extensões desinstaladas.';
	@override String get resetExtCacheTitle => 'Redefinir cache e preferências de extensões';
	@override String get resetExtCacheSubtitle => 'Limpar preferências de fontes, metadados em cache e atualizar motores';
	@override String get resetExtCacheDialogTitle => 'Redefinir cache e preferências?';
	@override String get resetExtCacheDialogBody => 'Isso redefinirá as configurações de extensões, preferências de fontes e metadados em cache.';
	@override String get extCacheResetSnack => 'Cache e preferências de extensões redefinidos.';
	@override String get syncTrackingSection => 'Sincronização e rastreamento';
	@override String get resetTrackerBridges => 'Redefinir pontes de rastreadores';
	@override String resetTrackerBridgesSubtitle({required String count}) => 'Limpar ${count} pareamentos em cache de AniList para MAL';
	@override String get clearTrackerBridgesDialogTitle => 'Limpar pontes de rastreadores?';
	@override String get trackerBridgesCleared => 'Pontes de rastreadores limpas.';
	@override String get authAccountsSection => 'Autenticação e contas';
	@override String get resetAuthTitle => 'Redefinir dados de autenticação';
	@override String get resetAuthSubtitle => 'Sair e apagar todas as credenciais salvas';
	@override String get resetAuthDialogTitle => 'Redefinir dados de autenticação?';
	@override String get resetAuthDialogLead => 'Isso desconectará todas as contas vinculadas e apagará os tokens:';
	@override String get resetAuthDialogList => '• Contas de rastreadores (AniList, MyAnimeList, Kitsu, SIMKL)\n• Integração Discord Rich Presence\n• Sessão do Commentum';
	@override String get localDataSafeNote => 'Seus favoritos locais, histórico e downloads NÃO serão afetados.';
	@override String get resetAuthBtn => 'Redefinir Auth';
	@override String get authClearedSnack => 'Todos os tokens apagados e contas desconectadas.';
	@override String get dataMgmtSection => 'Gerenciamento de dados e redefinição';
	@override String get clearDataSelectiveTitle => 'Limpar dados do app (Seletivo)';
	@override String get clearDataSelectiveSubtitle => 'Limpar seletivamente histórico, favoritos, caches, mapeamentos ou tudo';
	@override String get selectCategoriesToPurge => 'Selecione as categorias de dados para limpar:';
	@override String get confirmDataWipeTitle => 'Confirmar limpeza de dados?';
	@override String confirmDataWipeBody({required String count}) => 'Isso excluirá permanentemente as ${count} categorias selecionadas. Não pode ser desfeito.';
	@override String get wipeSelectedBtn => 'Limpar selecionados';
	@override String wipeSelectedCountBtn({required String count}) => 'Limpar selecionados (${count})';
	@override String purgedCategoriesSnack({required String count}) => '${count} categorias de dados selecionadas limpas.';
	@override String get resetAppSettingsTitle => 'Redefinir configurações do app';
	@override String get resetAppSettingsSubtitle => 'Restaurar preferências de player, interface e extensões sem afetar dados salvos';
	@override String get resetAppSettingsDialogTitle => 'Redefinir configurações do app?';
	@override String get resetAppSettingsDialogBody => 'Isso reverterá todas as configurações de player, tema, extensões e conteúdo.\n\nSeus favoritos, histórico e downloads permanecerão intactos.';
	@override String get resetSettingsBtn => 'Redefinir configurações';
	@override String get settingsRestoredSnack => 'Configurações do app restauradas para o padrão.';
	@override String get catHistory => 'Histórico de exibição e leitura';
	@override String catHistorySub({required String count}) => '${count} entradas no histórico';
	@override String get catLibrary => 'Biblioteca e favoritos';
	@override String catLibrarySub({required String count}) => '${count} títulos salvos na sua biblioteca';
	@override String get catCache => 'Cache de scrapers e rede';
	@override String catCacheSub({required String count}) => '${count} respostas API e links em cache';
	@override String get catMappings => 'Mapeamentos de mídia e fontes';
	@override String catMappingsSub({required String count}) => '${count} fontes preferidas e correspondências manuais';
	@override String get catBridges => 'Pontes de rastreadores';
	@override String catBridgesSub({required String count}) => '${count} links de mapeamento AniList para MAL';
	@override String get catDownloads => 'Downloads incompletos e arquivos temporários';
	@override String catDownloadsSub({required String count}) => '${count} tarefas de download pendentes e arquivos temp';
	@override String catAuthSub({required String count}) => '${count} tokens salvos (AniList, MAL, Kitsu, Discord)';
	@override String get catSettings => 'Preferências e configurações do app';
	@override String get catSettingsSub => 'Redefinir todas as configurações de player, interface e extensões';
}

// Path: appearance
class _Translations$appearance$pt extends Translations$appearance$en {
	_Translations$appearance$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get globalUiTitle => 'Personalização global da interface';
	@override String get borderRoundness => 'Arredondamento de bordas';
	@override String get borderRoundnessSubtitle => 'Arredondamento dos cantos em todo o app';
	@override String get fontScale => 'Escala da fonte';
	@override String get fontScaleSubtitle => 'Dimensionar o tamanho do texto globalmente';
	@override String get widgetScale => 'Escala de widgets';
	@override String get widgetScaleSubtitle => 'Dimensionar cartões de mídia e barra de navegação';
	@override String get primaryText => 'Texto principal';
	@override String get secondaryText => 'Texto secundário';
}

// Path: picker
class _Translations$picker$pt extends Translations$picker$en {
	_Translations$picker$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get displayOptions => 'Opções de exibição';
	@override String get cardStylePreset => 'Predefinição de estilo de cartão';
	@override String get continueWatchingPreset => 'Predefinição de Continuar assistindo';
	@override String get continueReadingPreset => 'Predefinição de Continuar lendo';
	@override String get ratingsChip => 'Avaliações';
	@override String get releaseYearChip => 'Ano de lançamento';
	@override String get wideModeChip => 'Modo amplo';
	@override String get portraitModeChip => 'Modo retrato';
}

// Path: card
class _Translations$card$pt extends Translations$card$en {
	_Translations$card$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get styleClassicDesc => 'Layout clássico de pôster com metadados sobrepostos';
	@override String get styleMinimalDesc => 'Cartão de pôster limpo sem bordas';
	@override String get styleExpressiveDesc => 'Contêiner espaçoso com selos destacados';
	@override String get styleMaterialDesc => 'Estilo de cartão Material arredondado';
	@override String get styleCinematicDesc => 'Visualização paisagem cinematográfica completa';
	@override String get styleNeonDesc => 'Bordas de destaque brilhantes e vibrantes';
	@override String get styleCompactDesc => 'Layout compacto para alta densidade';
	@override String get styleEditorialDesc => 'Design de revista com bastante espaço em branco';
	@override String get styleWideBannerDesc => 'Cartão de banner horizontal largo';
}

// Path: episode
class _Translations$episode$pt extends Translations$episode$en {
	_Translations$episode$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get modeTitle => 'Modo de visualização de episódios';
	@override String get modePreset => 'Predefinição de visualização de episódios';
	@override String get modeClassicDesc => 'Lista detalhada com arte e título do episódio';
	@override String get modeGridDesc => 'Grade de miniaturas com números de episódio';
	@override String get modeBoxDesc => 'Caixas numeradas compactas — ótimo para animes longos';
	@override String get modeCompactDesc => 'Linhas de texto limpas sem miniaturas para navegação rápida';
	@override String get modeCoverDesc => 'Cartões horizontais largos com prévia e detalhes';
}

// Path: header
class _Translations$header$pt extends Translations$header$en {
	_Translations$header$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get styleTitle => 'Estilo do cabeçalho inicial';
	@override String get stylePreset => 'Predefinição de layout do cabeçalho';
	@override String get styleClassicDesc => 'Avatar e saudação equilibrados';
	@override String get styleMinimalDesc => 'Linha única compacta';
	@override String get styleMaterialDesc => 'Layout de pílula segmentada';
	@override String get styleProminentDesc => 'Layout de destaque expressivo';
	@override String get styleDockedDesc => 'Layout de TV lado a lado contínuo';
}

// Path: presets
class _Translations$presets$pt extends Translations$presets$en {
	_Translations$presets$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get galleryTitle => 'Galeria de predefinições';
	@override String curatedCount({required String count}) => 'Selecionados (${count})';
	@override String customCount({required String count}) => 'Personalizados (${count})';
	@override String get builtInHeader => 'TEMAS INTEGRADOS';
	@override String get customHeader => 'SEUS TEMAS PERSONALIZADOS';
	@override String loadedSnack({required String name}) => 'Predefinição carregada: ${name}';
	@override String get noCustomTitle => 'Nenhuma predefinição personalizada ainda';
	@override String get noCustomSubtitle => 'Use "Capturar atual" acima ou importe um tema .json da comunidade.';
	@override String get snapshotCurrent => 'Capturar atual';
	@override String get importJson => 'Importar JSON';
	@override String get exportTheme => 'Exportar';
	@override String get exportPresetTitle => 'Exportar predefinição JSON';
	@override String get exportCurrentTitle => 'Exportar tema atual';
	@override String exportPresetPrompt({required String name}) => 'Personalize os metadados antes de exportar "${name}" para a área de transferência:';
	@override String get exportCurrentPrompt => 'Personalize os metadados antes de exportar seu tema atual:';
	@override String get presetName => 'Nome da predefinição';
	@override String get authorCreator => 'Autor / Criador';
	@override String get description => 'Descrição';
	@override String get copyJson => 'Copiar JSON';
	@override String copiedSnack({required String name, required String author}) => 'JSON de "${name}" por ${author} copiado!';
	@override String get importTitle => 'Importar tema (.json)';
	@override String get pasteBelow => 'Cole um código JSON de tema ShonenX abaixo:';
	@override String get pasteClipboard => 'Colar';
	@override String get saveOnly => 'Apenas salvar';
	@override String get installApply => 'Instalar e aplicar';
	@override String savedNotApplied({required String name}) => '"${name}" salvo em Temas personalizados (não aplicado).';
	@override String installedApplied({required String name}) => '"${name}" instalado e aplicado com sucesso!';
	@override String invalidJson({required String error}) => 'Formato JSON inválido: ${error}';
	@override String get snapshotTitle => 'Capturar tema atual';
	@override String get saveSnapshot => 'Salvar captura';
	@override String savedSnapshotSnack({required String name}) => '"${name}" salvo em suas predefinições!';
	@override String get exportShareTooltip => 'Exportar / Compartilhar JSON';
	@override String get deleteTooltip => 'Excluir predefinição';
}

// Path: subtitle
class _Translations$subtitle$pt extends Translations$subtitle$en {
	_Translations$subtitle$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get advancedSettings => 'Configurações avançadas';
	@override String get customEngineOverlay => 'Sobreposição de motor personalizado';
	@override String get nativeActiveWarning => 'Legendas nativas ativas. Algumas configurações podem ser ignoradas.';
	@override String get fontFamily => 'Fonte';
	@override String get sizeScale => 'Escala de tamanho';
	@override String get fontColor => 'Cor da fonte';
	@override String get boldText => 'Texto em negrito';
	@override String get lineHeight => 'Altura da linha';
	@override String get outlineColor => 'Cor do contorno';
	@override String get outlineSize => 'Tamanho do contorno';
	@override String get shadowColor => 'Cor da sombra';
	@override String get shadowBlur => 'Desfoque da sombra';
	@override String get bottomPadding => 'Espaçamento inferior';
	@override String get bgPadding => 'Preenchimento de fundo';
	@override String get letterSpacing => 'Espaçamento entre letras';
	@override String get wordSpacing => 'Espaçamento entre palavras';
	@override String get hexCodeLabel => 'Código Hex (AARRGGBB)';
	@override String get transEnable => 'Ativar tradução';
	@override String get transAuto => 'Traduzir automaticamente';
	@override String get transAutoSubtitle => 'Traduzir quando o idioma de legenda preferido estiver ausente';
	@override String get transStrategy => 'Estratégia';
	@override String get transStrategyBulk => 'Em lote (Pré-carregar episódio)';
	@override String get transStrategyOnDemand => 'Sob demanda (Partes ao vivo)';
	@override String get transProviderPriority => 'Prioridade de provedores';
	@override String get transApiKeys => 'Chaves API';
	@override String transConfigured({required String detail}) => 'Configurado (${detail})';
	@override String get transSetApiKey => 'Definir chave API';
	@override String get transSetAuthKey => 'Definir chave de autenticação';
	@override String get transSetApiKeyUrl => 'Definir chave API e URL';
	@override String get transCalculating => 'Calculando...';
	@override String get transFreeNoKey => 'Grátis (Sem chave necessária)';
	@override String get transKeyMissing => 'Chave ausente';
	@override String get transApiKeyLabel => 'Chave API';
	@override String get transModelLabel => 'Modelo';
	@override String get transAuthKeyLabel => 'Chave de autenticação';
	@override String get transUseDeepLPro => 'Usar API DeepL Pro';
	@override String get transBaseUrlLabel => 'URL base';
	@override String get transDeleteAllConfirm => 'Excluir todas as traduções offline salvas?';
}

// Path: theme
class _Translations$theme$pt extends Translations$theme$en {
	_Translations$theme$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get effectsSurfaceStyling => 'Estilo de superfície';
	@override String get effectsBlendLevel => 'Nível de mistura';
	@override String get effectsBlendLevelSubtitle => 'Intensidade da infusão de cor';
	@override String get effectsGradientSurfaces => 'Superfícies com gradiente';
	@override String get effectsDisabledWithPureBlack => 'Desativado com Preto Puro';
	@override String get effectsGradientSurfacesSubtitle => 'Gradientes sutis em vez de preenchimentos planos';
	@override String get effectsGradientShape => 'Forma do gradiente';
	@override String get effectsGradientAngle => 'Ângulo do gradiente';
	@override String get effectsGradientPalette => 'Paleta do gradiente';
	@override String get effectsGradientIntensity => 'Intensidade do gradiente';
	@override String get effectsGradientIntensitySubtitle => 'Vivacidade da cor sobre o fundo';
	@override String get effectsTextureSection => 'Textura';
	@override String get effectsNoiseOverlay => 'Sobreposição de ruído';
	@override String get effectsNoiseOverlaySubtitle => 'Sobrepor uma grade de granulação sutil';
	@override String get effectsNoiseIntensity => 'Intensidade do ruído';
	@override String get effectsNoiseIntensitySubtitle => 'Força da granulação';
	@override String get wallpaperCustomTitle => 'Papel de parede personalizado';
	@override String get wallpaperChangeSubtitle => 'Alterar imagem de fundo personalizada';
	@override String get wallpaperSelectSubtitle => 'Selecionar uma imagem de fundo personalizada';
	@override String get wallpaperCustomizeTitle => 'Personalizar papel de parede';
	@override String get wallpaperCustomizeSubtitle => 'Ajustar desfoque, opacidade, saturação e brilho';
	@override String get wallpaperUseColors => 'Usar cores do papel de parede';
	@override String get wallpaperUseColorsSubtitle => 'Gerar cores do tema a partir do papel de parede';
	@override String get wallpaperRemoveTitle => 'Remover papel de parede';
	@override String get wallpaperRemoveSubtitle => 'Limpar imagem de fundo personalizada';
	@override String get wallpaperApplyBtn => 'Aplicar papel de parede';
	@override String countThemes({required String count}) => '${count} temas';
	@override String countPalettes({required String count}) => '${count} paletas';
}

// Path: onboarding
class _Translations$onboarding$pt extends Translations$onboarding$en {
	_Translations$onboarding$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get skipSetup => 'Ignorar configuração';
	@override String get welcomeToShonenX => 'Bem-vindo ao ShonenX';
	@override String get whatAreYouExploring => 'O QUE QUER EXPLORAR?';
	@override String get community => 'COMUNIDADE';
	@override String get accentPalette => 'PALETA DE DESTAQUE';
	@override String get pureBlackAmoled => 'Preto puro (AMOLED)';
	@override String get browseThemePresets => 'Explorar temas predefinidos';
	@override String get navigationShell => 'Navegação e interface';
	@override String get layout => 'DISPOSIÇÃO';
	@override String get style => 'ESTILO';
	@override String get largeScreenTv => 'ECRÃS GRANDES E TV';
	@override String get experimentalTvUi => 'Interface de TV experimental';
	@override String get optimizedForTvDesktopLargeDisplays => 'Otimizado para TV, computador e ecrãs grandes';
	@override String get cardPresentationStyle => 'Estilo de apresentação dos cartões';
	@override String get browse => 'Explorar';
	@override String get homeFeed => 'FEED INICIAL';
	@override String get libraryRows => 'LINHAS DA BIBLIOTECA';
	@override String get homeDiscovery => 'Início e descoberta';
	@override String get discoveryEngine => 'MOTOR DE DESCOBERTA';
	@override String get trackerFeeds => 'Feeds de acompanhamento';
	@override String get sourceMode => 'Modo de fonte';
	@override String get syncSources => 'Sincronização e fontes';
	@override String get extensionsRuntime => 'EXTENSÕES E RUNTIME';
	@override String get integrationsAlerts => 'Integrações e alertas';
	@override String get connectedForGatewaySync => 'Ligado para sincronização via gateway';
	@override String get autoDetectsRunningDiscordApp => 'Deteta automaticamente a aplicação Discord em execução';
	@override String get tokenSignInIsOptionalOnDesktop => 'O início de sessão com token é opcional no computador.';
	@override String get tokenSignIn => 'Iniciar sessão com token';
	@override String get signInWithDiscordToken => 'Iniciar sessão com token Discord';
	@override String get presencePrivacy => 'PRIVACIDADE DE PRESENÇA';
	@override String get releaseDownloadAlerts => 'ALERTAS DE ESTREIAS E DOWNLOADS';
	@override String get allowNotifications => 'Permitir notificações';
	@override String get exactAlarms => 'Alarmes exatos';
	@override String get youReAllSet => 'Está tudo pronto';
	@override String get themeMode => 'MODO DE TEMA';
	@override String get presets => 'PREDEFINIÇÕES';
	@override String get trackers => 'RASTREADORES';
	@override String get discordRichPresence => 'DISCORD RICH PRESENCE';
	@override String get discoverStreamReadTrackAnime => 'Descubra, veja, leia e acompanhe anime, manga, romances, filmes e séries.';
	@override String get fineTuneThemeModeAccent => 'Ajuste o modo de tema, a paleta de destaque e os temas predefinidos ao seu gosto.';
	@override String get deepPitchBlackBackgroundsOled => 'Fundos totalmente pretos para ecrãs OLED';
	@override String get pickPresetCustomizeHowNavigation => 'Escolha uma predefinição ou personalize as barras de navegação da aplicação.';
	@override String get discoveryRowsLoadDynamicallyActive => 'As linhas de descoberta são carregadas dinamicamente das extensões ativas.';
	@override String get chooseMetadataEngineToggleWhich => 'Escolha o motor de metadados e as secções apresentadas no feed inicial.';
	@override String get connectTrackingAccountsSetUp => 'Ligue as contas de acompanhamento e configure os ambientes de extensões para ver e ler.';
	@override String get getNotifiedExactMinuteNew => 'Receba notificações quando estrearem novos episódios e acompanhe downloads em segundo plano.';
	@override String get shonenxNeedsNotificationAccessKeep => 'O ShonenX precisa de acesso às notificações para o manter informado.';
	@override String get allowShonenxSchedulePreciseNotifications => 'Permita ao ShonenX agendar notificações precisas para lembretes de estreias.';
	@override String get everythingConfiguredAlwaysFineTune => 'Está tudo configurado. Pode ajustar estas preferências mais tarde nas definições.';
}

// Path: calendar
class _Translations$calendar$pt extends Translations$calendar$en {
	_Translations$calendar$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get filters => 'FILTROS';
	@override String get next => 'SEGUINTE';
	@override String get today2 => 'HOJE';
	@override String get airing => 'NO AR';
	@override String get nextWeek => 'Próxima semana';
	@override String get previousWeek => 'Semana anterior';
	@override String get noReleasesScheduled => 'Sem lançamentos agendados';
	@override String get calendarSource => 'Fonte do calendário';
	@override String get airingCalendar => 'Calendário de exibição';
	@override String get thisWeek2 => 'Esta semana';
	@override String get hideAired => 'Ocultar exibidos';
	@override String get failedToLoadSchedule => 'Falha ao carregar a programação';
	@override String get noCompatibleMediaTypes => 'Nenhum tipo de mídia compatível';
	@override String get searchAnimeRelease => 'Buscar lançamento de anime...';
	@override String get nothingMatchesCurrentFiltersDay => 'Nada corresponde aos seus filtros atuais para este dia. Tente outro dia ou ajuste os filtros.';
	@override String get chooseAnotherCalendarProviderEnable => 'Escolha outro provedor de calendário ou ative um tipo de mídia suportado.';
	@override String get countdownNow => 'Agora';
	@override String get countdownAired => 'Exibido antes';
	@override String countdownInDays({required Object d}) => 'em ${d} d';
	@override String countdownInHoursMinutes({required Object h, required Object m}) => 'em ${h} h ${m} min';
	@override String countdownInMinutes({required Object m}) => 'em ${m} min';
	@override String countdownMinutesAgo({required Object m}) => 'há ${m} min';
	@override String countdownHoursAgo({required Object h}) => 'há ${h} h';
}

// Path: comments
class _Translations$comments$pt extends Translations$comments$en {
	_Translations$comments$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get loadMore => 'Carregar mais';
	@override String get signIn => 'Iniciar sessão';
}

import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/discovery/domain/source_media_type_preferences.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:shonenx/shared/widgets/selection_card_group.dart';

class SourceMediaTypeGate extends ConsumerStatefulWidget {
  const SourceMediaTypeGate({
    super.key,
    required this.media,
    required this.builder,
  });

  final UnifiedMedia media;
  final Widget Function(UnifiedMedia media, VoidCallback onChangeType) builder;

  @override
  ConsumerState<SourceMediaTypeGate> createState() =>
      _SourceMediaTypeGateState();
}

class _SourceMediaTypeGateState extends ConsumerState<SourceMediaTypeGate> {
  MediaType? _pendingType;
  MediaType? _selectedType;

  String get _sourceId {
    final origin = widget.media.detailsRef;
    return origin != null && origin.engineId != null
        ? '${origin.engineId}:${origin.provider}'
        : widget.media.sourceId!;
  }
  String get _mediaId => widget.media.providerId ?? widget.media.id;

  @override
  void initState() {
    super.initState();
    final savedType = readSourceMediaType(
      ref.read(sharedPreferencesProvider),
      _sourceId,
      _mediaId,
    );
    if (savedType?.contentCategory == widget.media.type.contentCategory) {
      _selectedType = savedType;
    }
  }

  Future<void> _select(MediaType type) async {
    if (_pendingType != null || type == _selectedType) return;
    setState(() => _pendingType = type);
    var saved = false;
    try {
      saved = await saveSourceMediaType(
        ref.read(sharedPreferencesProvider),
        _sourceId,
        _mediaId,
        type,
      );
    } on PlatformException {
      // The selection still applies to this visit if storage is unavailable.
    }
    if (!mounted) return;
    setState(() {
      _pendingType = null;
      _selectedType = type;
    });
    if (!saved) AppSnackbar.info(context, 'Could not remember the media type.');
  }

  Future<void> _changeType() async {
    if (_pendingType != null) return;
    final type = await AppSheet.show<MediaType>(
      context: context,
      title: context.t.discovery.changeMediaType,
      subtitle: widget.media.title.getPreferedTitle,
      child: SingleChildScrollView(
        child: Builder(
          builder: (context) => _MediaTypeOptions(
            mediaType: widget.media.type,
            selectedType: _selectedType,
            subtitle: 'Future downloads use the new folder.',
            onSelected: (type) => Navigator.of(context).pop(type),
          ),
        ),
      ),
    );
    if (mounted && type != null) await _select(type);
  }

  @override
  Widget build(BuildContext context) {
    final media = widget.media;
    final selected = _selectedType;
    if (selected != null) {
      return widget.builder(media.withType(selected), _changeType);
    }
    final theme = Theme.of(context);

    return AppScaffold(
      title: context.t.discovery.chooseMediaType,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(24),
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
                child: Text(
                  media.title.getPreferedTitle,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _MediaTypeOptions(
                mediaType: media.type,
                selectedType: _pendingType,
                subtitle: 'Choose which folder to use for downloads.',
                onSelected: _pendingType == null ? _select : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MediaTypeOptions extends StatelessWidget {
  const _MediaTypeOptions({
    required this.mediaType,
    required this.selectedType,
    required this.subtitle,
    required this.onSelected,
  });

  final MediaType mediaType;
  final MediaType? selectedType;
  final String subtitle;
  final ValueChanged<MediaType>? onSelected;

  @override
  Widget build(BuildContext context) {
    final options = MediaType.values
        .where((type) => type.contentCategory == mediaType.contentCategory)
        .toList();
    final colors = Theme.of(context).colorScheme;
    final select = onSelected;

    return SelectionCardGroup(
      subtitle: subtitle,
      children: [
        for (final (index, type) in options.indexed)
          SelectionCardTile(
            title: type.displayName,
            leading: Icon(
              switch (type) {
                MediaType.ANIME => Icons.temple_buddhist_outlined,
                MediaType.MANGA => Icons.library_books_outlined,
                MediaType.NOVEL => Icons.menu_book_outlined,
                MediaType.TV => Icons.tv_outlined,
                MediaType.MOVIE => Icons.local_movies_outlined,
              },
              size: 20,
              color: type == selectedType
                  ? colors.primary
                  : colors.onSurfaceVariant,
            ),
            isSelected: type == selectedType,
            showDivider: index < options.length - 1,
            onTap: select == null ? null : () => select(type),
          ),
      ],
    );
  }
}

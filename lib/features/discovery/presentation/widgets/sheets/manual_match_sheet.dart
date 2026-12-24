import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/features/discovery/presentation/widgets/sheets/manual_match_search_mixin.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shonenx/features/discovery/domain/media_args.dart';
import 'package:shonenx/features/discovery/providers/media_preference_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/manual_match_list.dart';
import 'package:shonenx/source_engine/utils/media_type_extensions.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';

import 'package:shonenx/shared/widgets/app_text_field.dart';

class ManualMatchSheet extends ConsumerStatefulWidget {
  final String mediaTitle;
  final MediaType type;
  final MediaArgs? matchArgs;

  const ManualMatchSheet({
    super.key,
    required this.mediaTitle,
    required this.type,
    this.matchArgs,
  });

  @override
  ConsumerState<ManualMatchSheet> createState() => _ManualMatchSheetState();
}

class _ManualMatchSheetState extends ConsumerState<ManualMatchSheet>
    with ManualMatchSearchMixin {
  late TextEditingController _controller;

  MediaArgs get _effectiveArgs =>
      widget.matchArgs ??
      MediaArgs.fromTitle(widget.mediaTitle, type: widget.type);

  @override
  MediaArgs get searchPreferenceArgs => _effectiveArgs;

  @override
  MediaType get searchMediaType => widget.type;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.mediaTitle);
    performSearch(widget.mediaTitle);
  }

  @override
  void dispose() {
    disposeSearch();
    _controller.dispose();
    super.dispose();
  }

  void _onSelect(UnifiedMedia result) {
    final args = _effectiveArgs;

    ref
        .read(mediaPreferenceProvider(args).notifier)
        .setManualMatch(result.id, result.title.getPreferedTitle);

    context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return AppSheet(
      title: context.t.details.manualMatch,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            controller: _controller,
            decoration: InputDecoration(
              labelText: widget.type.usesAnimeSources
                  ? 'Search Anime'
                  : 'Search Manga / Novel',
              border: const OutlineInputBorder(),
              suffixIcon: isSearching
                  ? const Padding(
                      padding: EdgeInsets.all(12.0),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: AppProgressIndicator(
                          type: AppProgressType.circular,
                          strokeWidth: 2,
                        ),
                      ),
                    )
                  : AppIconButton(
                      icon: const Icon(Icons.search_rounded),
                      tooltip: context.t.common.search,
                      onPressed: () => performSearch(_controller.text),
                    ),
            ),
            onChanged: onSearchChanged,
            onSubmitted: performSearch,
          ),
          const SizedBox(height: 16),
          Flexible(
            child: ManualMatchList(
              results: searchResults,
              isLoading: isSearching,
              onMatchSelected: (result) => _onSelect(result),
            ),
          ),
        ],
      ),
    );
  }
}

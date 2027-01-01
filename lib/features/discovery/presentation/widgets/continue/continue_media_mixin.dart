import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/discovery/presentation/widgets/cards/media_actions.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/history/presentation/widgets/fix_source_sheet.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';

mixin ContinueMediaMixin<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  bool isLoading = false;

  void setLoading(bool loading) {
    if (!mounted || isLoading == loading) return;
    setState(() => isLoading = loading);
  }

  Future<void> handleResumeMedia({
    required Future<void> Function() resolveAndPlay,
    required MediaType mediaType,
    required String mediaTitle,
    required FutureProvider<List<SourceInfo>> availableSourcesProvider,
  }) async {
    if (isLoading) return;

    setLoading(true);

    try {
      await resolveAndPlay();
    } catch (e) {
      if (!mounted) return;
      _showSourceError(
        error: e,
        mediaType: mediaType,
        mediaTitle: mediaTitle,
        availableSourcesProvider: availableSourcesProvider,
        onResumeRetry: resolveAndPlay,
      );
    } finally {
      setLoading(false);
    }
  }

  Future<void> _showSourceError({
    required Object error,
    required MediaType mediaType,
    required String mediaTitle,
    required FutureProvider<List<SourceInfo>> availableSourcesProvider,
    required Future<void> Function() onResumeRetry,
  }) async {
    final result = await AppSheet.showContent<bool>(
      context: context,
      useRootNavigator: true,
      builder: (_) => FixSourceSheet(mediaTitle: mediaTitle, type: mediaType),
    );

    if (result == true && mounted) {
      await handleResumeMedia(
        resolveAndPlay: onResumeRetry,
        mediaType: mediaType,
        mediaTitle: mediaTitle,
        availableSourcesProvider: availableSourcesProvider,
      );
    }
  }

  Future<void> showItemContextMenu({
    required Offset position,
    required MediaType mediaType,
    required String mediaTitle,
    required Future<void> Function() onRemoveHistory,
    VoidCallback? onViewDetails,
  }) async {
    await showMediaActions(
      context,
      title: mediaTitle,
      position: position,
      actions: [
        if (onViewDetails != null)
          (
            label: context.t.common.details,
            icon: Icons.info_outline,
            run: () async => onViewDetails(),
          ),
        (
          label: context.t.history.reSelectSource,
          icon: Icons.build_circle_outlined,
          run: () async {
            final result = await AppSheet.showContent<bool>(
              context: context,
              useRootNavigator: true,
              builder: (_) => FixSourceSheet(
                mediaTitle: mediaTitle,
                type: mediaType,
              ),
            );
            if (result == true && mounted) {
              AppSnackbar.success(context, context.t.common.success);
            }
          },
        ),
        (
          label: context.t.common.remove,
          icon: Icons.delete_outline,
          run: () async {
            await onRemoveHistory();
            if (mounted) {
              AppSnackbar.success(context, context.t.history.removed);
            }
          },
        ),
      ],
    );
  }
}

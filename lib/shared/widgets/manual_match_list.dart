import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/models/unified_media.dart';

class ManualMatchList extends StatelessWidget {
  final List<UnifiedMedia>? results;
  final bool isLoading;
  final void Function(UnifiedMedia result) onMatchSelected;

  const ManualMatchList({
    super.key,
    required this.results,
    required this.isLoading,
    required this.onMatchSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (results != null && results!.isEmpty && !isLoading) {
      return Padding(
        padding: EdgeInsets.all(16.0),
        child: Center(child: Text(context.t.source.noMatchesFound)),
      );
    }

    if (results != null && results!.isNotEmpty) {
      return ListView.separated(
        shrinkWrap: true,
        itemCount: results!.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final result = results![index];

          return ListTile(
            contentPadding: EdgeInsets.zero,
            leading: result.cover != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: SmartImage(
                      imageUrl: result.cover!,
                      width: 40,
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                  )
                : const SizedBox(
                    width: 40,
                    height: 60,
                    child: Icon(Icons.movie_creation_outlined),
                  ),
            title: Text(
              result.title.getPreferedTitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            trailing: FilledButton.tonal(
              onPressed: () => onMatchSelected(result),
              child: Text(context.t.source.match),
            ),
          );
        },
      );
    }

    return const SizedBox.shrink();
  }
}

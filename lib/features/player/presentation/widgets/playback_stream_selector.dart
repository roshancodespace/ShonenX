import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/player/providers/player_controller.dart';
import 'package:shonenx/shared/models/video_stream.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/selection_card_group.dart';

void showPlaybackStreamSelector(
  BuildContext context,
  PlayerState state,
  PlayerController controller, {
  bool alternativesOnly = false,
}) {
  if (state.streams.any((stream) => stream.providerKey != null)) {
    AppSheet.show(
      context: context,
      title: alternativesOnly ? 'Other streams' : 'Select Stream',
      child: _AddonStreamList(
        controller: controller,
        alternativesOnly: alternativesOnly,
      ),
    );
    return;
  }

  final streams = [
    for (final stream in state.streams)
      if (!alternativesOnly || stream != state.activeStream) stream,
  ];
  final servers = [
    if (alternativesOnly)
      for (final server in state.servers)
        if (server != state.activeServer) server,
  ];

  if (servers.isEmpty) {
    AppSheet.showSelector<VideoStream>(
      context: context,
      title: alternativesOnly ? 'Other streams' : 'Select Stream',
      items: streams,
      selectedValue: state.activeStream,
      itemLabel: (stream) => stream.displayTitle,
      onChanged: controller.changeStream,
    );
    return;
  }

  AppSheet.show(
    context: context,
    title: 'Other streams',
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (streams.isNotEmpty) ...[
            SelectionCardGroup(
              title: 'Streams',
              children: [
                for (final stream in streams)
                  SelectionCardTile(
                    title: stream.displayTitle,
                    isSelected: false,
                    onTap: () {
                      Navigator.of(context, rootNavigator: true).pop();
                      controller.changeStream(stream);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          SelectionCardGroup(
            title: 'Servers',
            children: [
              for (final server in servers)
                SelectionCardTile(
                  title: server.name,
                  subtitle: server.type.displayName,
                  isSelected: false,
                  onTap: () {
                    Navigator.of(context, rootNavigator: true).pop();
                    controller.changeServer(server);
                  },
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _AddonStreamList extends ConsumerStatefulWidget {
  final PlayerController controller;
  final bool alternativesOnly;

  const _AddonStreamList({
    required this.controller,
    required this.alternativesOnly,
  });

  @override
  ConsumerState<_AddonStreamList> createState() => _AddonStreamListState();
}

class _AddonStreamListState extends ConsumerState<_AddonStreamList> {
  String? _provider;

  @override
  Widget build(BuildContext context) {
    final player = ref.watch(playerControllerProvider);
    final providers = {
      for (final stream in player.streams)
        if (stream.providerKey != null)
          stream.providerKey!: stream.providerName ?? stream.providerKey!,
    };
    final filtered = player.streams.where((stream) {
      return (!widget.alternativesOnly || stream != player.activeStream) &&
          (_provider == null || stream.providerKey == _provider);
    });
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (providers.length > 1) ...[
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _provider == null,
                  onSelected: (_) => setState(() => _provider = null),
                ),
                for (final provider in providers.entries)
                  ChoiceChip(
                    label: Text(provider.value),
                    selected: _provider == provider.key,
                    onSelected: (selected) => setState(
                      () => _provider = selected ? provider.key : null,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          SelectionCardGroup(
            children: [
              for (final stream in filtered)
                SelectionCardTile(
                  title: stream.displayTitle,
                  subtitle: stream.providerName,
                  isSelected: stream == player.activeStream,
                  onTap: () {
                    Navigator.of(context, rootNavigator: true).pop();
                    widget.controller.changeStream(stream);
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/features/notifications/providers/notification_center_provider.dart';
import 'package:shonenx/features/settings/presentation/settings_catalogue.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_workspace.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_search.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/providers/locale_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    ref.watch(appLocaleProvider);
    final locale = ref.read(appLocaleProvider.notifier).currentDisplayName;
    final categories = settingsCatalogue(l10n, android: Platform.isAndroid);

    Widget tile(SettingsDestination destination, [SettingsTopic? topic]) {
      final isLanguage = destination.action == SettingsAction.language;
      final isNotifications = destination.path == 'notifications';
      return SettingsNavTile(
        icon: destination.icon,
        leading: isNotifications ? const _NotificationBadge() : null,
        title: topic?.title ?? destination.title,
        subtitle: topic?.isNew == true
            ? '${destination.title} · ${l10n.settingsNew}'
            : topic != null
            ? destination.title
            : isLanguage
            ? locale
            : null,
        onTap: () => openSetting(context, destination, topic),
        onLongPress: destination.path == 'extensions'
            ? () => context.push('/settings/remote_config_editor')
            : null,
      );
    }

    Iterable<Widget> matches(
      SettingsDestination destination,
      List<String> words,
    ) sync* {
      if (words.isEmpty) {
        yield tile(destination);
        return;
      }
      final topics = destination.topics.where(
        (topic) => settingsSearchMatches(words, [topic.title, topic.keywords]),
      );
      if (topics.isNotEmpty) {
        yield* topics.map((topic) => tile(destination, topic));
      } else if (settingsSearchMatches(words, [
        destination.title,
        destination.subtitle,
        destination.keywords,
      ])) {
        yield tile(destination);
      }
    }

    final recent = [
      for (final category in categories)
        for (final destination in category.destinations)
          for (final topic in destination.topics)
            if (topic.isNew) tile(destination, topic),
    ];

    return AppScaffold(
      title: l10n.settingsTitle,
      body: Column(
        children: [
          SettingsSearchField(
            controller: _search,
            onClear: _search.clear,
            hint: l10n.settingsSearchHint,
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: _search,
              builder: (context, _) {
                final words = settingsSearchWords(_search.text);
                final sections = [
                  for (final category in categories)
                    if ([
                          for (final destination in category.destinations)
                            ...matches(destination, words),
                        ]
                        case final items when items.isNotEmpty)
                      SettingsSection(
                        key: ValueKey(category.title),
                        title: category.title,
                        advanced: category.advanced && words.isEmpty,
                        flat: true,
                        children: items,
                      ),
                ];
                return ListView(
                  key: ValueKey(words.isEmpty),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.only(
                    bottom: AppPageInsets.bottomOf(context),
                  ),
                  children: [
                    if (words.isEmpty && recent.isNotEmpty)
                      SettingsSection(
                        title: l10n.settingsWhatsNew,
                        flat: true,
                        children: recent,
                      ),
                    if (sections.isEmpty && words.isNotEmpty)
                      const AppEmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'No matching settings',
                        subtitle: 'Try a different term or clear the search.',
                      )
                    else
                      ...sections,
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationBadge extends ConsumerWidget {
  const _NotificationBadge();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadNotificationsCountProvider);
    return SettingsIconBadge(
      builder: (color) => Badge(
        isLabelVisible: unread > 0,
        label: Text('$unread'),
        child: Icon(
          Icons.notifications_active_outlined,
          size: 22,
          color: color,
        ),
      ),
    );
  }
}

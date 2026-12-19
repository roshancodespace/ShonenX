import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shonenx/core/shell/shell_floating_insets.dart';
import 'package:shonenx/shared/providers/theme_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';

class AppScaffold extends ConsumerWidget {
  final String? title;
  final Widget? titleWidget;
  final Widget? leadingWidget;
  final bool extendBody;
  final String? subtitle;
  final PreferredSizeWidget? barBottom;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final Widget? bottomNavigationBar;
  final bool centerTitle;
  final bool showBackButton;

  const AppScaffold({
    super.key,
    this.title,
    this.titleWidget,
    this.leadingWidget,
    this.extendBody = false,
    this.subtitle,
    this.barBottom,
    required this.body,
    this.actions,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.bottomNavigationBar,
    this.centerTitle = false,
    this.showBackButton = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final useGradients = ref.watch(
      themePrefsProvider.select((p) => p.useGradients),
    );
    final hasImage = ref.watch(
      themePrefsProvider.select((p) => p.customBackgroundImagePath != null),
    );
    final useNoiseOverlay = ref.watch(
      themePrefsProvider.select((p) => p.useNoiseOverlay),
    );

    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    Widget? defaultTitle;
    if (title != null) {
      final textColumn = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title!,
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          if (subtitle != null)
            Text(
              subtitle!,
              style: textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      );

      if (leadingWidget != null) {
        defaultTitle = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            leadingWidget!,
            const SizedBox(width: 10),
            Flexible(child: textColumn),
          ],
        );
      } else {
        defaultTitle = textColumn;
      }
    }

    return Scaffold(
      backgroundColor: (useGradients || hasImage || useNoiseOverlay)
          ? Colors.transparent
          : theme.scaffoldBackgroundColor,
      extendBody: extendBody,
      appBar: title == null && titleWidget == null && actions == null
          ? null
          : () {
              final shellTop = ShellFloatingInsets.of(context).top;
              final canPopRoute = GoRouter.maybeOf(context)?.canPop() ?? false;
              final bar = AppBar(
                title: titleWidget ?? defaultTitle,
                titleSpacing: Directionality.of(context) == TextDirection.ltr
                    ? AppPageInsets.sidesOf(context).left
                    : AppPageInsets.sidesOf(context).right,
                bottom: barBottom,
                centerTitle: centerTitle,
                elevation: 0,
                scrolledUnderElevation: 0,
                forceMaterialTransparency: true,
                automaticallyImplyLeading: false,
                leading: showBackButton && canPopRoute
                    ? IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new),
                        onPressed: () => context.pop(),
                      )
                    : null,
                actions: actions,
              );
              if (shellTop <= 0) return bar;
              return PreferredSize(
                preferredSize: Size.fromHeight(
                  bar.preferredSize.height + shellTop,
                ),
                child: Padding(
                  padding: EdgeInsets.only(top: shellTop),
                  child: bar,
                ),
              );
            }(),
      body: SafeArea(child: body),
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}

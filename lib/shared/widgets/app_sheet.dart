import 'dart:ui';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/selection_card_group.dart';
import 'package:shonenx/shared/widgets/static_noise_overlay.dart';

class AppSheet extends ConsumerWidget {
  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? footer;
  final EdgeInsetsGeometry? headerPadding;
  final EdgeInsetsGeometry? contentPadding;
  final EdgeInsetsGeometry? footerPadding;
  final List<Widget>? actions;
  final List<AppActionItem>? actionItems;
  final IconData? titleIcon;
  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;
  final bool isFloating;
  final bool adaptiveFloating;
  final bool? showDragHandle;
  final bool showCloseButton;
  final VoidCallback? onClose;
  final String? closeTooltip;
  final bool? enableTilt;
  final Color? backgroundColor;
  final Color? dragHandleColor;
  final double? blurSigma;
  final BoxBorder? border;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? margin;

  const AppSheet({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
    this.footer,
    this.headerPadding,
    this.contentPadding,
    this.footerPadding,
    this.actions,
    this.actionItems,
    this.titleIcon,
    this.titleStyle,
    this.subtitleStyle,
    this.isFloating = false,
    this.adaptiveFloating = false,
    this.showDragHandle,
    this.showCloseButton = true,
    this.onClose,
    this.closeTooltip,
    this.enableTilt,
    this.backgroundColor,
    this.dragHandleColor,
    this.blurSigma,
    this.border,
    this.borderRadius,
    this.margin,
  });

  static const AnimationStyle hammerAnimationStyle = AnimationStyle(
    duration: Duration(milliseconds: 380),
    reverseDuration: Duration(milliseconds: 260),
    curve: Cubic(0.2, 0.0, 0.0, 1.0),
    reverseCurve: Curves.easeInCubic,
  );

  static const AnimationStyle slideUpAnimationStyle = AnimationStyle(
    duration: Duration(milliseconds: 300),
    reverseDuration: Duration(milliseconds: 220),
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    String? subtitle,
    required Widget child,
    Widget? footer,
    List<Widget>? actions,
    List<AppActionItem>? actionItems,
    IconData? titleIcon,
    TextStyle? titleStyle,
    TextStyle? subtitleStyle,
    bool isScrollControlled = true,
    bool useRootNavigator = true,
    bool enableDrag = true,
    bool isDismissible = true,
    bool useSafeArea = true,
    bool isFloating = false,
    bool adaptiveFloating = false,
    bool useSidePanel = true,
    bool blurBackdrop = false,
    bool? showDragHandle,
    bool showCloseButton = true,
    VoidCallback? onClose,
    String? closeTooltip,
    bool? enableTilt,
    Color? backgroundColor,
    Color? dragHandleColor,
    Color? barrierColor,
    double? blurSigma,
    double maxWidth = 750,
    double maxHeightFactor = 0.88,
    BoxBorder? border,
    BorderRadius? borderRadius,
    EdgeInsetsGeometry? margin,
    EdgeInsetsGeometry? headerPadding,
    EdgeInsetsGeometry? contentPadding,
    EdgeInsetsGeometry? footerPadding,
  }) {
    return showContent<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      useRootNavigator: useRootNavigator,
      enableDrag: enableDrag,
      isDismissible: isDismissible,
      useSafeArea: useSafeArea,
      useSidePanel: useSidePanel && !isFloating && !adaptiveFloating,
      blurBackdrop: blurBackdrop,
      barrierColor: barrierColor,
      enableTilt: enableTilt,
      maxWidth: maxWidth,
      maxHeightFactor: maxHeightFactor,
      builder: (_) => AppSheet(
        title: title,
        subtitle: subtitle,
        titleIcon: titleIcon,
        titleStyle: titleStyle,
        subtitleStyle: subtitleStyle,
        actions: actions,
        actionItems: actionItems,
        footer: footer,
        headerPadding: headerPadding,
        contentPadding: contentPadding,
        footerPadding: footerPadding,
        isFloating: isFloating,
        adaptiveFloating: adaptiveFloating,
        showDragHandle: showDragHandle,
        showCloseButton: showCloseButton,
        onClose: onClose,
        closeTooltip: closeTooltip,
        enableTilt: enableTilt,
        backgroundColor: backgroundColor,
        dragHandleColor: dragHandleColor,
        blurSigma: blurSigma,
        border: border,
        borderRadius: borderRadius,
        margin: margin,
        child: child,
      ),
    );
  }

  /// Presents shared sheet content at the bottom or along the trailing edge.
  static Future<T?> showContent<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    bool isScrollControlled = true,
    bool useRootNavigator = true,
    bool enableDrag = true,
    bool isDismissible = true,
    bool useSafeArea = true,
    bool useSidePanel = true,
    bool blurBackdrop = false,
    Color? barrierColor,
    bool? enableTilt,
    double maxWidth = 750,
    double maxHeightFactor = 0.88,
  }) {
    final size = MediaQuery.sizeOf(context);
    final maxHeight = size.height * maxHeightFactor.clamp(0.25, 0.96);

    final isLandscapePhoneLayout =
        size.width >= 600 && size.width > size.height;
    if (useSidePanel && (size.width >= 840 || isLandscapePhoneLayout)) {
      final cap = size.width >= 840
          ? (size.width * 0.42).clamp(480.0, 580.0)
          : (size.width * 0.62).clamp(360.0, 440.0);
      final panelWidth = maxWidth.clamp(0.0, cap);
      final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
      final themes = InheritedTheme.capture(
        from: context,
        to: navigator.context,
      );
      final reduceMotion = MediaQuery.disableAnimationsOf(context);

      return navigator.push(
        RawDialogRoute<T>(
          barrierDismissible: isDismissible,
          barrierLabel: MaterialLocalizations.of(
            context,
          ).modalBarrierDismissLabel,
          barrierColor:
              barrierColor ??
              Theme.of(context).bottomSheetTheme.modalBarrierColor ??
              Colors.black.withValues(alpha: 0.24),
          barrierBuilder: (_, details, barrier) => Stack(
            fit: StackFit.expand,
            children: [
              if (blurBackdrop)
                _SidePanelBackdropBlur(
                  animation: details.animation,
                  panelWidth: panelWidth,
                ),
              barrier,
              IgnorePointer(
                child: FadeTransition(
                  opacity: details.animation,
                  child: const StaticNoiseOverlay(
                    color: Colors.white,
                    opacity: 0.09,
                  ),
                ),
              ),
            ],
          ),
          transitionDuration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 240),
          traversalEdgeBehavior: TraversalEdgeBehavior.closedLoop,
          pageBuilder: (_, _, _) {
            final panel = Align(
              alignment: AlignmentDirectional.centerEnd,
              child: SizedBox(
                width: panelWidth,
                height: double.infinity,
                child: _SidePanel(child: Builder(builder: builder)),
              ),
            );
            return themes.wrap(useSafeArea ? SafeArea(child: panel) : panel);
          },
          transitionBuilder: (context, animation, _, child) {
            if (reduceMotion) return child;
            return SlideTransition(
              textDirection: Directionality.of(context),
              position: animation.drive(
                Tween(
                  begin: Offset(panelWidth / size.width, 0),
                  end: Offset.zero,
                ).chain(CurveTween(curve: Curves.easeOutCubic)),
              ),
              child: child,
            );
          },
        ),
      );
    }

    AnimationStyle effectiveAnimationStyle;
    if (MediaQuery.disableAnimationsOf(context)) {
      effectiveAnimationStyle = AnimationStyle.noAnimation;
    } else {
      try {
        final container = ProviderScope.containerOf(context, listen: false);
        final isHammer =
            enableTilt ?? container.read(uiPrefsProvider).sheetPhysics;
        effectiveAnimationStyle = isHammer
            ? hammerAnimationStyle
            : slideUpAnimationStyle;
      } catch (_) {
        effectiveAnimationStyle = (enableTilt ?? true)
            ? hammerAnimationStyle
            : slideUpAnimationStyle;
      }
    }

    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      useRootNavigator: useRootNavigator,
      enableDrag: enableDrag,
      isDismissible: isDismissible,
      useSafeArea: useSafeArea,
      barrierColor: barrierColor,
      backgroundColor: Colors.transparent,
      showDragHandle: false,
      constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight),
      sheetAnimationStyle: effectiveAnimationStyle,
      builder: builder,
    );
  }

  static Future<T?> showSelector<T>({
    required BuildContext context,
    required String title,
    String? subtitle,
    IconData? titleIcon,
    required List<T> items,
    required String Function(T item) itemLabel,
    required void Function(T item) onChanged,
    T? selectedValue,
    List<Widget>? actions,
    List<AppActionItem>? actionItems,
    Widget? footer,
    Widget? emptyState,
    Widget? Function(T item)? badgeBuilder,
    Widget? Function(T item, bool isSelected)? leadingBuilder,
    Widget? Function(T item, bool isSelected)? trailingBuilder,
    String? Function(T item)? subtitleBuilder,
    bool closeOnSelect = true,
    bool isScrollControlled = true,
    bool useRootNavigator = true,
    bool enableDrag = true,
    bool useSafeArea = true,
    bool isFloating = false,
    bool adaptiveFloating = false,
    bool useSidePanel = true,
    bool blurBackdrop = false,
    bool showCloseButton = true,
    double maxWidth = 750,
    double maxHeightFactor = 0.88,
    EdgeInsetsGeometry? headerPadding,
    EdgeInsetsGeometry? contentPadding,
  }) {
    return show<T>(
      context: context,
      title: title,
      subtitle: subtitle,
      titleIcon: titleIcon,
      actions: actions,
      actionItems: actionItems,
      footer: footer,
      isScrollControlled: isScrollControlled,
      useRootNavigator: useRootNavigator,
      enableDrag: enableDrag,
      useSafeArea: useSafeArea,
      isFloating: isFloating,
      adaptiveFloating: adaptiveFloating,
      useSidePanel: useSidePanel,
      blurBackdrop: blurBackdrop,
      showCloseButton: showCloseButton,
      maxWidth: maxWidth,
      maxHeightFactor: maxHeightFactor,
      headerPadding: headerPadding,
      contentPadding: contentPadding,
      child: _SelectorBody<T>(
        items: items,
        itemLabel: itemLabel,
        onChanged: onChanged,
        selectedValue: selectedValue,
        emptyState: emptyState,
        badgeBuilder: badgeBuilder,
        leadingBuilder: leadingBuilder,
        trailingBuilder: trailingBuilder,
        subtitleBuilder: subtitleBuilder,
        closeOnSelect: closeOnSelect,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final isSidePanel =
        context.dependOnInheritedWidgetOfExactType<_SidePanel>() != null;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final hasTilt =
        !isSidePanel &&
        !reduceMotion &&
        (enableTilt ??
                ref.watch(uiPrefsProvider.select((p) => p.sheetPhysics))) ==
            true;
    final isExpressive =
        ref.watch(uiPrefsProvider.select((p) => p.settingsStyle)) ==
        SettingsStyle.expressive;

    final effectiveFloating =
        isFloating ||
        (adaptiveFloating && MediaQuery.sizeOf(context).width >= 600);
    final roundness = isExpressive
        ? GlobalUI.uiRoundness.clamp(24.0, 28.0)
        : GlobalUI.uiRoundness.clamp(12.0, 20.0);

    final effectiveShowDragHandle =
        !isSidePanel && (showDragHandle ?? !effectiveFloating);
    final effectiveBorderRadius =
        borderRadius ??
        (isSidePanel
            ? const BorderRadiusDirectional.horizontal(
                start: Radius.circular(16),
              ).resolve(Directionality.of(context))
            : effectiveFloating
            ? BorderRadius.circular(roundness)
            : BorderRadius.vertical(top: Radius.circular(roundness)));

    final effectiveBackgroundColor =
        backgroundColor ??
        (effectiveFloating
            ? cs.surfaceContainerHigh.withValues(alpha: 0.92)
            : theme.bottomSheetTheme.backgroundColor ?? cs.surfaceContainerLow);

    final effectiveMargin =
        margin ??
        (effectiveFloating
            ? const EdgeInsets.fromLTRB(16, 0, 16, 16)
            : EdgeInsets.zero);

    final surfaceBlur = blurSigma;
    final horizontalPadding = isSidePanel ? 20.0 : 16.0;
    final bodyInsets = EdgeInsets.fromLTRB(
      horizontalPadding,
      0,
      horizontalPadding,
      16,
    );
    final headerInsets =
        (headerPadding ?? EdgeInsets.symmetric(horizontal: horizontalPadding))
            .resolve(Directionality.of(context));
    final resolvedHeaderPadding = headerInsets.copyWith(
      top: headerInsets.top + (effectiveShowDragHandle ? 0 : 16),
    );

    final innerContent = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (effectiveShowDragHandle)
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 10, bottom: 10),
              height: 4,
              width: 32,
              decoration: BoxDecoration(
                color:
                    dragHandleColor ??
                    theme.bottomSheetTheme.dragHandleColor ??
                    cs.onSurfaceVariant.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
        Padding(
          padding: resolvedHeaderPadding,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (titleIcon != null) ...[
                Icon(titleIcon, color: cs.primary, size: 22),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        style:
                            titleStyle ??
                            theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style:
                            subtitleStyle ??
                            theme.textTheme.bodyMedium?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              if (actions != null && actions!.isNotEmpty) ...[
                const SizedBox(width: 8),
                ...actions!,
              ],
              if ((actionItems != null && actionItems!.isNotEmpty) ||
                  showCloseButton) ...[
                const SizedBox(width: 8),
                AppActionButtonGroup(
                  variant: AppActionGroupVariant.surface,
                  height: 44,
                  iconSize: 18,
                  items: [
                    ...?actionItems,
                    if (showCloseButton)
                      AppActionItem(
                        icon: Icons.close_rounded,
                        tooltip:
                            closeTooltip ??
                            MaterialLocalizations.of(
                              context,
                            ).closeButtonTooltip,
                        onTap:
                            onClose ?? () => Navigator.of(context).maybePop(),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Flexible(
          fit: isSidePanel ? FlexFit.tight : FlexFit.loose,
          child: Padding(
            padding: contentPadding ?? bodyInsets,
            child: Center(heightFactor: 1.0, child: child),
          ),
        ),
        if (footer != null)
          Padding(padding: footerPadding ?? bodyInsets, child: footer!),
      ],
    );

    final shadows = effectiveFloating
        ? [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ]
        : null;

    Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        color: effectiveBackgroundColor,
        borderRadius: effectiveBorderRadius,
        border: border,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: effectiveBorderRadius,
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          top: false,
          left: false,
          right: false,
          bottom: !effectiveFloating && bottomInset == 0,
          child: innerContent,
        ),
      ),
    );
    if (surfaceBlur != null && surfaceBlur > 0) {
      surface = RepaintBoundary(
        child: ClipRRect(
          borderRadius: effectiveBorderRadius,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: surfaceBlur, sigmaY: surfaceBlur),
            child: surface,
          ),
        ),
      );
    }
    Widget sheetContent = Container(
      margin: effectiveMargin,
      decoration: BoxDecoration(
        borderRadius: effectiveBorderRadius,
        boxShadow: shadows,
      ),
      child: surface,
    );

    if (hasTilt) {
      sheetContent = RepaintBoundary(
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.28, end: 0.0),
          duration: const Duration(milliseconds: 360),
          curve: const Cubic(0.2, 0.0, 0.0, 1.0),
          builder: (ctx, tilt, animatedChild) {
            if (tilt == 0.0) return animatedChild!;
            return Transform(
              alignment: Alignment.bottomCenter,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0018)
                ..rotateX(tilt),
              child: animatedChild,
            );
          },
          child: sheetContent,
        ),
      );
    }

    return AnimatedPadding(
      padding: EdgeInsets.only(bottom: bottomInset),
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      child: SafeArea(
        top: false,
        bottom: effectiveFloating && bottomInset == 0,
        child: sheetContent,
      ),
    );
  }
}

class _SidePanelBackdropBlur extends StatelessWidget {
  const _SidePanelBackdropBlur({
    required this.animation,
    required this.panelWidth,
  });

  final Animation<double> animation;
  final double panelWidth;

  @override
  Widget build(BuildContext context) {
    const bandCount = 16;
    const maxSigma = 5.0;

    return LayoutBuilder(
      builder: (_, constraints) => AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          final progress = Curves.easeOutCubic.transform(animation.value);
          if (progress == 0) return const SizedBox.shrink();

          final coveredWidth =
              panelWidth.clamp(0.0, constraints.maxWidth) * progress;
          final exposedWidth = constraints.maxWidth - coveredWidth;
          final blurWidth = (exposedWidth * 0.75).clamp(0.0, 440.0);

          // Clip each blur pass to one band so neighboring strengths do not stack.
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              for (var band = 0; band < bandCount; band++)
                SizedBox(
                  width: blurWidth / bandCount,
                  child: ClipRect(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(
                        sigmaX: maxSigma * progress * (band + 0.5) / bandCount,
                        sigmaY: maxSigma * progress * (band + 0.5) / bandCount,
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              SizedBox(width: coveredWidth),
            ],
          );
        },
      ),
    );
  }
}

class _SidePanel extends InheritedWidget {
  const _SidePanel({required super.child});

  @override
  bool updateShouldNotify(_SidePanel oldWidget) => false;
}

class _SelectorBody<T> extends StatefulWidget {
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T> onChanged;
  final T? selectedValue;
  final Widget? emptyState;
  final Widget? Function(T)? badgeBuilder;
  final Widget? Function(T, bool)? leadingBuilder;
  final Widget? Function(T, bool)? trailingBuilder;
  final String? Function(T)? subtitleBuilder;
  final bool closeOnSelect;

  const _SelectorBody({
    required this.items,
    required this.itemLabel,
    required this.onChanged,
    required this.selectedValue,
    required this.emptyState,
    required this.badgeBuilder,
    required this.leadingBuilder,
    required this.trailingBuilder,
    required this.subtitleBuilder,
    required this.closeOnSelect,
  });

  @override
  State<_SelectorBody<T>> createState() => _SelectorBodyState<T>();
}

class _SelectorBodyState<T> extends State<_SelectorBody<T>> {
  late T? _selectedValue = widget.selectedValue;

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return widget.emptyState ?? const SizedBox.shrink();
    }
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: SelectionCardGroup(
        children: [for (final item in widget.items) _buildTile(item)],
      ),
    );
  }

  Widget _buildTile(T item) {
    final isSelected = item == _selectedValue;
    final badge = widget.badgeBuilder?.call(item);
    final trailing = widget.trailingBuilder?.call(item, isSelected);
    return SelectionCardTile(
      leading: widget.leadingBuilder?.call(item, isSelected),
      title: widget.itemLabel(item),
      subtitle: widget.subtitleBuilder?.call(item),
      trailing: badge != null && trailing != null
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [badge, const SizedBox(width: 6), trailing],
            )
          : trailing ?? badge,
      isSelected: isSelected,
      onTap: () {
        if (!widget.closeOnSelect) setState(() => _selectedValue = item);
        widget.onChanged(item);
        if (widget.closeOnSelect && mounted) Navigator.of(context).pop(item);
      },
    );
  }
}

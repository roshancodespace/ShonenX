import 'dart:ui';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/selection_card_group.dart';

class AppBottomSheet extends ConsumerWidget {
  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? footer;
  final EdgeInsetsGeometry headerPadding;
  final EdgeInsetsGeometry contentPadding;
  final EdgeInsetsGeometry footerPadding;
  final List<AppActionItem>? actionItems;
  final List<Widget>? actions;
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
  final bool actionGroupOutlined;
  final AppActionGroupVariant? actionGroupVariant;
  final double actionGroupHeight;
  final Color? actionGroupBackgroundColor;
  final Color? actionGroupForegroundColor;

  const AppBottomSheet({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
    this.footer,
    this.headerPadding = const EdgeInsets.symmetric(horizontal: 16),
    this.contentPadding = const EdgeInsets.fromLTRB(16, 0, 16, 16),
    this.footerPadding = const EdgeInsets.fromLTRB(16, 0, 16, 16),
    this.actionItems,
    this.actions,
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
    this.actionGroupOutlined = false,
    this.actionGroupVariant,
    this.actionGroupHeight = 36,
    this.actionGroupBackgroundColor,
    this.actionGroupForegroundColor,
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
    List<AppActionItem>? actionItems,
    List<Widget>? actions,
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
    EdgeInsetsGeometry headerPadding = const EdgeInsets.symmetric(
      horizontal: 16,
    ),
    EdgeInsetsGeometry contentPadding = const EdgeInsets.fromLTRB(
      16,
      0,
      16,
      16,
    ),
    EdgeInsetsGeometry footerPadding = const EdgeInsets.fromLTRB(16, 0, 16, 16),
    bool actionGroupOutlined = false,
    AppActionGroupVariant? actionGroupVariant,
    double actionGroupHeight = 36,
    Color? actionGroupBackgroundColor,
    Color? actionGroupForegroundColor,
  }) {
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

    final screenHeight = MediaQuery.sizeOf(context).height;

    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      useRootNavigator: useRootNavigator,
      enableDrag: enableDrag,
      isDismissible: isDismissible,
      useSafeArea: useSafeArea,
      barrierColor: barrierColor,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(
        maxWidth: maxWidth,
        maxHeight: screenHeight * maxHeightFactor.clamp(0.25, 0.96),
      ),
      sheetAnimationStyle: effectiveAnimationStyle,
      builder: (_) {
        return AppBottomSheet(
          title: title,
          subtitle: subtitle,
          titleIcon: titleIcon,
          titleStyle: titleStyle,
          subtitleStyle: subtitleStyle,
          actionItems: actionItems,
          actions: actions,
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
          actionGroupOutlined: actionGroupOutlined,
          actionGroupVariant: actionGroupVariant,
          actionGroupHeight: actionGroupHeight,
          actionGroupBackgroundColor: actionGroupBackgroundColor,
          actionGroupForegroundColor: actionGroupForegroundColor,
          child: child,
        );
      },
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
    List<AppActionItem>? actionItems,
    List<Widget>? actions,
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
    bool showCloseButton = true,
    double maxWidth = 750,
    double maxHeightFactor = 0.88,
    EdgeInsetsGeometry headerPadding = const EdgeInsets.symmetric(
      horizontal: 16,
    ),
    EdgeInsetsGeometry contentPadding = const EdgeInsets.fromLTRB(
      16,
      0,
      16,
      16,
    ),
  }) {
    return show<T>(
      context: context,
      title: title,
      subtitle: subtitle,
      titleIcon: titleIcon,
      actionItems: actionItems,
      actions: actions,
      footer: footer,
      isScrollControlled: isScrollControlled,
      useRootNavigator: useRootNavigator,
      enableDrag: enableDrag,
      useSafeArea: useSafeArea,
      isFloating: isFloating,
      adaptiveFloating: adaptiveFloating,
      showCloseButton: showCloseButton,
      maxWidth: maxWidth,
      maxHeightFactor: maxHeightFactor,
      headerPadding: headerPadding,
      contentPadding: contentPadding,
      child: Builder(
        builder: (sheetContext) {
          if (items.isEmpty) {
            return emptyState ?? const SizedBox.shrink();
          }
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: SelectionCardGroup(
              children: [
                for (final item in items)
                  _buildSelectorTile(
                    sheetContext: sheetContext,
                    item: item,
                    selectedValue: selectedValue,
                    itemLabel: itemLabel,
                    subtitleBuilder: subtitleBuilder,
                    leadingBuilder: leadingBuilder,
                    trailingBuilder: trailingBuilder,
                    badgeBuilder: badgeBuilder,
                    onChanged: onChanged,
                    closeOnSelect: closeOnSelect,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  static Widget _buildSelectorTile<T>({
    required BuildContext sheetContext,
    required T item,
    required T? selectedValue,
    required String Function(T item) itemLabel,
    required String? Function(T item)? subtitleBuilder,
    required Widget? Function(T item, bool isSelected)? leadingBuilder,
    required Widget? Function(T item, bool isSelected)? trailingBuilder,
    required Widget? Function(T item)? badgeBuilder,
    required void Function(T item) onChanged,
    required bool closeOnSelect,
  }) {
    final isSelected = item == selectedValue;
    final badge = badgeBuilder?.call(item);
    final customTrailing = trailingBuilder?.call(item, isSelected);
    final trailing = (badge != null && customTrailing != null)
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [badge, const SizedBox(width: 6), customTrailing],
          )
        : (customTrailing ?? badge);

    return SelectionCardTile(
      leading: leadingBuilder?.call(item, isSelected),
      title: itemLabel(item),
      subtitle: subtitleBuilder?.call(item),
      trailing: trailing,
      isSelected: isSelected,
      onTap: () {
        onChanged(item);
        if (closeOnSelect) {
          Navigator.of(sheetContext).pop(item);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final size = MediaQuery.sizeOf(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final hasTilt =
        !reduceMotion &&
        (enableTilt ??
                ref.watch(uiPrefsProvider.select((p) => p.sheetPhysics))) ==
            true;
    final isExpressive =
        ref.watch(uiPrefsProvider.select((p) => p.settingsStyle)) ==
        SettingsStyle.expressive;

    final effectiveFloating =
        isFloating || (adaptiveFloating && size.width >= 600);
    final roundness = isExpressive
        ? GlobalUI.uiRoundness.clamp(24.0, 28.0)
        : GlobalUI.uiRoundness.clamp(12.0, 20.0);

    final effectiveShowDragHandle = showDragHandle ?? !effectiveFloating;
    final effectiveBorderRadius =
        borderRadius ??
        (effectiveFloating
            ? BorderRadius.circular(roundness)
            : BorderRadius.vertical(top: Radius.circular(roundness)));

    final effectiveBackgroundColor =
        backgroundColor ??
        (effectiveFloating
            ? cs.surfaceContainerHigh.withValues(alpha: 0.92)
            : (isExpressive ? cs.surfaceContainerLow : cs.surfaceContainer));

    final effectiveMargin =
        margin ??
        (effectiveFloating
            ? const EdgeInsets.fromLTRB(16, 0, 16, 16)
            : EdgeInsets.zero);

    final effectiveBorder =
        border ??
        (effectiveFloating
            ? Border.all(color: cs.outlineVariant.withValues(alpha: 0.35))
            : null);

    final effectiveBlur = blurSigma ?? (effectiveFloating ? 20.0 : null);

    final groupedActions = <AppActionItem>[
      ...?actionItems,
      if (showCloseButton)
        AppActionItem(
          icon: Icons.close_rounded,
          tooltip:
              closeTooltip ??
              MaterialLocalizations.of(context).closeButtonTooltip,
          onTap: onClose ?? () => Navigator.of(context).maybePop(),
        ),
    ];

    final resolvedHeaderPadding = effectiveShowDragHandle
        ? headerPadding
        : () {
            final resolved = headerPadding.resolve(Directionality.of(context));
            return resolved.copyWith(top: resolved.top + 14);
          }();

    final innerContent = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (effectiveShowDragHandle)
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 4),
              height: 4,
              width: isExpressive ? 38 : 32,
              decoration: BoxDecoration(
                color:
                    dragHandleColor ??
                    cs.onSurfaceVariant.withValues(alpha: 0.38),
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
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: cs.primaryContainer.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(isExpressive ? 12 : 10),
                  ),
                  child: Icon(
                    titleIcon,
                    color: cs.onPrimaryContainer,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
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
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style:
                            subtitleStyle ??
                            theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                        maxLines: 1,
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
              if (groupedActions.isNotEmpty) ...[
                const SizedBox(width: 8),
                AppActionButtonGroup(
                  items: groupedActions,
                  outlined: actionGroupOutlined,
                  variant: actionGroupVariant,
                  height: actionGroupHeight,
                  backgroundColor:
                      actionGroupBackgroundColor ??
                      cs.surfaceContainerHighest.withValues(alpha: 0.7),
                  foregroundColor:
                      actionGroupForegroundColor ?? cs.onSurfaceVariant,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Flexible(
          child: Padding(padding: contentPadding, child: child),
        ),
        if (footer != null) Padding(padding: footerPadding, child: footer!),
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

    Widget sheetContent;
    if (effectiveBlur != null && effectiveBlur > 0) {
      sheetContent = RepaintBoundary(
        child: Container(
          margin: effectiveMargin,
          decoration: BoxDecoration(
            borderRadius: effectiveBorderRadius,
            boxShadow: shadows,
          ),
          child: ClipRRect(
            borderRadius: effectiveBorderRadius,
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: effectiveBlur,
                sigmaY: effectiveBlur,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: effectiveBackgroundColor,
                  borderRadius: effectiveBorderRadius,
                  border: effectiveBorder,
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: innerContent,
                ),
              ),
            ),
          ),
        ),
      );
    } else {
      sheetContent = Container(
        margin: effectiveMargin,
        decoration: BoxDecoration(
          color: effectiveBackgroundColor,
          borderRadius: effectiveBorderRadius,
          border: effectiveBorder,
          boxShadow: shadows,
        ),
        child: Material(type: MaterialType.transparency, child: innerContent),
      );
    }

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
        bottom: bottomInset == 0,
        child: sheetContent,
      ),
    );
  }
}

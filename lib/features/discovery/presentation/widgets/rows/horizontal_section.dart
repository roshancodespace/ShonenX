import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';

class HorizontalSection<T> extends StatelessWidget {
  final String? title;
  final Widget? titleWidget;
  final List<Widget>? headerActions;
  final Widget? headerTrailing;
  final AsyncValue<List<T>> data;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final double height;
  final String emptyText;
  final Widget? emptyWidget;
  final bool compactStatus;
  final double? gap;
  final VoidCallback? onMoreTap;
  final Widget Function(BuildContext context, int index)? skeletonItemBuilder;
  final int skeletonCount;
  final ScrollController? controller;
  final EdgeInsetsGeometry? headerPadding;
  final EdgeInsetsGeometry? listPadding;
  final Widget Function(
    BuildContext context,
    Object error,
    StackTrace? stackTrace,
  )?
  errorBuilder;

  const HorizontalSection({
    super.key,
    this.title,
    this.titleWidget,
    this.headerActions,
    this.headerTrailing,
    required this.data,
    required this.itemBuilder,
    required this.height,
    this.gap,
    this.emptyText = 'No data found',
    this.emptyWidget,
    this.compactStatus = false,
    this.onMoreTap,
    this.skeletonItemBuilder,
    this.skeletonCount = 10,
    this.controller,
    this.headerPadding,
    this.listPadding,
    this.errorBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveTitleWidget =
        titleWidget ??
        (title != null
            ? Text(
                title!,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              )
            : const SizedBox.shrink());

    final hasHeader =
        title != null ||
        titleWidget != null ||
        (headerActions != null && headerActions!.isNotEmpty) ||
        headerTrailing != null ||
        onMoreTap != null;

    final double? contentHeight = compactStatus
        ? data.when(
            loading: () => height,
            error: (_, _) => null,
            data: (items) => items.isEmpty ? null : height,
          )
        : height;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hasHeader)
          Padding(
            padding:
                headerPadding ??
                const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: effectiveTitleWidget),
                      if (headerActions != null &&
                          headerActions!.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        ...headerActions!,
                      ],
                    ],
                  ),
                ),
                if (headerTrailing != null) headerTrailing!,
                if (onMoreTap != null)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.arrow_forward_ios),
                    onPressed: onMoreTap,
                  ),
              ],
            ),
          ),
        SizedBox(
          height: contentHeight,
          child: data.when(
            loading: () => Skeletonizer(
              enabled: true,
              child: ListView.separated(
                controller: controller,
                physics: const BouncingScrollPhysics(),
                clipBehavior: Clip.none,
                scrollDirection: Axis.horizontal,
                padding: listPadding ?? AppPageInsets.sides,
                itemCount: skeletonCount,
                itemBuilder: (context, index) {
                  if (skeletonItemBuilder != null) {
                    return skeletonItemBuilder!(context, index);
                  }
                  return Container(
                    width: (height * 0.71).clamp(130.0, 160.0),
                    height: height,
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.white.withValues(alpha: 0.08)
                          : Colors.black.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  );
                },
                separatorBuilder: (context, index) =>
                    SizedBox(width: gap ?? 10.0),
              ),
            ),
            error: (e, st) =>
                errorBuilder?.call(context, e, st) ??
                Center(child: Text('Error: $e')),
            data: (items) {
              if (items.isEmpty) {
                return emptyWidget ??
                    Center(
                      child: Text(
                        emptyText,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    );
              }

              return ScrollConfiguration(
                behavior: ScrollConfiguration.of(
                  context,
                ).copyWith(scrollbars: false),
                child: ListView.separated(
                  controller: controller,
                  physics: const BouncingScrollPhysics(),
                  clipBehavior: Clip.none,
                  scrollDirection: Axis.horizontal,
                  padding: listPadding ?? AppPageInsets.sides,
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    return Builder(
                      builder: (itemContext) {
                        return Focus(
                          skipTraversal: true,
                          canRequestFocus: false,
                          onFocusChange: (hasFocus) {
                            if (hasFocus) {
                              final scrollable = Scrollable.maybeOf(
                                itemContext,
                              );
                              final ro = itemContext.findRenderObject();
                              if (scrollable != null &&
                                  ro != null &&
                                  ro.attached) {
                                scrollable.position.ensureVisible(
                                  ro,
                                  alignment: 0.5,
                                  duration: const Duration(milliseconds: 250),
                                  curve: Curves.easeOutCubic,
                                );
                              }
                            }
                          },
                          child: itemBuilder(itemContext, items[index]),
                        );
                      },
                    );
                  },
                  separatorBuilder: (context, index) =>
                      SizedBox(width: gap ?? 10.0),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

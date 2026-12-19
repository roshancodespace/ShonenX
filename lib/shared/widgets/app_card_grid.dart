import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_group.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';

class AppCardGridItem {
  final Widget child;
  final int span;
  final Color? color;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final BoxBorder? border;

  const AppCardGridItem({
    required this.child,
    this.span = 1,
    this.color,
    this.padding,
    this.onTap,
    this.onLongPress,
    this.border,
  });
}

class AppCardGrid extends ConsumerWidget {
  final List<List<AppCardGridItem>> rows;
  final double gap;
  final double outerRadius;
  final double innerRadius;
  final double pressedRadius;
  final double classicRadius;
  final EdgeInsetsGeometry? padding;

  const AppCardGrid({
    super.key,
    required this.rows,
    this.gap = 3.0,
    this.outerRadius = 24.0,
    this.innerRadius = 8.0,
    this.pressedRadius = 16.0,
    this.classicRadius = 12.0,
    this.padding,
  });

  factory AppCardGrid.count({
    Key? key,
    required int crossAxisCount,
    required List<AppCardGridItem> items,
    double gap = 3.0,
    double outerRadius = 24.0,
    double innerRadius = 8.0,
    double pressedRadius = 16.0,
    double classicRadius = 12.0,
    EdgeInsetsGeometry? padding,
  }) {
    final packedRows = <List<AppCardGridItem>>[];
    var currentRow = <AppCardGridItem>[];
    var usedSpan = 0;
    final maxSpan = crossAxisCount < 1 ? 1 : crossAxisCount;

    for (final item in items) {
      final itemSpan = item.span.clamp(1, maxSpan);
      if (currentRow.isNotEmpty && usedSpan + itemSpan > maxSpan) {
        packedRows.add(currentRow);
        currentRow = [item];
        usedSpan = itemSpan;
      } else {
        currentRow.add(item);
        usedSpan += itemSpan;
      }
      if (usedSpan >= maxSpan) {
        packedRows.add(currentRow);
        currentRow = [];
        usedSpan = 0;
      }
    }
    if (currentRow.isNotEmpty) {
      packedRows.add(currentRow);
    }

    return AppCardGrid(
      key: key,
      rows: packedRows,
      gap: gap,
      outerRadius: outerRadius,
      innerRadius: innerRadius,
      pressedRadius: pressedRadius,
      classicRadius: classicRadius,
      padding: padding,
    );
  }

  static BorderRadius radiusForCell({
    required bool isClassic,
    required int rowIndex,
    required int rowCount,
    required int colIndex,
    required int colCount,
    double outerRadius = 24.0,
    double innerRadius = 8.0,
    double classicRadius = 12.0,
  }) {
    if (isClassic) {
      return BorderRadius.circular(classicRadius);
    }
    final isTop = rowIndex == 0;
    final isBottom = rowIndex == rowCount - 1;
    final isLeft = colIndex == 0;
    final isRight = colIndex == colCount - 1;
    final outerR = Radius.circular(outerRadius);
    final innerR = Radius.circular(innerRadius);
    return BorderRadius.only(
      topLeft: (isTop && isLeft) ? outerR : innerR,
      topRight: (isTop && isRight) ? outerR : innerR,
      bottomLeft: (isBottom && isLeft) ? outerR : innerR,
      bottomRight: (isBottom && isRight) ? outerR : innerR,
    );
  }

  /// Computes the bento corner radius for an item at [index] in a virtualized
  /// grid/list of [itemCount] items with [crossAxisCount] columns.
  static BorderRadius radiusForIndex({
    required int index,
    required int itemCount,
    required int crossAxisCount,
    required bool isClassic,
    double outerRadius = 24.0,
    double innerRadius = 8.0,
    double classicRadius = 12.0,
  }) {
    if (isClassic || itemCount <= 0) {
      return BorderRadius.circular(classicRadius);
    }
    final cols = crossAxisCount < 1 ? 1 : crossAxisCount;
    final rowCount = (itemCount + cols - 1) ~/ cols;
    final rowIndex = index ~/ cols;
    final colIndex = index % cols;
    final colCount = rowIndex == rowCount - 1
        ? (itemCount - rowIndex * cols)
        : cols;
    return radiusForCell(
      isClassic: false,
      rowIndex: rowIndex,
      rowCount: rowCount,
      colIndex: colIndex,
      colCount: colCount,
      outerRadius: outerRadius,
      innerRadius: innerRadius,
      classicRadius: classicRadius,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nonEmptyRows = rows.where((r) => r.isNotEmpty).toList();
    if (nonEmptyRows.isEmpty) return const SizedBox.shrink();

    final style = ref.watch(settingsStyleProvider);
    final isClassic = style == SettingsStyle.classic;
    final cs = Theme.of(context).colorScheme;
    final effectiveGap = isClassic ? (gap < 6.0 ? 6.0 : gap) : gap;

    final content = AppGroup(
      direction: Axis.vertical,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      gap: effectiveGap,
      children: [
        for (final (rowIndex, row) in nonEmptyRows.indexed)
          IntrinsicHeight(
            child: AppGroup(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              gap: effectiveGap,
              children: [
                for (final (columnIndex, item) in row.indexed)
                  Expanded(
                    flex: item.span.clamp(1, 12),
                    child: AppCardSurface(
                      color: item.color,
                      padding: item.padding ?? const EdgeInsets.all(14),
                      onTap: item.onTap,
                      onLongPress: item.onLongPress,
                      borderRadius: radiusForCell(
                        isClassic: isClassic,
                        rowIndex: rowIndex,
                        rowCount: nonEmptyRows.length,
                        colIndex: columnIndex,
                        colCount: row.length,
                        outerRadius: outerRadius,
                        innerRadius: innerRadius,
                        classicRadius: classicRadius,
                      ),
                      pressedBorderRadius: BorderRadius.circular(
                        isClassic ? classicRadius : pressedRadius,
                      ),
                      border:
                          item.border ??
                          (isClassic
                              ? Border.all(
                                  color: cs.outlineVariant.withValues(
                                    alpha: 0.28,
                                  ),
                                )
                              : null),
                      child: item.child,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
    return padding == null
        ? content
        : Padding(padding: padding!, child: content);
  }
}

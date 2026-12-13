import 'package:flutter/widgets.dart';

/// Columns for card sections given the *available* width (the app shell side
/// rail means the page body is narrower than the window).
int cardColumnsForWidth(double width) => width < 640
    ? 1
    : width < 1000
    ? 2
    : 3;

/// Lazily built grid of variable-height cards: rows of [columns] cards in a
/// `SliverList` (no fixed extent, no IntrinsicHeight). With one column it is a
/// plain list with [spacing] between items.
class CardGridSliver extends StatelessWidget {
  const CardGridSliver({
    super.key,
    required this.itemCount,
    required this.columns,
    required this.itemBuilder,
    this.spacing = 12,
  });

  final int itemCount;
  final int columns;
  final double spacing;
  final Widget Function(BuildContext context, int index) itemBuilder;

  @override
  Widget build(BuildContext context) {
    if (columns <= 1) {
      return SliverList.builder(
        itemCount: itemCount,
        itemBuilder: (context, i) => Padding(
          padding: EdgeInsets.only(bottom: i == itemCount - 1 ? 0 : spacing),
          child: itemBuilder(context, i),
        ),
      );
    }
    final rows = (itemCount / columns).ceil();
    return SliverList.builder(
      itemCount: rows,
      itemBuilder: (context, r) {
        final children = <Widget>[];
        for (var c = 0; c < columns; c++) {
          if (c > 0) children.add(SizedBox(width: spacing));
          final index = r * columns + c;
          children.add(
            Expanded(
              child: index < itemCount
                  ? itemBuilder(context, index)
                  : const SizedBox.shrink(),
            ),
          );
        }
        return Padding(
          padding: EdgeInsets.only(bottom: r == rows - 1 ? 0 : spacing),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        );
      },
    );
  }
}

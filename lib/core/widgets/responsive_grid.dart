import 'package:flutter/material.dart';

import '../theme/app_dimens.dart';
import '../utils/responsive.dart';

/// A cell in [ResponsiveGrid], carrying the span it wants on a wide screen.
class GridCell {
  const GridCell({required this.desktopSpan, required this.child});

  /// Span out of 12 columns, matching `.col-3` / `.col-4` / `.col-6` / `.col-8`.
  final int desktopSpan;

  final Widget child;
}

/// Reproduces `.grid { display:grid; grid-template-columns:repeat(12,1fr) }`
/// together with the two media queries that collapse spans on narrow screens.
///
/// Children in the same visual row are stretched to equal height, which is what
/// CSS grid does by default and what keeps side-by-side cards aligned.
class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    required this.cells,
    this.gap = AppDimens.gridGap,
    super.key,
  });

  final List<GridCell> cells;
  final double gap;

  static const int _totalColumns = 12;

  @override
  Widget build(BuildContext context) {
    final ScreenSize size = context.screenSize;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double columnWidth =
            (constraints.maxWidth - gap * (_totalColumns - 1)) / _totalColumns;

        // Pack cells into rows of at most 12 columns, the way CSS grid flows.
        final List<List<({GridCell cell, int span})>> rows =
            <List<({GridCell cell, int span})>>[];
        List<({GridCell cell, int span})> current =
            <({GridCell cell, int span})>[];
        int used = 0;

        for (final GridCell cell in cells) {
          final int span = resolveColumnSpan(
            desktopSpan: cell.desktopSpan,
            size: size,
          );
          if (used + span > _totalColumns && current.isNotEmpty) {
            rows.add(current);
            current = <({GridCell cell, int span})>[];
            used = 0;
          }
          current.add((cell: cell, span: span));
          used += span;
        }
        if (current.isNotEmpty) rows.add(current);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (int r = 0; r < rows.length; r++) ...<Widget>[
              if (r > 0) SizedBox(height: gap),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    for (int c = 0; c < rows[r].length; c++) ...<Widget>[
                      if (c > 0) SizedBox(width: gap),
                      SizedBox(
                        width: columnWidth * rows[r][c].span +
                            gap * (rows[r][c].span - 1),
                        child: rows[r][c].cell.child,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

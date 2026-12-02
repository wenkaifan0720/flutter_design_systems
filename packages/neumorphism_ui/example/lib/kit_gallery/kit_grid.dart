/// A fixed number of equal columns, row by row: the gallery's grid of small specimens (gauges, swatches, cards).
library;

import 'package:flutter/widgets.dart';

/// [children] in [columns] equal columns, [gap] between them and [runGap] (or [gap]) between their rows.
Widget kitGrid({
  required int columns,
  double gap = 8,
  double? runGap,
  required List<Widget> children,
}) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  mainAxisSize: MainAxisSize.min,
  spacing: runGap ?? gap,
  children: [
    for (var i = 0; i < children.length; i += columns)
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: gap,
        children: [
          for (var k = i; k < i + columns; k++)
            Expanded(
              child: k < children.length
                  ? children[k]
                  : const SizedBox.shrink(),
            ),
        ],
      ),
  ],
);

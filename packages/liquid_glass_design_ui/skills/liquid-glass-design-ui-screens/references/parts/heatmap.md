# Heatmap: `GlassHeatmap`

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [`GlassBarChart`](bar-chart.md) for comparing a few amounts exactly.
- [`GlassTable`](table.md) for the figures themselves.

## How it is made

`GlassHeatmap(…)`

- `required String semanticLabel`: What the grid shows ("Busy hours"), said first by a screen reader.
- `required List<List<double?>> values`: The values, a list per row in column order; null, a cell left empty.
- `required List<String> rowLabels`: Each row's name ("Mon").
- `required List<String> columnLabels`: Each column's name ("9").
- `Color? color`: The greatest value's colour; null: the system's blue.
- `double? min`: The value given the palest colour; null: the least value.
- `double? max`: The value given `color`; null: the greatest value.
- `double cellRatio = .9`: Each cell's share of its column's width and its row's height.
- `double cornerRadius = 0`: The radius of the cells' corners, in points.
- `bool showLegend = true`: Whether the colour scale shows under the grid.
- `Color Function(double)? colorOf`: Each cell's colour from its value, in place of the scale's, as a fixed foregroundStyle sets RectangleMark's; the scale under the grid still shows `color`'s unless `showLegend` is false.
- `RawChartValueFormat? valueFormat`: How the values are written; null: the reader's numbers.
- `ValueChanged<RawHeatmapCell?>? onSelected`: Called with the cell picked, or null when the pick goes.
- `GlassHeatmapCalloutBuilder? calloutBuilder`: What the callout over a picked cell shows; null: a `GlassChartCallout` of its row, its column and its value.
- `bool enabled = true`: Whether a finger, a mouse or the keyboard picks a cell.
- `Brightness? brightness`: Light or dark; null follows the platform.

Has to be true: `cellRatio > 0 && cellRatio <= 1`; `cornerRadius >= 0`.

## Its pieces

`RawChartValueFormat(…)`: How a chart writes its values, such as with a unit: on the axis, for a screen reader and in its table.

- `String prefix = ''`: The text before the number.
- `String suffix = ''`: The text after the number, such as a unit, with a space before it if it needs one.
- `int? fractionDigits`: The number of decimals; null uses as many as the ticks of the axis have, or up to 3.

Has to be true: `fractionDigits == null || fractionDigits >= 0`.

`RawChartValueFormat.custom(…)`: Writes what `builder` returns, such as "1.2k". Also takes `RawChartValueBuilder builder`. Without `prefix`, `suffix`.

`RawHeatmapCell(row, column)`: A cell of a `RawHeatmap`.

- `int row`: The row, from 0 at the top.
- `int column`: The column, from 0 at the start.

## Read a week of activity

Commits per two hours, Monday to Friday. Point at a cell, or tap it, to read its value. Friday at 5 PM has no data and is skipped.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// Commits per two hours, Monday to Friday; Friday at 5 PM has no data.
const _commits = <List<double?>>[
  [2, 0, 5, 4, 3, 6],
  [1, 6, 0, 2, 0, 4],
  [0, 3, 6, 1, 4, 2],
  [3, 2, 4, 0, 1, 5],
  [2, 5, 3, 4, null, 1],
];

class ReadActivity extends StatelessWidget {
  const ReadActivity({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: const GlassHeatmap(
      semanticLabel: 'Commits',
      values: _commits,
      rowLabels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      columnLabels: ['9 AM', '11 AM', '1 PM', '3 PM', '5 PM', '7 PM'],
    ),
  );
}
```

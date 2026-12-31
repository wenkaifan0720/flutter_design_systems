# Heatmap: `CyberdeckHeatmap`

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [`CyberdeckBarChart`](bar-chart.md) for comparing a few amounts exactly.
- [`CyberdeckTable`](table.md) for the figures themselves.

## How it is made

`CyberdeckHeatmap(…)`

- `required List<List<double?>> values`: The values, a list for each row; null for a cell without one.
- `required List<String> rowLabels`: The names of the rows.
- `required List<String> columnLabels`: The names of the columns.
- `required String semanticLabel`: The name for a screen reader, which reads a summary of the values after it.
- `double? min`: The lowest value of the colours; null takes the lowest of `values`.
- `double? max`: The highest value of the colours; null takes the highest of `values`.
- `RawChartValueFormat? valueFormat`: Writes a value.
- `String? semanticSummary`: The summary for a screen reader; null takes one made from the values.
- `bool showLegend = true`: Whether there is a legend below the grid.
- `ValueChanged<RawHeatmapCell?>? onActiveCellChanged`: Called with the chosen cell, or with null for none.
- `RawChartInteraction interaction = RawChartInteraction.tapAndDrag`: Which touches and clicks choose a cell.
- `VoidCallback? onShowTable`: Called to show the values as a table.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.

## Its pieces

`RawChartInteraction`: `tapAndDrag`, `tapOnly`, `dragOnly`, `hoverOnly`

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
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class ReadActivity extends StatelessWidget {
  const ReadActivity({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: const CyberdeckHeatmap(
      semanticLabel: 'Commits',
      rowLabels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      columnLabels: ['9 AM', '11 AM', '1 PM', '3 PM', '5 PM'],
      // Commits per two hours; Friday at 5 PM has no data.
      values: [
        [4, 1, 2, 5, 3],
        [0, 3, 1, 6, 2],
        [2, 5, 3, 4, 1],
        [1, 2, 0, 5, 4],
        [3, 6, 2, 1, null],
      ],
    ),
  );
}
```

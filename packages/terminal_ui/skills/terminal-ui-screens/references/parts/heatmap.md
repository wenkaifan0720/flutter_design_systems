# Heatmap: `TermHeatmap`

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [`TermBarChart`](bar-chart.md) for comparing a few amounts exactly.
- [`TermTable`](table.md) for the figures themselves.

## How it is made

`TermHeatmap(…)`

- `required List<List<double?>> values`: The values, with a list for each row; null leaves a cell empty.
- `required List<String> rowLabels`: The names of the rows.
- `required List<String> columnLabels`: The names of the columns; those that don't fit are left out.
- `required String semanticLabel`: The name for a screen reader.
- `double? min`: The value of the lightest cell; null takes the least one.
- `double? max`: The value of the darkest cell; null takes the greatest one.
- `RawChartValueFormat? valueFormat`: How a value is written, with its unit.
- `RawChartFormat? formatValue`: Writes a value, in place of `valueFormat`.
- `RawHeatmapCell? highlight`: A cell that is marked, such as today's.
- `bool legend = true`: Whether there is a legend below it.
- `String? semanticSummary`: What a screen reader says about the values; null makes a sentence of them.
- `String? emptyLabel`: Shown when there are no values.
- `ValueChanged<RawHeatmapCell?>? onActiveCellChanged`: Called with the cell that is picked, or with null when none is.
- `VoidCallback? onShowTable`: Called when a screen reader asks for the values as a table; show them in one yourself.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `RawChartInteraction interaction = RawChartInteraction.tapAndDrag`: Whether a finger picks a cell by a tap, by dragging or not at all.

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
import 'package:terminal_ui/terminal_ui.dart';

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
    child: TermHeatmap(
      semanticLabel: 'Commits',
      values: _commits,
      rowLabels: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      columnLabels: const ['9 AM', '11 AM', '1 PM', '3 PM', '5 PM', '7 PM'],
    ),
  );
}
```

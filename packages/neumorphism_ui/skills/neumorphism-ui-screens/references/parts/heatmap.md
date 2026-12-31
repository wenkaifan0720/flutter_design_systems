# Heatmap: `NeumorphicHeatmap`

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [`NeumorphicBarChart`](bar-chart.md) for comparing a few amounts exactly.
- [`NeumorphicTable`](table.md) for the figures themselves.

## How it is made

`NeumorphicHeatmap(…)`

- `required List<List<double?>> values`: The values, a list for each row; null where one is missing.
- `required List<String> rowLabels`: The names of the rows.
- `required List<String> columnLabels`: The names of the columns, below the cells.
- `required String semanticLabel`: The name for a screen reader.
- `double? min`: The smallest value of the scale; null uses the smallest of `values`.
- `double? max`: The largest value of the scale; null uses the largest of `values`.
- `RawChartValueFormat? valueFormat`: Writes a value with its unit; null writes the number in the user's language.
- `RawChartFormat? formatValue`: Writes a value, in place of `valueFormat`.
- `RawHeatmapCell? highlight`: A cell to mark, such as today.
- `bool legend = true`: Whether the scale, from the smallest to the largest value, shows below.
- `String? semanticSummary`: A sentence about the data, for a screen reader; null makes one from the data.
- `String? emptyLabel`: The text of a heatmap without values; null says "No results" in the user's language.
- `ValueChanged<RawHeatmapCell?>? onActiveCellChanged`: Called with the picked cell, or with null when none is picked any more.
- `VoidCallback? onShowTable`: Called by a screen reader's "Show data table"; null has no such action.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `RawChartInteraction interaction = RawChartInteraction.tapAndDrag`: What a finger or a click does: it picks a cell, or, with `RawChartInteraction.dragOnly` or `RawChartInteraction.hoverOnly`, a tap goes to a card round the heatmap.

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
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
    child: NeumorphicHeatmap(
      semanticLabel: 'Commits',
      values: _commits,
      rowLabels: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      columnLabels: const ['9 AM', '11 AM', '1 PM', '3 PM', '5 PM', '7 PM'],
    ),
  );
}
```

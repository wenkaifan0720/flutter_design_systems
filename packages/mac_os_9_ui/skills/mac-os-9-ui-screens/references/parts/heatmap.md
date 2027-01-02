# Heatmap: `MacOs9Heatmap`

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [`MacOs9BarChart`](bar-chart.md) for comparing a few amounts exactly.
- [`MacOs9Table`](table.md) for the figures themselves.

## How it is made

`MacOs9Heatmap(…)`

- `required List<List<double?>> values`: The numbers, row by row.
- `required List<String> rowLabels`: The names of the rows.
- `required List<String> columnLabels`: The names of the columns.
- `required String semanticLabel`: What a screen reader calls the chart.
- `double? min`: The number of the lightest field, if it isn't the lowest.
- `double? max`: The number of the darkest field, if it isn't the highest.
- `double cellHeight = 20`: The height of a field.
- `bool legend = true`: Whether the steps from light to dark stand below.
- `MacOs9ChartValueFormat? valueFormat`: Writes the values, such as with a unit.
- `MacOs9HeatmapCell? highlighted`: A field with a line round it, such as today's.
- `String? semanticSummary`: What a screen reader says about the numbers as a whole.
- `ValueChanged<MacOs9HeatmapCell?>? onActiveCellChanged`: Called with the field under the pointer, or null.
- `VoidCallback? onShowTable`: Opens the numbers as a table.
- `FocusNode? focusNode`: The focus of the chart.
- `bool autofocus = false`: Whether the chart takes the focus when it appears.

## Read a week of activity

Commits per two hours, Monday to Friday. Point at a cell, or tap it, to read its value. Friday at 5 PM has no data and is skipped.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
    child: const MacOs9Heatmap(
      semanticLabel: 'Commits',
      values: _commits,
      rowLabels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      columnLabels: ['9 AM', '11 AM', '1 PM', '3 PM', '5 PM', '7 PM'],
    ),
  );
}
```

# Heatmap in Nothing OS

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/nothing.md) for comparing a few amounts exactly.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/nothing.md) for the figures themselves.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Read a week of activity

The stronger the grey, the higher the value. Point at a cell to read its value: it gets a ring in the accent. A cell without a value is an empty outline.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
    child: const NothingHeatmap(
      semanticLabel: 'Commits',
      values: _commits,
      rowLabels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      columnLabels: ['9 AM', '11 AM', '1 PM', '3 PM', '5 PM', '7 PM'],
    ),
  );
}

void main() => runApp(
  const NothingApp(
    home: Center(child: ReadActivity()),
  ),
);
```

## Parameters

- `values`: The values, one list for each row. Null marks a missing value.
- `rowLabels`: The labels of the rows.
- `columnLabels`: The labels of the columns.
- `semanticLabel`: What the chart shows, for a screen reader.
- `min`: The low end of the scale. By default the smallest value.
- `max`: The high end of the scale. By default the largest value.
- `valueFormat`: How the value of the picked cell is written.
- `cellHeight`: How high a row is. The columns share the width.
- `highlighted`: The cell with a ring while no other is picked, for example the current hour.
- `interaction`: Which presses pick a cell. A pointer over a cell and the arrow keys always do.
- `semanticSummary`: What a screen reader reads for the whole chart.
- `onShowTable`: Called when a screen reader asks for the data as a table.

API: [NothingHeatmap](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingHeatmap-class.html)

## Shared behaviour

- **Keyboard and focus.** The grid is one Tab stop. Arrow keys move between cells and pass over empty ones; Home and End go to a row's ends, Ctrl+Home and Ctrl+End to the grid's. Escape lets the cell go.
- **Screen readers.** The grid reads a summary, such as "Commits, 24 points, lowest 0, highest 6", then the picked cell, such as "Mon, 9 AM: 4". Increase and decrease step cell by cell, row by row. "Show data table" opens the values as a table.
- **Direction and type.** In right-to-left text the first column stands at the right. At 200% text the labels grow and the cells stay square. Colour is never the only channel: the readout and the table say each value.

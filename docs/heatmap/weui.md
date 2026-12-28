# Heatmap in WeUI

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/weui.md) for comparing a few amounts exactly.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/weui.md) for the figures themselves.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Read a week of activity

The higher the value, the stronger the green. A cell without a value is an empty outline.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
    child: const WeHeatmap(
      semanticLabel: 'Commits',
      values: _commits,
      rowLabels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      columnLabels: ['9 AM', '11 AM', '1 PM', '3 PM', '5 PM', '7 PM'],
    ),
  );
}

void main() => runApp(
  const WeApp(
    home: Center(child: ReadActivity()),
  ),
);
```

## Parameters

- `values`: The values by row, then by column; null where one is missing.
- `rowLabels`: The names of the rows.
- `columnLabels`: The names of the columns.
- `semanticLabel`: The chart's name for a screen reader, which then says what the data shows.
- `min`: The value of the faintest green; null, the least of the values.
- `max`: The value of the strongest green; null, the greatest of the values.
- `valueFormat`: How values are written.
- `cellHeight`: How high a row is. The columns share the width.
- `highlighted`: The cell that has the line while none is picked: this hour, today.
- `semanticSummary`: What a screen reader hears of the data; null, a sentence made from it.
- `interaction`: Which touches and clicks pick a cell. A pointer over it and the arrow keys always do.
- `onActiveCellChanged`: Called with the picked cell, or null when it is let go.
- `onShowTable`: Shows the data as a table: offered to a screen reader. Null, not offered.

API: [WeHeatmap](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeHeatmap-class.html)

## Shared behaviour

- **Keyboard and focus.** The grid is one Tab stop. Arrow keys move between cells and pass over empty ones; Home and End go to a row's ends, Ctrl+Home and Ctrl+End to the grid's. Escape lets the cell go.
- **Screen readers.** The grid reads a summary, such as "Commits, 24 points, lowest 0, highest 6", then the picked cell, such as "Mon, 9 AM: 4". Increase and decrease step cell by cell, row by row. "Show data table" opens the values as a table.
- **Direction and type.** In right-to-left text the first column stands at the right. At 200% text the labels grow and the cells stay square. Colour is never the only channel: the readout and the table say each value.

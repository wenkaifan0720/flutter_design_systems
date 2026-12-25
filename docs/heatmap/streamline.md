# Heatmap in Streamline

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/streamline.md) for comparing a few amounts exactly.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/streamline.md) for the figures themselves.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Read a week of activity

A pointer, a finger or the arrow keys light the lamp behind one pane, and a tag reads its value.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
    child: const StreamlineHeatmap(
      semanticLabel: 'Commits',
      values: _commits,
      rowLabels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      columnLabels: ['9 AM', '11 AM', '1 PM', '3 PM', '5 PM', '7 PM'],
    ),
  );
}

void main() => runApp(
  const StreamlineApp(
    home: Center(child: ReadActivity()),
  ),
);
```

## Parameters

- `values`: The values, by row, then column; null where one is missing.
- `rowLabels`: The rows' names.
- `columnLabels`: The columns' names; where they stand too close, every other is printed, or every third.
- `semanticLabel`: What a screen reader calls the chart.
- `min`: The value of the palest glass; the least of `values` when null.
- `max`: The value of the strongest glass; the greatest of `values` when null.
- `formatValue`: Writes a value.
- `semanticSummary`: A sentence on what the data shows, for a screen reader; one from the data when null.
- `onActiveCellChanged`: Called with the picked cell, or null.
- `emptyLabel`: The words on a card with no values; the reader's words for "No results" when null.

API: [StreamlineHeatmap](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineHeatmap-class.html)

## Shared behaviour

- **Keyboard and focus.** The grid is one Tab stop. Arrow keys move between cells and pass over empty ones; Home and End go to a row's ends, Ctrl+Home and Ctrl+End to the grid's. Escape lets the cell go.
- **Screen readers.** The grid reads a summary, such as "Commits, 24 points, lowest 0, highest 6", then the picked cell, such as "Mon, 9 AM: 4". Increase and decrease step cell by cell, row by row. "Show data table" opens the values as a table.
- **Direction and type.** In right-to-left text the first column stands at the right. At 200% text the labels grow and the cells stay square. Colour is never the only channel: the readout and the table say each value.

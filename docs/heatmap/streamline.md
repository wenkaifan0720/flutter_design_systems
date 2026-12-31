# Heatmap in Streamline

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/streamline.md) for comparing a few amounts exactly.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/streamline.md) for the figures themselves.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Read a week of activity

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

- `values`: The values, by row and then by column; null where one is missing.
- `rowLabels`: The names of the rows.
- `columnLabels`: The names of the columns.
- `semanticLabel`: The name for a screen reader.
- `min`: The value of the faintest step; null uses the least of `values`.
- `max`: The value of the strongest step; null uses the largest of `values`.
- `formatValue`: Writes a value.
- `semanticSummary`: A sentence on what the data shows, for a screen reader; null makes one from the data.
- `onActiveCellChanged`: Called with the picked cell, or with null when none is picked any more.
- `emptyLabel`: The text in a heatmap without values; null says "No results" in the user's language.

API: [StreamlineHeatmap](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineHeatmap-class.html)

## Shared behaviour

- **Keyboard and focus.** The grid is one Tab stop. The arrow keys go from cell to cell and pass over empty ones, Home and End go to the ends of the row, and with Ctrl to the ends of the grid. Escape lets the cell go.
- **Screen readers.** Give the grid a name. It is read with a summary, such as "Commits, 24 points, lowest 0, highest 6", then with the cell that is picked, such as "Mon, 9 AM: 4". In most design systems your app can offer the values as a table, with `onShowTable`.
- **Direction and type.** In right-to-left text the first column is at the right. The labels grow with larger text. The value of a cell is written out when it is picked, so it isn’t told by colour alone.

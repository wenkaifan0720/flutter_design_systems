# Heatmap in Nothing OS

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/nothing.md) for comparing a few amounts exactly.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/nothing.md) for the figures themselves.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Read a week of activity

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

- `values`: The values by row and then by column; null for a missing one.
- `rowLabels`: The names of the rows.
- `columnLabels`: The names of the columns.
- `semanticLabel`: The name for a screen reader, which reads a summary of the values after it.
- `min`: The value of the faintest colour; null takes the lowest one.
- `max`: The value of the strongest colour; null takes the highest one.
- `valueFormat`: How the values are written.
- `cellHeight`: The height of a row.
- `highlighted`: The cell that has a ring while no other is chosen, such as today.
- `interaction`: Which touches and clicks choose a cell.
- `semanticSummary`: The summary for a screen reader; null takes one made from the values.
- `onShowTable`: Shows the values as a table.

API: [NothingHeatmap](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingHeatmap-class.html)

## Shared behaviour

- **Keyboard and focus.** The grid is one Tab stop. The arrow keys go from cell to cell and pass over empty ones, Home and End go to the ends of the row, and with Ctrl to the ends of the grid. Escape lets the cell go.
- **Screen readers.** Give the grid a name. It is read with a summary, such as "Commits, 24 points, lowest 0, highest 6", then with the cell that is picked, such as "Mon, 9 AM: 4". In most design systems your app can offer the values as a table, with `onShowTable`.
- **Direction and type.** In right-to-left text the first column is at the right. The labels grow with larger text. The value of a cell is written out when it is picked, so it isn’t told by colour alone.

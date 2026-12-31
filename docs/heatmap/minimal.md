# Heatmap in Minimal

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/minimal.md) for comparing a few amounts exactly.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/minimal.md) for the figures themselves.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Read a week of activity

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
    child: MinimalHeatmap.grid(
      semanticLabel: 'Commits',
      values: _commits,
      rowLabels: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      columnLabels: const ['9 AM', '11 AM', '1 PM', '3 PM', '5 PM', '7 PM'],
    ),
  );
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: ReadActivity()),
  ),
);
```

## Parameters

- `values`: The values of `MinimalHeatmap.grid`, a list for each row; null for an empty cell.
- `rowLabels`: The names of the rows.
- `columnLabels`: The names of the columns.
- `semanticLabel`: The name for a screen reader; when null, how many days have something, such as "71 of 81 days kept".
- `valueFormat`: How a value is written, such as with a unit; null writes only the number.
- `highlight`: A cell with a ring around it, such as today's.
- `legend`: Whether the colours are explained below it.
- `onShowTable`: Called when somebody asks a screen reader for the values as a table; null doesn't offer it.
- `interaction`: Which touches pick a cell.

API: [MinimalHeatmap.grid](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalHeatmap/MinimalHeatmap.grid.html)

## Shared behaviour

- **Keyboard and focus.** The grid is one Tab stop. The arrow keys go from cell to cell and pass over empty ones, Home and End go to the ends of the row, and with Ctrl to the ends of the grid. Escape lets the cell go.
- **Screen readers.** Give the grid a name. It is read with a summary, such as "Commits, 24 points, lowest 0, highest 6", then with the cell that is picked, such as "Mon, 9 AM: 4". In most design systems your app can offer the values as a table, with `onShowTable`.
- **Direction and type.** In right-to-left text the first column is at the right. The labels grow with larger text. The value of a cell is written out when it is picked, so it isn’t told by colour alone.

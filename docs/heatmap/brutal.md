# Heatmap in Brutalism

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/brutal.md) for comparing a few amounts exactly.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/brutal.md) for the figures themselves.

Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`. Setup, styles and palettes: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md).

## Read a week of activity

```dart
import 'package:brutal_ui/brutal_ui.dart';

class ReadActivity extends StatelessWidget {
  const ReadActivity({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: const BrutalHeatmap(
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

void main() => runApp(
  const BrutalApp(
    home: Center(child: ReadActivity()),
  ),
);
```

## Parameters

- `values`: The values, a list for each row; null for a cell without one.
- `rowLabels`: The names of the rows.
- `columnLabels`: The names of the columns.
- `semanticLabel`: The name for a screen reader, such as "Glasses by hour".
- `min`: The value with the palest colour; null uses the least one.
- `max`: The value with the strongest colour; null uses the greatest one.
- `valueFormat`: How a value is written.
- `showLegend`: Whether the five colours are explained below the grid.
- `interaction`: Which taps and drags select a cell.
- `onShowTable`: Shows the values as a table, for a screen reader; null doesn't offer it.

API: [BrutalHeatmap](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/BrutalHeatmap-class.html)

## Shared behaviour

- **Keyboard and focus.** The grid is one Tab stop. Arrow keys move between cells and pass over empty ones; Home and End go to a row's ends, Ctrl+Home and Ctrl+End to the grid's. Escape lets the cell go.
- **Screen readers.** The grid reads a summary, such as "Commits, 24 points, lowest 0, highest 6", then the picked cell, such as "Mon, 9 AM: 4". Increase and decrease step cell by cell, row by row. "Show data table" opens the values as a table.
- **Direction and type.** In right-to-left text the first column stands at the right. At 200% text the labels grow and the cells stay square. No value is told by colour alone: the readout and the table give each one.

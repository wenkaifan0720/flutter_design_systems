# Heatmap in Appliance

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/appliance.md) for comparing a few amounts exactly.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/appliance.md) for the figures themselves.

Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. Setup, styles and palettes: [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md).

## Read a week of activity

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ReadActivity extends StatelessWidget {
  const ReadActivity({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: const ApplianceHeatmap(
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
  const ApplianceApp(
    home: Center(child: ReadActivity()),
  ),
);
```

## Parameters

- `values`: The values of each row, in the order of the columns; null for a cell without one.
- `rowLabels`: The name of each row, as "Mon".
- `columnLabels`: The name of each column, as "9 AM".
- `semanticLabel`: The name for a screen reader, as "Glasses by hour".
- `min`: The least value of the colours; null uses the least of `values`.
- `max`: The largest value of the colours; null uses the largest of `values`.
- `valueFormat`: How a value is written, below the grid too and for a screen reader.
- `showLegend`: Whether the steps of the colours stand below the grid.
- `interaction`: Which touches and clicks pick a cell.
- `onShowTable`: Called when a screen reader asks for the values as a table; null doesn't offer it.

API: [ApplianceHeatmap](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceHeatmap-class.html)

## Shared behaviour

- **Keyboard and focus.** The grid is one Tab stop. Arrow keys move between cells and pass over empty ones; Home and End go to a row's ends, Ctrl+Home and Ctrl+End to the grid's. Escape lets the cell go.
- **Screen readers.** The grid reads a summary, such as "Commits, 24 points, lowest 0, highest 6", then the picked cell, such as "Mon, 9 AM: 4". Increase and decrease step cell by cell, row by row. "Show data table" opens the values as a table.
- **Direction and type.** In right-to-left text the first column stands at the right. At 200% text the labels grow and the cells stay square. No value is told by colour alone: the readout and the table give each one.

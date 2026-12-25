# Heatmap in Neumorphism

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/neumorphism.md) for comparing a few amounts exactly.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/neumorphism.md) for the figures themselves.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Read a week of activity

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

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: ReadActivity()),
  ),
);
```

## Parameters

- `values`: A list of values per row; null is a cell with no data, passed over.
- `rowLabels`: The rows' names, at their start.
- `columnLabels`: The columns' names, under the grid.
- `semanticLabel`: What a screen reader calls the grid.
- `valueFormat`: Writes each value with its unit.
- `highlight`: The app's own cell (now), marked as the picked one is.
- `legend`: Whether the scale's key stands under the grid.
- `onShowTable`: Adds "Show data table" for a screen reader.
- `interaction`: What a tap or a drag does; hoverOnly lets a tap reach a card that holds it.

API: [NeumorphicHeatmap](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicHeatmap-class.html)

## Shared behaviour

- **Keyboard and focus.** The grid is one Tab stop. Arrow keys move between cells and pass over empty ones; Home and End go to a row's ends, Ctrl+Home and Ctrl+End to the grid's. Escape lets the cell go.
- **Screen readers.** The grid reads a summary, such as "Commits, 24 points, lowest 0, highest 6", then the picked cell, such as "Mon, 9 AM: 4". Increase and decrease step cell by cell, row by row. "Show data table" opens the values as a table.
- **Direction and type.** In right-to-left text the first column stands at the right. At 200% text the labels grow and the cells stay square. Colour is never the only channel: the readout and the table say each value.

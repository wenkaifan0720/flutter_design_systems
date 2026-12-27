# Heatmap in HyperOS

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/hyper.md) for comparing a few amounts exactly.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/hyper.md) for the figures themselves.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Read a week of activity

The stronger the colour, the higher the value. Point at a cell to read its value. A cell without a value is an empty outline.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
    child: const HyperHeatmap(
      semanticLabel: 'Commits',
      values: _commits,
      rowLabels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      columnLabels: ['9 AM', '11 AM', '1 PM', '3 PM', '5 PM', '7 PM'],
    ),
  );
}

void main() => runApp(
  const HyperApp(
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
- `style`: The levers for this chart: the cells are shades of `accent`.

API: [HyperHeatmap](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperHeatmap-class.html)

## Shared behaviour

- **Keyboard and focus.** The grid is one Tab stop. Arrow keys move between cells and pass over empty ones; Home and End go to a row's ends, Ctrl+Home and Ctrl+End to the grid's. Escape lets the cell go.
- **Screen readers.** The grid reads a summary, such as "Commits, 24 points, lowest 0, highest 6", then the picked cell, such as "Mon, 9 AM: 4". Increase and decrease step cell by cell, row by row. "Show data table" opens the values as a table.
- **Direction and type.** In right-to-left text the first column stands at the right. At 200% text the labels grow and the cells stay square. Colour is never the only channel: the readout and the table say each value.

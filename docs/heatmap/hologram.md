# Heatmap in Hologram

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/hologram.md) for comparing a few amounts exactly.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/hologram.md) for the figures themselves.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Read a week of activity

With the grid focused, the arrow keys move from cell to cell (mirrored right to left), Home and End go to the row's ends, with Control or Command the grid's; Escape lets go.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class ReadActivity extends StatelessWidget {
  const ReadActivity({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: const HologramHeatmap(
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
  const HologramApp(
    home: Center(child: ReadActivity()),
  ),
);
```

## Parameters

- `values`: The values, row by row; null, no value.
- `rowLabels`: The rows' names.
- `columnLabels`: The columns' names.
- `semanticLabel`: What it shows, said first by a screen reader.
- `min`: The value drawn as the empty track; the least value when null.
- `max`: The value drawn in the full light; the greatest when null.
- `cell`: A cell's side, its gap included; smaller when the room is narrower.
- `color`: Its light; the theme's when null.
- `valueFormat`: How its values are written, with their unit.
- `semanticSummary`: The data in a sentence for a screen reader, in place of its own.
- `interaction`: What touches and clicks do.
- `focusNode`: Its focus, to move it from outside.
- `autofocus`: Whether it takes the focus when it first shows.
- `style`: Overrides, over `HologramThemeData.heatmapStyle`: its words (`foregroundColor`, `textStyle`).

API: [HologramHeatmap](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramHeatmap-class.html)

## Shared behaviour

- **Keyboard and focus.** The grid is one Tab stop. Arrow keys move between cells and pass over empty ones; Home and End go to a row's ends, Ctrl+Home and Ctrl+End to the grid's. Escape lets the cell go.
- **Screen readers.** The grid reads a summary, such as "Commits, 24 points, lowest 0, highest 6", then the picked cell, such as "Mon, 9 AM: 4". Increase and decrease step cell by cell, row by row. "Show data table" opens the values as a table.
- **Direction and type.** In right-to-left text the first column stands at the right. At 200% text the labels grow and the cells stay square. Colour is never the only channel: the readout and the table say each value.

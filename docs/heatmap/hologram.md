# Heatmap in Hologram

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/hologram.md) for comparing a few amounts exactly.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/hologram.md) for the figures themselves.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Read a week of activity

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

- `values`: The values, row by row; null for a cell without one.
- `rowLabels`: The names of the rows.
- `columnLabels`: The names of the columns.
- `semanticLabel`: The name for a screen reader.
- `min`: The value of the weakest colour; null uses the smallest one.
- `max`: The value of the strongest colour; null uses the largest one.
- `cell`: The size of a cell with the gap beside it.
- `color`: The colour; null uses the accent colour.
- `valueFormat`: How the values are written.
- `semanticSummary`: What a screen reader says about the values; null describes them.
- `interaction`: How it reacts to the pointer and to touch.
- `focusNode`: The focus node; null creates one.
- `autofocus`: Whether it takes the focus when it first appears.
- `style`: Its style, over `HologramThemeData.heatmapStyle`.

API: [HologramHeatmap](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramHeatmap-class.html)

## Shared behaviour

- **Keyboard and focus.** The grid is one Tab stop. The arrow keys go from cell to cell and pass over empty ones, Home and End go to the ends of the row, and with Ctrl to the ends of the grid. Escape lets the cell go.
- **Screen readers.** Give the grid a name. It is read with a summary, such as "Commits, 24 points, lowest 0, highest 6", then with the cell that is picked, such as "Mon, 9 AM: 4". In most design systems your app can offer the values as a table, with `onShowTable`.
- **Direction and type.** In right-to-left text the first column is at the right. The labels grow with larger text. The value of a cell is written out when it is picked, so it isn’t told by colour alone.

# Heatmap in Comic

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/comic.md) for comparing a few amounts exactly.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/comic.md) for the figures themselves.

Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`. Setup, styles and palettes: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md).

## Read a week of activity

```dart
import 'package:comic_ui/comic_ui.dart';

class ReadActivity extends StatelessWidget {
  const ReadActivity({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: const ComicHeatmap(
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
  const ComicApp(
    home: Center(child: ReadActivity()),
  ),
);
```

## Parameters

- `values`: A list per row, in column order; null is a cell with no value, which the keys pass over.
- `rowLabels, columnLabels`: The rows' and columns' names: Mon to Fri, 9 AM to 5 PM. The columns are thinned to those that fit.
- `semanticLabel`: Its name, said first: Commits.
- `min, max`: The colour scale's ends; by default the data's.
- `valueFormat`: How a value is written in the readout, the legend and for a screen reader.
- `showLegend`: Whether the steps from min to max stand under the grid.
- `interaction`: Which touches and clicks pick a cell: dragOnly leaves a tap to a card that holds the heatmap.
- `onShowTable`: Shows the values as a table ("Show data table").
- `cells`: Cells of paper under Ben-Day dots of the first series' colour, the dots growing with the value in five steps until the greatest prints solid, each cell outlined in ink; an empty cell an empty slot in the track's tone. The picked cell pops off its print, flat in the primary colour with a heavier outline, and a plate reads it; with the keys on it the whole map pops.

API: [ComicHeatmap](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicHeatmap-class.html)

## Shared behaviour

- **Keyboard and focus.** The grid is one Tab stop. Arrow keys move between cells and pass over empty ones; Home and End go to a row's ends, Ctrl+Home and Ctrl+End to the grid's. Escape lets the cell go.
- **Screen readers.** The grid reads a summary, such as "Commits, 24 points, lowest 0, highest 6", then the picked cell, such as "Mon, 9 AM: 4". Increase and decrease step cell by cell, row by row. "Show data table" opens the values as a table.
- **Direction and type.** In right-to-left text the first column stands at the right. At 200% text the labels grow and the cells stay square. Colour is never the only channel: the readout and the table say each value.

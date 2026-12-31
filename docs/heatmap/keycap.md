# Heatmap in Keycap

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/keycap.md) for comparing a few amounts exactly.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/keycap.md) for the figures themselves.

Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui), added with `flutter pub add keycap_ui`. Setup, styles and palettes: [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap.md).

## Read a week of activity

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
    child: KeycapHeatmap(
      semanticLabel: 'Commits',
      values: _commits,
      rowLabels: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      columnLabels: const ['9 AM', '11 AM', '1 PM', '3 PM', '5 PM', '7 PM'],
    ),
  );
}

void main() => runApp(
  const KeycapApp(
    home: Center(child: ReadActivity()),
  ),
);
```

## Parameters

- `values`: The values, a list for each row; null where one is missing.
- `rowLabels`: The names of the rows.
- `columnLabels`: The names of the columns, below the cells.
- `semanticLabel`: The name for a screen reader.
- `valueFormat`: Writes a value with its unit; null writes the number in the user's language.
- `highlight`: A cell to mark, such as today.
- `legend`: Whether the scale, from the smallest to the largest value, shows below.
- `onShowTable`: Called by a screen reader's "Show data table"; null has no such action.
- `interaction`: What a finger or a click does: it picks a cell, or, with `RawChartInteraction.dragOnly` or `RawChartInteraction.hoverOnly`, a tap goes to a card round the heatmap.

API: [KeycapHeatmap](https://pub.dev/documentation/keycap_ui/latest/keycap_ui/KeycapHeatmap-class.html)

## Shared behaviour

- **Keyboard and focus.** The grid is one Tab stop. The arrow keys go from cell to cell and pass over empty ones, Home and End go to the ends of the row, and with Ctrl to the ends of the grid. Escape lets the cell go.
- **Screen readers.** Give the grid a name. It is read with a summary, such as "Commits, 24 points, lowest 0, highest 6", then with the cell that is picked, such as "Mon, 9 AM: 4". In most design systems your app can offer the values as a table, with `onShowTable`.
- **Direction and type.** In right-to-left text the first column is at the right. The labels grow with larger text. The value of a cell is written out when it is picked, so it isn’t told by colour alone.

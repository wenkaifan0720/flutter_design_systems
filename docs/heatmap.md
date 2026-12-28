# Heatmap

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart.md) for comparing a few amounts exactly.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table.md) for the figures themselves.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/cupertino.md).

## Read a week of activity

Point at a cell to read its value.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
    child: const AntHeatmap(
      semanticLabel: 'Commits',
      values: _commits,
      rowLabels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      columnLabels: ['9 AM', '11 AM', '1 PM', '3 PM', '5 PM', '7 PM'],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ReadActivity()),
  ),
);
```

## Parameters

- `values`: The values by row, then by column; null where one is missing.
- `rowLabels`: The names of the rows.
- `columnLabels`: The names of the columns.
- `semanticLabel`: The chart's name for a screen reader, which then says what the data shows.
- `min`: The value of the palest colour; null, the least of the values.
- `max`: The value of the darkest colour; null, the greatest of the values.
- `valueFormat`: How values are written.
- `showLegend`: Whether a strip over it says what the colours stand for.

API: [AntHeatmap](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntHeatmap-class.html)

## Shared behaviour

- **Keyboard and focus.** The grid is one Tab stop. Arrow keys move between cells and pass over empty ones; Home and End go to a row's ends, Ctrl+Home and Ctrl+End to the grid's. Escape lets the cell go.
- **Screen readers.** The grid reads a summary, such as "Commits, 24 points, lowest 0, highest 6", then the picked cell, such as "Mon, 9 AM: 4". Increase and decrease step cell by cell, row by row. "Show data table" opens the values as a table.
- **Direction and type.** In right-to-left text the first column stands at the right. At 200% text the labels grow and the cells stay square. Colour is never the only channel: the readout and the table say each value.

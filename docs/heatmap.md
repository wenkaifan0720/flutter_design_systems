# Heatmap

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart.md) for comparing a few amounts exactly.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table.md) for the figures themselves.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/cupertino.md).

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

- `values`: A list per row, in column order; null is a cell with no value, which the keys pass over.
- `rowLabels, columnLabels`: The rows' and columns' names: Mon to Fri, 9 AM to 5 PM. The columns are thinned to those that fit.
- `semanticLabel`: Its name, said first: Commits.
- `min, max`: The colour scale's ends; by default the data's.
- `valueFormat`: How a value is written in the readout, the legend and for a screen reader.
- `showLegend`: Whether the steps from min to max stand under the grid.
- `interaction`: Which touches and clicks pick a cell: dragOnly leaves a tap to a card that holds the heatmap.
- `onShowTable`: Shows the values as a table ("Show data table").
- `cells`: Behind a display window's glass: a recessed slot to each cell, lit in the display's figure colour at one of five strengths; the picked cell lights in the display's signal.

API: [ApplianceHeatmap](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceHeatmap-class.html)

## Shared behaviour

- **Keyboard and focus.** The grid is one Tab stop. Arrow keys move between cells and pass over empty ones; Home and End go to a row's ends, Ctrl+Home and Ctrl+End to the grid's. Escape lets the cell go.
- **Screen readers.** The grid reads a summary, such as "Commits, 24 points, lowest 0, highest 6", then the picked cell, such as "Mon, 9 AM: 4". Increase and decrease step cell by cell, row by row. "Show data table" opens the values as a table.
- **Direction and type.** In right-to-left text the first column stands at the right. At 200% text the labels grow and the cells stay square. Colour is never the only channel: the readout and the table say each value.

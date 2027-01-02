# Heatmap

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart.md) for comparing a few amounts exactly.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table.md) for the figures themselves.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/cupertino.md).

## Read a week of activity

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

- `values`: The values, a list for each row; null for a missing one.
- `rowLabels`: The names of the rows.
- `columnLabels`: The names of the columns.
- `semanticLabel`: The name for a screen reader.
- `min`: The value of the palest colour; the lowest of the `values` when null.
- `max`: The value of the darkest colour; the highest of the `values` when null.
- `valueFormat`: How a value is written; as a plain number when null.
- `showLegend`: Whether a legend above it shows what the colours stand for.

API: [AntHeatmap](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntHeatmap-class.html)

## Shared behaviour

- **Keyboard and focus.** The grid is one Tab stop. The arrow keys go from cell to cell and pass over empty ones, Home and End go to the ends of the row, and with Ctrl to the ends of the grid. Escape lets the cell go.
- **Screen readers.** Give the grid a name. It is read with a summary, such as "Commits, 24 points, lowest 0, highest 6", then with the cell that is picked, such as "Mon, 9 AM: 4". In most design systems your app can offer the values as a table, with `onShowTable`.
- **Direction and type.** In right-to-left text the first column is at the right. The labels grow with larger text. The value of a cell is written out when it is picked, so it isn’t told by colour alone.

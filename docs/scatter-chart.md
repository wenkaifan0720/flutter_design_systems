# Scatter chart

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart.md) for one value over time.
- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart.md) for one value of each item.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/cupertino.md).

## Compare pets' age and weight

Point at the chart to pick the nearest point and read its values.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

// Age in years against weight in kilograms.
const _pets = {
  'Cats': [(1, 3.2), (2, 4.1), (4, 4.6), (6, 5.0), (9, 4.4), (12, 3.9)],
  'Dogs': [(1, 9.0), (3, 22.0), (5, 28.0), (7, 25.0), (10, 30.0), (13, 18.0)],
};

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: AntScatterChart(
      semanticLabel: 'Age and weight',
      series: [
        for (final MapEntry(key: kind, value: pets) in _pets.entries)
          AntChartSeries(
            label: kind,
            points: [
              for (final (age, kg) in pets) AntChartPoint(age.toDouble(), kg),
            ],
          ),
      ],
      formatX: (age) => '${age.round()} y',
      valueFormat: const AntChartValueFormat(suffix: ' kg', fractionDigits: 1),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ComparePets()),
  ),
);
```

## Parameters

- `series`: The data, each series in order along x.
- `semanticLabel`: The chart's name for a screen reader, which then says what the data shows.
- `formatX`: Writes an x value; null, the reader's numbers.
- `valueFormat`: How values are written, on the axis, over a picked point and for a screen reader.
- `yIncludesZero`: Whether the scale of the values begins at 0.
- `height`: How high it is, without its legend.
- `onActivePointChanged`: Called with the picked point, or null when it is let go.

API: [AntScatterChart](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntScatterChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right step through the points in order of age; Up and Down move to the other series at the nearest age.
- **Screen readers.** The chart reads a summary, then the picked point, such as "2.6, Cats: 4.4". "Show data table" opens the points as a table.
- **Direction and type.** In right-to-left text the values grow to the left. At 200% text the axis labels grow and the plot keeps its points.

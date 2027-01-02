# Scatter chart

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart.md) for one value over time.
- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart.md) for one value of each item.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/cupertino.md).

## Compare pets' age and weight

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

- `series`: The series.
- `semanticLabel`: The name for a screen reader.
- `formatX`: Writes a value of x; when null, a number in the app's language.
- `valueFormat`: How values are written; as plain numbers when null.
- `yIncludesZero`: Whether the values start at 0.
- `height`: The height without the legend; when null, 300, or as much as the rows of a horizontal bar chart need.
- `onActivePointChanged`: Called with the picked point, and with null when none is picked.

API: [AntScatterChart](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntScatterChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point in the order of the lower axis, and Up and Down to the nearest point of the other series. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked, such as "2.6, Cats: 4.4". In most design systems your app can offer the values as a table, with `onShowTable`.
- **Direction and type.** In right-to-left text the values run from the right. The labels on the axes grow with larger text.

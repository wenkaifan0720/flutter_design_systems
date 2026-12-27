# Scatter chart

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart.md) for one value over time.
- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart.md) for one value of each item.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/scatter-chart/cupertino.md).

## Compare pets' age and weight

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: const ApplianceScatter(
      semanticLabel: 'Age and weight',
      // Age in years across, weight in kilograms up; each series in order
      // of age.
      series: [
        RawChartSeries(
          label: 'Cats',
          points: [
            RawChartPoint(1.2, 3.6),
            RawChartPoint(2.6, 4.4),
            RawChartPoint(4.1, 4.9),
            RawChartPoint(6.5, 5.2),
            RawChartPoint(9, 4.6),
          ],
        ),
        RawChartSeries(
          label: 'Dogs',
          points: [
            RawChartPoint(0.8, 8.5),
            RawChartPoint(2, 21),
            RawChartPoint(3.5, 18.4),
            RawChartPoint(5.2, 27.3),
            RawChartPoint(7.8, 24.1),
            RawChartPoint(10.5, 19.6),
          ],
        ),
      ],
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: ComparePets()),
  ),
);
```

## Parameters

- `series`: The data, ApplianceChartSeries of ApplianceChartPoint, each series' points in order along x.
- `semanticLabel`: Its name, said first: Age and weight.
- `formatX, formatY, valueFormat`: How the axes and the readout write the values.
- `height`: The plot's height, its axes' words included.
- `interaction`: Which touches and clicks pick a point: dragOnly leaves a tap to a card.
- `onShowTable`: Shows the points as a table ("Show data table").
- `marks`: Behind a display window's glass: the first series lit in the figure colour, the second in the ready lamp's green, further ones as rings; the picked point ringed in the display's signal on its cursor rule.

API: [ApplianceScatter](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceScatter-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right step through the points in order of age; Up and Down move to the other series at the nearest age.
- **Screen readers.** The chart reads a summary, then the picked point, such as "2.6, Cats: 4.4". "Show data table" opens the points as a table.
- **Direction and type.** In right-to-left text the values grow to the left. At 200% text the axis labels grow and the plot keeps its points.

# Bar chart

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart.md) for many values over time.
- [Pie or donut chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart.md) for the parts of a whole.
- [Heatmap](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap.md) for amounts in rows and columns.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/cupertino.md).

## Compare monthly orders

```dart
import 'package:appliance_ui/appliance_ui.dart';

class CompareQuarters extends StatefulWidget {
  const CompareQuarters({super.key});
  @override
  State<CompareQuarters> createState() => _CompareQuartersState();
}

class _CompareQuartersState extends State<CompareQuarters> {
  bool alternate = false;

  String get period => alternate ? 'Q2' : 'Q1';

  List<double> get orders =>
      alternate ? const [18, 10, 24] : const [12, 20, 16];

  List<String> get months =>
      alternate ? const ['Apr', 'May', 'Jun'] : const ['Jan', 'Feb', 'Mar'];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · monthly orders'),
          const SizedBox(height: 12),
          ApplianceBarChart(
            labels: months,
            series: [ApplianceChartSeries('Orders', orders)],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          ApplianceButton(
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: CompareQuarters()),
  ),
);
```

## Parameters

- `labels`: A label for each position along the horizontal axis.
- `series`: The series name and ordered measurements.
- `semanticLabel`: Names the chart and period.
- `height`: Sets the plot height.
- `valueText`: Formats a value in the chart readout.

API: [ApplianceBarChart](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceBarChart-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the period button and activate it. Where the chart accepts focus, try its arrow keys to inspect a point.
- **Screen readers.** Read the period and the chart’s description. The value or summary provided by the look changes with the data.
- **Direction and type.** The surrounding text follows reading direction. Check the plot’s own ordering, labels and legend in RTL and at larger type.

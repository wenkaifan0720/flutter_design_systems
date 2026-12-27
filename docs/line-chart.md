# Line chart

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart.md) for a few separate amounts.
- [Area chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart.md) for an amount that adds up.
- [Sparkline](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline.md) for the direction alone, beside a figure.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/cupertino.md).

## Compare daily balances

```dart
import 'package:appliance_ui/appliance_ui.dart';

class CompareBalances extends StatefulWidget {
  const CompareBalances({super.key});
  @override
  State<CompareBalances> createState() => _CompareBalancesState();
}

class _CompareBalancesState extends State<CompareBalances> {
  bool alternate = false;

  String get period => alternate ? 'February' : 'January';

  List<double> get balances =>
      alternate ? const [86, 92, 98, 112] : const [90, 100, 94, 106];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · daily balance'),
          const SizedBox(height: 12),
          ApplianceLineChart(
            labels: const ['1', '2', '3', '4'],
            series: [ApplianceChartSeries('Balance', balances)],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          ApplianceButton(
            child: Text(alternate ? 'Show January' : 'Show February'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: CompareBalances()),
  ),
);
```

## Parameters

- `labels`: A label for each position along the horizontal axis.
- `series`: The series name and ordered measurements.
- `semanticLabel`: Names the chart and period.
- `height`: Sets the plot height.
- `valueText`: Formats a value in the chart readout.

API: [ApplianceLineChart](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceLineChart-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the period button and activate it. Where the chart accepts focus, try its arrow keys to inspect a point.
- **Screen readers.** Read the period and the chart’s description. The value or summary provided by the look changes with the data.
- **Direction and type.** The surrounding text follows reading direction. Check the plot’s own ordering, labels and legend in RTL and at larger type.

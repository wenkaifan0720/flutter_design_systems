# Area chart

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart.md) for a value that rises and falls.
- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart.md) for separate amounts.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/cupertino.md).

## Track cumulative spending

```dart
import 'package:appliance_ui/appliance_ui.dart';

class TrackSpending extends StatefulWidget {
  const TrackSpending({super.key});
  @override
  State<TrackSpending> createState() => _TrackSpendingState();
}

class _TrackSpendingState extends State<TrackSpending> {
  bool alternate = false;

  String get period => alternate ? 'February' : 'January';

  List<double> get totals =>
      alternate ? const [24, 42, 68, 96] : const [12, 34, 55, 80];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · cumulative spending'),
          const SizedBox(height: 12),
          ApplianceAreaChart(
            labels: const ['1', '2', '3', '4'],
            series: [ApplianceChartSeries('Spent', totals)],
            semanticLabel: '$period cumulative spending',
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
    home: Center(child: TrackSpending()),
  ),
);
```

## Parameters

- `labels`: A label for each position along the horizontal axis.
- `series`: The series name and ordered measurements.
- `semanticLabel`: Names the chart and period.
- `height`: Sets the plot height.
- `valueText`: Formats a value in the chart readout.

API: [ApplianceAreaChart](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceAreaChart-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the period button and activate it. Where the chart accepts focus, try its arrow keys to inspect a point.
- **Screen readers.** Read the period and the chart’s description. The value or summary provided by the look changes with the data.
- **Direction and type.** The surrounding text follows reading direction. Check the plot’s own ordering, labels and legend in RTL and at larger type.

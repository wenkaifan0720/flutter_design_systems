# Pie or donut chart

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart.md) for more parts, or parts of nearly the same size.
- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter.md) for one part of a whole.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/cupertino.md).

## Compare budget shares

```dart
import 'package:appliance_ui/appliance_ui.dart';

class CompareBudgets extends StatefulWidget {
  const CompareBudgets({super.key});
  @override
  State<CompareBudgets> createState() => _CompareBudgetsState();
}

class _CompareBudgetsState extends State<CompareBudgets> {
  bool alternate = false;

  String get period => alternate ? 'Plan B' : 'Plan A';

  List<double> get amounts =>
      alternate ? const [40, 40, 20] : const [50, 30, 20];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · budget by category'),
          const SizedBox(height: 12),
          ApplianceDonutChart(
            slices: [
              ('Supplies', amounts[0]),
              ('Travel', amounts[1]),
              ('Fees', amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          ApplianceButton(
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: CompareBudgets()),
  ),
);
```

## Parameters

- `slices`: Names each category and its share of the total.
- `semanticLabel`: Names the budget and plan.
- `size`: Sets the diameter of the chart.

API: [ApplianceDonutChart](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceDonutChart-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the plan button and activate it. In a look with keyboard selection on the chart, use the arrows to inspect slices.
- **Screen readers.** Read the period and the chart’s description. The value or summary provided by the look changes with the data.
- **Direction and type.** The surrounding text follows reading direction. Check the plot’s own ordering, labels and legend in RTL and at larger type.

# Pie or donut chart in Minimal

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/minimal.md) for more parts, or parts of nearly the same size.
- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/minimal.md) for one part of a whole.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Compare budget shares

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          MinimalPieChart(
            slices: [
              MinimalChartSlice('Supplies', amounts[0]),
              MinimalChartSlice('Travel', amounts[1]),
              MinimalChartSlice('Fees', amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          MinimalButton(
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: CompareBudgets()),
  ),
);
```

## Parameters

- `slices`: Names each category and its share of the total.
- `semanticLabel`: Names the budget and plan.
- `size`: Sets the diameter of the chart.
- `thickness`: Sets the ring thickness.

API: [MinimalPieChart](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalPieChart-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the plan button and activate it. In a look with keyboard selection on the chart, use the arrows to inspect slices.
- **Screen readers.** Read the period and the chart’s description. The value or summary provided by the look changes with the data.
- **Direction and type.** The surrounding text follows reading direction. Check the plot’s own ordering, labels and legend in RTL and at larger type.

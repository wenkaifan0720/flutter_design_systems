# Pie or donut chart in Cyberdeck

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/cyberdeck.md) for more parts, or parts of nearly the same size.
- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/cyberdeck.md) for one part of a whole.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Compare budget shares

Read each category’s amount in the chart summary.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core/ui_core.dart';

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
          CyberdeckDonutChart(
            size: 170,
            slices: [
              RawPieSlice(label: 'Supplies', value: amounts[0]),
              RawPieSlice(label: 'Travel', value: amounts[1]),
              RawPieSlice(label: 'Fees', value: amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          CyberdeckButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: CompareBudgets()),
  ),
);
```

## Parameters

- `slices`: Data slices.
- `semanticLabel`: Screen-reader summary label.
- `size`: Outer chart square dimension.
- `holeRadius`: Inner hole radius fraction (`0` for solid pie, `0.56` default donut).
- `centerLabel`: Optional center mono readout; defaults to the total value.
- `showLegend`: Whether to show the slice legend alongside the donut.
- `style`: Overrides, over `CyberdeckThemeData.cardStyle`.

API: [CyberdeckDonutChart](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckDonutChart-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the plan button and activate it. In a look with keyboard selection on the chart, use the arrows to inspect slices.
- **Screen readers.** Read the period and the chart’s description. The value or summary provided by the look changes with the data.
- **Direction and type.** The surrounding text follows reading direction. Check the plot’s own ordering, labels and legend in RTL and at larger type.

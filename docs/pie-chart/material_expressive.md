# Pie or donut chart in Material 3 Expressive

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/material_expressive.md) for more parts, or parts of nearly the same size.
- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/material_expressive.md) for one part of a whole.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Compare budget shares

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
          ExpressivePieChart(
            aspectRatio: 1.6,
            points: [
              ExpressiveChartPoint('Supplies', amounts[0]),
              ExpressiveChartPoint('Travel', amounts[1]),
              ExpressiveChartPoint('Fees', amounts[2]),
            ],
          ),
          const SizedBox(height: 12),
          ExpressiveFilledButton(
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: CompareBudgets()),
  ),
);
```

## Parameters

- `points`: Names each category and its share of the total.
- `semanticLabel`: Overrides the spoken description that the chart builds from its labelled values.
- `aspectRatio`: Controls the width relative to the plot height.

API: [ExpressivePieChart](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressivePieChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Right and Down go to the next slice, Left and Up to the one before, and Home and End to the first and the last. Escape lets the slice go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the slice that is picked, such as "40%, Rent: 1,200".
- **Direction and type.** In right-to-left text Left and Right change places. The words in the legend grow with the text.

# Pie or donut chart: `FrostedPieChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`FrostedBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`FrostedMeter`](meter.md) for one part of a whole.

## How it is made

`FrostedPieChart(…)`

- `required String label`: Names the budget and plan.
- `required List<FrostedPieSlice> slices`: Names each category and its share of the total.
- `Widget? center`: What stands in the hole.
- `bool donut = true`: Whether the middle is open (a donut) or full (a pie).
- `double size = 180`: Sets the diameter of the chart.
- `bool showLegend = true`: Whether the names and shares stand under the ring.
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the ring opens its slices as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the slices are: "Category"); none when null.

## Its pieces

`FrostedPieSlice(label, value, …)`

- `String label`: Its name.
- `double value`: Its worth.
- `Color? color`: Its text colour; null for its place's hue.

Used with it: [`FrostedButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
          FrostedPieChart(
            slices: [
              FrostedPieSlice('Supplies', amounts[0]),
              FrostedPieSlice('Travel', amounts[1]),
              FrostedPieSlice('Fees', amounts[2]),
            ],
            label: '$period budget by category',
          ),
          const SizedBox(height: 12),
          FrostedButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}
```

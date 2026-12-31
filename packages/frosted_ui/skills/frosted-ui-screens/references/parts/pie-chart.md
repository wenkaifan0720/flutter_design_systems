# Pie or donut chart: `FrostedPieChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`FrostedBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`FrostedMeter`](meter.md) for one part of a whole.

## How it is made

`FrostedPieChart(…)`

- `required String label`: The name of the chart for a screen reader.
- `required List<FrostedPieSlice> slices`: The slices, clockwise from the top.
- `Widget? center`: What is in the middle of the ring.
- `bool donut = true`: Whether it is a ring; false makes it a full circle.
- `double size = 180`: Its width and height.
- `bool showLegend = true`: Whether it has a legend.
- `bool showTableToggle = false`: Whether there is a button below the chart that shows its values as a table.
- `String? labelHeader`: The header of the table's first column, as "Category"; null for none.

## Its pieces

`FrostedPieSlice(label, value, …)`: A slice of a `FrostedPieChart`.

- `String label`: Its name.
- `double value`: Its value, in any unit.
- `Color? color`: Its colour; null uses one of the chart's.

Has to be true: `value >= 0`.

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

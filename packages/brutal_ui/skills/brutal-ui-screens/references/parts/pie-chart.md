# Pie or donut chart: `BrutalPieChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`BrutalBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`BrutalMeter`](meter.md) for one part of a whole.

## How it is made

`BrutalPieChart(…)`

- `required List<BrutalSlice> slices`: The slices, clockwise from the top.
- `required String semanticLabel`: The name for a screen reader, which reads the shares after it.
- `bool donut = false`: Whether the chart is a ring.
- `double size = 180`: The width and height of the pie.
- `bool showTableToggle = false`: Whether a button below the chart shows the values as a table.
- `String? labelHeader`: The heading of the first column of the table, such as "Category"; null for none.

## Its pieces

`BrutalSlice(label, value, …)`: A slice of a `BrutalPieChart`.

- `String label`: The name in the legend.
- `double value`: The size.
- `Color? color`: The colour; null uses the next of blue, pink, that of the most important card, violet, the accent colour and that of the text.

Used with it: [`BrutalButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
          BrutalPieChart(
            slices: [
              BrutalSlice('Supplies', amounts[0]),
              BrutalSlice('Travel', amounts[1]),
              BrutalSlice('Fees', amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          BrutalButton(
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```

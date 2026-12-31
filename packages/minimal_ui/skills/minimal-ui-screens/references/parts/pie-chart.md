# Pie or donut chart: `MinimalPieChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`MinimalBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`MinimalMeter`](meter.md) for one part of a whole.

## How it is made

`MinimalPieChart(…)`

- `required List<MinimalChartSlice> slices`: The slices.
- `String? centerLabel`: The label under the number in the middle, such as "Hours".
- `String? centerValue`: The number in the middle; null shows the total.
- `double? size`: The width and height of the ring; null uses the style's size, or 168.
- `double thickness = 22`: The thickness of the ring.
- `bool legend = true`: Whether it lists the slices beside the ring.
- `bool loading = false`: Whether the data is still loading: it shows a placeholder.
- `String? emptyLabel`: Shown when there are no values; "No data" when null.
- `String? semanticLabel`: The name for a screen reader.
- `String Function(double)? format`: The text of a value; null writes it short, such as `1.2k`.
- `bool showTableToggle = false`: Whether a button under the chart shows its values as a table.
- `String? labelHeader`: The heading of the table's first column, such as "Month"; null for none.

## Its pieces

`MinimalChartSlice(label, value, …)`: A part of a `MinimalPieChart`.

- `String label`: Its label in the legend.
- `double value`: Its value.
- `Color? color`: Its colour; null uses the next of `minimalChartPalette`.

Used with it: [`MinimalButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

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
```

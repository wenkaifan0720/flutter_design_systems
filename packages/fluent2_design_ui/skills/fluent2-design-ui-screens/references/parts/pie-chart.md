# Pie or donut chart: `Fluent2PieChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`Fluent2BarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`Fluent2Spinner`](meter.md) for one part of a whole.

## How it is made

`Fluent2PieChart(…)`

- `required List<Fluent2PieSlice> slices`: The slices.
- `String? semanticLabel`: What the chart shows, for a screen reader.
- `double size = 160`: The width and height of the ring.
- `double thickness = 24`: The thickness of the ring.
- `Widget? center`: Shown in the middle while no slice is picked.
- `Color? background`: Has no effect: what the chart is on shows through the gaps between the slices.
- `bool showTableToggle = false`: Whether a "Show data table" button under the chart shows the values as a table.
- `String? labelHeader`: The heading of the table's first column, such as "Month".

## Its pieces

`Fluent2PieSlice(label, value, …)`: A slice of a `Fluent2PieChart`.

- `String label`: The name.
- `double value`: How large it is, compared with the others.
- `String? valueText`: The value as text, such as "42%"; the plain number when null.
- `Fluent2ChartHue? hue`: The colour; the next of the charts when null.

Has to be true: `value >= 0`.

Used with it: [`Fluent2Button`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          Fluent2PieChart(
            slices: [
              Fluent2PieSlice('Supplies', amounts[0]),
              Fluent2PieSlice('Travel', amounts[1]),
              Fluent2PieSlice('Fees', amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          Fluent2Button(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}
```

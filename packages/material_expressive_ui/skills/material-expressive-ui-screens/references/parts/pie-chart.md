# Pie or donut chart: `ExpressivePieChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`ExpressiveBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`ExpressiveMeter`](meter.md) for one part of a whole.

## How it is made

`ExpressivePieChart(…)`

- `required List<ExpressiveChartPoint> points`: The points, in order.
- `String? centerValue`: The number in the middle; null for none.
- `String? centerLabel`: The text below `centerValue`; null for none.
- `double aspectRatio = 1`: The width of the chart divided by its height.
- `String? semanticLabel`: The name for a screen reader; when null, it reads all values.
- `bool loading = false`: Whether the values are still loading.
- `RawChartInteraction? interaction`: What a tap and a drag on the chart do; when null, this depends on what is around it.
- `bool showTableToggle = false`: Whether a section below the chart shows its values as a table.
- `String? labelHeader`: The heading of the table's first column, such as "Month"; null for none.

## Its pieces

`ExpressiveChartPoint(label, value, …)`: One value of a chart, with its `label`.

- `String label`: The label below the chart.
- `double value`: The value.
- `double? at`: Where it is along the chart, such as the hour of a day; when null, its index.
- `Color? color`: Its colour in a line chart, such as for a value that is too high; the line's when null.

`RawChartInteraction`: `tapAndDrag`, `tapOnly`, `dragOnly`, `hoverOnly`

Used with it: [`ExpressiveFilledButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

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
```

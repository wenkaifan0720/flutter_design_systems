# Pie or donut chart: `CivicPieChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`CivicBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`CivicMeter`](meter.md) for one part of a whole.

## How it is made

`CivicPieChart(…)`

- `required Widget title`: The title, also for a screen reader.
- `required List<CivicPieSlice> slices`: The slices, in order from the top.
- `Widget? summary`: A sentence below the title about what the chart shows.
- `String Function(double)? valueLabel`: Writes a value, such as "€1,240"; a number in the app's language when null.
- `String? labelHeader`: The heading of the table's first column, such as "Month".
- `String? valueHeader`: The heading of the table's column with the values.
- `String? shareHeader`: The heading of the table's column with the percentages.
- `double size = 200`: The width and height of the pie.
- `FocusNode? focusNode`: The focus node; null creates one.

## Its pieces

`CivicPieSlice(label, value)`: A slice of a `CivicPieChart`.

- `String label`: The name.
- `double value`: The value; below 0 it counts as 0.

Used with it: [`CivicSegment`](toggle-group.md), [`CivicSegmentedControl`](segmented-control.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:civic_ui/civic_ui.dart';

class CompareBudgets extends StatefulWidget {
  const CompareBudgets({super.key});
  @override
  State<CompareBudgets> createState() => _CompareBudgetsState();
}

class _CompareBudgetsState extends State<CompareBudgets> {
  bool alternate = false;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          CivicSegmentedControl<bool>(
            labelText: 'Show',
            segments: const [
              CivicSegment(value: false, label: 'Plan A'),
              CivicSegment(value: true, label: 'Plan B'),
            ],
            value: alternate,
            onChanged: (next) => setState(() => alternate = next),
          ),
          CivicPieChart(
            size: 120,
            title: Text('Budget, ${alternate ? 'Plan B' : 'Plan A'}'),
            slices: [
              CivicPieSlice('Supplies', alternate ? 40 : 50),
              CivicPieSlice('Travel', alternate ? 40 : 30),
              const CivicPieSlice('Fees', 20),
            ],
          ),
        ],
      ),
    ),
  );
}
```

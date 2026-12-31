# Pie or donut chart: `StudioPieChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`StudioBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`StudioMeter`](meter.md) for one part of a whole.

## How it is made

`StudioPieChart(…)`

- `required List<StudioSlice> slices`: The slices, in order.
- `required String semanticLabel`: The name for a screen reader.
- `double size = 200`: The diameter of the ring.
- `String? centerLabel`: The text in the middle; null shows the total.
- `bool showTableToggle = false`: Whether a section below the chart shows its values as a table.
- `String? labelHeader`: The heading of the table's first column, as "Month"; null has none.

## Its pieces

`StudioSlice(label, value, …)`: A part of a `StudioPieChart`.

- `String label`: Its name.
- `double value`: Its value.
- `Color? color`: The colour; null uses the theme's, by the place in the list.

Used with it: [`StudioButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:studio_ui/studio_ui.dart';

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
          StudioPieChart(
            slices: [
              StudioSlice('Supplies', amounts[0]),
              StudioSlice('Travel', amounts[1]),
              StudioSlice('Fees', amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          StudioButton(
            Text(alternate ? 'Show Plan A' : 'Show Plan B'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```

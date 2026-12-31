# Pie or donut chart: `CyberdeckDonutChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`CyberdeckBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`CyberdeckMeter`](meter.md) for one part of a whole.

## How it is made

`CyberdeckDonutChart(…)`

- `required List<RawPieSlice> slices`: The slices.
- `required String semanticLabel`: The name for a screen reader, which reads a summary of the values after it.
- `double size = 160`: The width of the ring.
- `double holeRadius = 0.56`: The radius of the hole, as a share of the ring's: 0 for a pie.
- `Widget? centerLabel`: What is in the middle; null shows the total.
- `bool showLegend = true`: Whether the names of the slices are shown.
- `bool showTableToggle = false`: Whether a button below opens the values as a table.
- `String? labelHeader`: The title of the table's first column, such as "Month"; null for none.

## Its pieces

`RawPieSlice(…)`: A slice of a `RawPieChart`.

- `required String label`: The name, such as "Rent".
- `required double value`: The value.

Used with it: [`CyberdeckButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
```

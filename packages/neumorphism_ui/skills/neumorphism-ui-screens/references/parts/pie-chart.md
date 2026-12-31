# Pie or donut chart: `NeumorphicPieChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`NeumorphicBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`NeumorphicMeter`](meter.md) for one part of a whole.

## How it is made

`NeumorphicPieChart(…)`

- `required String semanticLabel`: The name for a screen reader.
- `required List<NeumorphicPieSlice> slices`: The slices, at most six.
- `String? total`: The text in the middle; null writes the sum of the values.
- `String? caption`: A second text in the middle, below `total`.
- `String? summary`: A sentence on what the data shows, for a screen reader; null reads every slice with its share.
- `double size = 168`: The width and height.
- `String Function(double)? format`: Writes a value; null writes the number in the user's language.
- `bool loading = false`: Whether the values are still loading.
- `bool showTableToggle = false`: Whether a section below the chart shows its values as a table.
- `String? labelHeader`: The heading of the first column of the table, such as "Month"; null shows none.

Has to be true: `size >= 96`.

## Its pieces

`NeumorphicPieSlice(label, value)`: A slice of a `NeumorphicPieChart`.

- `String label`: The name.
- `double value`: The value.

Has to be true: `value >= 0`.

Used with it: [`NeumorphicButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          NeumorphicPieChart(
            slices: [
              NeumorphicPieSlice('Supplies', amounts[0]),
              NeumorphicPieSlice('Travel', amounts[1]),
              NeumorphicPieSlice('Fees', amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          NeumorphicButton(
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```

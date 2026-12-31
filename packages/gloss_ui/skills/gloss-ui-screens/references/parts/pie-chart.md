# Pie or donut chart: `GlossPieChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`GlossBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`GlossMeter`](meter.md) for one part of a whole.

## How it is made

`GlossPieChart(…)`

- `required List<GlossSlice> slices`: The slices.
- `required String semanticLabel`: What the chart shows, for a screen reader.
- `double size = 168`: Its width and height.
- `String? centerLabel`: A line under the total; null for none.
- `bool showTableToggle = false`: Whether a "Show data table" button stands under the chart.
- `String? labelHeader`: The heading of the table's first column, such as "Category".

## Its pieces

`GlossSlice(label, value, …)`: One slice of a `GlossPieChart`.

- `String label`: Its name.
- `double value`: Its size, as a share of all slices.
- `Color? color`: The colour; null takes the next of Gloss's five.

Used with it: [`GlossButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
          GlossPieChart(
            slices: [
              GlossSlice('Supplies', amounts[0]),
              GlossSlice('Travel', amounts[1]),
              GlossSlice('Fees', amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          GlossButton(
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```

# Pie or donut chart: `ComicPieChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`ComicBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`ComicMeter`](meter.md) for one part of a whole.

## How it is made

`ComicPieChart(…)`

- `required List<ComicSlice> slices`: The slices.
- `String? centre`: The text in the middle, such as the total.
- `String? unit`: A smaller text below `centre`, such as the unit.
- `String? semanticLabel`: The name for a screen reader; `centre` and `unit` when null.
- `bool showTableToggle = false`: Whether a section below the chart shows its values as a table.
- `String? labelHeader`: The heading of the table's first column, such as "Category"; null for none.

## Its pieces

`ComicSlice(label, amount, …)`: A slice of a `ComicPieChart`.

- `String label`: The label, also the name for a screen reader.
- `num amount`: The amount.
- `String? figure`: The text of the amount; the number when null.
- `String? share`: Its share as text, such as "25%".

Used with it: [`ComicButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:comic_ui/comic_ui.dart';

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
          ComicPieChart(
            slices: [
              ComicSlice('Supplies', amounts[0]),
              ComicSlice('Travel', amounts[1]),
              ComicSlice('Fees', amounts[2]),
            ],
            centre: '100',
            unit: 'budget',
          ),
          const SizedBox(height: 12),
          ComicButton(
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```

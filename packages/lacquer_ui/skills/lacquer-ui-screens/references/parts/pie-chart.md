# Pie or donut chart: `LacquerPieChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`LacquerBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`LacquerMeter`](meter.md) for one part of a whole.

## How it is made

`LacquerPieChart(…)`

- `required List<RawPieSlice> slices`: The slices.
- `required String semanticLabel`: The name for a screen reader.
- `String Function(double)? formatValue`: Writes a value; when null, a number in the app's language.
- `String? centerLabel`: The text in the middle, such as the total.
- `String? centerCaption`: A smaller text below `centerLabel`.
- `double size = 200`: The width and height.
- `double holeRadius = 0.6`: The size of the hole, from 0 for none to just under 1.
- `String? semanticSummary`: What a screen reader reads about the data; null builds a sentence from it.
- `ValueChanged<int?>? onActiveSliceChanged`: Called with the index of the picked slice, or with null when none is picked any more.
- `bool showTableToggle = false`: Whether a section below the chart shows its values as a table.
- `String? labelHeader`: The heading of the table's first column, such as "Month"; null for none.

Has to be true: `holeRadius >= 0 && holeRadius < 1`.

Used with it: [`LacquerButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core/ui_core.dart';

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
          LacquerPieChart(
            size: 170,
            slices: [
              RawPieSlice(label: 'Supplies', value: amounts[0]),
              RawPieSlice(label: 'Travel', value: amounts[1]),
              RawPieSlice(label: 'Fees', value: amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          LacquerButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}
```

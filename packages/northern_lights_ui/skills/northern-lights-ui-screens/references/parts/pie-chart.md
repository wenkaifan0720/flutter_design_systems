# Pie or donut chart: `AuroraDonutChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`AuroraBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`AuroraMeter`](meter.md) for one part of a whole.

## How it is made

`AuroraDonutChart(…)`

- `required List<RawPieSlice> slices`: The slices.
- `required String semanticLabel`: The name for a screen reader, which reads a summary of the values after it.
- `double size = 180`: The width of the ring.
- `Widget? center`: What is in the middle while no slice is chosen, such as the total.
- `bool legend = true`: Whether the names of the slices are shown, beside the ring or below it.
- `AuroraChartValueFormat? valueFormat`: How the values are written.
- `int? highlighted`: The slice that is lit while no other is chosen.
- `String? semanticSummary`: The summary for a screen reader; null takes one made from the values.
- `AuroraChartInteraction interaction = AuroraChartInteraction.tapAndDrag`: Which touches and clicks choose a slice.
- `ValueChanged<int?>? onActiveSliceChanged`: Called with the index of the chosen slice, or null when none is chosen any more.
- `VoidCallback? onShowTable`: Shows the values as a table.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`AuroraButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
      constraints: const BoxConstraints(maxWidth: 460),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$period · budget by category'),
          const SizedBox(height: 8),
          AuroraDonutChart(
            size: 168,
            slices: [
              AuroraPieSlice(label: 'Supplies', value: amounts[0]),
              AuroraPieSlice(label: 'Travel', value: amounts[1]),
              AuroraPieSlice(label: 'Fees', value: amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          AuroraButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}
```

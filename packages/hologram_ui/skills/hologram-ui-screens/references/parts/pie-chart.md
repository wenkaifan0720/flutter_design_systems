# Pie or donut chart: `HologramDonutChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`HologramBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`HologramMeter`](meter.md) for one part of a whole.

## How it is made

`HologramDonutChart(…)`

- `required List<HologramChartSlice> slices`: The slices.
- `required String semanticLabel`: The name for a screen reader.
- `double size = 168`: The width and height with a normal text size.
- `double thickness = 18`: The width of the ring.
- `String? centerLabel`: The text below the total in the middle, such as "Hours".
- `HologramChartValueFormat? valueFormat`: How the values are written.
- `String? semanticSummary`: What a screen reader says about the values; null describes them.
- `HologramChartInteraction interaction = HologramChartInteraction.tapAndDrag`: How it reacts to the pointer and to touch.
- `String? emptyLabel`: The text in the middle when there are no values; null uses "No results" in the user's language.
- `bool legend = true`: Whether there is a legend, beside the ring or below it when there is no room.
- `ValueChanged<int?>? onActiveSliceChanged`: Called with the index of the highlighted slice, or with null when there is none.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`HologramChartSlice(label, value, …)`: A slice of a `HologramDonutChart`.

- `String label`: The name.
- `double value`: The value, which is drawn as a share of the total.
- `Color? color`: The colour; null uses the next one of the theme.

Used with it: [`HologramButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
          HologramDonutChart(
            size: 170,
            centerLabel: 'total',
            valueFormat: const HologramChartValueFormat(prefix: r'$'),
            slices: [
              HologramChartSlice('Supplies', amounts[0]),
              HologramChartSlice('Travel', amounts[1]),
              HologramChartSlice('Fees', amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          HologramButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}
```

# Pie or donut chart: `PixelDonutChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`PixelBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`PixelMeter`](meter.md) for one part of a whole.

## How it is made

`PixelDonutChart(…)`

- `required List<PixelChartSlice> slices`: The slices, in order.
- `required String semanticLabel`: The name for a screen reader.
- `int size = 64`: The width in art pixels.
- `String? centerLabel`: The label under the total in the middle.
- `PixelChartValueFormat? valueFormat`: How a value is written; as a plain number when null.
- `String? semanticSummary`: A sentence about the values, for a screen reader; when null, one is made from them.
- `PixelChartInteraction interaction = PixelChartInteraction.tapAndDrag`: Which touches and clicks pick a slice.
- `String? emptyLabel`: Shown when there are no values; "No results" in the app's language when null.
- `bool legend = true`: Whether the names and values of the slices are below the ring.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`PixelChartSlice(label, value, …)`: A slice of a `PixelDonutChart`.

- `String label`: The label.
- `double value`: The value.
- `PixelRamp? ramp`: The colours; when null, the next ones of the theme.

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
          const PixelGapY(6),
          PixelDonutChart(
            size: 84,
            slices: [
              PixelChartSlice('Supplies', amounts[0]),
              PixelChartSlice('Travel', amounts[1]),
              PixelChartSlice('Fees', amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const PixelGapY(6),
          PixelButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}
```

# Pie or donut chart: `GlassPieChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`GlassBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`GlassMeter`](meter.md) for one part of a whole.

## How it is made

`GlassPieChart(…)`

- `required String semanticLabel`: What the chart shows ("Spending"), said first by a screen reader.
- `required List<GlassPieSlice> slices`: The slices, in order.
- `double innerRadius = 0`: The hole's radius as a share of the pie's: 0, a pie.
- `double angularInset = 0`: How far each slice's sides stand in from its neighbours', in points.
- `double cornerRadius = 0`: The radius of the slices' corners, in points.
- `RawChartValueFormat? valueFormat`: How the values are written for a screen reader; null: as the user's language writes numbers.
- `ValueChanged<int?>? onSelected`: Called with the slice picked, or null when the pick goes.
- `GlassPieCenterBuilder? centerBuilder`: What shows in the middle (the hole of a donut), as Apple's sample charts put the picked slice's name there; null: nothing.
- `bool enabled = true`: Whether a finger, a mouse or the keyboard picks a slice.
- `Brightness? brightness`: Light or dark; null follows the platform.

Has to be true: `innerRadius >= 0 && innerRadius < 1`; `angularInset >= 0`; `cornerRadius >= 0`.

## Its pieces

`GlassPieSlice(…)`: A slice of a `GlassPieChart`: its name, its value and, if it has one, its own colour.

- `required String label`: Its name ("Rent"), in the legend and said by a screen reader.
- `required double value`: Its value, 0 or more; its share is its part of all of them.
- `Color? color`: Its colour; null: the next of the system's (blue, green, orange, purple, red, cyan, yellow).

`RawChartValueFormat(…)`: How a chart writes its values, such as with a unit: on the axis, for a screen reader and in its table.

- `String prefix = ''`: The text before the number.
- `String suffix = ''`: The text after the number, such as a unit, with a space before it if it needs one.
- `int? fractionDigits`: The number of decimals; null uses as many as the ticks of the axis have, or up to 3.

Has to be true: `fractionDigits == null || fractionDigits >= 0`.

`RawChartValueFormat.custom(…)`: Writes what `builder` returns, such as "1.2k". Also takes `RawChartValueBuilder builder`. Without `prefix`, `suffix`.

Used with it: [`GlassButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
          SizedBox(
            height: 200,
            child: GlassPieChart(
              slices: [
                GlassPieSlice(label: 'Supplies', value: amounts[0]),
                GlassPieSlice(label: 'Travel', value: amounts[1]),
                GlassPieSlice(label: 'Fees', value: amounts[2]),
              ],
              semanticLabel: '$period budget by category',
            ),
          ),
          const SizedBox(height: 12),
          GlassButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}
```

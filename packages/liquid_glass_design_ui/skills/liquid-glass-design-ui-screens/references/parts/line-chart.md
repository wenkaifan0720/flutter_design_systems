# Line chart: `GlassLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`GlassBarChart`](bar-chart.md) for a few separate amounts.
- [`GlassSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`GlassLineChart(…)`

- `required String semanticLabel`: What the chart shows ("Sales by month"), said first by a screen reader.
- `required List<GlassChartSeries> series`: The values.
- `List<String>? categories`: The categories along x, one value each; null: the series' x, numbers.
- `bool showArea = false`: Whether the area under the line is filled, as AreaMark fills it.
- `bool showSymbols = false`: Whether each value is marked, each series with its own symbol.
- `bool includesZero = true`: Whether the value axis reaches 0.
- `RawChartValueFormat? valueFormat`: How the values are written; null: as the user's language writes numbers.
- `RawChartFormat? formatX`: How the numbers of x are written; null: as the user's language writes them, or the categories.
- `ValueChanged<int?>? onSelected`: Called with the value picked (its place in its series), or null when the pick goes.
- `GlassChartCalloutBuilder? calloutBuilder`: What the callout over a picked value shows; null: a `GlassChartCallout` of its x and value.
- `bool enabled = true`: Whether a finger, a mouse or the keyboard picks a value.
- `Brightness? brightness`: Light or dark; null follows the platform.

## Its pieces

`GlassChartCallout(…)`: The callout over a chart's picked value: `title` in the secondary grey over `value` in bold, on a light grey, dark in dark mode, with corners of 4.

- `required String title`: What was picked ("Wed").
- `required String value`: Its value ("6,100 steps").
- `Brightness? brightness`: Light or dark; null follows the platform.

`GlassChartSeries(…)`: A run of values a chart draws: its name, for the legend and a screen reader, and its values in order.

- `required String label`: Its name ("Steps"), in the legend and said by a screen reader.
- `required List<double?> values`: Its values in order; null leaves a gap.
- `List<double>? x`: Where each value stands along x, for a chart of numbers; null: on the chart's categories, or 0, 1, 2 … in order.
- `Color? color`: Its colour; null: the next of the system's (blue, green, orange, purple, red).

`RawChartValueFormat(…)`: How a chart writes its values, such as with a unit: on the axis, for a screen reader and in its table.

- `String prefix = ''`: The text before the number.
- `String suffix = ''`: The text after the number, such as a unit, with a space before it if it needs one.
- `int? fractionDigits`: The number of decimals; null uses as many as the ticks of the axis have, or up to 3.

Has to be true: `fractionDigits == null || fractionDigits >= 0`.

`RawChartValueFormat.custom(…)`: Writes what `builder` returns, such as "1.2k". Also takes `RawChartValueBuilder builder`. Without `prefix`, `suffix`.

Used with it: [`GlassButton`](button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class CompareBalances extends StatefulWidget {
  const CompareBalances({super.key});

  @override
  State<CompareBalances> createState() => _CompareBalancesState();
}

class _CompareBalancesState extends State<CompareBalances> {
  bool alternate = false;

  String get period => alternate ? 'February' : 'January';

  List<double?> get balances =>
      alternate ? const [86, 92, 98, 112] : const [90, 100, 94, 106];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text('$period · daily balance'),
          ),
          // Room for the callout over a picked value, 10 above the plot.
          const Padding(
            padding: EdgeInsets.only(top: 4, bottom: 10),
            child: Opacity(
              opacity: 0,
              child: GlassChartCallout(title: '', value: ''),
            ),
          ),
          SizedBox(
            height: 160,
            child: GlassLineChart(
              includesZero: false,
              categories: const ['1', '2', '3', '4'],
              series: [GlassChartSeries(label: 'Balance', values: balances)],
              semanticLabel: '$period daily balance',
            ),
          ),
          const SizedBox(height: 12),
          GlassButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```

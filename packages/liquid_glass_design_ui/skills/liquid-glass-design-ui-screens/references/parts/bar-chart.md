# Bar chart: `GlassBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`GlassLineChart`](line-chart.md) for many values over time.
- [`GlassPieChart`](pie-chart.md) for the parts of a whole.
- [`GlassHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`GlassBarChart(…)`

- `required String semanticLabel`: What the chart shows ("Steps this week"), said first by a screen reader.
- `required List<String> categories`: The categories along x, one bar each.
- `required List<GlassChartSeries> series`: The values; more than one series stack.
- `RawChartValueFormat? valueFormat`: How the values are written, on the axis, in the callout and for a screen reader; null: as the user's language writes numbers.
- `int? visibleCount`: How many categories are in view at once; fewer than all, and the bars scroll sideways.
- `int initialCategory = 0`: The first category in view when the bars scroll.
- `ValueChanged<int?>? onSelected`: Called with the category picked, or null when the pick goes.
- `GlassChartCalloutBuilder? calloutBuilder`: What the callout over a picked bar shows; null: a `GlassChartCallout` of its category and value.
- `bool enabled = true`: Whether a finger, a mouse or the keyboard picks a bar.
- `Brightness? brightness`: Light or dark; null follows the platform.

Has to be true: `visibleCount == null || visibleCount > 0`.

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

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class CompareQuarters extends StatefulWidget {
  const CompareQuarters({super.key});

  @override
  State<CompareQuarters> createState() => _CompareQuartersState();
}

class _CompareQuartersState extends State<CompareQuarters> {
  bool alternate = false;

  String get period => alternate ? 'Q2' : 'Q1';

  List<double?> get orders =>
      alternate ? const [18, 10, 24] : const [12, 20, 16];

  List<String> get months =>
      alternate ? const ['Apr', 'May', 'Jun'] : const ['Jan', 'Feb', 'Mar'];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text('$period · monthly orders'),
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
            child: GlassBarChart(
              categories: months,
              series: [GlassChartSeries(label: 'Orders', values: orders)],
              semanticLabel: '$period monthly orders',
            ),
          ),
          const SizedBox(height: 12),
          GlassButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
          ),
        ],
      ),
    ),
  );
}
```

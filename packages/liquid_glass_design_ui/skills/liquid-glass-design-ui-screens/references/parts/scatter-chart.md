# Scatter chart: `GlassScatterChart`

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [`GlassLineChart`](line-chart.md) for one value over time.
- [`GlassBarChart`](bar-chart.md) for one value of each item.

## How it is made

`GlassScatterChart(…)`

- `required String semanticLabel`: What the chart shows ("Height and stride"), said first by a screen reader.
- `required List<GlassChartSeries> series`: The points: each series' `GlassChartSeries.x` and values.
- `bool includesZero = true`: Whether both scales reach 0.
- `RawChartValueFormat? valueFormat`: How the values are written; null: as the user's language writes numbers.
- `RawChartFormat? formatX`: How the numbers of x are written; null: as the user's language writes them.
- `ValueChanged<RawChartPointRef?>? onSelected`: Called with the point picked (its series and its place in it), or null when the pick goes.
- `GlassChartCalloutBuilder? calloutBuilder`: What the callout over a picked point shows; null: a `GlassChartCallout` of its x and value.
- `bool enabled = true`: Whether a finger, a mouse or the keyboard picks a point.
- `Brightness? brightness`: Light or dark; null follows the platform.

## Its pieces

`GlassChartSeries(…)`: A run of values a chart draws: its name, for the legend and a screen reader, and its values in order.

- `required String label`: Its name ("Steps"), in the legend and said by a screen reader.
- `required List<double?> values`: Its values in order; null leaves a gap.
- `List<double>? x`: Where each value stands along x, for a chart of numbers; null: on the chart's categories, or 0, 1, 2 … in order.
- `Color? color`: Its colour; null: the next of the system's (blue, green, orange, purple, red).

`RawChartPointRef(series, index)`: A point in a chart, by its series and its place in it.

- `int series`: The place of the series in `RawChart.series`.
- `int index`: The place of the point in its series.

`RawChartValueFormat(…)`: How a chart writes its values, such as with a unit: on the axis, for a screen reader and in its table.

- `String prefix = ''`: The text before the number.
- `String suffix = ''`: The text after the number, such as a unit, with a space before it if it needs one.
- `int? fractionDigits`: The number of decimals; null uses as many as the ticks of the axis have, or up to 3.

Has to be true: `fractionDigits == null || fractionDigits >= 0`.

`RawChartValueFormat.custom(…)`: Writes what `builder` returns, such as "1.2k". Also takes `RawChartValueBuilder builder`. Without `prefix`, `suffix`.

## Compare pets' age and weight

Cats and dogs by age and weight. Point at the chart to pick the nearest pet; each series has its own mark, so colour is not the only way to tell them apart.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// Age in years against weight in kilograms.
const _pets = [
  GlassChartSeries(
    label: 'Cats',
    x: [1, 2, 4, 6, 9, 12],
    values: [3.2, 4.1, 4.6, 5.0, 4.4, 3.9],
  ),
  GlassChartSeries(
    label: 'Dogs',
    x: [1, 3, 5, 7, 10, 13],
    values: [9, 22, 28, 25, 30, 18],
  ),
];

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480, maxHeight: 240),
    child: GlassScatterChart(
      semanticLabel: 'Age and weight',
      series: _pets,
      formatX: (age) => '${age.round()} y',
      valueFormat: const RawChartValueFormat(suffix: ' kg', fractionDigits: 1),
    ),
  );
}
```

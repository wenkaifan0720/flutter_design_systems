# Scatter chart: `CarbonScatter`

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [`CarbonLineChart`](line-chart.md) for one value over time.
- [`CarbonBarChart`](bar-chart.md) for one value of each item.

## How it is made

`CarbonScatter(…)`

- `required List<RawChartSeries> series`: The series, the points of each in the order of their x.
- `required String semanticLabel`: The name for a screen reader.
- `String Function(double)? formatX`: The text of an x value; null writes the plain number.
- `String Function(double)? formatY`: The text of a y value; null writes the plain number.
- `RawChartValueFormat? valueFormat`: How a y value is written, such as with a unit, in place of `formatY`.
- `String? semanticSummary`: What a screen reader reads about the data; null builds a sentence from it.
- `double height = 240`: The height of the chart with its labels, but without the legend.
- `ValueChanged<RawChartPointRef?>? onActivePointChanged`: Called with the point that is picked, or with null when none is.
- `RawChartInteraction interaction = RawChartInteraction.tapAndDrag`: Which touches pick a point.
- `VoidCallback? onShowTable`: Called when somebody asks a screen reader for the values as a table; null doesn't offer it.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.

## Its pieces

`RawChartInteraction`: `tapAndDrag`, `tapOnly`, `dragOnly`, `hoverOnly`

`RawChartPointRef(series, index)`: A point in a chart, by its series and its place in it.

- `int series`: The place of the series in `RawChart.series`.
- `int index`: The place of the point in its series.

`RawChartSeries(…)`: A line, an area or a set of bars in a chart: a name and its points.

- `required String label`: The name, for a legend and a screen reader.
- `required List<RawChartPoint> points`: The points, in order of their x values.

`RawChartValueFormat(…)`: How a chart writes its values, such as with a unit: on the axis, for a screen reader and in its table.

- `String prefix = ''`: The text before the number.
- `String suffix = ''`: The text after the number, such as a unit, with a space before it if it needs one.
- `int? fractionDigits`: The number of decimals; null uses as many as the ticks of the axis have, or up to 3.

Has to be true: `fractionDigits == null || fractionDigits >= 0`.

`RawChartValueFormat.custom(…)`: Writes what `builder` returns, such as "1.2k". Also takes `RawChartValueBuilder builder`. Without `prefix`, `suffix`.

## Compare pets' age and weight

Cats and dogs by age and weight. Point at the chart to pick the nearest pet; each series has its own mark, so colour is not the only way to tell them apart.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: const CarbonScatter(
      semanticLabel: 'Age and weight',
      // Age in years across, weight in kilograms up; each series in order
      // of age.
      series: [
        CarbonChartSeries(
          label: 'Cats',
          points: [
            CarbonChartPoint(1.2, 3.6),
            CarbonChartPoint(2.6, 4.4),
            CarbonChartPoint(4.1, 4.9),
            CarbonChartPoint(6.5, 5.2),
            CarbonChartPoint(9, 4.6),
          ],
        ),
        CarbonChartSeries(
          label: 'Dogs',
          points: [
            CarbonChartPoint(0.8, 8.5),
            CarbonChartPoint(2, 21),
            CarbonChartPoint(3.5, 18.4),
            CarbonChartPoint(5.2, 27.3),
            CarbonChartPoint(7.8, 24.1),
            CarbonChartPoint(10.5, 19.6),
          ],
        ),
      ],
    ),
  );
}
```

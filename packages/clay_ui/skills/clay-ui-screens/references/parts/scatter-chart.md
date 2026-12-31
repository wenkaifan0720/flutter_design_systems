# Scatter chart: `ClayScatter`

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [`ClayLineChart`](line-chart.md) for one value over time.
- [`ClayBarChart`](bar-chart.md) for one value of each item.

## How it is made

`ClayScatter(…)`

- `required List<RawChartSeries> series`: The series, each with its points in the order of x.
- `required String semanticLabel`: The name for a screen reader.
- `String Function(double)? formatX`: Writes an x value; null writes the number in the user's language.
- `String Function(double)? formatY`: Writes a y value; null writes the number in the user's language.
- `RawChartValueFormat? valueFormat`: How a y value is written beside a picked point and for a screen reader, in place of `formatY`.
- `String? semanticSummary`: A sentence on what the data shows, for a screen reader; null makes one from the data.
- `double height = 240`: The height, with the labels of the axes.
- `ValueChanged<RawChartPointRef?>? onActivePointChanged`: Called with the picked point, or null when there is none.
- `RawChartInteraction interaction = RawChartInteraction.tapAndDrag`: What a press does.
- `VoidCallback? onShowTable`: Called when a screen reader asks for the values as a table; null doesn't offer it.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.

## Its pieces

`RawChartInteraction`: `tapAndDrag`, `tapOnly`, `dragOnly`, `hoverOnly`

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
import 'package:clay_ui/clay_ui.dart';

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: const ClayScatter(
      semanticLabel: 'Age and weight',
      // Age in years across, weight in kilograms up; each series in order
      // of age.
      series: [
        ClayChartSeries(
          label: 'Cats',
          points: [
            ClayChartPoint(1.2, 3.6),
            ClayChartPoint(2.6, 4.4),
            ClayChartPoint(4.1, 4.9),
            ClayChartPoint(6.5, 5.2),
            ClayChartPoint(9, 4.6),
          ],
        ),
        ClayChartSeries(
          label: 'Dogs',
          points: [
            ClayChartPoint(0.8, 8.5),
            ClayChartPoint(2, 21),
            ClayChartPoint(3.5, 18.4),
            ClayChartPoint(5.2, 27.3),
            ClayChartPoint(7.8, 24.1),
            ClayChartPoint(10.5, 19.6),
          ],
        ),
      ],
    ),
  );
}
```

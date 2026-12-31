# Scatter chart: `NeumorphicScatterChart`

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [`NeumorphicLineChart`](line-chart.md) for one value over time.
- [`NeumorphicBarChart`](bar-chart.md) for one value of each item.

## How it is made

`NeumorphicScatterChart(…)`

- `required List<RawChartSeries> series`: The series of points.
- `required String semanticLabel`: The name for a screen reader.
- `double height = 220`: The height of the chart with its labels.
- `RawChartFormat? formatX`: Writes an x value; null writes the number in the user's language.
- `RawChartFormat? formatY`: Writes a y value, in place of `valueFormat`.
- `RawChartValueFormat? valueFormat`: Writes a y value with its unit; null writes the number in the user's language.
- `String? semanticSummary`: A sentence about the data, for a screen reader; null makes one from the data.
- `String? emptyLabel`: The text of a chart without points; null says "No results" in the user's language.
- `ValueChanged<RawChartPointRef?>? onActivePointChanged`: Called with the picked point, or with null when none is picked any more.
- `VoidCallback? onShowTable`: Called by a screen reader's "Show data table"; null has no such action.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `RawChartInteraction interaction = RawChartInteraction.tapAndDrag`: What a finger or a click does: it picks a point, or, with `RawChartInteraction.dragOnly` or `RawChartInteraction.hoverOnly`, a tap goes to a card round the chart.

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
import 'package:neumorphism_ui/neumorphism_ui.dart';

// Age in years against weight in kilograms.
const _pets = [
  RawChartSeries(
    label: 'Cats',
    points: [
      RawChartPoint(1, 3.2),
      RawChartPoint(2, 4.1),
      RawChartPoint(4, 4.6),
      RawChartPoint(6, 5.0),
      RawChartPoint(9, 4.4),
      RawChartPoint(12, 3.9),
    ],
  ),
  RawChartSeries(
    label: 'Dogs',
    points: [
      RawChartPoint(1, 9),
      RawChartPoint(3, 22),
      RawChartPoint(5, 28),
      RawChartPoint(7, 25),
      RawChartPoint(10, 30),
      RawChartPoint(13, 18),
    ],
  ),
];

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: NeumorphicScatterChart(
      semanticLabel: 'Age and weight',
      series: _pets,
      formatX: (age) => '${age.round()} y',
      valueFormat: const RawChartValueFormat(suffix: ' kg', fractionDigits: 1),
    ),
  );
}
```

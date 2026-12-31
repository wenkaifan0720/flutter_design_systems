# Scatter chart: `PixelScatterChart`

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [`PixelLineChart`](line-chart.md) for one value over time.
- [`PixelBarChart`](bar-chart.md) for one value of each item.

## How it is made

`PixelScatterChart(…)`

- `required List<PixelScatterSeries> series`: The series.
- `required String semanticLabel`: The name for a screen reader.
- `int height = 80`: The height in art pixels, with the labels but without the names of the series.
- `PixelChartValueFormat? valueFormat`: How `y` values are written, such as with a unit; null writes only the number.
- `String Function(double)? formatX`: Writes a value of x; when null, a number in the app's language.
- `String? semanticSummary`: What a screen reader reads about the data; null builds a sentence from it.
- `PixelChartInteraction interaction = PixelChartInteraction.tapAndDrag`: Which touches and clicks pick a point.
- `String? emptyLabel`: Shown when there are no points; "No results" in the app's language when null.
- `ValueChanged<PixelChartPoint?>? onActivePointChanged`: Called with the picked point, or with null when none is picked any more.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`PixelScatterSeries(label, points, …)`: A series of a `PixelScatterChart`: a name and its points.

- `String label`: The name, below the chart and beside a picked point.
- `List<(double, double)> points`: The points, each with an x and a y.
- `PixelRamp? ramp`: The colours; when null, the next ones of the theme.

## Compare pets' age and weight

Cats and dogs by age and weight. Point at the chart to pick the nearest pet; each series has its own mark, so colour is not the only way to tell them apart.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

// Age in years against weight in kilograms.
const _pets = [
  PixelScatterSeries('Cats', [
    (1, 3.2),
    (2, 4.1),
    (4, 4.6),
    (6, 5.0),
    (9, 4.4),
    (12, 3.9),
  ]),
  PixelScatterSeries('Dogs', [
    (1, 9),
    (3, 22),
    (5, 28),
    (7, 25),
    (10, 30),
    (13, 18),
  ]),
];

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: const PixelScatterChart(
      semanticLabel: 'Age and weight',
      series: _pets,
      valueFormat: PixelChartValueFormat(suffix: ' kg', fractionDigits: 1),
    ),
  );
}
```

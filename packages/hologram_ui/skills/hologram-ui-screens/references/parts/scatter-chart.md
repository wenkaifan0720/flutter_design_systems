# Scatter chart: `HologramScatterChart`

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [`HologramLineChart`](line-chart.md) for one value over time.
- [`HologramBarChart`](bar-chart.md) for one value of each item.

## How it is made

`HologramScatterChart(…)`

- `required List<HologramScatterSeries> series`: The series.
- `required String semanticLabel`: The name for a screen reader.
- `double height = 200`: The height, with the labels.
- `HologramChartValueFormat? valueFormat`: How the y values are written.
- `String Function(double)? formatX`: The text for an x value; null writes the number as in the user's language.
- `String? semanticSummary`: What a screen reader says about the values; null describes them.
- `HologramChartInteraction interaction = HologramChartInteraction.tapAndDrag`: How it reacts to the pointer and to touch.
- `String? emptyLabel`: The text when there are no values; null uses "No results" in the user's language.
- `ValueChanged<HologramChartPoint?>? onActivePointChanged`: Called with the highlighted point, or with null when there is none.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`HologramScatterSeries(label, points, …)`: A series of points in a `HologramScatterChart`, with a name.

- `String label`: The name.
- `List<(double, double)> points`: The points, each with its x and y.
- `Color? color`: The colour; null uses the next one of the theme.

## Compare pets' age and weight

Cats and dogs by age and weight. Point at the chart to pick the nearest pet; each series has its own mark, so colour is not the only way to tell them apart.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: HologramScatterChart(
      semanticLabel: 'Age and weight',
      valueFormat: const HologramChartValueFormat(suffix: ' kg'),
      formatX: (years) => '${years.round()} years',
      // Age in years across, weight in kilograms up; each series in order
      // of age.
      series: const [
        HologramScatterSeries('Cats', [
          (1.2, 3.6),
          (2.6, 4.4),
          (4.1, 4.9),
          (6.5, 5.2),
          (9, 4.6),
        ]),
        HologramScatterSeries('Dogs', [
          (0.8, 8.5),
          (2, 21),
          (3.5, 18.4),
          (5.2, 27.3),
          (7.8, 24.1),
          (10.5, 19.6),
        ]),
      ],
    ),
  );
}
```

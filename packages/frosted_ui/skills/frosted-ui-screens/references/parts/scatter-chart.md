# Scatter chart: `FrostedScatter`

A scatter chart plots each item by two values, one across and one up, so a relation between them shows as the shape of the cloud. Use it to compare two measures over many items; use a line chart when the values follow one another in time.

## How it is made

`FrostedScatter(…)`

- `required List<RawChartSeries> series`: The data, FrostedChartSeries of FrostedChartPoint, each series' points in order along x.
- `required String semanticLabel`: Its name, said first: Age and weight.
- `String Function(double)? formatX`: How an x value is written on the axis and in the readout.
- `String Function(double)? formatY`: How a y value is written on the axis and in the readout.
- `RawChartValueFormat? valueFormat`: How a value is written for a screen reader and the readout, in place of `formatY`.
- `String? semanticSummary`: The data in a sentence for a screen reader.
- `double height = 240`: The plot's height, its axes' words included.
- `ValueChanged<RawChartPointRef?>? onActivePointChanged`: Called with the point picked, or null when none is.
- `RawChartInteraction interaction = RawChartInteraction.tapAndDrag`: Which touches and clicks pick a point: dragOnly leaves a tap to a card.
- `VoidCallback? onShowTable`: Shows the points as a table ("Show data table").
- `FocusNode? focusNode`
- `bool autofocus = false`

## Compare pets' age and weight

Cats and dogs by age and weight. Point at the chart to pick the nearest pet; each series has its own mark, so colour is not the only way to tell them apart.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: const FrostedScatter(
      semanticLabel: 'Age and weight',
      // Age in years across, weight in kilograms up; each series in order
      // of age.
      series: [
        RawChartSeries(
          label: 'Cats',
          points: [
            RawChartPoint(1.2, 3.6),
            RawChartPoint(2.6, 4.4),
            RawChartPoint(4.1, 4.9),
            RawChartPoint(6.5, 5.2),
            RawChartPoint(9, 4.6),
          ],
        ),
        RawChartSeries(
          label: 'Dogs',
          points: [
            RawChartPoint(0.8, 8.5),
            RawChartPoint(2, 21),
            RawChartPoint(3.5, 18.4),
            RawChartPoint(5.2, 27.3),
            RawChartPoint(7.8, 24.1),
            RawChartPoint(10.5, 19.6),
          ],
        ),
      ],
    ),
  );
}
```

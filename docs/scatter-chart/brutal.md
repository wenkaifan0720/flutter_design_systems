# Scatter chart in Brutalism

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/brutal.md) for one value over time.
- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/brutal.md) for one value of each item.

Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`. Setup, styles and palettes: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md).

## Compare pets' age and weight

```dart
import 'package:brutal_ui/brutal_ui.dart';

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: const BrutalScatter(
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

void main() => runApp(
  const BrutalApp(
    home: Center(child: ComparePets()),
  ),
);
```

## Parameters

- `series`: The series, with their points in the order of their x values.
- `semanticLabel`: The name for a screen reader, such as "Steps by sleep".
- `formatX`: Writes an x value.
- `formatY`: Writes a y value.
- `valueFormat`: Writes a y value for a screen reader and beside a selected point, instead of `formatY`.
- `height`: The height with the labels of the axes.
- `interaction`: Which taps and drags select a point.
- `onShowTable`: Shows the values as a table, for a screen reader; null doesn't offer it.

API: [BrutalScatter](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/BrutalScatter-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point in the order of the lower axis, and Up and Down to the nearest point of the other series. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked, such as "2.6, Cats: 4.4". In most design systems your app can offer the values as a table, with `onShowTable`.
- **Direction and type.** In right-to-left text the values run from the right. The labels on the axes grow with larger text.

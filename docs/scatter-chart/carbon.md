# Scatter chart in IBM Carbon

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/carbon.md) for one value over time.
- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/carbon.md) for one value of each item.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Compare pets' age and weight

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

void main() => runApp(
  const CarbonApp(
    home: Center(child: ComparePets()),
  ),
);
```

## Parameters

- `series`: The series, the points of each in the order of their x.
- `semanticLabel`: The name for a screen reader.
- `formatX`: The text of an x value; null writes the plain number.
- `formatY`: The text of a y value; null writes the plain number.
- `valueFormat`: How a y value is written, such as with a unit, in place of `formatY`.
- `height`: The height of the chart with its labels, but without the legend.
- `interaction`: Which touches pick a point.
- `onShowTable`: Called when somebody asks a screen reader for the values as a table; null doesn't offer it.

API: [CarbonScatter](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonScatter-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point in the order of the lower axis, and Up and Down to the nearest point of the other series. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked, such as "2.6, Cats: 4.4". In most design systems your app can offer the values as a table, with `onShowTable`.
- **Direction and type.** In right-to-left text the values run from the right. The labels on the axes grow with larger text.

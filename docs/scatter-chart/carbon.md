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

- `series`: The data, CarbonChartSeries of CarbonChartPoint, each series' points in order along x.
- `semanticLabel`: Its name, said first: Age and weight.
- `formatX, formatY, valueFormat`: How the axes and the readout write the values.
- `height`: The plot's height, its axes' words included.
- `interaction`: Which touches and clicks pick a point: dragOnly leaves a tap to a card.
- `onShowTable`: Shows the points as a table ("Show data table").
- `marks`: Filled dots in Carbon's categorical palette on the hairline grid; the picked dot grows on a ruler down to the x axis, the other series fade to 30% and Carbon's tooltip reads it.

API: [CarbonScatter](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonScatter-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right step through the points in order of age; Up and Down move to the other series at the nearest age.
- **Screen readers.** The chart reads a summary, then the picked point, such as "2.6, Cats: 4.4". "Show data table" opens the points as a table.
- **Direction and type.** In right-to-left text the values grow to the left. At 200% text the axis labels grow and the plot keeps its points.

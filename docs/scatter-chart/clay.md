# Scatter chart in Claymorphism

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/clay.md) for one value over time.
- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/clay.md) for one value of each item.

Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`. Setup, styles and palettes: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md).

## Compare pets' age and weight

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

void main() => runApp(
  const ClayApp(
    home: Center(child: ComparePets()),
  ),
);
```

## Parameters

- `series`: The data, ClayChartSeries of ClayChartPoint, each series' points in order along x.
- `semanticLabel`: Its name, said first: Age and weight.
- `formatX, formatY, valueFormat`: How the axes and the readout write the values.
- `height`: The plot's height, its axes' words included.
- `interaction`: Which touches and clicks pick a point: dragOnly leaves a tap to a card.
- `onShowTable`: Shows the points as a table ("Show data table").
- `marks`: Each point a small ball of clay in its series' colour, each series its own shape (a ball, a pillow, a diamond), over pressed grid grooves; the picked one rises.

API: [ClayScatter](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClayScatter-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right step through the points in order of age; Up and Down move to the other series at the nearest age.
- **Screen readers.** The chart reads a summary, then the picked point, such as "2.6, Cats: 4.4". "Show data table" opens the points as a table.
- **Direction and type.** In right-to-left text the values grow to the left. At 200% text the axis labels grow and the plot keeps its points.

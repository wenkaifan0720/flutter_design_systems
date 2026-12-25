# Scatter chart in Cyberdeck

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/cyberdeck.md) for one value over time.
- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/cyberdeck.md) for one value of each item.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Compare pets' age and weight

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: const CyberdeckScatter(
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
  const CyberdeckApp(
    home: Center(child: ComparePets()),
  ),
);
```

## Parameters

- `series`: The data, ui_core's RawChartSeries of RawChartPoint (cyberdeck_ui exports both, as its line and bar charts take), each series' points in order along x.
- `semanticLabel`: Its name, said first: Age and weight.
- `formatX, formatY, valueFormat`: How the axes and the readout write the values.
- `height`: The plot's height, its axes' words included.
- `interaction`: Which touches and clicks pick a point: dragOnly leaves a tap to a card.
- `onShowTable`: Shows the points as a table ("Show data table").
- `marks`: Each point a node in its series' ink, as the line chart marks its points, each series its own shape (square, diamond, hollow square), over dashed HUD rules with solid axes and bracketed corners; the picked node lights in the focus colour, bracketed.

API: [CyberdeckScatter](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckScatter-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right step through the points in order of age; Up and Down move to the other series at the nearest age.
- **Screen readers.** The chart reads a summary, then the picked point, such as "2.6, Cats: 4.4". "Show data table" opens the points as a table.
- **Direction and type.** In right-to-left text the values grow to the left. At 200% text the axis labels grow and the plot keeps its points.

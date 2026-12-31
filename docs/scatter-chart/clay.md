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

- `series`: The series, each with its points in the order of x.
- `semanticLabel`: The name for a screen reader.
- `formatX`: Writes an x value; null writes the number in the user's language.
- `formatY`: Writes a y value; null writes the number in the user's language.
- `valueFormat`: How a y value is written beside a picked point and for a screen reader, in place of `formatY`.
- `height`: The height, with the labels of the axes.
- `interaction`: What a press does.
- `onShowTable`: Called when a screen reader asks for the values as a table; null doesn't offer it.

API: [ClayScatter](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClayScatter-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point in the order of the lower axis, and Up and Down to the nearest point of the other series. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked, such as "2.6, Cats: 4.4". In most design systems your app can offer the values as a table, with `onShowTable`.
- **Direction and type.** In right-to-left text the values run from the right. The labels on the axes grow with larger text.

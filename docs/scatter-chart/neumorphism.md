# Scatter chart in Neumorphism

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/neumorphism.md) for one value over time.
- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/neumorphism.md) for one value of each item.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Compare pets' age and weight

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

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: ComparePets()),
  ),
);
```

## Parameters

- `series`: The series of points.
- `semanticLabel`: The name for a screen reader.
- `formatX`: Writes an x value; null writes the number in the user's language.
- `formatY`: Writes a y value, in place of `valueFormat`.
- `valueFormat`: Writes a y value with its unit; null writes the number in the user's language.
- `height`: The height of the chart with its labels.
- `onShowTable`: Called by a screen reader's "Show data table"; null has no such action.
- `interaction`: What a finger or a click does: it picks a point, or, with `RawChartInteraction.dragOnly` or `RawChartInteraction.hoverOnly`, a tap goes to a card round the chart.

API: [NeumorphicScatterChart](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicScatterChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point in the order of the lower axis, and Up and Down to the nearest point of the other series. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked, such as "2.6, Cats: 4.4". In most design systems your app can offer the values as a table, with `onShowTable`.
- **Direction and type.** In right-to-left text the values run from the right. The labels on the axes grow with larger text.

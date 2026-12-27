# Scatter chart in One UI

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/one_ui.md) for one value over time.
- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/one_ui.md) for one value of each item.

Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui), added with `flutter pub add one_design_ui`. Setup, styles and palettes: [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui.md).

## Compare pets' age and weight

Point at the chart to pick the nearest point and read its values. Each group has its own marker shape.

```dart
import 'package:one_design_ui/one_design_ui.dart';

// Age in years against weight in kilograms.
const _pets = {
  'Cats': [(1, 3.2), (2, 4.1), (4, 4.6), (6, 5.0), (9, 4.4), (12, 3.9)],
  'Dogs': [(1, 9.0), (3, 22.0), (5, 28.0), (7, 25.0), (10, 30.0), (13, 18.0)],
};

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: OneScatterChart(
      semanticLabel: 'Age and weight',
      series: [
        for (final MapEntry(key: kind, value: pets) in _pets.entries)
          OneChartSeries(
            label: kind,
            points: [
              for (final (age, kg) in pets) OneChartPoint(age.toDouble(), kg),
            ],
          ),
      ],
      formatX: (age) => '${age.round()} y',
      valueFormat: const OneChartValueFormat(suffix: ' kg', fractionDigits: 1),
    ),
  );
}

void main() => runApp(
  const OneApp(
    home: Center(child: ComparePets()),
  ),
);
```

## Parameters

- `series`: The groups. Each `OneChartSeries` has a label and points with an x and a y.
- `semanticLabel`: What the chart shows, for a screen reader.
- `formatX`: How values are written on the horizontal axis.
- `valueFormat`: How values are written on the axis and next to the picked point.
- `height`: The height of the chart.
- `onActivePointChanged`: Called with the picked point as the pointer or the arrow keys move.

API: [OneScatterChart](https://pub.dev/documentation/one_design_ui/latest/one_design_ui/OneScatterChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right step through the points in order of age; Up and Down move to the other series at the nearest age.
- **Screen readers.** The chart reads a summary, then the picked point, such as "2.6, Cats: 4.4". "Show data table" opens the points as a table.
- **Direction and type.** In right-to-left text the values grow to the left. At 200% text the axis labels grow and the plot keeps its points.

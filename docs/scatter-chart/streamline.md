# Scatter chart in Streamline

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/streamline.md) for one value over time.
- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/streamline.md) for one value of each item.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Compare pets' age and weight

The point nearest the pointer lights up and a tag reads it. The arrow keys move the pick.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
    child: StreamlineScatterChart(
      semanticLabel: 'Age and weight',
      series: [
        for (final MapEntry(key: kind, value: pets) in _pets.entries)
          StreamlineChartSeries(
            label: kind,
            points: [
              for (final (age, kg) in pets)
                StreamlineChartPoint(age.toDouble(), kg),
            ],
          ),
      ],
      formatX: (age) => '${age.round()} y',
      formatY: (kg) => '${kg.toStringAsFixed(1)} kg',
    ),
  );
}

void main() => runApp(
  const StreamlineApp(
    home: Center(child: ComparePets()),
  ),
);
```

## Parameters

- `series`: The series.
- `semanticLabel`: The name for a screen reader.
- `formatX`: Writes an x value.
- `formatY`: Writes a y value.
- `yIncludesZero`: Whether the y scale starts at zero.
- `height`: The height of the chart.
- `semanticSummary`: A sentence on what the data shows, for a screen reader; null makes one from the data.
- `onActivePointChanged`: Called with the picked point, or with null when none is picked any more.
- `emptyLabel`: The text in a chart without values; null says "No results" in the user's language.

API: [StreamlineScatterChart](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineScatterChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right step through the points in order of age; Up and Down move to the other series at the nearest age.
- **Screen readers.** The chart reads a summary, then the picked point, such as "2.6, Cats: 4.4". "Show data table" opens the points as a table.
- **Direction and type.** In right-to-left text the values grow to the left. At 200% text the axis labels grow and the plot keeps its points.

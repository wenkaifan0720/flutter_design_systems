# Scatter chart in WeUI

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/weui.md) for one value over time.
- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/weui.md) for one value of each item.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Compare pets' age and weight

Point at the chart to pick the nearest point and read its values.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
    child: WeScatterChart(
      semanticLabel: 'Age and weight',
      series: [
        for (final MapEntry(key: kind, value: pets) in _pets.entries)
          WeChartSeries(
            label: kind,
            points: [
              for (final (age, kg) in pets) WeChartPoint(age.toDouble(), kg),
            ],
          ),
      ],
      formatX: (age) => '${age.round()} y',
      valueFormat: const WeChartValueFormat(suffix: ' kg', fractionDigits: 1),
    ),
  );
}

void main() => runApp(
  const WeApp(
    home: Center(child: ComparePets()),
  ),
);
```

## Parameters

- `series`: The groups: each a `WeChartSeries` of points at x and y.
- `semanticLabel`: What the chart shows, for a screen reader.
- `formatX`: Writes an x value; null, the reader's numbers.
- `valueFormat`: How a value is written on the axis and in the readout.
- `height`: The chart's height.
- `onActivePointChanged`: Receives the picked point as a pointer or the arrow keys move.
- `highlighted`: The point with a mark while none is picked.
- `emptyLabel`: What stands in the chart while there is no data.
- `yIncludesZero`: Whether the scale of the values begins at 0.
- `semanticSummary`: What a screen reader hears of the data; null: a sentence built from it.
- `interaction`: What touches and clicks do: `WeChartInteraction.tapOnly` leaves drags to a list that scrolls.
- `onShowTable`: Called when a screen reader asks for the data as a table.

API: [WeScatterChart](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeScatterChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right step through the points in order of age; Up and Down move to the other series at the nearest age.
- **Screen readers.** The chart reads a summary, then the picked point, such as "2.6, Cats: 4.4". "Show data table" opens the points as a table.
- **Direction and type.** In right-to-left text the values grow to the left. At 200% text the axis labels grow and the plot keeps its points.

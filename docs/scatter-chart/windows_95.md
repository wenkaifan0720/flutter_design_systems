# Scatter chart in Windows 95

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/windows_95.md) for one value over time.
- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/windows_95.md) for one value of each item.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Compare pets' age and weight

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
    child: Win95ScatterChart(
      semanticLabel: 'Age and weight',
      series: [
        for (final MapEntry(key: kind, value: pets) in _pets.entries)
          Win95ChartSeries(
            label: kind,
            points: [
              for (final (age, kg) in pets) Win95ChartPoint(age.toDouble(), kg),
            ],
          ),
      ],
      formatX: (age) => '${age.round()} y',
      valueFormat: const Win95ChartValueFormat(
        suffix: ' kg',
        fractionDigits: 1,
      ),
    ),
  );
}

void main() => runApp(
  const Win95App(
    home: Center(child: ComparePets()),
  ),
);
```

## Parameters

- `series`: The numbers.
- `semanticLabel`: What a screen reader calls the chart.
- `formatX`: Writes the x values.
- `yIncludesZero`: Whether the scale of the y values begins at 0.
- `height`: The height of the chart without the names of its series.
- `valueFormat`: Writes the values, such as with a unit.
- `semanticSummary`: What a screen reader says about the numbers as a whole.
- `emptyLabel`: What stands in the chart when there are no numbers.
- `onActivePointChanged`: Called with the point under the pointer, or null.
- `onShowTable`: Opens the numbers as a table.

API: [Win95ScatterChart](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95ScatterChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point in the order of the lower axis, and Up and Down to the nearest point of the other series. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked, such as "2.6, Cats: 4.4". In most design systems your app can offer the values as a table, with `onShowTable`.
- **Direction and type.** In right-to-left text the values run from the right. The labels on the axes grow with larger text.

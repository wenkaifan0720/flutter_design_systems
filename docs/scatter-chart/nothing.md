# Scatter chart in Nothing OS

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/nothing.md) for one value over time.
- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/nothing.md) for one value of each item.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Compare pets' age and weight

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
    child: NothingScatterChart(
      semanticLabel: 'Age and weight',
      series: [
        for (final MapEntry(key: kind, value: pets) in _pets.entries)
          NothingChartSeries(
            label: kind,
            points: [
              for (final (age, kg) in pets)
                NothingChartPoint(age.toDouble(), kg),
            ],
          ),
      ],
      formatX: (age) => '${age.round()} y',
      valueFormat: const NothingChartValueFormat(
        suffix: ' kg',
        fractionDigits: 1,
      ),
    ),
  );
}

void main() => runApp(
  const NothingApp(
    home: Center(child: ComparePets()),
  ),
);
```

## Parameters

- `series`: The series, each with its points in the order of x.
- `semanticLabel`: The name for a screen reader, which reads a summary of the values after it.
- `formatX`: Writes an x value; null writes numbers in the app's language.
- `valueFormat`: How the values are written.
- `height`: The height, without the names of the series below; null is 200, or what the rows of a `NothingBarChart` need.
- `onActivePointChanged`: Called with the chosen point, or null when none is chosen any more.
- `yIncludesZero`: Whether the scale of the values starts at 0.

API: [NothingScatterChart](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingScatterChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point in the order of the lower axis, and Up and Down to the nearest point of the other series. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked, such as "2.6, Cats: 4.4". In most design systems your app can offer the values as a table, with `onShowTable`.
- **Direction and type.** In right-to-left text the values run from the right. The labels on the axes grow with larger text.

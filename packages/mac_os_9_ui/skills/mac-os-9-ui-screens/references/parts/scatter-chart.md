# Scatter chart: `MacOs9ScatterChart`

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [`MacOs9LineChart`](line-chart.md) for one value over time.
- [`MacOs9BarChart`](bar-chart.md) for one value of each item.

## How it is made

`MacOs9ScatterChart(…)`

- `required List<RawChartSeries> series`: The numbers.
- `required String semanticLabel`: What a screen reader calls the chart.
- `String Function(double)? formatX`: Writes the x values.
- `bool yIncludesZero = false`: Whether the scale of the y values begins at 0.
- `double? height`: The height of the chart without the names of its series.
- `MacOs9ChartValueFormat? valueFormat`: Writes the values, such as with a unit.
- `String? semanticSummary`: What a screen reader says about the numbers as a whole.
- `String? emptyLabel`: What stands in the chart when there are no numbers.
- `ValueChanged<MacOs9ChartPointRef?>? onActivePointChanged`: Called with the point under the pointer, or null.
- `VoidCallback? onShowTable`: Opens the numbers as a table.
- `FocusNode? focusNode`: The focus of the chart.
- `bool autofocus = false`: Whether the chart takes the focus when it appears.

## Compare pets' age and weight

Cats and dogs by age and weight. Point at the chart to pick the nearest pet; each series has its own mark, so colour is not the only way to tell them apart.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
    child: MacOs9ScatterChart(
      semanticLabel: 'Age and weight',
      series: [
        for (final MapEntry(key: kind, value: pets) in _pets.entries)
          MacOs9ChartSeries(
            label: kind,
            points: [
              for (final (age, kg) in pets)
                MacOs9ChartPoint(age.toDouble(), kg),
            ],
          ),
      ],
      formatX: (age) => '${age.round()} y',
      valueFormat: const MacOs9ChartValueFormat(
        suffix: ' kg',
        fractionDigits: 1,
      ),
    ),
  );
}
```

# Area chart: `KeycapAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`KeycapLineChart`](line-chart.md) for a value that rises and falls.
- [`KeycapBarChart`](bar-chart.md) for separate amounts.

## How it is made

`KeycapAreaChart(…)`

- `required List<String> labels`: The labels of the horizontal axis, one for each value.
- `required List<KeycapChartSeries> series`: The series, drawn on the same scale.
- `required String semanticLabel`: The name for a screen reader.
- `double height = 200`: The height, with the labels.
- `String Function(double)? valueText`: Writes a value with its unit; null writes the number in the user's language.
- `bool loading = false`: Whether the values are still loading.
- `Widget? empty`: Shown if there are no values; null says "No results" in the user's language.
- `bool showTableToggle = false`: Whether a section below the chart shows its values as a table.
- `String? labelHeader`: The heading of the first column of the table, such as "Month"; null shows none.

## Its pieces

`KeycapChartSeries(label, values, …)`: A series of a chart: a name and its values.

- `String label`: Its name.
- `List<double> values`: The values, one for each label of the chart.
- `Color? color`: The colour; null uses the theme's, by the place in the list.

Used with it: [`KeycapButton`](button.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:keycap_ui/keycap_ui.dart';

class TrackSpending extends StatefulWidget {
  const TrackSpending({super.key});
  @override
  State<TrackSpending> createState() => _TrackSpendingState();
}

class _TrackSpendingState extends State<TrackSpending> {
  bool alternate = false;

  String get period => alternate ? 'February' : 'January';

  List<double> get totals =>
      alternate ? const [24, 42, 68, 96] : const [12, 34, 55, 80];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · cumulative spending'),
          const SizedBox(height: 12),
          KeycapAreaChart(
            height: 160,
            labels: const ['1', '2', '3', '4'],
            series: [KeycapChartSeries('Spent', totals)],
            semanticLabel: '$period cumulative spending',
          ),
          const SizedBox(height: 12),
          KeycapButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```

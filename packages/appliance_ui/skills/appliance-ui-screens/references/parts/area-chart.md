# Area chart: `ApplianceAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`ApplianceLineChart`](line-chart.md) for a value that rises and falls.
- [`ApplianceBarChart`](bar-chart.md) for separate amounts.

## How it is made

`ApplianceAreaChart(…)`

- `required List<String> labels`: The labels of the points, along the bottom.
- `required List<ApplianceChartSeries> series`: The series, each a line with an area below.
- `required String semanticLabel`: The name for a screen reader, as what the chart shows.
- `double height = 200`: The height.
- `String Function(double)? valueText`: Writes a value, as "£42"; null writes the number in the user's language.
- `bool loading = false`: Whether the values are still loading.
- `String? emptyLabel`: The text of a chart without values; null says "Empty" in the user's language.
- `bool showTableToggle = false`: Whether a section below the chart shows its values as a table.
- `String? labelHeader`: The heading of the table's first column, as "Month"; null has none.

## Its pieces

`ApplianceChartSeries(label, values, …)`: A series of values in a chart, with a name.

- `String label`: The name, below the chart and beside a picked value.
- `List<double> values`: A value for each label of the chart.
- `Color? color`: The colour; null uses the theme's, by the place in the list.

Used with it: [`ApplianceButton`](button.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
          ApplianceAreaChart(
            labels: const ['1', '2', '3', '4'],
            series: [ApplianceChartSeries('Spent', totals)],
            semanticLabel: '$period cumulative spending',
          ),
          const SizedBox(height: 12),
          ApplianceButton(
            child: Text(alternate ? 'Show January' : 'Show February'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```

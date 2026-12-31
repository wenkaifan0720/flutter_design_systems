# Line chart: `CivicLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`CivicBarChart`](bar-chart.md) for a few separate amounts.
- [`CivicAreaChart`](area-chart.md) for an amount that adds up.
- [`CivicSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`CivicLineChart(…)`

- `required Widget title`: The title, also for a screen reader.
- `required List<String> labels`: The labels below the chart, one for each value of a series.
- `required List<CivicChartSeries> series`: The series.
- `Widget? summary`: A sentence below the title about what the chart shows.
- `String Function(double)? valueLabel`: Writes a value, such as "€1,240"; a number in the app's language when null.
- `String? labelHeader`: The heading of the table's first column, such as "Month".
- `String? missingLabel`: The text for a missing value, such as "No data yet"; "Empty" in the app's language when null.
- `double height = 240`: The height, with the labels but without the title and the legend.
- `FocusNode? focusNode`: The focus node; null creates one.

## Its pieces

`CivicChartSeries(label, values)`: A series of values in a chart, one for each label; null leaves a gap.

- `String label`: The name, for the legend, the table and a screen reader.
- `List<double?> values`: The values, in the order of the chart's labels.

Used with it: [`CivicSegment`](toggle-group.md), [`CivicSegmentedControl`](segmented-control.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:civic_ui/civic_ui.dart';

class CompareBalances extends StatefulWidget {
  const CompareBalances({super.key});
  @override
  State<CompareBalances> createState() => _CompareBalancesState();
}

class _CompareBalancesState extends State<CompareBalances> {
  bool alternate = false;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          CivicSegmentedControl<bool>(
            labelText: 'Show',
            segments: const [
              CivicSegment(value: false, label: 'January'),
              CivicSegment(value: true, label: 'February'),
            ],
            value: alternate,
            onChanged: (next) => setState(() => alternate = next),
          ),
          CivicLineChart(
            height: 180,
            title: Text('Daily balance, ${alternate ? 'February' : 'January'}'),
            labelHeader: 'Day',
            labels: const ['Day 1', 'Day 2', 'Day 3', 'Day 4'],
            series: [
              CivicChartSeries(
                'Total',
                alternate ? const [86, 92, 98, 112] : const [90, 100, 94, 106],
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
```

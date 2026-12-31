# Area chart: `CivicAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`CivicLineChart`](line-chart.md) for a value that rises and falls.
- [`CivicBarChart`](bar-chart.md) for separate amounts.

## How it is made

`CivicAreaChart(…)`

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

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:civic_ui/civic_ui.dart';

class TrackSpending extends StatefulWidget {
  const TrackSpending({super.key});
  @override
  State<TrackSpending> createState() => _TrackSpendingState();
}

class _TrackSpendingState extends State<TrackSpending> {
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
          CivicAreaChart(
            height: 180,
            title: Text(
              'Spending so far, ${alternate ? 'February' : 'January'}',
            ),
            labelHeader: 'Day',
            labels: const ['Day 1', 'Day 2', 'Day 3', 'Day 4'],
            series: [
              CivicChartSeries(
                'Total',
                alternate ? const [24, 42, 68, 96] : const [12, 34, 55, 80],
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
```

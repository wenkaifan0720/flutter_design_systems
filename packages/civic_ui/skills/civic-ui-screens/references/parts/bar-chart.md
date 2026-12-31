# Bar chart: `CivicBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`CivicLineChart`](line-chart.md) for many values over time.
- [`CivicPieChart`](pie-chart.md) for the parts of a whole.
- [`CivicHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`CivicBarChart(…)`

- `required Widget title`: The title, also for a screen reader.
- `required List<String> labels`: The labels below the chart, one for each value of a series.
- `required List<CivicChartSeries> series`: The series.
- `Widget? summary`: A sentence below the title about what the chart shows.
- `String Function(double)? valueLabel`: Writes a value, such as "€1,240"; a number in the app's language when null.
- `String? labelHeader`: The heading of the table's first column, such as "Month".
- `String? missingLabel`: The text for a missing value, such as "No data yet", also in the place of its bar; "Empty" in the app's language when null.
- `double height = 240`: The height, with the labels but without the title and the legend.
- `FocusNode? focusNode`: The focus node; null creates one.

## Its pieces

`CivicChartSeries(label, values)`: A series of values in a chart, one for each label; null leaves a gap.

- `String label`: The name, for the legend, the table and a screen reader.
- `List<double?> values`: The values, in the order of the chart's labels.

Used with it: [`CivicSegment`](toggle-group.md), [`CivicSegmentedControl`](segmented-control.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:civic_ui/civic_ui.dart';

class CompareQuarters extends StatefulWidget {
  const CompareQuarters({super.key});
  @override
  State<CompareQuarters> createState() => _CompareQuartersState();
}

class _CompareQuartersState extends State<CompareQuarters> {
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
              CivicSegment(value: false, label: 'First quarter'),
              CivicSegment(value: true, label: 'Second quarter'),
            ],
            value: alternate,
            onChanged: (next) => setState(() => alternate = next),
          ),
          CivicBarChart(
            height: 140,
            title: Text('Orders, ${alternate ? 'second' : 'first'} quarter'),
            labelHeader: 'Month',
            labels: alternate
                ? const ['Apr', 'May', 'Jun']
                : const ['Jan', 'Feb', 'Mar'],
            series: [
              CivicChartSeries(
                'Orders',
                alternate ? const [18, 10, 24] : const [12, 20, 16],
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
```

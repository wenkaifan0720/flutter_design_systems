# Line chart: `CyberdeckLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`CyberdeckBarChart`](bar-chart.md) for a few separate amounts.
- [`CyberdeckAreaChart`](area-chart.md) for an amount that adds up.
- [`CyberdeckSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`CyberdeckLineChart(…)`

- `required List<RawChartSeries> series`: The series, each with its points in the order of x.
- `required String semanticLabel`: The name for a screen reader, which reads a summary of the values after it.
- `double height = 180`: The height.
- `List<String>? categories`: The names of the categories along the x axis.
- `String Function(double)? formatY`: Writes a value, for the axis, the table and a screen reader, such as "$1,200".
- `bool showTableToggle = false`: Whether a button below opens the values as a table.
- `String? labelHeader`: The title of the table's first column, such as "Month"; null for none.

## Its pieces

`RawChartSeries(…)`: A line, an area or a set of bars in a chart: a name and its points.

- `required String label`: The name, for a legend and a screen reader.
- `required List<RawChartPoint> points`: The points, in order of their x values.

Used with it: [`CyberdeckButton`](button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class CompareBalances extends StatefulWidget {
  const CompareBalances({super.key});
  @override
  State<CompareBalances> createState() => _CompareBalancesState();
}

class _CompareBalancesState extends State<CompareBalances> {
  bool alternate = false;

  String get period => alternate ? 'February' : 'January';

  List<double> get balances =>
      alternate ? const [86, 92, 98, 112] : const [90, 100, 94, 106];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · daily balance'),
          const SizedBox(height: 12),
          CyberdeckLineChart(
            height: 160,
            categories: const ['1', '2', '3', '4'],
            series: [
              RawChartSeries(
                label: 'Balance',
                points: [
                  for (final (i, y) in balances.indexed)
                    RawChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          CyberdeckButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```

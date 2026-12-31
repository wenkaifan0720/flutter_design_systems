# Sparkline: `ExpressiveSparkline`

A sparkline is a small line without axes that shows where a value is heading.

**Use it** beside a figure or a name.

**Use instead:**

- [`ExpressiveLineChart`](line-chart.md) when people need to read the values.
- [`ExpressiveStat`](stat-tile.md) for the figure itself.

## How it is made

`ExpressiveSparkline(…)`

- `required List<ExpressiveChartPoint> points`: The values, in order.
- `double aspectRatio = 88 / 36`: The width of the chart divided by its height.
- `Color? color`: The colour of the line; when null, the theme's main colour.
- `String? semanticLabel`: The name for a screen reader, which then reads the values too.

## Its pieces

`ExpressiveChartPoint(label, value, …)`: One value of a chart, with its `label`.

- `String label`: The label below the chart.
- `double value`: The value.
- `double? at`: Where it is along the chart, such as the hour of a day; when null, its index.
- `Color? color`: Its colour in a line chart, such as for a value that is too high; the line's when null.

Used with it: [`ExpressiveFilledButton`](button.md).

## Read a five-day trend

Compare two weeks of requests. The first ends at eight requests and the second ends at four. Read the Monday and Friday counts alongside the small line.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class ReadDailyTrend extends StatefulWidget {
  const ReadDailyTrend({super.key});
  @override
  State<ReadDailyTrend> createState() => _ReadDailyTrendState();
}

class _ReadDailyTrendState extends State<ReadDailyTrend> {
  bool alternate = false;

  String get period => alternate ? 'Week 2' : 'Week 1';

  List<double> get requests =>
      alternate ? const [9, 8, 6, 7, 4] : const [3, 5, 4, 6, 8];

  static const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$period · ${requests.first.toInt()} requests on Monday, ${requests.last.toInt()} on Friday',
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: 106,
            child: ExpressiveSparkline(
              points: [
                for (var i = 0; i < requests.length; i++)
                  ExpressiveChartPoint(days[i], requests[i]),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ExpressiveFilledButton(
            child: Text(alternate ? 'Show Week 1' : 'Show Week 2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```

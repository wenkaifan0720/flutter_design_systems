# Sparkline: `FrostedSparkline`

A sparkline is a small line without axes that shows where a value is heading.

**Use it** beside a figure or a name.

**Use instead:**

- [`FrostedLineChart`](line-chart.md) when people need to read the values.
- [`FrostedStat`](stat-tile.md) for the figure itself.

## How it is made

`FrostedSparkline(values, …)`

- `List<double?> values`: Daily request counts in order.
- `required String label`: Names the series.
- `Color? color`: Its text colour; null for the look's spectrum.
- `bool area = true`: Whether the light under it shows.
- `double height = 32`: Its height.
- `double? width`: Its width; null fills what it is given.
- `String Function(double)? format`: How a value is read aloud; null reads 1.2k.

Used with it: [`FrostedButton`](button.md).

## Read a five-day trend

Compare two weeks of requests. The first ends at eight requests and the second ends at four. Read the Monday and Friday counts alongside the small line.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
            child: FrostedSparkline(
              requests,
              label:
                  '$period daily requests: ${requests.map((v) => v.round()).join(', ')}',
            ),
          ),
          const SizedBox(height: 12),
          FrostedButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Week 1' : 'Show Week 2'),
          ),
        ],
      ),
    ),
  );
}
```

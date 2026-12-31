# Sparkline: `ClaySparkline`

A sparkline is a small line without axes that shows where a value is heading.

**Use it** beside a figure or a name.

**Use instead:**

- [`ClayLineChart`](line-chart.md) when people need to read the values.
- [`ClayStat`](stat-tile.md) for the figure itself.

## How it is made

`ClaySparkline(…)`

- `required List<double> values`: The values, in order.
- `required String semanticLabel`: The name for a screen reader.
- `double? width`: The width; null fills the width.
- `double height = 40`: The height.
- `String Function(double)? formatValue`: Writes a value for a screen reader; null reads the number in the user's language.
- `RawChartInteraction interaction = RawChartInteraction.tapAndDrag`: What a press does.

## Its pieces

`RawChartInteraction`: `tapAndDrag`, `tapOnly`, `dragOnly`, `hoverOnly`

Used with it: [`ClayButton`](button.md).

## Read a five-day trend

Compare two weeks of requests. The first ends at eight requests and the second ends at four. Read the Monday and Friday counts alongside the small line.

```dart
import 'package:clay_ui/clay_ui.dart';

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
            child: ClaySparkline(
              values: requests,
              semanticLabel:
                  '$period daily requests: ${requests.map((v) => v.round()).join(', ')}',
            ),
          ),
          const SizedBox(height: 12),
          ClayButton(
            child: Text(alternate ? 'Show Week 1' : 'Show Week 2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```

# Sparkline: `LedgerSparkline`

A sparkline is a small line without axes that shows where a value is heading.

**Use it** beside a figure or a name.

**Use instead:**

- [`LedgerMonthLine`](line-chart.md) when people need to read the values.
- [`LedgerStat`](stat-tile.md) for the figure itself.

## How it is made

`LedgerSparkline(…)`

- `required String label`: What it shows, as the name for a screen reader.
- `required List<double> values`: The values, the oldest first; at least two.
- `bool baseline = false`: Whether there is a dotted line at the first value.
- `double width = 96`: Its width.
- `double height = 28`: Its height.
- `String Function(double)? format`: Writes a value for a screen reader; null writes the number with two decimals.

Has to be true: `width > 0`; `height > 0`.

Used with it: [`LedgerButton`](button.md).

## Read a five-day trend

Compare two weeks of requests. The first ends at eight requests and the second ends at four. Read the Monday and Friday counts alongside the small line.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
            child: LedgerSparkline(
              values: requests,
              label: '$period daily requests',
            ),
          ),
          const SizedBox(height: 12),
          LedgerButton(
            Text(alternate ? 'Show Week 1' : 'Show Week 2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```

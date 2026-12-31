# Line chart: `TermLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`TermBarChart`](bar-chart.md) for a few separate amounts.
- [`TermAreaChart`](area-chart.md) for an amount that adds up.
- [`TermSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`TermLineChart(…)`

- `required List<TermSeries> series`: The lines.
- `int lines = 8`: Its height, in lines of the grid.
- `double? min`: The value at the bottom; null takes the least one, and 0 in an area chart.
- `double? max`: The value at the top; null takes the greatest one.
- `(String, String)? xLabels`: The labels below the start and the end.
- `String? semanticLabel`: What it shows, as the name for a screen reader; null reads the names of the lines.
- `bool showTableToggle = false`: Whether there is a button below the chart that opens its values as a table.
- `String? labelHeader`: The heading of the first column of that table; null shows none.

## Its pieces

`TermSeries(…)`: A line of a `TermLineChart` or a `TermAreaChart`.

- `required String label`: Its name in the legend.
- `required List<double> values`: Its values, the oldest first.
- `Color? color`: Its colour; null takes the next one of the palette.

Used with it: [`TermButton`](button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
          TermLineChart(
            series: [TermSeries(label: 'Balance', values: balances)],
            xLabels: ('Day 1', 'Day 4'),
            lines: 6,
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          TermButton(
            label: Text(alternate ? 'Show January' : 'Show February'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```

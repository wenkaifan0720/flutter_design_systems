# Bar chart: `LedgerMonthBars`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`LedgerMonthLine`](line-chart.md) for many values over time.
- [`LedgerPieChart`](pie-chart.md) for the parts of a whole.
- [`LedgerHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`LedgerMonthBars(…)`

- `required List<double> values`: The amount of each month, the latest last.
- `LedgerChartBracket? bracket`: A bracket over some of the bars.
- `List<LedgerChartMark> marks = const []`: Texts above bars; `LedgerChartMark.day` is the index of the bar.
- `LedgerGaugeTone tone = LedgerGaugeTone.accent`: The colour of the bars.
- `double? high`: The value at the top of the chart; null takes the highest bar.
- `List<String>? months`: The text below each bar.
- `double? height`: The height; null follows the width.
- `String? semanticLabel`: The name for a screen reader.
- `bool showTableToggle = false`: Whether there is a button below the chart that opens its values as a table.
- `String? labelHeader`: The heading of the first column of that table, such as "Month"; null shows none.

Has to be true: `height == null || height > 0`.

## Its pieces

`LedgerChartBracket(first, last, text)`: A bracket over some of the bars of a `LedgerMonthBars`.

- `int first`: The index of its first bar.
- `int last`: The index of its last bar.
- `String text`: The text.

`LedgerChartMark(day, text, …)`: A day on a chart with a text, such as a payday.

- `int day`: The day of the month; in `LedgerMonthBars`, the index of a bar.
- `String text`: The text.
- `bool below = false`: Whether the text is below the point.

`LedgerGaugeTone`: `ink`, `accent`

Used with it: [`LedgerButton`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class CompareQuarters extends StatefulWidget {
  const CompareQuarters({super.key});
  @override
  State<CompareQuarters> createState() => _CompareQuartersState();
}

class _CompareQuartersState extends State<CompareQuarters> {
  bool alternate = false;

  String get period => alternate ? 'Q2' : 'Q1';

  List<double> get orders =>
      alternate ? const [18, 10, 24] : const [12, 20, 16];

  List<String> get months =>
      alternate ? const ['Apr', 'May', 'Jun'] : const ['Jan', 'Feb', 'Mar'];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · monthly orders'),
          const SizedBox(height: 12),
          LedgerMonthBars(
            values: orders,
            months: months,
            semanticLabel:
                '$period monthly orders: ${orders.map((v) => v.round()).join(', ')}',
          ),
          const SizedBox(height: 12),
          LedgerButton(
            Text(alternate ? 'Show Q1' : 'Show Q2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```

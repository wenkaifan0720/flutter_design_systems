# Bar chart: `TermBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`TermLineChart`](line-chart.md) for many values over time.
- [`TermHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`TermBarChart(…)`

- `required List<(String, double)> bars`: The label and the value of each bar.
- `double? max`: The value of a full bar; null takes the largest one.
- `String? unit`: The unit after each value.
- `String? semanticLabel`: What it shows, as the name for a screen reader.
- `bool showTableToggle = false`: Whether there is a button below the chart that opens its values as a table.
- `String? labelHeader`: The heading of the first column of that table; null shows none.
- `RawChartInteraction interaction = RawChartInteraction.tapOnly`: Whether a finger picks a bar by a tap only, or by dragging too.

## Its pieces

`RawChartInteraction`: `tapAndDrag`, `tapOnly`, `dragOnly`, `hoverOnly`

Used with it: [`TermButton`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
          TermBarChart(
            bars: [
              for (var i = 0; i < orders.length; i++) (months[i], orders[i]),
            ],
            unit: 'orders',
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          TermButton(
            label: Text(alternate ? 'Show Q1' : 'Show Q2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```

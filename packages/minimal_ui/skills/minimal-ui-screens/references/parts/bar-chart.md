# Bar chart: `MinimalBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`MinimalLineChart`](line-chart.md) for many values over time.
- [`MinimalPieChart`](pie-chart.md) for the parts of a whole.
- [`MinimalHeatmap.grid`](heatmap.md) for amounts in rows and columns.

## How it is made

`MinimalBarChart(values, …)`

- `List<double> values`: The values.
- `List<String>? labels`: A short label for each bar.
- `RawChartRangeController? range`: Which part is in view, for a chart that people can zoom in; null always shows everything.
- `double? height`: The height of the bars, without the labels; null uses the style's size, or 120.
- `int? highlight`: The index of the bar in the text colour; null is the highest.
- `ValueChanged<int>? onBarPressed`: Called with the index of the bar that is pressed; null for a chart that can't be pressed.
- `String? semanticLabel`: The name for a screen reader.
- `String Function(double)? format`: The text of a value for a screen reader, with its unit; null reads the plain number.
- `bool showTableToggle = false`: Whether a button under the chart shows its values as a table.
- `String? labelHeader`: The heading of the table's first column, such as "Month"; null for none.

Has to be true: `range == null || onBarPressed == null`.

## Its pieces

`RawChartRangeController(value)`: Which part of the x axis is in view, for `RawChart.range`.

- `RawChartRange? value`: The current value stored in this notifier.

Used with it: [`MinimalButton`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          MinimalBarChart(
            orders,
            labels: months,
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          MinimalButton(
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```

# Bar chart: `MacOs9BarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`MacOs9LineChart`](line-chart.md) for many values over time.
- [`MacOs9PieChart`](pie-chart.md) for the parts of a whole.
- [`MacOs9Heatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`MacOs9BarChart(…)`

- `required List<double?> values`: The values, 0 or more; null for none, such as a day to come.
- `required List<String> categories`: The names below the columns, one for each value.
- `required String semanticLabel`: The name for a screen reader, which reads a summary of the values after it.
- `int? highlighted`: The index of a column in another colour, such as today's.
- `MacOs9ChartValueFormat? valueFormat`: How the values above the columns are written.
- `double? height`: The height; null is 170, or 130 with a mouse.
- `String? semanticSummary`: The summary for a screen reader; null takes one made from the values.
- `ValueChanged<int?>? onActiveChanged`: Called with the index of the column under the mouse, a finger or the arrow keys; null when there is none.
- `VoidCallback? onShowTable`: Shows the values as a table.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`MacOs9Button`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
          const SizedBox(height: 8),
          MacOs9BarChart(
            height: 180,
            categories: months,
            values: orders,
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          MacOs9Button(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
          ),
        ],
      ),
    ),
  );
}
```

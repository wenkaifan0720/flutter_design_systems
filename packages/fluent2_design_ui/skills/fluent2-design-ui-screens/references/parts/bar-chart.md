# Bar chart: `Fluent2BarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`Fluent2LineChart`](line-chart.md) for many values over time.
- [`Fluent2PieChart`](pie-chart.md) for the parts of a whole.
- [`Fluent2Heatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`Fluent2BarChart(…)`

- `required List<Fluent2Bar> bars`: The bars, in order.
- `int? highlight`: The index of a bar to highlight; when null, all look the same.
- `ValueChanged<int>? onHighlight`: Called with the index of a pressed bar, usually to change `highlight`; null makes the bars no buttons.
- `Fluent2ChartHue hue = Fluent2ChartHue.brand`: The colour.
- `double height = 160`: The height, with the labels.
- `String? semanticLabel`: What the chart shows, for a screen reader.
- `bool showTableToggle = false`: Whether a "Show data table" button under the chart shows the values as a table.
- `String? labelHeader`: The heading of the table's first column, such as "Month".

## Its pieces

`Fluent2Bar(label, value, …)`: A bar of a `Fluent2BarChart`.

- `String label`: The label under it.
- `double value`: The value.
- `String? valueText`: The value as text, such as "3 h"; the plain number when null.

`Fluent2ChartHue`: `brand`, `cornflower`, `pumpkin`, `magenta`, `forest`, `lavender`, `neutral`

Used with it: [`Fluent2Button`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          Fluent2BarChart(
            bars: [
              for (var i = 0; i < orders.length; i++)
                Fluent2Bar(months[i], orders[i]),
            ],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          Fluent2Button(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
          ),
        ],
      ),
    ),
  );
}
```

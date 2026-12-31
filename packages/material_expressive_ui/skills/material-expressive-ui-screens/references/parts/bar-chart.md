# Bar chart: `ExpressiveBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`ExpressiveLineChart`](line-chart.md) for many values over time.
- [`ExpressivePieChart`](pie-chart.md) for the parts of a whole.
- [`ExpressiveHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`ExpressiveBarChart(…)`

- `required List<ExpressiveChartPoint> points`: The values, in order.
- `int? highlight`: The index of the bar that stands out; null for none.
- `double aspectRatio = 2`: The width of the chart divided by its height.
- `String? semanticLabel`: The name for a screen reader; when null, it reads all values.
- `ExpressiveChartTarget? target`: A goal; null for none.
- `bool loading = false`: Whether the values are still loading.
- `bool tooltip = false`: Whether the value under the pointer is shown above it.
- `RawChartInteraction? interaction`: What a tap and a drag on the chart do; when null, this depends on what is around it.
- `bool showTableToggle = false`: Whether a section below the chart shows its values as a table.
- `String? labelHeader`: The heading of the table's first column, such as "Month"; null for none.

## Its pieces

`ExpressiveChartPoint(label, value, …)`: One value of a chart, with its `label`.

- `String label`: The label below the chart.
- `double value`: The value.
- `double? at`: Where it is along the chart, such as the hour of a day; when null, its index.
- `Color? color`: Its colour in a line chart, such as for a value that is too high; the line's when null.

`ExpressiveChartTarget(value, …)`: A goal, drawn as a dotted line.

- `double value`: The value.
- `required String label`: The name for a screen reader.

`RawChartInteraction`: `tapAndDrag`, `tapOnly`, `dragOnly`, `hoverOnly`

Used with it: [`ExpressiveFilledButton`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
          ExpressiveBarChart(
            points: [
              for (var i = 0; i < orders.length; i++)
                ExpressiveChartPoint(months[i], orders[i]),
            ],
          ),
          const SizedBox(height: 12),
          ExpressiveFilledButton(
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```

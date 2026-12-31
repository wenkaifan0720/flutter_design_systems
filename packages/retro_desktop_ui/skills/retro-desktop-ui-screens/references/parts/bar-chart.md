# Bar chart: `RetroDesktopBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`RetroDesktopLineChart`](line-chart.md) for many values over time.
- [`RetroDesktopPieChart`](pie-chart.md) for the parts of a whole.
- [`RetroDesktopHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`RetroDesktopBarChart(…)`

- `required String semanticLabel`: The name for a screen reader.
- `required List<RetroDesktopChartSeries> series`: The series; with more than one, the bars of a label are beside each other.
- `List<String> labels = const []`: The labels of the horizontal axis.
- `double height = 180`: Its height.
- `String Function(double)? format`: Writes a value with its unit; null writes only the number.
- `String? summary`: What a screen reader says about the chart; null makes a text from the values.
- `bool loading = false`: Whether the values are still loading.
- `bool showTableToggle = false`: Whether everyone gets a button that shows the values as a table; a screen reader always has it.
- `String? labelHeader`: The heading of the first column in that table, such as "Month"; null leaves it empty.

## Its pieces

`RetroDesktopChartSeries(label, values)`: A series in a chart.

- `String label`: Its name.
- `List<double?> values`: Its values, in their order.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$period · monthly orders'),
            const SizedBox(height: 12),
            RetroDesktopBarChart(
              labels: months,
              series: [RetroDesktopChartSeries('Orders', orders)],
              semanticLabel: '$period monthly orders',
            ),
            const SizedBox(height: 12),
            RetroDesktopButton(
              Text(alternate ? 'Show Q1' : 'Show Q2'),
              onPressed: () => setState(() => alternate = !alternate),
            ),
          ],
        ),
      ),
    ),
  );
}
```

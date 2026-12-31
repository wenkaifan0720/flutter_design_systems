# Pie or donut chart: `RetroDesktopPieChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`RetroDesktopBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`RetroDesktopMeter`](meter.md) for one part of a whole.

## How it is made

`RetroDesktopPieChart(…)`

- `required String semanticLabel`: The name for a screen reader.
- `required List<RetroDesktopChartSeries> series`: One series, with a value for each segment.
- `List<String> labels = const []`: The labels of the segments.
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

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class CompareBudgets extends StatefulWidget {
  const CompareBudgets({super.key});
  @override
  State<CompareBudgets> createState() => _CompareBudgetsState();
}

class _CompareBudgetsState extends State<CompareBudgets> {
  bool alternate = false;

  String get period => alternate ? 'Plan B' : 'Plan A';
  List<double> get amounts =>
      alternate ? const [40, 40, 20] : const [50, 30, 20];
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: RetroDesktopSurface(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$period · budget by category'),
            const SizedBox(height: 12),
            RetroDesktopPieChart(
              semanticLabel: '$period budget by category',
              labels: const ['Supplies', 'Travel', 'Fees'],
              series: [RetroDesktopChartSeries('Budget', amounts)],
            ),
            const SizedBox(height: 12),
            RetroDesktopButton(
              Text(alternate ? 'Show Plan A' : 'Show Plan B'),
              onPressed: () => setState(() => alternate = !alternate),
            ),
          ],
        ),
      ),
    ),
  );
}
```

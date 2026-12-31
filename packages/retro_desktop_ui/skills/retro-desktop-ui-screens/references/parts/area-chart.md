# Area chart: `RetroDesktopAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`RetroDesktopLineChart`](line-chart.md) for a value that rises and falls.
- [`RetroDesktopBarChart`](bar-chart.md) for separate amounts.

## How it is made

`RetroDesktopAreaChart(…)`

- `required String semanticLabel`: The name for a screen reader.
- `required List<RetroDesktopChartSeries> series`: The series.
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

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class TrackSpending extends StatefulWidget {
  const TrackSpending({super.key});
  @override
  State<TrackSpending> createState() => _TrackSpendingState();
}

class _TrackSpendingState extends State<TrackSpending> {
  bool alternate = false;

  String get period => alternate ? 'February' : 'January';

  List<double> get totals =>
      alternate ? const [24, 42, 68, 96] : const [12, 34, 55, 80];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: RetroDesktopSurface(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$period · cumulative spending'),
            const SizedBox(height: 12),
            RetroDesktopAreaChart(
              labels: const ['1', '2', '3', '4'],
              series: [RetroDesktopChartSeries('Spent', totals)],
              semanticLabel: '$period cumulative spending',
            ),
            const SizedBox(height: 12),
            RetroDesktopButton(
              Text(alternate ? 'Show January' : 'Show February'),
              onPressed: () => setState(() => alternate = !alternate),
            ),
          ],
        ),
      ),
    ),
  );
}
```

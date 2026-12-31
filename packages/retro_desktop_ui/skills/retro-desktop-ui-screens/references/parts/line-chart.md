# Line chart: `RetroDesktopLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`RetroDesktopBarChart`](bar-chart.md) for a few separate amounts.
- [`RetroDesktopAreaChart`](area-chart.md) for an amount that adds up.
- [`RetroDesktopSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`RetroDesktopLineChart(…)`

- `required String semanticLabel`: The name for a screen reader.
- `required List<RetroDesktopChartSeries> series`: The lines.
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

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$period · daily balance'),
            const SizedBox(height: 12),
            RetroDesktopLineChart(
              labels: const ['1', '2', '3', '4'],
              series: [RetroDesktopChartSeries('Balance', balances)],
              semanticLabel: '$period daily balance',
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

# Line chart: `StudioLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`StudioBarChart`](bar-chart.md) for a few separate amounts.
- [`StudioAreaChart`](area-chart.md) for an amount that adds up.
- [`StudioSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`StudioLineChart(…)`

- `required List<String> labels`: The labels of the steps, along the bottom.
- `required List<StudioSeries> series`: The series, each a line.
- `required String semanticLabel`: The name for a screen reader, which reads it before the values.
- `double height = 220`: The height.
- `bool showTableToggle = false`: Whether a section below the chart shows its values as a table.
- `String? labelHeader`: The heading of the table's first column, as "Month"; null has none.

## Its pieces

`StudioSeries(label, values, …)`: A series of values in a chart, with a name.

- `String label`: The name in the legend.
- `List<double> values`: A value for each step.
- `Color? color`: The colour; null uses the theme's, by the place in the list.

Used with it: [`StudioButton`](button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:studio_ui/studio_ui.dart';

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
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · daily balance'),
          const SizedBox(height: 12),
          StudioLineChart(
            labels: const ['1', '2', '3', '4'],
            series: [StudioSeries('Balance', balances)],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          StudioButton(
            Text(alternate ? 'Show January' : 'Show February'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```

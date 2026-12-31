# Line chart: `Fluent2LineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`Fluent2BarChart`](bar-chart.md) for a few separate amounts.
- [`Fluent2AreaChart`](area-chart.md) for an amount that adds up.
- [`Fluent2Sparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`Fluent2LineChart(…)`

- `required List<Fluent2ChartSeries> series`: The lines.
- `required List<String> labels`: The labels along the bottom, one for each value.
- `String? semanticLabel`: What the chart shows, for a screen reader.
- `double height = 200`: The height, with the labels but without the legend.
- `String Function(double)? valueLabel`: Writes a value as text; the plain number when null.
- `Color? background`: The background it is on, for the ring around the points; the surface colour when null.
- `bool showTableToggle = false`: Whether a "Show data table" button under the chart shows the values as a table.
- `String? labelHeader`: The heading of the table's first column, such as "Month".

## Its pieces

`Fluent2ChartSeries(name, values, …)`: A series of a `Fluent2LineChart` or a `Fluent2AreaChart`.

- `String name`: The name, shown in the legend.
- `List<double> values`: The values, one for each label of the chart.
- `Fluent2ChartHue? hue`: The colour; when null, the next of the charts, or the brand colour for a single series.

Used with it: [`Fluent2Button`](button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          Fluent2LineChart(
            labels: const ['1', '2', '3', '4'],
            series: [Fluent2ChartSeries('Balance', balances)],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          Fluent2Button(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```

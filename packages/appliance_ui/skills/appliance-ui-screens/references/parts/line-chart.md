# Line chart: `ApplianceLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`ApplianceBarChart`](bar-chart.md) for a few separate amounts.
- [`ApplianceAreaChart`](area-chart.md) for an amount that adds up.
- [`ApplianceSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`ApplianceLineChart(…)`

- `required List<String> labels`: The labels of the points, along the bottom.
- `required List<ApplianceChartSeries> series`: The series, each a line.
- `required String semanticLabel`: The name for a screen reader, as what the chart shows.
- `double height = 200`: The height.
- `String Function(double)? valueText`: Writes a value, as "£42"; null writes the number in the user's language.
- `bool loading = false`: Whether the values are still loading.
- `String? emptyLabel`: The text of a chart without values; null says "Empty" in the user's language.
- `bool showTableToggle = false`: Whether a section below the chart shows its values as a table.
- `String? labelHeader`: The heading of the table's first column, as "Month"; null has none.

## Its pieces

`ApplianceChartSeries(label, values, …)`: A series of values in a chart, with a name.

- `String label`: The name, below the chart and beside a picked value.
- `List<double> values`: A value for each label of the chart.
- `Color? color`: The colour; null uses the theme's, by the place in the list.

Used with it: [`ApplianceButton`](button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
          ApplianceLineChart(
            labels: const ['1', '2', '3', '4'],
            series: [ApplianceChartSeries('Balance', balances)],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          ApplianceButton(
            child: Text(alternate ? 'Show January' : 'Show February'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```

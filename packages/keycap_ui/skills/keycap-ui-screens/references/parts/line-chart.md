# Line chart: `KeycapLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`KeycapBarChart`](bar-chart.md) for a few separate amounts.
- [`KeycapAreaChart`](area-chart.md) for an amount that adds up.
- [`KeycapSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`KeycapLineChart(…)`

- `required List<String> labels`: The labels of the horizontal axis, one for each value.
- `required List<KeycapChartSeries> series`: The series, drawn on the same scale.
- `required String semanticLabel`: The name for a screen reader.
- `double height = 200`: The height, with the labels.
- `String Function(double)? valueText`: Writes a value with its unit; null writes the number in the user's language.
- `bool loading = false`: Whether the values are still loading.
- `Widget? empty`: Shown if there are no values; null says "No results" in the user's language.
- `bool showTableToggle = false`: Whether a section below the chart shows its values as a table.
- `String? labelHeader`: The heading of the first column of the table, such as "Month"; null shows none.

## Its pieces

`KeycapChartSeries(label, values, …)`: A series of a chart: a name and its values.

- `String label`: Its name.
- `List<double> values`: The values, one for each label of the chart.
- `Color? color`: The colour; null uses the theme's, by the place in the list.

Used with it: [`KeycapButton`](button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
          KeycapLineChart(
            height: 160,
            labels: const ['1', '2', '3', '4'],
            series: [KeycapChartSeries('Balance', balances)],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          KeycapButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```

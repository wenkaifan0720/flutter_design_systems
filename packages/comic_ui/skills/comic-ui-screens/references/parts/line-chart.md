# Line chart: `ComicLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`ComicBarChart`](bar-chart.md) for a few separate amounts.
- [`ComicAreaChart`](area-chart.md) for an amount that adds up.
- [`ComicSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`ComicLineChart(…)`

- `required String semanticLabel`: The name for a screen reader.
- `required List<ComicChartSeries> series`: The series.
- `List<String> labels = const []`: The labels below the chart, one for each value.
- `ComicChartBand? band`: A range behind the values.
- `String? summary`: A sentence for a screen reader, in place of all the values.
- `double height = 180`: The height of the chart, without the labels and the legend.
- `RawChartValueFormat? valueFormat`: How a value is written, with a unit if you like (`RawChartValueFormat(suffix: ' h')`); as a whole number when null.
- `bool loading = false`: Whether the values are still loading.
- `String? empty`: The text when there are no values; "Nothing to show yet" in the app's language when null.
- `bool showTableToggle = false`: Whether a section below the chart shows its values as a table.
- `String? labelHeader`: The heading of the table's first column, such as "Month"; null for none.

## Its pieces

`ComicChartBand(low, high, …)`: A range behind the values of a `ComicChart`, such as a target.

- `double low`: The lowest value.
- `double high`: The highest value.
- `String? label`: The text in the legend.

Has to be true: `low <= high`.

`ComicChartSeries(label, values)`: A series of a `ComicChart`.

- `String label`: The name, for the legend and a screen reader.
- `List<double?> values`: The values, one for each label of the chart; null leaves a gap.

`RawChartValueFormat(…)`: How a chart writes its values, such as with a unit: on the axis, for a screen reader and in its table.

- `String prefix = ''`: The text before the number.
- `String suffix = ''`: The text after the number, such as a unit, with a space before it if it needs one.
- `int? fractionDigits`: The number of decimals; null uses as many as the ticks of the axis have, or up to 3.

Has to be true: `fractionDigits == null || fractionDigits >= 0`.

`RawChartValueFormat.custom(…)`: Writes what `builder` returns, such as "1.2k". Also takes `RawChartValueBuilder builder`. Without `prefix`, `suffix`.

Used with it: [`ComicButton`](button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:comic_ui/comic_ui.dart';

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
          ComicLineChart(
            labels: const ['1', '2', '3', '4'],
            series: [ComicChartSeries('Balance', balances)],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          ComicButton(
            child: Text(alternate ? 'Show January' : 'Show February'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```

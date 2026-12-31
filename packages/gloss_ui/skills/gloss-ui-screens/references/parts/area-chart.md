# Area chart: `GlossAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`GlossLineChart`](line-chart.md) for a value that rises and falls.
- [`GlossBarChart`](bar-chart.md) for separate amounts.

## How it is made

`GlossAreaChart(…)`

- `required List<String> labels`: The x labels.
- `required List<GlossSeries> series`: The lines.
- `required String semanticLabel`: What the chart shows, for a screen reader, which also reads the values.
- `double height = 200`: Its height.
- `RawChartValueFormat? valueFormat`: How values are written on the axis and for a screen reader, with a unit if you like (`RawChartValueFormat(suffix: ' h')`).
- `bool showTableToggle = false`: Whether a "Show data table" button stands under the chart.
- `String? labelHeader`: The heading of the table's first column, such as "Month".

## Its pieces

`GlossSeries(label, values, …)`: One series of values in a chart.

- `String label`: The name, in the legend and for a screen reader.
- `List<double> values`: Its figures.
- `Color? color`: The colour; null takes the next of Gloss's five: jade, blue, amber, violet and rose.

`RawChartValueFormat(…)`: How a chart writes its values, such as with a unit: on the axis, for a screen reader and in its table.

- `String prefix = ''`: The text before the number.
- `String suffix = ''`: The text after the number, such as a unit, with a space before it if it needs one.
- `int? fractionDigits`: The number of decimals; null uses as many as the ticks of the axis have, or up to 3.

Has to be true: `fractionDigits == null || fractionDigits >= 0`.

`RawChartValueFormat.custom(…)`: Writes what `builder` returns, such as "1.2k". Also takes `RawChartValueBuilder builder`. Without `prefix`, `suffix`.

Used with it: [`GlossButton`](button.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · cumulative spending'),
          const SizedBox(height: 12),
          GlossAreaChart(
            labels: const ['1', '2', '3', '4'],
            series: [GlossSeries('Spent', totals)],
            semanticLabel: '$period cumulative spending',
          ),
          const SizedBox(height: 12),
          GlossButton(
            child: Text(alternate ? 'Show January' : 'Show February'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```

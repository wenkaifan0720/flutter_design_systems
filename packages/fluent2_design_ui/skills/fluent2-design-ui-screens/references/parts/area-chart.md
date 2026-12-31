# Area chart: `Fluent2AreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`Fluent2LineChart`](line-chart.md) for a value that rises and falls.
- [`Fluent2BarChart`](bar-chart.md) for separate amounts.

## How it is made

`Fluent2AreaChart(…)`

- `required List<Fluent2ChartSeries> series`: The areas.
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

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          Fluent2AreaChart(
            labels: const ['1', '2', '3', '4'],
            series: [Fluent2ChartSeries('Spent', totals)],
            semanticLabel: '$period cumulative spending',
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

# Area chart: `HologramAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`HologramLineChart`](line-chart.md) for a value that rises and falls.
- [`HologramBarChart`](bar-chart.md) for separate amounts.

## How it is made

`HologramAreaChart(…)`

- `required List<String> labels`: The labels at the bottom, one for each value.
- `required List<HologramChartSeries> series`: The series.
- `required String semanticLabel`: The name for a screen reader, such as "Hours of each day".
- `double height = 200`: The height, with the labels.
- `HologramChartValueFormat? valueFormat`: How the values are written; null writes only the number, as in the user's language.
- `String? semanticSummary`: What a screen reader says about the values; null describes them.
- `HologramChartInteraction interaction = HologramChartInteraction.tapAndDrag`: How it reacts to the pointer and to touch.
- `String? emptyLabel`: The text when there are no values; null uses "No results" in the user's language.
- `ValueChanged<HologramChartPoint?>? onActivePointChanged`: Called with the highlighted point, or with null when there is none.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`HologramChartSeries(label, values, …)`: A series of values in a chart, with a name.

- `String label`: The name.
- `List<double?> values`: The values, one for each label; null leaves a gap.
- `Color? color`: The colour; null uses the next one of the theme.

Used with it: [`HologramButton`](button.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class TrackSpending extends StatefulWidget {
  const TrackSpending({super.key});

  @override
  State<TrackSpending> createState() => _TrackSpendingState();
}

class _TrackSpendingState extends State<TrackSpending> {
  bool alternate = false;

  String get period => alternate ? 'February' : 'January';

  List<double> get values =>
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
          HologramAreaChart(
            height: 160,
            labels: const ['1', '2', '3', '4'],
            series: [HologramChartSeries('Spent', values)],
            semanticLabel: '$period cumulative spending',
          ),
          const SizedBox(height: 12),
          HologramButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```

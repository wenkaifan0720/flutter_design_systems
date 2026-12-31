# Line chart: `HologramLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`HologramBarChart`](bar-chart.md) for a few separate amounts.
- [`HologramAreaChart`](area-chart.md) for an amount that adds up.
- [`HologramSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`HologramLineChart(…)`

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

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class CompareBalances extends StatefulWidget {
  const CompareBalances({super.key});

  @override
  State<CompareBalances> createState() => _CompareBalancesState();
}

class _CompareBalancesState extends State<CompareBalances> {
  bool alternate = false;

  String get period => alternate ? 'February' : 'January';

  List<double> get values =>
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
          HologramLineChart(
            height: 160,
            labels: const ['1', '2', '3', '4'],
            series: [HologramChartSeries('Balance', values)],
            semanticLabel: '$period daily balance',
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

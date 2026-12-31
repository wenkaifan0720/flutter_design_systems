# Bar chart: `HologramBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`HologramLineChart`](line-chart.md) for many values over time.
- [`HologramDonutChart`](pie-chart.md) for the parts of a whole.
- [`HologramHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`HologramBarChart(…)`

- `required List<String> labels`: The labels at the bottom, one for each value.
- `required List<HologramChartSeries> series`: The series.
- `required String semanticLabel`: The name for a screen reader, such as "Hours of each day".
- `bool horizontal = false`: Whether the bars are horizontal, for long labels or many of them.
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

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class CompareQuarters extends StatefulWidget {
  const CompareQuarters({super.key});

  @override
  State<CompareQuarters> createState() => _CompareQuartersState();
}

class _CompareQuartersState extends State<CompareQuarters> {
  bool alternate = false;

  String get period => alternate ? 'Q2' : 'Q1';

  List<double> get values =>
      alternate ? const [18, 10, 24] : const [12, 20, 16];

  List<String> get months =>
      alternate ? const ['Apr', 'May', 'Jun'] : const ['Jan', 'Feb', 'Mar'];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · monthly orders'),
          const SizedBox(height: 12),
          HologramBarChart(
            height: 160,
            labels: months,
            series: [HologramChartSeries('Orders', values)],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          HologramButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
          ),
        ],
      ),
    ),
  );
}
```

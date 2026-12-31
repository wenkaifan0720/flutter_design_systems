# Bar chart: `PixelBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`PixelLineChart`](line-chart.md) for many values over time.
- [`PixelDonutChart`](pie-chart.md) for the parts of a whole.
- [`PixelHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`PixelBarChart(…)`

- `required List<String> labels`: The labels along the axis, one for each value.
- `required List<PixelChartSeries> series`: The series.
- `required String semanticLabel`: The name for a screen reader, such as "Hours per day".
- `bool horizontal = false`: Whether the bars are horizontal.
- `int height = 80`: The height in art pixels, with the labels but without the names of the series.
- `PixelChartValueFormat? valueFormat`: How values are written, such as with a unit; null writes only the number.
- `String? semanticSummary`: What a screen reader reads about the data; null builds a sentence from it.
- `PixelChartInteraction interaction = PixelChartInteraction.tapAndDrag`: Which touches and clicks pick a point.
- `String? emptyLabel`: Shown when there are no values; "No results" in the app's language when null.
- `ValueChanged<PixelChartPoint?>? onActivePointChanged`: Called with the picked point, or with null when none is picked any more.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`PixelChartSeries(label, values, …)`: A series of a chart: a name and a value for each label.

- `String label`: The name, below the chart and beside a picked value.
- `List<double?> values`: The values, one for each label; null leaves a gap.
- `PixelRamp? ramp`: The colours; when null, the next ones of the theme.

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class CompareQuarters extends StatefulWidget {
  const CompareQuarters({super.key});

  @override
  State<CompareQuarters> createState() => _CompareQuartersState();
}

class _CompareQuartersState extends State<CompareQuarters> {
  bool alternate = false;

  String get period => alternate ? 'Q2' : 'Q1';

  List<double> get orders =>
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
          const PixelGapY(6),
          PixelBarChart(
            height: 80,
            labels: months,
            series: [PixelChartSeries('Orders', orders)],
            semanticLabel: '$period monthly orders',
          ),
          const PixelGapY(6),
          PixelButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
          ),
        ],
      ),
    ),
  );
}
```

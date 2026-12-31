# Line chart: `PixelLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`PixelBarChart`](bar-chart.md) for a few separate amounts.
- [`PixelAreaChart`](area-chart.md) for an amount that adds up.
- [`PixelSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`PixelLineChart(…)`

- `required List<String> labels`: The labels along the axis, one for each value.
- `required List<PixelChartSeries> series`: The series.
- `required String semanticLabel`: The name for a screen reader, such as "Hours per day".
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

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
          const PixelGapY(6),
          PixelLineChart(
            height: 80,
            labels: const ['1', '2', '3', '4'],
            series: [PixelChartSeries('Balance', balances)],
            semanticLabel: '$period daily balance',
          ),
          const PixelGapY(6),
          PixelButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```

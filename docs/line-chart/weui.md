# Line chart in WeUI

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/weui.md) for a few separate amounts.
- [Area chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/weui.md) for an amount that adds up.
- [Sparkline](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/weui.md) for the direction alone, beside a figure.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Compare daily balances

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
          const SizedBox(height: 8),
          WeLineChart(
            height: 180,
            categories: const ['1', '2', '3', '4'],
            series: [
              WeChartSeries(
                label: 'Balance',
                points: [
                  for (final (i, y) in balances.indexed)
                    WeChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          WeButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const WeApp(
    home: Center(child: CompareBalances()),
  ),
);
```

## Parameters

- `series`: The series.
- `categories`: The categories below the chart.
- `semanticLabel`: The name for a screen reader.
- `valueFormat`: How values are written; as plain numbers when null.
- `height`: The height without the legend; when null, 200, or as much as the rows of a horizontal bar chart need.
- `onActivePointChanged`: Called with the picked point, and with null when none is picked.
- `highlighted`: The point that is highlighted while none is picked, such as the one of today.
- `yIncludesZero`: Whether the values start at 0.
- `emptyLabel`: The text when there are no values; "No results" in the app's language when null.
- `xAxis`: What the x values are, without `categories`.
- `formatX`: Writes a value of x; when null, a number or a date in the app's language.
- `semanticSummary`: A sentence about the values, for a screen reader; when null, one is made from them.
- `interaction`: Which gestures pick a point.
- `onShowTable`: Called when a screen reader asks for the values as a table; null doesn't offer it.

API: [WeLineChart](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeLineChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point, Up and Down from one series to the other, and Home and End to the first and the last point. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked. In most design systems an action, "Show data table", opens the values as a table.
- **Zoom.** Where a design system has a [chart overview](../chart-overview/), people can zoom in a chart that you give a range.
- **Direction and type.** In right-to-left text the values run from the right, and Left and Right follow them. The labels on the axes grow with larger text.

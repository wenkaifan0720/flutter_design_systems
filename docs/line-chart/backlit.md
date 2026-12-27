# Line chart in Backlit

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/backlit.md) for a few separate amounts.
- [Area chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/backlit.md) for an amount that adds up.
- [Sparkline](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/backlit.md) for the direction alone, beside a figure.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Compare daily balances

The picked point glows, and the readout stands beside it. The arrow keys move the pick.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
          BacklitLineChart(
            height: 180,
            categories: const ['1', '2', '3', '4'],
            series: [
              BacklitChartSeries(
                label: 'Balance',
                points: [
                  for (final (i, y) in balances.indexed)
                    BacklitChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          BacklitButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const BacklitApp(
    home: Center(child: CompareBalances()),
  ),
);
```

## Parameters

- `series`: The series: each a `BacklitChartSeries` with a label and its points.
- `categories`: The names along the x axis, one per point.
- `semanticLabel`: What the chart shows, for a screen reader.
- `valueFormat`: How a value is written on the axis and in the readout.
- `height`: The chart's height.
- `onActivePointChanged`: Receives the picked point as a pointer or the arrow keys move.
- `highlighted`: The point that glows while none is picked, such as today.
- `yIncludesZero`: Whether the scale starts at 0.
- `emptyLabel`: What stands in the chart while there is no data.

API: [BacklitLineChart](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitLineChart-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the period button and activate it. Where the chart accepts focus, try its arrow keys to inspect a point.
- **Screen readers.** Read the period and the chart’s description. The value or summary provided by the look changes with the data.
- **Direction and type.** The surrounding text follows reading direction. Check the plot’s own ordering, labels and legend in RTL and at larger type.

# Line chart in Civic

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/civic.md) for a few separate amounts.
- [Area chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/civic.md) for an amount that adds up.
- [Sparkline](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/civic.md) for the direction alone, beside a figure.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Compare daily balances

The table below the chart gives every value.

```dart
import 'package:civic_ui/civic_ui.dart';

class CompareBalances extends StatefulWidget {
  const CompareBalances({super.key});
  @override
  State<CompareBalances> createState() => _CompareBalancesState();
}

class _CompareBalancesState extends State<CompareBalances> {
  bool alternate = false;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          CivicSegmentedControl<bool>(
            labelText: 'Show',
            segments: const [
              CivicSegment(value: false, label: 'January'),
              CivicSegment(value: true, label: 'February'),
            ],
            value: alternate,
            onChanged: (next) => setState(() => alternate = next),
          ),
          CivicLineChart(
            height: 180,
            title: Text('Daily balance, ${alternate ? 'February' : 'January'}'),
            labelHeader: 'Day',
            labels: const ['Day 1', 'Day 2', 'Day 3', 'Day 4'],
            series: [
              CivicChartSeries(
                'Total',
                alternate ? const [86, 92, 98, 112] : const [90, 100, 94, 106],
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: CompareBalances()),
  ),
);
```

## Parameters

- `title`: The title, also for a screen reader.
- `labels`: The labels below the chart, one for each value of a series.
- `series`: The series.
- `summary`: A sentence below the title about what the chart shows.
- `labelHeader`: The heading of the table's first column, such as "Month".
- `missingLabel`: The text for a missing value, such as "No data yet"; "Empty" in the app's language when null.

API: [CivicLineChart](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicLineChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point, Up and Down from one series to the other, and Home and End to the first and the last point. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked. In most design systems an action, "Show data table", opens the values as a table.
- **Zoom.** Where a design system has a [chart overview](../chart-overview/), people can zoom in a chart that you give a range.
- **Direction and type.** In right-to-left text the values run from the right, and Left and Right follow them. The labels on the axes grow with larger text.

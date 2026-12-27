# Line chart in Frosted Glass

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/frosted.md) for a few separate amounts.
- [Area chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/frosted.md) for an amount that adds up.
- [Sparkline](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/frosted.md) for the direction alone, beside a figure.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Compare daily balances

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
          const SizedBox(height: 12),
          FrostedLineChart(
            labels: const ['1', '2', '3', '4'],
            series: [FrostedChartSeries('Balance', balances)],
            label: '$period daily balance',
          ),
          const SizedBox(height: 12),
          FrostedButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const FrostedApp(
    home: Center(child: CompareBalances()),
  ),
);
```

## Parameters

- `labels`: A label for each position along the horizontal axis.
- `series`: The series name and ordered measurements.
- `label`: Names the chart and period.
- `height`: Sets the plot height.
- `format`: Formats numeric readings.

API: [FrostedLineChart](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedLineChart-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the period button and activate it. Where the chart accepts focus, try its arrow keys to inspect a point.
- **Screen readers.** Read the period and the chart’s description. The value or summary provided by the look changes with the data.
- **Direction and type.** The surrounding text follows reading direction. Check the plot’s own ordering, labels and legend in RTL and at larger type.

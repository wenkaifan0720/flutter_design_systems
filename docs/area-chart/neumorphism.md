# Area chart in Neumorphism

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/neumorphism.md) for a value that rises and falls.
- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/neumorphism.md) for separate amounts.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Track cumulative spending

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          NeumorphicAreaChart(
            labels: const ['1', '2', '3', '4'],
            series: [NeumorphicChartSeries('Spent', totals)],
            semanticLabel: '$period cumulative spending',
          ),
          const SizedBox(height: 12),
          NeumorphicButton(
            child: Text(alternate ? 'Show January' : 'Show February'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: TrackSpending()),
  ),
);
```

## Parameters

- `labels`: A label for each position along the horizontal axis.
- `series`: The series name and ordered measurements.
- `semanticLabel`: Names the chart and period.
- `height`: Sets the plot height.
- `format`: Formats numeric readings.

API: [NeumorphicAreaChart](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicAreaChart-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the period button and activate it. Where the chart accepts focus, try its arrow keys to inspect a point.
- **Screen readers.** Read the period and the chart’s description. The value or summary provided by the look changes with the data.
- **Direction and type.** The surrounding text follows reading direction. Check the plot’s own ordering, labels and legend in RTL and at larger type.

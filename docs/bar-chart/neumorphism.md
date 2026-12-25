# Bar chart in Neumorphism

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/neumorphism.md) for many values over time.
- [Pie or donut chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/neumorphism.md) for the parts of a whole.
- [Heatmap](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/neumorphism.md) for amounts in rows and columns.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Compare monthly orders

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          const SizedBox(height: 12),
          NeumorphicBarChart(
            labels: months,
            series: [NeumorphicChartSeries('Orders', orders)],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          NeumorphicButton(
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: CompareQuarters()),
  ),
);
```

## Parameters

- `labels`: A label for each position along the horizontal axis.
- `series`: The series name and ordered measurements.
- `semanticLabel`: Names the chart and period.
- `height`: Sets the plot height.
- `format`: Formats numeric readings.

API: [NeumorphicBarChart](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicBarChart-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the period button and activate it. Where the chart accepts focus, try its arrow keys to inspect a point.
- **Screen readers.** Read the period and the chart’s description. The value or summary provided by the look changes with the data.
- **Direction and type.** The surrounding text follows reading direction. Check the plot’s own ordering, labels and legend in RTL and at larger type.

# Bar chart in Liquid Glass

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/liquid_glass.md) for many values over time.
- [Pie or donut chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/liquid_glass.md) for the parts of a whole.
- [Heatmap](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/liquid_glass.md) for amounts in rows and columns.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Compare monthly orders

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class CompareQuarters extends StatefulWidget {
  const CompareQuarters({super.key});

  @override
  State<CompareQuarters> createState() => _CompareQuartersState();
}

class _CompareQuartersState extends State<CompareQuarters> {
  bool alternate = false;

  String get period => alternate ? 'Q2' : 'Q1';

  List<double?> get orders =>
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
          SizedBox(
            height: 160,
            child: GlassBarChart(
              categories: months,
              series: [GlassChartSeries(label: 'Orders', values: orders)],
              semanticLabel: '$period monthly orders',
            ),
          ),
          const SizedBox(height: 12),
          GlassButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: CompareQuarters()),
  ),
);
```

## Parameters

- `categories`: The categories along x, one bar each.
- `series`: The values; more than one series stack.
- `semanticLabel`: What the chart shows ("Steps this week"), said first by a screen reader.
- `valueFormat`: How the values are written, on the axis, in the callout and to a screen reader; null: the reader's numbers.
- `visibleCount`: How many categories are in view at once; fewer than all, and the bars scroll sideways.
- `onSelected`: Called with the category picked, or null when the pick goes.
- `calloutBuilder`: What the callout over a picked bar shows; null: a `GlassChartCallout` of its category and value.
- `enabled`: Whether a finger, a mouse or the keyboard picks a bar.

API: [GlassBarChart](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassBarChart-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the period button and activate it. Where the chart accepts focus, try its arrow keys to inspect a point.
- **Screen readers.** Read the period and the chart’s description. The value or summary provided by the look changes with the data.
- **Direction and type.** The surrounding text follows reading direction. Check the plot’s own ordering, labels and legend in RTL and at larger type.

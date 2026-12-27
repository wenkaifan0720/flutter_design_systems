# Sparkline in Material 3 Expressive

A sparkline is a small line without axes that shows where a value is heading.

**Use it** beside a figure or a name.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/material_expressive.md) when people need to read the values.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/material_expressive.md) for the figure itself.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Read a five-day trend

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class ReadDailyTrend extends StatefulWidget {
  const ReadDailyTrend({super.key});
  @override
  State<ReadDailyTrend> createState() => _ReadDailyTrendState();
}

class _ReadDailyTrendState extends State<ReadDailyTrend> {
  bool alternate = false;

  String get period => alternate ? 'Week 2' : 'Week 1';

  List<double> get requests =>
      alternate ? const [9, 8, 6, 7, 4] : const [3, 5, 4, 6, 8];

  static const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$period · ${requests.first.toInt()} requests on Monday, ${requests.last.toInt()} on Friday',
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: 106,
            child: ExpressiveSparkline(
              points: [
                for (var i = 0; i < requests.length; i++)
                  ExpressiveChartPoint(days[i], requests[i]),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ExpressiveFilledButton(
            child: Text(alternate ? 'Show Week 1' : 'Show Week 2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: ReadDailyTrend()),
  ),
);
```

## Parameters

- `points`: Daily names and measurements in chronological order.
- `aspectRatio`: Width of the small plot relative to its height.

API: [ExpressiveSparkline](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveSparkline-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the week button and activate it. A sparkline may be a single reading rather than a series of focus stops.
- **Screen readers.** The adjacent text names the week and gives its first and last counts. Compare it with the description the look gives its sparkline.
- **Direction and type.** The small plot sits beside the week’s reading. Check the direction of the line and the larger text separately.

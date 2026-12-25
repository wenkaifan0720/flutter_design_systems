# Sparkline in Fluent 2

A sparkline is a small line without axes that shows where a value is heading.

**Use it** beside a figure or a name.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/fluent2.md) when people need to read the values.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/fluent2.md) for the figure itself.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent 2](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Read a five-day trend

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
            child: Fluent2Sparkline(
              values: requests,
              semanticLabel: '$period daily requests',
            ),
          ),
          const SizedBox(height: 12),
          Fluent2Button(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Week 1' : 'Show Week 2'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: ReadDailyTrend()),
  ),
);
```

## Parameters

- `values`: Daily counts in chronological order.
- `semanticLabel`: Names the series and period.
- `width`: Sets the width of the small plot.
- `height`: Sets the height of the small plot.

API: [Fluent2Sparkline](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Sparkline-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the week button and activate it. A sparkline may be a single reading rather than a series of focus stops.
- **Screen readers.** The adjacent text names the week and gives its first and last counts. Compare it with the description the look gives its sparkline.
- **Direction and type.** The small plot sits beside the week’s reading. Check the direction of the line and the larger text separately.

# Sparkline in Civic

A sparkline is a small line without axes that shows where a value is heading.

**Use it** beside a figure or a name.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/civic.md) when people need to read the values.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/civic.md) for the figure itself.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Read a five-day trend

```dart
import 'package:civic_ui/civic_ui.dart';

class ReadDailyTrend extends StatefulWidget {
  const ReadDailyTrend({super.key});
  @override
  State<ReadDailyTrend> createState() => _ReadDailyTrendState();
}

class _ReadDailyTrendState extends State<ReadDailyTrend> {
  bool alternate = false;

  List<double> get requests =>
      alternate ? const [9, 8, 6, 7, 4] : const [3, 5, 4, 6, 8];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        CivicSegmentedControl<bool>(
          labelText: 'Show',
          segments: const [
            CivicSegment(value: false, label: 'First week'),
            CivicSegment(value: true, label: 'Second week'),
          ],
          value: alternate,
          onChanged: (next) => setState(() => alternate = next),
        ),
        CivicSparkline(label: 'Requests each day', values: requests),
        Text(
          'Monday ${requests.first.round()}, Friday ${requests.last.round()}',
        ),
      ],
    ),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: ReadDailyTrend()),
  ),
);
```

## Parameters

- `label`: Names the trend for a screen reader.
- `values`: The values, in order.
- `valueLabel`: Says a value as text.
- `width`: The line’s width.
- `height`: The line’s height.

API: [CivicSparkline](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicSparkline-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the week button and activate it. A sparkline may be a single reading rather than a series of focus stops.
- **Screen readers.** The adjacent text names the week and gives its first and last counts. Compare it with the description the look gives its sparkline.
- **Direction and type.** The small plot sits beside the week’s reading. Check the direction of the line and the larger text separately.

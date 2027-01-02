# Chart overview in Minimal

A chart overview is a small chart of everything, with a window on the part that the charts above it show.

**Use it** for charts that people zoom in, such as a year of days.

**Use instead:**

- [Sparkline](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/minimal.md) for the direction alone, beside a figure.
- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/minimal.md) to choose the days before the data loads.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Look into a year of visits

```dart
import 'dart:math' as math;

import 'package:minimal_ui/minimal_ui.dart';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// The days of a year, and how many people came on each.
final _days = [for (var i = 1; i <= 365; i++) DateTime(2026, 1, i)];
final _labels = [for (final d in _days) '${d.day} ${_months[d.month - 1]}'];
final _visits = [
  for (final (i, day) in _days.indexed)
    ((700 + i * 2 + 90 * math.sin(i * 1.7)) * (day.weekday > 5 ? 0.55 : 1))
        .roundToDouble(),
];
final _signups = [
  for (final (i, visits) in _visits.indexed)
    (visits * (0.03 + 0.01 * math.sin(i * 2.3))).roundToDouble(),
];

class ExploreYear extends StatefulWidget {
  const ExploreYear({super.key});
  @override
  State<ExploreYear> createState() => _ExploreYearState();
}

class _ExploreYearState extends State<ExploreYear> {
  static const spans = {
    '7 days': RawChartRange.last(7),
    '30 days': RawChartRange.last(30),
    'All': null,
  };

  // The charts and the overview share it. Null is everything.
  final range = RawChartRangeController(spans['30 days']);

  @override
  void dispose() {
    range.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ValueListenableBuilder(
              valueListenable: range,
              builder: (context, shown, _) => MinimalSegmentedButton<String?>(
                semanticLabel: 'Days in view',
                expand: false,
                segments: [
                  for (final name in spans.keys)
                    MinimalButtonSegment(name, Text(name)),
                ],
                // None is chosen after people zoomed by hand.
                value: {
                  for (final MapEntry(:key, :value) in spans.entries)
                    value: key,
                }[shown],
                onChanged: (name) => range.value = spans[name],
              ),
            ),
          ),
          const Text('Visits'),
          MinimalLineChart(
            range: range,
            series: [MinimalChartSeries('Visits', _visits)],
            labels: _labels,
            height: 140,
          ),
          const Text('Sign-ups'),
          MinimalBarChart(
            _signups,
            range: range,
            labels: _labels,
            height: 80,
            semanticLabel: 'Sign-ups',
          ),
          MinimalChartOverview(
            range: range,
            series: [MinimalChartSeries('Visits', _visits)],
            labels: _labels,
            semanticLabel: 'Visits, the whole year',
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: ExploreYear()),
  ),
);
```

## Parameters

- `range`: What is in view, as the charts have it.
- `series`: The series.
- `labels`: A label for each value, as the charts have them.
- `height`: The height.
- `semanticLabel`: The name for a screen reader; null uses the names of the `series`.

API: [MinimalChartOverview](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalChartOverview-class.html)

## Shared behaviour

- **One range.** Charts and overview with the same controller show the same part. Where people point in one of the charts, the others show the same place. Whoever gives a chart a range also gives it an overview or a few spans to choose from like those above, as a finger doesn’t find the way back to everything by itself.
- **Mouse.** In a chart, drag over a part to zoom to it, and double-click for everything. Control or Command with the wheel zooms, and a sideways wheel or a drag on the labels moves the chart. The wheel alone scrolls the page.
- **Touch.** Two fingers zoom. Then one finger moves the chart, and reads it after a short hold. At the end of the data the drag goes on to the page around it.
- **Keyboard and focus.** In a chart + and − zoom, 0 shows everything, and Shift with an arrow key moves it. In the overview the window and its two ends are Tab stops, which the arrow keys move.
- **Height.** The scale fits what is in view. It grows at once as a higher value comes in, and gets smaller when the hand lets go.
- **Screen readers.** A chart is read with the part in view, and has actions to zoom. The window and its two ends are sliders.
- **Direction and type.** In right-to-left text the newest values are on the left, in the charts and below them. The labels on the axes grow with larger text.

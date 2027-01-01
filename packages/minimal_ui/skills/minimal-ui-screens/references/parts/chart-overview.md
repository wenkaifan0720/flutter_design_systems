# Chart overview: `MinimalChartOverview`

A chart overview is a small chart of everything, with a window on the part that the charts above it show.

**Use it** for charts that people zoom in, such as a year of days.

**Use instead:**

- [`MinimalSparkline`](sparkline.md) for the direction alone, beside a figure.
- [`MinimalDateRangePicker`](date-range-picker.md) to choose the days before the data loads.

## How it is made

`MinimalChartOverview(…)`

- `required RawChartRangeController range`: What is in view, as the charts have it.
- `required List<MinimalChartSeries> series`: The series.
- `List<String>? labels`: A label for each value, as the charts have them.
- `double height = 40`: The height.
- `String? semanticLabel`: The name for a screen reader; null uses the names of the `series`.

## Its pieces

`MinimalChartSeries(name, values, …)`: A named series of values for a `MinimalLineChart` or a `MinimalAreaChart`.

- `String name`: Its name in the legend.
- `List<double> values`: Its values, one for each label.
- `Color? color`: Its colour; null uses the next of `minimalChartPalette`.

`RawChartRangeController(value)`: Which part of the x axis is in view, for `RawChart.range`.

- `RawChartRange? value`: The current value stored in this notifier.

Used with it: [`MinimalBarChart`](bar-chart.md), [`MinimalButtonSegment`](segmented-control.md), [`MinimalLineChart`](line-chart.md), [`MinimalSegmentedButton`](segmented-control.md).

## Look into a year of visits

Drag the window or one of its ends, and both charts follow. Drag over a few days in a chart to see only those. All brings the whole year back.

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
```

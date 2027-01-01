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
              builder: (context, shown, _) => MinimalToggleGroup<String>(
                semanticLabel: 'Days in view',
                items: [
                  for (final name in spans.keys)
                    MinimalToggleItem(name, label: Text(name)),
                ],
                // None is on after people zoomed by hand.
                selected: {
                  for (final MapEntry(:key, :value) in spans.entries)
                    if (value == shown) key,
                },
                onSelectionChanged: (names) =>
                    range.value = spans[names.first],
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

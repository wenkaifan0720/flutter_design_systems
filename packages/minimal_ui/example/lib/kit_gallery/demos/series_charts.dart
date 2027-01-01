/// Series over time and parts of a whole: line, area and donut charts,
/// with their legend, readout, loading and empty states.
library;

import 'dart:math' as math;

import 'package:minimal_ui/minimal_ui.dart';

import '../kit.dart';

const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug'];
const _year = [..._months, 'Sep', 'Oct', 'Nov', 'Dec'];

Widget kitSeriesChartsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Line, area, donut',
  sections: [
    kitSection(
      'Line chart',
      children: [
        kitSpecimenLineChartTwo(),
        kitNote(
          'Point at it, drag a finger across, or tab to it and use the arrows.',
        ),
      ],
    ),
    kitSection('Area chart', children: [kitSpecimenAreaChartRevenue()]),
    kitSection(
      'A year to zoom in',
      children: [
        const _YearOfVisits(),
        kitNote(
          'Drag over a few days with the mouse, or zoom with two fingers. The '
          'small chart below moves both.',
        ),
      ],
    ),
    kitSection('Donut', children: [kitSpecimenPieChartHours()]),
    // Each state named under it, so a held place never reads as a gap; each
    // at the loaded chart's own height, the place it holds.
    kitSection(
      'Loading and empty',
      children: [
        const MinimalLineChart(series: [], loading: true),
        kitNote('Loading: a skeleton holds the plot\'s place.'),
        // Each caption keeps to its own plot: more air under it than over.
        const SizedBox.square(dimension: MinimalSpacing.s16),
        const MinimalLineChart(series: [], emptyLabel: 'No signups this week'),
        kitNote('Empty: the plot keeps its place and says why.'),
        const SizedBox.square(dimension: MinimalSpacing.s16),
        const _EmptyDonut(),
        kitNote(
          'An empty donut: its ring at the full size, and why in the middle.',
        ),
      ],
    ),
  ],
);

/// The visits and sign-ups of a year, in two charts with the same range.
class _YearOfVisits extends StatefulWidget {
  const _YearOfVisits();

  @override
  State<_YearOfVisits> createState() => _YearOfVisitsState();
}

class _YearOfVisitsState extends State<_YearOfVisits> {
  final RawChartRangeController _range = RawChartRangeController(
    const RawChartRange.last(90),
  );

  static final List<String> _dates = [
    for (var i = 0; i < 365; i++)
      switch (DateTime(2026, 1, 1 + i)) {
        final day => '${day.day} ${_year[day.month - 1]}',
      },
  ];

  // Quiet weekends, and more from month to month.
  static final List<double> _visits = [
    for (var i = 0; i < 365; i++)
      ((700 + i * 2 + 90 * math.sin(i * 1.7)) *
              (DateTime(2026, 1, 1 + i).weekday > 5 ? 0.55 : 1))
          .roundToDouble(),
  ];

  static final List<double> _signups = [
    for (final (i, v) in _visits.indexed)
      (v * (0.03 + 0.01 * math.sin(i * 2.3))).roundToDouble(),
  ];

  @override
  void dispose() {
    _range.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visits = [MinimalChartSeries('Visits', _visits)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: MinimalSpacing.s16,
      children: [
        MinimalLineChart(
          range: _range,
          series: visits,
          labels: _dates,
          semanticLabel: 'Visits',
        ),
        MinimalBarChart(
          _signups,
          range: _range,
          labels: _dates,
          semanticLabel: 'Sign-ups',
        ),
        MinimalChartOverview(
          range: _range,
          series: visits,
          labels: _dates,
          semanticLabel: 'Visits, the whole year',
        ),
      ],
    );
  }
}

/// A donut with nothing logged, standing where the full donut above stands:
/// at the start of a column wide enough for that one's legend beside it,
/// centred in a narrower one. With no parts there is no legend, so the
/// chart alone would centre its ring.
class _EmptyDonut extends StatelessWidget {
  const _EmptyDonut();

  /// The donut's own size, as the full one above takes it.
  static const double _size = 168;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const ring = MinimalPieChart(slices: [], emptyLabel: 'No hours yet');
      // The width at which the full donut sets its legend beside it.
      if (box.maxWidth < _size + 200) return ring;
      return const Align(
        alignment: AlignmentDirectional.centerStart,
        child: SizedBox(width: _size, child: ring),
      );
    },
  );
}

// --- specimens ---------------------------------------------------------------

/// Two plans' signups over a week.
Widget kitSpecimenLineChartTwo() => const MinimalLineChart(
  semanticLabel: 'Signups this week',
  labels: _days,
  series: [
    MinimalChartSeries('Pro', [12, 18, 15, 22, 28, 19, 24]),
    MinimalChartSeries('Free', [30, 26, 34, 31, 38, 42, 40]),
  ],
);

/// Dollars in thousands, a whole thousand without its ".0" (`$5k`, `$7.5k`).
String _thousands(double v) {
  if (v < 1000) return '\$${v.round()}';
  final k = v / 1000;
  return k == k.roundToDouble()
      ? '\$${k.round()}k'
      : '\$${k.toStringAsFixed(1)}k';
}

/// Revenue by month.
Widget kitSpecimenAreaChartRevenue() => MinimalAreaChart(
  semanticLabel: 'Revenue by month',
  labels: _months,
  format: _thousands,
  series: const [
    MinimalChartSeries('Revenue', [
      4200,
      4800,
      4600,
      5900,
      6400,
      7100,
      6900,
      8200,
    ]),
  ],
);

/// A week's hours by kind of work.
Widget kitSpecimenPieChartHours() => const MinimalPieChart(
  semanticLabel: 'Hours this week',
  centerLabel: 'Hours',
  slices: [
    MinimalChartSlice('Design', 14),
    MinimalChartSlice('Build', 18),
    MinimalChartSlice('Review', 6),
    MinimalChartSlice('Meetings', 4),
  ],
);

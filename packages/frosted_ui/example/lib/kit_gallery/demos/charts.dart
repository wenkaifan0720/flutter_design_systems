/// Frosted's charts, drawn from sample figures: the [FrostedTrailChart] of the
/// net worth by month, of Everyday's balance by its steps and of
/// Investing's value by day (and a bare trail with no axis), October's
/// [FrostedSpendChart] against its pace under its [FrostedChartKey] of
/// [FrostedKey]s, Lisbon's [FrostedGoalChart] with the keys in its head, the
/// [FrostedDayBars] of Dining out's month, of Savings' interest by month and
/// of what went into the goals stacked, November's bills as a
/// [FrostedStepsChart], and the [FrostedFan] of what leaves Everyday on its own,
/// each flow a [FrostedFanEnd]; and storage on a [FrostedGauge], commits
/// by hour on a [FrostedHeatmap] and pets on a [FrostedScatter].
library;

import 'package:frosted_ui/frosted_ui.dart';

import '../kit.dart';

Widget kitChartsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Charts',
  sections: [
    kitSection(
      'Line',
      children: const [
        FrostedLineChart(
          label: 'Visitors',
          labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
          current: 4,
          series: [
            // The week stands at Friday: nothing after it yet.
            FrostedChartSeries('Visitors', [
              120,
              180,
              150,
              210,
              240,
              null,
              null,
            ]),
          ],
        ),
        FrostedLineChart(
          label: 'Sign-ups by channel',
          labels: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'],
          series: [
            FrostedChartSeries('Search', [40, 52, 61, 58, 72, 80]),
            FrostedChartSeries('Social', [22, 30, 28, 41, 39, 50]),
            FrostedChartSeries('Referral', [10, 12, 18, 16, 21, 27]),
          ],
        ),
      ],
    ),
    kitSection(
      'Area',
      children: const [
        FrostedAreaChart(
          label: 'Storage used',
          labels: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'],
          series: [
            FrostedChartSeries('Photos', [2, 3, 3.5, 5, 6.2, 7]),
          ],
        ),
      ],
    ),
    kitSection(
      'Bar',
      children: const [
        FrostedBarChart(
          label: 'Steps',
          labels: ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
          current: 4,
          series: [
            FrostedChartSeries('Steps', [6200, 8400, 7100, 9900, 4300, 0, 0]),
          ],
        ),
        FrostedBarChart(
          label: 'Tickets opened and closed',
          labels: ['W1', 'W2', 'W3', 'W4'],
          series: [
            FrostedChartSeries('Opened', [14, 22, 18, 9]),
            FrostedChartSeries('Closed', [11, 19, 21, 15]),
          ],
        ),
      ],
    ),
    kitSection(
      'Pie and donut',
      children: [
        kitRow(const [
          FrostedPieChart(
            label: 'Time spent',
            center: Text('38 h'),
            size: 160,
            slices: [
              FrostedPieSlice('Focus', 18),
              FrostedPieSlice('Meetings', 12),
              FrostedPieSlice('Email', 8),
            ],
          ),
          FrostedPieChart(
            label: 'Browsers',
            donut: false,
            size: 160,
            slices: [
              FrostedPieSlice('Safari', 46),
              FrostedPieSlice('Chrome', 38),
              FrostedPieSlice('Other', 16),
            ],
          ),
        ]),
      ],
    ),
    kitSection(
      'Sparkline',
      children: [
        kitRow(const [
          FrostedSparkline([3, 5, 4, 7, 6, 9], label: 'Sign-ups', width: 120),
          FrostedSparkline(
            [9, 8, 8.5, 6, 6.5, 4],
            label: 'Errors',
            width: 120,
            area: false,
          ),
        ]),
      ],
    ),
    // At a row's size: filling the column it reads as a chart that has lost
    // its axes.
    kitSection(
      'October day by day, against its pace',
      children: [kitSpecimenSpendChart()],
    ),
    kitSection(
      'Lisbon in May, saved and where it is headed',
      children: [kitSpecimenGoalChart()],
    ),
    kitSection('Gauge', children: const [_Gauges()]),
    kitSection('Heatmap', children: const [_Heat()]),
    kitSection('Scatter', children: const [_Scatter()]),
  ],
);

// --- Sample figures ---------------------------------------------------------

// --- Specimens --------------------------------------------------------------
// One builder per specimen in metadata.yaml. The stage (kitSpecimenStage)
// styles them; a builder never names a style.

/// Spending's day by day: the keys over the chart, as the page sets them
/// (16 over the plot), the rent named on the 1st, today the 28th.
Widget kitSpecimenSpendChart() => const Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [SizedBox.square(dimension: FrostedChromeMetrics.chartTop)],
);

/// Lisbon in May: its caption and keys in a head row, then what was saved
/// by month, where $150 a month leads it, and the target.
Widget kitSpecimenGoalChart() => Builder(
  builder: (context) {
    final t = FrostedTheme.pageOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: FrostedSpacing.s10,
      children: [
        // .rec-chart-h { display: flex; justify-content: space-between;
        // gap: 8px; flex-wrap: wrap }
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: FrostedSpacing.s8,
          runSpacing: FrostedSpacing.s8,
          children: [
            // What is saved today (the line's end), not the projection's.
            Text(r'$2,840 saved of $4,000', style: t.textTheme.labelMedium),
          ],
        ),
      ],
    );
  },
);

/// Savings over five months, filled under its line.
Widget kitSpecimenAreaChart() => const FrostedAreaChart(
  label: 'Saved this year',
  labels: ['Jun', 'Jul', 'Aug', 'Sep', 'Oct'],
  series: [
    FrostedChartSeries('Savings', [820, 1140, 1390, 1720, 2050]),
  ],
);

/// Spending by week, this week lit.
Widget kitSpecimenBarChart() => const FrostedBarChart(
  label: 'Spent each week',
  labels: ['W1', 'W2', 'W3', 'W4'],
  current: 3,
  series: [
    FrostedChartSeries('Spent', [412, 380, 466, 298]),
  ],
);

/// The balance across a week.
Widget kitSpecimenLineChart() => const FrostedLineChart(
  label: 'Balance',
  labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
  series: [
    FrostedChartSeries('This week', [4210, 4185, 4320, 4290, 4480]),
  ],
);

/// October by category, the total in its middle.
Widget kitSpecimenPieChart() => const FrostedPieChart(
  label: 'October by category',
  center: Text(r'$1,260'),
  slices: [
    FrostedPieSlice('Groceries', 420),
    FrostedPieSlice('Dining out', 310),
    FrostedPieSlice('Transport', 180),
    FrostedPieSlice('Other', 350),
  ],
);

/// Six weeks of saving in a line.
Widget kitSpecimenSparkline() => const Center(
  heightFactor: 1,
  child: SizedBox(
    width: 160,
    child: FrostedSparkline([3, 5, 4, 7, 6, 9], label: 'Saved each week'),
  ),
);

class _Gauges extends StatelessWidget {
  const _Gauges();

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 24,
    runSpacing: 16,
    children: [
      for (final used in const [40.0, 72.0, 92.0])
        FrostedGauge(
          value: used,
          max: 100,
          low: 60,
          high: 85,
          optimum: 0,
          label: 'Storage',
          valueFormat: const RawChartValueFormat(suffix: ' GB'),
        ),
    ],
  );
}

class _Heat extends StatelessWidget {
  const _Heat();

  @override
  Widget build(BuildContext context) => const FrostedHeatmap(
    semanticLabel: 'Commits',
    rowLabels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
    columnLabels: ['9 AM', '11 AM', '1 PM', '3 PM', '5 PM'],
    values: [
      [4, 1, 2, 5, 3],
      [0, 3, 1, 6, 2],
      [2, 5, 3, 4, 1],
      [1, 2, 0, 5, 4],
      [3, 6, 2, 1, null],
    ],
  );
}

class _Scatter extends StatelessWidget {
  const _Scatter();

  @override
  Widget build(BuildContext context) => const FrostedScatter(
    semanticLabel: 'Age and weight',
    series: [
      RawChartSeries(
        label: 'Cats',
        points: [
          RawChartPoint(1.2, 3.6),
          RawChartPoint(2.6, 4.4),
          RawChartPoint(4.1, 4.9),
          RawChartPoint(6.5, 5.2),
          RawChartPoint(9, 4.6),
        ],
      ),
      RawChartSeries(
        label: 'Dogs',
        points: [
          RawChartPoint(0.8, 8.5),
          RawChartPoint(2, 21),
          RawChartPoint(3.5, 18.4),
          RawChartPoint(5.2, 27.3),
          RawChartPoint(7.8, 24.1),
          RawChartPoint(10.5, 19.6),
        ],
      ),
    ],
  );
}

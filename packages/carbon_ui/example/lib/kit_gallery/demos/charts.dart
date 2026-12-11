import 'package:carbon_ui/carbon_ui.dart';

import '../kit.dart';

/// Line, bar and pie charts, the sparkline, the gauge, the heatmap and the
/// scatter.
Widget kitChartsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Charts',
  sections: const [
    _Lines(),
    _Bars(),
    _Pie(),
    KitSection(
      title: 'Gauge',
      note:
          'A reading on an arc: storage in use, fine to 60 GB, a warning to '
          '85 GB, full past it.',
      children: [_Gauges()],
    ),
    KitSection(
      title: 'Heatmap',
      note:
          'Commits by weekday and hour; a pointer, a finger or the arrow keys '
          'read a cell. Friday at 5 PM has no data.',
      children: [_Heat()],
    ),
    KitSection(
      title: 'Scatter',
      note:
          'Pets by age and weight, a mark to each series; the nearest point '
          'is picked.',
      children: [_Scatter()],
    ),
  ],
);

class _Lines extends StatelessWidget {
  const _Lines();

  @override
  Widget build(BuildContext context) => const KitSection(
    title: 'Line chart and sparkline',
    note: "Carbon Charts' line chart in its categorical palette, and a sparkline inline.",
    children: [
      CarbonLineChart(
        semanticLabel: 'Pages a day',
        series: [
          CarbonChartSeries(
            label: 'Pages',
            points: [
              CarbonChartPoint(0, 24),
              CarbonChartPoint(1, 38),
              CarbonChartPoint(2, 12),
              CarbonChartPoint(3, 45),
              CarbonChartPoint(4, 30),
              CarbonChartPoint(5, 9),
            ],
          ),
        ],
      ),
      CarbonSparkline(
        values: [24, 38, 12, 45, 30, 9],
        semanticLabel: 'Pages this week',
      ),
    ],
  );
}

class _Bars extends StatelessWidget {
  const _Bars();

  @override
  Widget build(BuildContext context) => const KitSection(
    title: 'Bar chart',
    children: [
      CarbonBarChart(
        semanticLabel: 'Books a month',
        categories: ['Aug', 'Sep', 'Oct', 'Nov'],
        series: [
          CarbonChartSeries(
            label: 'Books',
            points: [
              CarbonChartPoint(0, 2),
              CarbonChartPoint(1, 3),
              CarbonChartPoint(2, 5),
              CarbonChartPoint(3, 1),
            ],
          ),
        ],
      ),
    ],
  );
}

class _Pie extends StatelessWidget {
  const _Pie();

  @override
  Widget build(BuildContext context) => const KitSection(
    title: 'Pie chart',
    children: [
      CarbonPieChart(
        semanticLabel: 'Books by genre',
        slices: [
          CarbonPieSlice(label: 'Novels', value: 12),
          CarbonPieSlice(label: 'Poetry', value: 4),
          CarbonPieSlice(label: 'Essays', value: 3),
        ],
      ),
    ],
  );
}

class _Gauges extends StatelessWidget {
  const _Gauges();

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 24,
    runSpacing: 16,
    children: [
      for (final used in const [40.0, 72.0, 92.0])
        CarbonGauge(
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
  Widget build(BuildContext context) => const CarbonHeatmap(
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
  Widget build(BuildContext context) => const CarbonScatter(
    semanticLabel: 'Age and weight',
    series: [
      CarbonChartSeries(
        label: 'Cats',
        points: [
          CarbonChartPoint(1.2, 3.6),
          CarbonChartPoint(2.6, 4.4),
          CarbonChartPoint(4.1, 4.9),
          CarbonChartPoint(6.5, 5.2),
          CarbonChartPoint(9, 4.6),
        ],
      ),
      CarbonChartSeries(
        label: 'Dogs',
        points: [
          CarbonChartPoint(0.8, 8.5),
          CarbonChartPoint(2, 21),
          CarbonChartPoint(3.5, 18.4),
          CarbonChartPoint(5.2, 27.3),
          CarbonChartPoint(7.8, 24.1),
          CarbonChartPoint(10.5, 19.6),
        ],
      ),
    ],
  );
}

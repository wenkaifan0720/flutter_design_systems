import 'package:brutal_ui/brutal_ui.dart';

import '../kit.dart';

/// Charts drawn flat: lines on square markers, areas under an ink line,
/// ink-edged bars, wedges divided by rules, a sparkline in a row, and the
/// gauge, the heatmap and the scatter in ruled blocks.
Widget kitChartsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Charts',
  sections: const [_Charts()],
);

const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

class _Charts extends StatelessWidget {
  const _Charts();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      KitSection(
        title: 'Line',
        note: 'Heavy lines, each value on a square; thin grid, ink axes.',
        children: [
          BrutalLineChart(
            semanticLabel: 'Tickets sold by night',
            labels: _days,
            series: [
              BrutalSeries('This week', [120, 180, 150, 210, 340, 390, 160]),
              BrutalSeries('Last week', [100, 140, 170, 160, 300, 350, 120]),
            ],
          ),
        ],
      ),
      SizedBox(height: BrutalSpacing.extraLarge),
      KitSection(
        title: 'Bar',
        children: [
          BrutalBarChart(
            semanticLabel: 'Sold by venue',
            labels: ['Shed', 'Dock 4', 'Cellar', 'Glass'],
            series: [
              BrutalSeries('Standing', [340, 275, 64, 150]),
              BrutalSeries('Seated', [120, 80, 40, 96]),
            ],
          ),
        ],
      ),
      SizedBox(height: BrutalSpacing.extraLarge),
      KitSection(
        title: 'Area',
        children: [
          BrutalAreaChart(
            semanticLabel: 'Visits by day',
            labels: _days,
            series: [
              BrutalSeries('Visits', [820, 940, 760, 1100, 1650, 1900, 1200]),
            ],
          ),
        ],
      ),
      SizedBox(height: BrutalSpacing.extraLarge),
      KitSection(
        title: 'Pie and donut',
        note: 'Flat wedges divided by rules; the legend gives each share.',
        children: [
          BrutalPieChart(
            semanticLabel: 'Tickets by type',
            slices: [
              BrutalSlice('Standing', 340),
              BrutalSlice('Seated', 120),
              BrutalSlice('Guest list', 40),
            ],
          ),
          BrutalPieChart(
            semanticLabel: 'Where buyers came from',
            donut: true,
            slices: [
              BrutalSlice('Search', 48),
              BrutalSlice('Friends', 30),
              BrutalSlice('Listings', 22),
            ],
          ),
        ],
      ),
      SizedBox(height: BrutalSpacing.extraLarge),
      KitSection(
        title: 'Sparkline',
        note: 'A trend in a row: no axes, the last value on a square.',
        children: [
          Row(
            children: [
              Expanded(child: Text('Sales this week')),
              BrutalSparkline(
                semanticLabel: 'Sales this week',
                values: [3, 5, 4, 8, 7, 11, 9],
              ),
            ],
          ),
        ],
      ),
      SizedBox(height: BrutalSpacing.extraLarge),
      KitSection(
        title: 'Gauge',
        note:
            'A reading on an arc: storage in use, fine to 60 GB, a warning to '
            '85 GB, full past it.',
        children: [_Gauges()],
      ),
      SizedBox(height: BrutalSpacing.extraLarge),
      KitSection(
        title: 'Heatmap',
        note:
            'Commits by weekday and hour; a pointer, a finger or the arrow keys '
            'read a cell. Friday at 5 PM has no data.',
        children: [_Heat()],
      ),
      SizedBox(height: BrutalSpacing.extraLarge),
      KitSection(
        title: 'Scatter',
        note:
            'Pets by age and weight, a mark to each series; the nearest point '
            'is picked.',
        children: [_Scatter()],
      ),
    ],
  );
}

Widget kitSpecimenLineChart() => const BrutalLineChart(
  semanticLabel: 'Tickets sold this week',
  labels: _days,
  series: [
    BrutalSeries('This week', [120, 180, 150, 210, 260, 340, 190]),
    BrutalSeries('Last week', [100, 140, 160, 170, 230, 300, 210]),
  ],
);

Widget kitSpecimenAreaChart() => const BrutalAreaChart(
  semanticLabel: 'Visits this week',
  labels: _days,
  series: [
    BrutalSeries('Visits', [820, 940, 760, 1010, 1240, 1500, 980]),
  ],
);

Widget kitSpecimenBarChart() => const BrutalBarChart(
  semanticLabel: 'Tickets sold by night',
  labels: _days,
  series: [
    BrutalSeries('Sold', [120, 180, 150, 210, 260, 340, 190]),
  ],
);

Widget kitSpecimenPieChart() => const Center(
  child: BrutalPieChart(
    semanticLabel: 'Tickets by kind',
    slices: [
      BrutalSlice('Standing', 340),
      BrutalSlice('Seated', 120),
      BrutalSlice('Boxes', 40),
    ],
  ),
);

Widget kitSpecimenSparkline() => const Row(
  children: [
    Expanded(child: Text('Sold this week')),
    BrutalSparkline(
      semanticLabel: 'Sold this week, rising',
      values: [3, 5, 4, 8, 7, 11, 12],
    ),
  ],
);

class _Gauges extends StatelessWidget {
  const _Gauges();

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 24,
    runSpacing: 16,
    children: [
      for (final used in const [40.0, 72.0, 92.0])
        BrutalGauge(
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
  Widget build(BuildContext context) => const BrutalHeatmap(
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
  Widget build(BuildContext context) => const BrutalScatter(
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

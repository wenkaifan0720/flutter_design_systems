// A service's figures drawn: lines over months, bars by quarter, an area
// of what is waiting, the parts of a whole, and a trend beside its words.
// Each tells its series apart by more than colour and folds out as a table.
import 'package:civic_ui/civic_ui.dart';

import '../kit.dart';

Widget kitChartsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Charts',
  intro:
      'A chart shows the shape of figures the page also gives in words and '
      'as a table. Its series differ in line and mark, not colour alone.',
  sections: const [
    KitSection(
      title: 'Line chart',
      children: [
        CivicLineChart(
          title: Text('Permits issued each month'),
          summary: Text('Visitor permits rose each month to June.'),
          labelHeader: 'Month',
          labels: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'],
          series: [
            CivicChartSeries('Resident', [120, 135, 128, 142, 138, 150]),
            CivicChartSeries('Visitor', [80, 92, 110, 104, 121, 133]),
          ],
        ),
      ],
    ),
    KitSection(
      title: 'Bar chart',
      children: [
        CivicBarChart(
          title: Text('Fines paid by quarter'),
          labelHeader: 'Quarter',
          missingLabel: 'No data yet',
          labels: ['Q1', 'Q2', 'Q3', 'Q4'],
          series: [
            CivicChartSeries('2025', [310, 280, 355, 290]),
            CivicChartSeries('2026', [295, 330, 340, null]),
          ],
        ),
      ],
    ),
    KitSection(
      title: 'Area chart',
      children: [
        CivicAreaChart(
          title: Text('Applications waiting to be checked'),
          labelHeader: 'Day',
          labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
          series: [
            CivicChartSeries('Waiting', [42, 38, 51, 47, 33]),
          ],
        ),
      ],
    ),
    KitSection(
      title: 'Pie chart',
      children: [
        CivicPieChart(
          title: Text('Permits by kind'),
          summary: Text('2,000 permits in force on 31 October 2026.'),
          labelHeader: 'Kind',
          valueHeader: 'Permits',
          shareHeader: 'Share',
          slices: [
            CivicPieSlice('Resident', 1240),
            CivicPieSlice('Visitor', 610),
            CivicPieSlice('Business', 150),
          ],
        ),
      ],
    ),
    KitSection(
      title: 'Sparkline',
      children: [
        Row(
          spacing: CivicSpacing.s16,
          children: [
            Expanded(child: Text('Visitor permits this week')),
            CivicSparkline(
              label: 'Visitor permits this week',
              values: [12, 18, 15, 22, 19, 26, 31],
            ),
          ],
        ),
      ],
    ),
    KitSection(
      title: 'Gauge',
      caption:
          'A reading on an arc: storage in use, fine to 60 GB, a warning to '
          '85 GB, full past it.',
      children: [_Gauges()],
    ),
    KitSection(
      title: 'Heatmap',
      caption:
          'Commits by weekday and hour; a pointer, a finger or the arrow keys '
          'read a cell. Friday at 5 PM has no data.',
      children: [_Heat()],
    ),
    KitSection(
      title: 'Scatter',
      caption:
          'Pets by age and weight, a mark to each series; the nearest point '
          'is picked.',
      children: [_Scatter()],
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
        CivicGauge(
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
  Widget build(BuildContext context) => const CivicHeatmap(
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
  Widget build(BuildContext context) => const CivicScatter(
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

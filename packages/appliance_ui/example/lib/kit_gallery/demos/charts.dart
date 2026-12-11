import 'package:appliance_ui/appliance_ui.dart';

import '../kit.dart';

/// Traces lit on a display's glass: lines, areas, bars, a donut, a
/// sparkline; the windows while loading and empty; and the gauge, the
/// heatmap and the scatter behind the glass.
Widget kitChartsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Charts',
  sections: const [_Charts()],
);

String _pounds(double v) => '£${v.round()}';

class _Charts extends StatelessWidget {
  const _Charts();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      KitSection(
        title: 'Lines and areas',
        note: 'Point or arrow along a trace for its readout.',
        children: [
          ApplianceLineChart(
            semanticLabel: 'Spending by month',
            labels: ['Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov'],
            valueText: _pounds,
            series: [
              ApplianceChartSeries('This year', [42, 58, 51, 66, 61, 74]),
              ApplianceChartSeries('Last year', [38, 44, 49, 47, 55, 60]),
            ],
          ),
          ApplianceAreaChart(
            semanticLabel: 'Orders by week',
            labels: ['W1', 'W2', 'W3', 'W4', 'W5', 'W6'],
            series: [
              ApplianceChartSeries('Orders', [12, 18, 15, 22, 19, 26]),
            ],
          ),
        ],
      ),
      SizedBox(height: ApplianceSpacing.extraLarge),
      KitSection(
        title: 'Bars and a donut',
        note: 'The readout\'s group stays bright; a slice\'s share lit inside.',
        children: [
          ApplianceBarChart(
            semanticLabel: 'Items by room',
            labels: ['Kitchen', 'Hall', 'Garden', 'Larder'],
            series: [
              ApplianceChartSeries('Bought', [14, 6, 9, 11]),
              ApplianceChartSeries('Returned', [2, 1, 3, 0]),
            ],
          ),
          ApplianceDonutChart(
            semanticLabel: 'Spending by room',
            valueText: _pounds,
            slices: [
              ('Kitchen', 120),
              ('Hall', 40),
              ('Garden', 64),
              ('Larder', 28),
            ],
          ),
        ],
      ),
      SizedBox(height: ApplianceSpacing.extraLarge),
      KitSection(
        title: 'Small, loading and empty',
        note:
            'A trend in a row; the ring while readings come; dashes when none.',
        children: [
          ApplianceListTile(
            title: Text('Orders this week'),
            trailing: ApplianceSparkline(
              values: [3, 5, 4, 7, 6, 9],
              semanticLabel: 'Orders this week, rising',
            ),
          ),
          ApplianceLineChart(
            semanticLabel: 'Spending',
            height: 140,
            loading: true,
            labels: [],
            series: [],
          ),
          ApplianceBarChart(
            semanticLabel: 'Returns',
            height: 140,
            labels: [],
            series: [],
            emptyLabel: 'No returns yet',
          ),
        ],
      ),
      SizedBox(height: ApplianceSpacing.extraLarge),
      KitSection(
        title: 'Gauge',
        note:
            'A reading on an arc: storage in use, fine to 60 GB, a warning to '
            '85 GB, full past it.',
        children: [_Gauges()],
      ),
      SizedBox(height: ApplianceSpacing.extraLarge),
      KitSection(
        title: 'Heatmap',
        note:
            'Commits by weekday and hour; a pointer, a finger or the arrow keys '
            'read a cell. Friday at 5 PM has no data.',
        children: [_Heat()],
      ),
      SizedBox(height: ApplianceSpacing.extraLarge),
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

class _Gauges extends StatelessWidget {
  const _Gauges();

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 24,
    runSpacing: 16,
    children: [
      for (final used in const [40.0, 72.0, 92.0])
        ApplianceGauge(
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
  Widget build(BuildContext context) => const ApplianceHeatmap(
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
  Widget build(BuildContext context) => const ApplianceScatter(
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

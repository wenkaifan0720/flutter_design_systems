import 'package:hologram_ui/hologram_ui.dart';

/// Row B's parts on the first-touch stage (`?part=<name>`): the first at page
/// y 185, a second at y 487, as the stage puts every part.
List<Widget> rowBStage(String part) {
  Widget at(double y, Widget child, {double height = 200}) => Positioned(
    left: 40,
    right: 40,
    top: y - height / 2,
    height: height,
    child: Center(child: child),
  );
  const h = HologramChartValueFormat(suffix: ' h');
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
  return switch (part) {
    'bar-chart' => [
      at(
        185,
        const HologramBarChart(
          semanticLabel: 'Hours by day',
          labels: days,
          valueFormat: h,
          series: [
            HologramChartSeries('Hours', [6.5, 7.25, 4, 8, 5.5]),
          ],
        ),
      ),
      at(
        487,
        const HologramBarChart(
          semanticLabel: 'Hours by project',
          horizontal: true,
          labels: ['Studio', 'Website', 'Admin'],
          valueFormat: h,
          series: [
            HologramChartSeries('Hours', [14, 9.5, 2]),
          ],
        ),
      ),
    ],
    'line-chart' => [
      at(
        185,
        const HologramLineChart(
          semanticLabel: 'Focus by week',
          labels: days,
          valueFormat: h,
          series: [
            HologramChartSeries('This year', [22, 26, 24, 31, 29]),
            HologramChartSeries('Last year', [18, 21, 25, 22, 24]),
          ],
        ),
      ),
      at(
        487,
        const HologramAreaChart(
          semanticLabel: 'Tracked by day',
          labels: days,
          valueFormat: h,
          series: [
            HologramChartSeries('Hours', [5, 7, 3, 8, 6]),
          ],
        ),
      ),
    ],
    'scatter-chart' => [
      at(
        185,
        const HologramScatterChart(
          semanticLabel: 'Focus by session length',
          series: [
            HologramScatterSeries('Mornings', [
              (0.5, 42),
              (1, 58),
              (2, 74),
              (3, 80),
            ]),
          ],
        ),
      ),
      at(
        487,
        const HologramSparkline(
          values: [3, 5, 4, 8, 7, 9, 8],
          width: 160,
          height: 40,
          area: true,
          semanticLabel: 'Rising this week',
        ),
        height: 60,
      ),
    ],
    'donut-chart' => [
      at(
        185,
        const HologramDonutChart(
          semanticLabel: 'Week by project',
          centerLabel: 'hours',
          legend: false,
          slices: [
            HologramChartSlice('Studio', 14),
            HologramChartSlice('Website', 9.5),
            HologramChartSlice('Admin', 2),
          ],
        ),
      ),
      at(
        487,
        const HologramGauge(
          value: 52,
          max: 60,
          high: 45,
          label: 'Hours',
          semanticLabel: 'Hours this week',
          valueFormat: h,
        ),
      ),
    ],
    'heatmap' => [
      for (final (y, rows) in [(185.0, 5), (487.0, 3)])
        at(
          y,
          HologramHeatmap(
            semanticLabel: 'Focus by hour',
            rowLabels: days.sublist(0, rows),
            columnLabels: const ['8', '9', '10', '11', '12', '13'],
            values: [
              for (var r = 0; r < rows; r++)
                [for (var c = 0; c < 6; c++) ((r * 7 + c * 5) % 9).toDouble()],
            ],
          ),
        ),
    ],
    'stat' => [
      for (final (y, history) in [
        (185.0, const <double>[24, 27, 26, 29, 28, 31]),
        (487.0, null),
      ])
        at(
          y,
          HologramStat(
            label: 'Focus time',
            value: '31 h 20 m',
            change: '8%',
            trend: HologramStatTrend.up,
            history: history,
            onPressed: () {},
          ),
          height: 160,
        ),
    ],
    _ => const [],
  };
}

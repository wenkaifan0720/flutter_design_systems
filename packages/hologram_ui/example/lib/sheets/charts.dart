import 'dart:math' as math;

import 'package:hologram_ui/hologram_ui.dart';

/// Row B's charts, each in its states: `?s=charts` (with `day`, `preset`,
/// `dir=rtl`, `ts=2` as the gallery takes them).
class ChartsSheet extends StatelessWidget {
  /// The sheet.
  const ChartsSheet({super.key});

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final t = theme.textTheme;
    final wide = MediaQuery.sizeOf(context).width >= 760;
    Widget tile(String name, Widget child, {double width = 340}) => SizedBox(
      width: wide
          ? math.min(
              MediaQuery.textScalerOf(context).scale(width),
              MediaQuery.sizeOf(context).width - 48,
            )
          : MediaQuery.sizeOf(context).width - 48,
      child: HologramCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: t.heading),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
    const h = HologramChartValueFormat(suffix: ' h');
    return ListView(
      padding:
          const EdgeInsets.fromLTRB(24, 24, 24, 64) +
          MediaQuery.paddingOf(context),
      children: [
        Text('Charts', style: t.headline),
        const SizedBox(height: 20),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            tile(
              'Hours by day',
              const HologramBarChart(
                semanticLabel: 'Hours by day',
                labels: _days,
                valueFormat: h,
                series: [
                  HologramChartSeries('Hours', [6.5, 7.25, 4, 8, 5.5, 0, null]),
                ],
              ),
            ),
            tile(
              'Billable and not',
              const HologramBarChart(
                semanticLabel: 'Billable hours by day',
                labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
                valueFormat: h,
                series: [
                  HologramChartSeries('Billable', [5, 6, 2.5, 7, 4]),
                  HologramChartSeries('Internal', [1.5, 1.25, 1.5, 1, 1.5]),
                ],
              ),
            ),
            tile(
              'Focus by week',
              const HologramLineChart(
                semanticLabel: 'Focus hours by week',
                labels: ['W1', 'W2', 'W3', 'W4', 'W5', 'W6', 'W7', 'W8'],
                valueFormat: h,
                series: [
                  HologramChartSeries('This year', [
                    22,
                    26,
                    24,
                    31,
                    29,
                    34,
                    31,
                    36,
                  ]),
                  HologramChartSeries('Last year', [
                    18,
                    21,
                    25,
                    22,
                    24,
                    23,
                    null,
                    27,
                  ]),
                ],
              ),
            ),
            tile(
              'Tracked this month',
              HologramAreaChart(
                semanticLabel: 'Hours tracked by day this month',
                labels: [for (var i = 1; i <= 30; i++) '$i'],
                valueFormat: h,
                series: [
                  HologramChartSeries('Hours', [
                    for (var i = 0; i < 30; i++)
                      i % 7 > 4
                          ? 0.5 + (i % 3) * 0.4
                          : 5 + 2.5 * math.sin(i / 3) + (i % 4) * 0.5,
                  ]),
                ],
              ),
            ),
            tile(
              'Hours by projects',
              const HologramBarChart(
                semanticLabel: 'Hours by project',
                horizontal: true,
                labels: ['Studio', 'Website', 'Mobile app', 'Admin'],
                valueFormat: h,
                series: [
                  HologramChartSeries('Hours', [14, 9.5, 6, 2]),
                ],
              ),
            ),
            tile(
              'Session length and focus',
              const HologramScatterChart(
                semanticLabel: 'Focus score by session length',
                series: [
                  HologramScatterSeries('Mornings', [
                    (0.5, 42),
                    (1, 58),
                    (1.5, 66),
                    (2, 74),
                    (2.5, 71),
                    (3, 80),
                  ]),
                  HologramScatterSeries('Afternoons', [
                    (0.5, 35),
                    (1, 44),
                    (1.25, 52),
                    (2, 55),
                    (2.75, 61),
                    (3.5, 57),
                  ]),
                ],
              ),
            ),
            tile(
              'Week by project',
              const HologramDonutChart(
                semanticLabel: 'Hours this week by project',
                centerLabel: 'hours',
                slices: [
                  HologramChartSlice('Studio', 14),
                  HologramChartSlice('Website', 9.5),
                  HologramChartSlice('Mobile app', 6),
                  HologramChartSlice('Admin', 2),
                ],
              ),
              width: 300,
            ),
            tile(
              'Goals',
              const Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  HologramGauge(
                    value: 0.78,
                    label: 'Week goal',
                    semanticLabel: 'Week goal',
                    valueFormat: HologramChartValueFormat(
                      suffix: '%',
                      fractionDigits: 0,
                    ),
                  ),
                  HologramGauge(
                    value: 52,
                    max: 60,
                    high: 45,
                    optimum: 30,
                    label: 'Hours',
                    semanticLabel: 'Hours this week',
                    valueFormat: h,
                  ),
                ],
              ),
            ),
            tile(
              'Focus hours',
              HologramHeatmap(
                semanticLabel: 'Focus hours by weekday and hour',
                rowLabels: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
                columnLabels: const [
                  '8',
                  '9',
                  '10',
                  '11',
                  '12',
                  '13',
                  '14',
                  '15',
                  '16',
                  '17',
                ],
                valueFormat: const HologramChartValueFormat(suffix: ' min'),
                values: [
                  for (var r = 0; r < 5; r++)
                    [
                      for (var col = 0; col < 10; col++)
                        r == 4 && col > 7
                            ? null
                            : ((math.sin(r * 1.7 + col * 0.9) + 1) * 30)
                                  .roundToDouble(),
                    ],
                ],
              ),
              width: 380,
            ),
            tile(
              'Stat tiles',
              const Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  HologramStat(
                    label: 'Focus time',
                    value: '31 h 20 m',
                    change: '8%',
                    trend: HologramStatTrend.up,
                    comparison: 'vs last week',
                    history: [24, 27, 26, 29, 28, 31],
                  ),
                  SizedBox(height: 12),
                  HologramStat(
                    label: 'Overtime',
                    value: '3 h 5 m',
                    change: '40 m',
                    trend: HologramStatTrend.up,
                    increaseIsPositive: false,
                    comparison: 'vs last week',
                  ),
                ],
              ),
            ),
            tile(
              'Sparklines',
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HologramSparkline(
                    values: [3, 5, 4, 8, 7, 9, 8],
                    semanticLabel: 'Rising this week',
                  ),
                  SizedBox(height: 12),
                  HologramSparkline(
                    values: [9, 7, 8, 5, 6, 4, 3],
                    area: true,
                    semanticLabel: 'Falling this week',
                  ),
                ],
              ),
              width: 220,
            ),
            tile(
              'Nothing yet',
              const HologramLineChart(
                semanticLabel: 'Hours by day',
                labels: _days,
                height: 140,
                emptyLabel: 'No hours tracked',
                series: [
                  HologramChartSeries('Hours', [
                    null,
                    null,
                    null,
                    null,
                    null,
                    null,
                    null,
                  ]),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

import 'package:polariscope_ui/polariscope_ui.dart';

import 'common.dart';

const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

PolariscopeChartSeries _series(String label, List<double?> ys) =>
    PolariscopeChartSeries(
      label: label,
      points: [
        for (final (i, y) in ys.indexed) PolariscopeChartPoint(i.toDouble(), y),
      ],
    );

final _focus = _series('Focus', [3, 4.5, 2, 5, 3.5, 0, 1.5]);
final _meetings = _series('Meetings', [1, 2, 2.5, 1, 0.5, 0, 0]);

/// Every chart, on cards (`#/charts`).
class ChartsSheet extends StatelessWidget {
  const ChartsSheet({super.key});

  @override
  Widget build(BuildContext context) => SheetPage(
    groups: [
      SheetGroup(
        title: 'Bar',
        width: 420,
        children: [
          PolariscopeCard(
            child: PolariscopeBarChart(
              semanticLabel: 'Hours by day',
              categories: _days,
              series: [_focus, _meetings],
            ),
          ),
        ],
      ),
      SheetGroup(
        title: 'Line and area',
        width: 420,
        children: [
          PolariscopeCard(
            child: PolariscopeLineChart(
              semanticLabel: 'Hours by day',
              categories: _days,
              series: [_focus, _meetings],
            ),
          ),
          PolariscopeCard(
            child: PolariscopeAreaChart(
              semanticLabel: 'Focus by day',
              categories: _days,
              series: [_focus],
              height: 180,
            ),
          ),
        ],
      ),
      SheetGroup(
        title: 'Scatter and sparkline',
        width: 420,
        children: [
          PolariscopeCard(
            child: PolariscopeScatterChart(
              semanticLabel: 'Session length by start hour',
              series: [
                PolariscopeChartSeries(
                  label: 'Sessions',
                  points: [
                    for (final (x, y) in [
                      (8.5, 50.0),
                      (9.0, 25.0),
                      (10.5, 90.0),
                      (11.0, 40.0),
                      (13.5, 30.0),
                      (14.0, 75.0),
                      (15.5, 45.0),
                      (16.0, 20.0),
                    ])
                      PolariscopeChartPoint(x, y),
                  ],
                ),
              ],
            ),
          ),
          PolariscopeCard(
            child: Row(
              children: [
                const Expanded(child: Text('Focus this month')),
                const PolariscopeSparkline(
                  values: [3, 4, 2, 5, 4, 6, 5, 7],
                  semanticLabel: 'Focus, rising',
                ),
              ],
            ),
          ),
        ],
      ),
      SheetGroup(
        title: 'Donut and gauge',
        width: 420,
        children: [
          PolariscopeCard(
            // A row with room; at large text the gauge goes under the donut.
            child: Wrap(
              alignment: WrapAlignment.spaceAround,
              spacing: 16,
              runSpacing: 16,
              children: [
                const PolariscopeDonutChart(
                  semanticLabel: 'Time by kind',
                  size: 170,
                  slices: [
                    PolariscopePieSlice(label: 'Focus', value: 14),
                    PolariscopePieSlice(label: 'Meetings', value: 7),
                    PolariscopePieSlice(label: 'Admin', value: 3),
                  ],
                  center: Text('24 h'),
                ),
                const PolariscopeGauge(
                  value: 0.72,
                  high: 0.85,
                  size: 160,
                  semanticLabel: 'Weekly goal',
                  label: Text('of goal'),
                ),
              ],
            ),
          ),
        ],
      ),
      SheetGroup(
        title: 'Heatmap',
        width: 420,
        children: [
          PolariscopeCard(
            child: PolariscopeHeatmap(
              semanticLabel: 'Focus by hour',
              rowLabels: _days.take(5).toList(),
              columnLabels: [for (var h = 8; h < 18; h++) '$h'],
              values: [
                for (var d = 0; d < 5; d++)
                  [
                    for (var h = 0; h < 10; h++)
                      h == 4 ? null : ((d * 3 + h * 7) % 9).toDouble(),
                  ],
              ],
            ),
          ),
        ],
      ),
    ],
  );
}

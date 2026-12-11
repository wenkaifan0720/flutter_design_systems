import 'package:pixel_art_ui/pixel_art_ui.dart';

import 'sheet_kit.dart';

const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _hours = PixelChartSeries('Focus', [4, 6.5, 3, 0, 7.5, 2, null]);
const _meetings = PixelChartSeries('Meetings', [2, 1, 3.5, 5, 1.5, 0, null]);

/// The charts family: line, area, bar, scatter, sparkline, donut, gauge,
/// heatmap, the stat tile and the chat bubble.
class ChartsSheet extends StatelessWidget {
  /// The sheet.
  const ChartsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final sent = DateTime(2026, 3, 4, 9, 41);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SheetSection(
          'Line and area',
          children: [
            Spec(
              'Line',
              width: 150,
              PixelLineChart(
                semanticLabel: 'Focus hours by day',
                labels: _days,
                series: [_hours],
                valueFormat: PixelChartValueFormat(suffix: ' h'),
              ),
            ),
            Spec(
              'Two series, a gap on Sunday',
              width: 150,
              PixelLineChart(
                semanticLabel: 'Hours by day',
                labels: _days,
                series: [_hours, _meetings],
              ),
            ),
            Spec(
              'Area',
              width: 150,
              PixelAreaChart(
                semanticLabel: 'Visits by day',
                labels: _days,
                series: [
                  PixelChartSeries('Visits', [
                    120,
                    180,
                    150,
                    240,
                    310,
                    280,
                    190,
                  ]),
                ],
              ),
            ),
          ],
        ),
        SheetSection(
          'Bar',
          children: [
            const Spec(
              'One series: a zero is a stub, a gap is nothing',
              width: 150,
              PixelBarChart(
                semanticLabel: 'Focus hours by day',
                labels: _days,
                series: [_hours],
              ),
            ),
            const Spec(
              'Two series',
              width: 150,
              PixelBarChart(
                semanticLabel: 'Hours by day',
                labels: _days,
                series: [_hours, _meetings],
              ),
            ),
            const Spec(
              'Rows',
              width: 150,
              PixelBarChart(
                horizontal: true,
                semanticLabel: 'Tasks by list',
                labels: ['Studio', 'Errands', 'Print run', 'Field guide'],
                series: [
                  PixelChartSeries('Tasks', [12, 5, 8, 0]),
                ],
              ),
            ),
            Spec(
              'Tap only, for a list that scrolls',
              width: 150,
              PixelBarChart(
                semanticLabel: 'Pages by day',
                labels: _days,
                interaction: PixelChartInteraction.tapOnly,
                series: const [
                  PixelChartSeries('Pages', [12, 30, 18, 24, 9, 0, 15]),
                ],
              ),
            ),
            const Spec(
              'Nothing to show',
              width: 110,
              PixelBarChart(
                semanticLabel: 'Hours by day',
                labels: _days,
                height: 50,
                series: [
                  PixelChartSeries('Hours', [null, null, null]),
                ],
              ),
            ),
          ],
        ),
        const SheetSection(
          'Scatter, sparkline, donut, gauge',
          children: [
            Spec(
              'Scatter',
              width: 150,
              PixelScatterChart(
                semanticLabel: 'Height by age',
                series: [
                  PixelScatterSeries('Oak', [
                    (2, 1.5),
                    (4, 3.1),
                    (5, 4.2),
                    (7, 5.5),
                    (9, 6.8),
                  ]),
                  PixelScatterSeries('Pine', [
                    (1, 1.2),
                    (3, 3.8),
                    (6, 7.4),
                    (8, 9.1),
                  ]),
                ],
              ),
            ),
            Spec(
              'Sparkline',
              PixelSparkline(
                values: [3, 5, 4, 8, 7, 9, 12],
                semanticLabel: 'Up over a week',
              ),
            ),
            Spec(
              'Donut',
              PixelDonutChart(
                semanticLabel: 'Notes by folder',
                centerLabel: 'Notes',
                slices: [
                  PixelChartSlice('Work', 14),
                  PixelChartSlice('Home', 9),
                  PixelChartSlice('Ideas', 21),
                  PixelChartSlice('Trips', 6),
                ],
              ),
            ),
            Spec(
              'Gauge',
              PixelGauge(
                value: 72,
                max: 100,
                label: 'CPU',
                semanticLabel: 'Processor load',
              ),
            ),
            Spec(
              'Gauge, in danger',
              PixelGauge(
                value: 91,
                max: 100,
                low: 50,
                high: 80,
                optimum: 20,
                label: 'Disk',
                semanticLabel: 'Disk used',
              ),
            ),
          ],
        ),
        const SheetSection(
          'Heatmap',
          children: [
            Spec(
              'Commits by day and hour',
              PixelHeatmap(
                semanticLabel: 'Commits',
                rowLabels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
                columnLabels: ['9', '10', '11', '12', '13', '14', '15', '16'],
                values: [
                  [0, 1, 4, 2, 0, 3, 6, 1],
                  [2, 6, 8, 1, 0, 2, 4, 0],
                  [1, 3, null, null, 1, 5, 7, 2],
                  [0, 0, 2, 4, 1, 8, 3, 1],
                  [3, 5, 6, 2, 0, 1, 0, 0],
                ],
              ),
            ),
          ],
        ),
        const SheetSection(
          'Stat tile',
          children: [
            Spec(
              'Up is good',
              PixelStat(
                label: 'Revenue',
                value: r'$12,400',
                change: '8%',
                trend: PixelStatTrend.up,
                comparison: 'vs last week',
                history: [3, 5, 4, 8, 7, 9, 12],
              ),
            ),
            Spec(
              'Up is bad',
              PixelStat(
                label: 'Errors',
                value: '37',
                change: '12',
                trend: PixelStatTrend.up,
                increaseIsPositive: false,
                comparison: 'since Monday',
              ),
            ),
            Spec(
              'A row: the long figure steps down to fit',
              width: 200,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: PixelStat(label: 'Open', value: '12'),
                  ),
                  PixelGapX(4),
                  Expanded(
                    child: PixelStat(
                      label: 'Words',
                      value: '1,204,880',
                      footnote: 'All notes',
                    ),
                  ),
                  PixelGapX(4),
                  Expanded(
                    child: PixelStat(
                      label: 'Streak',
                      value: '9 d',
                      change: '0',
                      trend: PixelStatTrend.flat,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        SheetSection(
          'Chat bubble',
          children: [
            Spec(
              'A thread',
              width: 170,
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const PixelChatBubble(
                    side: PixelChatSide.incoming,
                    sender: 'Maya',
                    position: PixelChatRunPosition.first,
                    text: 'Are the maps printed?',
                  ),
                  const PixelGapY(1),
                  PixelChatBubble(
                    side: PixelChatSide.incoming,
                    position: PixelChatRunPosition.last,
                    text:
                        'The courier comes at four, so before then if we can.',
                    time: sent,
                    alwaysUse24HourFormat: true,
                  ),
                  const PixelGapY(3),
                  PixelChatBubble(
                    side: PixelChatSide.outgoing,
                    text: 'On the press now.',
                    time: sent,
                    status: PixelChatStatus.read,
                    alwaysUse24HourFormat: true,
                  ),
                  const PixelGapY(3),
                  PixelChatBubble(
                    side: PixelChatSide.outgoing,
                    text: 'Sending the proof',
                    status: PixelChatStatus.failed,
                    onRetry: () {},
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

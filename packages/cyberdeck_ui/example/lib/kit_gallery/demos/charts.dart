// Charts and feedback: line, bar, area, donut, sparkline, banners, spinners,
// skeletons, empty states, and status views.
import 'package:ui_core/ui_core.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

import '../kit.dart';

/// The charts and feedback demo page.
Widget kitChartsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Charts and feedback',
  sections: [
    const KitSection(
      title: 'Charts',
      children: [
        CyberdeckFieldLabel(Text('Books read per quarter (2026)')),
        CyberdeckLineChart(
          semanticLabel: 'Books read per quarter',
          height: 128,
          categories: ['Q1', 'Q2', 'Q3', 'Q4'],
          series: [
            RawChartSeries(
              label: '2026',
              points: [
                RawChartPoint(0, 2),
                RawChartPoint(1, 5),
                RawChartPoint(2, 4),
                RawChartPoint(3, 7),
              ],
            ),
          ],
        ),
        CyberdeckFieldLabel(Text('Pages per quarter')),
        CyberdeckBarChart(
          semanticLabel: 'Pages per quarter',
          height: 128,
          categories: ['Q1', 'Q2', 'Q3', 'Q4'],
          series: [
            RawChartSeries(
              label: 'Pages',
              points: [
                RawChartPoint(0, 420),
                RawChartPoint(1, 610),
                RawChartPoint(2, 530),
                RawChartPoint(3, 780),
              ],
            ),
          ],
        ),
        CyberdeckFieldLabel(Text('Reading hours per quarter')),
        CyberdeckAreaChart(
          semanticLabel: 'Reading hours',
          height: 128,
          categories: ['Q1', 'Q2', 'Q3', 'Q4'],
          series: [
            RawChartSeries(
              label: 'Hours',
              points: [
                RawChartPoint(0, 4),
                RawChartPoint(1, 8),
                RawChartPoint(2, 6),
                RawChartPoint(3, 11),
              ],
            ),
          ],
        ),
        CyberdeckCard(
          child: KitRow(
            children: [
              CyberdeckDonutChart(
                semanticLabel: 'Shelf breakdown',
                size: 132,
                slices: [
                  RawPieSlice(label: 'Finished', value: 12),
                  RawPieSlice(label: 'Reading', value: 5),
                  RawPieSlice(label: 'Queued', value: 7),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CyberdeckFieldLabel(Text('Weekly pace')),
                  CyberdeckSparkline(
                    semanticLabel: 'Weekly activity',
                    values: [2, 5, 3, 7, 6, 9],
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
    KitSection(title: 'Figures', children: [kitSpecimenStats()]),
    KitSection(title: 'A conversation', children: [kitSpecimenMessages()]),
    const KitSection(
      title: 'Feedback',
      children: [
        CyberdeckBanner(
          title: Text('Sync paused'),
          message: Text('Offline mode active. Showing local records.'),
          tone: CyberdeckTagTone.warning,
        ),
        KitRow(
          children: [
            CyberdeckSpinner(),
            CyberdeckSkeleton(width: 180, height: 18),
          ],
        ),
        CyberdeckMeter(
          label: Text('Reading goal'),
          value: 0.71,
          valueText: '17/24',
        ),
        CyberdeckStatusView(
          kind: CyberdeckStatusKind.success,
          title: Text('Shelf synced'),
          message: Text('All six books are current.'),
        ),
        CyberdeckEmptyState(
          title: Text('No books match'),
          message: Text('Clear your filter to see all books.'),
        ),
      ],
    ),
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

/// Two stats on one baseline, one with its history.
Widget kitSpecimenStats() => const Row(
  crossAxisAlignment: CrossAxisAlignment.baseline,
  textBaseline: TextBaseline.alphabetic,
  children: [
    Expanded(
      child: CyberdeckStat(
        label: 'Books finished',
        value: '24',
        change: '20%',
        trend: RawStatTrend.up,
        comparison: 'vs last year',
        history: [12, 15, 14, 18, 20, 24],
        historySummary: 'Rising over six years',
      ),
    ),
    SizedBox(width: CyberdeckSpacing.medium),
    Expanded(
      child: CyberdeckStat(
        label: 'Overdue',
        value: '2',
        change: '1',
        trend: RawStatTrend.down,
        increaseIsPositive: false,
        comparison: 'vs last week',
      ),
    ),
  ],
);

/// A short thread, each message under its context menu; the last could not
/// be sent.
Widget kitSpecimenMessages() {
  final thread = [
    (
      side: RawChatSide.incoming,
      text: 'Is the reading room open late?',
      status: null as RawChatStatus?,
    ),
    (
      side: RawChatSide.outgoing,
      text: 'Until ten tonight.',
      status: RawChatStatus.read as RawChatStatus?,
    ),
    (
      side: RawChatSide.outgoing,
      text: 'I saved you a desk.',
      status: RawChatStatus.failed as RawChatStatus?,
    ),
  ];
  final positions = RawChatMessage.runPositionsOf(
    thread,
    senderOf: (m) => m.side == RawChatSide.incoming ? 'Ana' : null,
    timeOf: (m) => DateTime(2026, 12, 10, 18),
  );
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, m) in thread.indexed)
        // The menu's long press and "Show menu" sit on the message's own node.
        MergeSemantics(
          child: CyberdeckContextMenu(
            entries: [
              RawMenuEntry(label: 'Copy', onPressed: () {}),
              RawMenuEntry(label: 'Reply', onPressed: () {}),
              RawMenuEntry.divider(),
              RawMenuEntry(
                label: 'Delete',
                onPressed: () {},
                isDestructiveAction: true,
              ),
            ],
            child: CyberdeckMessageBubble(
              side: m.side,
              text: m.text,
              position: positions[i],
              sender: m.side == RawChatSide.incoming ? 'Ana' : null,
              time: DateTime(2026, 12, 10, 18, i),
              status: m.status,
              onRetry: m.status == RawChatStatus.failed ? () {} : null,
            ),
          ),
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
        CyberdeckGauge(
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
  Widget build(BuildContext context) => const CyberdeckHeatmap(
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
  Widget build(BuildContext context) => const CyberdeckScatter(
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

/// Gloss's charts: lines and areas drawn as gel tubes over a well, bars cast
/// in gel, a donut, the sparkline, a gauge, a heatmap and a scatter.
library;

import 'package:gloss_ui/gloss_ui.dart';

import '../kit.dart';

const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// The charts page.
Widget kitChartsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Charts',
  sections: [
    ...const [
      KitSection(
        title: 'Lines and areas',
        children: [
          _Narrow(
            GlossLineChart(
              semanticLabel: 'Meals cooked and planned this week',
              labels: _days,
              series: [
                GlossSeries('Cooked', [2, 3, 1, 3, 2, 4, 3]),
                GlossSeries('Planned', [3, 3, 2, 3, 3, 3, 2]),
              ],
            ),
          ),
          _Narrow(
            GlossAreaChart(
              semanticLabel: 'Recipes saved each day',
              labels: _days,
              series: [
                GlossSeries('Saved', [4, 7, 5, 9, 6, 11, 8]),
              ],
            ),
          ),
        ],
      ),
      KitSection(
        title: 'Bars',
        children: [
          _Narrow(
            GlossBarChart(
              semanticLabel: 'Minutes at the stove each day',
              labels: _days,
              series: [
                GlossSeries('Minutes', [35, 50, 20, 45, 30, 90, 60]),
              ],
            ),
          ),
        ],
      ),
      KitSection(
        title: 'A donut',
        children: [
          GlossPieChart(
            semanticLabel: 'This month by course',
            centerLabel: 'dinners',
            slices: [
              GlossSlice('Mains', 12),
              GlossSlice('Sides', 6),
              GlossSlice('Soups', 4),
              GlossSlice('Puddings', 2),
            ],
          ),
        ],
      ),
      KitSection(
        title: 'A sparkline in a line of words',
        children: [_SparkLine()],
      ),
    ],
    KitSection(title: 'Figures', children: [kitSpecimenStats()]),
    KitSection(title: 'A conversation', children: [kitSpecimenMessages()]),
    KitSection(title: 'Gauge', children: [_Gauges()]),
    KitSection(title: 'Heatmap', children: [_Heat()]),
    KitSection(title: 'Scatter', children: [_Scatter()]),
  ],
);

class _Narrow extends StatelessWidget {
  const _Narrow(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: child,
  );
}

/// A sparkline where one sits: inline, beside the figure it tracks.
class _SparkLine extends StatelessWidget {
  const _SparkLine();

  @override
  Widget build(BuildContext context) {
    final t = context.glossTheme.textTheme;
    return Wrap(
      spacing: GlossSpacing.medium,
      runSpacing: GlossSpacing.small,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('Meals this week', style: t.body),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const GlossSparkline(
              semanticLabel: 'Meals this week, day by day',
              values: [2, 3, 1, 3, 2, 4, 3],
            ),
            const SizedBox(width: GlossSpacing.medium),
            Text('18', style: t.label),
          ],
        ),
      ],
    );
  }
}

/// Two stats on one baseline, one with its history.
Widget kitSpecimenStats() => const Row(
  crossAxisAlignment: CrossAxisAlignment.baseline,
  textBaseline: TextBaseline.alphabetic,
  children: [
    Expanded(
      child: GlossStat(
        label: 'Meals cooked',
        value: '24',
        change: '20%',
        trend: RawStatTrend.up,
        comparison: 'vs last week',
        history: [14, 17, 16, 21, 20, 24],
        historySummary: 'Rising over six weeks',
      ),
    ),
    SizedBox(width: GlossSpacing.medium),
    Expanded(
      child: GlossStat(
        label: 'Takeaways',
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
      text: 'Is the risotto ready?',
      status: null as RawChatStatus?,
    ),
    (
      side: RawChatSide.outgoing,
      text: 'Five more minutes.',
      status: RawChatStatus.read as RawChatStatus?,
    ),
    (
      side: RawChatSide.outgoing,
      text: 'Set the table, please.',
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
          child: GlossContextMenu(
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
            child: GlossMessageBubble(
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
        GlossGauge(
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
  Widget build(BuildContext context) => const GlossHeatmap(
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
  Widget build(BuildContext context) => const GlossScatter(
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

import 'package:hologram_ui/hologram_ui.dart';

class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _tiles = [
    HologramStat(
      label: 'Revenue',
      value: r'$12,400',
      change: '12%',
      trend: HologramStatTrend.up,
      comparison: 'vs last month',
      history: [8.2, 9.1, 8.7, 10.4, 11.0, 12.4],
      historySummary: 'Rising over six months',
    ),
    HologramStat(
      label: 'Refunds',
      value: '6',
      change: '25%',
      trend: HologramStatTrend.down,
      increaseIsPositive: false,
      comparison: 'vs last month',
    ),
    HologramStat(
      label: 'Focus time this week',
      value: '15h 45m',
      comparison: 'Goal 20h',
    ),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 720),
    child: LayoutBuilder(
      // A row of tiles where they fit, else one under another.
      builder: (context, box) => box.maxWidth < 520
          ? SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, tile) in _tiles.indexed) ...[
                    if (i > 0) const SizedBox(height: 12),
                    tile,
                  ],
                ],
              ),
            )
          // One row's tiles as tall as its tallest.
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, tile) in _tiles.indexed) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(child: tile),
                  ],
                ],
              ),
            ),
    ),
  );
}

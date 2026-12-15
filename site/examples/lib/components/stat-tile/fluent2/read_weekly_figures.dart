import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _tiles = [
    Fluent2Stat(
      label: Text('Revenue'),
      value: Text(r'$12,400'),
      delta: Fluent2StatDelta('+12%'),
      caption: Text('vs last month'),
      trend: [8.2, 9.1, 8.7, 10.4, 11.0, 12.4],
    ),
    Fluent2Stat(
      label: Text('Refunds'),
      value: Text('6'),
      // Fewer refunds are good news.
      delta: Fluent2StatDelta('-25%', up: false, good: true),
      caption: Text('vs last month'),
    ),
    Fluent2Stat(
      label: Text('Focus time this week'),
      value: Text('15.75'),
      unit: Text('h'),
      caption: Text('Goal 20 h'),
    ),
  ];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: LayoutBuilder(
        // A row of tiles on one baseline where they fit, else one under another.
        builder: (context, box) => box.maxWidth < 520
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, tile) in _tiles.indexed) ...[
                    if (i > 0) const SizedBox(height: 12),
                    tile,
                  ],
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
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

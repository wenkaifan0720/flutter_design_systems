import 'package:sketch_ui/sketch_ui.dart';

// Three tiles on one baseline: a row lines the figures up even where a name
// wraps.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      spacing: 16,
      children: [
        Expanded(
          child: SketchStat(
            label: Text('Revenue'),
            value: Text(r'$12,400'),
            change: '12%',
            trend: RawStatTrend.up,
            note: Text('vs last month'),
          ),
        ),
        Expanded(
          child: SketchStat(
            label: Text('Refunds'),
            value: Text(r'$310'),
            change: '25%',
            trend: RawStatTrend.down,
            increaseIsPositive: false,
            note: Text('vs last month'),
          ),
        ),
        Expanded(
          child: SketchStat(
            label: Text('Focus time'),
            value: Text('15h 45m'),
            note: Text('this week'),
          ),
        ),
      ],
    ),
  );
}

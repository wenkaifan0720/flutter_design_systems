import 'package:material_expressive_ui/material_expressive_ui.dart';

// Three tiles on one baseline: a row lines the figures up even where a name
// wraps.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      spacing: 16,
      children: [
        Expanded(
          child: ExpressiveStat(
            label: Text('Revenue'),
            value: 12400,
            format: (_) => r'$12,400',
            change: '12%',
            trend: ExpressiveTrend.up,
            supporting: Text('vs last month'),
          ),
        ),
        Expanded(
          child: ExpressiveStat(
            label: Text('Refunds'),
            value: 310,
            format: (_) => r'$310',
            change: '25%',
            trend: ExpressiveTrend.down,
            increaseIsPositive: false,
            supporting: Text('vs last month'),
          ),
        ),
        Expanded(
          child: ExpressiveStat(
            label: Text('Focus time'),
            value: 15.5,
            fractionDigits: 1,
            unit: ' h',
            supporting: Text('this week'),
          ),
        ),
      ],
    ),
  );
}

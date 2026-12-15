import 'package:polariscope_ui/polariscope_ui.dart';

// Three tiles in a row: a figure steps down a whole size where its tile is
// too narrow for it.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        Expanded(
          child: PolariscopeStat(
            label: 'Revenue',
            value: r'$12,400',
            change: '12%',
            trend: PolariscopeStatTrend.up,
            comparison: 'vs last month',
          ),
        ),
        Expanded(
          child: PolariscopeStat(
            label: 'Refunds',
            value: r'$310',
            change: '25%',
            trend: PolariscopeStatTrend.down,
            increaseIsPositive: false,
            comparison: 'vs last month',
          ),
        ),
        Expanded(
          child: PolariscopeStat(
            label: 'Focus time',
            value: '15h 45m',
            comparison: 'this week',
          ),
        ),
      ],
    ),
  );
}

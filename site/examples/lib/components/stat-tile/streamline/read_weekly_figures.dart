import 'package:streamline_ui/streamline_ui.dart';

// Three tiles in a row: a figure too wide for its tile's window is set
// smaller to fit.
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
          child: StreamlineStat(
            label: 'Revenue',
            value: r'$12,400',
            change: '12%',
            trend: StreamlineStatTrend.up,
            comparison: 'vs last month',
          ),
        ),
        Expanded(
          child: StreamlineStat(
            label: 'Refunds',
            value: r'$310',
            change: '25%',
            trend: StreamlineStatTrend.down,
            increaseIsPositive: false,
            comparison: 'vs last month',
          ),
        ),
        Expanded(
          child: StreamlineStat(
            label: 'Focus time',
            value: '15h 45m',
            comparison: 'this week',
          ),
        ),
      ],
    ),
  );
}

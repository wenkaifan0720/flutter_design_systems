import 'package:mac_os_9_ui/mac_os_9_ui.dart';

// Beside each other while they have room, else under each other.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  @override
  Widget build(BuildContext context) => const Wrap(
    spacing: 40,
    runSpacing: 20,
    children: [
      MacOs9Stat(
        label: 'Revenue',
        value: r'$12,400',
        change: '12%',
        trend: MacOs9StatTrend.up,
        comparison: 'vs last month',
      ),
      MacOs9Stat(
        label: 'Refunds',
        value: r'$310',
        change: '25%',
        trend: MacOs9StatTrend.down,
        increaseIsPositive: false,
        comparison: 'vs last month',
      ),
      MacOs9Stat(
        label: 'Focus time',
        value: '15h 45m',
        comparison: 'this week',
      ),
    ],
  );
}

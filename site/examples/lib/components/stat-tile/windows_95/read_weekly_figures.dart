import 'package:windows_95_ui/windows_95_ui.dart';

// Beside each other while they have room, else under each other.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  @override
  Widget build(BuildContext context) => const Wrap(
    spacing: 40,
    runSpacing: 20,
    children: [
      Win95Stat(
        label: 'Revenue',
        value: r'$12,400',
        change: '12%',
        trend: Win95StatTrend.up,
        comparison: 'vs last month',
      ),
      Win95Stat(
        label: 'Refunds',
        value: r'$310',
        change: '25%',
        trend: Win95StatTrend.down,
        increaseIsPositive: false,
        comparison: 'vs last month',
      ),
      Win95Stat(label: 'Focus time', value: '15h 45m', comparison: 'this week'),
    ],
  );
}

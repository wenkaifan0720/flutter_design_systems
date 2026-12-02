import 'package:civic_ui/civic_ui.dart';

class CompareQuarters extends StatefulWidget {
  const CompareQuarters({super.key});
  @override
  State<CompareQuarters> createState() => _CompareQuartersState();
}

class _CompareQuartersState extends State<CompareQuarters> {
  bool alternate = false;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          CivicSegmentedControl<bool>(
            labelText: 'Show',
            segments: const [
              CivicSegment(value: false, label: 'First quarter'),
              CivicSegment(value: true, label: 'Second quarter'),
            ],
            value: alternate,
            onChanged: (next) => setState(() => alternate = next),
          ),
          CivicBarChart(
            height: 180,
            title: Text('Orders, ${alternate ? 'second' : 'first'} quarter'),
            labelHeader: 'Month',
            labels: alternate
                ? const ['Apr', 'May', 'Jun']
                : const ['Jan', 'Feb', 'Mar'],
            series: [
              CivicChartSeries(
                'Orders',
                alternate ? const [18, 10, 24] : const [12, 20, 16],
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

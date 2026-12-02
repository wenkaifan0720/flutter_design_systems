import 'package:civic_ui/civic_ui.dart';

class ChoosePeriod extends StatefulWidget {
  const ChoosePeriod({super.key});
  @override
  State<ChoosePeriod> createState() => _ChoosePeriodState();
}

class _ChoosePeriodState extends State<ChoosePeriod> {
  String period = 'Week';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      CivicSegmentedControl<String>(
        labelText: 'Report period',
        segments: const [
          CivicSegment(value: 'Week', label: 'Week'),
          CivicSegment(value: 'Month', label: 'Month'),
        ],
        value: period,
        onChanged: (next) => setState(() => period = next),
      ),
      Text('Report period: $period'),
    ],
  );
}

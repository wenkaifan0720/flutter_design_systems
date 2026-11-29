import 'package:flutter/widgets.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class ChoosePeriod extends StatefulWidget {
  const ChoosePeriod({super.key});
  @override
  State<ChoosePeriod> createState() => _ChoosePeriodState();
}

class _ChoosePeriodState extends State<ChoosePeriod> {
  String period = 'Week';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CyberdeckSegmentedButton<String>(
          segments: const [
            CyberdeckSegment(value: 'Week', label: 'Week'),
            CyberdeckSegment(value: 'Month', label: 'Month'),
          ],
          semanticLabel: 'Reporting period',
          selected: period,
          onSelectionChanged: (next) => setState(() => period = next),
        ),
        const SizedBox(height: 12),
        Text('Report period: $period'),
      ],
    ),
  );
}

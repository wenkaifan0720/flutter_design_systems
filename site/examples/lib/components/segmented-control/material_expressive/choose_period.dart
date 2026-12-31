import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        Semantics(
          container: true,
          explicitChildNodes: true,
          label: 'Reporting period',
          child: ExpressiveSegmentedButton<String>(
            segments: const [
              ExpressiveButtonSegment('Week', Text('Week')),
              ExpressiveButtonSegment('Month', Text('Month')),
            ],
            value: period,
            onChanged: (next) => setState(() => period = next),
          ),
        ),
        const SizedBox(height: 12),
        Text('Report period: $period'),
      ],
    ),
  );
}

// The docs site's wheel picker example for Appliance, turned off (no onChanged).
// ignore_for_file: unused_element, unused_field, prefer_final_fields
import 'package:appliance_ui/appliance_ui.dart';

class ChooseDay extends StatefulWidget {
  const ChooseDay({super.key});
  @override
  State<ChooseDay> createState() => _ChooseDayState();
}

class _ChooseDayState extends State<ChooseDay> {
  int day = 12;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ApplianceKnob<int>(
            semanticLabel: 'Day in November',
            options: const [
              ApplianceKnobOption(value: 10, label: Text('10')),
              ApplianceKnobOption(value: 11, label: Text('11')),
              ApplianceKnobOption(value: 12, label: Text('12')),
              ApplianceKnobOption(value: 13, label: Text('13')),
              ApplianceKnobOption(value: 14, label: Text('14')),
            ],
            value: day,
            onChanged: null,
          ),
          const SizedBox(height: 12),
          Text('November $day'),
        ],
      ),
    ),
  );
}

// The docs site's wheel picker example for Frosted, turned off (no onChanged).
// ignore_for_file: unused_element, unused_field, prefer_final_fields
import 'package:frosted_ui/frosted_ui.dart';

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
          FrostedWheelPicker<int>(
            semanticLabel: 'Day in November',
            options: const [
              FrostedSelectOption(10, Text('10')),
              FrostedSelectOption(11, Text('11')),
              FrostedSelectOption(12, Text('12')),
              FrostedSelectOption(13, Text('13')),
              FrostedSelectOption(14, Text('14')),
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

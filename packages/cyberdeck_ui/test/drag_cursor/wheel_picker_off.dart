// The docs site's wheel picker example for Cyberdeck, turned off (no onChanged).
// ignore_for_file: unused_element, unused_field, prefer_final_fields
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class ChooseDay extends StatefulWidget {
  const ChooseDay({super.key});
  @override
  State<ChooseDay> createState() => _ChooseDayState();
}

class _ChooseDayState extends State<ChooseDay> {
  static const days = [10, 11, 12, 13, 14];
  int day = 12;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CyberdeckWheelPicker(
            semanticLabel: 'Day in November',
            items: [for (final d in days) Text('$d')],
            selectedIndex: days.indexOf(day),
            onChanged: null,
          ),
          const SizedBox(height: 12),
          Text('November $day'),
        ],
      ),
    ),
  );
}

// The docs site's wheel picker example for Civic, turned off (no onChanged).
// ignore_for_file: unused_element, unused_field, prefer_final_fields
import 'package:civic_ui/civic_ui.dart';

class ChooseDay extends StatefulWidget {
  const ChooseDay({super.key});
  @override
  State<ChooseDay> createState() => _ChooseDayState();
}

class _ChooseDayState extends State<ChooseDay> {
  int day = 12;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        CivicWheelPicker(
          labelText: 'Day',
          columns: (_) => [
            RawPickerColumn(
              semanticLabel: 'Day in November',
              itemCount: 30,
              itemLabel: (index) => '${index + 1} November',
            ),
          ],
          selection: [day - 1],
          onChanged: null,
        ),
        Text('November $day'),
      ],
    ),
  );
}

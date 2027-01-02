import 'package:lacquer_ui/lacquer_ui.dart';

class SetOpeningHours extends StatefulWidget {
  const SetOpeningHours({super.key});
  @override
  State<SetOpeningHours> createState() => _SetOpeningHoursState();
}

class _SetOpeningHoursState extends State<SetOpeningHours> {
  RawTimeRange? hours = const RawTimeRange(
    LacquerTime(hour: 9, minute: 0),
    LacquerTime(hour: 17, minute: 30),
  );

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LacquerTimeRangePicker(
            labelText: 'Opening hours',
            value: hours,
            onChanged: (next) => setState(() => hours = next),
          ),
          const SizedBox(height: 12),
          Text(switch (hours) {
            null => 'Choose when the shop opens and closes',
            RawTimeRange(endsNextDay: true) => 'The shop closes the next day',
            _ => 'The shop closes the same day',
          }),
        ],
      ),
    ),
  );
}

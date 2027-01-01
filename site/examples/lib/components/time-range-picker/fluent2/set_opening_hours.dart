import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class SetOpeningHours extends StatefulWidget {
  const SetOpeningHours({super.key});
  @override
  State<SetOpeningHours> createState() => _SetOpeningHoursState();
}

class _SetOpeningHoursState extends State<SetOpeningHours> {
  var hours = const RawTimeRange(
    RawTimeOfDay(hour: 9, minute: 0),
    RawTimeOfDay(hour: 17, minute: 30),
  );

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Fluent2FormField(
        labelText: 'Opening hours',
        child: Fluent2TimeRangePicker(
          value: hours,
          onChanged: (next) => setState(() => hours = next),
        ),
      ),
    ),
  );
}

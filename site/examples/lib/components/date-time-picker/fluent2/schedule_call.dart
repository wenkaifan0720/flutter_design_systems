import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class ScheduleCall extends StatefulWidget {
  const ScheduleCall({super.key});

  @override
  State<ScheduleCall> createState() => _ScheduleCallState();
}

class _ScheduleCallState extends State<ScheduleCall> {
  DateTime? _starts = DateTime(2026, 11, 12, 9);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Fluent2FormField(
      labelText: 'Call starts',
      helperText: 'Calls last 30 minutes.',
      validationMessage: _starts == null
          ? 'Choose when the call starts.'
          : null,
      child: Fluent2DateTimePicker(
        value: _starts,
        firstDate: DateTime(2026, 11),
        lastDate: DateTime(2026, 12, 31),
        today: DateTime(2026, 11, 10),
        onChanged: (when) => setState(() => _starts = when),
      ),
    ),
  );
}

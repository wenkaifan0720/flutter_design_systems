import 'package:civic_ui/civic_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  RawTimeOfDay? reminder = const RawTimeOfDay(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      CivicTimeInput(
        labelText: 'Reminder',
        alwaysUse24HourFormat: true,
        value: reminder,
        onChanged: (next) => setState(() => reminder = next),
      ),
      Text(switch (reminder) {
        null => 'No reminder set',
        final time =>
          'Reminder at ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
      }),
    ],
  );
}

import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});

  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  var reminder = DateTime(2026, 11, 12, 9, 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            const Text('Reminder'),
            GlassDatePicker(
              semanticLabel: 'Reminder',
              mode: GlassDateWheelMode.time,
              value: reminder,
              firstDate: DateTime(2026),
              lastDate: DateTime(2027),
              onChanged: (next) => setState(() => reminder = next),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          "Reminder: ${reminder.hour.toString().padLeft(2, '0')}:${reminder.minute.toString().padLeft(2, '0')}",
        ),
      ],
    ),
  );
}

import 'package:ant_design_ui/ant_design_ui.dart';

class SetReminders extends StatefulWidget {
  const SetReminders({super.key});
  @override
  State<SetReminders> createState() => _SetRemindersState();
}

class _SetRemindersState extends State<SetReminders> {
  bool reminders = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            GestureDetector(
              excludeFromSemantics: true,
              onTap: () => setState(() => reminders = !reminders),
              child: const ExcludeSemantics(child: Text('Reminders')),
            ),
            AntSwitch(
              semanticLabel: 'Reminders',
              value: reminders,
              onChanged: (next) => setState(() => reminders = next),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(reminders ? 'Reminders on' : 'Reminders off'),
      ],
    ),
  );
}

# Switch: `MacOs9Switch`

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [`MacOs9Checkbox`](checkbox.md) for a choice in a form that is sent later.
- [`MacOs9RadioGroup`](radio-group.md) for a setting with more than two answers.

## How it is made

`MacOs9Switch(…)`

- `required bool value`: Whether it is on.
- `required ValueChanged<bool>? onChanged`: Called with the new value; null disables it.
- `Widget? label`: The label.
- `String onText = ''`: A word on it while it is on, such as On.
- `String offText = ''`: A word on it while it is off.
- `String? semanticLabel`: The name for a screen reader; the label when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

## Set reminders

Turn reminders on, then off. The text below says which it is.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
        MacOs9Switch(
          label: const Text('Reminders'),
          value: reminders,
          onText: 'On',
          offText: 'Off',
          onChanged: (next) => setState(() => reminders = next),
        ),
        const SizedBox(height: 12),
        Text(reminders ? 'Reminders on' : 'Reminders off'),
      ],
    ),
  );
}
```

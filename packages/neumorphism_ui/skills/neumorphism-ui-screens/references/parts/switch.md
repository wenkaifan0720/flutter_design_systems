# Switch: `NeumorphicSwitch`

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [`NeumorphicCheckbox`](checkbox.md) for a choice in a form that is sent later.
- [`NeumorphicRadioGroup`](radio-group.md) for a setting with more than two answers.

## How it is made

`NeumorphicSwitch(…)`

- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `required bool value`: Whether it is on.
- `ValueChanged<bool>? onChanged`: Called with the new value; null disables it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? semanticLabel`: The name for a screen reader.

## Set reminders

Turn reminders on, then off. The text below says which it is.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicSwitch(
          semanticLabel: 'Reminders',
          value: reminders,
          onChanged: (next) => setState(() => reminders = next),
        ),
        const SizedBox(height: 12),
        Text(reminders ? 'Reminders on' : 'Reminders off'),
      ],
    ),
  );
}
```

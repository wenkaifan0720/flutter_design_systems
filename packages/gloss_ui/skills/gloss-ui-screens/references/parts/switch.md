# Switch: `GlossSwitch`

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [`GlossCheckbox`](checkbox.md) for a choice in a form that is sent later.
- [`GlossRadioGroup`](radio-group.md) for a setting with more than two answers.

## How it is made

`GlossSwitch(…)`

- `required bool value`: Whether it is on.
- `required ValueChanged<bool>? onChanged`: Called with the next value; null disables the switch.
- `String? semanticLabel`: The name for a screen reader, where no text beside it gives one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Set reminders

Turn reminders on, then off. The text below says which it is.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
        GlossSwitch(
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

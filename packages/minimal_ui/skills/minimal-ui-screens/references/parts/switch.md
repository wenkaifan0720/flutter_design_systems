# Switch: `MinimalSwitch`

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [`MinimalCheckbox`](checkbox.md) for a choice in a form that is sent later.
- [`MinimalRadioGroup`](radio-group.md) for a setting with more than two answers.

## How it is made

`MinimalSwitch(…)`

- `required bool value`: Whether it is on.
- `ValueChanged<bool>? onChanged`: Called with the new value; null disables it.
- `Widget? label`: What it switches, as a `Text`: the name for a screen reader, and shown with `showLabel`.
- `bool showLabel = false`: Whether `label` is shown after the switch.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `!showLabel || label != null`.

## Set reminders

Turn reminders on, then off. The text below says which it is.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalSwitch(
          label: Text('Reminders'),
          showLabel: true,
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

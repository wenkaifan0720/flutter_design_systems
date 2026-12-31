# Switch: `ExpressiveSwitch`

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [`ExpressiveCheckbox`](checkbox.md) for a choice in a form that is sent later.
- [`ExpressiveRadioGroup`](radio-group.md) for a setting with more than two answers.

## How it is made

`ExpressiveSwitch(…)`

- `required bool value`: Whether it is on.
- `ValueChanged<bool>? onChanged`: Called with the new value; null disables it.
- `Widget? checkedIcon`: An icon on the handle while it is on.
- `Widget? uncheckedIcon`: An icon on the handle while it is off.
- `String? semanticLabel`: The name for a screen reader.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

`ExpressiveSwitch.mark(…)`: Only the switch, for a row that takes the press itself. Also takes `bool enabled = true`. Without `focusNode`, `autofocus`.

## Set reminders

Turn reminders on, then off. The text below says which it is.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveSwitch(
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

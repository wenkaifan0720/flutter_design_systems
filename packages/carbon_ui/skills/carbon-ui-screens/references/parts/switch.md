# Switch: `CarbonSwitch`

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [`CarbonCheckbox`](checkbox.md) for a choice in a form that is sent later.
- [`CarbonRadioGroup`](radio-group.md) for a setting with more than two answers.

## How it is made

`CarbonSwitch(…)`

- `required bool value`: Whether it is on.
- `required ValueChanged<bool>? onChanged`: Called with the new value; null disables it.
- `String? semanticLabel`: The name for a screen reader; null uses `labelText`.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool small = false`: Whether it is 32 by 16 in place of 48 by 24.
- `String? labelText`: The label above it.
- `String? labelA`: The text after it while it is off, such as "Off".
- `String? labelB`: The text after it while it is on, such as "On".

## Set reminders

Turn reminders on, then off. The text below says which it is.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonSwitch(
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

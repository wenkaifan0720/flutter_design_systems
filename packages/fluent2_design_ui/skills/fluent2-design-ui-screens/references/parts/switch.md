# Switch: `Fluent2Switch`

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [`Fluent2Checkbox`](checkbox.md) for a choice in a form that is sent later.
- [`Fluent2RadioGroup`](radio-group.md) for a setting with more than two answers.

## How it is made

`Fluent2Switch(…)`

- `required bool value`: Whether it is on.
- `required ValueChanged<bool>? onChanged`: Called with the new value; null disables it.
- `Widget? label`: The label beside it.
- `String? semanticLabel`: The name for a screen reader; `label` when null.
- `Fluent2LabelPosition labelPosition = Fluent2LabelPosition.after`: Where the label is: after, before or above the switch.
- `Fluent2SwitchSize size = Fluent2SwitchSize.medium`: The size.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `label != null || semanticLabel != null`.

## Its pieces

`Fluent2LabelPosition`: `before`, `after`, `above`, `below`

`Fluent2SwitchSize`: `medium`, `small`

## Set reminders

Turn reminders on, then off. The text below says which it is.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2Switch(
          label: Text('Reminders'),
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

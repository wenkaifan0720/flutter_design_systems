# Switch: `GlassSwitch`

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [`GlassCheckbox`](checkbox.md) for a choice in a form that is sent later.
- [`GlassRadioGroup`](radio-group.md) for a setting with more than two answers.

## How it is made

`GlassSwitch(…)`

- `required bool value`: Whether it is on.
- `required ValueChanged<bool>? onChanged`: Called when it is turned, by a finger, a key or a screen reader.
- `Color? color`: The colour of the track where it is on; when null, a green, and on a Mac the page's accent, as a Mac's switch is.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `String? semanticLabel`: The name for a screen reader.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Set reminders

Turn reminders on, then off. The text below says which it is.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassSwitch(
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

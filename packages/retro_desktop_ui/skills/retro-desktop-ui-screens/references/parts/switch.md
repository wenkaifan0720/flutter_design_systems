# Switch: `RetroDesktopSwitch`

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [`RetroDesktopCheckbox`](checkbox.md) for a choice in a form that is sent later.
- [`RetroDesktopRadioGroup`](radio-group.md) for a setting with more than two answers.

## How it is made

`RetroDesktopSwitch(…)`

- `required bool value`: Whether it is on.
- `ValueChanged<bool>? onChanged`: Called with the new value; null disables it.
- `String? semanticLabel`: The name for a screen reader.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`RetroDesktopSurface`](page.md).

## Set reminders

Turn reminders on, then off. The text below says which it is.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopSwitch(
            semanticLabel: 'Reminders',
            value: reminders,
            onChanged: (next) => setState(() => reminders = next),
          ),
          const SizedBox(height: 12),
          Text(reminders ? 'Reminders on' : 'Reminders off'),
        ],
      ),
    ),
  );
}
```

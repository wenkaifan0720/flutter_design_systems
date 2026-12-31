# Switch: `AntSwitch`

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [`AntCheckbox`](checkbox.md) for a choice in a form that is sent later.
- [`AntRadioGroup`](radio-group.md) for a setting with more than two answers.

## How it is made

`AntSwitch(…)`

- `required bool value`: Whether it is on.
- `required ValueChanged<bool>? onChanged`: Called with the new value; null disables it.
- `Widget? checkedChild`: A short text or an icon in the switch while it is on.
- `Widget? uncheckedChild`: A short text or an icon in the switch while it is off.
- `AntSize size = AntSize.middle`: The size on a desktop: `AntSize.small`, or the same for the other two.
- `bool loading = false`: Whether the change is still being saved.
- `String? semanticLabel`: The name for a screen reader.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

## Its pieces

`AntSize`: `small`, `middle`, `large`

## Set reminders

Turn reminders on, then off. The message below the switch shows the current setting.

```dart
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
```

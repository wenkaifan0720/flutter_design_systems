# Switch in Material (Flutter)

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [Checkbox](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/material.md) for a choice in a form that is sent later.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/material.md) for a setting with more than two answers.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Set reminders

```dart
import 'package:material_ui/material_ui.dart';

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
        SwitchListTile(
          title: const Text('Reminders'),
          value: reminders,
          onChanged: (next) => setState(() => reminders = next),
        ),
        const SizedBox(height: 12),
        Text(reminders ? 'Reminders on' : 'Reminders off'),
      ],
    ),
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: SetReminders())),
  ),
);
```

## Parameters

- `value`: Whether the switch is on.
- `onChanged`: Called with the next value; null disables the row.
- `title`: The row's label; a tap on it flips the switch too.
- `subtitle`: A second line under the label.
- `secondary`: A widget at the start of the row, such as an Icon.

API: [SwitchListTile](https://pub.dev/documentation/material_ui/latest/material_ui/SwitchListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the switch and press Space. The same control turns the setting back off.
- **Screen readers.** Read the Reminders label and the current state. The message after the switch spells out the resulting setting.
- **Direction and type.** Compare where the thumb rests in LTR and RTL. The message can wrap when the text size increases.

# Switch in Cupertino (Flutter)

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [Checkbox](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/cupertino.md) for a choice in a form that is sent later.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/cupertino.md) for a setting with more than two answers.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Set reminders

```dart
import 'package:cupertino_ui/cupertino_ui.dart';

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
        CupertinoListTile(
          title: const Text('Reminders'),
          trailing: CupertinoSwitch(
            value: reminders,
            onChanged: (next) => setState(() => reminders = next),
          ),
        ),
        const SizedBox(height: 12),
        Text(reminders ? 'Reminders on' : 'Reminders off'),
      ],
    ),
  );
}

void main() => runApp(
  const CupertinoApp(
    home: CupertinoPageScaffold(child: Center(child: SetReminders())),
  ),
);
```

## Parameters

- `value`: Whether the switch is on.
- `onChanged`: Called with the next value; null disables the switch.
- `activeTrackColor`: The track colour while it is on.
- `thumbColor`: The thumb's colour.
- `applyTheme`: Whether it takes its colours from the CupertinoTheme.

API: [CupertinoSwitch](https://pub.dev/documentation/cupertino_ui/latest/cupertino_ui/CupertinoSwitch-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the switch and press Space. The same control turns the setting back off.
- **Screen readers.** Read the Reminders label and the current state. The message after the switch spells out the resulting setting.
- **Direction and type.** Compare where the thumb rests in LTR and RTL. The message can wrap when the text size increases.

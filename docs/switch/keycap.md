# Switch in Keycap

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [Checkbox](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/keycap.md) for a choice in a form that is sent later.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/keycap.md) for a setting with more than two answers.

Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui), added with `flutter pub add keycap_ui`. Setup, styles and palettes: [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap.md).

## Set reminders

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
        KeycapSwitch(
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

void main() => runApp(
  const KeycapApp(
    home: Center(child: SetReminders()),
  ),
);
```

## Parameters

- `semanticLabel`: What it switches, for a screen reader.
- `value`: On or off.
- `onChanged`: Called with the new value; null turns the switch off.

API: [KeycapSwitch](https://pub.dev/documentation/keycap_ui/latest/keycap_ui/KeycapSwitch-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the switch and press Space. The same control turns the setting back off.
- **Screen readers.** Read the Reminders label and the current state. The message after the switch spells out the resulting setting.
- **Direction and type.** Compare where the thumb rests in LTR and RTL. The message can wrap when the text size increases.

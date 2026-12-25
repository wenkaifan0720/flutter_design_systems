# Switch in Streamline

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [Checkbox](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/streamline.md) for a choice in a form that is sent later.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/streamline.md) for a setting with more than two answers.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Set reminders

A rocker switch: the side that is down is the state, and the O and I engraved on it say it without colour.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
        StreamlineSwitch(
          label: const Text('Reminders'),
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
  const StreamlineApp(
    home: Center(child: SetReminders()),
  ),
);
```

## Parameters

- `value`: Whether it is on.
- `onChanged`: Receives the next value; null turns it off.
- `label`: Words beside the switch, one target with it.
- `semanticLabel`: Names the switch for a screen reader when it has no label.

API: [StreamlineSwitch](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineSwitch-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the switch and press Space. The same control turns the setting back off.
- **Screen readers.** Read the Reminders label and the current state. The message after the switch spells out the resulting setting.
- **Direction and type.** Compare where the thumb rests in LTR and RTL. The message can wrap when the text size increases.

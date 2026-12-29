# Switch in HyperOS

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [Checkbox](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/hyper.md) for a choice in a form that is sent later.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/hyper.md) for a setting with more than two answers.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Set reminders

A switch that is on has the accent. A finger can also drag the knob.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
        HyperSwitch(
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
  const HyperApp(
    home: Center(child: SetReminders()),
  ),
);
```

## Parameters

- `value`: Whether the switch is on.
- `onChanged`: Called with the new value. Null disables the switch.
- `label`: The text beside the switch. Pressing it turns the switch as well.
- `semanticLabel`: The name of the switch for a screen reader, when there is no label.
- `style`: The feel for this switch: `accent` colours the track when it is on, and `corners: 0` makes track and knob square.

API: [HyperSwitch](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperSwitch-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches it, and Space turns it on or off.
- **Screen readers.** It is read with its words and whether it is on.
- **Direction and type.** In right-to-left text on and off change sides.

# Switch in Minimal

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [Checkbox](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/minimal.md) for a choice in a form that is sent later.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/minimal.md) for a setting with more than two answers.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Set reminders

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalSwitch(
          label: Text('Reminders'),
          showLabel: true,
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
  const MinimalApp(
    home: Center(child: SetReminders()),
  ),
);
```

## Parameters

- `label`: What it switches, as a `Text`: the name for a screen reader, and shown with `showLabel`.
- `value`: Whether it is on.
- `onChanged`: Called with the new value; null disables it.

API: [MinimalSwitch](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalSwitch-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches it, and Space turns it on or off.
- **Screen readers.** It is read with its label and whether it is on.
- **Direction and type.** In right-to-left text on and off change sides.

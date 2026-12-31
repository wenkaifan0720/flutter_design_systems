# Switch in Art Deco

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [Checkbox](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/lacquer.md) for a choice in a form that is sent later.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/lacquer.md) for a setting with more than two answers.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Set reminders

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerSwitch(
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
  const LacquerApp(
    home: Center(child: SetReminders()),
  ),
);
```

## Parameters

- `value`: Whether it is on.
- `onChanged`: Called with the new value; null disables it.
- `semanticLabel`: The name for a screen reader.
- `focusNode`: The focus node; null creates one.

API: [LacquerSwitch](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerSwitch-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches it, and Space turns it on or off.
- **Screen readers.** It is read with its label and whether it is on.
- **Direction and type.** In right-to-left text on and off change sides.

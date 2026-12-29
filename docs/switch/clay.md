# Switch in Claymorphism

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [Checkbox](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/clay.md) for a choice in a form that is sent later.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/clay.md) for a setting with more than two answers.

Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`. Setup, styles and palettes: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md).

## Set reminders

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ClaySwitch(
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
  const ClayApp(
    home: Center(child: SetReminders()),
  ),
);
```

## Parameters

- `semanticLabel`: What a screen reader calls it, when no label beside it says.
- `value`: Whether it is on.
- `onChanged`: Called with the new value; null turns it off.

API: [ClaySwitch](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClaySwitch-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches it, and Space turns it on or off.
- **Screen readers.** It is read with its words and whether it is on.
- **Direction and type.** In right-to-left text on and off change sides.

# Switch in IBM Carbon

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [Checkbox](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/carbon.md) for a choice in a form that is sent later.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/carbon.md) for a setting with more than two answers.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Set reminders

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonSwitch(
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
  const CarbonApp(
    home: Center(child: SetReminders()),
  ),
);
```

## Parameters

- `value`: Whether it is on.
- `onChanged`: Called with the new value; null disables it.
- `semanticLabel`: The name for a screen reader; null uses `labelText`.
- `focusNode`: The focus node; null creates one.
- `small`: Whether it is 32 by 16 in place of 48 by 24.
- `labelText`: The label above it.
- `labelA`: The text after it while it is off, such as "Off".
- `labelB`: The text after it while it is on, such as "On".
- `style`: Its style, over `CarbonThemeData.switchStyle` and `CarbonThemeData.toggleStyle`.

API: [CarbonSwitch](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonSwitch-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches it, and Space turns it on or off.
- **Screen readers.** It is read with its label and whether it is on.
- **Direction and type.** In right-to-left text on and off change sides.

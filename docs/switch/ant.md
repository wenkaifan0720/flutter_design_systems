# Switch in Ant Design

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [Checkbox](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/ant.md) for a choice in a form that is sent later.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/ant.md) for a setting with more than two answers.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Set reminders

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

void main() => runApp(
  const AntApp(
    home: Center(child: SetReminders()),
  ),
);
```

## Parameters

- `value`: Whether it is on.
- `onChanged`: Called with the new value; null disables it.
- `semanticLabel`: The name for a screen reader.
- `checkedChild`: A short text or an icon in the switch while it is on.
- `uncheckedChild`: A short text or an icon in the switch while it is off.
- `loading`: Whether the change is still being saved.
- `size`: The size on a desktop: `AntSize.small`, or the same for the other two.

API: [AntSwitch](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSwitch-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches it, and Space turns it on or off.
- **Screen readers.** It is read with its label and whether it is on.
- **Direction and type.** In right-to-left text on and off change sides.

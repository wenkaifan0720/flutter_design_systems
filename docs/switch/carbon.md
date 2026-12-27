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

- `value`: On or off.
- `onChanged`: Called with the next value; null turns it off.
- `semanticLabel`: What a screen reader calls it.
- `focusNode`: Its focus node.
- `small`: Carbon's small toggle (32 × 16).
- `labelText`: Carbon's `labelText`: what it turns, over it in `label-01`, 16 above, and its name to a screen reader.
- `labelA`: Carbon's `labelA`: the text beside it while off (`body-01`, 8 after).
- `labelB`: Carbon's `labelB`: the text beside it while on.
- `style`: Overrides, over `CarbonThemeData.switchStyle` (then `CarbonThemeData.toggleStyle`), for its state (selected while on), as `CarbonSwitchIndicator.style` reads them; and its target (`RawStyle.tapTargetSize`) and pointer (`RawStyle.mouseCursor`).

API: [CarbonSwitch](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonSwitch-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the switch and press Space. The same control turns the setting back off.
- **Screen readers.** Read the Reminders label and the current state. The message after the switch spells out the resulting setting.
- **Direction and type.** Compare where the thumb rests in LTR and RTL. The message can wrap when the text size increases.

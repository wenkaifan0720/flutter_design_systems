# Switch

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [Checkbox](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox.md) for a choice in a form that is sent later.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group.md) for a setting with more than two answers.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/cupertino.md).

## Set reminders

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceSwitch(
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
  const ApplianceApp(
    home: Center(child: SetReminders()),
  ),
);
```

## Parameters

- `semanticLabel`: Names the setting in both states.
- `value`: Whether reminders are on.
- `onChanged`: Applies the new setting immediately.

API: [ApplianceSwitch](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceSwitch-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the switch and press Space. The same control turns the setting back off.
- **Screen readers.** Read the Reminders label and the current state. The message after the switch spells out the resulting setting.
- **Direction and type.** Compare where the thumb rests in LTR and RTL. The message can wrap when the text size increases.

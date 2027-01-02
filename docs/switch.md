# Switch

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [Checkbox](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox.md) for a choice in a form that is sent later.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group.md) for a setting with more than two answers.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/cupertino.md).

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

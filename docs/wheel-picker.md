# Wheel picker

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select.md) for a list without such an order.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker.md) for a number in a long range.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker.md) for a time of day.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/cupertino.md).

## Choose a day with a wheel

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ChooseDay extends StatefulWidget {
  const ChooseDay({super.key});
  @override
  State<ChooseDay> createState() => _ChooseDayState();
}

class _ChooseDayState extends State<ChooseDay> {
  int day = 12;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ApplianceKnob<int>(
            semanticLabel: 'Day in November',
            options: const [
              ApplianceKnobOption(value: 10, label: Text('10')),
              ApplianceKnobOption(value: 11, label: Text('11')),
              ApplianceKnobOption(value: 12, label: Text('12')),
              ApplianceKnobOption(value: 13, label: Text('13')),
              ApplianceKnobOption(value: 14, label: Text('14')),
            ],
            value: day,
            onChanged: (next) => setState(() => day = next),
          ),
          const SizedBox(height: 12),
          Text('November $day'),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: ChooseDay()),
  ),
);
```

## Parameters

- `options`: Days available in order.
- `value`: Currently selected day.
- `onChanged`: Receives the day at the selected stop.

API: [ApplianceKnob](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceKnob-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the wheel or dial and use the arrows to move between adjacent values.
- **Screen readers.** Inspect the control’s day label and value. The text beneath it gives the selected day.
- **Direction and type.** In RTL the labels follow reading direction. Compare the current item with its neighbours at the larger text size.

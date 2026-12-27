# Ruler picker

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider.md) for a short range, or a rough value.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field.md) for a number people know and type.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/cupertino.md).

## Set your weight

```dart
import 'package:appliance_ui/appliance_ui.dart';

class SetWeight extends StatefulWidget {
  const SetWeight({super.key});

  @override
  State<SetWeight> createState() => _SetWeightState();
}

class _SetWeightState extends State<SetWeight> {
  double _kg = 68;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: ApplianceRulerPicker(
      value: _kg,
      min: 30,
      max: 200,
      semanticLabel: 'Weight',
      format: (kg, words) => '${words.formatDecimal(kg)} kg',
      onChanged: (kg) => setState(() => _kg = kg),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: SetWeight()),
  ),
);
```

## Parameters

- `value, onChanged`: The value under the indicator: 68 kg. A drag or a fling calls onChanged at each step it crosses; null turns the picker off.
- `min, max, step`: The scale: 30 to 200 kg by whole kilograms. A fling settles on a step and stops at the ends.
- `majorEvery`: How many steps from one labelled tick to the next: 10.
- `format`: How the value is written over the scale, under its long ticks and to a screen reader: '68 kg'.
- `semanticLabel`: What a screen reader calls the slider: Weight. A radio's tuning scale: the ticks slide in a moulded well under a 2 px needle in the signal colour.

API: [ApplianceRulerPicker](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceRulerPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The picker is one Tab stop. Arrow keys move one step, Page Up and Page Down a major step, Home and End to the ends; the scale glides to the new value.
- **Screen readers.** The picker is a slider: its name, its value as the page writes it, such as "68 kg", and increase and decrease actions.
- **Direction and type.** In right-to-left text the values grow to the left. At 200% text the labels and the value grow. Under Reduce Motion the scale moves without overshoot.

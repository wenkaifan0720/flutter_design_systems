# Ruler picker

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider.md) for a short range, or a rough value.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field.md) for a number people know and type.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/cupertino.md).

## Set your weight

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class SetWeight extends StatefulWidget {
  const SetWeight({super.key});

  @override
  State<SetWeight> createState() => _SetWeightState();
}

class _SetWeightState extends State<SetWeight> {
  double kilograms = 68;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: AntRulerPicker(
      value: kilograms,
      min: 30,
      max: 150,
      semanticLabel: 'Weight',
      format: (kg, words) => '${words.formatDecimal(kg)} kg',
      onChanged: (next) => setState(() => kilograms = next),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: SetWeight()),
  ),
);
```

## Parameters

- `value`: The number under the line.
- `onChanged`: Called with each number the line passes; null turns it off.
- `min`: The least number.
- `max`: The greatest number.
- `step`: The number from one mark to the next.
- `majorEvery`: Every how many marks one is long and has its number.
- `format`: The words of a number, such as "62.5 kg".
- `semanticLabel`: Its name for a screen reader.

API: [AntRulerPicker](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntRulerPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The picker is one Tab stop. Arrow keys move one step, Page Up and Page Down a major step, Home and End to the ends; the scale glides to the new value.
- **Screen readers.** The picker is a slider: its name, its value as the page writes it, such as "68 kg", and increase and decrease actions.
- **Direction and type.** In right-to-left text the values grow to the left. At 200% text the labels and the value grow. Under Reduce Motion the scale moves without overshoot.

# Dial picker

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider.md) where a flat, wide control fits better.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field.md) for a number people know and type.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge.md) for a reading people can’t change.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/cupertino.md).

## Set the thermostat

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double celsius = 21;

  @override
  Widget build(BuildContext context) => AntDialPicker(
    value: celsius,
    min: 10,
    max: 30,
    step: .5,
    semanticLabel: 'Thermostat',
    format: (degrees, words) => '${words.formatDecimal(degrees)} °C',
    onChanged: (next) => setState(() => celsius = next),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: SetTemperature()),
  ),
);
```

## Parameters

- `value`: The number it is turned to.
- `onChanged`: Called with each number it is turned to; null turns it off.
- `min`: The least number.
- `max`: The greatest number.
- `step`: The number from one stop to the next.
- `tickCount`: How many marks stand inside its ring; none when 0.
- `size`: How wide it is.
- `format`: The words of a number, such as "21.5°".
- `semanticLabel`: Its name for a screen reader.

API: [AntDialPicker](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntDialPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The dial is one Tab stop. Arrow keys move one step, Page Up and Page Down a larger step, Home and End to the ends.
- **Screen readers.** The dial is a slider: its name, its value as the page writes it, such as "21.5 °C", and increase and decrease actions.
- **Direction and type.** In right-to-left text the arc turns the other way, rising from the right. At 200% text the value in the middle scales down to fit.

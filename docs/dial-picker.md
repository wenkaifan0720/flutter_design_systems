# Dial picker

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider.md) where a flat, wide control fits better.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field.md) for a number people know and type.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge.md) for a reading people can’t change.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/cupertino.md).

## Set the thermostat

```dart
import 'package:appliance_ui/appliance_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double _degrees = 21;

  @override
  Widget build(BuildContext context) => ApplianceDialPicker(
    value: _degrees,
    min: 10,
    max: 30,
    step: 0.5,
    label: 'Living room',
    format: (degrees, words) => '${words.formatDecimal(degrees)} °C',
    onChanged: (degrees) => setState(() => _degrees = degrees),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: SetTemperature()),
  ),
);
```

## Parameters

- `value, onChanged`: The value the dial points at: 21 °C. A press or a drag points it at the pointer; null turns it off.
- `min, max, step`: The scale round the arc: 10 to 30 °C by half degrees.
- `pageStep`: Page Up and Page Down's change; null: a tenth of the range.
- `format`: How the value is written in the middle, at the arc's ends and to a screen reader: '21.5 °C'.
- `label`: What it sets, under the value: Living room. A screen reader hears it as the name unless semanticLabel is given.
- `size`: The dial's width and height. A thermostat's dial: the slider's slot bent round, lit to a round moulded cap whose index line points at the middle.

API: [ApplianceDialPicker](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceDialPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The dial is one Tab stop. Arrow keys move one step, Page Up and Page Down a larger step, Home and End to the ends.
- **Screen readers.** The dial is a slider: its name, its value as the page writes it, such as "21.5 °C", and increase and decrease actions.
- **Direction and type.** In right-to-left text the arc turns the other way, rising from the right. At 200% text the value in the middle scales down to fit.

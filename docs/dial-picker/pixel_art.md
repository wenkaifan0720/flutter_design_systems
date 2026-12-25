# Dial picker in Pixel

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/pixel_art.md) where a flat, wide control fits better.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/pixel_art.md) for a number people know and type.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/pixel_art.md) for a reading people can’t change.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Set the thermostat

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double celsius = 21;

  @override
  Widget build(BuildContext context) => PixelDialPicker(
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
  const PixelApp(
    home: Center(child: SetTemperature()),
  ),
);
```

## Parameters

- `value`: The temperature: 21.
- `onChanged`: Called as a press, a drag or a key moves it; null turns it off.
- `min, max`: The dial's ends: 10 and 30 °C.
- `step`: The step it snaps to: half a degree.
- `tickCount`: How many labelled ticks the arc carries.
- `format`: How the value is written in the knob: '21.5 °C'.
- `semanticLabel`: Its name, for a screen reader: Thermostat.

API: [PixelDialPicker](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelDialPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The dial is one Tab stop. Arrow keys move one step, Page Up and Page Down a larger step, Home and End to the ends.
- **Screen readers.** The dial is a slider: its name, its value as the page writes it, such as "21.5 °C", and increase and decrease actions.
- **Direction and type.** In right-to-left text the arc turns the other way, rising from the right. At 200% text the value in the middle scales down to fit.

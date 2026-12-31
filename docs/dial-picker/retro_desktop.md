# Dial picker in Retro Desktop

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/retro_desktop.md) where a flat, wide control fits better.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/retro_desktop.md) for a number people know and type.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/retro_desktop.md) for a reading people can’t change.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Set the thermostat

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double celsius = 21;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: RetroDesktopDialPicker(
      value: celsius,
      min: 10,
      max: 30,
      step: .5,
      label: 'Thermostat',
      valueFormat: const RawChartValueFormat(suffix: ' °C', fractionDigits: 1),
      onChanged: (next) => setState(() => celsius = next),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: SetTemperature()),
  ),
);
```

## Parameters

- `value`: The number.
- `onChanged`: Called with each step it is turned to; null disables it.
- `min`: The least number.
- `max`: The greatest number.
- `step`: How much a step is.
- `pageStep`: How much Page Up and Page Down change it; null is a tenth of the scale.
- `label`: The label below the number.
- `valueFormat`: How the numbers are written, such as with a unit; null writes the number.
- `size`: Its width and height.

API: [RetroDesktopDialPicker](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopDialPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The dial is one Tab stop. Arrow keys move one step, Page Up and Page Down a larger step, Home and End to the ends.
- **Screen readers.** The dial is a slider: its name, its value as the page writes it, such as "21.5 °C", and increase and decrease actions.
- **Direction and type.** In right-to-left text the arc turns the other way, rising from the right. At 200% text the value in the middle scales down to fit.

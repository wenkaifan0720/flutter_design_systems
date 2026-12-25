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

- `value`: The temperature: 21.
- `onChanged`: Called as a press, a drag or a key moves it.
- `min, max`: The dial's ends: 10 and 30 °C.
- `step`: The step it snaps to: half a degree.
- `pageStep`: The step of Page Up and Page Down.
- `label`: Its name, under the value: Thermostat.
- `valueFormat`: How the value is written: suffix ' °C', one decimal.
- `size`: The dial's width.
- `dial`: A value picked round the gauge's paper dial, as `RetroDesktopGauge` reads one, the needle to the value with a platinum grip at its tip, its bevel turned in while held.

API: [RetroDesktopDialPicker](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopDialPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The dial is one Tab stop. Arrow keys move one step, Page Up and Page Down a larger step, Home and End to the ends.
- **Screen readers.** The dial is a slider: its name, its value as the page writes it, such as "21.5 °C", and increase and decrease actions.
- **Direction and type.** In right-to-left text the arc turns the other way, rising from the right. At 200% text the value in the middle scales down to fit.

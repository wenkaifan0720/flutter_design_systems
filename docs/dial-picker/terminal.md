# Dial picker in Terminal

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/terminal.md) where a flat, wide control fits better.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/terminal.md) for a number people know and type.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/terminal.md) for a reading people can’t change.

Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`. Setup, styles and palettes: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md).

## Set the thermostat

```dart
import 'package:terminal_ui/terminal_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double celsius = 21;

  @override
  Widget build(BuildContext context) => TermDialPicker(
    value: celsius,
    min: 10,
    max: 30,
    step: .5,
    label: 'Thermostat',
    valueFormat: const RawChartValueFormat(suffix: ' °C', fractionDigits: 1),
    onChanged: (next) => setState(() => celsius = next),
  );
}

void main() => runApp(
  const TermApp(
    home: Center(child: SetTemperature()),
  ),
);
```

## Parameters

- `value`: The value.
- `onChanged`: Called with the new value at every step; null disables it.
- `min`: The least value.
- `max`: The greatest value.
- `step`: The distance from one value to the next.
- `pageStep`: How far Page Up and Page Down move it; null is a tenth of the scale.
- `label`: The label under the value.
- `valueFormat`: How numbers are written, with their unit; null writes them in the app's language.
- `size`: The width and the height.

API: [TermDialPicker](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermDialPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The dial is one Tab stop. Arrow keys move one step, Page Up and Page Down a larger step, Home and End to the ends.
- **Screen readers.** The dial is a slider: its name, its value as the page writes it, such as "21.5 °C", and increase and decrease actions.
- **Direction and type.** In right-to-left text the arc turns the other way, rising from the right. At 200% text the value in the middle scales down to fit.

# Dial picker in Sketch

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/sketch.md) where a flat, wide control fits better.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/sketch.md) for a number people know and type.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/sketch.md) for a reading people can’t change.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Set the thermostat

```dart
import 'package:sketch_ui/sketch_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double celsius = 21;

  @override
  Widget build(BuildContext context) => SketchDialPicker(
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
  const SketchApp(
    home: Center(child: SetTemperature()),
  ),
);
```

## Parameters

- `value`: The value it points to.
- `onChanged`: Called with each new value; null disables it.
- `min`: The smallest value.
- `max`: The largest value.
- `step`: The distance between two values it can have, from `min` on.
- `pageStep`: How much Page Up and Page Down change it; null is a tenth of the scale.
- `label`: What the number is, below the value.
- `valueFormat`: Writes the value and the two ends of the scale, with their unit; null writes the number in the user's language.
- `size`: The width and height.

API: [SketchDialPicker](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchDialPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The dial is one Tab stop. Arrow keys move one step, Page Up and Page Down a larger step, Home and End to the ends.
- **Screen readers.** The dial is a slider: its name, its value as the page writes it, such as "21.5 °C", and increase and decrease actions.
- **Direction and type.** In right-to-left text the arc turns the other way, rising from the right. At 200% text the value in the middle scales down to fit.

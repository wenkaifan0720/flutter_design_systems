# Dial picker in Fluent

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/fluent2.md) where a flat, wide control fits better.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/fluent2.md) for a number people know and type.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/fluent2.md) for a reading people can’t change.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Set the thermostat

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double _degrees = 21;

  @override
  Widget build(BuildContext context) => Fluent2DialPicker(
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
  const Fluent2App(
    home: Center(child: SetTemperature()),
  ),
);
```

## Parameters

- `value`: The current value.
- `onChanged`: Called with the new value while it changes; null disables it.
- `min`: The lowest value.
- `max`: The highest value.
- `step`: The distance between two values it can take.
- `pageStep`: How far the Page Up and Page Down keys move it; a tenth of the range when null.
- `format`: Writes a value as text, such as "21 °C"; the plain number when null.
- `label`: A text under the value, such as "Living room".
- `size`: The width and height.

API: [Fluent2DialPicker](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2DialPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The dial is one Tab stop. Arrow keys move one step, Page Up and Page Down a larger step, Home and End to the ends.
- **Screen readers.** The dial is a slider: its name, its value as the page writes it, such as "21.5 °C", and increase and decrease actions.
- **Direction and type.** In right-to-left text the arc turns the other way, rising from the right. At 200% text the value in the middle scales down to fit.

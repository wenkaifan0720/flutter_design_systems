# Dial picker in Claymorphism

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/clay.md) where a flat, wide control fits better.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/clay.md) for a number people know and type.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/clay.md) for a reading people can’t change.

Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`. Setup, styles and palettes: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md).

## Set the thermostat

```dart
import 'package:clay_ui/clay_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double _degrees = 21;

  @override
  Widget build(BuildContext context) => ClayDialPicker(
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
  const ClayApp(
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
- `pageStep`: How much Page Up and Page Down change it; null is a tenth of the scale, but at least one `step`.
- `format`: Writes the value in the middle, at the ends and for a screen reader; null writes only the number.
- `label`: What the number is, below the value.
- `size`: The width and height.

API: [ClayDialPicker](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClayDialPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The dial is one Tab stop. Arrow keys move one step, Page Up and Page Down a larger step, Home and End to the ends.
- **Screen readers.** The dial is a slider: its name, its value as the page writes it, such as "21.5 °C", and increase and decrease actions.
- **Direction and type.** In right-to-left text the arc turns the other way, rising from the right. At 200% text the value in the middle scales down to fit.

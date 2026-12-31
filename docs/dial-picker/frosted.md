# Dial picker in Frosted Glass

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/frosted.md) where a flat, wide control fits better.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/frosted.md) for a number people know and type.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/frosted.md) for a reading people can’t change.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Set the thermostat

```dart
import 'package:frosted_ui/frosted_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double _degrees = 21;

  @override
  Widget build(BuildContext context) => FrostedDialPicker(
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
  const FrostedApp(
    home: Center(child: SetTemperature()),
  ),
);
```

## Parameters

- `value`: The value, between `min` and `max`.
- `onChanged`: Called with each new value; null disables it.
- `min`: The lowest value.
- `max`: The highest value.
- `step`: How much the arrow keys and a drag change it.
- `pageStep`: How much Page Up and Page Down change it; null for a tenth of the scale.
- `format`: Writes the value, in the middle, at the ends of the scale and for a screen reader; null writes only the number.
- `label`: What the value is, below it.
- `size`: Its width and height.

API: [FrostedDialPicker](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedDialPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The dial is one Tab stop. Arrow keys move one step, Page Up and Page Down a larger step, Home and End to the ends.
- **Screen readers.** The dial is a slider: its name, its value as the page writes it, such as "21.5 °C", and increase and decrease actions.
- **Direction and type.** In right-to-left text the arc turns the other way, rising from the right. At 200% text the value in the middle scales down to fit.

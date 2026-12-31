# Dial picker in Brutalism

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/brutal.md) where a flat, wide control fits better.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/brutal.md) for a number people know and type.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/brutal.md) for a reading people can’t change.

Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`. Setup, styles and palettes: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md).

## Set the thermostat

```dart
import 'package:brutal_ui/brutal_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double _degrees = 21;

  @override
  Widget build(BuildContext context) => BrutalDialPicker(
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
  const BrutalApp(
    home: Center(child: SetTemperature()),
  ),
);
```

## Parameters

- `value`: The value, from `min` to `max`.
- `onChanged`: Called with each new value; null disables the dial.
- `min`: The least value.
- `max`: The greatest value.
- `step`: The step of the arrow keys and of dragging.
- `pageStep`: The step of Page Up and Page Down; null uses a tenth of the scale.
- `format`: Writes the value for the screen and a screen reader; null writes the number alone.
- `label`: The label below the value.
- `size`: The width and height.

API: [BrutalDialPicker](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/BrutalDialPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The dial is one Tab stop. Arrow keys move one step, Page Up and Page Down a larger step, Home and End to the ends.
- **Screen readers.** The dial is a slider: its name, its value as the page writes it, such as "21.5 °C", and increase and decrease actions.
- **Direction and type.** In right-to-left text the arc turns the other way, rising from the right. At 200% text the value in the middle scales down to fit.

# Dial picker in Cyberpunk

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/cyberdeck.md) where a flat, wide control fits better.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/cyberdeck.md) for a number people know and type.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/cyberdeck.md) for a reading people can’t change.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Set the thermostat

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double _degrees = 21;

  @override
  Widget build(BuildContext context) => CyberdeckDialPicker(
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
  const CyberdeckApp(
    home: Center(child: SetTemperature()),
  ),
);
```

## Parameters

- `value`: The value, from `min` to `max`.
- `onChanged`: Called with the new value; null disables it.
- `min`: The lowest value.
- `max`: The highest value.
- `step`: The step of the arrow keys and of dragging.
- `pageStep`: The step of Page Up and Page Down; null is a tenth of the scale.
- `format`: Writes the value, for the middle, the ends and a screen reader; null writes only the number.
- `label`: The label below the value.
- `size`: Its width.

API: [CyberdeckDialPicker](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckDialPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The dial is one Tab stop. Arrow keys move one step, Page Up and Page Down a larger step, Home and End to the ends.
- **Screen readers.** The dial is a slider: its name, its value as the page writes it, such as "21.5 °C", and increase and decrease actions.
- **Direction and type.** In right-to-left text the arc turns the other way, rising from the right. At 200% text the value in the middle scales down to fit.

# Dial picker in Hologram

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/hologram.md) where a flat, wide control fits better.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/hologram.md) for a number people know and type.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/hologram.md) for a reading people can’t change.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Set the thermostat

The arrow keys step it (Right and Up raise it; Left raises it right to left), Page Up and Page Down move a tenth of its range, Home and End go to its ends.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double _degrees = 21;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      HologramDialPicker(
        value: _degrees,
        min: 10,
        max: 30,
        step: 0.5,
        semanticLabel: 'Living room',
        format: (degrees, words) => '${words.formatDecimal(degrees)} °C',
        onChanged: (degrees) => setState(() => _degrees = degrees),
      ),
      const Text('Living room'),
    ],
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: SetTemperature()),
  ),
);
```

## Parameters

- `value`: The value.
- `onChanged`: Called with the value while it moves; null disables it.
- `min`: The smallest value.
- `max`: The largest value.
- `step`: The distance between two values.
- `tickCount`: The number of lines round the dial.
- `size`: The width and height with a normal text size.
- `format`: The text for a value; null uses the number format of the user's language.
- `semanticLabel`: The name for a screen reader.
- `onChangeStart`: Called when a drag starts.
- `onChangeEnd`: Called when a drag ends.
- `style`: Its style, over `HologramThemeData.dialPickerStyle`.

API: [HologramDialPicker](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramDialPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The dial is one Tab stop. Arrow keys move one step, Page Up and Page Down a larger step, Home and End to the ends.
- **Screen readers.** The dial is a slider: its name, its value as the page writes it, such as "21.5 °C", and increase and decrease actions.
- **Direction and type.** In right-to-left text the arc turns the other way, rising from the right. At 200% text the value in the middle scales down to fit.

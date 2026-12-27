# Dial picker in Backlit

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/backlit.md) where a flat, wide control fits better.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/backlit.md) for a number people know and type.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/backlit.md) for a reading people can’t change.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Set the thermostat

```dart
import 'package:backlit_ui/backlit_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double celsius = 21;

  @override
  Widget build(BuildContext context) => BacklitDialPicker(
    value: celsius,
    min: 10,
    max: 30,
    step: 0.5,
    size: 240,
    semanticLabel: 'Thermostat',
    format: (degrees, words) => '${words.formatDecimal(degrees)} °C',
    onChanged: (next) => setState(() => celsius = next),
  );
}

void main() => runApp(
  const BacklitApp(
    home: Center(child: SetTemperature()),
  ),
);
```

## Parameters

- `value`: The value the knob points to.
- `onChanged`: Called with each new value; null disables it.
- `min`: The lowest value.
- `max`: The highest value.
- `step`: How far a key steps it.
- `tickCount`: How many numbered marks the arc carries.
- `size`: The dial's width and height.
- `format`: How a value reads, in the middle and to a screen reader.
- `semanticLabel`: What a screen reader calls it.
- `onChangeStart`: Called when a drag starts.
- `onChangeEnd`: Called when a drag ends.

API: [BacklitDialPicker](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitDialPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The dial is one Tab stop. Arrow keys move one step, Page Up and Page Down a larger step, Home and End to the ends.
- **Screen readers.** The dial is a slider: its name, its value as the page writes it, such as "21.5 °C", and increase and decrease actions.
- **Direction and type.** In right-to-left text the arc turns the other way, rising from the right. At 200% text the value in the middle scales down to fit.

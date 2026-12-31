# Dial picker in Streamline

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/streamline.md) where a flat, wide control fits better.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/streamline.md) for a number people know and type.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/streamline.md) for a reading people can’t change.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Set the thermostat

```dart
import 'package:streamline_ui/streamline_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double celsius = 21;

  @override
  Widget build(BuildContext context) => StreamlineDialPicker(
    value: celsius,
    min: 10,
    max: 30,
    step: .5,
    semanticLabel: 'Thermostat',
    format: (degrees, words) => '${words.formatDecimal(degrees)} °C',
    onChanged: (next) => setState(() => celsius = next),
  );
}

void main() => runApp(
  const StreamlineApp(
    home: Center(child: SetTemperature()),
  ),
);
```

## Parameters

- `value`: The value it points to.
- `onChanged`: Called with each new value; null disables it.
- `min`: The least value.
- `max`: The largest value.
- `step`: The distance between two values it can have, from `min` on.
- `tickCount`: About how many numbers the scale has.
- `size`: The width and height.
- `format`: Writes a value for the scale, for the box below and for a screen reader.
- `semanticLabel`: The name for a screen reader.
- `onChangeStart`: Called when a drag or a key begins to change the value.
- `onChangeEnd`: Called when a drag ends, or after a key changed the value.
- `focusNode`: The focus node; null creates one.
- `autofocus`: Whether it takes the focus when it first appears.

API: [StreamlineDialPicker](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineDialPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The dial is one Tab stop. Arrow keys move one step, Page Up and Page Down a larger step, Home and End to the ends.
- **Screen readers.** The dial is a slider: its name, its value as the page writes it, such as "21.5 °C", and increase and decrease actions.
- **Direction and type.** In right-to-left text the arc turns the other way, rising from the right. At 200% text the value in the middle scales down to fit.

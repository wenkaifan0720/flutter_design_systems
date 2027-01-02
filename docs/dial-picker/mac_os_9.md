# Dial picker in Mac OS 9

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/mac_os_9.md) where a flat, wide control fits better.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/mac_os_9.md) for a number people know and type.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/mac_os_9.md) for a reading people can’t change.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Set the thermostat

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double celsius = 21;

  @override
  Widget build(BuildContext context) => MacOs9DialPicker(
    value: celsius,
    min: 10,
    max: 30,
    step: .5,
    semanticLabel: 'Thermostat',
    format: (degrees, words) => '${words.formatFigure(degrees)} °C',
    onChanged: (next) => setState(() => celsius = next),
  );
}

void main() => runApp(
  const MacOs9App(
    home: Center(child: SetTemperature()),
  ),
);
```

## Parameters

- `value`: The value that the mark points at.
- `onChanged`: Called with the new value.
- `min`: The smallest value.
- `max`: The largest value.
- `step`: The smallest change.
- `tickCount`: How many long marks there are.
- `size`: How wide and high it is, in pixels of the design.
- `format`: The text for a value; null for its figure.
- `semanticLabel`: What is chosen, for screen readers.
- `onChangeStart`: Called when the user starts to turn.
- `onChangeEnd`: Called when the user lets go.

API: [MacOs9DialPicker](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9DialPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The dial is one Tab stop. The arrow keys go one step, Page Up and Page Down a larger one, and Home and End to the ends.
- **Screen readers.** It is read as a slider, with its name and its value as your app writes it, such as "21.5 °C".
- **Direction and type.** In most design systems the arc runs from the right in right-to-left text. The value in the middle gets smaller where it doesn’t fit.

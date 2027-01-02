# Dial picker: `MacOs9DialPicker`

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [`MacOs9Slider`](slider.md) where a flat, wide control fits better.
- [`MacOs9NumberField`](number-field.md) for a number people know and type.
- [`MacOs9Gauge`](gauge.md) for a reading people can’t change.

## How it is made

`MacOs9DialPicker(…)`

- `required double value`: The value that the mark points at.
- `required ValueChanged<double>? onChanged`: Called with the new value.
- `double min = 0`: The smallest value.
- `double max = 100`: The largest value.
- `double step = 1`: The smallest change.
- `int tickCount = 5`: How many long marks there are.
- `int size = 168`: How wide and high it is, in pixels of the design.
- `MacOs9ValueFormat? format`: The text for a value; null for its figure.
- `String? semanticLabel`: What is chosen, for screen readers.
- `ValueChanged<double>? onChangeStart`: Called when the user starts to turn.
- `ValueChanged<double>? onChangeEnd`: Called when the user lets go.
- `FocusNode? focusNode`: The focus node of the knob.
- `bool autofocus = false`: Whether it takes the focus when it appears.

## Set the thermostat

The thermostat is at 21 °C. Press anywhere on the dial, or drag round it, to point it at a new temperature; it snaps to half a degree.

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
```

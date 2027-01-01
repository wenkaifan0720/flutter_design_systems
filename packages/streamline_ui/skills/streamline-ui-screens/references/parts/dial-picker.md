# Dial picker: `StreamlineDialPicker`

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [`StreamlineSlider`](slider.md) where a flat, wide control fits better.
- [`StreamlineNumberField`](number-field.md) for a number people know and type.
- [`StreamlineGauge`](gauge.md) for a reading people can’t change.

## How it is made

`StreamlineDialPicker(…)`

- `required double value`: The value it points to.
- `required ValueChanged<double>? onChanged`: Called with each new value; null disables it.
- `double min = 0`: The least value.
- `double max = 100`: The largest value.
- `double step = 1`: The distance between two values it can have, from `min` on.
- `int tickCount = 5`: About how many numbers the scale has.
- `double size = 180`: The width and height.
- `String Function(double, RawWidgetsLocalizations)? format`: Writes a value for the scale, for the box below and for a screen reader.
- `String? semanticLabel`: The name for a screen reader.
- `ValueChanged<double>? onChangeStart`: Called when a drag or a key begins to change the value.
- `ValueChanged<double>? onChangeEnd`: Called when a drag ends, or after a key changed the value.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Set the thermostat

The thermostat is at 21 °C. Press anywhere on the dial, or drag round it, to point it at a new temperature; it snaps to half a degree.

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
    format: (degrees, words) => '${words.formatFigure(degrees)} °C',
    onChanged: (next) => setState(() => celsius = next),
  );
}
```

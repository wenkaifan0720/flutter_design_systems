# Dial picker: `FrostedDialPicker`

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [`FrostedSlider`](slider.md) where a flat, wide control fits better.
- [`FrostedNumberField`](number-field.md) for a number people know and type.
- [`FrostedGauge`](gauge.md) for a reading people can’t change.

## How it is made

`FrostedDialPicker(…)`

- `required double value`: The value, between `min` and `max`.
- `required ValueChanged<double>? onChanged`: Called with each new value; null disables it.
- `double min = 0`: The lowest value.
- `double max = 100`: The highest value.
- `double step = 1`: How much the arrow keys and a drag change it.
- `double? pageStep`: How much Page Up and Page Down change it; null for a tenth of the scale.
- `String Function(double, RawWidgetsLocalizations)? format`: Writes the value, in the middle, at the ends of the scale and for a screen reader; null writes only the number.
- `String? label`: What the value is, below it.
- `String? semanticLabel`: Its name for a screen reader; null uses `label`.
- `double size = 220`: Its width and height.
- `ValueChanged<double>? onChangeStart`: Called when a drag or a key begins to change the value.
- `ValueChanged<double>? onChangeEnd`: Called when the value is set.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.

## Set the thermostat

The thermostat is at 21 °C. Press anywhere on the dial, or drag round it, to point it at a new temperature; it snaps to half a degree.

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
    format: (degrees, words) => '${words.formatFigure(degrees)} °C',
    onChanged: (degrees) => setState(() => _degrees = degrees),
  );
}
```

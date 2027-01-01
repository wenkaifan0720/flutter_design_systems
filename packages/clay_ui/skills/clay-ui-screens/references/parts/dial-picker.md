# Dial picker: `ClayDialPicker`

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [`ClaySlider`](slider.md) where a flat, wide control fits better.
- [`ClayNumberField`](number-field.md) for a number people know and type.
- [`ClayGauge`](gauge.md) for a reading people can’t change.

## How it is made

`ClayDialPicker(…)`

- `required double value`: The value it points to.
- `required ValueChanged<double>? onChanged`: Called with each new value; null disables it.
- `double min = 0`: The smallest value.
- `double max = 100`: The largest value.
- `double step = 1`: The distance between two values it can have, from `min` on.
- `double? pageStep`: How much Page Up and Page Down change it; null is a tenth of the scale, but at least one `step`.
- `String Function(double, RawWidgetsLocalizations)? format`: Writes the value in the middle, at the ends and for a screen reader; null writes only the number.
- `String? label`: What the number is, below the value.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.
- `double size = 200`: The width and height.
- `ValueChanged<double>? onChangeStart`: Called when a press or a drag begins to change the value.
- `ValueChanged<double>? onChangeEnd`: Called when a press or a drag has changed the value.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Set the thermostat

The thermostat is at 21 °C. Press anywhere on the dial, or drag round it, to point it at a new temperature; it snaps to half a degree.

```dart
import 'package:clay_ui/clay_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double _degrees = 21;

  @override
  Widget build(BuildContext context) => ClayDialPicker(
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

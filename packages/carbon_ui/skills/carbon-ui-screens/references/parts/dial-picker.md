# Dial picker: `CarbonDialPicker`

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [`CarbonSlider`](slider.md) where a flat, wide control fits better.
- [`CarbonNumberField`](number-field.md) for a number people know and type.
- [`CarbonGauge`](gauge.md) for a reading people can’t change.

## How it is made

`CarbonDialPicker(…)`

- `required double value`: The value, from `min` to `max`.
- `required ValueChanged<double>? onChanged`: Called with each new value; null disables it.
- `double min = 0`: The lowest value.
- `double max = 100`: The highest value.
- `double step = 1`: The distance between two values.
- `double? pageStep`: How far Page Up and Page Down move it; null is a tenth of the range.
- `String Function(double, RawWidgetsLocalizations)? format`: The text of a value, such as with a unit; null writes only the number.
- `String? label`: The label below the value, also the name for a screen reader.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.
- `double size = 200`: Its width and height.
- `ValueChanged<double>? onChangeStart`: Called with the value when a change starts.
- `ValueChanged<double>? onChangeEnd`: Called with the new value when a change is finished.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Set the thermostat

The thermostat is at 21 °C. Press anywhere on the dial, or drag round it, to point it at a new temperature; it snaps to half a degree.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double _degrees = 21;

  @override
  Widget build(BuildContext context) => CarbonDialPicker(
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

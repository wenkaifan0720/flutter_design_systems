# Dial picker: `Fluent2DialPicker`

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [`Fluent2Slider`](slider.md) where a flat, wide control fits better.
- [`Fluent2SpinButton`](number-field.md) for a number people know and type.
- [`Fluent2Gauge`](gauge.md) for a reading people can’t change.

## How it is made

`Fluent2DialPicker(…)`

- `required double value`: The current value.
- `required ValueChanged<double>? onChanged`: Called with the new value while it changes; null disables it.
- `double min = 0`: The lowest value.
- `double max = 100`: The highest value.
- `double step = 1`: The distance between two values it can take.
- `double? pageStep`: How far the Page Up and Page Down keys move it; a tenth of the range when null.
- `String Function(double, RawWidgetsLocalizations)? format`: Writes a value as text, such as "21 °C"; the plain number when null.
- `String? label`: A text under the value, such as "Living room".
- `String? semanticLabel`: The name for a screen reader; `label` when null.
- `double size = 220`: The width and height.
- `ValueChanged<double>? onChangeStart`: Called with the value when the user starts to change it.
- `ValueChanged<double>? onChangeEnd`: Called with the value when the user is done.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Set the thermostat

The thermostat is at 21 °C. Press anywhere on the dial, or drag round it, to point it at a new temperature; it snaps to half a degree.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double _degrees = 21;

  @override
  Widget build(BuildContext context) => Fluent2DialPicker(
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

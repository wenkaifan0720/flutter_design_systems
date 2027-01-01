# Dial picker: `CyberdeckDialPicker`

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [`CyberdeckSlider`](slider.md) where a flat, wide control fits better.
- [`CyberdeckNumberField`](number-field.md) for a number people know and type.
- [`CyberdeckGauge`](gauge.md) for a reading people can’t change.

## How it is made

`CyberdeckDialPicker(…)`

- `required double value`: The value, from `min` to `max`.
- `required ValueChanged<double>? onChanged`: Called with the new value; null disables it.
- `double min = 0`: The lowest value.
- `double max = 100`: The highest value.
- `double step = 1`: The step of the arrow keys and of dragging.
- `double? pageStep`: The step of Page Up and Page Down; null is a tenth of the scale.
- `String Function(double, RawWidgetsLocalizations)? format`: Writes the value, for the middle, the ends and a screen reader; null writes only the number.
- `String? label`: The label below the value.
- `String? semanticLabel`: The name for a screen reader; null reads the `label`.
- `double size = 220`: Its width.
- `ValueChanged<double>? onChangeStart`: Called when a drag or a key starts to change the value.
- `ValueChanged<double>? onChangeEnd`: Called when the change is finished.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Set the thermostat

The thermostat is at 21 °C. Press anywhere on the dial, or drag round it, to point it at a new temperature; it snaps to half a degree.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double _degrees = 21;

  @override
  Widget build(BuildContext context) => CyberdeckDialPicker(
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

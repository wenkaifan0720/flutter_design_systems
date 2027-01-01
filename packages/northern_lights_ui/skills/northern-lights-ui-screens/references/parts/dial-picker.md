# Dial picker: `AuroraDialPicker`

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [`AuroraSlider`](slider.md) where a flat, wide control fits better.
- [`AuroraNumberField`](number-field.md) for a number people know and type.
- [`AuroraGauge`](gauge.md) for a reading people can’t change.

## How it is made

`AuroraDialPicker(…)`

- `required double value`: The number.
- `required ValueChanged<double>? onChanged`: Called with the new number while it changes; null disables it.
- `double min = 0`: The lowest number.
- `double max = 100`: The highest number.
- `double step = 1`: The distance between two values.
- `int tickCount = 5`: How many numbers are around it.
- `double size = 180`: Its width.
- `String Function(double, RawWidgetsLocalizations)? format`: Writes a number, such as "21.5°".
- `String? semanticLabel`: The name for a screen reader.
- `ValueChanged<double>? onChangeStart`: Called when a drag starts.
- `ValueChanged<double>? onChangeEnd`: Called when a drag ends.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Set the thermostat

The thermostat is at 21 °C. Press anywhere on the dial, or drag round it, to point it at a new temperature; it snaps to half a degree.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double celsius = 21;

  @override
  Widget build(BuildContext context) => AuroraDialPicker(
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

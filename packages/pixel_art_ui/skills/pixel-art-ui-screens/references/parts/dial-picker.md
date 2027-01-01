# Dial picker: `PixelDialPicker`

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [`PixelSlider`](slider.md) where a flat, wide control fits better.
- [`PixelNumberField`](number-field.md) for a number people know and type.
- [`PixelGauge`](gauge.md) for a reading people can’t change.

## How it is made

`PixelDialPicker(…)`

- `required double value`: The value, between `min` and `max`.
- `required ValueChanged<double>? onChanged`: Called with the new value while it changes; null disables it.
- `double min = 0`: The least value.
- `double max = 100`: The largest value.
- `double step = 1`: How much one step changes the value.
- `int tickCount = 5`: How many marks are around the dial, with both ends.
- `String Function(double, RawWidgetsLocalizations)? format`: Writes a value, such as "21.5°", also for a screen reader; the number when null.
- `String? semanticLabel`: The name for a screen reader.
- `ValueChanged<double>? onChangeStart`: Called with the value when the user starts to change it.
- `ValueChanged<double>? onChangeEnd`: Called with the value when the user is done.

## Set the thermostat

The thermostat is at 21 °C. Press anywhere on the dial, or drag round it, to point it at a new temperature; it snaps to half a degree.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double celsius = 21;

  @override
  Widget build(BuildContext context) => PixelDialPicker(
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

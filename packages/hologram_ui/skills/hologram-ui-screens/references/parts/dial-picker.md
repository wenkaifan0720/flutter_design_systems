# Dial picker: `HologramDialPicker`

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [`HologramSlider`](slider.md) where a flat, wide control fits better.
- [`HologramNumberField`](number-field.md) for a number people know and type.
- [`HologramGauge`](gauge.md) for a reading people can’t change.

## How it is made

`HologramDialPicker(…)`

- `required double value`: The value.
- `required ValueChanged<double>? onChanged`: Called with the value while it moves; null disables it.
- `double min = 0`: The smallest value.
- `double max = 100`: The largest value.
- `double step = 1`: The distance between two values.
- `int tickCount = 5`: The number of lines round the dial.
- `double size = 160`: The width and height with a normal text size.
- `String Function(double, RawWidgetsLocalizations)? format`: The text for a value; null uses the number format of the user's language.
- `String? semanticLabel`: The name for a screen reader.
- `ValueChanged<double>? onChangeStart`: Called when a drag starts.
- `ValueChanged<double>? onChangeEnd`: Called when a drag ends.

## Set the thermostat

The thermostat is at 21 °C. Press anywhere on the dial, or drag round it, to point it at a new temperature; it snaps to half a degree.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double _degrees = 21;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      HologramDialPicker(
        value: _degrees,
        min: 10,
        max: 30,
        step: 0.5,
        semanticLabel: 'Living room',
        format: (degrees, words) => '${words.formatFigure(degrees)} °C',
        onChanged: (degrees) => setState(() => _degrees = degrees),
      ),
      const Text('Living room'),
    ],
  );
}
```

# Dial picker: `ApplianceDialPicker`

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [`ApplianceSlider`](slider.md) where a flat, wide control fits better.
- [`ApplianceStepper`](number-field.md) for a number people know and type.
- [`ApplianceGauge`](gauge.md) for a reading people can’t change.

## How it is made

`ApplianceDialPicker(…)`

- `required double value`: The value, from `min` to `max`.
- `required ValueChanged<double>? onChanged`: Called with the new value; null disables it.
- `double min = 0`: The least value.
- `double max = 100`: The largest value.
- `double step = 1`: How much an arrow key changes the value, which a drag keeps to as well.
- `double? pageStep`: How much Page Up and Page Down change it; null is a tenth of the scale.
- `String Function(double, RawWidgetsLocalizations)? format`: Writes the value in the middle, at the ends and for a screen reader; null writes only the number.
- `String? label`: The label under the value.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.
- `double size = 220`: The width and height.
- `ValueChanged<double>? onChangeStart`: Called when the user begins to change the value.
- `ValueChanged<double>? onChangeEnd`: Called when the user has changed the value.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Set the thermostat

The thermostat is at 21 °C. Press anywhere on the dial, or drag round it, to point it at a new temperature; it snaps to half a degree.

```dart
import 'package:appliance_ui/appliance_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double _degrees = 21;

  @override
  Widget build(BuildContext context) => ApplianceDialPicker(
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

# Dial picker: `KeycapDialPicker`

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [`KeycapSlider`](slider.md) where a flat, wide control fits better.
- [`KeycapStepper`](number-field.md) for a number people know and type.
- [`KeycapGauge`](gauge.md) for a reading people can’t change.

## How it is made

`KeycapDialPicker(…)`

- `required double value`: The value it points to.
- `required ValueChanged<double>? onChanged`: Called with each new value; null disables it.
- `double min = 0`: The smallest value.
- `double max = 100`: The largest value.
- `double step = 1`: The distance between two values it can have, from `min` on.
- `double? pageStep`: How much Page Up and Page Down change it; null is a tenth of the scale, but at least one `step`.
- `String? label`: What the number is, below the value.
- `RawChartValueFormat? valueFormat`: Writes the value and the two ends of the scale, with their unit; null writes the number in the user's language.
- `int tickCount = 5`: About how many numbers the scale has.
- `double size = 180`: The width and height.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.
- `ValueChanged<double>? onChangeStart`: Called with the value when a drag or a key begins to move it.
- `ValueChanged<double>? onChangeEnd`: Called when a press or a drag has changed the value.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `min < max`; `step > 0`.

## Its pieces

`RawChartValueFormat(…)`: How a chart writes its values, such as with a unit: on the axis, for a screen reader and in its table.

- `String prefix = ''`: The text before the number.
- `String suffix = ''`: The text after the number, such as a unit, with a space before it if it needs one.
- `int? fractionDigits`: The number of decimals; null uses as many as the ticks of the axis have, or up to 3.

Has to be true: `fractionDigits == null || fractionDigits >= 0`.

`RawChartValueFormat.custom(…)`: Writes what `builder` returns, such as "1.2k". Also takes `RawChartValueBuilder builder`. Without `prefix`, `suffix`.

## Set the thermostat

The thermostat is at 21 °C. Press anywhere on the dial, or drag round it, to point it at a new temperature; it snaps to half a degree.

```dart
import 'package:keycap_ui/keycap_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double celsius = 21;

  @override
  Widget build(BuildContext context) => KeycapDialPicker(
    value: celsius,
    min: 10,
    max: 30,
    step: .5,
    label: 'Thermostat',
    valueFormat: const RawChartValueFormat(suffix: ' °C', fractionDigits: 1),
    onChanged: (next) => setState(() => celsius = next),
  );
}
```

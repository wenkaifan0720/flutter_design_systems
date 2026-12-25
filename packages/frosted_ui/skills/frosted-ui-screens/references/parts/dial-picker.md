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
- `required ValueChanged<double>? onChanged`: Called with each new value; null turns the dial off.
- `double min = 0`: The scale's lowest value.
- `double max = 100`: The scale's highest value.
- `double step = 1`: What the arrow keys and a drag move by.
- `double? pageStep`: Page Up and Page Down's change; null: a tenth of the range.
- `String Function(double, RawWidgetsLocalizations)? format`: How the value is written in the middle, at the arc's ends and to a screen reader: '21.5 °C'.
- `String? label`: What it sets, under the value: Living room. A screen reader hears it as the name unless semanticLabel is given.
- `String? semanticLabel`: What the value is, for a screen reader; null: `label`.
- `double size = 220`: The dial's width and height.
- `ValueChanged<double>? onChangeStart`: Called when a drag or a key starts to change the value.
- `ValueChanged<double>? onChangeEnd`: Called when the value settles.
- `FocusNode? focusNode`: The dial's focus node; null: its own.
- `bool autofocus = false`: Whether it takes the focus when it first shows.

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
    format: (degrees, words) => '${words.formatDecimal(degrees)} °C',
    onChanged: (degrees) => setState(() => _degrees = degrees),
  );
}
```

# Dial picker: `GlossDialPicker`

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [`GlossSlider`](slider.md) where a flat, wide control fits better.
- [`GlossStepper`](number-field.md) for a number people know and type.
- [`GlossGauge`](gauge.md) for a reading people can’t change.

## How it is made

`GlossDialPicker(…)`

- `required double value`: The value, between `min` and `max`.
- `required ValueChanged<double>? onChanged`: Called with each new value; null disables the dial.
- `double min = 0`: The scale's lowest value.
- `double max = 100`: The scale's highest value.
- `double step = 1`: The step for the arrow keys and dragging.
- `double? pageStep`: The step for Page Up and Page Down; a tenth of the scale when null.
- `String Function(double, RawWidgetsLocalizations)? format`: The value as text, shown in the middle and read by a screen reader; null shows the number.
- `String? label`: The label under the value.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.
- `double size = 220`: The dial's side.
- `ValueChanged<double>? onChangeStart`: Called when a drag or a key starts to change the value.
- `ValueChanged<double>? onChangeEnd`: Called when the change ends.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Set the thermostat

The thermostat is at 21 °C. Press anywhere on the dial, or drag round it, to point it at a new temperature; it snaps to half a degree.

```dart
import 'package:gloss_ui/gloss_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double _degrees = 21;

  @override
  Widget build(BuildContext context) => GlossDialPicker(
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

# Dial picker: `NeumorphicKnob`

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [`NeumorphicSlider`](slider.md) where a flat, wide control fits better.
- [`NeumorphicNumberField`](number-field.md) for a number people know and type.
- [`NeumorphicGauge`](gauge.md) for a reading people can’t change.

## How it is made

`NeumorphicKnob(…)`

- `required double value`: The value, from 0 to 1.
- `ValueChanged<double>? onChanged`: Called when it is turned; null only shows the value.
- `int? divisions`: The number of steps; null turns it in hundredths.
- `String? semanticLabel`: The name for a screen reader.
- `String Function(double)? semanticFormatter`: Writes a value for a screen reader; null reads a percentage.
- `ValueChanged<double>? onChangeStart`: Called with the value when a drag or a key begins to turn it.
- `ValueChanged<double>? onChangeEnd`: Called with the value when a drag or a key has turned it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `value >= 0 && value <= 1`; `divisions == null || divisions > 0`.

## Set the thermostat

The thermostat is at 21 °C. Press anywhere on the dial, or drag round it, to point it at a new temperature; it snaps to half a degree.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double celsius = 21;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      NeumorphicKnob(
        // The knob turns through 0 to 1: 10 to 30 °C in half degrees.
        value: (celsius - 10) / 20,
        divisions: 40,
        semanticLabel: 'Thermostat',
        semanticFormatter: (turn) =>
            '${(10 + turn * 20).toStringAsFixed(1)} °C',
        onChanged: (turn) => setState(() => celsius = 10 + turn * 20),
      ),
      Text('Thermostat ${celsius.toStringAsFixed(1)} °C'),
    ],
  );
}
```

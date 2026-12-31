# Dial picker: `StudioKnob`

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [`StudioFader`](slider.md) where a flat, wide control fits better.
- [`StudioStepper`](number-field.md) for a number people know and type.
- [`StudioGauge`](gauge.md) for a reading people can’t change.

## How it is made

`StudioKnob(…)`

- `required double value`: The value, from 0 to 1.
- `required ValueChanged<double>? onChanged`: Called as it turns; null disables it.
- `int? divisions`: How many steps it has; null turns freely.
- `String? semanticLabel`: The name for a screen reader.
- `String Function(double)? semanticFormatter`: The value as a screen reader says it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `value >= 0 && value <= 1`.

## Set the thermostat

The thermostat is at 21 °C. Press anywhere on the dial, or drag round it, to point it at a new temperature; it snaps to half a degree.

```dart
import 'package:studio_ui/studio_ui.dart';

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
      StudioKnob(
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

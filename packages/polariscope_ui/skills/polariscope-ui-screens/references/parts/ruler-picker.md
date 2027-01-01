# Ruler picker: `PolariscopeRulerPicker`

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [`PolariscopeSlider`](slider.md) for a short range, or a rough value.
- [`PolariscopeNumberField`](number-field.md) for a number people know and type.

## How it is made

`PolariscopeRulerPicker(…)`

- `required double value`: The value, between `min` and `max`.
- `required ValueChanged<double>? onChanged`: Called with the new value while it changes; null disables it.
- `double min = 0`: The lowest value.
- `double max = 100`: The highest value.
- `double step = 1`: How much one step changes the value.
- `int majorEvery = 10`: How many steps are between two numbers on the ruler.
- `String Function(double, RawWidgetsLocalizations)? format`: Writes a value, such as "62.5 kg", also for a screen reader; the number when null.
- `String? semanticLabel`: The name for a screen reader.
- `ValueChanged<double>? onChangeStart`: Called with the value when the user starts to change it.
- `ValueChanged<double>? onChangeEnd`: Called with the value when the user is done.

## Set your weight

The scale starts at 68 kg. Drag it, or fling it and let it settle on a whole kilogram. With the picker focused, arrow keys move one kilogram and Page Up and Page Down ten.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class SetWeight extends StatefulWidget {
  const SetWeight({super.key});

  @override
  State<SetWeight> createState() => _SetWeightState();
}

class _SetWeightState extends State<SetWeight> {
  double kilograms = 68;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: PolariscopeRulerPicker(
      value: kilograms,
      min: 30,
      max: 150,
      semanticLabel: 'Weight',
      format: (kg, words) => '${words.formatFigure(kg)} kg',
      onChanged: (next) => setState(() => kilograms = next),
    ),
  );
}
```

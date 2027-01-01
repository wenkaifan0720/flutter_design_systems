# Ruler picker: `ClayRulerPicker`

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [`ClaySlider`](slider.md) for a short range, or a rough value.
- [`ClayNumberField`](number-field.md) for a number people know and type.

## How it is made

`ClayRulerPicker(…)`

- `required double value`: The value.
- `required ValueChanged<double>? onChanged`: Called with the new value; null disables it.
- `double min = 0`: The smallest value.
- `double max = 100`: The largest value.
- `double step = 1`: The distance from one step to the next.
- `int majorEvery = 10`: How many steps there are from one number on the ruler to the next.
- `String Function(double, RawWidgetsLocalizations)? format`: Writes the value above the ruler, the numbers on it and the value for a screen reader, with their unit; null writes the number in the user's language.
- `String? semanticLabel`: The name for a screen reader.
- `ValueChanged<double>? onChangeStart`: Called with the value when a drag begins to move it.
- `ValueChanged<double>? onChangeEnd`: Called with the value when the ruler has stopped.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Set your weight

The scale starts at 68 kg. Drag it, or fling it and let it settle on a whole kilogram. With the picker focused, arrow keys move one kilogram and Page Up and Page Down ten.

```dart
import 'package:clay_ui/clay_ui.dart';

class SetWeight extends StatefulWidget {
  const SetWeight({super.key});

  @override
  State<SetWeight> createState() => _SetWeightState();
}

class _SetWeightState extends State<SetWeight> {
  double _kg = 68;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: ClayRulerPicker(
      value: _kg,
      min: 30,
      max: 200,
      semanticLabel: 'Weight',
      format: (kg, words) => '${words.formatFigure(kg)} kg',
      onChanged: (kg) => setState(() => _kg = kg),
    ),
  );
}
```

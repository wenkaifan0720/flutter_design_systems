# Ruler picker: `FrostedRulerPicker`

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [`FrostedSlider`](slider.md) for a short range, or a rough value.
- [`FrostedNumberField`](number-field.md) for a number people know and type.

## How it is made

`FrostedRulerPicker(…)`

- `required double value`: The value, between `min` and `max`.
- `required ValueChanged<double>? onChanged`: Called with each new value; null disables it.
- `double min = 0`: The lowest value.
- `double max = 100`: The highest value.
- `double step = 1`: The step between two values, each with a mark.
- `int majorEvery = 10`: How many steps there are between two numbers.
- `String Function(double, RawWidgetsLocalizations)? format`: Writes the value, above the scale, on it and for a screen reader; null writes only the number.
- `String? semanticLabel`: Its name for a screen reader.
- `ValueChanged<double>? onChangeStart`: Called when a drag or a key begins to change the value.
- `ValueChanged<double>? onChangeEnd`: Called when the value is set.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.

## Set your weight

The scale starts at 68 kg. Drag it, or fling it and let it settle on a whole kilogram. With the picker focused, arrow keys move one kilogram and Page Up and Page Down ten.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
    child: FrostedRulerPicker(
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

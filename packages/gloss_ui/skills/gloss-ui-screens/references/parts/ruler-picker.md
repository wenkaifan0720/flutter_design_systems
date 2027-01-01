# Ruler picker: `GlossRulerPicker`

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [`GlossSlider`](slider.md) for a short range, or a rough value.
- [`GlossStepper`](number-field.md) for a number people know and type.

## How it is made

`GlossRulerPicker(…)`

- `required double value`: The value, between `min` and `max`.
- `required ValueChanged<double>? onChanged`: Called with each new value; null disables the ruler.
- `double min = 0`: The scale's lowest value.
- `double max = 100`: The scale's highest value.
- `double step = 1`: The step between two marks.
- `int majorEvery = 10`: How many steps there are between two numbers.
- `String Function(double, RawWidgetsLocalizations)? format`: The value as text, on the ruler and for a screen reader; null shows the number.
- `String? semanticLabel`: The name for a screen reader.
- `ValueChanged<double>? onChangeStart`: Called when a drag or a key starts to change the value.
- `ValueChanged<double>? onChangeEnd`: Called when the change ends.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Set your weight

The scale starts at 68 kg. Drag it, or fling it and let it settle on a whole kilogram. With the picker focused, arrow keys move one kilogram and Page Up and Page Down ten.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
    child: GlossRulerPicker(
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

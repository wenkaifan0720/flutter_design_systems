# Ruler picker: `MacOs9RulerPicker`

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [`MacOs9Slider`](slider.md) for a short range, or a rough value.
- [`MacOs9NumberField`](number-field.md) for a number people know and type.

## How it is made

`MacOs9RulerPicker(…)`

- `required double value`: The value under the pointer.
- `required ValueChanged<double>? onChanged`: Called with the new value.
- `double min = 0`: The smallest value.
- `double max = 100`: The largest value.
- `double step = 1`: From one mark to the next.
- `int majorEvery = 10`: Every so many marks there is a long one with its figure.
- `MacOs9ValueFormat? format`: The text for a value; null for its figure.
- `String? semanticLabel`: What is chosen, for screen readers.
- `ValueChanged<double>? onChangeStart`: Called when the user starts to drag.
- `ValueChanged<double>? onChangeEnd`: Called when the user lets go.
- `FocusNode? focusNode`: The focus node of the ruler.
- `bool autofocus = false`: Whether it takes the focus when it appears.

## Set your weight

The scale starts at 68 kg. Drag it, or fling it and let it settle on a whole kilogram. With the picker focused, arrow keys move one kilogram and Page Up and Page Down ten.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
    child: MacOs9RulerPicker(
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

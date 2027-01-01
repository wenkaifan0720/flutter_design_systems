# Ruler picker: `AuroraRulerPicker`

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [`AuroraSlider`](slider.md) for a short range, or a rough value.
- [`AuroraNumberField`](number-field.md) for a number people know and type.

## How it is made

`AuroraRulerPicker(…)`

- `required double value`: The number.
- `required ValueChanged<double>? onChanged`: Called with the new number while it changes; null disables it.
- `double min = 0`: The lowest number.
- `double max = 100`: The highest number.
- `double step = 1`: The distance between two marks.
- `int majorEvery = 10`: After how many marks there is a long one with its number.
- `String Function(double, RawWidgetsLocalizations)? format`: Writes a number, such as "62.5 kg".
- `String? semanticLabel`: The name for a screen reader.
- `ValueChanged<double>? onChangeStart`: Called when a drag starts.
- `ValueChanged<double>? onChangeEnd`: Called when a drag ends.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Set your weight

The scale starts at 68 kg. Drag it, or fling it and let it settle on a whole kilogram. With the picker focused, arrow keys move one kilogram and Page Up and Page Down ten.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
    child: AuroraRulerPicker(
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

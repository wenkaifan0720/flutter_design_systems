# Ruler picker: `ApplianceRulerPicker`

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [`ApplianceSlider`](slider.md) for a short range, or a rough value.
- [`ApplianceStepper`](number-field.md) for a number people know and type.

## How it is made

`ApplianceRulerPicker(…)`

- `required double value`: The value, from `min` to `max`.
- `required ValueChanged<double>? onChanged`: Called with the new value; null disables it.
- `double min = 0`: The least value.
- `double max = 100`: The largest value.
- `double step = 1`: The distance between two lines of the scale, at which a drag stops.
- `int majorEvery = 10`: The number of steps from one line with a number to the next.
- `String Function(double, RawWidgetsLocalizations)? format`: Writes the value above the scale, the numbers on it and the value for a screen reader; null writes only the number.
- `String? semanticLabel`: The name for a screen reader.
- `ValueChanged<double>? onChangeStart`: Called when the user begins to change the value.
- `ValueChanged<double>? onChangeEnd`: Called when the user has changed the value.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Set your weight

The scale starts at 68 kg. Drag it, or fling it and let it settle on a whole kilogram. With the picker focused, arrow keys move one kilogram and Page Up and Page Down ten.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
    child: ApplianceRulerPicker(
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

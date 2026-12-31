# Ruler picker: `RetroDesktopRulerPicker`

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [`RetroDesktopSlider`](slider.md) for a short range, or a rough value.
- [`RetroDesktopNumberField`](number-field.md) for a number people know and type.

## How it is made

`RetroDesktopRulerPicker(…)`

- `required double value`: The number.
- `required ValueChanged<double>? onChanged`: Called with each step it is moved to; null disables it.
- `double min = 0`: The least number.
- `double max = 100`: The greatest number.
- `double step = 1`: How much a step is.
- `int majorEvery = 10`: How many steps are between two marks that have a number.
- `String? label`: The label above the number.
- `RawChartValueFormat? valueFormat`: How the numbers are written, such as with a unit; null writes the number.
- `String? semanticLabel`: The name for a screen reader; null reads the `label`.
- `ValueChanged<double>? onChangeStart`: Called with the number when somebody starts to move it.
- `ValueChanged<double>? onChangeEnd`: Called with the number when it stops.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `min < max`; `step > 0`; `majorEvery > 0`.

## Its pieces

`RawChartValueFormat(…)`: How a chart writes its values, such as with a unit: on the axis, for a screen reader and in its table.

- `String prefix = ''`: The text before the number.
- `String suffix = ''`: The text after the number, such as a unit, with a space before it if it needs one.
- `int? fractionDigits`: The number of decimals; null uses as many as the ticks of the axis have, or up to 3.

Has to be true: `fractionDigits == null || fractionDigits >= 0`.

`RawChartValueFormat.custom(…)`: Writes what `builder` returns, such as "1.2k". Also takes `RawChartValueBuilder builder`. Without `prefix`, `suffix`.

Used with it: [`RetroDesktopSurface`](page.md).

## Set your weight

The scale starts at 68 kg. Drag it, or fling it and let it settle on a whole kilogram. With the picker focused, arrow keys move one kilogram and Page Up and Page Down ten.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: RetroDesktopRulerPicker(
        value: kilograms,
        min: 30,
        max: 150,
        label: 'Weight',
        valueFormat: const RawChartValueFormat(suffix: ' kg'),
        onChanged: (next) => setState(() => kilograms = next),
      ),
    ),
  );
}
```

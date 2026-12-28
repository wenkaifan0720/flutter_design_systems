# Ruler picker in WeUI

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/weui.md) for a short range, or a rough value.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/weui.md) for a number people know and type.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Set your weight

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
    child: WeRulerPicker(
      value: kilograms,
      min: 30,
      max: 150,
      semanticLabel: 'Weight',
      format: (kg, words) => '${words.formatDecimal(kg)} kg',
      onChanged: (next) => setState(() => kilograms = next),
    ),
  );
}

void main() => runApp(
  const WeApp(
    home: Center(child: SetWeight()),
  ),
);
```

## Parameters

- `value`: The number under the line.
- `onChanged`: Called with each number the line passes; null turns it off.
- `min`: The least number.
- `max`: The greatest number.
- `step`: The number from one mark to the next.
- `majorEvery`: Every how many marks one is long and has its number.
- `format`: The words of a number, such as "62.5 kg".
- `semanticLabel`: Its name for a screen reader.
- `onChangeStart`: Called as a drag begins.
- `onChangeEnd`: Called as a drag ends.

API: [WeRulerPicker](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeRulerPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The picker is one Tab stop. Arrow keys move one step, Page Up and Page Down a major step, Home and End to the ends; the scale glides to the new value.
- **Screen readers.** The picker is a slider: its name, its value as the page writes it, such as "68 kg", and increase and decrease actions.
- **Direction and type.** In right-to-left text the values grow to the left. At 200% text the labels and the value grow. Under Reduce Motion the scale moves without overshoot.

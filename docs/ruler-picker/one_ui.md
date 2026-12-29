# Ruler picker in One UI

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/one_ui.md) for a short range, or a rough value.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/one_ui.md) for a number people know and type.

Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui), added with `flutter pub add one_design_ui`. Setup, styles and palettes: [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui.md).

## Set your weight

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
    child: OneRulerPicker(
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
  const OneApp(
    home: Center(child: SetWeight()),
  ),
);
```

## Parameters

- `value`: The current value.
- `onChanged`: Called with the new value as the ruler moves. Null disables it.
- `min`: The lowest value.
- `max`: The highest value.
- `step`: The value between two marks.
- `majorEvery`: How many marks there are from one numbered mark to the next.
- `format`: How the value is written above the ruler and read by a screen reader.
- `semanticLabel`: The name of the ruler, for a screen reader.
- `focusNode`: The focus node of the ruler.
- `autofocus`: Whether it takes the focus when the page opens.
- `onChangeStart`: Called when a drag starts.
- `onChangeEnd`: Called when a drag ends.

API: [OneRulerPicker](https://pub.dev/documentation/one_design_ui/latest/one_design_ui/OneRulerPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The picker is one Tab stop. Arrow keys move one step, Page Up and Page Down a major step, Home and End to the ends; the scale glides to the new value.
- **Screen readers.** The picker is a slider: its name, its value as the page writes it, such as "68 kg", and increase and decrease actions.
- **Direction and type.** In right-to-left text the values grow to the left. At 200% text the labels and the value grow. Under Reduce Motion the scale moves without overshoot.

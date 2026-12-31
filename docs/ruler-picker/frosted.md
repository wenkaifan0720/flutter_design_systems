# Ruler picker in Frosted Glass

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/frosted.md) for a short range, or a rough value.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/frosted.md) for a number people know and type.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Set your weight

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
      format: (kg, words) => '${words.formatDecimal(kg)} kg',
      onChanged: (kg) => setState(() => _kg = kg),
    ),
  );
}

void main() => runApp(
  const FrostedApp(
    home: Center(child: SetWeight()),
  ),
);
```

## Parameters

- `value`: The value, between `min` and `max`.
- `onChanged`: Called with each new value; null disables it.
- `min`: The lowest value.
- `max`: The highest value.
- `step`: The step between two values, each with a mark.
- `majorEvery`: How many steps there are between two numbers.
- `format`: Writes the value, above the scale, on it and for a screen reader; null writes only the number.
- `semanticLabel`: Its name for a screen reader.

API: [FrostedRulerPicker](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedRulerPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The picker is one Tab stop. Arrow keys move one step, Page Up and Page Down a major step, Home and End to the ends; the scale glides to the new value.
- **Screen readers.** The picker is a slider: its name, its value as the page writes it, such as "68 kg", and increase and decrease actions.
- **Direction and type.** In right-to-left text the values grow to the left. At 200% text the labels and the value grow. Under Reduce Motion the scale moves without overshoot.

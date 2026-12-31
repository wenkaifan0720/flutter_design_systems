# Ruler picker in Claymorphism

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/clay.md) for a short range, or a rough value.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/clay.md) for a number people know and type.

Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`. Setup, styles and palettes: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md).

## Set your weight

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
      format: (kg, words) => '${words.formatDecimal(kg)} kg',
      onChanged: (kg) => setState(() => _kg = kg),
    ),
  );
}

void main() => runApp(
  const ClayApp(
    home: Center(child: SetWeight()),
  ),
);
```

## Parameters

- `value`: The value.
- `onChanged`: Called with the new value; null disables it.
- `min`: The smallest value.
- `max`: The largest value.
- `step`: The distance from one step to the next.
- `majorEvery`: How many steps there are from one number on the ruler to the next.
- `format`: Writes the value above the ruler, the numbers on it and the value for a screen reader, with their unit; null writes the number in the user's language.
- `semanticLabel`: The name for a screen reader.

API: [ClayRulerPicker](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClayRulerPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The picker is one Tab stop. Arrow keys move one step, Page Up and Page Down a major step, Home and End to the ends; the scale glides to the new value.
- **Screen readers.** The picker is a slider: its name, its value as the page writes it, such as "68 kg", and increase and decrease actions.
- **Direction and type.** In right-to-left text the values grow to the left. At 200% text the labels and the value grow. Under Reduce Motion the scale moves without overshoot.

# Ruler picker in Cyberpunk

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/cyberdeck.md) for a short range, or a rough value.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/cyberdeck.md) for a number people know and type.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Set your weight

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
    child: CyberdeckRulerPicker(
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
  const CyberdeckApp(
    home: Center(child: SetWeight()),
  ),
);
```

## Parameters

- `value`: The value, from `min` to `max`.
- `onChanged`: Called with the new value; null disables it.
- `min`: The lowest value.
- `max`: The highest value.
- `step`: The step between two marks.
- `majorEvery`: How many steps there are between two numbers.
- `format`: Writes the value, for the text above, the numbers and a screen reader; null writes only the number.
- `semanticLabel`: The name for a screen reader.

API: [CyberdeckRulerPicker](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckRulerPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The picker is one Tab stop. Arrow keys move one step, Page Up and Page Down a major step, Home and End to the ends; the scale glides to the new value.
- **Screen readers.** The picker is a slider: its name, its value as the page writes it, such as "68 kg", and increase and decrease actions.
- **Direction and type.** In right-to-left text the values grow to the left. At 200% text the labels and the value grow. Under Reduce Motion the scale moves without overshoot.

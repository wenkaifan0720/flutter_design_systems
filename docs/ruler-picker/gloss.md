# Ruler picker in Gloss

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/gloss.md) for a short range, or a rough value.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/gloss.md) for a number people know and type.

Package: [`gloss_ui`](https://pub.dev/packages/gloss_ui), added with `flutter pub add gloss_ui`. Setup, styles and palettes: [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss.md).

## Set your weight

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
      format: (kg, words) => '${words.formatDecimal(kg)} kg',
      onChanged: (kg) => setState(() => _kg = kg),
    ),
  );
}

void main() => runApp(
  const GlossApp(
    home: Center(child: SetWeight()),
  ),
);
```

## Parameters

- `value`: The value, between `min` and `max`.
- `onChanged`: Called with each new value; null disables the ruler.
- `min`: The scale's lowest value.
- `max`: The scale's highest value.
- `step`: The step between two marks.
- `majorEvery`: How many steps there are between two numbers.
- `format`: The value as text, on the ruler and for a screen reader; null shows the number.
- `semanticLabel`: The name for a screen reader.

API: [GlossRulerPicker](https://pub.dev/documentation/gloss_ui/latest/gloss_ui/GlossRulerPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The picker is one Tab stop. The arrow keys go one step, Page Up and Page Down to the next long mark, and Home and End to the ends.
- **Screen readers.** It is read as a slider, with its name and its value as your app writes it, such as "68 kg".
- **Direction and type.** In right-to-left text the values run from the right. The labels and the value grow with larger text.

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

- `value, onChanged`: The value under the indicator: 68 kg. A drag or a fling calls onChanged at each step it crosses; null turns the picker off.
- `min, max, step`: The scale: 30 to 200 kg by whole kilograms. A fling settles on a step and stops at the ends.
- `majorEvery`: How many steps from one labelled tick to the next: 10.
- `format`: How the value is written over the scale, under its long ticks and to a screen reader: '68 kg'.
- `semanticLabel`: What a screen reader calls the slider: Weight.
- `(look)`: Drawn from the slider: the scale runs in its pressed well, fine ticks cut into the floor and a figure under each long one, under a mark of the slider's jade gel; the value stands over the well in the headline's figures. Held by the keys the well lights jade from inside, as a field's does; in error it takes the danger edge, the mark turns ruby and the value takes the danger ink.

API: [GlossRulerPicker](https://pub.dev/documentation/gloss_ui/latest/gloss_ui/GlossRulerPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The picker is one Tab stop. Arrow keys move one step, Page Up and Page Down a major step, Home and End to the ends; the scale glides to the new value.
- **Screen readers.** The picker is a slider: its name, its value as the page writes it, such as "68 kg", and increase and decrease actions.
- **Direction and type.** In right-to-left text the values grow to the left. At 200% text the labels and the value grow. Under Reduce Motion the scale moves without overshoot.

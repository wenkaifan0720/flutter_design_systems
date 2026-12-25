# Ruler picker in Comic

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/comic.md) for a short range, or a rough value.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/comic.md) for a number people know and type.

Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`. Setup, styles and palettes: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md).

## Set your weight

```dart
import 'package:comic_ui/comic_ui.dart';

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
    child: ComicRulerPicker(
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
  const ComicApp(
    home: Center(child: SetWeight()),
  ),
);
```

## Parameters

- `value, onChanged`: The value under the indicator: 68 kg. A drag or a fling calls onChanged at each step it crosses; null turns the picker off.
- `min, max, step`: The scale: 30 to 200 kg by whole kilograms. A fling settles on a step and stops at the ends.
- `majorEvery`: How many steps from one labelled tick to the next: 10.
- `format`: How the value is written over the scale, under its long ticks and to a screen reader: '68 kg'.
- `semanticLabel`: What a screen reader calls the slider: Weight. An inked strip holds the scale's ticks under the slider's inked pointer; their numbers are lettered under it, as a printed ruler's are, and the value over it in the display lettering.

API: [ComicRulerPicker](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicRulerPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The picker is one Tab stop. Arrow keys move one step, Page Up and Page Down a major step, Home and End to the ends; the scale glides to the new value.
- **Screen readers.** The picker is a slider: its name, its value as the page writes it, such as "68 kg", and increase and decrease actions.
- **Direction and type.** In right-to-left text the values grow to the left. At 200% text the labels and the value grow. Under Reduce Motion the scale moves without overshoot.

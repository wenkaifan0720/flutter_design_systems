# Ruler picker in Pixel

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/pixel_art.md) for a short range, or a rough value.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/pixel_art.md) for a number people know and type.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Set your weight

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
    child: PixelRulerPicker(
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
  const PixelApp(
    home: Center(child: SetWeight()),
  ),
);
```

## Parameters

- `value`: The weight: 68.
- `onChanged`: Called as the scale moves, with each step it reaches; null turns it off.
- `min, max`: The scale's ends: 30 and 150 kg.
- `step`: The step between ticks: 1 kg.
- `majorEvery`: How many steps between numbered ticks: 10.
- `format`: How the value is written over the scale and under its numbered ticks: '68 kg'.
- `semanticLabel`: Its name, for a screen reader: Weight.

API: [PixelRulerPicker](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelRulerPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The picker is one Tab stop. Arrow keys move one step, Page Up and Page Down a major step, Home and End to the ends; the scale glides to the new value.
- **Screen readers.** The picker is a slider: its name, its value as the page writes it, such as "68 kg", and increase and decrease actions.
- **Direction and type.** In right-to-left text the values grow to the left. At 200% text the labels and the value grow. Under Reduce Motion the scale moves without overshoot.

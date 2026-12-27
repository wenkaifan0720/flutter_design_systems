# Ruler picker in IBM Carbon

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/carbon.md) for a short range, or a rough value.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/carbon.md) for a number people know and type.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Set your weight

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
    child: CarbonRulerPicker(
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
  const CarbonApp(
    home: Center(child: SetWeight()),
  ),
);
```

## Parameters

- `value, onChanged`: The value under the indicator: 68 kg. A drag or a fling calls onChanged at each step it crosses; null turns the picker off.
- `min, max, step`: The scale: 30 to 200 kg by whole kilograms. A fling settles on a step and stops at the ends.
- `majorEvery`: How many steps from one labelled tick to the next: 10.
- `format`: How the value is written over the scale, under its long ticks and to a screen reader: '68 kg'.
- `semanticLabel`: What a screen reader calls the slider: Weight. Carbon has no ruler: the scale's hairline ticks slide in a field under a 2 px mark in the slider's ink.

API: [CarbonRulerPicker](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonRulerPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The picker is one Tab stop. Arrow keys move one step, Page Up and Page Down a major step, Home and End to the ends; the scale glides to the new value.
- **Screen readers.** The picker is a slider: its name, its value as the page writes it, such as "68 kg", and increase and decrease actions.
- **Direction and type.** In right-to-left text the values grow to the left. At 200% text the labels and the value grow. Under Reduce Motion the scale moves without overshoot.

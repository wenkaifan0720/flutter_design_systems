# Ruler picker in Keycap

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/keycap.md) for a short range, or a rough value.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/keycap.md) for a number people know and type.

Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui), added with `flutter pub add keycap_ui`. Setup, styles and palettes: [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap.md).

## Set your weight

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
    child: KeycapRulerPicker(
      value: kilograms,
      min: 30,
      max: 150,
      label: 'Weight',
      valueFormat: const RawChartValueFormat(suffix: ' kg'),
      onChanged: (next) => setState(() => kilograms = next),
    ),
  );
}

void main() => runApp(
  const KeycapApp(
    home: Center(child: SetWeight()),
  ),
);
```

## Parameters

- `value`: The weight: 68.
- `onChanged`: Called as the scale moves, with each step it reaches.
- `min, max`: The scale's ends: 30 and 150 kg.
- `step`: The step the scale settles on: 1 kg.
- `majorEvery`: How many steps between numbered ticks: 10.
- `label`: Its name, over the scale: Weight.
- `valueFormat`: How the value is written: suffix ' kg'.
- `ruler`: A value picked on a ruler in the chart's well, ticks in the legend ink, the value over the scale and a slim key in the accent's cap over the middle.

API: [KeycapRulerPicker](https://pub.dev/documentation/keycap_ui/latest/keycap_ui/KeycapRulerPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The picker is one Tab stop. Arrow keys move one step, Page Up and Page Down a major step, Home and End to the ends; the scale glides to the new value.
- **Screen readers.** The picker is a slider: its name, its value as the page writes it, such as "68 kg", and increase and decrease actions.
- **Direction and type.** In right-to-left text the values grow to the left. At 200% text the labels and the value grow. Under Reduce Motion the scale moves without overshoot.

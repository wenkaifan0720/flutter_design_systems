# Ruler picker in Material 3 Expressive

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/material_expressive.md) for a short range, or a rough value.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/material_expressive.md) for a number people know and type.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Set your weight

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
    child: ExpressiveRulerPicker(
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
  const ExpressiveApp(
    home: Center(child: SetWeight()),
  ),
);
```

## Parameters

- `value`: The value.
- `onChanged`: Called with the new value; null disables it.
- `min`: The least value.
- `max`: The highest value.
- `step`: The distance from one step to the next.
- `majorEvery`: How many steps there are from one number on the ruler to the next.
- `label`: The label above the value.
- `valueFormat`: How the value is written, such as with a unit; null writes only the number.

API: [ExpressiveRulerPicker](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveRulerPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The picker is one Tab stop. Arrow keys move one step, Page Up and Page Down a major step, Home and End to the ends; the scale glides to the new value.
- **Screen readers.** The picker is a slider: its name, its value as the page writes it, such as "68 kg", and increase and decrease actions.
- **Direction and type.** In right-to-left text the values grow to the left. At 200% text the labels and the value grow. Under Reduce Motion the scale moves without overshoot.

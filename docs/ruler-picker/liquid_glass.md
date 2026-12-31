# Ruler picker in Liquid Glass

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/liquid_glass.md) for a short range, or a rough value.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/liquid_glass.md) for a number people know and type.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Set your weight

In Liquid Glass it stops where a pull or a throw leaves it, as the scale in Photos does, and Page Up and Page Down go a tenth of the way.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class SetWeight extends StatefulWidget {
  const SetWeight({super.key});

  @override
  State<SetWeight> createState() => _SetWeightState();
}

class _SetWeightState extends State<SetWeight> {
  double kg = 68;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('${kg.round()} kg'),
        const SizedBox(height: 12),
        GlassRulerPicker(
          semanticLabel: 'Weight',
          semanticFormatterCallback: (kg) => '${kg.round()} kg',
          min: 30,
          max: 200,
          interval: 1,
          value: kg,
          onChanged: (next) => setState(() => kg = next),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: SetWeight()),
  ),
);
```

## Parameters

- `value`: The value under the fixed place, from `min` to `max`.
- `onChanged`: Called as the scale slides, by a finger, a mouse, a wheel or a throw, and for keys and screen readers.
- `min`: The lowest value.
- `max`: The highest value.
- `interval`: How far apart two marks are, in the ruler's values; a fortieth of the way when null, as the 41 marks of Photos' scale.
- `majorEvery`: Every how many marks one is darker, counted from `min`.
- `step`: How far an arrow key or a screen reader goes at once; `interval` when null.
- `origin`: A value marked with a dot beside the scale, as Photos marks no turn at all; shown while the lit mark is another.
- `axis`: Which way the scale runs.
- `semanticLabel`: The name for a screen reader.
- `semanticFormatterCallback`: What a screen reader hears for a value; the last `step` passed, written with as many decimals as `step` has, when null.

API: [GlassRulerPicker](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassRulerPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The picker is one Tab stop. Arrow keys move one step, Page Up and Page Down a major step, Home and End to the ends; the scale glides to the new value.
- **Screen readers.** The picker is a slider: its name, its value as the page writes it, such as "68 kg", and increase and decrease actions.
- **Direction and type.** In right-to-left text the values grow to the left. At 200% text the labels and the value grow. Under Reduce Motion the scale moves without overshoot.

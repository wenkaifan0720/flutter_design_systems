# Number field in Liquid Glass

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/liquid_glass.md) when a rough value will do.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/liquid_glass.md) for a value people look for on a scale, such as a weight.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/liquid_glass.md) for digits that are not an amount, such as a phone number.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Choose a quantity

The field is the one Tab stop: Up and Down step it, and Enter takes a number that is typed. The stepper beside it is for a finger or a mouse.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class CountCopies extends StatefulWidget {
  const CountCopies({super.key});

  @override
  State<CountCopies> createState() => _CountCopiesState();
}

class _CountCopiesState extends State<CountCopies> {
  int copies = 2;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlassNumberField(
          label: const Text('Copies'),
          min: 1,
          max: 9,
          value: copies.toDouble(),
          onChanged: (value) =>
              setState(() => copies = value?.round() ?? copies),
        ),
        const SizedBox(height: 12),
        Text('Copies: $copies'),
      ],
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: CountCopies()),
  ),
);
```

## Parameters

- `value`: The number shown; null while the field is empty.
- `onChanged`: Called with the number as it is taken: on Enter, when the field is left, or on a step; null when it is emptied.
- `label`: What the number is, in front of it.
- `min, max`: The least and the greatest number.
- `step`: How far a step goes; one by default.
- `fractionDigits`: The decimals a typed number keeps.
- `width`: How wide the field is, without the stepper; as wide as its widest number when null.
- `semanticLabel`: What a screen reader calls it; the label's words when null.

API: [GlassNumberField](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassNumberField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the control. Depending on the look, use its increase and decrease actions or the Up and Down arrows on the value.
- **Screen readers.** Read the current quantity and the names of its adjustment controls. The total below the field also reports the number of copies.
- **Direction and type.** The adjustment controls follow the look’s reading order. Try a phone’s width with larger type to inspect the number and its neighbours.

# Number field in Liquid Glass

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/liquid_glass.md) when a rough value will do.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/liquid_glass.md) for a value people look for on a scale, such as a weight.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/liquid_glass.md) for digits that are not an amount, such as a phone number.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Choose a quantity

Type in the field, or use the stepper beside it with a finger or a mouse. Only the field is a Tab stop.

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
- `onChanged`: Called with the number as it is taken (Enter, the field left, a step), or null when the field is emptied.
- `label`: What the number is, in front of it, as "Guests".
- `min`: The least number; null for none.
- `max`: The greatest number; null for none.
- `step`: How far a step goes: to the next multiple of it, counted from `min` or 0.
- `fractionDigits`: The decimals a typed number keeps; as many as `step` and `min` have when null.
- `width`: How wide the field is, without the stepper.
- `semanticLabel`: The name for a screen reader.

API: [GlassNumberField](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassNumberField-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the field is one Tab stop; in the others its buttons are stops too. Up and Down change the number by a step. In most design systems Page Up and Page Down change it by a larger one.
- **Screen readers.** It is read with its label and its number, which a screen reader can raise and lower.
- **Direction and type.** The number is written with the digits and signs of the reader’s language.

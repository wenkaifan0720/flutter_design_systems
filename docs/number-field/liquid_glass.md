# Number field in Liquid Glass

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/liquid_glass.md) when a rough value will do.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/liquid_glass.md) for a value people look for on a scale, such as a weight.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/liquid_glass.md) for digits that are not an amount, such as a phone number.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Choose a quantity

iOS sets a number with a stepper beside its value; the arrow keys step it too.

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
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Text('Copies: $copies'),
            GlassStepper(
              semanticLabel: 'Copies',
              min: 1,
              max: 9,
              value: copies.toDouble(),
              onChanged: (value) => setState(() => copies = value.round()),
            ),
          ],
        ),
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

- `value`: Where it stands, from `min` to `max`.
- `onChanged`: Called with the new value.
- `min`: The least value.
- `max`: The greatest value.
- `step`: How far one press goes.
- `semanticLabel`: What a screen reader calls it.
- `semanticFormatterCallback`: How a screen reader says a value; the number when null.

API: [GlassStepper](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassStepper-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the control. Depending on the look, use its increase and decrease actions or the Up and Down arrows on the value.
- **Screen readers.** Read the current quantity and the names of its adjustment controls. The total below the field also reports the number of copies.
- **Direction and type.** The adjustment controls follow the look’s reading order. Try a phone’s width with larger type to inspect the number and its neighbours.

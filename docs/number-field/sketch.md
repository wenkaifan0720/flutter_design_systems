# Number field in Sketch

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/sketch.md) when a rough value will do.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/sketch.md) for a value people look for on a scale, such as a weight.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/sketch.md) for digits that are not an amount, such as a phone number.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Choose a quantity

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
        SketchNumberField(
          semanticLabel: 'Copies',
          min: 1,
          max: 9,
          value: copies.toDouble(),
          onChanged: (value) {
            if (value != null) setState(() => copies = value.round());
          },
        ),
        const SizedBox(height: 12),
        Text('Copies: $copies'),
      ],
    ),
  );
}

void main() => runApp(
  const SketchApp(
    home: Center(child: CountCopies()),
  ),
);
```

## Parameters

- `value`: The number; null if it is empty.
- `onChanged`: Called with the new number, or with null when it is cleared; null disables the field.
- `min`: The smallest number.
- `max`: The largest number.
- `step`: How much a button or an arrow key changes it.
- `fractionDigits`: The number of decimals; null shows as many as `step` needs.
- `labelText`: The label above it.
- `helperText`: The help text under it.
- `errorText`: The error text under it.
- `semanticLabel`: The name for a screen reader; null uses `labelText`.
- `focusNode`: The focus node; null creates one.

API: [SketchNumberField](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchNumberField-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the field is one Tab stop; in the others its buttons are stops too. Up and Down change the number by a step. In most design systems Page Up and Page Down change it by a larger one.
- **Screen readers.** It is read with its label and its number, which a screen reader can raise and lower.
- **Direction and type.** The number is written with the digits and signs of the reader’s language.

# Number field in Frosted Glass

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/frosted.md) when a rough value will do.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/frosted.md) for a value people look for on a scale, such as a weight.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/frosted.md) for digits that are not an amount, such as a phone number.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Choose a quantity

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        FrostedNumberField(
          labelText: 'Copies',
          min: 1,
          step: 1,
          max: 9,
          value: copies,
          onChanged: (value) => setState(() => copies = value),
        ),
        const SizedBox(height: 12),
        Text('Copies: $copies'),
      ],
    ),
  );
}

void main() => runApp(
  const FrostedApp(
    home: Center(child: CountCopies()),
  ),
);
```

## Parameters

- `labelText`: Identifies the quantity being adjusted.
- `min`: Smallest quantity allowed.
- `max`: Largest quantity allowed.
- `value`: Current number of copies.
- `onChanged`: Keeps the field and the total in sync.

API: [FrostedNumberField](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedNumberField-class.html)

## Shared behaviour

- **Keyboard and focus.** The field is one Tab stop. Up and Down change the number by a step. In most design systems Page Up and Page Down change it by a larger one.
- **Screen readers.** It is read with its label and its number, which a screen reader can raise and lower.
- **Direction and type.** The number is written with the digits and signs of the reader’s language.

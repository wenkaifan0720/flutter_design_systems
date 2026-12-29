# Number field in Cyberpunk

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/cyberdeck.md) when a rough value will do.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/cyberdeck.md) for a value people look for on a scale, such as a weight.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/cyberdeck.md) for digits that are not an amount, such as a phone number.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Choose a quantity

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckNumberField(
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
  const CyberdeckApp(
    home: Center(child: CountCopies()),
  ),
);
```

## Parameters

- `value`: Current numeric value.
- `onChanged`: Called with the updated number; null disables the field.
- `min`: Optional lower bound.
- `max`: Optional upper bound.
- `step`: Step delta per button press or arrow key.
- `fractionDigits`: Decimal digits to display.
- `labelText`: Optional label above the stepper.
- `semanticLabel`: Screen-reader label.
- `style`: Overrides, over `CyberdeckThemeData.textFieldStyle`.

API: [CyberdeckNumberField](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckNumberField-class.html)

## Shared behaviour

- **Keyboard and focus.** The field is one Tab stop. Up and Down change the number by a step. In most design systems Page Up and Page Down change it by a larger one.
- **Screen readers.** It is read with its label and its number, which a screen reader can raise and lower.
- **Direction and type.** The number is written with the digits and signs of the reader’s language.

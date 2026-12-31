# Number field in Pixel

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/pixel_art.md) when a rough value will do.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/pixel_art.md) for a value people look for on a scale, such as a weight.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/pixel_art.md) for digits that are not an amount, such as a phone number.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Choose a quantity

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelNumberField(
          semanticLabel: 'Copies',
          min: 1,
          max: 9,
          value: copies.toDouble(),
          onChanged: (value) {
            if (value != null) setState(() => copies = value.round());
          },
        ),
        const PixelGapY(6),
        PixelText('Copies: $copies'),
      ],
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: CountCopies()),
  ),
);
```

## Parameters

- `semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `min`: The lowest number; no limit when null.
- `max`: The highest number; no limit when null.
- `value`: The number; null for none.
- `onChanged`: Called with the new number, or with null when the field is cleared; null disables it.
- `step`: How much a button or an arrow key changes the number.

API: [PixelNumberField](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelNumberField-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the field is one Tab stop; in the others its buttons are stops too. Up and Down change the number by a step. In most design systems Page Up and Page Down change it by a larger one.
- **Screen readers.** It is read with its label and its number, which a screen reader can raise and lower.
- **Direction and type.** The number is written with the digits and signs of the reader’s language.

# Number field in Hologram

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/hologram.md) when a rough value will do.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/hologram.md) for a value people look for on a scale, such as a weight.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/hologram.md) for digits that are not an amount, such as a phone number.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Choose a quantity

The up and down arrows step the number; Page Up and Page Down take bigger steps.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        HologramNumberField(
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
  const HologramApp(
    home: Center(child: CountCopies()),
  ),
);
```

## Parameters

- `value`: The number; null when the field is empty.
- `onChanged`: Called with the new number; null disables it.
- `min`: The smallest number.
- `max`: The largest number.
- `step`: How much the buttons and the arrow keys change it.
- `semanticLabel`: The name for a screen reader.
- `style`: The style of the buttons, over `HologramThemeData.numberFieldStyle`.

API: [HologramNumberField](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramNumberField-class.html)

## Shared behaviour

- **Keyboard and focus.** The field is one Tab stop. Up and Down change the number by a step. In most design systems Page Up and Page Down change it by a larger one.
- **Screen readers.** It is read with its label and its number, which a screen reader can raise and lower.
- **Direction and type.** The number is written with the digits and signs of the reader’s language.

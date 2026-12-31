# Number field in Civic

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/civic.md) when a rough value will do.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/civic.md) for a value people look for on a scale, such as a weight.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/civic.md) for digits that are not an amount, such as a phone number.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Choose a quantity

Type the number, or use the up and down arrows while the box has the focus.

```dart
import 'package:civic_ui/civic_ui.dart';

class CountCopies extends StatefulWidget {
  const CountCopies({super.key});
  @override
  State<CountCopies> createState() => _CountCopiesState();
}

class _CountCopiesState extends State<CountCopies> {
  double? copies = 2;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      CivicNumberField(
        labelText: 'Copies',
        value: copies,
        min: 1,
        max: 10,
        onChanged: (next) => setState(() => copies = next),
      ),
      Text(copies == null ? 'No copies' : 'Copies: ${copies!.round()}'),
    ],
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: CountCopies()),
  ),
);
```

## Parameters

- `value`: The number; null for none.
- `onChanged`: Called with the new number, or null when the field is emptied; null disables it.
- `min`: The lowest number; no limit when null.
- `max`: The highest number; no limit when null.
- `step`: How much a button or an arrow key changes the number.
- `labelText`: The label.
- `widthInCharacters`: The width of the field, in digits.

API: [CivicNumberField](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicNumberField-class.html)

## Shared behaviour

- **Keyboard and focus.** The field is one Tab stop. Up and Down change the number by a step. In most design systems Page Up and Page Down change it by a larger one.
- **Screen readers.** It is read with its label and its number, which a screen reader can raise and lower.
- **Direction and type.** The number is written with the digits and signs of the reader’s language.

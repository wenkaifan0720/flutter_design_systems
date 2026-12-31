# Number field: `ComicNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`ComicSlider`](slider.md) when a rough value will do.
- [`ComicRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`ComicTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`ComicNumberField(…)`

- `required int value`: The number.
- `ValueChanged<int>? onChanged`: Called with the new number; null disables it.
- `String? errorText`: The error text under it; null when there is no error.
- `int? min`: The lowest number; null for no limit.
- `int? max`: The highest number; null for no limit.
- `int step = 1`: How much a button changes it.
- `String Function(int)? format`: Writes the number; when null, as a number in the app's language.
- `String? unit`: The unit after the number.
- `String? helperText`: The help text under it.
- `String? lessLabel`: The name for a screen reader of the button for less; in the app's language when null.
- `String? moreLabel`: The name for a screen reader of the button for more; in the app's language when null.

Has to be true: `step > 0`.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ComicNumberField(
          unit: 'Copies',
          min: 1,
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
```

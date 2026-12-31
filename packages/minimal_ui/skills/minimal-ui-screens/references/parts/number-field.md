# Number field: `MinimalNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`MinimalSlider`](slider.md) when a rough value will do.
- [`MinimalRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`MinimalTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`MinimalNumberField(…)`

- `required int value`: The number.
- `required int min`: The lowest number.
- `required int max`: The highest number.
- `int step = 1`: How much a press changes it.
- `ValueChanged<int>? onChanged`: Called with the new number; null disables it.
- `String? labelText`: What it counts, which a screen reader reads with the buttons.
- `String Function(int)? format`: The text of a number, such as `3×`; null shows only the number.
- `String? unit`: The unit after the number, such as `pages`.
- `String? errorText`: The error text under it.
- `bool invalid = false`: Whether the number is wrong: the border is red, without an error text.

Has to be true: `min <= max`; `value >= min && value <= max`; `step > 0`.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalNumberField(
          labelText: 'Copies',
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

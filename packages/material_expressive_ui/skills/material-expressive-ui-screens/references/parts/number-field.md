# Number field: `ExpressiveNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`ExpressiveSlider`](slider.md) when a rough value will do.
- [`ExpressiveRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`ExpressiveTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`ExpressiveNumberField(…)`

- `required int value`: The number.
- `required ValueChanged<int>? onChanged`: Called with the new number; null disables it.
- `int min = 0`: The lowest number.
- `int max = 99`: The highest number.
- `int step = 1`: How much a press changes it.
- `String? labelText`: The name for a screen reader; "Quantity" when null.
- `String Function(int)? format`: Writes the number, such as with a unit; null writes only the number.
- `String? errorText`: The error text under it; null when there is no error.

Has to be true: `min <= max`; `step > 0`.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveNumberField(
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

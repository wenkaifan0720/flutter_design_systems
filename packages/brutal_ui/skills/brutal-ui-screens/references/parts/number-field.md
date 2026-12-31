# Number field: `BrutalStepper`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`BrutalSlider`](slider.md) when a rough value will do.
- [`BrutalRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`BrutalTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`BrutalStepper(…)`

- `required int value`: The number.
- `required ValueChanged<int>? onChanged`: Called with the new number; null disables it.
- `int min = 0`: The least number.
- `int max = 99`: The greatest number.
- `String? semanticLabel`: The name for a screen reader, such as "Standing tickets".
- `String? errorText`: The error text below it, with red borders.

Has to be true: `min <= max`; `value >= min && value <= max`.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        BrutalStepper(
          semanticLabel: 'Copies',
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

# Number field: `GlossStepper`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`GlossSlider`](slider.md) when a rough value will do.
- [`GlossRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`GlossTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`GlossStepper(…)`

- `String? errorText`: The error text below the stepper.
- `required int value`: The count.
- `required ValueChanged<int>? onChanged`: Called with the next number; null disables the stepper.
- `int min = 0`: The least count.
- `int max = 99`: The most count.
- `int step = 1`: How much one press changes it.
- `String? semanticLabel`: The name for a screen reader.
- `String Function(int)? format`: The number with its unit ("4 servings"); null shows the number alone.
- `FocusNode? focusNode`: The focus node; null creates one.

Has to be true: `min <= max`; `step > 0`.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
        GlossStepper(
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

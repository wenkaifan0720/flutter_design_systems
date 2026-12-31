# Number field: `FrostedNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`FrostedSlider`](slider.md) when a rough value will do.
- [`FrostedRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`FrostedTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`FrostedNumberField(…)`

- `required int value`: The number.
- `required ValueChanged<int>? onChanged`: Called with the new number; null disables it.
- `String? labelText`: Its name for a screen reader.
- `Widget? label`: The label as a widget, whose text a screen reader reads when there is no `labelText`.
- `int step = 10`: How much one press changes the number.
- `int min = 0`: The lowest number.
- `int? max`: The highest number; null for no limit.
- `Widget? note`: The text below it, as "a month".
- `String Function(int)? unit`: The text after the number, as "person" or "people"; null for none.
- `bool money = false`: Whether it is an amount of money, with the currency sign before it.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.
- `String? errorText`: The error message below it; null for none.

Has to be true: `labelText != null || label != null`; `step > 0`; `max == null || max >= min`; `value >= min && (max == null || value <= max)`.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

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
```

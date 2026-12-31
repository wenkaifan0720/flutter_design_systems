# Number field: `NeumorphicNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`NeumorphicSlider`](slider.md) when a rough value will do.
- [`NeumorphicRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`NeumorphicTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`NeumorphicNumberField(…)`

- `required double? value`: The number; null if it is empty.
- `required ValueChanged<double?>? onChanged`: Called with the new number, or with null when it is cleared; null disables the field.
- `double? min`: The smallest number; null sets no limit.
- `double? max`: The largest number; null sets no limit.
- `double step = 1`: How much a button or an arrow key changes it.
- `Widget? unit`: The unit after the number.
- `String? helperText`: The help text under it.
- `String? labelText`: The name for a screen reader; it doesn't show.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? errorText`: The error text under it.

Has to be true: `step > 0`; `min == null || max == null || min <= max`.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class CountCopies extends StatefulWidget {
  const CountCopies({super.key});

  @override
  State<CountCopies> createState() => _CountCopiesState();
}

class _CountCopiesState extends State<CountCopies> {
  double? copies = 2;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        NeumorphicNumberField(
          labelText: 'Copies',
          min: 1,
          max: 9,
          value: copies,
          onChanged: (value) => setState(() => copies = value),
        ),
        const SizedBox(height: 12),
        Text(
          copies == null ? 'Choose a quantity' : 'Copies: ${copies!.toInt()}',
        ),
      ],
    ),
  );
}
```

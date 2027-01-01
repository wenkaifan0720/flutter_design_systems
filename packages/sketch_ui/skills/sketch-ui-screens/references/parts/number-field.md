# Number field: `SketchNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`SketchSlider`](slider.md) when a rough value will do.
- [`SketchRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.

## How it is made

`SketchNumberField(…)`

- `required double? value`: The number; null if it is empty.
- `required ValueChanged<double?>? onChanged`: Called with the new number, or with null when it is cleared; null disables the field.
- `double? min`: The smallest number.
- `double? max`: The largest number.
- `double step = 1`: How much a button or an arrow key changes it.
- `int? fractionDigits`: The number of decimals; null shows as many as `step` needs.
- `String? labelText`: The label above it.
- `Widget? label`: A widget in place of `labelText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: A widget in place of `helperText`.
- `String? errorText`: The error text under it.
- `Widget? error`: A widget in place of `errorText`.
- `String? semanticLabel`: The name for a screen reader; null uses `labelText`.
- `FocusNode? focusNode`: The focus node; null creates one.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
        SketchNumberField(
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
```

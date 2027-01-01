# Number field: `TermNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`TermSlider`](slider.md) when a rough value will do.
- [`TermRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.

## How it is made

`TermNumberField(…)`

- `required int value`: The number.
- `required ValueChanged<int>? onChanged`: Called with the new number; null disables it.
- `required String semanticLabel`: The name for a screen reader.
- `int min = 0`: The least number.
- `int max = 99`: The greatest number.
- `int step = 1`: How much a button or an arrow key changes it.
- `String? unit`: The unit after the number, such as "GB".
- `String? errorText`: The error text under it.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
        TermNumberField(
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

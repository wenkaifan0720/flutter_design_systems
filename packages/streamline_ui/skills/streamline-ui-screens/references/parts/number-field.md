# Number field: `StreamlineNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`StreamlineSlider`](slider.md) when a rough value will do.
- [`StreamlineRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.

## How it is made

`StreamlineNumberField(…)`

- `required double? value`: The number; null when it is empty.
- `required ValueChanged<double?>? onChanged`: Called with the new number, or with null when it is cleared; null disables the field.
- `double? min`: The least number.
- `double? max`: The largest number.
- `double step = 1`: How much a button or an arrow key changes it.
- `double? pageStep`: How much Page Up and Page Down change it.
- `int? fractionDigits`: The number of decimals; null shows as many as `step` needs.
- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? label`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.
- `String Function(double)? semanticFormatterCallback`: Writes the number for a screen reader.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
        StreamlineNumberField(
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

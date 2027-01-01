# Number field: `ClayNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`ClaySlider`](slider.md) when a rough value will do.
- [`ClayRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.

## How it is made

`ClayNumberField(…)`

- `required double? value`: The number; null if it is empty.
- `required ValueChanged<double?>? onChanged`: Called with the new number, or with null when it is cleared; null disables the field.
- `double? min`: The smallest number; null sets no limit.
- `double? max`: The largest number; null sets no limit.
- `double step = 1`: How much a button or an arrow key changes it.
- `int fractionDigits = 0`: The number of decimals.
- `double width = 96`: The width of the field between the two buttons.
- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: The name for a screen reader.
- `String? errorText`: The error text under it.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ClayNumberField(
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

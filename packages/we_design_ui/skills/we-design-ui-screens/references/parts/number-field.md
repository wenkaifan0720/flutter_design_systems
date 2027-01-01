# Number field: `WeNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`WeSlider`](slider.md) when a rough value will do.
- [`WeRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.

## How it is made

`WeNumberField(…)`

- `required double? value`: The number; null when the field is empty.
- `required ValueChanged<double?>? onChanged`: Called with the new number; null disables it.
- `double? min`: The lowest value.
- `double? max`: The highest value.
- `double step = 1`: How much a button and an arrow key change it.
- `double? pageStep`: How much Page Up and Page Down change it; ten times `step` when null.
- `int? fractionDigits`: The number of digits after the decimal point; those of `step` when null.
- `String? suffixText`: The unit after the number, such as "km".
- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? labelText`: The label.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `bool required = false`: Whether it must be filled in.
- `String? semanticLabel`: The name for a screen reader; `labelText` when null.
- `String Function(double)? semanticFormatterCallback`: What a screen reader says for a number, such as "3 copies".

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        WeNumberField(
          labelText: 'Copies',
          min: 1,
          max: 9,
          value: copies.toDouble(),
          onChanged: (value) {
            if (value != null) setState(() => copies = value.round());
          },
        ),
        const SizedBox(height: 12),
        Text(copies == 1 ? 'One copy' : '$copies copies'),
      ],
    ),
  );
}
```

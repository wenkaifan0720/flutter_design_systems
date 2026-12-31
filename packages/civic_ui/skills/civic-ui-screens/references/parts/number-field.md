# Number field: `CivicNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`CivicSlider`](slider.md) when a rough value will do.
- [`CivicRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`CivicTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`CivicNumberField(…)`

- `required double? value`: The number; null for none.
- `required ValueChanged<double?>? onChanged`: Called with the new number, or null when the field is emptied; null disables it.
- `double? min`: The lowest number; no limit when null.
- `double? max`: The highest number; no limit when null.
- `double step = 1`: How much a button or an arrow key changes the number.
- `int? fractionDigits`: How many decimals a typed number keeps; as many as `step` has when null.
- `String? labelText`: The label.
- `String? helperText`: The help text under the label, such as the limits.
- `String? errorText`: The error text; null when there is no error.
- `int widthInCharacters = 5`: The width of the field, in digits.
- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `step > 0`.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:civic_ui/civic_ui.dart';

class CountCopies extends StatefulWidget {
  const CountCopies({super.key});
  @override
  State<CountCopies> createState() => _CountCopiesState();
}

class _CountCopiesState extends State<CountCopies> {
  double? copies = 2;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      CivicNumberField(
        labelText: 'Copies',
        value: copies,
        min: 1,
        max: 10,
        onChanged: (next) => setState(() => copies = next),
      ),
      Text(copies == null ? 'No copies' : 'Copies: ${copies!.round()}'),
    ],
  );
}
```

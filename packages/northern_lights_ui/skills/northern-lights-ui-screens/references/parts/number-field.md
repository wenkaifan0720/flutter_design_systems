# Number field: `AuroraNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`AuroraSlider`](slider.md) when a rough value will do.
- [`AuroraRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.

## How it is made

`AuroraNumberField(…)`

- `required double? value`: The number; null while the field is empty.
- `required ValueChanged<double?>? onChanged`: Called with the new number; null disables it.
- `double? min`: The lowest number.
- `double? max`: The highest number.
- `double step = 1`: How much a button or an arrow key changes it.
- `double? pageStep`: How much Page Up and Page Down change it; null is ten `step`s.
- `int? fractionDigits`: The number of decimals; null takes as many as `step` has.
- `String? suffixText`: What is after the number, such as "km".
- `TextEditingController? controller`: The text controller; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `bool required = false`: Whether it has to be filled in.
- `String? semanticLabel`: The name for a screen reader, if there is no `labelText`.
- `String Function(double)? semanticFormatterCallback`: What a screen reader reads for a number, such as "3 copies".

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
        AuroraNumberField(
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

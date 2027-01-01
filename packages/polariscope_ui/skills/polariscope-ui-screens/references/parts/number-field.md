# Number field: `PolariscopeNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`PolariscopeSlider`](slider.md) when a rough value will do.
- [`PolariscopeRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.

## How it is made

`PolariscopeNumberField(…)`

- `required double? value`: The number; null while the field is empty.
- `required ValueChanged<double?>? onChanged`: Called with the new number, or null when the field is cleared; null disables it.
- `double? min`: The lowest number.
- `double? max`: The highest number.
- `double step = 1`: How much a button or an arrow key changes it.
- `double? pageStep`: How much Page Up and Page Down change it; ten times `step` when null.
- `int? fractionDigits`: The most decimals of a number; as many as `step` has when null.
- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? label`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it; null when there is no error.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.
- `String Function(double)? semanticFormatterCallback`: Writes a number for a screen reader.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopeNumberField(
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

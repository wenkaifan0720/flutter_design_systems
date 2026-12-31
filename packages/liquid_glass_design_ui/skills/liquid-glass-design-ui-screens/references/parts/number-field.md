# Number field: `GlassNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`GlassSlider`](slider.md) when a rough value will do.
- [`GlassRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`GlassTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`GlassNumberField(…)`

- `required double? value`: The number shown; null while the field is empty.
- `required ValueChanged<double?>? onChanged`: Called with the number as it is taken (Enter, the field left, a step), or null when the field is emptied.
- `Widget? label`: What the number is, in front of it, as "Guests".
- `double? width`: How wide the field is, without the stepper.
- `double? min`: The least number; null for none.
- `double? max`: The greatest number; null for none.
- `double step = 1`: How far a step goes: to the next multiple of it, counted from `min` or 0.
- `double? pageStep`: How far Page Up and Page Down go; ten steps when null.
- `int? fractionDigits`: The decimals a typed number keeps; as many as `step` and `min` have when null.
- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? hintText`: Shown while it is empty, in a faint grey.
- `GlassTextFieldStyle? fieldStyle`: The field's look: with a Mac's sizes a white box with a line (`GlassTextFieldStyle.bordered`), elsewhere a grey capsule (`GlassTextFieldStyle.filled`), when null.
- `String? semanticLabel`: The name for a screen reader.
- `String Function(double)? semanticFormatterCallback`: How a screen reader says the numbers a step goes to ("3 guests"); the number when null.
- `String? errorText`: What is wrong with the number, in words under it, or null.
- `Brightness? brightness`: Light or dark; null follows the platform.

Has to be true: `step > 0`; `min == null || max == null || min <= max`.

## Its pieces

`GlassTextFieldStyle`: `filled`, `bordered`, `glass`, `plain`

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassNumberField(
          label: const Text('Copies'),
          min: 1,
          max: 9,
          value: copies.toDouble(),
          onChanged: (value) =>
              setState(() => copies = value?.round() ?? copies),
        ),
        const SizedBox(height: 12),
        Text('Copies: $copies'),
      ],
    ),
  );
}
```

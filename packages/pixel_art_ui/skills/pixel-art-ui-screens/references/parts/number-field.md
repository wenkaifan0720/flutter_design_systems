# Number field: `PixelNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`PixelSlider`](slider.md) when a rough value will do.
- [`PixelRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.

## How it is made

`PixelNumberField(…)`

- `required double? value`: The number; null for none.
- `required ValueChanged<double?>? onChanged`: Called with the new number, or with null when the field is cleared; null disables it.
- `double? min`: The lowest number; no limit when null.
- `double? max`: The highest number; no limit when null.
- `double step = 1`: How much a button or an arrow key changes the number.
- `double? pageStep`: How much Page Up and Page Down change it; ten times `step` when null.
- `int? fractionDigits`: How many decimals a typed number keeps; as many as `step` has when null.
- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? labelText`: The label.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `String Function(double)? semanticFormatterCallback`: Writes the number for a screen reader, such as "3 copies"; null reads only the number.

Used with it: [`PixelGapY`](page.md), [`PixelText`](drawn-in-pixels.md).

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelNumberField(
          semanticLabel: 'Copies',
          min: 1,
          max: 9,
          value: copies.toDouble(),
          onChanged: (value) {
            if (value != null) setState(() => copies = value.round());
          },
        ),
        const PixelGapY(6),
        PixelText('Copies: $copies'),
      ],
    ),
  );
}
```

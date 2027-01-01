# Number field: `CyberdeckNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`CyberdeckSlider`](slider.md) when a rough value will do.
- [`CyberdeckRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.

## How it is made

`CyberdeckNumberField(…)`

- `required double? value`: The number; null for none.
- `required ValueChanged<double?>? onChanged`: Called with the new number; null disables it.
- `double? min`: The lowest number.
- `double? max`: The highest number.
- `double step = 1`: The step of the buttons and the arrow keys.
- `int? fractionDigits`: How many digits there are after the decimal point.
- `String? labelText`: The label above it.
- `Widget? label`: A widget above it, in place of `labelText`.
- `String? semanticLabel`: The name for a screen reader.
- `String? errorText`: The error text under it.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckNumberField(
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

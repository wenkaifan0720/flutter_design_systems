# Number field: `KeycapStepper`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`KeycapSlider`](slider.md) when a rough value will do.
- [`KeycapRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.

## How it is made

`KeycapStepper(…)`

- `required double? value`: The number; null if it is empty.
- `required ValueChanged<double?>? onChanged`: Called with the new number; null disables it.
- `double? min`: The smallest number; null sets no limit.
- `double? max`: The largest number; null sets no limit.
- `double step = 1`: How much a button changes it.
- `int? fractionDigits`: The number of decimals; null shows none if `step` is a whole number.
- `String? semanticLabel`: The name for a screen reader.
- `String? unit`: A unit after the number, such as "min".
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? errorText`: The error text under it.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
        KeycapStepper(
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

# Number field: `CarbonNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`CarbonSlider`](slider.md) when a rough value will do.
- [`CarbonRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`CarbonMoneyField`](money-field.md) for an amount in a currency.

## How it is made

`CarbonNumberField(…)`

- `required double? value`: The number; null while the field is empty.
- `required ValueChanged<double?>? onChanged`: Called with the new number; null disables it.
- `double? min`: The lowest number; null for no limit.
- `double? max`: The highest number; null for no limit.
- `double step = 1`: How much a button changes the number.
- `int? fractionDigits`: How many digits it shows after the decimal point.
- `String? labelText`: The label above it.
- `Widget? label`: The label above it, in place of `labelText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: The help text under it, in place of `helperText`.
- `String? errorText`: The error text under it.
- `Widget? error`: The error text under it, in place of `errorText`.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `FocusNode? focusNode`: The focus node; null creates one.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonNumberField(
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

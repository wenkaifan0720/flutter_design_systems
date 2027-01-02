# Number field: `MacOs9NumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`MacOs9Slider`](slider.md) when a rough value will do.
- [`MacOs9RulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`MacOs9MoneyField`](money-field.md) for an amount in a currency.

## How it is made

`MacOs9NumberField(…)`

- `required double? value`: The number; null for none.
- `required ValueChanged<double?>? onChanged`: Called with the new number, or with null when the field is cleared; null disables it.
- `double? min`: The lowest number; no limit when null.
- `double? max`: The highest number; no limit when null.
- `double step = 1`: How much an arrow or an arrow key changes the number.
- `double? pageStep`: How much Page Up and Page Down change it; ten times `step` when null.
- `int? fractionDigits`: How many decimals a typed number keeps; as many as `step` has when null.
- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? labelText`: The label above it.
- `String? helperText`: A note under it that helps.
- `String? errorText`: What is wrong, in place of `helperText`.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `String Function(double)? semanticFormatterCallback`: Writes the number for a screen reader, such as "3 copies"; null reads only the number.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
        MacOs9NumberField(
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

# Number field: `LacquerNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`LacquerSlider`](slider.md) when a rough value will do.
- [`LacquerRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.

## How it is made

`LacquerNumberField(…)`

- `required double? value`: The number; null when there is none yet.
- `required ValueChanged<double?>? onChanged`: Called with the new number; null disables it.
- `double? min`: The lowest number; null has no limit.
- `double? max`: The highest number; null has no limit.
- `double step = 1`: How much a button or an arrow key changes it.
- `int fractionDigits = 0`: How many decimals it keeps.
- `double width = 96`: The width of the field between the buttons.
- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: The name for a screen reader.
- `String? errorText`: The error text under it; null when there is no error.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerNumberField(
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

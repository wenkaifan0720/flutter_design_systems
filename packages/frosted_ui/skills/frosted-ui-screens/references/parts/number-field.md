# Number field: `FrostedNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`FrostedSlider`](slider.md) when a rough value will do.
- [`FrostedRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`FrostedTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`FrostedNumberField(…)`

- `required int value`: Current number of copies.
- `required ValueChanged<int>? onChanged`: Keeps the field and the total in sync.
- `String? labelText`: Identifies the quantity being adjusted.
- `Widget? label`: `labelText` as a widget of the app's own, drawn in its place in the label's type and text colour; `labelText` (or a `Text`'s words) is the name a screen reader hears.
- `int step = 10`: How far one press moves the value.
- `int min = 0`: Smallest quantity allowed.
- `int? max`: Largest quantity allowed.
- `Widget? note`: The quiet line centred under the stepper (a month).
- `String Function(int)? unit`: The text after the figure for a value, in the quiet text colour, so a count says what it counts (`(n) => n == 1 ? 'person' : 'people'`); read with the figure.
- `bool money = false`: Whether the figure is an amount of money: the currency sign before it (a budget's stepper).
- `FocusNode? focusNode`
- `bool autofocus = false`
- `String? errorText`: What is wrong with the number, said and drawn under it in the over text colour; null when nothing is.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        FrostedNumberField(
          labelText: 'Copies',
          min: 1,
          step: 1,
          max: 9,
          value: copies,
          onChanged: (value) => setState(() => copies = value),
        ),
        const SizedBox(height: 12),
        Text('Copies: $copies'),
      ],
    ),
  );
}
```

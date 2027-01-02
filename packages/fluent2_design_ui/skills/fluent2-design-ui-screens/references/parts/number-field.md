# Number field: `Fluent2SpinButton`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`Fluent2Slider`](slider.md) when a rough value will do.
- [`Fluent2RulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`Fluent2MoneyField`](money-field.md) for an amount in a currency.

## How it is made

`Fluent2SpinButton(…)`

- `required num? value`: The number.
- `required ValueChanged<num>? onChanged`: Called with the new number; null disables the field.
- `VoidCallback? onClear`: Called when the user empties the field; give a null `value` then.
- `String? semanticLabel`: The name for a screen reader; when null, the label of the form field around it.
- `String? hintText`: Shown while it is empty.
- `num? min`: The lowest number; no limit when null.
- `num? max`: The highest number; no limit when null.
- `num step = 1`: How much one press of a button changes the number.
- `String Function(num)? format`: Writes the number as text, such as "3 days", while the field doesn't have the focus.
- `Fluent2InputSize size = Fluent2InputSize.medium`: The size.
- `Fluent2InputAppearance appearance = Fluent2InputAppearance.outline`: How strongly it stands out.
- `bool invalid = false`: Whether it has a red border for an error.
- `double width = 120`: The width at normal text size; it grows with the text.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Fluent's SpinButton is small or medium.

## Its pieces

`Fluent2InputAppearance`: `outline`, `underline`, `filledDarker`, `filledLighter`

`Fluent2InputSize`: `small`, `medium`, `large`

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class CountCopies extends StatefulWidget {
  const CountCopies({super.key});

  @override
  State<CountCopies> createState() => _CountCopiesState();
}

class _CountCopiesState extends State<CountCopies> {
  num copies = 2;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Fluent2SpinButton(
          semanticLabel: 'Copies',
          min: 1,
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

## Leave the field empty

Delete the number and press Enter. The field shows “No limit”, and any number of guests can come. On Windows a button in the field deletes the number too.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class AllowNoLimit extends StatefulWidget {
  const AllowNoLimit({super.key});

  @override
  State<AllowNoLimit> createState() => _AllowNoLimitState();
}

class _AllowNoLimitState extends State<AllowNoLimit> {
  num? guests = 2;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Fluent2SpinButton(
          semanticLabel: 'Most guests',
          hintText: 'No limit',
          min: 1,
          value: guests,
          onChanged: (value) => setState(() => guests = value),
          onClear: () => setState(() => guests = null),
        ),
        const SizedBox(height: 12),
        Text(
          guests == null
              ? 'Any number of guests can come'
              : 'At most $guests guests can come',
        ),
      ],
    ),
  );
}
```

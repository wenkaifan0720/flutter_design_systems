# Number field: `AntInputNumber`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`AntSlider`](slider.md) when a rough value will do.
- [`AntRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`AntMoneyField`](money-field.md) for an amount in a currency.

## How it is made

`AntInputNumber(…)`

- `required double? value`: The number; null for an empty field.
- `required ValueChanged<double?>? onChanged`: Called with the new number, and with null when the field is emptied; null disables it.
- `double? min`: The lowest number.
- `double? max`: The highest number.
- `double step = 1`: How much a button or an arrow key changes it.
- `double? pageStep`: How much Page Up and Page Down change it; ten times `step` when null.
- `int? fractionDigits`: How many decimals it shows; as many as `step` has when null.
- `Widget? prefix`: Something before the number, such as a currency.
- `Widget? suffix`: Something after the number, such as a unit.
- `AntNumberControls controls = AntNumberControls.arrows`: The buttons on a desktop.
- `AntSize? size`: The size; when null, that of its form, or `AntSize.middle` without one.
- `AntFieldVariant? variant`: How the field looks; when null, as in its form.
- `String? labelText`: The label.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `bool required = false`: Whether it must be filled in.
- `String? semanticLabel`: The name for a screen reader; `labelText` when null.
- `String Function(double)? semanticFormatterCallback`: Writes the number for a screen reader, such as "12 hours".
- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`AntFieldVariant`: `outlined`, `filled`, `borderless`, `underlined`

`AntNumberControls`: `arrows`, `sides`, `none`

`AntSize`: `small`, `middle`, `large`

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntInputNumber(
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

# Number field in WeUI

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/weui.md) when a rough value will do.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/weui.md) for a value people look for on a scale, such as a weight.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/weui.md) for digits that are not an amount, such as a phone number.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Choose a quantity

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        WeNumberField(
          labelText: 'Copies',
          min: 1,
          max: 9,
          value: copies.toDouble(),
          onChanged: (value) {
            if (value != null) setState(() => copies = value.round());
          },
        ),
        const SizedBox(height: 12),
        Text(copies == 1 ? 'One copy' : '$copies copies'),
      ],
    ),
  );
}

void main() => runApp(
  const WeApp(
    home: Center(child: CountCopies()),
  ),
);
```

## Parameters

- `value`: The number; null when the field is empty.
- `onChanged`: Called with the new number; null disables it.
- `min`: The lowest value.
- `max`: The highest value.
- `step`: How much a button and an arrow key change it.
- `pageStep`: How much Page Up and Page Down change it; ten times `step` when null.
- `fractionDigits`: The number of digits after the decimal point; those of `step` when null.
- `controller`: The controller of the text; null creates one.
- `focusNode`: The focus node; null creates one.
- `autofocus`: Whether it takes the focus when it first appears.
- `labelText`: The label.
- `hintText`: Shown while it is empty.
- `helperText`: The help text under it.
- `errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `semanticLabel`: The name for a screen reader; `labelText` when null.
- `semanticFormatterCallback`: What a screen reader says for a number, such as "3 copies".
- `required`: Whether it must be filled in.
- `suffixText`: The unit after the number, such as "km".

API: [WeNumberField](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeNumberField-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the field is one Tab stop; in the others its buttons are stops too. Up and Down change the number by a step. In most design systems Page Up and Page Down change it by a larger one.
- **Screen readers.** It is read with its label and its number, which a screen reader can raise and lower.
- **Direction and type.** The number is written with the digits and signs of the reader’s language.

# Number field in One UI

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/one_ui.md) when a rough value will do.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/one_ui.md) for a value people look for on a scale, such as a weight.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/one_ui.md) for digits that are not an amount, such as a phone number.

Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui), added with `flutter pub add one_design_ui`. Setup, styles and palettes: [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui.md).

## Choose a quantity

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
        OneNumberField(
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

void main() => runApp(
  const OneApp(
    home: Center(child: CountCopies()),
  ),
);
```

## Parameters

- `value`: The number; null while the field is empty.
- `onChanged`: Called with the new number; null disables it.
- `min`: The lowest number.
- `max`: The highest number.
- `step`: How much a button or an arrow key changes it.
- `pageStep`: How much Page Up and Page Down change it; null is ten `step`s.
- `fractionDigits`: The number of decimals; null takes as many as `step` has.
- `controller`: The text controller; null creates one.
- `focusNode`: The focus node; null creates one.
- `autofocus`: Whether it takes the focus when it first appears.
- `labelText`: The label above it.
- `hintText`: Shown while it is empty.
- `helperText`: The help text under it.
- `errorText`: The error text under it, in place of `helperText`.
- `semanticLabel`: The name for a screen reader, if there is no `labelText`.
- `semanticFormatterCallback`: What a screen reader reads for a number, such as "3 copies".

API: [OneNumberField](https://pub.dev/documentation/one_design_ui/latest/one_design_ui/OneNumberField-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the field is one Tab stop; in the others its buttons are stops too. Up and Down change the number by a step. In most design systems Page Up and Page Down change it by a larger one.
- **Screen readers.** It is read with its label and its number, which a screen reader can raise and lower.
- **Direction and type.** The number is written with the digits and signs of the reader’s language.

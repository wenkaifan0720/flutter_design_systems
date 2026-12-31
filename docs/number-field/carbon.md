# Number field in IBM Carbon

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/carbon.md) when a rough value will do.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/carbon.md) for a value people look for on a scale, such as a weight.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/carbon.md) for digits that are not an amount, such as a phone number.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Choose a quantity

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

void main() => runApp(
  const CarbonApp(
    home: Center(child: CountCopies()),
  ),
);
```

## Parameters

- `value`: The number; null while the field is empty.
- `onChanged`: Called with the new number; null disables it.
- `min`: The lowest number; null for no limit.
- `max`: The highest number; null for no limit.
- `step`: How much a button changes the number.
- `fractionDigits`: How many digits it shows after the decimal point.
- `labelText`: The label above it.
- `label`: The label above it, in place of `labelText`.
- `helperText`: The help text under it.
- `helper`: The help text under it, in place of `helperText`.
- `errorText`: The error text under it.
- `error`: The error text under it, in place of `errorText`.
- `semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `focusNode`: The focus node; null creates one.
- `style`: Its style, over `CarbonThemeData.numberFieldStyle` and `CarbonThemeData.textFieldStyle`, as `CarbonTextField.style`.

API: [CarbonNumberField](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonNumberField-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the field is one Tab stop; in the others its buttons are stops too. Up and Down change the number by a step. In most design systems Page Up and Page Down change it by a larger one.
- **Screen readers.** It is read with its label and its number, which a screen reader can raise and lower.
- **Direction and type.** The number is written with the digits and signs of the reader’s language.

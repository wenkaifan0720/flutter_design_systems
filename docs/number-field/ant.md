# Number field in Ant Design

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/ant.md) when a rough value will do.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/ant.md) for a value people look for on a scale, such as a weight.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/ant.md) for digits that are not an amount, such as a phone number.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Choose a quantity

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

void main() => runApp(
  const AntApp(
    home: Center(child: CountCopies()),
  ),
);
```

## Parameters

- `value`: The number; null for an empty field.
- `onChanged`: Called with the new number, and with null when the field is emptied; null disables it.
- `min`: The lowest number.
- `max`: The highest number.
- `step`: How much a button or an arrow key changes it.
- `pageStep`: How much Page Up and Page Down change it; ten times `step` when null.
- `fractionDigits`: How many decimals it shows; as many as `step` has when null.
- `controls`: The buttons on a desktop.
- `prefix`: Something before the number, such as a currency.
- `suffix`: Something after the number, such as a unit.
- `labelText`: The label.
- `hintText`: Shown while it is empty.
- `helperText`: The help text under it.
- `errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `semanticLabel`: The name for a screen reader; `labelText` when null.

API: [AntInputNumber](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntInputNumber-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the field is one Tab stop; in the others its buttons are stops too. Up and Down change the number by a step. In most design systems Page Up and Page Down change it by a larger one.
- **Screen readers.** It is read with its label and its number, which a screen reader can raise and lower.
- **Direction and type.** The number is written with the digits and signs of the reader’s language.

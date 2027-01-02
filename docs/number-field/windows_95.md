# Number field in Windows 95

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/windows_95.md) when a rough value will do.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/windows_95.md) for a value people look for on a scale, such as a weight.
- [Money field](https://wenkaifan0720.github.io/flutter_design_systems/docs/money-field/windows_95.md) for an amount in a currency.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Choose a quantity

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
        Win95NumberField(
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
  const Win95App(
    home: Center(child: CountCopies()),
  ),
);
```

## Parameters

- `value`: The number; null for none.
- `onChanged`: Called with the new number, or with null when the field is cleared; null disables it.
- `min`: The lowest number; no limit when null.
- `max`: The highest number; no limit when null.
- `step`: How much a button or an arrow key changes the number.
- `pageStep`: How much Page Up and Page Down change it; ten times `step` when null.
- `fractionDigits`: How many decimals a typed number keeps; as many as `step` has when null.
- `controller`: The controller of the text; null creates one.
- `labelText`: The label above it.
- `helperText`: What helps to fill in the field, below it.
- `errorText`: What is wrong with the value, in red below the field instead of `helperText`.
- `semanticLabel`: The name for a screen reader, when there is no `labelText`.

API: [Win95NumberField](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95NumberField-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the field is one Tab stop; in the others its buttons are stops too. Up and Down change the number by a step. In most design systems Page Up and Page Down change it by a larger one.
- **Screen readers.** It is read with its label and its number, which a screen reader can raise and lower.
- **Direction and type.** The number is written with the digits and signs of the reader’s language.

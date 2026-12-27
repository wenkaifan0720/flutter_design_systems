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

- `value`: The number; null is empty.
- `onChanged`: Called with the new number; null turns it off.
- `min`: The least it may be.
- `max`: The most it may be.
- `step`: How far a key steps it.
- `fractionDigits`: How many figures after the point it shows.
- `labelText`: The label above it.
- `label`: What the field is, drawn over it in place of `labelText`.
- `helperText`: Help under it.
- `helper`: Help under it, in place of `helperText`.
- `errorText`: What is wrong, under it.
- `error`: What is wrong, under it, in place of `errorText`; given, the field is wrong.
- `semanticLabel`: What a screen reader calls it when there is no `labelText`.
- `focusNode`: Its focus node.
- `style`: Overrides, over `CarbonThemeData.numberFieldStyle` (then `CarbonThemeData.textFieldStyle`), for its state: the box's fill, overlay, line, outline, shadows, padding and size, as `CarbonTextField.style` reads them; the figure's text (`RawStyle.foregroundColor`, `RawStyle.textStyle`); the minus and plus keys' icons (`RawStyle.iconColor`, `RawStyle.iconSize`), their overlay (`RawStyle.overlayColor`, for each key's state) and their size (40 by 40 of their own, `RawStyle.fixedSize`).

API: [CarbonNumberField](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonNumberField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the control. Depending on the look, use its increase and decrease actions or the Up and Down arrows on the value.
- **Screen readers.** Read the current quantity and the names of its adjustment controls. The total below the field also reports the number of copies.
- **Direction and type.** The adjustment controls follow the look’s reading order. Try a phone’s width with larger type to inspect the number and its neighbours.

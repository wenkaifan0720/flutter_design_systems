# Number field in Art Deco

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/lacquer.md) when a rough value will do.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/lacquer.md) for a value people look for on a scale, such as a weight.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/lacquer.md) for digits that are not an amount, such as a phone number.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Choose a quantity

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

void main() => runApp(
  const LacquerApp(
    home: Center(child: CountCopies()),
  ),
);
```

## Parameters

- `value`: The number; null for none yet.
- `onChanged`: Called with the new number; null turns the field off.
- `min`: The least it may be.
- `max`: The most it may be.
- `step`: How far a plate or an arrow moves it.
- `fractionDigits`: How many digits it keeps after the decimal point.
- `width`: The field's width between the buttons.
- `controller`: Its text, when the caller reads or sets them.
- `focusNode`: Supplies a focus node owned and disposed by the caller.
- `autofocus`: Requests focus when the control first appears.
- `semanticLabel`: Its name to a screen reader.
- `style`: Overrides, over `LacquerThemeData.textFieldStyle`: `backgroundColor` the field, `foregroundColor` the plates' icons.

API: [LacquerNumberField](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerNumberField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the control. Depending on the look, use its increase and decrease actions or the Up and Down arrows on the value.
- **Screen readers.** Read the current quantity and the names of its adjustment controls. The total below the field also reports the number of copies.
- **Direction and type.** The adjustment controls follow the look’s reading order. Try a phone’s width with larger type to inspect the number and its neighbours.

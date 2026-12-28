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

- `value`: The number; null while the field is empty.
- `onChanged`: Called with the number as it changes; null turns the field off.
- `min`: The least it can be.
- `max`: The most it can be.
- `step`: What a button and an arrow key add or take.
- `pageStep`: What Page Up and Page Down add or take; ten steps when null.
- `fractionDigits`: How many digits stand after the point; as many as `step` has when null.
- `controller`: Its text; its own when null.
- `focusNode`: Its focus; its own when null.
- `autofocus`: Whether it takes the focus when the page opens.
- `labelText`: Its name, before what is in it.
- `hintText`: Words in the empty field.
- `helperText`: A line of help under it.
- `errorText`: What is wrong, in place of `helperText`.
- `semanticLabel`: Its name for a screen reader, where no `labelText` shows one.
- `semanticFormatterCallback`: What a screen reader says for a number, such as "3 copies".
- `required`: Whether it has to be filled in.
- `suffixText`: What it counts, after the number: km, hours.

API: [WeNumberField](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeNumberField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the control. Depending on the look, use its increase and decrease actions or the Up and Down arrows on the value.
- **Screen readers.** Read the current quantity and the names of its adjustment controls. The total below the field also reports the number of copies.
- **Direction and type.** The adjustment controls follow the look’s reading order. Try a phone’s width with larger type to inspect the number and its neighbours.

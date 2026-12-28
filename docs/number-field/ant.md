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

- `value`: The number; empty when null.
- `onChanged`: Called with the number as it is taken, null for none; null turns the field off.
- `min`: The least it takes.
- `max`: The most it takes.
- `step`: How much one press or an arrow key changes it.
- `pageStep`: How much Page Up and Page Down change it; ten steps when null.
- `fractionDigits`: How many digits stand after the point; as many as the `step` has when null.
- `controls`: What steps it on a computer.
- `prefix`: What stands before the number and is not part of it, such as a currency.
- `suffix`: What stands after it: a unit.
- `labelText`: Its name, over it.
- `hintText`: What stands in it while it is empty.
- `helperText`: A line of help under it.
- `errorText`: What is wrong, in place of `helperText`.
- `semanticLabel`: What a screen reader calls it, where no `labelText` shows a name.

API: [AntInputNumber](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntInputNumber-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the control. Depending on the look, use its increase and decrease actions or the Up and Down arrows on the value.
- **Screen readers.** Read the current quantity and the names of its adjustment controls. The total below the field also reports the number of copies.
- **Direction and type.** The adjustment controls follow the look’s reading order. Try a phone’s width with larger type to inspect the number and its neighbours.

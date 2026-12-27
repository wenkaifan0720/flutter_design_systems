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

- `value`: The current number. Null means the field is empty.
- `onChanged`: Called with the new number, or null when the field is cleared.
- `min`: The lowest number allowed.
- `max`: The highest number allowed.
- `step`: How far an arrow key or a button moves the number.
- `pageStep`: How far Page Up and Page Down move the number. By default ten steps.
- `fractionDigits`: The number of decimal places.
- `controller`: The controller of the text. By default the field has its own.
- `focusNode`: The focus node of the field.
- `autofocus`: Whether it takes the focus when it appears.
- `labelText`: The label above the field.
- `hintText`: The hint in an empty field.
- `helperText`: Help under the field.
- `errorText`: An error message under the field. The line under the field turns red.
- `semanticLabel`: The name of the field, for a screen reader. By default the label.
- `semanticFormatterCallback`: How a screen reader reads a number.

API: [OneNumberField](https://pub.dev/documentation/one_design_ui/latest/one_design_ui/OneNumberField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the control. Depending on the look, use its increase and decrease actions or the Up and Down arrows on the value.
- **Screen readers.** Read the current quantity and the names of its adjustment controls. The total below the field also reports the number of copies.
- **Direction and type.** The adjustment controls follow the look’s reading order. Try a phone’s width with larger type to inspect the number and its neighbours.

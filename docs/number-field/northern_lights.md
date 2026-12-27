# Number field in Northern Lights

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/northern_lights.md) when a rough value will do.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/northern_lights.md) for a value people look for on a scale, such as a weight.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/northern_lights.md) for digits that are not an amount, such as a phone number.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Choose a quantity

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
        AuroraNumberField(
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
  const AuroraApp(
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
- `errorText`: An error message under the field. The outline turns red.
- `semanticLabel`: The name of the field, for a screen reader. By default the label.
- `semanticFormatterCallback`: How a screen reader reads a number.

API: [AuroraNumberField](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraNumberField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the control. Depending on the look, use its increase and decrease actions or the Up and Down arrows on the value.
- **Screen readers.** Read the current quantity and the names of its adjustment controls. The total below the field also reports the number of copies.
- **Direction and type.** The adjustment controls follow the look’s reading order. Try a phone’s width with larger type to inspect the number and its neighbours.

# Number field in Polariscope

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/polariscope.md) when a rough value will do.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/polariscope.md) for a value people look for on a scale, such as a weight.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/polariscope.md) for digits that are not an amount, such as a phone number.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Choose a quantity

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopeNumberField(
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
  const PolariscopeApp(
    home: Center(child: CountCopies()),
  ),
);
```

## Parameters

- `value`: The figure; null while the field is empty.
- `onChanged`: Called with each new figure, or null when the field is cleared.
- `min`: The lowest figure.
- `max`: The highest figure.
- `step`: How far a key or an arrow steps it.
- `pageStep`: How far Page Up and Page Down step it; ten steps when null.
- `fractionDigits`: The digits after the point it shows and keeps.
- `controller`: The text, when the caller holds it.
- `focusNode`: Its focus.
- `autofocus`: Whether it takes focus when it appears.
- `label`: The words over it.
- `hintText`: Shown while it is empty.
- `helperText`: Help under it.
- `errorText`: An error under it, drawn as a notch in its window.
- `semanticLabel`: What a screen reader calls it; `label` when null.
- `semanticFormatterCallback`: How a screen reader says a figure.

API: [PolariscopeNumberField](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeNumberField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the control. Depending on the look, use its increase and decrease actions or the Up and Down arrows on the value.
- **Screen readers.** Read the current quantity and the names of its adjustment controls. The total below the field also reports the number of copies.
- **Direction and type.** The adjustment controls follow the look’s reading order. Try a phone’s width with larger type to inspect the number and its neighbours.

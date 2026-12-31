# Input group in Art Deco

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/lacquer.md) for an answer with nothing fixed beside it.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/lacquer.md) for an amount people step up and down.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Weigh a parcel

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

class WeighParcel extends StatefulWidget {
  const WeighParcel({super.key});

  @override
  State<WeighParcel> createState() => _WeighParcelState();
}

class _WeighParcelState extends State<WeighParcel> {
  String weight = '';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LacquerInputGroup(
          labelText: 'Parcel weight in kilograms',
          suffixText: 'kg',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (value) => setState(() => weight = value.trim()),
        ),
        const SizedBox(height: 12),
        Text(weight.isEmpty ? 'Parcel not weighed' : 'Entered: $weight kg'),
      ],
    ),
  );
}

void main() => runApp(
  const LacquerApp(
    home: Center(child: WeighParcel()),
  ),
);
```

## Parameters

- `controller`: The text; null creates a controller.
- `focusNode`: The focus node; null creates one.
- `labelText`: The label above it.
- `hintText`: Shown while it is empty.
- `helperText`: The help text under it.
- `errorText`: The error text under it.
- `prefixText`: A fixed text at the start.
- `suffixText`: A fixed text at the end.
- `leading`: An icon at the start.
- `trailing`: Something at the end, such as an icon or a button.
- `keyboardType`: The on-screen keyboard to show.
- `inputFormatters`: Rules for what can be typed.
- `onChanged`: Called when the text changes.
- `onSubmitted`: Called with the text when the user presses Enter, or the button for done on an on-screen keyboard.
- `validator`: Checks the text in a `RawForm`: it returns the error text, or null when all is well.
- `onSaved`: Called with the text when the form is saved.
- `enabled`: Whether it can be used.
- `style`: Its style, over `LacquerThemeData.textFieldStyle`.

API: [LacquerInputGroup](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerInputGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Only the field takes the focus. The unit is text.
- **Screen readers.** Say the unit in the field’s name too, such as "Weight in kilograms".
- **Direction and type.** The unit keeps its place beside the number in reading order, and both grow with the text.

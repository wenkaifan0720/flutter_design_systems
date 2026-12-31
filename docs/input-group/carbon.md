# Input group in IBM Carbon

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/carbon.md) for an answer with nothing fixed beside it.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/carbon.md) for an amount people step up and down.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Weigh a parcel

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonInputGroup(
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
  const CarbonApp(
    home: Center(child: WeighParcel()),
  ),
);
```

## Parameters

- `controller`: The text controller; null creates one.
- `focusNode`: The focus node; null creates one.
- `labelText`: The label above it.
- `label`: The label above it, in place of `labelText`.
- `hintText`: Shown while it is empty.
- `hint`: Shown while it is empty, in place of `hintText`.
- `helperText`: The help text under it.
- `helper`: The help text under it, in place of `helperText`.
- `errorText`: The error text under it.
- `error`: The error text under it, in place of `errorText`.
- `prefixText`: The text before the field.
- `suffixText`: The text after the field.
- `keyboardType`: The keyboard to show.
- `inputFormatters`: Rules for what can be typed.
- `onChanged`: Called with the new text.
- `enabled`: Whether it can be used.
- `style`: Its style, over `CarbonThemeData.inputGroupStyle` and `CarbonThemeData.textFieldStyle`, as `CarbonTextField.style`.

API: [CarbonInputGroup](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonInputGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Only the field takes the focus. The unit is text.
- **Screen readers.** Say the unit in the field’s name too, such as "Weight in kilograms".
- **Direction and type.** The unit keeps its place beside the number in reading order, and both grow with the text.

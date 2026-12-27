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

- `controller`: Controls the text; the field keeps its own when null.
- `focusNode`: Its focus node.
- `labelText`: The label above the field.
- `label`: What the field is, drawn over it in place of `labelText`.
- `hintText`: The hint shown while the field is empty.
- `hint`: Shown while it is empty, in place of `hintText`.
- `helperText`: Help under it.
- `helper`: Help under it, in place of `helperText`.
- `errorText`: What is wrong, under it.
- `error`: What is wrong, under it, in place of `errorText`; given, the field is wrong.
- `prefixText`: The add-on before the label.
- `suffixText`: The add-on after the text.
- `keyboardType`: The keyboard to show.
- `inputFormatters`: Rules for what may be entered.
- `onChanged`: Called when the text changes.
- `enabled`: Whether it takes input.
- `style`: Overrides, over `CarbonThemeData.inputGroupStyle` (then `CarbonThemeData.textFieldStyle`), for its state: the box's fill, overlay, line (and the rules beside the add-ons: `RawStyle.side`, else `RawStyle.sideColor`), outline, shadows, padding and size, as `CarbonTextField.style` reads them; the text (`RawStyle.foregroundColor`, `RawStyle.textStyle`; the add-ons take the style, in the muted colour) and the layers under and over it.

API: [CarbonInputGroup](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonInputGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the field and edit the number. The unit is fixed text and has no separate action.
- **Screen readers.** The field name includes “kilograms”. The summary below repeats the entered amount with its unit.
- **Direction and type.** Watch the unit beside the field in RTL. At large text sizes the field and the summary still share the width of a phone.

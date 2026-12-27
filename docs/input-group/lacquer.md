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

- `controller`: Its text; the field makes its own when null.
- `focusNode`: Supplies a focus node owned and disposed by the caller.
- `labelText`: What it asks for, over it.
- `hintText`: Text shown while it is empty.
- `helperText`: Help under it.
- `errorText`: What is wrong, under it.
- `prefixText`: Text at the field's start, behind a hairline (https://).
- `suffixText`: Text at the field's end, behind a hairline (pages, min).
- `leading`: An icon at the start, inside the field.
- `trailing`: An icon or a key at the end, inside the field.
- `keyboardType`: The keyboard it asks for.
- `inputFormatters`: What its input passes through.
- `onChanged`: Called as its text change.
- `onSubmitted`: Called on the keyboard's action key.
- `validator`: In a `RawForm`: what is wrong with its text, or null.
- `onSaved`: In a `RawForm`: called with its text when the form saves.
- `enabled`: Whether it takes input.
- `style`: Overrides, over `LacquerThemeData.textFieldStyle`.

API: [LacquerInputGroup](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerInputGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the field and edit the number. The unit is fixed text and has no separate action.
- **Screen readers.** The field name includes “kilograms”. The summary below repeats the entered amount with its unit.
- **Direction and type.** Watch the unit beside the field in RTL. At large text sizes the field and the summary still share the width of a phone.

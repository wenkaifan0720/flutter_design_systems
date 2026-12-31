# Input group in Adobe Spectrum

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/spectrum.md) for an answer with nothing fixed beside it.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/spectrum.md) for an amount people step up and down.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Weigh a parcel

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumTextField(
          labelText: 'Parcel weight in kilograms',
          suffix: const Text('kg'),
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
  const SpectrumApp(
    home: Center(child: WeighParcel()),
  ),
);
```

## Parameters

- `suffix`: Something after the text, such as a unit, an icon or a `SpectrumFieldButton`.
- `prefix`: Something before the text, such as an icon or a currency.
- `labelText`: The label.
- `keyboardType`: The type of the on-screen keyboard, such as one for numbers.
- `onChanged`: Called with the text when it changes.

API: [SpectrumTextField](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Only the field takes the focus. The unit is text.
- **Screen readers.** Say the unit in the field’s name too, such as "Weight in kilograms".
- **Direction and type.** The unit keeps its place beside the number in reading order, and both grow with the text.

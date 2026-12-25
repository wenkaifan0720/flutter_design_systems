# Input group in Pixel

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/pixel_art.md) for an answer with nothing fixed beside it.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/pixel_art.md) for an amount people step up and down.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Weigh a parcel

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelTextField(
          labelText: 'Parcel weight in kilograms',
          suffixText: 'kg',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (value) => setState(() => weight = value.trim()),
        ),
        const PixelGapY(6),
        PixelText(
          weight.isEmpty ? 'Parcel not weighed' : 'Entered: $weight kg',
        ),
      ],
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: WeighParcel()),
  ),
);
```

## Parameters

- `labelText`: The words over the well.
- `suffixText`: Muted words after the text, inside the well (kg, .com).
- `prefixText`: Muted words before the text, inside the well (https://, $).
- `keyboardType`: The keyboard to show.
- `onChanged`: Called as the text changes.

API: [PixelTextField](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the field and edit the number. The unit is fixed text and has no separate action.
- **Screen readers.** The field name includes “kilograms”. The summary below repeats the entered amount with its unit.
- **Direction and type.** Watch the unit beside the field in RTL. At large text sizes the field and the summary still share the width of a phone.

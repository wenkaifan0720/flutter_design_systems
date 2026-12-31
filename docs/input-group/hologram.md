# Input group in Hologram

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/hologram.md) for an answer with nothing fixed beside it.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/hologram.md) for an amount people step up and down.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Weigh a parcel

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        HologramInputGroup(
          labelText: 'Parcel weight in kilograms',
          trailing: const Text('kg'),
          onChanged: (value) => setState(() => weight = value.trim()),
        ),
        const SizedBox(height: 12),
        Text(weight.isEmpty ? 'Parcel not weighed' : 'Entered: $weight kg'),
      ],
    ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: WeighParcel()),
  ),
);
```

## Parameters

- `leading`: What is before the text, such as an icon or "https://".
- `trailing`: What is after the text, such as a unit or a button.
- `labelText`: The label above it.
- `onChanged`: Called when the text changes.
- `style`: Its style, over `HologramThemeData.inputGroupStyle` and then `HologramThemeData.textFieldStyle`.

API: [HologramInputGroup](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramInputGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Only the field takes the focus. The unit is text.
- **Screen readers.** Say the unit in the field’s name too, such as "Weight in kilograms".
- **Direction and type.** The unit keeps its place beside the number in reading order, and both grow with the text.

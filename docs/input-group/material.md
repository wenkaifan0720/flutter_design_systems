# Input group in Material (Flutter)

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/material.md) for an answer with nothing fixed beside it.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/material.md) for an amount people step up and down.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Weigh a parcel

```dart
import 'package:material_ui/material_ui.dart';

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
        TextField(
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Parcel weight',
            suffixText: 'kg',
            border: OutlineInputBorder(),
          ),
          onChanged: (value) => setState(() => weight = value.trim()),
        ),
        const SizedBox(height: 12),
        Text(weight.isEmpty ? 'Parcel not weighed' : 'Entered: $weight kg'),
      ],
    ),
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: WeighParcel())),
  ),
);
```

## Parameters

- `suffixText`: Text after the input, such as a unit; they stay while the user edits.
- `prefixText`: Text before the input, such as a currency sign.
- `suffixIcon`: A widget at the end of the field, such as a button.
- `prefixIcon`: A widget at the start of the field.
- `labelText`: The field's name, which floats above the input once it has focus.

API: [InputDecoration](https://pub.dev/documentation/material_ui/latest/material_ui/InputDecoration-class.html)

## Shared behaviour

- **Keyboard and focus.** Only the field takes the focus. The unit is text.
- **Screen readers.** Say the unit in the field’s name too, such as "Weight in kilograms".
- **Direction and type.** The unit keeps its place beside the number in reading order, and both grow with the text.

# Input group in Sketch

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/sketch.md) for an answer with nothing fixed beside it.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/sketch.md) for an amount people step up and down.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Weigh a parcel

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
        SketchInputGroup(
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
  const SketchApp(
    home: Center(child: WeighParcel()),
  ),
);
```

## Parameters

- `controller`: Controls the text; the field keeps its own when null.
- `focusNode`: Its focus node.
- `labelText`: The label above the field.
- `hintText`: The hint shown while the field is empty.
- `helperText`: Help under it.
- `errorText`: What is wrong, under it.
- `prefixText`: The add-on before the label.
- `suffixText`: The add-on after the text.
- `keyboardType`: The keyboard to show.
- `inputFormatters`: Rules for what may be entered.
- `onChanged`: Called when the text changes.
- `enabled`: Whether it takes input.

API: [SketchInputGroup](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchInputGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Only the field takes the focus. The unit is text.
- **Screen readers.** Say the unit in the field’s name too, such as "Weight in kilograms".
- **Direction and type.** The unit keeps its place beside the number in reading order, and both grow with the text.

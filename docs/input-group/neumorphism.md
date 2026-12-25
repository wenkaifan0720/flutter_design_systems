# Input group in Neumorphism

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/neumorphism.md) for an answer with nothing fixed beside it.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/neumorphism.md) for an amount people step up and down.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Weigh a parcel

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicInputGroup(
          labelText: 'Parcel weight in kilograms',
          suffix: 'kg',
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
  const NeumorphicApp(
    home: Center(child: WeighParcel()),
  ),
);
```

## Parameters

- `labelText`: Identifies the value and its unit.
- `suffix`: Fixed kilogram unit beside the editable value.
- `onChanged`: Receives only the editable portion.
- `keyboardType`: Requests a keyboard with decimal input.

API: [NeumorphicInputGroup](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicInputGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the field and edit the number. The unit is fixed text and has no separate action.
- **Screen readers.** The field name includes “kilograms”. The summary below repeats the entered amount with its unit.
- **Direction and type.** Watch the unit beside the field in RTL. At large text sizes the field and the summary still share the width of a phone.

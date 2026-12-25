# Input group in Cupertino (Flutter)

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/cupertino.md) for an answer with nothing fixed beside it.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/cupertino.md) for an amount people step up and down.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Weigh a parcel

```dart
import 'package:cupertino_ui/cupertino_ui.dart';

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
        CupertinoTextField(
          placeholder: 'Parcel weight',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          suffix: const Padding(
            padding: EdgeInsetsDirectional.only(end: 8),
            child: Text('kg'),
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
  const CupertinoApp(
    home: CupertinoPageScaffold(child: Center(child: WeighParcel())),
  ),
);
```

## Parameters

- `suffix`: A widget after the input, such as a unit; it stays while the user edits.
- `suffixMode`: When the suffix shows.
- `prefix`: A widget before the input, such as a currency sign.
- `prefixMode`: When the prefix shows.
- `placeholder`: The placeholder shown while the field is empty.

API: [CupertinoTextField](https://pub.dev/documentation/cupertino_ui/latest/cupertino_ui/CupertinoTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the field and edit the number. The unit is fixed text and has no separate action.
- **Screen readers.** The field name includes “kilograms”. The summary below repeats the entered amount with its unit.
- **Direction and type.** Watch the unit beside the field in RTL. At large text sizes the field and the summary still share the width of a phone.

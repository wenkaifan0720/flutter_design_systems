# Input group in Streamline

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/streamline.md) for an answer with nothing fixed beside it.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/streamline.md) for an amount people step up and down.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Weigh a parcel

A press anywhere on the window, the nameplates too, puts the caret in the line.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
        StreamlineInputGroup(
          label: 'Parcel weight',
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
  const StreamlineApp(
    home: Center(child: WeighParcel()),
  ),
);
```

## Parameters

- `label`: The engraved label above it.
- `prefix`: Words on a nameplate before the line, such as a currency.
- `suffix`: Words on a nameplate after the line, such as a unit.
- `trailing`: A key at the window's end, such as a `StreamlineFieldButton`.
- `hintText`: Shown while the line is empty.
- `helperText`: Help below it.
- `errorText`: What is wrong, below it; the red jewel lights.
- `onChanged`: Called with the text after each change.
- `keyboardType`: The keyboard a phone shows.

API: [StreamlineInputGroup](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineInputGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the field and edit the number. The unit is fixed text and has no separate action.
- **Screen readers.** The field name includes “kilograms”. The summary below repeats the entered amount with its unit.
- **Direction and type.** Watch the unit beside the field in RTL. At large text sizes the field and the summary still share the width of a phone.

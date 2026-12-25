# Input group in Ledger

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/ledger.md) for an answer with nothing fixed beside it.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/ledger.md) for an amount people step up and down.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Weigh a parcel

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
        LedgerInputGroup(
          labelText: 'Parcel weight in kilograms',
          after: Text('kg'),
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
  const LedgerApp(
    currency: 'USD',
    home: Center(child: WeighParcel()),
  ),
);
```

## Parameters

- `labelText`: Identifies the value and its unit.
- `after`: Fixed kilogram unit beside the editable value.
- `onChanged`: Receives only the editable portion.
- `keyboardType`: Requests a keyboard with decimal input.

API: [LedgerInputGroup](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerInputGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the field and edit the number. The unit is fixed text and has no separate action.
- **Screen readers.** The field name includes “kilograms”. The summary below repeats the entered amount with its unit.
- **Direction and type.** Watch the unit beside the field in RTL. At large text sizes the field and the summary still share the width of a phone.

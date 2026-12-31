# Radio group: `CarbonRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`CarbonSelect`](select.md) for a longer list.
- [`CarbonCheckboxOptions`](checkbox-group.md) when several answers can be chosen.
- [`CarbonSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`CarbonRadioGroup<T>(…)`

- `required List<T> options`: The options.
- `required T? groupValue`: The chosen option; null when there is none.
- `required String Function(T) labelOf`: The label of an option.
- `required ValueChanged<T>? onChanged`: Called with the option that is chosen; null disables all of them.
- `bool Function(T)? isEnabled`: Whether an option can be used; null for all of them.
- `Axis direction = Axis.vertical`: Whether the radios stand below each other or in a row, which continues on the next line when it is full.
- `String? semanticLabel`: The name for a screen reader, when there is no `legendText`.
- `Widget? Function(T)? secondaryOf`: Something after the label of an option, such as a `CarbonPaletteSwatch`; null for none.
- `String? legendText`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.

## Choose a delivery method

Choose Pickup or Courier. The line below names the one that is chosen.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class ChooseDelivery extends StatefulWidget {
  const ChooseDelivery({super.key});

  @override
  State<ChooseDelivery> createState() => _ChooseDeliveryState();
}

class _ChooseDeliveryState extends State<ChooseDelivery> {
  String delivery = 'Pickup';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CarbonRadioGroup<String>(
          semanticLabel: 'Delivery method',
          options: const ['Pickup', 'Courier'],
          groupValue: delivery,
          labelOf: (name) => name,
          onChanged: (value) => setState(() => delivery = value),
        ),
        const SizedBox(height: 12),
        Text('Delivery: $delivery'),
      ],
    ),
  );
}
```

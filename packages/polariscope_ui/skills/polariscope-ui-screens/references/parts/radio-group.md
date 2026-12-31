# Radio group: `PolariscopeRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`PolariscopeSelect`](select.md) for a longer list.
- [`PolariscopeCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`PolariscopeSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`PolariscopeRadioGroup<T>(…)`

- `required List<T> options`: The options, in order.
- `required String Function(T) labelOf`: The label of an option.
- `required T? groupValue`: The chosen option; null for none.
- `required ValueChanged<T>? onChanged`: Called with the new value; null disables all of them.
- `bool Function(T)? isEnabled`: Whether an option can be chosen; null for all.
- `String? legendText`: The question above the options.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `bool required = false`: Whether one must be chosen.
- `Axis direction = Axis.vertical`: Whether the options are below each other or side by side.
- `String? semanticLabel`: The name for a screen reader, when there is no `legendText`.

## Choose a delivery method

Choose Pickup or Courier. The line below names the one that is chosen.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PolariscopeRadioGroup<String>(
          legendText: 'Delivery method',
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

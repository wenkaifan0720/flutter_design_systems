# Radio group: `StreamlineRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`StreamlineSelect`](select.md) for a longer list.
- [`StreamlineCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`StreamlineSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`StreamlineRadioGroup<T>(…)`

- `required List<T> options`: The options, in order.
- `required String Function(T) labelOf`: The label of an option.
- `required T? groupValue`: The chosen option; null when none is.
- `required ValueChanged<T>? onChanged`: Called with the option the user chose; null disables the group.
- `bool Function(T)? isEnabled`: Whether an option can be chosen; null allows all.
- `String? legendText`: The label above the group.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `Axis direction = Axis.vertical`: Whether it is a column, or a row that wraps.
- `String? semanticLabel`: The name for a screen reader, when it has no `legendText`.

## Choose a delivery method

Choose Pickup or Courier. The line below names the one that is chosen.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
        StreamlineRadioGroup<String>(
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

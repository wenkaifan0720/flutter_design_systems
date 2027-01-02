# Radio group: `MacOs9RadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`MacOs9Select`](select.md) for a longer list.
- [`MacOs9CheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`MacOs9SegmentedControl`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`MacOs9RadioGroup<T>(…)`

- `required List<T> options`: The options, in order.
- `required T? groupValue`: The chosen option; null for none.
- `required String Function(T) labelOf`: The label of an option.
- `required ValueChanged<T>? onChanged`: Called with the option that is chosen; null disables all of them.
- `bool Function(T)? isEnabled`: Whether an option can be chosen; all of them when null.
- `Axis direction = Axis.vertical`: Whether the options are below each other or side by side.
- `String? semanticLabel`: The name for a screen reader.

## Choose a delivery method

Choose Pickup or Courier. The line below names the one that is chosen.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
        MacOs9RadioGroup<String>(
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

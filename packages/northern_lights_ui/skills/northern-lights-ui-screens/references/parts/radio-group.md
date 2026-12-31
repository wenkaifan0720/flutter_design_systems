# Radio group: `AuroraRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`AuroraSelect`](select.md) for a longer list.
- [`AuroraCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`AuroraSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`AuroraRadioGroup<T>(…)`

- `required List<T> options`: The options in their order.
- `required T? groupValue`: The chosen option.
- `required String Function(T) labelOf`: The label of an option.
- `required ValueChanged<T>? onChanged`: Called with the new option; null disables all of them.
- `Widget Function(BuildContext, T)? itemBuilder`: Builds an option in place of the text of `labelOf`.
- `bool Function(T)? isEnabled`: Whether an option can be chosen; null allows all.
- `Axis direction = Axis.vertical`: Whether they are below each other or beside each other.
- `String? labelText`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `String? semanticLabel`: The name for a screen reader; null reads the `labelText`.

## Choose a delivery method

Choose Pickup or Courier. The line below names the one that is chosen.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
        AuroraRadioGroup<String>(
          labelText: 'Delivery method',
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

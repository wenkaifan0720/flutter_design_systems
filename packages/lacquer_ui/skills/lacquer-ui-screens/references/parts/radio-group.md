# Radio group: `LacquerRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`LacquerSelect`](select.md) for a longer list.
- [`LacquerCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`LacquerSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`LacquerRadioGroup<T>(…)`

- `required List<T> options`: The options, in order.
- `required T? groupValue`: The chosen one.
- `required String Function(T) labelOf`: The label of an option.
- `required ValueChanged<T>? onChanged`: Called with the option that is chosen; null disables all of them.
- `bool Function(T)? isEnabled`: Whether an option can be chosen; null means that all can.
- `Axis direction = Axis.vertical`: Whether the options are below each other or side by side.
- `String? semanticLabel`: The name for a screen reader.
- `Widget? Function(T)? secondaryOf`: Builds something at the end of an option, such as a `LacquerPaletteSwatch`; null for an option without one.
- `String? errorText`: The error text under it; null when there is no error.

## Choose a delivery method

Choose Pickup or Courier. The line below names the one that is chosen.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        // The group already announces its name.
        const ExcludeSemantics(child: Text('Delivery method')),
        const SizedBox(height: 12),
        LacquerRadioGroup<String>(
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

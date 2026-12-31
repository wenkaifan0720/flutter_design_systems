# Radio group: `NeumorphicRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`NeumorphicSelect`](select.md) for a longer list.
- [`NeumorphicCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`NeumorphicSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`NeumorphicRadioGroup<T>(…)`

- `required String semanticLabel`: The name for a screen reader.
- `required List<NeumorphicRadio<T>> options`: The options, in order.
- `T? value`: The value of the chosen option; null for none.
- `ValueChanged<T>? onChanged`: Called with the value of the chosen option; null disables the group.
- `String? errorText`: The error text under it.

## Its pieces

`NeumorphicRadio<T>(value, …)`: An option of a `NeumorphicRadioGroup`.

- `T value`: Its value.
- `required Widget label`: Its label.
- `Widget? note`: A second text below the label.
- `Widget? trailingText`: A text at the end of the label's line, such as a price.
- `Widget? suffix`: A widget right after the label, such as the colours of a palette.
- `bool enabled = true`: Whether it can be chosen.

## Choose a delivery method

Choose Pickup or Courier. The line below names the one that is chosen.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicRadioGroup<String>(
          semanticLabel: 'Delivery method',
          value: delivery,
          options: const [
            NeumorphicRadio('Pickup', label: Text('Pickup')),
            NeumorphicRadio('Courier', label: Text('Courier')),
          ],
          onChanged: (value) => setState(() => delivery = value),
        ),
        const SizedBox(height: 12),
        Text('Delivery: $delivery'),
      ],
    ),
  );
}
```

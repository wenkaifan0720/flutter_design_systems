# Radio group: `GlossRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`GlossSelect`](select.md) for a longer list.
- [`GlossCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`GlossSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`GlossRadioGroup<T>(…)`

- `String? errorText`: The error text below the options.
- `required List<T> options`: The choices, in order.
- `required T? groupValue`: The chosen option; null for none.
- `required String Function(T) labelOf`: The label of an option.
- `required ValueChanged<T>? onChanged`: Called with the option chosen; null disables the group.
- `Widget? Function(T)? trailingOf`: What stands after an option's label, such as a colour swatch; null for nothing.
- `bool Function(T)? isEnabled`: Whether an option can be chosen; all can when null.
- `Axis direction = Axis.vertical`: Whether the options stand below each other or side by side.
- `String? semanticLabel`: The name for a screen reader.

## Choose a delivery method

Choose Pickup or Courier. The line below names the one that is chosen.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
        GlossRadioGroup<String>(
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

# Radio group: `StudioRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`StudioSelect`](select.md) for a longer list.
- [`StudioCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`StudioSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`StudioRadioGroup<T>(…)`

- `required List<T> options`: The options, in order.
- `required T? value`: The chosen option; null when none is.
- `required String Function(T) labelOf`: The label of an option.
- `required ValueChanged<T>? onChanged`: Called with the option the user chose; null disables the group.
- `Widget? Function(T)? secondaryOf`: A widget after the label of an option, as a `StudioPaletteSwatch`; null for none.
- `bool Function(T)? isEnabled`: Whether an option can be chosen; null allows all.
- `Axis direction = Axis.vertical`: Whether it is a column or a row.
- `String? semanticLabel`: The name for a screen reader.
- `String? errorText`: The error text below the group; all radio buttons show the error too.
- `Widget? error`: A widget in place of `errorText`.

## Choose a delivery method

Choose Pickup or Courier. The line below names the one that is chosen.

```dart
import 'package:studio_ui/studio_ui.dart';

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
        StudioRadioGroup<String>(
          semanticLabel: 'Delivery method',
          options: const ['Pickup', 'Courier'],
          value: delivery,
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

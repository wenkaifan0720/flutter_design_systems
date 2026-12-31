# Radio group: `SketchRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`SketchSelect`](select.md) for a longer list.
- [`SketchCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`SketchSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`SketchRadioGroup<T>(…)`

- `required List<T> options`: The options, in order.
- `required T? groupValue`: The chosen option; null for none.
- `required String Function(T) labelOf`: Returns the label of an option.
- `required ValueChanged<T>? onChanged`: Called with the option that the user chose; null disables the group.
- `bool Function(T)? isEnabled`: Returns whether an option can be chosen; null allows all.
- `Axis direction = Axis.vertical`: Whether it is a column or a row.
- `String? semanticLabel`: The name for a screen reader.
- `Widget? Function(T)? secondaryOf`: Returns a widget to show after the label of an option, such as a `SketchPaletteSwatch`, or null for none.
- `String? errorText`: The error text under the group.
- `Widget? error`: A widget in place of `errorText`.

## Choose a delivery method

Choose Pickup or Courier. The line below names the one that is chosen.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
        SketchRadioGroup<String>(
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

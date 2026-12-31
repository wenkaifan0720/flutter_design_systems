# Radio group: `PixelRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`PixelSelect`](select.md) for a longer list.
- [`PixelCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`PixelSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`PixelRadioGroup<T>(…)`

- `required List<T> options`: The options, in order.
- `required T? groupValue`: The chosen option; null for none.
- `required String Function(T) labelOf`: The label of an option.
- `required ValueChanged<T>? onChanged`: Called with the option that is chosen; null disables all of them.
- `Widget Function(BuildContext, T)? itemBuilder`: Builds the label of an option, in place of the text from `labelOf`.
- `bool Function(T)? isEnabled`: Whether an option can be chosen; all of them when null.
- `Axis direction = Axis.vertical`: Whether the options are below each other or side by side.
- `String? semanticLabel`: The name for a screen reader.
- `String? errorText`: The error text under it; null when there is no error.

Used with it: [`PixelField`](rows-and-forms.md), [`PixelGapY`](page.md).

## Choose a delivery method

Choose Pickup or Courier. The line below names the one that is chosen.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        // The field's label names the group.
        PixelField(
          labelText: 'Delivery method',
          child: PixelRadioGroup<String>(
            options: const ['Pickup', 'Courier'],
            groupValue: delivery,
            labelOf: (name) => name,
            onChanged: (value) => setState(() => delivery = value),
          ),
        ),
        const PixelGapY(6),
        Text('Delivery: $delivery'),
      ],
    ),
  );
}
```

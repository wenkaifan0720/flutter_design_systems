# Radio group: `ExpressiveRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`ExpressiveSelect`](select.md) for a longer list.
- [`ExpressiveCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`ExpressiveSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`ExpressiveRadioGroup<T>(…)`

- `required List<ExpressiveRadioOption<T>> options`: The options.
- `required T? value`: The value of the selected option; when no option has it, none is selected.
- `ValueChanged<T>? onChanged`: Called with the value of the option that the user selects; null disables the group.
- `String? semanticLabel`: The name for a screen reader.
- `EdgeInsetsGeometry? contentPadding`: The space at the start and the end of each row.
- `String? errorText`: The error text under it; null when there is no error.

## Its pieces

`ExpressiveRadioOption<T>(…)`: One option of an `ExpressiveRadioGroup`.

- `required T value`: The value it stands for.
- `required Widget label`: The label.
- `Widget? supportingText`: A text below the label.
- `Widget? leading`: Something between the radio button and the label, such as a sample of a colour.
- `bool enabled = true`: Whether it can be selected.

## Choose a delivery method

Choose Pickup or Courier. The line below names the one that is chosen.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveRadioGroup<String>(
          semanticLabel: 'Delivery method',
          value: delivery,
          options: const [
            ExpressiveRadioOption(value: 'Pickup', label: Text('Pickup')),
            ExpressiveRadioOption(value: 'Courier', label: Text('Courier')),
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

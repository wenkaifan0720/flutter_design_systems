# Radio group: `FrostedRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`FrostedSelect`](select.md) for a longer list.
- [`FrostedCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`FrostedSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`FrostedRadioGroup<T>(…)`

- `required List<FrostedRadio<T>> options`: The options.
- `String? labelText`: The label above the group.
- `Widget? label`: The label as a widget, instead of `labelText`.
- `T? value`: The selected value; null for none.
- `ValueChanged<T>? onChanged`: Called with the selected value; null disables the group.
- `String? errorText`: The error message below the group; null for none.
- `Widget? error`: The error message as a widget, instead of `errorText`.

Has to be true: `labelText != null || label != null`.

## Its pieces

`FrostedRadio<T>(value, label, …)`: An option of a `FrostedRadioGroup`, with a `label` and perhaps a `note` below it.

- `T value`: The value that it stands for.
- `Widget label`: Its label.
- `Widget? note`: A text below the label.
- `Widget? suffix`: What is directly after the label, such as the colours of a palette.
- `bool enabled = true`: Whether it can be selected.

## Choose a delivery method

Choose Pickup or Courier. The line below names the one that is chosen.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        FrostedRadioGroup<String>(
          labelText: 'Delivery method',
          value: delivery,
          options: const [
            FrostedRadio('Pickup', Text('Pickup')),
            FrostedRadio('Courier', Text('Courier')),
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

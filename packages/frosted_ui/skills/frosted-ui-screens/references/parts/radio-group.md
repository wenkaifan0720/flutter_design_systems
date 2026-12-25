# Radio group: `FrostedRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`FrostedSelect`](select.md) for a longer list.
- [`FrostedCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`FrostedSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`FrostedRadioGroup<T>(…)`

- `required List<FrostedRadio<T>> options`: Pickup and Courier in reading order.
- `String? labelText`: Names the choice the group represents.
- `Widget? label`: `labelText` as a widget of the app's own, drawn in its place in the label's type and text colour; `labelText` (or a `Text`'s words) is the name a screen reader hears.
- `T? value`: The single chosen delivery method.
- `ValueChanged<T>? onChanged`: Updates the confirmation when another method is chosen.
- `String? errorText`: What is wrong with the choice, under it in the over text colour.
- `Widget? error`: `errorText` as a widget of the app's own, drawn in its place in the over text colour; the field is wrong while either is given, and `errorText` (or a `Text`'s words) is what a screen reader hears.

## Its pieces

`FrostedRadio<T>(value, label, …)`

- `T value`: What choosing it sets.
- `Widget label`: Its text.
- `Widget? note`: A line under the text.
- `Widget? suffix`: What follows the text, right beside them at any width, as an input's suffix follows its text: a palette's swatches, so they read as that palette's colours.
- `bool enabled = true`: Whether it can be chosen.

## Choose a delivery method

Choose Pickup or Courier. Only one delivery method is current, and the confirmation repeats it.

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

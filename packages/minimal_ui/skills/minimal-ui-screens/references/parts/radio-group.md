# Radio group: `MinimalRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`MinimalSelect`](select.md) for a longer list.
- [`MinimalCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`MinimalSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`MinimalRadioGroup<T>(…)`

- `required List<MinimalRadioOption<T>> options`: The options.
- `required T? value`: The value of the chosen option; null when there is none.
- `ValueChanged<T>? onChanged`: Called with the value that is chosen; null only shows the choice.
- `Axis direction = Axis.vertical`: Whether the options stand below each other or in a row, which continues on the next line when it is full.
- `String? semanticLabel`: The name for a screen reader.
- `FocusNode? focusNode`: The focus node of the chosen option, or of the first enabled one; null creates one.
- `String? errorText`: The error text under it.
- `bool invalid = false`: Whether the choice is wrong: the circles are red, without an error text.

## Its pieces

`MinimalRadioOption<T>(…)`: An option of a `MinimalRadioGroup`.

- `required T value`: Its value.
- `required Widget label`: The label.
- `Widget? subtitle`: A second line.
- `Widget? secondary`: Something after the label, as `RadioListTile.secondary`.
- `bool enabled = true`: Whether it can be chosen.

## Choose a delivery method

Choose Pickup or Courier. The line below names the one that is chosen.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalRadioGroup<String>(
          semanticLabel: 'Delivery method',
          value: delivery,
          options: const [
            MinimalRadioOption(value: 'Pickup', label: Text('Pickup')),
            MinimalRadioOption(value: 'Courier', label: Text('Courier')),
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

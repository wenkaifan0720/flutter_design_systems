# Radio group: `ClayRadio`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`ClaySelect`](select.md) for a longer list.
- [`ClayCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`ClaySegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`ClayRadio<T>(…)`

- `required T value`: Its value.
- `T? groupValue`: The chosen value of the group; the button is on when it equals `value`.
- `ValueChanged<T>? onChanged`: Called with `value` when it is chosen.
- `bool? enabled`: Whether it can be chosen; null allows it if there is an `onChanged` or a `RadioGroup`.
- `String? semanticLabel`: The name for a screen reader, if no text beside it says it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`ClayRadioGroup<T>(…)`: Radio buttons with labels, of which one can be chosen.

- `required List<T> options`: The options, in order.
- `required T? groupValue`: The chosen option; null for none.
- `required String Function(T) labelOf`: Returns the label of an option.
- `required ValueChanged<T>? onChanged`: Called with the value of the chosen option; null disables the group.
- `Widget? Function(T)? leadingOf`: Returns a widget to show before the label of an option, such as a colour; null shows none.
- `bool Function(T)? isEnabled`: Whether an option can be chosen; null allows all.
- `Axis direction = Axis.vertical`: Whether it is a column or a row.
- `String? semanticLabel`: The name for a screen reader.

## Choose a delivery method

Choose Pickup or Courier. The line below names the one that is chosen.

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ClayRadioGroup<String>(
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

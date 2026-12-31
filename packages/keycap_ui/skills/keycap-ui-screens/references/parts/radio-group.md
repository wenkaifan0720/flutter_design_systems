# Radio group: `KeycapRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`KeycapSelect`](select.md) for a longer list.
- [`KeycapCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`KeycapSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`KeycapRadioGroup<T>(…)`

- `required List<T> options`: The options, in order.
- `required T? groupValue`: The chosen one.
- `required String Function(T) labelOf`: Returns the label of an option.
- `required ValueChanged<T>? onChanged`: Called with the value of the chosen option; null disables the group.
- `Widget Function(BuildContext, T)? itemBuilder`: Builds the label of an option in place of the text from `labelOf`.
- `bool Function(T)? isEnabled`: Returns whether an option can be chosen; null allows all.
- `Widget? Function(T)? secondaryOf`: Builds a widget after the label of an option, such as a small preview; null shows none.
- `Axis direction = Axis.vertical`: Whether it is a column or a row.
- `String? semanticLabel`: The name for a screen reader.
- `String? errorText`: The error text under it.

## Its pieces

`KeycapFieldLabel(label, …)`: The label above a field, for a control of your own.

- `Widget label`: The label, usually a `Text`.
- `bool enabled = true`: Whether the field can be used; the label is fainter when not.

## Choose a delivery method

Choose Pickup or Courier. The line below names the one that is chosen.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
        const ExcludeSemantics(
          child: KeycapFieldLabel(Text('Delivery method')),
        ),
        KeycapRadioGroup<String>(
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
